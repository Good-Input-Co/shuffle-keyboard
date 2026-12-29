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
};

QTEST_GUILESS_MAIN(TouchscreenTest)

#include "touchscreentest.moc"
