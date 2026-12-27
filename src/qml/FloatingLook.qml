/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// Every number floating keys are drawn and placed by, in one place: change a
// size, a strength or a distance here and nowhere else. Lengths are logical
// pixels unless the name says mm.
QtObject {
    // ---- Sizes ----
    // A character key's side. Full is about what docked keys are on a 13-inch
    // tablet; the smallest can still be hit without looking; the largest fill a 13-inch tablet's
    // width, and no more than that on a desk's display.
    readonly property real fullKeyMm: 16.5
    // Where a mouse is all there is, and the display stands further off.
    readonly property real mouseKeyMm: 13.5
    readonly property real smallestKeyMm: 11
    readonly property real largestKeyMm: 21
    // Pulled in past the smallest they change to a phone's layout, ten keys
    // across, each taller than it is wide: a cap's height, and its width as a
    // share of that. The change is made this far from the one's width to the
    // other's going in, and from there going out, so it never flutters.
    readonly property real phoneKeyMm: 9.3
    readonly property real phoneSmallestMm: 8.3
    readonly property real phoneLargestMm: 11.5
    readonly property real phoneShape: 0.8
    readonly property real phoneIn: 0.35
    readonly property real phoneOut: 0.6
    // A display that does not say how big it is.
    readonly property real assumedDensity: 4.4

    // Keys smaller than this show the letter above the finger as well.
    readonly property real previewUnderMm: 13

    // The gap between keys, the edge round them and the strip above them, each
    // from the key's side: [least, share, most].
    readonly property var gap: [4, 0.108, 10]
    readonly property var edge: [6, 0.135, 10]
    readonly property var strip: [20, 0.35, 26]
    readonly property var phoneGap: [4, 0.12, 6]
    readonly property var phoneEdge: [6, 0.2, 9]
    readonly property real cardRadius: 12
    // A key's corner, likewise.
    readonly property var keyRadius: [6, 0.14, 10]

    // ---- Strengths, 0 to 1 ----
    // How solid the card is between the keys, and how solid each key is.
    readonly property real cardStrength: 0.58
    readonly property real keyStrength: 0.74
    readonly property real cardLine: 0.17
    readonly property real keyLine: 0.19
    // The key's label and its small second character.
    readonly property real labelStrength: 0.92
    readonly property real secondStrength: 0.8

    // ---- Keys on glass ----
    // Where Kadunce lays glass under the keys, each is a black keycap, cut as
    // the one in inputOS's mark: every share is of the key's side.
    readonly property real capRadius: 0.2273
    readonly property real capInset: 0.0536
    readonly property real capHairline: 0.0179
    // How solid the caps are, over dark glass and over light.
    readonly property real capOnDark: 0.5
    readonly property real capOnLight: 0.82
    // A cap pressed sinks into its well: narrower by this much of the key's
    // side at each edge, and lower by this much, as seen from above.
    readonly property real capSink: 0.045
    readonly property real capDrop: 0.016
    // Its light, on a key locked on.
    readonly property real capLamp: 0.085

    // Where they will stand if let go at the bottom edge.
    readonly property real landingStrength: 0.2
    readonly property real landingLine: 0.4

    // ---- Distances ----
    // From the display's sides, from a bar at its top, from its bottom edge,
    // and from the bottom edge the first time they are shown.
    readonly property real sideMargin: 8
    readonly property real topMargin: 32
    readonly property real bottomMargin: 8
    readonly property real tightBottomMargin: 4
    readonly property real firstBottomMargin: 62
    // How far above the card the strip can be taken hold of, and how wide the
    // corners that resize are.
    readonly property real grabAbove: 10
    readonly property real cornerWidth: 48
    // A press moves nothing until the hand has come this far.
    readonly property real carrySlop: 6
    // Docked keys come free once lifted this far; carried ones dock when let
    // go this far past the bottom edge, or with the hand this near it.
    readonly property real liftToFloat: 24
    readonly property real dockPast: 24
    readonly property real dockHand: 40
    // The line typed on is kept clear by this much above and below, and this
    // much before and after the cursor. The dock's part of the display counts
    // against a place that covers it.
    readonly property real lineClear: 12
    readonly property real lineBefore: 70
    readonly property real lineAfter: 320
    readonly property real dockBand: 54
    // How far they rise as they appear.
    readonly property real rise: 18

    // ---- Times, in ms at Plasma's default speed ----
    readonly property int stepAside: 280
    // After the last key, a carry or a scroll, before they step aside.
    readonly property int asideAfterTyping: 420
    readonly property int asideAfterCarry: 500
    readonly property int restAfterScroll: 420
    readonly property int doubleTap: 380
    // A cap goes down as fast as it is hit and springs back past its rest by
    // a little. The quickest tap still shows for this long.
    readonly property int capDown: 35
    readonly property int capUp: 240
    readonly property real capSpring: 1.9
    readonly property int capShown: 70
    // The keys of a layout just changed to come up over this.
    readonly property int phoneChange: 160

    // ---- The hint that docked keys lift ----
    // The strip's line brightens, widens and rises this far, so many times,
    // the first few times the keys are up and until they are lifted once.
    readonly property int liftHints: 3
    readonly property int hintAfter: 600
    readonly property int hintBeats: 2
    readonly property int hintUp: 260
    readonly property int hintDown: 460
    readonly property real hintRise: 7
    readonly property real hintWidth: 76
}
