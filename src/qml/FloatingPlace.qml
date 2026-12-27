/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// Where floating keys go and how big they are, as sums alone: it draws and
// moves nothing. Every place is the card's top left corner on one display.
QtObject {
    id: root

    property FloatingLook look: FloatingLook {}
    property real screenWidth: 0
    property real screenHeight: 0
    // Logical pixels to the millimetre; 0 if the display does not say.
    property real pixelDensity: 0
    readonly property real density: pixelDensity > 0 && isFinite(pixelDensity) ? pixelDensity : look.assumedDensity

    readonly property real totalUnits: 12.5
    readonly property real phoneUnits: 10
    readonly property real largestKey: largestIn(screenWidth - look.sideMargin * 2,
                                                 screenHeight - look.topMargin - look.bottomMargin,
                                                 look.largestKeyMm * density, false)
    readonly property real smallestKey: Math.min(look.smallestKeyMm * density, largestKey)

    function share(rule: var, key: real): real {
        return Math.max(rule[0], Math.min(key * rule[1], rule[2]));
    }
    function keyWithin(key: real, phone: bool): real {
        return phone ? Math.max(look.phoneSmallestMm * density, Math.min(key, look.phoneLargestMm * density))
                     : Math.max(smallestKey, Math.min(key, largestKey));
    }
    function keyForMm(mm: real): real {
        return keyWithin(mm * density, false);
    }
    readonly property real phoneKey: keyWithin(look.phoneKeyMm * density, true)

    // The card for keys of one height, in one layout or the other. unit is
    // how wide a character key is.
    function card(key: real, phone: bool): var {
        if (phone) {
            const gap = share(look.phoneGap, key), edge = share(look.phoneEdge, key), strip = share(look.strip, key);
            const unit = key * look.phoneShape;
            return {
                key: key, unit: unit, phone: true, gap: gap, edge: edge, strip: strip,
                width: phoneUnits * (unit + gap) - gap + edge * 2,
                height: key * 4 + gap * 3 + strip + edge
            };
        }
        const gap = share(look.gap, key), edge = share(look.edge, key), strip = share(look.strip, key);
        return {
            key: key, unit: key, phone: false, gap: gap, edge: edge, strip: strip,
            width: totalUnits * (key + gap) - gap + edge * 2,
            height: key * 4 + gap * 3 + strip + edge
        };
    }

    // The largest key, up to the one given, whose card fits in that room.
    function largestIn(width: real, height: real, most: real, phone: bool): real {
        const fits = key => {
            const size = card(key, phone);
            return size.width <= width && size.height <= height;
        };
        if (fits(most)) {
            return most;
        }
        let least = 0;
        for (let i = 0; i < 30; ++i) {
            const middle = (least + most) / 2;
            if (fits(middle)) least = middle;
            else most = middle;
        }
        return least;
    }

    // The nearest place wholly on the display.
    function within(x: real, y: real, card: var, tight: bool): point {
        const right = screenWidth - card.width - look.sideMargin;
        const bottom = screenHeight - card.height - (tight ? look.tightBottomMargin : look.bottomMargin);
        return Qt.point(Math.max(look.sideMargin, Math.min(x, right)),
                        Math.max(look.topMargin, Math.min(y, bottom)));
    }

    // Where keys nobody has placed yet stand.
    function first(card: var): point {
        return within((screenWidth - card.width) / 2, screenHeight - look.firstBottomMargin - card.height, card, false);
    }

    // A place as it is kept: its middle and its bottom edge as shares of the
    // display and the key in mm, so it holds where the display's scale changes.
    function kept(x: real, y: real, card: var): var {
        return {
            middle: (x + card.width / 2) / screenWidth,
            bottom: (y + card.height) / screenHeight,
            keyMm: card.key / density,
            phone: card.phone
        };
    }
    // Null for anything that is not one.
    function fromKept(place: var): var {
        if (!place || !isFinite(place.middle) || !isFinite(place.bottom) || !(place.keyMm > 0) || !isFinite(place.keyMm)) {
            return null;
        }
        // Wide keys left smaller than they now go are a phone's.
        const phone = place.phone === true || place.keyMm * density < smallestKey - 1;
        const size = card(keyWithin(place.keyMm * density, phone), phone);
        const at = within(place.middle * screenWidth - size.width / 2, place.bottom * screenHeight - size.height, size, true);
        return { x: at.x, y: at.y, key: size.key, phone: phone };
    }

    // The part of the display the line typed on needs: round the cursor, not
    // the whole line, so narrow keys can stand beside it.
    function covers(x: real, y: real, card: var, line: rect): bool {
        return x < line.x + line.width + look.lineAfter && x + card.width > line.x - look.lineBefore
            && y < line.y + line.height + look.lineClear && y + card.height > line.y - look.lineClear;
    }

    // Where the keys step to so the line shows, or null to stay: the nearest
    // of above, below, before and after it. A move sideways counts for more,
    // since the hands have to follow it, and so does lying over the dock.
    function aside(x: real, y: real, card: var, line: rect): var {
        const base = within(x, y, card, true);
        if (!covers(base.x, base.y, card, line)) {
            return null;
        }
        const places = [];
        const consider = (toX, toY, weight) => {
            const at = within(toX, toY, card, true);
            if (Math.abs(at.x - toX) > 0.5 || Math.abs(at.y - toY) > 0.5) {
                return;
            }
            const overDock = toY + card.height > screenHeight - look.dockBand ? 60 : 0;
            places.push({ x: toX, y: toY, cost: (Math.abs(toX - base.x) + Math.abs(toY - base.y)) * weight + overDock });
        };
        consider(base.x, line.y - look.lineClear - card.height, 1);
        consider(base.x, line.y + line.height + look.lineClear, 1);
        consider(line.x - look.lineBefore - card.width, base.y, 1.3);
        consider(line.x + line.width + look.lineAfter, base.y, 1.3);
        if (places.length === 0) {
            return null;
        }
        places.sort((a, b) => a.cost - b.cost);
        return Qt.point(places[0].x, places[0].y);
    }

    // The key and the layout after a corner has been pulled: outward and up
    // is bigger. Where the wide keys get too small they give way to a phone's.
    function pulled(from: var, dx: real, dy: real, leftCorner: bool, phoneNow: bool): var {
        const out = leftCorner ? -dx : dx;
        const width = from.width + (out - dy * totalUnits / 4 * 0.9) * 0.56;
        const most = card(look.phoneLargestMm * density, true).width, least = card(smallestKey, false).width;
        const phone = width < most + (least - most) * (phoneNow ? look.phoneOut : look.phoneIn);
        const largest = phone ? look.phoneLargestMm * density : largestKey;
        return { key: keyWithin(largestIn(width, Infinity, largest, phone), phone), phone: phone };
    }

    // The largest key a card can have with its foot standing still.
    function largestAbove(bottom: real): real {
        return Math.max(smallestKey, largestIn(screenWidth - look.sideMargin * 2, bottom - look.topMargin, largestKey, false));
    }
    // Where a card starts whose corner is pulled: the one across from it
    // stands still at that x until the pulled one meets the display's side,
    // and from there the card grows the other way.
    function grownFrom(still: real, width: real, leftCorner: bool): real {
        return leftCorner ? Math.max(look.sideMargin, still - width)
                          : Math.max(look.sideMargin, Math.min(still, screenWidth - look.sideMargin - width));
    }

    function docks(y: real, card: var, handY: real): bool {
        return y + card.height > screenHeight + look.dockPast || handY > screenHeight - look.dockHand;
    }
}
