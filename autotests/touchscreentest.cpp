/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "touchscreen.h"

#include <QTemporaryDir>
#include <QTest>

// Whether the computer has a touchscreen, by udev's record of its devices.
class TouchscreenTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void testRecord()
    {
        QTemporaryDir record;
        const auto write = [&record](const char *name, const QByteArray &text) {
            QFile file(record.filePath(QString::fromLatin1(name)));
            QVERIFY(file.open(QIODevice::WriteOnly));
            file.write(text);
        };
        QVERIFY(!noTouchscreen(record.filePath(QStringLiteral("missing"))));
        QVERIFY(!noTouchscreen(record.path()));
        write("c13:64", "E:ID_INPUT=1\nE:ID_INPUT_MOUSE=1\n");
        write("c226:0", "E:ID_INPUT_TOUCHSCREEN=1\n");
        QVERIFY(noTouchscreen(record.path()));
        write("c13:65", "E:ID_INPUT=1\nE:ID_INPUT_TOUCHSCREEN=1\n");
        QVERIFY(!noTouchscreen(record.path()));
    }

    // Which display each touchscreen is, as KWin ties them.
    void testDisplays()
    {
        const DisplaySize monitor{QStringLiteral("DP-1"), QSizeF(608, 405)};
        const DisplaySize own{QStringLiteral("eDP-1"), QSizeF(288.4, 180.2)};
        const Touchscreen panel{QSizeF(288, 180), {}};
        const Touchscreen odd{QSizeF(250, 150), {}};
        const Touchscreen touchMonitor{QSizeF(608, 405), {}};
        const Touchscreen tablet{QSizeF(284, 187.636), {}};
        const Touchscreen roughlyMonitor{QSizeF(596, 420), {}};
        const Touchscreen turnedMonitor{QSizeF(405, 608), {}};
        const Touchscreen tied{QSizeF(250, 150), QStringLiteral("DP-1")};
        const Touchscreen tiedToGone{QSizeF(608, 405), QStringLiteral("DP-9")};
        const QStringList dp{QStringLiteral("DP-1")};
        const QStringList edp{QStringLiteral("eDP-1")};

        QCOMPARE(touchDisplays({monitor, own}, {}), QStringList());
        QCOMPARE(touchDisplays({}, {panel}), QStringList());
        QCOMPARE(touchDisplays({monitor, own}, {panel}), edp);
        QCOMPARE(touchDisplays({monitor, own}, {odd}), edp);
        QCOMPARE(touchDisplays({monitor, own}, {Touchscreen()}), edp);
        QCOMPARE(touchDisplays({monitor, own}, {touchMonitor}), dp);
        QCOMPARE(touchDisplays({monitor, own}, {tied}), dp);
        QCOMPARE(touchDisplays({monitor, own}, {tiedToGone}), dp);
        QCOMPARE(touchDisplays({monitor}, {Touchscreen()}), dp);
        QCOMPARE(touchDisplays({monitor}, {roughlyMonitor}), dp);
        QCOMPARE(touchDisplays({monitor}, {turnedMonitor}), dp);
        // A tablet's panel, as one really tells of itself, beside a monitor
        // and with the tablet's own display off.
        QCOMPARE(touchDisplays({monitor, own}, {tablet}), edp);
        QCOMPARE(touchDisplays({monitor}, {tablet}), QStringList());
        QCOMPARE(touchDisplays({monitor, own}, {panel, touchMonitor, panel}), edp + dp);
    }
};

QTEST_GUILESS_MAIN(TouchscreenTest)

#include "touchscreentest.moc"
