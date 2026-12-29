/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <QDBusPendingCall>
#include <QObject>
#include <QPointer>
#include <QQuickWindow>
#include <QRectF>
#include <QSizeF>
#include <QTimer>

#include <optional>
#include <qqmlintegration.h>

/**
 * The pane of glass the keys lie on.
 *
 * What is behind a window is the compositor's to draw, so Kadunce lays the
 * glass and this object only says what shape it has: the card's place on the
 * surface the keys are drawn on. That surface is followed by Kadunce itself, so
 * a carry says nothing here, nor do docked keys coming up. While a corner is
 * pulled the shape changes with every frame the keys draw, and is said as that
 * frame is begun: Kadunce holds it until the frame is there, so the glass and
 * the keys change together.
 *
 * Kadunce answers whether it draws the glass and says when the work beneath
 * turns it light or dark, and when it comes or goes itself. Without Kadunce, or
 * with one that knows no glass, `drawn` stays false and the keys keep a card of
 * their own.
 */
class KeysGlass : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    /// The window the keys are drawn in.
    Q_PROPERTY(QQuickWindow *window READ window WRITE setWindow NOTIFY windowChanged)
    /// The size of the surface the keys are drawn on.
    Q_PROPERTY(QSizeF surface MEMBER m_surface WRITE setSurface NOTIFY changed)
    /// The card, on that surface.
    Q_PROPERTY(QRectF card MEMBER m_card WRITE setCard NOTIFY changed)
    Q_PROPERTY(qreal radius MEMBER m_radius WRITE setRadius NOTIFY changed)
    Q_PROPERTY(bool shown MEMBER m_shown WRITE setShown NOTIFY changed)

    Q_PROPERTY(bool drawn READ drawn NOTIFY drawnChanged)
    Q_PROPERTY(bool light READ light NOTIFY lightChanged)

public:
    explicit KeysGlass(QObject *parent = nullptr);

    QQuickWindow *window() const;
    void setWindow(QQuickWindow *window);
    void setSurface(const QSizeF &surface);
    void setCard(const QRectF &card);
    void setRadius(qreal radius);
    void setShown(bool shown);

    bool drawn() const;
    bool light() const;

Q_SIGNALS:
    void windowChanged();
    void changed();
    void drawnChanged();
    void lightChanged();

private Q_SLOTS:
    void onTone(bool light);
    void onHere(bool here);

private:
    struct Shape {
        QSizeF surface;
        QRectF card;
        qreal radius = 0;
        bool shown = false;
    };
    static QDBusPendingCall say(const Shape &shape);
    /// With the next frame, where there is one to come.
    void reshaped();
    void tellSoon();
    void tell();
    void hear(const QDBusPendingCall &call);
    void setDrawn(bool drawn);

    QPointer<QQuickWindow> m_window;
    QSizeF m_surface;
    QRectF m_card;
    qreal m_radius = 0;
    bool m_shown = false;
    /// A shape waiting for its frame.
    std::optional<Shape> m_waiting;
    /// For a frame that never comes.
    QTimer m_late;
    bool m_drawn = false;
    bool m_light = false;
    bool m_telling = false;
    /// Answers come back in order, but only the last one counts.
    quint64 m_asked = 0;
};
