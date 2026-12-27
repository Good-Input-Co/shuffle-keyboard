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
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QScreen>
#include <QStandardPaths>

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
    const auto displays = [this] {
        Q_EMIT seatChanged();
    };
    connect(qGuiApp, &QGuiApplication::screenAdded, this, displays);
    connect(qGuiApp, &QGuiApplication::screenRemoved, this, [this, displays](const QScreen *gone) {
        if (gone->name() == m_output) {
            m_output.clear();
        }
        displays();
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

bool KeysSeat::readSeat(const QString &told)
{
    const QJsonObject said = QJsonDocument::fromJson(told.toUtf8()).object();
    const QString output = said.value(QStringLiteral("output")).toString();
    const QSizeF whole(said.value(QStringLiteral("width")).toDouble(), said.value(QStringLiteral("height")).toDouble());
    const QPointF seat(said.value(QStringLiteral("x")).toDouble(-1), said.value(QStringLiteral("y")).toDouble(-1));
    // KWin seats a panel at the bottom centre of what the docks leave free.
    // Anything else is not a seat, and keys placed by it could be out of
    // reach.
    if (output.isEmpty() || output.size() > 128 || whole.width() < 100 || whole.height() < 100 || whole.width() > 32768 || whole.height() > 32768
        || seat.x() < whole.width() * 0.25 || seat.x() > whole.width() * 0.75 || seat.y() < whole.height() * 0.5 || seat.y() > whole.height() + 1) {
        return false;
    }
    if (output != m_output || whole != m_size || seat != m_seat) {
        m_output = output;
        m_size = whole;
        m_seat = seat;
        Q_EMIT seatChanged();
    }
    return true;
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
    const QString file = QStandardPaths::locate(QStandardPaths::GenericDataLocation, QStringLiteral("shuffle-keyboard/scripts/keys-seat.js"));
    if (file.isEmpty()) {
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
