/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <QHash>
#include <QPointF>
#include <QPointer>
#include <QQuickWindow>
#include <QRect>
#include <QTimer>
#include <memory>
#include <qqmlintegration.h>

struct wl_callback;
struct wl_pointer;
struct wl_registry;
struct wl_seat;
struct wl_subsurface;
struct wl_surface;
struct wl_touch;

/**
 * The surface floating keys are drawn on: a child of the Keyboard's panel,
 * standing anywhere on the display.
 *
 * KWin seats an input panel at the bottom centre and nowhere else, and moving
 * it by any other means is undone at once. A child surface stands where its
 * parent puts it. The panel itself then takes no touch and has no size, so no
 * window is asked to make room.
 *
 * KWin tells a finger's place from the child's corner while it is over the
 * child's touch area, and from the panel's corner everywhere else, and says
 * nothing about which. This class puts both back to one place: for touches
 * the keys read (event()), and for a carry, where the child moves under the
 * finger (beginCarry()).
 */
class KeysSurface : public QQuickWindow
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QQuickWindow *panel READ panel WRITE setPanel NOTIFY panelChanged)
    /// The part that takes touches, in this surface's own coordinates.
    Q_PROPERTY(QRect touchArea READ touchArea WRITE setTouchArea NOTIFY touchAreaChanged)
    /// Where the panel's own corner stands on the display.
    Q_PROPERTY(QPointF panelCorner READ panelCorner NOTIFY panelCornerChanged)
    /// Where this surface stands, from the panel's corner, and its size. Set by
    /// this, not by x, y, width and height: Qt draws a frame for each move, and
    /// shows a new size a frame or more after the place that goes with it.
    Q_PROPERTY(QRect stands READ stands WRITE setStands NOTIFY standsChanged)
    Q_PROPERTY(bool carrying READ carrying NOTIFY carryingChanged)
    /// The computer had no touchscreen as the Keyboard started.
    Q_PROPERTY(bool touchless READ touchless CONSTANT)
    /// So the keys float before anyone has chosen.
    Q_PROPERTY(bool floatsFirst READ floatsFirst CONSTANT)

public:
    explicit KeysSurface(QWindow *parent = nullptr);
    ~KeysSurface() override;

    QQuickWindow *panel() const;
    void setPanel(QQuickWindow *panel);
    QRect touchArea() const;
    void setTouchArea(const QRect &area);
    QRect stands() const;
    void setStands(const QRect &stands);
    QPointF panelCorner() const;
    /// The panel has stood at this corner since then, on the clock touches are
    /// told by; 0 for now.
    Q_INVOKABLE void standPanel(const QPointF &corner, qreal since);
    bool carrying() const;
    bool touchless() const;
    bool floatsFirst() const;

    /**
     * Follow the finger or button that last landed, wherever it goes, until it
     * lifts. The surface takes no touch meanwhile, so KWin tells every place
     * from the panel, which stands still once the keys float.
     *
     * @return False where nothing is known to be down.
     */
    Q_INVOKABLE bool beginCarry();
    /// Let the hand go before it lifts.
    Q_INVOKABLE void endCarry();

    /// The compositor has been told the touch area asked for as this number.
    void touchAreaTold(int asked);

Q_SIGNALS:
    void panelChanged();
    void touchAreaChanged();
    void standsChanged();
    void panelCornerChanged();
    void carryingChanged();
    /// How far the hand has come since the carry began.
    void carried(qreal dx, qreal dy);
    void carryEnded(bool cancelled);

protected:
    bool event(QEvent *event) override;

private:
    /// A finger, or the mouse as MouseId.
    struct Hand {
        /// Where it landed, and where it is, on the display.
        QPointF start;
        QPointF now;
        /// The corner of the surface it landed on.
        QPointF corner;
        /// Told from the panel's corner now, whatever it landed on.
        bool fromPanel = false;
        /// The last place as it was told, and when it was so.
        QPointF told;
        /// Where the surface the mouse is told from stands on the panel.
        QPointF child;
        qreal at = 0;
    };
    static constexpr int MouseId = -1;

    struct Target;
    class TellTouchArea;
    /// The surface words about the touch area go to; null once it is ending.
    void aimAt(wl_surface *surface);

    void landed(int id, wl_surface *surface, const QPointF &place);
    void movedTo(int id, const QPointF &place, uint32_t time);
    /// The panel's corner at that time.
    QPointF cornerFor(qreal at) const;
    /// When something was told, on the clock monotonic() reads.
    static qreal told(uint32_t time);
    void pointed(const QPointF &place, uint32_t time);
    void askWhenHeard(const QPoint &place);
    void lifted(int id, bool cancelled);
    void finishCarry(bool cancelled);
    void followCarrier();
    wl_surface *ownSurface() const;
    wl_subsurface *ownSubsurface() const;
    /// Tell the compositor where this surface stands now.
    void moveThere();
    /// Show the size drawn and its place, both at once.
    void join();
    void waitForDrawing();
    void applyTouchArea();

    /// Fingers and the mouse are listened to themselves, below Qt, for as long
    /// as the seat has them, whenever they come.
    void findSeat();
    void setUpSeat();
    void followDevices(uint32_t devices);
    void letGoOfFingers();
    static void setUpTouch(wl_touch *touch, KeysSurface *self);
    static void setUpPointer(wl_pointer *pointer, KeysSurface *self);

    QPointer<QQuickWindow> m_panel;
    std::shared_ptr<Target> m_target;
    QRect m_stands;
    /// The place the compositor was last told.
    QPoint m_place;
    QTimer m_settle;
    /// A new size is being drawn, and its place waits to be shown with it.
    bool m_joining = false;
    QTimer m_joinLate;
    QTimer m_follow;
    QRect m_touchArea;
    QPointF m_panelCorner;
    /// Where the panel stood before, and when it left there.
    QPointF m_cornerBefore;
    qreal m_cornerSince = 0;
    QHash<int, Hand> m_hands;
    /// Where each touch the keys read was last, from the panel's corner.
    QHash<int, QPointF> m_read;
    int m_latest = 0;
    int m_carrier = 0;
    bool m_carrying = false;
    int m_areaAsked = 0;
    int m_areaTold = 0;
    /// The mouse, on the display.
    QPointF m_pointerPlace;
    /// Where the compositor has this surface, and what it has yet to answer.
    QPoint m_placeHeard;
    QList<std::pair<wl_callback *, QPoint>> m_placesSaid;
    wl_surface *m_pointerSurface = nullptr;
    wl_registry *m_registry = nullptr;
    wl_seat *m_seat = nullptr;
    wl_touch *m_touch = nullptr;
    wl_pointer *m_pointer = nullptr;
};
