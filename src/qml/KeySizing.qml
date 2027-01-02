/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// How big the card and its keys are on one screen. The card is 44% of the
// screen's height wherever that gives keys at least 16 mm tall, which holds
// on a 13-inch tablet. On a smaller screen it grows until the keys reach
// 16 mm, but never past the size at which twelve and a half square keys still
// fit across, so it never takes room the keys cannot use. A bigger screen gets
// the card a 13-inch tablet has, at the same real size, in the middle of its
// bottom edge: hands are no bigger there. A screen that does not say how big it
// is keeps 44%, up to that tablet's card in logical pixels.
QtObject {
    property real screenWidth: 0
    property real screenHeight: 0
    // Logical pixels to the millimetre, as the screen reports it; 0 if it
    // does not.
    property real pixelDensity: 0
    property real totalUnits: 12.5

    readonly property int heightPercent: 44
    readonly property real minimumKeyMm: 16
    // The card on the 13-inch tablet it was made for.
    readonly property size largestMm: Qt.size(284, 80)
    readonly property size largest: pixelDensity > 0 && isFinite(pixelDensity)
        ? Qt.size(Math.round(largestMm.width * pixelDensity), Math.round(largestMm.height * pixelDensity)) : Qt.size(1260, 352)
    readonly property real leastGutter: 10
    readonly property real cardWidth: Math.max(0, Math.min(screenWidth - leastGutter * 2, largest.width))
    // Even on both sides, and whole, as the glass and the input region are.
    readonly property real sideGutter: Math.max(leastGutter, Math.floor((screenWidth - cardWidth) / 2))
    readonly property real topStrip: 26

    // What the card has to itself, which on a tablet is the whole screen.
    readonly property real ownWidth: screenWidth - (sideGutter - leastGutter) * 2
    readonly property real keyGap: Math.max(5, Math.min(10, ownWidth * 0.0062))
    readonly property real outerGap: Math.max(6, Math.min(12, ownWidth * 0.007))
    // The widest a character key can be and still fit across the card.
    readonly property real widthUnit: (screenWidth - sideGutter * 2 - outerGap * 2 + keyGap) / totalUnits - keyGap
    readonly property real chrome: topStrip + keyGap * 3 + outerGap
    readonly property real share: Math.min(Math.round(screenHeight * heightPercent / 100), largest.height)
    readonly property real shareRowHeight: (share - chrome) / 4
    readonly property real minimumRowHeight: pixelDensity > 0 && isFinite(pixelDensity)
        ? Math.min(minimumKeyMm * pixelDensity, widthUnit) : 0

    readonly property real rowHeight: Math.max(shareRowHeight, minimumRowHeight)
    readonly property real panelHeight: rowHeight > shareRowHeight
        ? Math.round(rowHeight * 4 + chrome) : share
    // A character key is as wide as it is tall unless a row of them would
    // not fit inside the card, when they all narrow together.
    readonly property real keyUnitWidth: Math.max(1, Math.min(rowHeight, widthUnit))
}
