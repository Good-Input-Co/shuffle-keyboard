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

struct wl_pointer;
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
    /// Where this surface stands, from the panel's corner. Moved by this, not
    /// by x and y, which Qt draws a frame for each time.
    Q_PROPERTY(QPoint place READ place WRITE setPlace NOTIFY placeChanged)
    Q_PROPERTY(bool carrying READ carrying NOTIFY carryingChanged)

public:
    explicit KeysSurface(QWindow *parent = nullptr);
    ~KeysSurface() override;

    QQuickWindow *panel() const;
    void setPanel(QQuickWindow *panel);
    QRect touchArea() const;
    void setTouchArea(const QRect &area);
    QPoint place() const;
    void setPlace(const QPoint &place);
    QPointF panelCorner() const;
    /// The panel has stood at this corner since then, on the clock touches are
    /// told by; 0 for now.
    Q_INVOKABLE void standPanel(const QPointF &corner, qreal since);
    bool carrying() const;

    /// Listen to fingers and the mouse themselves, below Qt.
    Q_INVOKABLE void listen();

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
    void placeChanged();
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
        qreal at = 0;
    };
    static constexpr int MouseId = -1;

    struct Target;
    class TellTouchArea;
    /// The surface words about the touch area go to; null once it is ending.
    void aimAt(wl_surface *surface);

    void landed(int id, wl_surface *surface, const QPointF &place);
    void movedTo(int id, const QPointF &place, uint32_t time);
    /// The corner a place of that time was told from.
    QPointF cornerFor(const Hand &hand) const;
    void lifted(int id, bool cancelled);
    void finishCarry(bool cancelled);
    void followCarrier();
    wl_surface *ownSurface() const;
    void applyTouchArea();

    static void setUpTouch(wl_touch *touch, KeysSurface *self);
    static void setUpPointer(wl_pointer *pointer, KeysSurface *self);

    QPointer<QQuickWindow> m_panel;
    std::shared_ptr<Target> m_target;
    QPoint m_place;
    QTimer m_settle;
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
    QPointF m_pointerPlace;
    wl_surface *m_pointerSurface = nullptr;
    wl_touch *m_touch = nullptr;
    wl_pointer *m_pointer = nullptr;
};
