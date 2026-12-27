/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "keyssurface.h"

#include <QGuiApplication>
#include <QLineF>
#include <QMutex>
#include <QPlatformSurfaceEvent>
#include <QRunnable>
#include <QTouchEvent>
#include <QtGui/private/qeventpoint_p.h>
#include <qpa/qplatformwindow_p.h>

#include <wayland-client-protocol.h>

#include <chrono>
#include <utility>

namespace
{
wl_surface *surfaceOf(QWindow *window)
{
    // Only a window already made has a surface; asking makes none.
    auto *wayland = window && window->handle() ? window->nativeInterface<QNativeInterface::Private::QWaylandWindow>() : nullptr;
    return wayland ? wayland->surface() : nullptr;
}

QNativeInterface::QWaylandApplication *waylandApplication()
{
    return qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
}

}

/// The surface a queued word is for, taken back before it goes: the word is
/// said on the thread that draws, and the surface is this one's to end.
struct KeysSurface::Target {
    QMutex lock;
    wl_surface *surface = nullptr;
};

/// Tells the compositor a surface's touch area, and says so once it has, or
/// once there is no longer a surface being drawn to tell it of.
class KeysSurface::TellTouchArea : public QRunnable
{
public:
    TellTouchArea(KeysSurface *keys, const QRect &area, int asked)
        : m_keys(keys)
        , m_target(keys->m_target)
        , m_area(area)
        , m_asked(asked)
    {
    }

    ~TellTouchArea() override
    {
        // Queued on the application, which outlives the keys: only there is it
        // known whether they are still here.
        QMetaObject::invokeMethod(
            qGuiApp,
            [keys = m_keys, asked = m_asked] {
                if (keys) {
                    keys->touchAreaTold(asked);
                }
            },
            Qt::QueuedConnection);
    }

    void run() override
    {
        auto *application = waylandApplication();
        const QMutexLocker held(&m_target->lock);
        if (!application || !m_target->surface) {
            return;
        }
        wl_region *region = wl_compositor_create_region(application->compositor());
        if (!m_area.isEmpty()) {
            wl_region_add(region, m_area.x(), m_area.y(), m_area.width(), m_area.height());
        }
        wl_surface_set_input_region(m_target->surface, region);
        wl_region_destroy(region);
        wl_surface_commit(m_target->surface);
        wl_display_flush(application->display());
    }

private:
    QPointer<KeysSurface> m_keys;
    std::shared_ptr<Target> m_target;
    QRect m_area;
    int m_asked;
};

namespace
{
/// Where a hand is, from a place told without naming the corner it is told
/// from: of the two it could be, the one nearer to where the hand was a moment
/// ago. The corners are at least the keys' own height apart, far more than a
/// hand moves between two reports.
QPointF nearer(const QPointF &before, const QPointF &one, const QPointF &other)
{
    return QLineF(before, other).length() < QLineF(before, one).length() ? other : one;
}

/// Milliseconds on the clock the compositor tells touches by.
qreal monotonic()
{
    return std::chrono::duration<qreal, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
}
}

KeysSurface::KeysSurface(QWindow *parent)
    : QQuickWindow(parent)
    , m_target(std::make_shared<Target>())
{
    // Qt draws both surfaces again for every move it makes. One for each
    // report of a hand would fall behind it, so Qt is told once they rest.
    m_settle.setSingleShot(true);
    m_settle.setInterval(120);
    connect(&m_settle, &QTimer::timeout, this, [this] {
        setPosition(m_place);
    });
    m_follow.setSingleShot(true);
    m_follow.setInterval(0);
    connect(&m_follow, &QTimer::timeout, this, &KeysSurface::followCarrier);
    setFlag(Qt::FramelessWindowHint);
    setColor(Qt::transparent);
}

KeysSurface::~KeysSurface()
{
    aimAt(nullptr);
    if (m_touch) {
        wl_touch_destroy(m_touch);
    }
    if (m_pointer) {
        wl_pointer_destroy(m_pointer);
    }
}

QQuickWindow *KeysSurface::panel() const
{
    return m_panel;
}

void KeysSurface::setPanel(QQuickWindow *panel)
{
    if (m_panel == panel) {
        return;
    }
    m_panel = panel;
    // QML makes a window declared inside another its transient; this one is
    // its child.
    setTransientParent(nullptr);
    setParent(panel);
    Q_EMIT panelChanged();
}

QRect KeysSurface::touchArea() const
{
    return m_touchArea;
}

void KeysSurface::setTouchArea(const QRect &area)
{
    if (m_touchArea == area) {
        return;
    }
    m_touchArea = area;
    // Qt keeps it for a surface made anew; the one there is told now.
    setMask(QRegion(area));
    applyTouchArea();
    Q_EMIT touchAreaChanged();
}

void KeysSurface::aimAt(wl_surface *surface)
{
    const QMutexLocker held(&m_target->lock);
    m_target->surface = surface;
}

QPoint KeysSurface::place() const
{
    return m_place;
}

void KeysSurface::setPlace(const QPoint &place)
{
    if (m_place == place) {
        return;
    }
    m_place = place;
    Q_EMIT placeChanged();
    // The panel has nothing on it to draw, so the word that its child has
    // moved needs no frame of its own.
    wl_surface *parent = isExposed() ? surfaceOf(m_panel) : nullptr;
    auto *wayland = handle() ? nativeInterface<QNativeInterface::Private::QWaylandWindow>() : nullptr;
    auto *child = wayland ? wayland->surfaceRole<wl_subsurface>() : nullptr;
    if (!parent || !child) {
        m_settle.stop();
        setPosition(place);
        return;
    }
    wl_subsurface_set_position(child, place.x(), place.y());
    wl_surface_commit(parent);
    wl_display_flush(waylandApplication()->display());
    m_settle.start();
}

QPointF KeysSurface::panelCorner() const
{
    return m_panelCorner;
}

void KeysSurface::standPanel(const QPointF &corner, qreal since)
{
    if (m_panelCorner == corner) {
        return;
    }
    m_cornerBefore = std::exchange(m_panelCorner, corner);
    m_cornerSince = since > 0 ? since : monotonic();
    Q_EMIT panelCornerChanged();
    // The word that the panel moved comes on another road than the hand's
    // places, so the last may have been told from the new corner already.
    const auto hand = m_hands.find(m_carrier);
    if (m_carrying && hand != m_hands.end() && hand->fromPanel) {
        hand->now = cornerFor(*hand) + hand->told;
        m_follow.start();
    }
}

QPointF KeysSurface::cornerFor(const Hand &hand) const
{
    return hand.at < m_cornerSince ? m_cornerBefore : m_panelCorner;
}

bool KeysSurface::carrying() const
{
    return m_carrying;
}

wl_surface *KeysSurface::ownSurface() const
{
    return surfaceOf(const_cast<KeysSurface *>(this));
}

void KeysSurface::applyTouchArea()
{
    // Straight to the compositor. A window's mask waits for the next frame it
    // draws, and keys being carried draw none, so a carry would begin or end
    // without KWin hearing of it. Sent from the thread that draws, between
    // frames: a commit in the middle of one would present it half told.
    wl_surface *surface = ownSurface();
    if (!waylandApplication() || !surface) {
        return;
    }
    ++m_areaAsked;
    aimAt(surface);
    scheduleRenderJob(new TellTouchArea(this, m_carrying ? QRect() : m_touchArea, m_areaAsked), QQuickWindow::NoStage);
}

void KeysSurface::touchAreaTold(int asked)
{
    m_areaTold = asked;
    followCarrier();
}

void KeysSurface::followCarrier()
{
    // The keys stay put until KWin knows not to tell places from their corner.
    const auto hand = m_hands.constFind(m_carrier);
    if (m_carrying && m_areaTold == m_areaAsked && hand != m_hands.cend() && hand->now != hand->start) {
        const QPointF come = hand->now - hand->start;
        Q_EMIT carried(come.x(), come.y());
    }
}

void KeysSurface::listen()
{
    auto *application = waylandApplication();
    if (!application || !application->seat()) {
        return;
    }
    // Asked for only where Qt has one: asking a seat for a touchscreen it has
    // never had ends the connection.
    if (!m_touch && application->touch()) {
        m_touch = wl_seat_get_touch(application->seat());
        setUpTouch(m_touch, this);
    }
    if (!m_pointer && application->pointer()) {
        m_pointer = wl_seat_get_pointer(application->seat());
        setUpPointer(m_pointer, this);
    }
}

void KeysSurface::setUpTouch(wl_touch *touch, KeysSurface *self)
{
    static const wl_touch_listener listener = {
        .down =
            [](void *data, wl_touch *, uint32_t, uint32_t, wl_surface *surface, int32_t id, wl_fixed_t x, wl_fixed_t y) {
                static_cast<KeysSurface *>(data)->landed(id, surface, QPointF(wl_fixed_to_double(x), wl_fixed_to_double(y)));
            },
        .up =
            [](void *data, wl_touch *, uint32_t, uint32_t, int32_t id) {
                static_cast<KeysSurface *>(data)->lifted(id, false);
            },
        .motion =
            [](void *data, wl_touch *, uint32_t time, int32_t id, wl_fixed_t x, wl_fixed_t y) {
                static_cast<KeysSurface *>(data)->movedTo(id, QPointF(wl_fixed_to_double(x), wl_fixed_to_double(y)), time);
            },
        .frame = [](void *, wl_touch *) { },
        .cancel =
            [](void *data, wl_touch *) {
                auto *self = static_cast<KeysSurface *>(data);
                const QList<int> hands = self->m_hands.keys();
                for (const int id : hands) {
                    if (id != MouseId) {
                        self->lifted(id, true);
                    }
                }
            },
        .shape = [](void *, wl_touch *, int32_t, wl_fixed_t, wl_fixed_t) { },
        .orientation = [](void *, wl_touch *, int32_t, wl_fixed_t) { },
    };
    wl_touch_add_listener(touch, &listener, self);
}

void KeysSurface::setUpPointer(wl_pointer *pointer, KeysSurface *self)
{
    static const wl_pointer_listener listener = {
        .enter =
            [](void *data, wl_pointer *, uint32_t, wl_surface *surface, wl_fixed_t x, wl_fixed_t y) {
                auto *self = static_cast<KeysSurface *>(data);
                self->m_pointerSurface = surface;
                self->m_pointerPlace = QPointF(wl_fixed_to_double(x), wl_fixed_to_double(y));
                self->movedTo(MouseId, self->m_pointerPlace, 0);
            },
        .leave =
            [](void *data, wl_pointer *, uint32_t, wl_surface *) {
                static_cast<KeysSurface *>(data)->m_pointerSurface = nullptr;
            },
        .motion =
            [](void *data, wl_pointer *, uint32_t time, wl_fixed_t x, wl_fixed_t y) {
                auto *self = static_cast<KeysSurface *>(data);
                self->m_pointerPlace = QPointF(wl_fixed_to_double(x), wl_fixed_to_double(y));
                self->movedTo(MouseId, self->m_pointerPlace, time);
            },
        .button =
            [](void *data, wl_pointer *, uint32_t, uint32_t, uint32_t, uint32_t state) {
                auto *self = static_cast<KeysSurface *>(data);
                if (state == WL_POINTER_BUTTON_STATE_PRESSED) {
                    self->landed(MouseId, self->m_pointerSurface, self->m_pointerPlace);
                } else {
                    self->lifted(MouseId, false);
                }
            },
        .axis = [](void *, wl_pointer *, uint32_t, uint32_t, wl_fixed_t) { },
        .frame = [](void *, wl_pointer *) { },
        .axis_source = [](void *, wl_pointer *, uint32_t) { },
        .axis_stop = [](void *, wl_pointer *, uint32_t, uint32_t) { },
        .axis_discrete = [](void *, wl_pointer *, uint32_t, int32_t) { },
        .axis_value120 = [](void *, wl_pointer *, uint32_t, int32_t) { },
        .axis_relative_direction = [](void *, wl_pointer *, uint32_t, uint32_t) { },
#ifdef WL_POINTER_WARP_SINCE_VERSION
        .warp = [](void *, wl_pointer *, wl_fixed_t, wl_fixed_t) { },
#endif
    };
    wl_pointer_add_listener(pointer, &listener, self);
}

void KeysSurface::landed(int id, wl_surface *surface, const QPointF &place)
{
    if (!surface) {
        return;
    }
    const bool onKeys = surface == ownSurface();
    if (!onKeys && surface != surfaceOf(m_panel)) {
        return;
    }
    Hand hand;
    hand.corner = m_panelCorner + (onKeys ? QPointF(m_place) : QPointF());
    hand.start = hand.corner + place;
    hand.now = hand.start;
    hand.told = place;
    m_hands.insert(id, hand);
    m_latest = id;
}

void KeysSurface::movedTo(int id, const QPointF &place, uint32_t time)
{
    const auto found = m_hands.find(id);
    if (found == m_hands.end()) {
        return;
    }
    // From the keys' corner until they stop hearing touches, then from the
    // panel's. A press on docked keys is told from the panel's throughout, but
    // that corner moves as they come off the edge.
    const QPointF fromLanding = found->corner + place;
    found->told = place;
    // The clock's low half is all that is told of it, and 0 where nothing is.
    const qreal now = monotonic();
    found->at = time == 0 ? now : now - static_cast<uint32_t>(static_cast<uint32_t>(static_cast<qint64>(now)) - time);
    const QPointF fromPanel = cornerFor(*found) + place;
    // Changed over, it stays so for the carry.
    if (m_carrying && nearer(found->now, fromLanding, fromPanel) != fromLanding) {
        found->fromPanel = true;
    }
    found->now = found->fromPanel ? fromPanel : nearer(found->now, fromLanding, fromPanel);
    if (id == m_carrier) {
        // Once for all the places that came together.
        m_follow.start();
    }
}

void KeysSurface::lifted(int id, bool cancelled)
{
    const bool carrier = m_carrying && id == m_carrier;
    if (carrier) {
        // To where it lifted. No more places come to be mistaken, so there is
        // nothing to wait for KWin to know.
        m_follow.stop();
        m_areaTold = m_areaAsked;
        followCarrier();
    }
    m_hands.remove(id);
    if (carrier) {
        finishCarry(cancelled);
    }
}

bool KeysSurface::beginCarry()
{
    if (m_carrying || !m_hands.contains(m_latest)) {
        return false;
    }
    m_carrying = true;
    m_carrier = m_latest;
    applyTouchArea();
    Q_EMIT carryingChanged();
    return true;
}

void KeysSurface::endCarry()
{
    if (m_carrying) {
        finishCarry(true);
    }
}

void KeysSurface::finishCarry(bool cancelled)
{
    m_carrying = false;
    applyTouchArea();
    Q_EMIT carryingChanged();
    Q_EMIT carryEnded(cancelled);
}

bool KeysSurface::event(QEvent *event)
{
    switch (event->type()) {
    case QEvent::TouchBegin:
    case QEvent::TouchUpdate:
    case QEvent::TouchEnd:
    case QEvent::TouchCancel: {
        auto *touch = static_cast<QTouchEvent *>(event);
        const QPointF corner = m_place;
        for (qsizetype i = 0; i < touch->pointCount(); ++i) {
            QEventPoint &point = touch->point(i);
            const QPointF said = point.position();
            QPointF place = corner + said;
            const auto before = m_read.constFind(point.id());
            if (point.state() != QEventPoint::Pressed && before != m_read.cend()) {
                place = nearer(*before, place, said);
            }
            const QPointF here = place - corner;
            if (here != said) {
                QMutableEventPoint::setPosition(point, here);
                QMutableEventPoint::setScenePosition(point, here);
                QMutableEventPoint::setGlobalPosition(point, place);
            }
            if (point.state() == QEventPoint::Released) {
                m_read.remove(point.id());
            } else {
                m_read.insert(point.id(), place);
            }
        }
        if (event->type() == QEvent::TouchEnd || event->type() == QEvent::TouchCancel) {
            m_read.clear();
        }
        break;
    }
    case QEvent::Expose:
    case QEvent::PlatformSurface: {
        if (event->type() == QEvent::PlatformSurface
            && static_cast<QPlatformSurfaceEvent *>(event)->surfaceEventType() == QPlatformSurfaceEvent::SurfaceAboutToBeDestroyed) {
            aimAt(nullptr);
        }
        const bool handled = QQuickWindow::event(event);
        // The surface is made anew each time the keys are shown.
        if (event->type() == QEvent::Expose) {
            listen();
            applyTouchArea();
        }
        return handled;
    }
    default:
        break;
    }
    return QQuickWindow::event(event);
}

#include "moc_keyssurface.cpp"
