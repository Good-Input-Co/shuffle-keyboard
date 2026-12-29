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
            for (const mm of [look.smallestKeyMm, look.fullKeyMm, 100]) {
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
            const card = tablet.card(tablet.smallestKey);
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
            const card = tablet.card(tablet.smallestKey);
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
            const from = tablet.card(60, false);
            fuzzyCompare(tablet.pulled(from, 0, 0, false, false).key, 60, 0.01);
            verify(tablet.pulled(from, 60, 0, false, false).key > 60);
            verify(tablet.pulled(from, -60, 0, true, false).key > 60);
            verify(tablet.pulled(from, -60, 0, false, false).key < 60);
            fuzzyCompare(tablet.pulled(from, 9000, 0, false, false).key, tablet.largestKey, 0.01);
        }

        // Pulled in past the smallest, the wide keys give way to a phone's,
        // and a hand that rests on the border doesn't turn them back.
        function test_pulledInTheyBecomeAPhones_data() {
            return [{ tag: "tablet", place: tablet }, { tag: "monitor", place: monitor }];
        }
        function test_pulledInTheyBecomeAPhones(data) {
            const place = data.place, from = place.card(place.smallestKey, false);
            let phone = false, turned = 0;
            for (let dx = 0; dx > -1200; dx -= 5) {
                const to = place.pulled(from, dx, 0, false, phone);
                if (to.phone !== phone) {
                    ++turned;
                    verify(place.pulled(from, dx + 20, 0, false, true).phone);
                }
                phone = to.phone;
                if (!phone) compare(to.key, place.smallestKey);
            }
            verify(phone);
            compare(turned, 1);
            for (let dx = -1200; dx <= 0; dx += 5) phone = place.pulled(from, dx, 0, false, phone).phone;
            verify(!phone);
        }
        function test_aPhonesKeysAreBigEnoughAndKept() {
            const card = tablet.card(tablet.phoneKey, true);
            verify((card.unit + card.gap) / tablet.density >= 8 && card.key / tablet.density >= 8);
            verify(card.width < tablet.card(tablet.smallestKey, false).width * 0.7);
            const back = tablet.fromKept(JSON.parse(JSON.stringify(tablet.kept(200, 150, card))));
            verify(back.phone);
            fuzzyCompare(back.key, card.key, 0.1);
            fuzzyCompare(back.x, 200, 0.5);
            // Wide keys left smaller than they now go come back as a phone's.
            verify(tablet.fromKept({ middle: 0.5, bottom: 0.9, keyMm: 9 }).phone);
            verify(!tablet.fromKept({ middle: 0.5, bottom: 0.9, keyMm: 11 }).phone);
        }

        // The corner across from the one pulled stands still until the pulled
        // one meets the display's side; the card always stays on the display.
        function test_theyGrowIntoTheRoomThereIs_data() {
            return [{ tag: "right, from the left side", left: false, still: 8, foot: 796 },
                    { tag: "right, from the middle", left: false, still: 640, foot: 796 },
                    { tag: "left, from the middle", left: true, still: 640, foot: 796 },
                    { tag: "left, high up", left: true, still: 1272, foot: 300, short: true }];
        }
        function test_theyGrowIntoTheRoomThereIs(data) {
            const largest = tablet.largestAbove(data.foot);
            for (const key of [tablet.smallestKey, 60, largest]) {
                const card = tablet.card(key);
                const x = tablet.grownFrom(data.still, card.width, data.left);
                verify(x >= look.sideMargin - 0.01 && x + card.width <= tablet.screenWidth - look.sideMargin + 0.01, x + " " + card.width);
                const room = data.left ? data.still - look.sideMargin : tablet.screenWidth - look.sideMargin - data.still;
                if (card.width <= room) {
                    fuzzyCompare(data.left ? x + card.width : x, data.still, 0.01);
                }
            }
            verify(data.foot - tablet.card(largest).height >= look.topMargin - 0.01);
            compare(largest < tablet.largestKey - 0.01, data.short === true);
        }

        // As wide as a 13-inch tablet, and never so on a desk's display.
        function test_theLargestFillATabletsWidth() {
            fuzzyCompare(tablet.card(tablet.largestKey).width, tablet.screenWidth - look.sideMargin * 2, 0.1);
        }

        function test_theyDockOnlyAtTheBottomEdge() {
            const card = tablet.card(60);
            verify(!tablet.docks(800 - card.height, card, 500));
            verify(tablet.docks(800 - card.height + look.dockPast + 1, card, 500));
            verify(tablet.docks(300, card, 799));
        }
    }
}
