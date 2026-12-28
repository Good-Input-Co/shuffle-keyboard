/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "keysglass.h"
#include "keysrequest.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>

#include <utility>

namespace
{
const QString kPath = QStringLiteral("/Kadunce");
const QString kInterface = QStringLiteral("co.goodinput.Kadunce");
}

KeysGlass::KeysGlass(QObject *parent)
    : QObject(parent)
{
    QDBusConnection::sessionBus().connect(kadunceService(), kPath, kInterface, QStringLiteral("keysGlassTone"), this, SLOT(onTone(bool)));
    QDBusConnection::sessionBus().connect(kadunceService(), kPath, kInterface, QStringLiteral("keysGlassHere"), this, SLOT(onHere(bool)));
    m_late.setSingleShot(true);
    m_late.setInterval(400);
    connect(&m_late, &QTimer::timeout, this, &KeysGlass::tell);
    // Asked once before the keys are up, so they rise in the right look.
    tellSoon();
}

QQuickWindow *KeysGlass::window() const
{
    return m_window;
}

void KeysGlass::setWindow(QQuickWindow *window)
{
    if (m_window == window) {
        return;
    }
    if (m_window) {
        disconnect(m_window, nullptr, this, nullptr);
    }
    m_window = window;
    if (window) {
        // This thread stands still while a frame takes what it is to draw, and
        // the frame before has been handed over.
        connect(
            window,
            &QQuickWindow::afterSynchronizing,
            this,
            [this] {
                if (const auto drawn = std::exchange(m_waiting, std::nullopt)) {
                    const QDBusPendingCall call = say(*drawn);
                    QMetaObject::invokeMethod(
                        this,
                        [this, call] {
                            m_late.stop();
                            hear(call);
                        },
                        Qt::QueuedConnection);
                }
            },
            Qt::DirectConnection);
    }
    Q_EMIT windowChanged();
}

void KeysGlass::setSurface(const QSizeF &surface)
{
    if (m_surface != surface) {
        m_surface = surface;
        reshaped();
        Q_EMIT changed();
    }
}

void KeysGlass::setCard(const QRectF &card)
{
    if (m_card != card) {
        m_card = card;
        reshaped();
        Q_EMIT changed();
    }
}

void KeysGlass::setRadius(qreal radius)
{
    if (m_radius != radius) {
        m_radius = radius;
        reshaped();
        Q_EMIT changed();
    }
}

void KeysGlass::setShown(bool shown)
{
    if (m_shown != shown) {
        m_shown = shown;
        tellSoon();
        Q_EMIT changed();
    }
}

bool KeysGlass::drawn() const
{
    return m_drawn;
}

bool KeysGlass::light() const
{
    return m_light;
}

void KeysGlass::onTone(bool light)
{
    if (m_light != light) {
        m_light = light;
        Q_EMIT lightChanged();
    }
}

void KeysGlass::onHere(bool here)
{
    if (here) {
        tellSoon();
        return;
    }
    // An answer still on its way is from the Kadunce that has gone.
    ++m_asked;
    setDrawn(false);
}

void KeysGlass::setDrawn(bool drawn)
{
    if (m_drawn != drawn) {
        m_drawn = drawn;
        Q_EMIT drawnChanged();
    }
}

void KeysGlass::reshaped()
{
    if (!m_window || !m_window->isExposed() || !m_shown) {
        tellSoon();
        return;
    }
    m_waiting = Shape{m_surface, m_card, m_radius, m_shown};
    m_window->update();
    if (!m_late.isActive()) {
        m_late.start();
    }
}

void KeysGlass::tellSoon()
{
    // One word for all that changes together.
    if (!m_telling) {
        m_telling = true;
        QMetaObject::invokeMethod(this, &KeysGlass::tell, Qt::QueuedConnection);
    }
}

void KeysGlass::tell()
{
    m_telling = false;
    m_late.stop();
    m_waiting.reset();
    hear(say({m_surface, m_card, m_radius, m_shown}));
}

QDBusPendingCall KeysGlass::say(const Shape &shape)
{
    QDBusMessage message = QDBusMessage::createMethodCall(kadunceService(), kPath, kInterface, QStringLiteral("keysGlass"));
    message << double(shape.surface.width()) << double(shape.surface.height()) << double(shape.card.x()) << double(shape.card.y()) << double(shape.card.width())
            << double(shape.card.height()) << double(shape.radius) << shape.shown;
    message.setAutoStartService(false);
    return QDBusConnection::sessionBus().asyncCall(message, 1000);
}

void KeysGlass::hear(const QDBusPendingCall &call)
{
    const quint64 asked = ++m_asked;
    auto *answer = new QDBusPendingCallWatcher(call, this);
    connect(answer, &QDBusPendingCallWatcher::finished, this, [this, asked](QDBusPendingCallWatcher *done) {
        done->deleteLater();
        const QDBusPendingReply<bool> reply = *done;
        if (asked == m_asked) {
            setDrawn(!reply.isError() && reply.value());
        }
    });
}

#include "moc_keysglass.cpp"
