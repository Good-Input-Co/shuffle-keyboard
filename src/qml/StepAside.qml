/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// When floating keys may step aside for the line typed on. Where the person
// put them they stay: only as they come up, before a hand is on them or on the
// work, may they make way for the field that asked for them. Keys nobody has
// placed on this display yet make way at any time.
QtObject {
    id: root

    // A hand is on the keys, so they do not move.
    property bool hands: false
    property int afterTyping: 0
    // The person has put them somewhere on this display.
    property bool placed: false
    // They have just come up, and nobody has touched them or scrolled.
    property bool fresh: false
    readonly property bool may: !placed || fresh

    // Now, from home or from where they stand.
    signal step(bool fromHome)

    function cameUp(placed: bool) {
        root.placed = placed;
        root.fresh = true;
    }
    function put() {
        root.placed = true;
        root.fresh = false;
        soon.stop();
    }
    function lineMoved(first: bool) {
        if (!root.may) return;
        // The first since the keys came up is why they came up.
        if (first) root.step(true);
        else soon.wait(root.afterTyping);
    }
    function workScrolled() {
        root.fresh = false;
    }
    function scrollEnded() {
        if (root.may) root.step(false);
    }
    function wentAway() {
        soon.stop();
    }
    onHandsChanged: if (hands) fresh = false

    readonly property Timer soon: Timer {
        function wait(ms: int) {
            interval = ms;
            restart();
        }
        onTriggered: {
            if (!root.may) return;
            if (root.hands) wait(200);
            else root.step(false);
        }
    }
}
