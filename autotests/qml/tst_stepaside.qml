/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtTest
import "../../src/qml"

// When floating keys may step aside for the line typed on
// (docs/KEYBOARD-CONTRACT.md § Floating keys).
Item {
    StepAside { id: aside; afterTyping: 20 }
    SignalSpy { id: steps; target: aside; signalName: "step" }

    TestCase {
        name: "StepAside"

        function init() {
            aside.hands = false;
            aside.wentAway();
            steps.clear();
        }
        function press() {
            aside.hands = true;
            aside.hands = false;
        }
        function typed(lines) {
            for (let i = 0; i < lines; ++i) {
                press();
                aside.lineMoved(false);
                wait(40);
            }
        }

        function test_placedKeysStayWhileLinesAreTyped() {
            aside.cameUp(true);
            typed(4);
            compare(steps.count, 0);
        }
        function test_keysPutDownOnTheLineStay() {
            aside.cameUp(false);
            aside.lineMoved(true);
            compare(steps.count, 1);
            aside.hands = true;
            aside.put();
            aside.hands = false;
            typed(2);
            aside.workScrolled();
            aside.scrollEnded();
            // The field hands over to the next with the keys up.
            aside.lineMoved(true);
            wait(40);
            compare(steps.count, 1);
        }
        // Someone who takes hold before the wait is over has them.
        function test_aHandEndsTheWait() {
            aside.cameUp(true);
            aside.lineMoved(false);
            press();
            wait(40);
            compare(steps.count, 0);
        }
        function test_placedKeysComeUpClearOfTheField() {
            aside.cameUp(true);
            aside.lineMoved(true);
            compare(steps.count, 1);
            compare(steps.signalArguments[0][0], true);
            // An application that says where its cursor is in two goes.
            aside.lineMoved(false);
            tryCompare(steps, "count", 2);
            compare(steps.signalArguments[1][0], false);
        }
        function test_scrollingPlacedKeysStay() {
            aside.cameUp(true);
            aside.workScrolled();
            aside.scrollEnded();
            compare(steps.count, 0);
        }
        function test_keysNeverPlacedFollowTheLine() {
            aside.cameUp(false);
            typed(2);
            compare(steps.count, 2);
            aside.workScrolled();
            aside.scrollEnded();
            compare(steps.count, 3);
        }
    }
}
