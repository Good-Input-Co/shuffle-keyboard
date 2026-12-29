/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "keysseat.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QGuiApplication>
#include <QScreen>
#include <QSignalSpy>
#include <QTest>

// A device as KWin puts it on the session bus.
class Device : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.kde.KWin.InputDevice")
    Q_PROPERTY(bool touch MEMBER touch CONSTANT)
    Q_PROPERTY(bool enabled MEMBER enabled CONSTANT)
    Q_PROPERTY(QSizeF size MEMBER size CONSTANT)
    Q_PROPERTY(QString outputName MEMBER outputName CONSTANT)

public:
    bool touch = false;
    bool enabled = true;
    QSizeF size;
    QString outputName;
};

class Devices : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.kde.KWin.InputDeviceManager")
    Q_PROPERTY(QStringList devicesSysNames MEMBER names CONSTANT)

public:
    QStringList names;

Q_SIGNALS:
    Q_SCRIPTABLE void deviceAdded(const QString &name);
    Q_SCRIPTABLE void deviceRemoved(const QString &name);
};

// Which display the keys are told they are on, and which can be touched,
// against a stand-in for KWin with a computer's own display and a monitor.
class KeysSeatTest : public QObject
{
    Q_OBJECT

private:
    Devices m_devices;
    Device m_mouse;
    Device m_panel;

    void say(const QDBusConnection &from, const QString &method, const QString &word)
    {
        QDBusMessage message =
            QDBusMessage::createMethodCall(QStringLiteral("org.shuffle.Keyboard"), QStringLiteral("/Keys"), QStringLiteral("org.shuffle.Keyboard"), method);
        message << word;
        from.asyncCall(message);
    }

private Q_SLOTS:
    void initTestCase()
    {
        QCOMPARE(QGuiApplication::screens().size(), 2);
        QDBusConnection bus = QDBusConnection::sessionBus();
        const QString path = QStringLiteral("/org/kde/KWin/InputDevice");
        const auto all = QDBusConnection::ExportAllProperties | QDBusConnection::ExportScriptableSignals;
        m_panel.touch = true;
        m_devices.names = {QStringLiteral("event0"), QStringLiteral("event1")};
        QVERIFY(bus.registerObject(path, &m_devices, all));
        QVERIFY(bus.registerObject(path + QStringLiteral("/event0"), &m_mouse, all));
        QVERIFY(bus.registerObject(path + QStringLiteral("/event1"), &m_panel, all));
        QVERIFY(bus.registerService(QStringLiteral("org.kde.KWin")));
    }

    // Tied by the person, told by KWin, and gone with its device.
    void touchscreens()
    {
        m_panel.outputName = QStringLiteral("DP-1");
        KeysSeat seat;
        QTRY_COMPARE(seat.touchDisplays(), QStringList{QStringLiteral("DP-1")});
        m_panel.outputName.clear();
        m_panel.size = QSizeF(1, 1);
        Q_EMIT m_devices.deviceAdded(QStringLiteral("event1"));
        QTRY_COMPARE(seat.touchDisplays(), QStringList{QStringLiteral("eDP-1")});
        QVERIFY(seat.hasTouchscreen());
        m_panel.enabled = false;
        Q_EMIT m_devices.deviceAdded(QStringLiteral("event1"));
        QTRY_COMPARE(seat.touchDisplays(), QStringList());
        QVERIFY(!seat.hasTouchscreen());
        m_panel.enabled = true;
        Q_EMIT m_devices.deviceAdded(QStringLiteral("event1"));
        QTRY_COMPARE(seat.touchDisplays(), QStringList{QStringLiteral("eDP-1")});
        m_devices.names = {QStringLiteral("event0")};
        Q_EMIT m_devices.deviceRemoved(QStringLiteral("event1"));
        QTRY_COMPARE(seat.touchDisplays(), QStringList());
    }

    void displays()
    {
        const QString own = QStringLiteral("eDP-1"), monitor = QStringLiteral("DP-1");
        KeysSeat seat;
        seat.setFallbackOutput(own);
        seat.setWanted(true);
        QSignalSpy changed(&seat, &KeysSeat::seatChanged);
        QCOMPARE(seat.display(), own);
        QVERIFY(!seat.displaySaid());

        say(QDBusConnection::sessionBus(), QStringLiteral("displayed"), monitor);
        QTRY_COMPARE(seat.display(), monitor);
        QVERIFY(seat.displaySaid());
        QCOMPARE(seat.size(), QSizeF(2000, 1300));

        // The panel's place there, and none of it once they are elsewhere.
        say(QDBusConnection::sessionBus(),
            QStringLiteral("seated"),
            QStringLiteral(R"({"output":"DP-1","x":1000,"y":1250,"width":2000,"height":1300,"at":0})"));
        QTRY_COMPARE(seat.seat(), QPointF(1000, 1250));
        say(QDBusConnection::sessionBus(), QStringLiteral("displayed"), own);
        QTRY_COMPARE(seat.display(), own);
        QCOMPARE(seat.output(), own);
        QCOMPARE(seat.size(), QSizeF(1200, 800));
        QCOMPARE(seat.seat(), QPointF(600, 800));

        // A display nobody has, and a program that is not KWin.
        changed.clear();
        say(QDBusConnection::sessionBus(), QStringLiteral("displayed"), QStringLiteral("HDMI-9"));
        const QDBusConnection stranger = QDBusConnection::connectToBus(QDBusConnection::SessionBus, QStringLiteral("stranger"));
        say(stranger, QStringLiteral("displayed"), monitor);
        QTest::qWait(200);
        QCOMPARE(seat.display(), own);
        QCOMPARE(changed.count(), 0);
    }
};

QTEST_MAIN(KeysSeatTest)

#include "keysseattest.moc"
