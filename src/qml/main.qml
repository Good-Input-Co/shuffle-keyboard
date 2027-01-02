pragma ComponentBehavior: Bound

/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.VirtualKeyboard
import org.kde.kirigami as Kirigami
import QtQuick.VirtualKeyboard.Settings

import org.shuffle.keyboard
import "KeyLanguages.js" as KeyLanguages
import "Standing.js" as Standing

InputPanelWindow {
    id: root

    // As tall as the card and one row more, for the accents that rise above
    // the top row, and no taller: a window the size of the screen, even a
    // transparent one, is composited whole on every frame the keys are up.
    // The card slides inside it, and the compositor places the panel by its
    // input region either way. As wide as the display it stands on
    // (InputPanelWindow::standingWidth). Floating keys are drawn on a surface
    // of their own, and this is only what that surface hangs from.
    standingDisplay: seat.displaySaid ? seat.display : ""
    width: root.floating ? 2 : root.standingWidth
    height: root.floating ? 2 : sizing.panelHeight + Math.ceil(sizing.rowHeight)
    color: "transparent"

    property bool precisionHeld: false

    // The keys' colours, from the Plasma style: dark unless it is light and
    // its text reads on it, and always dark at the sign-in screen.
    readonly property KeysPalette colours: KeysPalette {
        // Keycaps are black whatever the style.
        light: KeysTheme.light && !root.capped
        themeGround: KeysTheme.ground
        themeInk: KeysTheme.ink
        themeRaised: KeysTheme.raised
    }
    // The card's own colours, and what is drawn straight on it: the style's, or
    // on glass whichever way the glass has turned.
    readonly property KeysPalette below: KeysPalette {
        light: root.onGlass ? glass.light : KeysTheme.light
        themeGround: root.onGlass ? "#EEEEF4" : KeysTheme.ground
        themeInk: root.onGlass ? "#141414" : KeysTheme.ink
        themeRaised: KeysTheme.raised
    }
    // Docked keys are keycaps with or without glass; floating ones without it
    // are panes the work beneath shows through.
    readonly property bool capped: onGlass || !floating
    // On a plain card there is nothing to see through black glass.
    readonly property string capStyle: onGlass || PlasmaKeyboardSettings.keycaps === "clear" ? PlasmaKeyboardSettings.keycaps : "solid"
    // The keyboard is a card: Kadunce's gutter at either side, or more on a
    // screen bigger than a tablet's, rounded as a card is where it stands
    // free, flush with the screen's bottom edge and lying over the window above
    // it. Its top strip is kept clear for predictions, which come after 1.0;
    // the Hide key, not a handle, puts the keys away.
    readonly property real sideGutter: sizing.sideGutter
    readonly property real cardRadius: capped ? rowHeight * look.capRadius + keyGap * 0.9 : look.cardRadius
    readonly property real topStrip: floating ? floatCard.strip : sizing.topStrip

    // The card's height and its keys' size: 44% of the screen, more where that
    // would leave keys under 16 mm, and never more than on a 13-inch tablet
    // (KeySizing.qml).
    readonly property KeySizing sizing: KeySizing {
        screenWidth: root.standingWidth
        // The same display's: Qt's word for it comes a frame or more after
        // the keys are on another.
        screenHeight: seat.size.height
        pixelDensity: seat.pixelDensity
    }
    readonly property real keyGap: floating ? floatCard.gap : sizing.keyGap
    readonly property real outerGap: floating ? floatCard.edge : sizing.outerGap
    readonly property real panelHeight: floating ? floatCard.height : sizing.panelHeight
    readonly property real rowHeight: floating ? floatCard.key : sizing.rowHeight
    readonly property real keyUnitWidth: floating ? floatCard.unit : sizing.keyUnitWidth
    property int probeIndex: 0
    property int probeShortcutStep: 0
    property bool probeArmed: shuffleProbeDelay <= 0
    property bool probeTypingComplete: false

    readonly property bool precisionActive: precisionHeld
    readonly property int probeRepeat: shuffleProbeRepeat > 0 ? shuffleProbeRepeat : 1
    readonly property int probeLength: shuffleProbeText.length * probeRepeat

    // The keys that are on screen, so what they cover grows as they rise and
    // shrinks as they leave, and a card makes room at the pace the keys take
    // it rather than all at once. The keys rise only once the dock has let
    // its reservation go, so the compositor placing the panel again as this
    // changes finds the same bottom edge every time. Never quite empty, since
    // an empty region is no panel at all.
    interactiveRegion: root.floating ? root.noRegion : Qt.rect(root.sideGutter, root.height - root.panelHeight + Math.min(root.carry, root.panelHeight - 2),
                               root.width - root.sideGutter * 2, Math.max(2, root.panelHeight - root.carry))

    // ---- Floating ----
    // Floating keys lie over the apps, which keep their size and place: the
    // panel has no size of its own, so neither KWin nor Kadunce makes room for
    // it, and the dock stays. They are carried by the strip above them,
    // resized by its corners, docked by letting them go at the bottom edge and
    // lifted off it by the same strip.
    // On a display that can be touched they are docked, and on one that cannot,
    // where they are for a mouse, they float, until the person chooses there.
    // Asked where it is needed and not kept, or between two displays the keys
    // would go by one's name and the other's touch, and stand wrong a moment.
    function onTouch(): bool {
        return seat.touchDisplays.includes(seat.display);
    }
    readonly property bool floating: Standing.floats(seat.display, {
        greeter: seat.greeter, touch: root.onTouch(), anyTouch: seat.hasTouchscreen,
        kept: PlasmaKeyboardSettings.floatingOn,
        oldFloats: PlasmaKeyboardSettings.floatingKeys, oldChosen: PlasmaKeyboardSettings.standingChosen
    })
    readonly property real firstKey: place.keyForMm(root.onTouch() ? look.fullKeyMm : look.mouseKeyMm)
    // Outside the panel, so none of it: an empty mask would be all of it.
    readonly property rect noRegion: Qt.rect(-9, -9, 1, 1)
    readonly property FloatingLook look: FloatingLook {}
    readonly property FloatingPlace place: FloatingPlace {
        look: root.look
        screenWidth: seat.size.width
        screenHeight: seat.size.height
        pixelDensity: seat.pixelDensity
    }
    // The card's corner on its display, and the size of its keys. Where the
    // person left them is kept apart (floatHome), so keys that stepped aside
    // for a line go back the next time they come up.
    property real floatX: 0
    property real floatY: 0
    property real floatKey: 60
    // In a phone's layout, which only floating keys have.
    property bool floatPhone: false
    property var floatHome: null
    property string homeDisplay
    readonly property var floatCard: place.card(floatKey, floatPhone)
    // How far they are in: 0 put away, 1 at rest.
    readonly property real presence: 1 - Math.max(0, Math.min(1, carry / panelHeight))
    // The line being typed on, once Kadunce has said, on the keys' display.
    property var typingLine: null
    property bool scrolling: false
    // The glass under the keys.
    readonly property bool onGlass: glass.drawn
    KeysGlass {
        id: glass
        window: root.floating ? floater : root
        surface: root.floating ? Qt.size(floater.stands.width, floater.stands.height) : Qt.size(root.width, root.height)
        // Docked, its lower corners lie past the screen's edge, and it is told
        // at rest: on its way it goes by the panel's own top.
        card: root.floating ? Qt.rect(floater.cardX, floater.cardY, root.floatCard.width, root.floatCard.height)
                            : Qt.rect(root.sideGutter, root.height - root.panelHeight,
                                      root.width - root.sideGutter * 2, root.panelHeight + root.cardRadius)
        radius: root.cardRadius
        shown: root.visible && !root.scrolling && root.presence > (root.floating ? 0.35 : 0)
    }
    readonly property bool handsOnKeys: keyField.activeCount > 0 || floater.carrying

    KeysSeat {
        id: seat
        // At the sign-in screen only once they are lifted.
        wanted: !seat.greeter || root.floating || root.held !== null
        fallbackOutput: root.Screen.name
        // Once what is worked out from the seat has heard of it too: the place
        // on the new display cannot be found with the old one's size.
        onSeatChanged: {
            Qt.callLater(root.followDisplay);
            Qt.callLater(root.advanceArrival);
        }
        onTypingLine: line => {
            const first = root.typingLine === null;
            root.typingLine = line;
            aside.lineMoved(first);
        }
        onWorkScrolled: {
            if (!root.floating || root.handsOnKeys || root.presence < 1) return;
            root.scrolling = true;
            aside.workScrolled();
            scrollRest.restart();
        }
    }

    function readPlaces() {
        try {
            const places = JSON.parse(PlasmaKeyboardSettings.floatingPlaces || "{}");
            return places && typeof places === "object" && !Array.isArray(places) ? places : {};
        } catch (error) {
            return {};
        }
    }
    function rememberPlace() {
        root.floatHome = { x: root.floatX, y: root.floatY, key: root.floatKey, phone: root.floatPhone };
        // This is home now: the seat that moves as the dock comes back is no
        // other display.
        root.homeDisplay = root.displayNow();
        aside.put();
        const places = root.readPlaces();
        places[seat.output] = place.kept(root.floatX, root.floatY, root.floatCard);
        PlasmaKeyboardSettings.floatingPlaces = JSON.stringify(places);
        PlasmaKeyboardSettings.save();
        root.traceSpot("left at");
    }
    function displayNow() {
        return seat.output + " " + seat.size.width + "x" + seat.size.height;
    }
    // Another display, or one of another size: their place on it. A dock that
    // came or went moves the seat alone, and not the keys.
    // The display they were on until this turn.
    property string standsOn
    function followDisplay() {
        // Moved while they are up, they go with one field and come up for the
        // next. The dock there steps aside once for both, never in and out.
        if (root.visible && !root.floating && root.standsOn !== seat.display) BottomSurfaceCoordinator.holdRegionThroughHandover(700);
        root.standsOn = seat.display;
        if (root.floating && root.displayNow() !== root.homeDisplay && !floater.carrying) root.goHome();
    }
    // Where the person left them on this display, or low in its middle.
    function goHome() {
        if (!(seat.size.width > 0)) return;
        root.homeDisplay = root.displayNow();
        floatMotion.stop();
        const left = place.fromKept(root.readPlaces()[seat.output]);
        root.floatPhone = left ? left.phone : false;
        root.floatKey = left ? left.key : root.firstKey;
        const at = left ? Qt.point(left.x, left.y) : place.first(root.floatCard);
        root.floatX = at.x;
        root.floatY = at.y;
        root.floatHome = { x: at.x, y: at.y, key: root.floatKey, phone: root.floatPhone };
        root.traceSpot("at home at");
        aside.cameUp(left !== null);
        root.stepAside(true);
    }
    function floatTo(x, y) {
        floatMotion.stop();
        floatMotionX.to = x;
        floatMotionY.to = y;
        floatMotion.start();
    }
    function traceSpot(why) {
        thing.trace("floating keys " + why + " " + Math.round(root.floatX) + "," + Math.round(root.floatY) + " "
                    + Math.round(root.floatCard.width) + "x" + Math.round(root.floatCard.height) + " on " + seat.output);
    }
    // The keys step aside for the line being typed on; the app never moves.
    // From home they go as they come up, before anyone has their hands there.
    // Whether they may is for StepAside to say.
    function stepAside(fromHome) {
        if (!root.floating || !root.typingLine || root.handsOnKeys) return;
        const from = fromHome && root.floatHome ? root.floatHome
                   : floatMotion.running ? { x: floatMotionX.to, y: floatMotionY.to } : { x: root.floatX, y: root.floatY };
        const to = place.aside(from.x, from.y, root.floatCard, root.typingLine);
        const at = to ? to : from;
        if (root.presence < 0.5) {
            root.floatX = at.x;
            root.floatY = at.y;
            root.traceSpot("come up at");
        } else if (Math.abs(at.x - root.floatX) > 0.5 || Math.abs(at.y - root.floatY) > 0.5) {
            root.floatTo(at.x, at.y);
        }
    }
    ParallelAnimation {
        id: floatMotion
        onFinished: root.traceSpot("stepped to")
        NumberAnimation { id: floatMotionX; target: root; property: "floatX"; duration: root.timed(root.look.stepAside); easing.type: Easing.OutCubic }
        NumberAnimation { id: floatMotionY; target: root; property: "floatY"; duration: root.timed(root.look.stepAside); easing.type: Easing.OutCubic }
    }
    StepAside {
        id: aside
        hands: root.handsOnKeys
        afterTyping: root.look.asideAfterTyping
        onStep: fromHome => root.stepAside(fromHome)
    }
    Timer {
        id: scrollRest
        interval: root.look.restAfterScroll
        onTriggered: {
            root.scrolling = false;
            aside.scrollEnded();
        }
    }
    onScrollingChanged: if (!scrolling) scrollRest.stop()

    // To a phone's layout and back, about the card's foot.
    function toggleSmall() {
        const phone = !root.floatPhone;
        const key = phone ? place.phoneKey : root.firstKey;
        const before = root.floatCard, after = place.card(key, phone);
        const at = place.within(root.floatX + (before.width - after.width) / 2, root.floatY + before.height - after.height, after, true);
        floatMotion.stop();
        root.floatPhone = phone;
        root.floatKey = key;
        root.floatX = at.x;
        root.floatY = at.y;
        root.rememberPlace();
    }

    // The hand on the strip. Every place it reports is how far it has come.
    property var held: null
    // The room the card can grow into while a corner is pulled, as a card at
    // its place. The surface takes all of it for as long, so that only the
    // drawing changes from one step to the next.
    property var room: null
    property bool overDock: false
    property double lastStripTap: 0
    // where: "strip", "left" or "right". x and y are the press in the card.
    function takeHold(where, x, y) {
        if (root.closing || root.leaving || !floater.beginCarry()) return;
        floatMotion.stop();
        root.scrolling = false;
        root.held = {
            where: root.floating ? where : "strip", docked: !root.floating, moved: false,
            x: root.floatX, y: root.floatY, key: root.floatKey, card: root.floatCard,
            // The hand on the display, for docking.
            handX: root.floating ? root.floatX + x : root.sideGutter + x,
            handY: root.floating ? root.floatY + y : seat.size.height - root.panelHeight + y
        };
    }
    function carryHand(dx, dy) {
        const hold = root.held;
        if (!hold) return;
        if (hold.docked) {
            if (dy > -look.liftToFloat) return;
            root.liftOff(hold, dx, dy);
        }
        if (!hold.moved) {
            if (Math.hypot(dx, dy) < look.carrySlop) return;
            hold.moved = true;
        }
        if (hold.where !== "strip") {
            root.pullCorner(hold, dx, dy);
            return;
        }
        const y = hold.y + dy;
        root.overDock = place.docks(y, root.floatCard, hold.handY + dy);
        const at = place.within(hold.x + dx, y, root.floatCard, true);
        root.floatX = at.x;
        root.floatY = at.y;
    }
    // A corner pulled: the bottom corner across from it stands still
    // while the display has room on the pulled side.
    function pullCorner(hold, dx, dy) {
        const left = hold.where === "left";
        // As they are seen: floating keys stand on whole pixels.
        const still = Math.round(hold.x) + (left ? hold.card.width : 0);
        const bottom = Math.round(hold.y) + hold.card.height;
        const above = place.largestAbove(bottom);
        const largest = hold.card.phone ? above : Math.max(hold.key, above);
        if (!root.room) {
            const card = place.card(largest, false);
            root.room = { x: place.grownFrom(still, card.width, left), y: bottom - card.height, card: card };
        }
        const to = place.pulled(hold.card, dx, dy, left, root.floatPhone);
        const key = to.phone ? to.key : Math.min(largest, to.key);
        const card = place.card(key, to.phone);
        root.floatPhone = to.phone;
        root.floatKey = key;
        root.floatX = place.grownFrom(still, card.width, left);
        root.floatY = bottom - card.height;
    }

    // Docked keys come up into the hand at their own floating size.
    function liftOff(hold, dx, dy) {
        const left = place.fromKept(root.readPlaces()[seat.output]);
        root.floatPhone = left ? left.phone : false;
        root.floatKey = left ? left.key : root.firstKey;
        hold.docked = false;
        hold.moved = true;
        hold.x = hold.handX - root.floatCard.width / 2;
        hold.y = hold.handY - root.floatCard.strip / 2;
        root.setFloating(true);
        root.carry = 0;
        BottomSurfaceCoordinator.announceHeading(0, 0);
    }
    function letGo(cancelled) {
        const hold = root.held;
        root.held = null;
        const dock = root.overDock && !cancelled;
        root.overDock = false;
        if (root.room) {
            root.floatX = Math.round(root.floatX);
            root.floatY = Math.round(root.floatY);
            root.room = null;
        }
        if (!hold || !root.floating) return;
        if (!hold.moved) {
            const now = Date.now();
            if (hold.where === "strip" && !cancelled && now - root.lastStripTap < look.doubleTap) {
                root.lastStripTap = 0;
                root.toggleSmall();
            } else {
                root.lastStripTap = now;
            }
            return;
        }
        if (dock) {
            root.setFloating(false);
            root.beginArrival();
            return;
        }
        root.rememberPlace();
    }
    function setFloating(on) {
        PlasmaKeyboardSettings.floatingOn = Standing.keep(PlasmaKeyboardSettings.floatingOn, seat.display, on);
        PlasmaKeyboardSettings.save();
    }
    onFloatingChanged: {
        thing.trace("keys " + (floating ? "float" : "dock"));
        if (root.visible && !root.held && (root.arriving || seat.display !== root.standsOn)) {
            // On another display, or on their way up to one: they come up
            // there as they stand there. Out of sight at once, further than any
            // keys are high: how high these are there is not worked out yet.
            carryMotion.stop();
            elsewhere.interval = root.arriving ? 0 : 200;
            root.arriving = false;
            root.carry = 1e5;
            if (handover.running || root.leaving) {
                // Their field had let go already.
                handover.stop();
                root.leaving = false;
                Qt.callLater(() => Qt.inputMethod.visible ? elsewhere.restart() : root.finishLeaving());
            } else {
                elsewhere.restart();
            }
        } else if (floating && !root.held) {
            // Changed from settings with the keys up.
            root.goHome();
            root.carry = 0;
        }
        if (!floating) {
            root.typingLine = null;
            root.scrolling = false;
        }
        Qt.callLater(root.refreshInteractiveRegion);
    }

    // Where the keys will stand if they are let go now. Before the keys, so
    // it lies under them, and there all along, a speck until it is wanted:
    // the compositor stacks a surface as it is made.
    KeysSurface {
        id: landing
        panel: root
        visible: root.visible && root.floating
        stands: Qt.rect(Math.round(root.sideGutter - seat.seat.x), Math.round(seat.size.height - sizing.panelHeight - seat.seat.y),
                        root.overDock ? Math.max(1, seat.size.width - root.sideGutter * 2) : 1, root.overDock ? sizing.panelHeight : 1)
        Rectangle {
            visible: root.overDock
            width: parent.width
            height: parent.height + radius
            radius: 10
            color: root.colours.wash(root.look.landingStrength)
            border.width: 1
            border.color: root.colours.wash(root.look.landingLine)
        }
    }

    KeysSurface {
        id: floater
        panel: root
        readonly property point corner: root.floating ? Qt.point(seat.seat.x - 1, seat.seat.y - 2)
                                                      : Qt.point((seat.size.width - root.width) / 2, seat.size.height - root.height)
        onCornerChanged: standPanel(corner, root.floating ? seat.since : 0)
        // Room above for the strip's reach and the accents, and below for the
        // rise as they appear.
        function aboveFor(card): real {
            return Math.ceil(Math.max(card.key * 0.8 + 24, root.look.grabAbove));
        }
        function standsFor(x: real, y: real, card): rect {
            const above = aboveFor(card);
            return Qt.rect(Math.round(x - seat.seat.x), Math.round(y - seat.seat.y) - above,
                           Math.ceil(card.width), above + Math.ceil(card.height + root.look.rise));
        }
        // The card's corner on this surface.
        readonly property real cardX: root.room ? root.floatX - seat.seat.x - stands.x : 0
        readonly property real cardY: root.room ? root.floatY - seat.seat.y - stands.y : aboveFor(root.floatCard)
        visible: landing.visible
        stands: root.room ? standsFor(root.room.x, root.room.y, root.room.card) : standsFor(root.floatX, root.floatY, root.floatCard)
        touchArea: Qt.rect(Math.floor(cardX), Math.floor(cardY) - root.look.grabAbove,
                           Math.ceil(root.floatCard.width), Math.ceil(root.floatCard.height) + root.look.grabAbove)
        onCarried: (dx, dy) => root.carryHand(dx, dy)
        onCarryEnded: cancelled => root.letGo(cancelled)
    }

    // The arrival. The keys start below the screen's edge and rise from it on
    // their own. They wait until the dock has left and given up its room, so
    // they never rise into the dock's room while it is there, and the
    // compositor has already placed them at the bottom rather than moving
    // them mid-rise.
    property real carry: 0
    property bool arriving: false
    property bool seatWaitOver: false
    readonly property bool seated: root.seatWaitOver || root.floating
        || !BottomSurfaceCoordinator.surfacePresent
        || !BottomSurfaceCoordinator.regionReserving
        || BottomSurfaceCoordinator.besideDock

    // Plasma's animation speed, as a multiple of its default. Timed travel
    // is written at the default and scaled by this, so the keys keep pace
    // with the dock and the cards; at the fastest setting nothing travels.
    readonly property real motionScale: Kirigami.Units.longDuration / 200
    function timed(duration) {
        return Math.round(duration * root.motionScale);
    }

    // The keys go on at the speed they were sent with and slow to rest: an
    // ease-out curve starts at three times its average speed. Motion that
    // carries on from the hand keeps the hand's pace at every speed but the
    // fastest, where it lands at once.
    function settleDuration(distance, speed) {
        if (speed <= 0) {
            return root.timed(240);
        }
        if (root.motionScale === 0) {
            return 0;
        }
        return Math.max(140, Math.min(320, 3000 * distance / speed));
    }

    // What the keys tell Kadunce: the room they will take. Floating, none.
    function announceRest(height, duration) {
        BottomSurfaceCoordinator.announceHeading(root.floating ? 0 : height, duration);
    }

    // The field on the display before lets go a moment after the keys have
    // changed displays, and takes them away. They come up once, for the next
    // field, or after this if none lets go. Keys not up yet had no field there
    // and wait for nothing.
    Timer {
        id: elsewhere
        onTriggered: if (root.visible && !root.held) root.beginArrival()
    }
    function beginArrival() {
        thing.trace("arrival from below the edge");
        elsewhere.stop();
        carryMotion.stop();
        if (root.floating) root.goHome();
        root.carry = root.panelHeight;
        root.arriving = true;
        // Keys waiting for the dock to leave are on their way up, not at
        // rest, so the window above is not made shorter for the moment they
        // stand at the edge.
        root.announceRest(root.panelHeight, 700);
        root.seatWaitOver = false;
        seatWait.restart();
        root.advanceArrival();
    }

    function advanceArrival() {
        if (!root.arriving || !root.seated || seatSettle.running) {
            return;
        }
        // Floating keys hang from the panel, so they are shown once it is
        // known where that stands.
        if (root.floating && !seat.settled && !root.seatWaitOver) {
            return;
        }
        // Keys the compositor has not shown are not on screen: an application
        // that focused its own field raised them, and Kadunce keeps those
        // down. They rise once the compositor shows them, so they are seen
        // rising rather than appearing where they rest.
        if (!root.compositorShown) {
            return;
        }
        root.travelTo(0, root.timed(240));
    }
    // The speed the keys were sent away at, which they carry on at as they go.
    property real pendingSpeed: 0

    function carryTo(target, duration, easing) {
        carryMotion.stop();
        carryMotion.to = target;
        carryMotion.duration = duration;
        carryMotion.easing.type = easing === undefined ? Easing.OutCubic : easing;
        carryMotion.start();
    }

    // A motion with a destination: whatever draws the window above the keys
    // is told where they will rest and when before they move, so it can
    // follow them without asking the window for a new size on every frame.
    function travelTo(target, duration, easing) {
        thing.trace("travel from " + Math.round(root.carry) + " to " + Math.round(target) + " in " + duration
                    + " ms" + (root.closing ? " (put away)" : "") + (root.leaving ? " (leaving)" : "")
                    + (root.dotHandover && target > root.carry && !root.closing ? " held for the dot" : ""));
        // Nothing but the person's own Hide sends the keys down while the
        // Tette Dot's field is on its way; a leave asked for meanwhile waits
        // for the end of the dot's moment (dotHandoverWindow).
        if (root.dotHandover && target > root.carry && !root.closing) {
            root.leaveAfterDot = true;
            return;
        }
        root.announceRest(root.panelHeight - target, duration);
        root.carryTo(target, duration, easing);
    }

    // Putting the keys away, with Hide or the tray entry, ends the latch
    // first: a latched trackpad asks for the keys back the moment they go,
    // so they would come straight back up.
    function putAway() {
        root.precisionHeld = false;
        root.closing = true;
        root.travelTo(root.panelHeight,
                      root.settleDuration(root.panelHeight - root.carry, -root.pendingSpeed));
    }
    property bool closing: false

    // The Hide key. The window above is told now, so it has its height back
    // before the keys uncover it.
    function hideKeys() {
        BottomSurfaceCoordinator.announceHeading(0, 0);
        root.pendingSpeed = 0;
        root.putAway();
    }

    // Typing ended, so the keys go: down the way Hide sends them, and
    // the window once they have. They start gently, so the window above has
    // its height back before they uncover it. Keys held up for the precision
    // surface, or already down, go at once as before.
    property bool leaving: false
    function slideAway() {
        thing.trace("slide away asked, carry " + Math.round(root.carry) + ", dot " + root.dotHandover);
        if (root.precisionActive || !root.visible || root.carry >= root.panelHeight) {
            handover.stop();
            root.finishLeaving();
            return;
        }
        if (!root.leaving) handover.start();
    }
    // A field letting go is often a field handing over: a browser moving
    // between two of its boxes lets go of one and asks for the keys again a
    // few milliseconds later. The keys wait this long before they go, so a
    // handover moves nothing and tells the window above nothing.
    // The Tette Dot opens what bare Meta opens, usually Search, whose field
    // can take focus more than a second after the field the keys were typing
    // into lets go. For that long nothing but the Hide key moves the keys or
    // takes their window, so they stay up and the dock stays put. A leave asked for in that moment is only noted, and goes ahead
    // at its end if no field has taken the keys by then.
    property bool dotHandover: false
    property bool leaveAfterDot: false
    Timer {
        id: dotHandoverWindow
        interval: 1200
        onTriggered: {
            thing.trace("dot moment over, leave wanted " + root.leaveAfterDot + ", Qt keys " + Qt.inputMethod.visible);
            root.dotHandover = false;
            const wanted = root.leaveAfterDot;
            root.leaveAfterDot = false;
            if (wanted && root.visible && !Qt.inputMethod.visible) {
                root.leaving = false;
                root.slideAway();
            }
        }
    }
    function expectDotHandover() {
        thing.trace("Tette Dot tapped");
        root.dotHandover = true;
        root.leaveAfterDot = false;
        dotHandoverWindow.restart();
        // The region outlasts the moment by the wait and the slide that may
        // follow it, so the dock never returns under keys still leaving.
        BottomSurfaceCoordinator.holdRegionThroughHandover(dotHandoverWindow.interval + 450);
    }
    Timer {
        id: handover
        interval: 150
        onTriggered: {
            thing.trace("handover ran out" + (root.dotHandover ? ", held for the dot" : ""));
            if (root.dotHandover) {
                root.leaveAfterDot = true;
                return;
            }
            root.leaving = true;
            root.closing = false;
            root.arriving = false;
            root.travelTo(root.panelHeight, root.timed(280), Easing.InOutCubic);
        }
    }
    // Out of sight: the window goes, and so does the input method's own
    // visibility, which is what brings the window back when the keys are
    // next asked for.
    function finishLeaving() {
        thing.trace("finish leaving, carry " + Math.round(root.carry) + ", dot " + root.dotHandover);
        if (root.dotHandover && !root.closing && root.carry < root.panelHeight) {
            root.leaving = false;
            root.leaveAfterDot = true;
            return;
        }
        root.leaving = false;
        if (Qt.inputMethod.visible) Qt.inputMethod.hide();
        else root.visible = false;
    }
    // Asked for again on the way out: they come back up from where they are,
    // or, before they have set off, simply stay.
    function returnFromLeaving() {
        handover.stop();
        root.leaveAfterDot = false;
        if (!root.leaving) return;
        root.leaving = false;
        root.travelTo(0, root.timed(240));
    }
    Connections {
        target: Qt.inputMethod
        function onVisibleChanged() {
            if (Qt.inputMethod.visible) root.returnFromLeaving();
        }
    }

    NumberAnimation {
        id: carryMotion
        target: root
        property: "carry"
        easing.type: Easing.OutCubic
        onFinished: {
            if (root.leaving) {
                root.finishLeaving();
            } else if (root.closing) {
                root.closing = false;
                root.arriving = false;
                // Put away just as their field let go, they have no input
                // method left to hide: the window goes itself.
                if (Qt.inputMethod.visible) Qt.inputMethod.hide();
                else root.visible = false;
            } else if (root.carry === 0) {
                root.arriving = false;
            }
        }
    }

    // The compositor places the keys again a frame after the reservation
    // goes; this is that frame's grace, and a limit for a surface that never
    // says it has gone.
    Timer {
        id: seatSettle
        interval: 40
        onTriggered: root.advanceArrival()
    }
    Timer {
        id: seatWait
        interval: 450
        onTriggered: {
            root.seatWaitOver = true;
            root.advanceArrival();
        }
    }
    onSeatedChanged: {
        if (root.seated && root.arriving) {
            seatSettle.restart();
        }
    }

    // Whether the compositor has shown these keys since the window last came
    // up. Until it has, a report that they are hidden is about the keys
    // before, and keys it has not shown are not on screen to rise.
    property bool compositorShown: false
    // An application can ask the compositor to put the keys away without the
    // Keyboard being told. They go the same way, and come back if the
    // compositor shows them again before they are out.
    Connections {
        target: BottomSurfaceCoordinator
        function onCompositorVisibilityChecked(visible) {
            thing.trace("compositor shows the keys: " + visible);
            if (visible) {
                const first = !root.compositorShown;
                root.compositorShown = true;
                root.returnFromLeaving();
                // Shown at last after waiting out of sight: the dock may only
                // now be stepping aside, so the wait for it starts again.
                if (first && root.arriving) {
                    root.seatWaitOver = false;
                    seatWait.restart();
                    root.advanceArrival();
                }
            } else if (root.visible && root.compositorShown && !root.leaving && !root.precisionActive) {
                root.compositorShown = false;
                root.slideAway();
            }
        }
    }

    function keyCode(text) {
        if (text === " ") return Qt.Key_Space;
        return text.toUpperCase().charCodeAt(0);
    }

    function probeCharacter(text) {
        const modifiers = text !== text.toLowerCase() ? Qt.ShiftModifier : Qt.NoModifier;
        inputEngine.InputContext.inputEngine.virtualKeyClick(keyCode(text), text, modifiers);
    }

    // What a key means, handed to the input method. A chord, or a key with no
    // text under Shift (Shift and an arrow selects), goes as a shortcut so
    // the compositor sees its modifiers; anything else is a key click.
    function deliver(key, text, modifiers) {
        root.noteKey(key, text, modifiers);
        if (keyField.asShortcut(key, text, modifiers)) {
            thing.sendShortcut(key, modifiers);
        } else {
            inputEngine.InputContext.inputEngine.virtualKeyClick(key, text, modifiers);
        }
    }

    // What stands before the cursor, for the number on Delete.
    TextBefore {
        id: written
        kept: !root.secret && !keyField.unsure
        // What the field is comes after its text, so the text is heard again.
        onKeptChanged: if (kept) heard(thing.textBefore())
    }
    property bool secret: false
    // Whether the application has shared any text in this field. KWin gives a new
    // field the text of the one before it first, so what comes at once, or is
    // that same text, says nothing of the new one.
    property bool sharesText: false
    property string fieldKind
    property string lastText
    property string fieldBefore
    Timer {
        id: fieldSettles
        interval: 300
        onTriggered: root.learnShares()
    }
    function learnShares() {
        const whole = thing.wholeText();
        if (whole !== "" && whole !== root.fieldBefore && !fieldSettles.running) root.sharesText = true;
    }
    function forgetShares() {
        root.sharesText = false;
        keyField.marks.newField();
        fieldSettles.restart();
    }
    // A key was sent since the application last said anything, so what it said
    // of a selection may be past.
    property bool keySince: false
    function noteKey(key, text, modifiers) {
        // A slide's own keys are read once, when it is over.
        if (keyField.marks.running) return;
        const selects = thing.selects() && !root.keySince;
        const chord = (modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) !== 0;
        if (!chord && key === Qt.Key_Backspace) written.deleted(selects);
        else if (!chord && text !== "" && !/[\n\t]/.test(text)) written.typed(text);
        else written.lost();
        root.keySince = true;
    }
    function hearText() {
        root.sharedText = thing.textBefore();
        root.secret = thing.secret();
        // One window can hold a text box and a terminal, as Kate does.
        const kind = thing.contentPurpose + " " + thing.sentences;
        if (kind !== root.fieldKind) {
            root.fieldKind = kind;
            root.forgetShares();
        }
        root.learnShares();
        if (!root.secret && thing.wholeText() !== "") root.lastText = thing.wholeText();
        root.keySince = false;
        if (keyField.marks.running) keyField.marks.heard(root.told(root.sharedText, thing.selects()));
        else written.heard(root.sharedText);
    }
    // Right-to-left text is taken by the character, as Backspace takes it.
    function told(before, selected) {
        const whole = thing.wholeText(), rtl = /[\u0590-\u08ff\ufb1d-\ufdff\ufe70-\ufeff]/.test(whole);
        return { steps: rtl ? Array.from(before).length : thing.steps(before), whole: whole, rtl: rtl, selected: selected };
    }
    function roomBefore() {
        if (thing.fieldless) return null;
        if (thing.selects() && !root.keySince) return root.told(thing.textToSelectionEnd(), true);
        return written.text === null ? null : root.told(written.text, false);
    }
    function noteMarksGone(count) {
        const text = written.text;
        if (text === null) return;
        const room = root.told(text, false);
        // Past what is known, or from the end of a selection: only the
        // application can say what is left.
        if (keyField.marks.selected || count > room.steps) return written.lost();
        const left = room.rtl ? Array.from(text).slice(0, -count).join("") : text.slice(0, thing.stepsBefore(text, count));
        written.replaced(text.length - left.length, "");
    }

    // A capital is offered where a sentence begins, as the text before the
    // cursor says it does. It is asked for again after each change to it, and
    // no more often, so a Shift tapped off stays off. An application names a
    // field's kind just after the field, so all it has to say is heard first.
    // One that asks for no capitals and shares no text may be a terminal at a
    // password: its first letter stays as it is.
    property string sharedText
    function offerCapital() {
        const shared = root.sharedText;
        const before = keyField.asTyped(shared);
        keyField.offerCapital(thing.prose && PlasmaKeyboardSettings.autoCapitalizationEnabled
                              && keyField.mayBegin(shared, thing.sentences, written.text) && keyField.beginsSentence(before));
    }
    Connections {
        target: thing
        function onTextBeforeChanged() {
            root.hearText();
            Qt.callLater(root.offerCapital);
        }
        function onFieldChanged() {
            written.reset();
            keyField.wordAt = 0;
            root.fieldBefore = root.lastText;
            root.forgetShares();
        }
        function onContentPurposeChanged() {
            root.hearText();
            Qt.callLater(root.offerCapital);
        }
    }
    Connections {
        target: keyField
        function onActiveLayerChanged() { Qt.callLater(root.offerCapital); }
    }

    function beginPrecision() {
        precisionController.ensureSession();
        precisionController.keepKeyboardVisible();
    }

    property string keysLanguage: "en_US"
    function updateLocales() {
        let locale = Qt.locale().name;
        if (locale === "C") locale = "en_US";
        // The one chosen in the settings, else the system's. Qt is told the
        // language of the keys that are drawn: told Japanese, Chinese or
        // Korean, it would keep the letters for a list of words nobody sees.
        root.keysLanguage = PlasmaKeyboardSettings.enabledLocales[0] || locale;
        VirtualKeyboardSettings.activeLocales = [KeyLanguages.nameFor(root.keysLanguage)];
    }

    // Whether this language is the one written: the one chosen on the keys, else
    // the first of those set, as none is chosen until a person does.
    function writes(language) {
        return (VirtualKeyboardSettings.locale || VirtualKeyboardSettings.activeLocales[0] || "").startsWith(language);
    }

    // A window that went while its keys were still on screen, rather than
    // once they had travelled out, was taken away under them: a field handing
    // over to the next one can hide it for a frame or two, the Tette Dot's
    // Search most of all. Shown again within the handover's wait, the keys
    // stay where they were instead of dropping to the edge and rising again.
    property double hiddenOnScreenAt: 0
    property int hiddenOnScreenFor: 0
    function shownAgainInPlace() {
        const since = Date.now() - root.hiddenOnScreenAt;
        root.hiddenOnScreenAt = 0;
        return since >= 0 && since < root.hiddenOnScreenFor;
    }
    function resumeInPlace() {
        thing.trace("shown again within the handover; the keys stay in place");
        root.compositorShown = BottomSurfaceCoordinator.keyboardVisible;
        root.arriving = false;
        root.seatWaitOver = true;
        if (root.carry > 0) {
            root.travelTo(0, root.timed(240));
        } else {
            root.announceRest(root.panelHeight, 0);
        }
        Qt.callLater(root.refreshInteractiveRegion);
    }
    onVisibleChanged: {
        thing.trace("keys window visible " + visible + ", carry " + Math.round(root.carry) + ", dot " + root.dotHandover
                    + ", hidden on screen " + (root.hiddenOnScreenAt > 0 ? (Date.now() - root.hiddenOnScreenAt) + " ms ago" : "no"));
        root.compositorShown = false;
        if (!visible) {
            floater.endCarry();
            root.typingLine = null;
            root.scrolling = false;
            aside.wentAway();
            floatMotion.stop();
        }
        if (visible) {
            if (shownAgainInPlace()) {
                resumeInPlace();
            } else {
                beginArrival();
            }
        } else {
            if (root.carry < root.panelHeight && !root.closing && !root.precisionActive) {
                root.hiddenOnScreenAt = Date.now();
                root.hiddenOnScreenFor = root.dotHandover ? dotHandoverWindow.interval : 150;
                // Says what took the window, so a hide that still shows can
                // be traced to its source (no script frames: the compositor's
                // side or Qt's).
                thing.trace("window hidden with the keys on screen, carry " + Math.round(root.carry)
                            + ", script " + new Error().stack);
            } else {
                root.hiddenOnScreenAt = 0;
            }
            // The carry stays where the keys were. The panel is still mapped
            // while this runs, so returning it to zero would report the whole
            // Keyboard for a moment after the keys have gone, and the card
            // above would make room for keys that are not there. An arrival
            // sets the carry afresh.
            carryMotion.stop();
            handover.stop();
            arriving = false;
            closing = false;
            leaving = false;
        }
        if (!visible) {
            keyField.clearOneShots();
            keyField.releaseHolds();
            if (precisionActive) Qt.callLater(precisionController.keepKeyboardVisible);
        }
    }

    onPrecisionActiveChanged: {
        if (precisionActive) beginPrecision();
        else precisionController.release();
    }

    onPanelHeightChanged: if (!floating) Qt.callLater(refreshInteractiveRegion)

    Component.onCompleted: {
        if (shuffleProbePrecision > 0) precisionHeld = true;
        if (shuffleProbeLayer > 0) keyField.activeLayer = "symbols";
    }

    // One boundary for the whole process. The keys and the cold-start hold are
    // separate surfaces, and two clients each believing they hold the region
    // is the state the boundary exists to prevent.
    Binding {
        target: BottomSurfaceCoordinator
        property: "requestedVisible"
        // Keys on their way out still hold the room, so the dock returns once
        // they have gone rather than under them.
        value: Qt.inputMethod.visible || root.leaving || root.precisionActive
        restoreMode: Binding.RestoreNone
    }
    Binding {
        target: BottomSurfaceCoordinator
        property: "keysDisplay"
        // The dock steps aside only for keys on its own display.
        value: seat.display
        restoreMode: Binding.RestoreNone
    }
    Binding {
        target: BottomSurfaceCoordinator
        property: "keysFloat"
        value: root.floating
        restoreMode: Binding.RestoreNone
    }
    Binding {
        target: BottomSurfaceCoordinator
        property: "keysLeaving"
        // From the moment they wait to set off until they are out of sight.
        value: root.visible && (root.leaving || handover.running)
        restoreMode: Binding.RestoreNone
    }

    Connections {
        target: BottomSurfaceCoordinator
        function onReservationRefreshRequested() {
            Qt.callLater(root.refreshInteractiveRegion);
        }
        function onKeyboardFocusReclaimRequested() {
            root.reclaimFocus();
        }
        // The keys' tray entry tapped while they are up.
        function onPutAwayRequested() {
            root.putAway();
        }
        // Kadunce sent the keys away: the window typed into was put away
        // or closed, and the next one's field did not ask for them. They go
        // as Hide sends them, once, and the compositor hides them after.
        function onSentAwayRequested() {
            thing.trace("sent away by Kadunce, carry " + Math.round(root.carry) + ", closing " + root.closing);
            if (!root.visible || (root.closing && carryMotion.running)) {
                return;
            }
            handover.stop();
            root.leaving = false;
            root.pendingSpeed = 0;
            root.putAway();
        }
    }

    PrecisionController { id: precisionController }

    Connections {
        target: precisionController
        function onStateChanged() {
            if (root.precisionActive && precisionController.ready) {
                precisionController.keepKeyboardVisible();
            }
        }
    }

    InputPanel {
        id: inputEngine
        x: -2
        y: -2
        width: 1
        height: 1
        opacity: 0
        focusPolicy: Qt.NoFocus

        Component.onCompleted: {
            root.updateLocales();
        }
    }

    Connections {
        target: PlasmaKeyboardSettings
        function onEnabledLocalesChanged() { root.updateLocales(); }
    }

    InputListenerItem {
        id: thing
        focus: true
        engine: inputEngine.InputContext.inputEngine
    }

    Timer {
        interval: shuffleProbeDelay > 0 ? shuffleProbeDelay : 1
        running: shuffleProbeText.length > 0 && Qt.inputMethod.visible && !root.probeArmed
        onTriggered: root.probeArmed = true
    }

    Timer {
        interval: shuffleProbeInterval > 0 ? shuffleProbeInterval : 2
        repeat: true
        running: shuffleProbeText.length > 0 && Qt.inputMethod.visible && root.probeArmed
        onTriggered: {
            if (root.probeIndex >= root.probeLength) {
                stop();
                root.probeTypingComplete = true;
                return;
            }
            root.probeCharacter(shuffleProbeText.charAt(root.probeIndex++ % shuffleProbeText.length));
        }
    }

    Timer {
        interval: 80
        repeat: true
        running: shuffleProbeShortcuts && root.probeTypingComplete
        onTriggered: {
            const shortcutKeys = [Qt.Key_A, Qt.Key_C, Qt.Key_X, Qt.Key_V, Qt.Key_Z, Qt.Key_Z];
            if (root.probeShortcutStep < shortcutKeys.length) {
                const modifiers = root.probeShortcutStep === shortcutKeys.length - 1
                                ? Qt.ControlModifier | Qt.ShiftModifier : Qt.ControlModifier;
                thing.sendShortcut(shortcutKeys[root.probeShortcutStep++], modifiers);
                return;
            }
            const suffix = "DONE";
            const suffixIndex = root.probeShortcutStep++ - shortcutKeys.length;
            if (suffixIndex < suffix.length) {
                root.probeCharacter(suffix.charAt(suffixIndex));
                return;
            }
            stop();
        }
    }

    Timer {
        interval: 2500
        running: shuffleProbeDismiss && Qt.inputMethod.visible
        onTriggered: Qt.inputMethod.hide()
    }

    Rectangle {
        id: panel
        parent: root.floating ? floater.contentItem : root.contentItem
        x: root.floating ? floater.cardX : root.sideGutter
        y: root.floating ? floater.cardY + (1 - root.presence) * root.look.rise : root.height - height + root.carry
        width: root.floating ? root.floatCard.width : root.width - root.sideGutter * 2
        height: root.panelHeight
        opacity: root.floating ? root.presence : 1
        color: "transparent"

        // Rounded at the top only: the lower corners run past the screen's
        // edge, where nothing is drawn.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: parent.height + (root.floating ? 0 : root.cardRadius)
            radius: root.cardRadius
            visible: !root.scrolling
            color: root.onGlass ? "transparent" : root.floating ? Qt.alpha(root.colours.ground, root.look.cardStrength) : root.below.ground
            border.width: 1
            border.color: root.onGlass ? root.below.wash(glass.light ? 0.12 : 0.16) : root.floating ? root.colours.wash(root.look.cardLine) : root.below.edge
        }

        // The strip: a line to carry the keys by, and floating, a corner at
        // either end to resize them by. It starts a carry and no more: the
        // hand is followed by the surface itself (KeysSurface).
        Rectangle {
            visible: !root.scrolling
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round((root.topStrip - height) / 2)
            width: root.held && root.held.where === "strip" ? 64 : 44
            height: 3
            radius: 1.5
            color: root.below.ink
            opacity: root.held && root.held.where === "strip" ? 1 : 0.5
            Behavior on width {
                NumberAnimation { duration: root.timed(160) }
            }
        }
        Repeater {
            model: root.floating ? ["left", "right"] : []
            Item {
                id: corner
                required property string modelData
                visible: !root.scrolling
                // Within the frame's own corner, and as round as it.
                readonly property real away: root.onGlass ? 8 : 6
                x: modelData === "left" ? away : panel.width - width - away
                y: away
                width: root.onGlass ? Math.max(9, root.cardRadius - away) : 9
                height: width
                clip: true
                opacity: root.held && root.held.where === modelData ? 1 : 0.55
                Rectangle {
                    x: corner.modelData === "left" ? 0 : -width + corner.width
                    width: corner.width * 2
                    height: width
                    radius: root.onGlass ? corner.width : 6
                    color: "transparent"
                    border.width: 2
                    border.color: root.below.ink
                }
            }
        }
        MultiPointTouchArea {
            z: 3
            y: root.floating ? -root.look.grabAbove : 0
            width: parent.width
            height: root.topStrip - y - 2
            maximumTouchPoints: 1
            enabled: root.presence === 1
            onPressed: points => {
                const at = points[0];
                root.takeHold(at.x < root.look.cornerWidth ? "left" : at.x > width - root.look.cornerWidth ? "right" : "strip",
                              at.x, at.y + y);
            }
        }

        Item {
            id: keyboardBody
            anchors.fill: parent
            anchors.topMargin: root.topStrip
            anchors.leftMargin: root.outerGap
            anchors.rightMargin: root.outerGap
            anchors.bottomMargin: root.outerGap
            opacity: root.precisionHeld ? 0.28 : 1

            Behavior on opacity { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

            KeyField {
                id: keyField
                enabled: !root.precisionActive
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: implicitWidth
                unitWidth: root.keyUnitWidth
                keyGap: root.keyGap
                phone: root.floating && root.floatPhone
                onPhoneChanged: if (visible) phoneChange.restart()
                NumberAnimation on opacity {
                    id: phoneChange
                    running: false
                    from: 0.15
                    to: 1
                    duration: root.timed(root.look.phoneChange)
                }
                terminal: thing.contentPurpose === 12
                language: root.keysLanguage
                trackpad: !floater.touchless
                prose: thing.prose
                // With no text field a slide marks, for an X11 application's
                // sake: Files then goes back one folder, not one for each.
                silent: root.sharedText === "" && !thing.fieldless
                shares: root.sharesText
                unsure: root.sharedText === "" && !thing.sentences
                catchesMisses: thing.sentences && PlasmaKeyboardSettings.nearMissesCaught && root.writes("en")
                endSentence: () => {
                    if (!/\S $/.test(thing.textBefore())) return false;
                    inputEngine.InputContext.commit(". ", -1, 1);
                    written.replaced(1, ". ");
                    return true;
                }
                previews: root.floating && (root.floatPhone || root.floatKey < place.keyForMm(root.look.previewUnderMm))
                reach: root.floating ? root.outerGap : 0
                colours: root.colours
                pane: root.look.keyStrength
                paneLine: root.look.keyLine
                capLook: root.capped ? root.look : null
                onLight: root.below.light
                capStyle: root.capStyle
                labelStrength: root.look.labelStrength
                secondStrength: root.look.secondStrength
                resting: root.scrolling
                // The top of the display, floating; docked, the room above
                // the card always holds them.
                ceiling: root.floating ? -(root.floatY + root.topStrip) : -Infinity

                marks.room: root.roomBefore
                marks.onTook: count => root.noteMarksGone(count)

                onKeyRequested: (key, text, modifiers) => root.deliver(key, text, modifiers)
                onMetaRequested: {
                    root.expectDotHandover();
                    thing.triggerGlobalShortcut(Qt.Key_Meta);
                }
                onHideRequested: root.hideKeys()
            }
        }

        // The latch's hit target sits over the trackpad mark and above the
        // trackpad it opens, so the same tap closes it again.
        MouseArea {
            z: 2
            x: keyboardBody.x + keyField.x + keyField.markRect.x
            y: keyboardBody.y + keyField.y + keyField.markRect.y
            width: keyField.markRect.width
            height: keyField.markRect.height
            onClicked: root.precisionHeld = !root.precisionHeld

            Rectangle {
                anchors.fill: parent
                radius: root.capped ? height * root.look.capRadius : 10
                color: root.colours.ink
                opacity: root.precisionHeld ? 0.22 : 0
            }
        }

        // Hide stays live over the trackpad, as the mark does, and is drawn
        // undimmed so it reads as live: it puts the keys away and ends the
        // latch.
        MouseArea {
            z: 2
            visible: root.precisionActive
            x: keyboardBody.x + keyField.x + keyField.hideRect.x
            y: keyboardBody.y + keyField.y + keyField.hideRect.y
            width: keyField.hideRect.width
            height: keyField.hideRect.height
            onClicked: root.hideKeys()

            Accessible.role: Accessible.Button
            Accessible.name: i18n("Put the keyboard away")
            Accessible.onPressAction: root.hideKeys()

            Rectangle {
                visible: !root.capped
                anchors.fill: parent
                radius: 10
                color: root.colours.ground
            }
            KeyCap {
                anchors.fill: parent
                colours: root.colours
                capLook: root.capped ? root.look : null
                onLight: root.below.light
                capStyle: root.capStyle
                glyph: "hide"
                down: parent.pressed
            }
        }

        PrecisionSurface {
            z: 1
            anchors.fill: parent
            anchors.topMargin: root.topStrip
            anchors.leftMargin: root.outerGap
            anchors.rightMargin: root.outerGap
            anchors.bottomMargin: root.outerGap
            visible: root.precisionActive
            controller: precisionController
            colours: root.below
            keyboardUnderlayVisible: root.precisionHeld
        }

    }
}
