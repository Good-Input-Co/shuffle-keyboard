// SPDX-FileCopyrightText: 2026 Shuffle Project
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import QtTest
import "../../src/qml/Standing.js" as Standing

// Whether the keys float on a display, or are docked there.
TestCase {
    name: "Standing"

    function about(more) {
        return Object.assign({ greeter: false, touch: false, anyTouch: true, kept: "", oldFloats: false, oldChosen: false }, more);
    }

    function test_unchosen() {
        verify(Standing.floats("DP-1", about()));
        verify(!Standing.floats("eDP-1", about({ touch: true })));
        verify(Standing.floats("DP-1", about({ anyTouch: false })));
        verify(!Standing.floats("DP-1", about({ greeter: true })));
        verify(Standing.floats("DP-1", about({ greeter: true, kept: Standing.keep("", "DP-1", true) })));
    }

    function test_each_display_keeps_its_own() {
        let kept = Standing.keep("", "DP-1", false);
        verify(!Standing.floats("DP-1", about({ kept: kept })));
        verify(Standing.floats("DP-2", about({ kept: kept })));
        kept = Standing.keep(kept, "eDP-1", true);
        verify(Standing.floats("eDP-1", about({ kept: kept, touch: true })));
        verify(!Standing.floats("DP-1", about({ kept: kept })));
    }

    function test_the_one_choice_there_used_to_be() {
        verify(!Standing.floats("eDP-1", about({ touch: true, oldFloats: true, oldChosen: true })));
        verify(Standing.floats("DP-1", about({ oldFloats: true, oldChosen: true })));
        verify(Standing.floats("DP-1", about({ oldChosen: true })));
        verify(!Standing.floats("DP-1", about({ oldChosen: true, anyTouch: false })));
        const kept = Standing.keep("", "eDP-1", false);
        verify(!Standing.floats("eDP-1", about({ touch: true, oldFloats: true, kept: kept })));
    }

    function test_a_damaged_record_is_none() {
        for (const kept of ["{", "[]", "3", "null", "{\"DP-1\":\"no\"}"]) {
            verify(Standing.floats("DP-1", about({ kept: kept })), kept);
            compare(JSON.parse(Standing.keep(kept, "DP-1", false))["DP-1"], false);
        }
    }
}
