/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtTest
import "../../src/qml"

// Keys on glass read whatever the work beneath (docs/KEYBOARD-CONTRACT.md
// § Floating keys).
Item {
    FloatingLook { id: look }
    KeysPalette { id: dark }
    KeyCap { id: cap; width: 60; height: 60; label: "a"; colours: dark; pane: look.keyStrength; capLook: look }
    KeyCap { id: small; width: 34; height: 34; label: "a"; colours: dark; pane: look.keyStrength; capLook: look }
    KeyCap { id: plain; width: 60; height: 60; label: "a"; colours: dark; pane: look.keyStrength }

    TestCase {
        name: "KeyCap"

        function light(part) { return part <= 0.04045 ? part / 12.92 : Math.pow((part + 0.055) / 1.055, 2.4); }
        function luminance(c) { return 0.2126 * light(c.r) + 0.7152 * light(c.g) + 0.0722 * light(c.b); }
        function contrast(ink, ground) {
            const a = luminance(ink), b = luminance(ground);
            return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
        }

        // The brightest each glass gets, over a white page.
        function test_labelsReadOnEitherGlass_data() {
            const rows = [];
            for (const style of ["black", "clear", "solid"])
                rows.push({ tag: style + " on dark", style: style, onLight: false, glass: "#4D4D4D" },
                          { tag: style + " on light", style: style, onLight: true, glass: "#F0F0F0" });
            return rows;
        }
        function test_labelsReadOnEitherGlass(data) {
            cap.onLight = data.onLight;
            cap.capStyle = data.style;
            for (const state of ["rest", "held", "active", "locked", "emphasised"]) {
                cap.touched = state === "held";
                cap.active = state === "active";
                cap.locked = state === "locked";
                cap.emphasised = state === "emphasised";
                for (const face of [cap.capTop, cap.capFoot])
                    verify(contrast(cap.ink, Qt.tint(data.glass, face)) >= 4.5, state);
            }
            cap.touched = cap.active = cap.locked = cap.emphasised = false;
        }

        // Down at the touch, back when let go, and down for as long as it is
        // in force. The quickest tap still shows.
        function test_aCapGoesDownAndComesBack() {
            cap.capStyle = "black";
            compare(cap.travel, 0);
            cap.down = true;
            cap.down = false;
            verify(cap.sunk);
            tryCompare(cap, "travel", 1, 60);
            tryCompare(cap, "sunk", false, 200);
            tryCompare(cap, "travel", 0, 500);
            cap.active = true;
            tryCompare(cap, "travel", 1, 100);
            cap.active = false;
            tryCompare(cap, "travel", 0, 500);
            plain.down = true;
            compare(plain.travel, 0);
            plain.down = false;
        }

        // The one shape at every size.
        function test_aCapKeepsItsProportions() {
            fuzzyCompare(cap.radius / cap.height, small.radius / small.height, 0.001);
            verify(plain.radius < cap.radius);
        }
    }
}
