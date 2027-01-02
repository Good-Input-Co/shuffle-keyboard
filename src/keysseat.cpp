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
#include <memory>
#include <utility>

namespace
{
const QString kKWin = QStringLiteral("org.kde.KWin");
const QString kService = QStringLiteral("org.shuffle.Keyboard");
const QString kPath = QStringLiteral("/Keys");
const QString kInputDevices = QStringLiteral("/org/kde/KWin/InputDevice");
const QString kInputDeviceManager = QStringLiteral("org.kde.KWin.InputDeviceManager");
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
        if (gone->name() == m_display) {
            m_display.clear();
        }
        displayChanged();
    });

    // Until KWin has said what its touchscreens are, or where it does not.
    if (!greeter() && !noTouchscreen()) {
        m_touchscreens = {Touchscreen()};
    }
    findTouchDisplays();
    if (!greeter()) {
        QDBusConnection bus = QDBusConnection::sessionBus();
        for (const auto &change : {QStringLiteral("deviceAdded"), QStringLiteral("deviceRemoved")}) {
            bus.connect(kKWin, kInputDevices, kInputDeviceManager, change, this, SLOT(askTouchscreens()));
        }
        askTouchscreens();
    }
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
    if (m_display.isEmpty()) {
        Q_EMIT seatChanged();
    }
}

QString KeysSeat::display() const
{
    return m_display.isEmpty() ? m_fallbackOutput : m_display;
}

bool KeysSeat::displaySaid() const
{
    return !m_display.isEmpty();
}

QStringList KeysSeat::touchDisplays() const
{
    return m_touchDisplays;
}

bool KeysSeat::hasTouchscreen() const
{
    return !m_touchscreens.isEmpty();
}

bool KeysSeat::greeter() const
{
    static const bool is = qEnvironmentVariable("XDG_SESSION_CLASS") == QLatin1String("greeter");
    return is;
}

bool KeysSeat::seatKnown() const
{
    return !m_output.isEmpty() && (m_display.isEmpty() || m_output == m_display);
}

QString KeysSeat::output() const
{
    return seatKnown() ? m_output : display();
}

bool KeysSeat::settled() const
{
    return seatKnown() || !m_scriptRuns;
}

QSizeF KeysSeat::size() const
{
    if (seatKnown()) {
        return m_size;
    }
    const QScreen *screen = screenNamed(display());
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
    if (seatKnown()) {
        return m_seat;
    }
    const QSizeF whole = size();
    return QPointF(whole.width() / 2, whole.height());
}

qreal KeysSeat::since() const
{
    return seatKnown() ? m_since : 0;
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
    if (output != m_output || size != m_size || seat != m_seat || output != m_display) {
        m_output = output;
        m_display = output;
        m_earlyDisplay.clear();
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
    if (!m_earlyDisplay.isEmpty() && screenNamed(m_earlyDisplay)) {
        m_display = std::exchange(m_earlyDisplay, QString());
    }
    if (!m_early.isEmpty()) {
        readSeat(QString(m_early));
    }
    findTouchDisplays();
    Q_EMIT seatChanged();
}

void KeysSeat::displayed(const QString &name)
{
    if (calledFromDBus() && !fromCompositor()) {
        sendErrorReply(QDBusError::AccessDenied);
        return;
    }
    m_earlyDisplay.clear();
    if (!screenNamed(name)) {
        // One that has just come: Qt hears of it in a moment.
        m_earlyDisplay = name.size() < 256 ? name : QString();
        return;
    }
    if (name != m_display) {
        m_display = name;
        Q_EMIT seatChanged();
    }
}

void KeysSeat::askTouchscreens()
{
    // Each answer belongs to the question before it: a device can come or go
    // while KWin is being asked.
    const int asked = ++m_touchAsked;
    const auto get = [](const QString &path, const QString &method, const QVariantList &arguments) {
        QDBusMessage message = QDBusMessage::createMethodCall(kKWin, path, QStringLiteral("org.freedesktop.DBus.Properties"), method);
        message.setArguments(arguments);
        return QDBusConnection::sessionBus().asyncCall(message);
    };
    auto *listing = new QDBusPendingCallWatcher(get(kInputDevices, QStringLiteral("Get"), {kInputDeviceManager, QStringLiteral("devicesSysNames")}), this);
    connect(listing, &QDBusPendingCallWatcher::finished, this, [this, asked, get](QDBusPendingCallWatcher *call) {
        call->deleteLater();
        const QDBusPendingReply<QVariant> names = *call;
        if (names.isError() || asked != m_touchAsked) {
            return;
        }
        struct Heard {
            QList<Touchscreen> touchscreens;
            qsizetype waiting = 0;
        };
        auto heard = std::make_shared<Heard>();
        // No device at all is a KWin that does not run them itself, as in a
        // window of another desktop; then udev's word stands.
        const QStringList devices = names.value().toStringList();
        heard->waiting = devices.size();
        for (const QString &device : devices) {
            auto *asking = new QDBusPendingCallWatcher(
                get(kInputDevices + QLatin1Char('/') + device, QStringLiteral("GetAll"), {QStringLiteral("org.kde.KWin.InputDevice")}),
                this);
            connect(asking, &QDBusPendingCallWatcher::finished, this, [this, asked, heard](QDBusPendingCallWatcher *call) {
                call->deleteLater();
                const QDBusPendingReply<QVariantMap> reply = *call;
                const QVariantMap about = reply.isError() ? QVariantMap() : reply.value();
                // One the person switched off touches nothing.
                if (about.value(QStringLiteral("touch")).toBool() && about.value(QStringLiteral("enabled"), true).toBool()) {
                    heard->touchscreens << Touchscreen{qdbus_cast<QSizeF>(about.value(QStringLiteral("size"))),
                                                       about.value(QStringLiteral("outputName")).toString()};
                }
                if (--heard->waiting == 0 && asked == m_touchAsked) {
                    hearTouchscreens(heard->touchscreens);
                }
            });
        }
    });
}

void KeysSeat::hearTouchscreens(const QList<Touchscreen> &touchscreens)
{
    const bool had = hasTouchscreen();
    m_touchscreens = touchscreens;
    if (had != hasTouchscreen()) {
        Q_EMIT hasTouchscreenChanged();
    }
    findTouchDisplays();
}

void KeysSeat::findTouchDisplays()
{
    QList<DisplaySize> displays;
    const auto screens = QGuiApplication::screens();
    for (const QScreen *screen : screens) {
        displays << DisplaySize{screen->name(), screen->physicalSize()};
    }
    const QStringList touched = ::touchDisplays(displays, m_touchscreens);
    if (touched != m_touchDisplays) {
        m_touchDisplays = touched;
        Q_EMIT touchDisplaysChanged();
    }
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
    connect(loading, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher *call) {
        call->deleteLater();
        const QDBusPendingReply<int> id = *call;
        if (id.isError() || id.value() < 0) {
            qWarning("KWin did not load the Keyboard's seat script; floating keys stand on the display's own bottom edge");
            return;
        }
        m_scriptRuns = true;
        Q_EMIT seatChanged();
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
