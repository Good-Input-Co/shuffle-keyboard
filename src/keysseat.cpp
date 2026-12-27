/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "keysseat.h"
#include "keysrequest.h"

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDateTime>
#include <QFileInfo>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QScreen>

#include <chrono>
#include <cmath>

namespace
{
const QString kKWin = QStringLiteral("org.kde.KWin");
const QString kService = QStringLiteral("org.shuffle.Keyboard");
const QString kPath = QStringLiteral("/Keys");
const QString kKadunce = QStringLiteral("co.goodinput.Kadunce");

QDBusMessage scripting(const QString &method, const QVariantList &arguments)
{
    QDBusMessage message = QDBusMessage::createMethodCall(kKWin, QStringLiteral("/Scripting"), QStringLiteral("org.kde.kwin.Scripting"), method);
    message.setArguments(arguments);
    return message;
}

const QScreen *screenNamed(const QString &name)
{
    const auto screens = QGuiApplication::screens();
    for (const QScreen *screen : screens) {
        if (screen->name() == name) {
            return screen;
        }
    }
    return nullptr;
}
}

KeysSeat::KeysSeat(QObject *parent)
    : QObject(parent)
{
    const auto follow = [this](QScreen *screen) {
        connect(screen, &QScreen::geometryChanged, this, &KeysSeat::displayChanged);
    };
    const auto screens = QGuiApplication::screens();
    for (QScreen *screen : screens) {
        follow(screen);
    }
    connect(qGuiApp, &QGuiApplication::screenAdded, this, [this, follow](QScreen *screen) {
        follow(screen);
        displayChanged();
    });
    connect(qGuiApp, &QGuiApplication::screenRemoved, this, [this](const QScreen *gone) {
        if (gone->name() == m_output) {
            m_output.clear();
        }
        displayChanged();
    });
}

KeysSeat::~KeysSeat()
{
    stopScript();
}

bool KeysSeat::wanted() const
{
    return m_wanted;
}

void KeysSeat::setWanted(bool wanted)
{
    if (m_wanted == wanted) {
        return;
    }
    m_wanted = wanted;
    if (wanted) {
        startScript();
    }
    Q_EMIT wantedChanged();
}

QString KeysSeat::fallbackOutput() const
{
    return m_fallbackOutput;
}

void KeysSeat::setFallbackOutput(const QString &name)
{
    if (m_fallbackOutput == name) {
        return;
    }
    m_fallbackOutput = name;
    Q_EMIT fallbackOutputChanged();
    if (m_output.isEmpty()) {
        Q_EMIT seatChanged();
    }
}

QString KeysSeat::output() const
{
    return m_output.isEmpty() ? m_fallbackOutput : m_output;
}

QSizeF KeysSeat::size() const
{
    if (!m_output.isEmpty()) {
        return m_size;
    }
    const QScreen *screen = screenNamed(m_fallbackOutput);
    return screen ? QSizeF(screen->size()) : QSizeF();
}

qreal KeysSeat::pixelDensity() const
{
    const QScreen *screen = screenNamed(output());
    const qreal density = screen ? screen->physicalDotsPerInch() / 25.4 : 0;
    return std::isfinite(density) ? density : 0;
}

QPointF KeysSeat::seat() const
{
    if (!m_output.isEmpty()) {
        return m_seat;
    }
    const QSizeF whole = size();
    return QPointF(whole.width() / 2, whole.height());
}

qreal KeysSeat::since() const
{
    return m_output.isEmpty() ? 0 : m_since;
}

bool KeysSeat::readSeat(const QString &told)
{
    const QJsonObject said = QJsonDocument::fromJson(told.toUtf8()).object();
    const QString output = said.value(QStringLiteral("output")).toString();
    const QSizeF whole(said.value(QStringLiteral("width")).toDouble(), said.value(QStringLiteral("height")).toDouble());
    const QPointF seat(said.value(QStringLiteral("x")).toDouble(-1), said.value(QStringLiteral("y")).toDouble(-1));
    // The word comes through KWin, but any program may have KWin run a script
    // that says it. So the display must be one Qt knows, of the size Qt says
    // it is, and the place the bottom centre of what the docks leave free:
    // keys placed by anything else could be out of reach, on the lock screen
    // too.
    m_early.clear();
    const QScreen *screen = screenNamed(output);
    const QSizeF size = screen ? QSizeF(screen->size()) : QSizeF();
    // Qt rounds a scaled display to whole pixels.
    if (!screen || std::abs(whole.width() - size.width()) > 1.5 || std::abs(whole.height() - size.height()) > 1.5) {
        m_early = told.size() < 1024 ? told : QString();
        return false;
    }
    if (!(seat.x() > size.width() * 0.25 && seat.x() < size.width() * 0.75 && seat.y() > size.height() * 0.5 && seat.y() < size.height() + 1.5)) {
        return false;
    }
    if (output != m_output || size != m_size || seat != m_seat) {
        m_output = output;
        m_size = size;
        m_seat = seat;
        // The script has the time of day, touches the time since the start.
        const qreal ago = QDateTime::currentMSecsSinceEpoch() - said.value(QStringLiteral("at")).toDouble();
        const qreal now = std::chrono::duration<qreal, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
        m_since = ago >= 0 && ago < 5000 ? now - ago : 0;
        Q_EMIT seatChanged();
    }
    return true;
}

void KeysSeat::displayChanged()
{
    const QScreen *screen = screenNamed(m_output);
    if (screen && QSizeF(screen->size()) != m_size) {
        m_output.clear();
    }
    if (!m_early.isEmpty()) {
        readSeat(QString(m_early));
    }
    Q_EMIT seatChanged();
}

void KeysSeat::seated(const QString &told)
{
    // Only the compositor knows, so only the compositor is heard.
    if (calledFromDBus() && !fromCompositor()) {
        sendErrorReply(QDBusError::AccessDenied);
        return;
    }
    readSeat(told);
}

bool KeysSeat::fromCompositor() const
{
    // The bus answers this, not the compositor, so it never waits on KWin.
    const QDBusReply<QString> owner = connection().interface()->serviceOwner(kKWin);
    return owner.isValid() && owner.value() == message().service();
}

void KeysSeat::startScript()
{
    if (m_scriptAsked) {
        return;
    }
    // The installed one and no other: KWin runs it.
    const QString file = QStringLiteral(SHUFFLE_KEYBOARD_SEAT_SCRIPT);
    if (!QFileInfo::exists(file)) {
        qWarning("The Keyboard's seat script is not installed; floating keys stand on the display's own bottom edge");
        return;
    }
    m_scriptAsked = true;
    QDBusConnection bus = QDBusConnection::sessionBus();
    bus.registerObject(kPath, this, QDBusConnection::ExportScriptableSlots);
    if (!bus.registerService(kService)) {
        qWarning("Another program has the Keyboard's name on the session bus; floating keys stand on the display's own bottom edge");
        return;
    }
    // Kadunce, when it is running, speaks as KWin.
    bus.connect(kadunceService(),
                QStringLiteral("/Kadunce"),
                kKadunce,
                QStringLiteral("typingLineMoved"),
                this,
                SLOT(onTypingLine(QString, double, double, double, double)));
    bus.connect(kadunceService(), QStringLiteral("/Kadunce"), kKadunce, QStringLiteral("workScrolled"), this, SLOT(onWorkScrolled()));

    // A name for this run: a Keyboard that was killed leaves its script in
    // KWin, and KWin loads no second one by the same name.
    m_scriptName = QStringLiteral("shuffle-keyboard-seat-%1").arg(QCoreApplication::applicationPid());
    auto *loading = new QDBusPendingCallWatcher(bus.asyncCall(scripting(QStringLiteral("loadScript"), {file, m_scriptName})), this);
    connect(loading, &QDBusPendingCallWatcher::finished, this, [](QDBusPendingCallWatcher *call) {
        call->deleteLater();
        const QDBusPendingReply<int> id = *call;
        if (id.isError() || id.value() < 0) {
            qWarning("KWin did not load the Keyboard's seat script; floating keys stand on the display's own bottom edge");
            return;
        }
        QDBusConnection::sessionBus().asyncCall(QDBusMessage::createMethodCall(kKWin,
                                                                               QStringLiteral("/Scripting/Script%1").arg(id.value()),
                                                                               QStringLiteral("org.kde.kwin.Script"),
                                                                               QStringLiteral("run")));
    });
}

void KeysSeat::stopScript()
{
    // Sent and not waited on: KWin may be waiting on this process to go.
    if (!m_scriptName.isEmpty()) {
        QDBusConnection::sessionBus().send(scripting(QStringLiteral("unloadScript"), {m_scriptName}));
    }
}

void KeysSeat::onTypingLine(const QString &output, double x, double y, double width, double height)
{
    if (output == this->output() && std::isfinite(x) && std::isfinite(y) && std::isfinite(width) && std::isfinite(height) && height > 0) {
        Q_EMIT typingLine(QRectF(x, y, width, height));
    }
}

void KeysSeat::onWorkScrolled()
{
    Q_EMIT workScrolled();
}

#include "moc_keysseat.cpp"
