/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include <QTest>

#include "textsteps.h"

class TextStepsTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void steps_data()
    {
        QTest::addColumn<QString>("text");
        QTest::addColumn<int>("steps");
        QTest::newRow("empty") << QString() << 0;
        QTest::newRow("letters") << QStringLiteral("abc") << 3;
        QTest::newRow("accent in one") << QStringLiteral("caf\u00e9") << 4;
        QTest::newRow("accent of its own") << QStringLiteral("cafe\u0301") << 4;
        QTest::newRow("emoji") << QStringLiteral("a\U0001F600b") << 3;
        QTest::newRow("skin tone") << QStringLiteral("\U0001F44D\U0001F3FD") << 1;
        QTest::newRow("family") << QStringLiteral("\U0001F468\u200D\U0001F469\u200D\U0001F467") << 1;
        QTest::newRow("flag") << QStringLiteral("\U0001F1FA\U0001F1F8!") << 2;
        QTest::newRow("line break") << QStringLiteral("a\nb") << 3;
    }
    void steps()
    {
        QFETCH(QString, text);
        QFETCH(int, steps);
        QCOMPARE(cursorSteps(text), steps);
        QCOMPARE(stepsBack(text, 0), text.size());
        QCOMPARE(stepsBack(text, steps), 0);
        QCOMPARE(stepsBack(text, steps + 3), 0);
    }
    void back()
    {
        QCOMPARE(stepsBack(QStringLiteral("a\U0001F600b"), 2), 1);
        QCOMPARE(stepsBack(QStringLiteral("cafe\u0301"), 1), 3);
    }
};

QTEST_GUILESS_MAIN(TextStepsTest)
#include "textstepstest.moc"
