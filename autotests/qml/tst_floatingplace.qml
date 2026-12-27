/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtTest
import "../../src/qml"

// Where floating keys stand, how big they get and where they step to
// (docs/KEYBOARD-CONTRACT.md § Floating keys).
Item {
    FloatingLook { id: look }
    // A 13.4-inch tablet at 200%, and a 27-inch monitor at 175%.
    FloatingPlace { id: tablet; look: look; screenWidth: 1280; screenHeight: 800; pixelDensity: 1280 / 288 }
    FloatingPlace { id: monitor; look: look; screenWidth: 2194; screenHeight: 1463; pixelDensity: 2194 / 596 }
    // A phone-narrow display, and one that does not say how big it is.
    FloatingPlace { id: narrow; look: look; screenWidth: 480; screenHeight: 700; pixelDensity: 6 }
    FloatingPlace { id: unknown; look: look; screenWidth: 1280; screenHeight: 800 }

    TestCase {
        name: "FloatingPlace"

        function inside(place, x, y, card) {
            return x >= 0 && y >= 0 && x + card.width <= place.screenWidth && y + card.height <= place.screenHeight;
        }

        function test_theyFitEveryDisplay_data() {
            return [{ tag: "tablet", place: tablet }, { tag: "monitor", place: monitor },
                    { tag: "narrow", place: narrow }, { tag: "unknown", place: unknown }];
        }
        function test_theyFitEveryDisplay(data) {
            for (const mm of [look.smallKeyMm, look.fullKeyMm, 100]) {
                const card = data.place.card(data.place.keyForMm(mm));
                const at = data.place.first(card);
                verify(inside(data.place, at.x, at.y, card), data.tag + " " + mm);
            }
        }

        function test_neverCarriedOffTheDisplay() {
            const card = tablet.card(60);
            for (const from of [Qt.point(-900, -900), Qt.point(5000, 5000)]) {
                const at = tablet.within(from.x, from.y, card, true);
                verify(inside(tablet, at.x, at.y, card));
            }
        }

        function test_aPlaceIsKeptAndFoundAgain() {
            const card = tablet.card(50);
            const kept = JSON.parse(JSON.stringify(tablet.kept(200, 150, card)));
            const back = tablet.fromKept(kept);
            fuzzyCompare(back.x, 200, 0.5);
            fuzzyCompare(back.y, 150, 0.5);
            fuzzyCompare(back.key, 50, 0.1);
        }

        // Written by hand, by an older Keyboard, or cut short.
        function test_aBadPlaceIsNoPlace_data() {
            return [{ tag: "nothing", kept: undefined }, { tag: "text", kept: "here" }, { tag: "empty", kept: {} },
                    { tag: "no size", kept: { middle: 0.5, bottom: 0.5, keyMm: 0 } },
                    { tag: "not numbers", kept: { middle: "a", bottom: "b", keyMm: "c" } }];
        }
        function test_aBadPlaceIsNoPlace(data) {
            verify(tablet.fromKept(data.kept) === null);
        }
        function test_aFarPlaceComesBackOntoTheDisplay() {
            const back = tablet.fromKept({ middle: 40, bottom: -3, keyMm: 900 });
            verify(inside(tablet, back.x, back.y, tablet.card(back.key)));
        }

        function test_theyStayWhereTheLineShows() {
            const card = tablet.card(60);
            verify(tablet.aside(200, 400, card, Qt.rect(300, 100, 64, 18)) === null);
        }

        function test_theyClearTheLine_data() {
            return [{ tag: "low", y: 600 }, { tag: "middle", y: 420 }, { tag: "high", y: 200 }];
        }
        function test_theyClearTheLine(data) {
            const card = tablet.card(tablet.keyForMm(look.smallKeyMm));
            const line = Qt.rect(400, data.y, 64, 18);
            const from = Qt.point(380, data.y - 60);
            verify(tablet.covers(from.x, from.y, card, line));
            const to = tablet.aside(from.x, from.y, card, line);
            verify(to !== null);
            verify(!tablet.covers(to.x, to.y, card, line));
            verify(inside(tablet, to.x, to.y, card));
        }

        // A password's line is told whole, so there is no beside it.
        function test_aWholeLineIsClearedAboveOrBelow() {
            const card = tablet.card(tablet.keyForMm(look.smallKeyMm));
            const line = Qt.rect(0, 420, 1280, 18);
            const to = tablet.aside(380, 380, card, line);
            verify(to !== null);
            compare(to.x, 380);
            verify(to.y + card.height <= line.y || to.y >= line.y + line.height);
        }

        function test_noRoomLeavesThemStanding() {
            const card = tablet.card(tablet.largestKey);
            verify(tablet.aside(8, 200, card, Qt.rect(0, 390, 1280, 18)) === null);
        }

        function test_aCornerPulledOutwardMakesThemBigger() {
            verify(tablet.pulled(50, 60, 0, false) > 50);
            verify(tablet.pulled(50, -60, 0, true) > 50);
            verify(tablet.pulled(50, -60, 0, false) < 50);
            compare(tablet.pulled(50, 9000, 0, false), tablet.largestKey);
            compare(tablet.pulled(50, -9000, 0, false), tablet.smallestKey);
        }

        function test_theyDockOnlyAtTheBottomEdge() {
            const card = tablet.card(60);
            verify(!tablet.docks(800 - card.height, card, 500));
            verify(tablet.docks(800 - card.height + look.dockPast + 1, card, 500));
            verify(tablet.docks(300, card, 799));
        }
    }
}
