/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <QString>
#include <QTextBoundaryFinder>

// How many places a cursor stops at going back through this text. An emoji or
// a letter with its accent is one, however many characters it is written with.
inline int cursorSteps(const QString &text)
{
    QTextBoundaryFinder finder(QTextBoundaryFinder::Grapheme, text);
    int steps = 0;
    while (finder.toNextBoundary() > 0) {
        ++steps;
    }
    return steps;
}

// Where the cursor stands after that many steps back from the text's end.
inline int stepsBack(const QString &text, int steps)
{
    QTextBoundaryFinder finder(QTextBoundaryFinder::Grapheme, text);
    finder.toEnd();
    while (steps-- > 0 && finder.toPreviousBoundary() > 0) { }
    return std::max(0, int(finder.position()));
}
