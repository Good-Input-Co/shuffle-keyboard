pragma ComponentBehavior: Bound

/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import "KeyLanguages.js" as KeyLanguages
import "NextLetter.js" as NextLetter

// The keys: the original footprint, twelve and a half units across and centred
// on the card, four rows, and one surface that reads every
// finger on them at once (docs/KEYBOARD-CONTRACT.md § Layout, docs/INPUT.md
// § Keys). It types nothing itself. What a touch means leaves as
// keyRequested, which the window hands to the input method.
Item {
    id: field

    property real keyGap: 8
    property real unitWidth: 100
    // An application that does not share its text: the delete scrub counts on
    // the key instead of selecting, and a word goes with Ctrl+W.
    property bool terminal: false
    // An application that says no text is before the cursor: an empty field, or
    // a terminal that doesn't name itself. Selecting there could type control
    // codes, so Delete sends Backspaces alone.
    property bool silent: false
    // It has shared text in this field, so none before the cursor is the start
    // of a line.
    property bool shares: false
    // It also asks for no capitals, so it may be at a hidden password.
    property bool unsure: false
    // Words are being written, not a password, an address or a command: two
    // spaces make a full stop, and a space after a symbol returns the letters.
    property bool prose: false
    // Puts a full stop and a space in place of the space before the cursor, in
    // one step: a Backspace could reach the application after what follows it.
    // False where the application does not share its text.
    property var endSentence: () => false
    // Show the character over the finger, where it covers the key.
    property bool previews: false
    // How far past the field's sides and foot a touch still finds its key.
    property real reach: 0
    // The colours every key, pop-up and panel in the field is drawn with. The
    // window gives the theme's; a field on its own is drawn dark.
    property KeysPalette colours: KeysPalette {}

    // The person's language, as a locale's name: what the letters' rows hold,
    // what they flick to and what a held one offers (KeyLanguages.js).
    property string language: "en_US"
    readonly property var languageKeys: KeyLanguages.forLocale(language)

    // A phone's layout, ten keys across, for floating keys too small for the
    // full one: Esc, Tab, Ctrl and Alt wait behind 123, and the period carries
    // the comma.
    property bool phone: false

    // How floating keys are drawn (KeyCap.qml); docked ones keep the defaults.
    property real pane: 0
    property real paneLine: 0.19
    property var capLook: null
    property bool onLight: false
    property string capStyle: ""
    property real labelStrength: 0.86
    property real secondStrength: 0.45
    property bool resting: false
    // The highest the accents may reach, in the field's own coordinates: where
    // there is no room above the key held they open below it.
    property real ceiling: -Infinity

    property string activeLayer: "letters"
    property bool shiftActive: false
    // Shift lit for the start of a sentence, not asked for by a finger: it
    // capitalises a letter and does nothing else.
    property bool shiftOffered: false
    readonly property bool shiftAsked: shiftActive && !shiftOffered
    property bool capsActive: false
    property bool controlActive: false
    property bool altActive: false
    // Ctrl or Alt double-tapped stays on for every key until tapped again or
    // the keys go away, as a double-tapped Shift is Caps Lock.
    property bool controlLocked: false
    property bool altLocked: false
    readonly property int markCount: marks.count
    readonly property bool caretMoving: caretCount > 0

    signal keyRequested(int key, string text, int modifiers)
    signal hideRequested()
    signal metaRequested()

    readonly property real totalUnits: phone ? 10 : 12.5
    // What a stroke is measured by: a phone's keys are narrow, and a finger's
    // reach is not.
    readonly property real stroke: phone ? rowHeight * 1.2 : unitWidth
    readonly property real unitPitch: unitWidth + keyGap
    readonly property real rowHeight: (height - keyGap * 3) / 4
    implicitWidth: totalUnits * unitPitch - keyGap

    // Distances, from the key's own size so they hold at any scale.
    // A flick down fires at nearly half a key's height, as its grey character
    // finishes growing, so a thumb rolling as it lifts types the key itself.
    readonly property real flickDistance: rowHeight * 0.45
    readonly property real slideSlop: stroke * 0.1
    // A finger is still on its key until this far past the edge.
    readonly property real leaveSlop: unitWidth * 0.25
    readonly property real caretSlide: stroke * 0.22
    readonly property real caretStepX: stroke * 0.15
    readonly property real caretStepY: rowHeight * 0.42
    readonly property real deleteStart: stroke * 0.13
    readonly property real deleteStep: stroke * 0.18
    readonly property real wordFlick: stroke * 0.33
    readonly property int caretHold: 320
    readonly property int accentHold: 460
    readonly property int deleteHold: 480
    readonly property int arrowHold: 430
    // Between two looks at the fingers; anything longer is a stall.
    readonly property int longestFrame: 100
    readonly property int doubleTap: 350
    readonly property int doubleSpace: 700

    // Each mark's ANSI shift, typed by Shift and by a flick down.
    readonly property var ansiShift: ({
        ",": "<", ".": ">", "/": "?", "[": "{", "]": "}", "\\": "|", "`": "~",
        ";": ":", "'": "\"", "-": "_", "=": "+"
    })
    readonly property var flicks: Object.assign(KeyLanguages.flicksOf(languageKeys), ansiShift)
    readonly property var accents: languageKeys.held

    // Rows as [kind, span] for the named keys, a string for a run of one-unit
    // character keys, and ["char", ch, span] for a wider character key.
    readonly property var bottomRow: [["ctrl", 1.5], ["alt", 1.5], ["space", 6.5], ["dot", 1.5], ["hide", 1.5]]
    // "gap" leaves its span clear.
    readonly property var rowsByLayer: phone ? phoneRows : wideRows
    readonly property var phoneBottomRow: [["num", 1.5], ["dot", 1], ["space", 4], ".", ["enter", 1.5], ["hide", 1]]
    readonly property var phoneRows: ({
        letters: [
            [languageKeys.rows[0]],
            // A tenth letter in the home row fills it.
            languageKeys.rows[1].length < 10 ? [["gap", 0.5], languageKeys.rows[1]] : [languageKeys.rows[1]],
            // Without the comma and the period, which are on the row below.
            [["shift", 1.5], languageKeys.rows[2].slice(0, -2), ["delete", 1.5]],
            phoneBottomRow
        ],
        symbols: [
            ["1234567890"],
            ["-/:;()$&@\""],
            [["emoji", 1.5], ".,?!'#%", ["delete", 1.5]],
            [["num", 1.5], ["esc", 1.25], ["tab", 1.25], ["ctrl", 1.25], ["alt", 1.25], ["space", 2], ["enter", 1.5]]
        ],
        emoji: [[], [], [], phoneBottomRow]
    })
    // What its symbols type on a flick down: the marks it has no key for.
    readonly property var phoneFlicks: ({
        "-": "_", "/": "\\", ":": "^", ";": "=", "(": "[", ")": "]", "$": "€", "&": "|", "@": "~", "\"": "`",
        ".": "…", ",": "<", "?": "{", "!": "}", "'": ">", "#": "*", "%": "+"
    })
    // The character a flick down on a key types, or nothing.
    function flickOf(key) {
        if (key.kind !== "char") return "";
        if (activeLayer === "symbols") return (phone ? phoneFlicks : ansiShift)[key.ch] || "";
        if (activeLayer !== "letters") return "";
        return phone && key.ch === "." ? "," : flicks[key.ch] || "";
    }
    // Ctrl or Alt chosen behind 123 and waiting for its letter. The key says
    // which, and lets go of it.
    readonly property string waiting: !phone || activeLayer !== "letters" ? ""
                                    : controlActive || controlLocked ? "Ctrl" : altActive || altLocked ? "Alt" : ""
    readonly property var wideRows: ({
        letters: [
            [["num", 1], languageKeys.rows[0], ["delete", 1.5]],
            // A tenth letter in the home row takes its unit from Go.
            [["tab", 1.25], languageKeys.rows[1], ["enter", 11.25 - languageKeys.rows[1].length]],
            [["shift", 1.75], languageKeys.rows[2], ["char", "/", 1.75]],
            bottomRow
        ],
        // The marks the letters leave out, each with its ANSI shift on a
        // flick down, as the letters carry theirs.
        symbols: [
            [["num", 1], "1234567890", ["delete", 1.5]],
            [["esc", 1.25], "-=[]\\;'`/", ["enter", 2.25]],
            [["emoji", 1.75], "!@#$%^&*(", ["char", ")", 1.75]],
            bottomRow
        ],
        // While emoji show, the bottom row's first key returns to the letters.
        emoji: [[], [], [], [["num", 1.5]].concat(bottomRow.slice(1))]
    })

    function buildKeys(layerName, pitch, rowH, gap) {
        const out = [];
        const rows = rowsByLayer[layerName];
        for (let r = 0; r < rows.length; ++r) {
            let column = 0;
            const y = r * (rowH + gap);
            for (const item of rows[r]) {
                if (typeof item === "string") {
                    for (const ch of item) {
                        out.push({ id: r + ":" + column, kind: "char", ch: ch, span: 1, row: r,
                                   x: column * pitch, y: y, w: pitch - gap, h: rowH });
                        column += 1;
                    }
                    continue;
                }
                if (item[0] === "char") {
                    out.push({ id: r + ":" + column, kind: "char", ch: item[1], span: item[2], row: r,
                               x: column * pitch, y: y, w: item[2] * pitch - gap, h: rowH });
                    column += item[2];
                    continue;
                }
                const kind = item[0], span = item[1];
                if (kind === "gap") {
                    column += span;
                    continue;
                }
                if (kind === "updown") {
                    // A ThinkPad's inverted T: ↑ over ↓ in one unit.
                    const half = (rowH - gap / 2) / 2;
                    out.push({ id: r + ":" + column + "u", kind: "up", span: 1, row: r,
                               x: column * pitch, y: y, w: pitch - gap, h: half });
                    out.push({ id: r + ":" + column + "d", kind: "down", span: 1, row: r,
                               x: column * pitch, y: y + half + gap / 2, w: pitch - gap, h: half });
                } else {
                    out.push({ id: r + ":" + column, kind: kind, span: span, row: r,
                               x: column * pitch, y: y, w: span * pitch - gap, h: rowH });
                }
                column += span;
            }
        }
        return out;
    }
    readonly property var keys: buildKeys(activeLayer, unitPitch, rowHeight, keyGap)
    // Which keys there are, whatever their size: keys that only grow or shrink
    // are the same keys, and are not made again for each step of it.
    readonly property var layerKeys: buildKeys(activeLayer, 1, 1, 0)

    function keyOfKind(kind) {
        for (const key of keys) {
            if (key.kind === kind) return key;
        }
        return null;
    }
    // The trackpad mark at the space bar's right end, which the window's
    // latch covers. A touch that begins on it is the latch's, not a space. Not
    // offered where a mouse is all there is.
    property bool trackpad: true
    readonly property rect markRect: {
        const space = keyOfKind("space");
        return trackpad && space && space.span > 2 ? Qt.rect(space.x + space.w - space.h, space.y, space.h, space.h) : Qt.rect(0, 0, 0, 0);
    }

    // The Hide key, which stays live over the trackpad while it is latched.
    readonly property rect hideRect: {
        const hide = keyOfKind("hide");
        return hide ? Qt.rect(hide.x, hide.y, hide.w, hide.h) : Qt.rect(0, 0, 0, 0);
    }

    // A finger belongs to the key whose cell it lands in, gaps included.
    function keyAt(x, y) {
        const half = keyGap / 2;
        if (reach > 0) {
            if (x > -reach - half && x < width + reach + half) x = Math.max(0, Math.min(width - 1, x));
            if (y > height - 1 && y < height + reach + half) y = height - 1;
        }
        for (const key of keys) {
            if (x >= key.x - half && x < key.x + key.w + half && y >= key.y - half && y < key.y + key.h + half) {
                return key;
            }
        }
        return null;
    }
    // Whether a finger that lands between two letters takes the likelier one
    // (nearMiss). Only where English sentences are written.
    property bool catchesMisses: false
    // Off a letter's middle, its border with each neighbour moves toward the
    // less likely of the two after the letters just typed. A finger that lands
    // in the middle, sureHalf keys from it at most, always takes that letter.
    readonly property real sureHalf: 0.37
    readonly property real borderStep: 0.05
    readonly property real borderMost: 0.13
    function nearMiss(under, x, y) {
        const letter = /^[a-z]$/;
        if (!catchesMisses || !prose || activeLayer !== "letters" || !under || under.kind !== "char" || !letter.test(under.ch)
                || typed === "") return under;
        const away = key => ({ x: (x - key.x - key.w / 2) / unitPitch, y: (y - key.y - key.h / 2) / (rowHeight + keyGap) });
        const here = away(under);
        if (Math.abs(here.x) <= sureHalf && Math.abs(here.y) <= sureHalf) return under;
        let best = under, lead = 0;
        for (const key of keys) {
            if (key === under || key.kind !== "char" || !letter.test(key.ch)) continue;
            const there = away(key);
            if (Math.abs(there.x) >= 1 || Math.abs(there.y) >= 1) continue;
            const moved = Math.max(-borderMost, Math.min(borderMost, borderStep * NextLetter.likelier(typed, key.ch, under.ch)));
            const by = (Math.hypot(here.x, here.y) - Math.hypot(there.x, there.y)) / 2 + moved;
            if (by > lead) {
                best = key;
                lead = by;
            }
        }
        return best;
    }
    function inside(key, x, y, slop) {
        return x >= key.x - slop && x <= key.x + key.w + slop && y >= key.y - slop && y <= key.y + key.h + slop;
    }

    // ---- What reaches the application ----

    function modifierMask(withShift) {
        return (withShift ? Qt.ShiftModifier : Qt.NoModifier)
             | (controlActive || controlLocked ? Qt.ControlModifier : Qt.NoModifier)
             | (altActive || altLocked ? Qt.AltModifier : Qt.NoModifier);
    }
    function keyCodeFor(text) {
        if (text === " ") return Qt.Key_Space;
        const code = text.toUpperCase().codePointAt(0);
        return code > 0xffff ? Qt.Key_unknown : code;
    }
    // Shift, Ctrl and Alt under a finger stay until it lifts; tapped, they are
    // for one key.
    property var held: ({})
    function clearOneShots() {
        shiftActive = held.shift === true;
        shiftOffered = false;
        controlActive = held.ctrl === true;
        altActive = held.alt === true;
        lastShiftTap = 0;
    }
    // The window says whether a sentence begins at the cursor.
    function offerCapital(begins) {
        if (begins && activeLayer === "letters" && !shiftActive && !capsActive && !controlActive && !altActive
                && !controlLocked && !altLocked) {
            shiftOffered = true;
            shiftActive = true;
        } else if (!begins && shiftOffered) {
            shiftOffered = false;
            shiftActive = false;
        }
    }
    // Whether a sentence begins after this text: at its start, on a new line,
    // or past a space after a full stop, a question or an exclamation mark,
    // with any closing quote or bracket between.
    function beginsSentence(before) {
        return /(^|\n)\s*$/.test(before) || /[.!?…]["'”’)\]]*\s+$/.test(before);
    }
    // A character key. A flick types its character as it is and leaves a
    // pending Shift pending.
    function typeCharacter(ch, flicked) {
        const letter = KeyLanguages.isLetter(ch);
        const upper = letter && !flicked && (shiftActive !== capsActive);
        const shiftedMark = !flicked && shiftAsked && ansiShift[ch] !== undefined;
        const text = shiftedMark ? ansiShift[ch] : (upper ? KeyLanguages.capital(ch) : ch);
        keyRequested(keyCodeFor(text), text, modifierMask(upper || shiftedMark));
        const pending = flicked && shiftAsked;
        clearOneShots();
        if (pending) shiftActive = true;
        remember(text);
        // One mark in the middle of a word, as in don't.
        if (prose && !unsure && activeLayer === "symbols" && text === "'") activeLayer = "letters";
    }
    // The last two characters typed with nothing else between, and only where
    // sentences are written: nothing of a password is kept.
    property string typed: ""
    property real typedAt: 0
    function remember(text) {
        typed = prose && !unsure ? (typed + text).slice(-2) : "";
        typedAt = Date.now();
        wordAt = /\S$/.test(text) ? typedAt : 0;
    }
    // When a letter or mark was typed, if nothing but such came after it. No
    // sentence begins right behind one, whatever the application says: Firefox
    // tells of an emptied message box only once its first letter is in it.
    property real wordAt: 0
    function inWord() {
        return Date.now() - wordAt < 1000;
    }
    // Whether the text an application shares is where a capital may be offered.
    // One that shares none has to have asked for capitals. It may be a letter
    // behind there too, so right behind a letter the field is empty only where
    // what was made out of it, known, says the same, as after a message is sent.
    function mayBegin(shared, sentences, known) {
        if (shared !== "") return !inWord();
        return sentences && (!inWord() || known === "");
    }
    // The text an application says is before the cursor, with what was only
    // just typed: Firefox is always a letter behind.
    function asTyped(shared) {
        if (shared === "" || typed === "" || Date.now() - typedAt > 400) return shared;
        const plain = shared.replace(/[^\S\n]/g, " ");
        if (plain.endsWith(typed)) return shared;
        return typed.length === 2 && plain.endsWith(typed[0]) ? shared + typed[1] : shared + typed;
    }
    onProseChanged: typed = ""
    property real lastSpace: 0
    function typeSpace() {
        const now = Date.now();
        const twice = prose && now - lastSpace < doubleSpace && /[^\s.,:;!?…(\[{-] $/.test(typed);
        lastSpace = twice ? 0 : now;
        if (twice && endSentence()) {
            typed = ". ";
            wordAt = 0;
        } else typeCharacter(" ", false);
        if (prose && !unsure && activeLayer === "symbols") activeLayer = "letters";
    }
    function typeText(text) {
        keyRequested(keyCodeFor(text), text, modifierMask(text !== text.toLowerCase()));
        clearOneShots();
        remember(text);
    }
    function sendSpecial(key, text) {
        keyRequested(key, text, modifierMask(shiftAsked));
        clearOneShots();
        typed = "";
        wordAt = 0;
    }
    // A key leaves as a key press with its modifiers held whenever a modifier
    // must reach the application: any Ctrl or Alt chord, and Shift with a key
    // that types no letter (Go, Tab, Space, Esc, Delete, the caret's arrows).
    // Shift with a letter or mark is the shifted character itself, typed.
    function asShortcut(key, text, modifiers) {
        if (modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return true;
        return (modifiers & Qt.ShiftModifier) !== 0 && (text === "" || text === "\n" || text === "\t" || text === " ");
    }
    // Keys the gestures send step by step, which leave the modifiers alone.
    function sendStep(key, modifiers) {
        keyRequested(key, "", modifiers);
        typed = "";
        wordAt = 0;
    }
    function deleteOne() {
        sendSpecial(Qt.Key_Backspace, "");
    }
    function deleteWord() {
        if (terminal) keyRequested(Qt.Key_W, "w", Qt.ControlModifier);
        else keyRequested(Qt.Key_Backspace, "", silent ? Qt.NoModifier : Qt.ControlModifier);
    }
    function arrow(kind) {
        sendSpecial({ left: Qt.Key_Left, up: Qt.Key_Up, down: Qt.Key_Down, right: Qt.Key_Right }[kind], "");
    }
    function tapShift() {
        const now = Date.now();
        const twice = now - lastShiftTap < doubleTap;
        lastShiftTap = now;
        shiftOffered = false;
        if (capsActive) {
            capsActive = false;
            shiftActive = false;
            lastShiftTap = 0;
        } else if (twice) {
            shiftActive = false;
            capsActive = true;
        } else {
            shiftActive = !shiftActive;
        }
    }
    property real lastShiftTap: 0

    function tapControl() {
        const now = Date.now();
        if (controlLocked) {
            controlLocked = false;
            controlActive = false;
        } else if (controlActive && now - lastControlTap < doubleTap) {
            controlActive = false;
            controlLocked = true;
        } else {
            controlActive = !controlActive;
        }
        lastControlTap = now;
    }
    property real lastControlTap: 0

    function tapAlt() {
        const now = Date.now();
        if (altLocked) {
            altLocked = false;
            altActive = false;
        } else if (altActive && now - lastAltTap < doubleTap) {
            altActive = false;
            altLocked = true;
        } else {
            altActive = !altActive;
        }
        lastAltTap = now;
    }
    property real lastAltTap: 0

    // The keys going away let go of a held Ctrl or Alt, so nothing hidden
    // turns the next typing into shortcuts.
    function releaseHolds() {
        controlLocked = false;
        altLocked = false;
    }

    function activate(key) {
        switch (key.kind) {
        case "char": typeCharacter(key.ch, false); break;
        case "space":
            if (shiftAsked) sendSpecial(Qt.Key_Space, " ");
            else typeSpace();
            break;
        case "esc": sendSpecial(Qt.Key_Escape, ""); break;
        case "tab": sendSpecial(Qt.Key_Tab, ""); break;
        case "enter": sendSpecial(Qt.Key_Return, "\n"); break;
        case "delete": deleteOne(); break;
        case "shift": tapShift(); break;
        case "ctrl":
            tapControl();
            if (phone && waitsForLetter()) activeLayer = "letters";
            break;
        case "alt":
            tapAlt();
            if (phone && waitsForLetter()) activeLayer = "letters";
            break;
        case "num":
            if (waiting !== "") {
                releaseHolds();
                clearOneShots();
                break;
            }
            activeLayer = activeLayer === "letters" ? "symbols" : "letters";
            clearOneShots();
            break;
        case "emoji": activeLayer = "emoji"; break;
        case "hide": hideRequested(); break;
        case "dot": metaRequested(); break;
        case "left": case "right": case "up": case "down": arrow(key.kind); break;
        }
    }
    function waitsForLetter() {
        return controlActive || controlLocked || altActive || altLocked;
    }
    function commitEmoji(text) {
        keyRequested(keyCodeFor(text), text, Qt.NoModifier);
    }

    // ---- Fingers ----

    property var touches: ({})
    property int touchRevision: 0
    property int activeCount: 0
    property int caretCount: 0
    // The accents for the key held, while they show.
    property var accentPopup: null

    function stateOn(keyId) {
        void touchRevision;
        for (const id in touches) {
            const state = touches[id];
            if (state.key && state.key.id === keyId && (!state.done || state.holding) && !state.off) return state;
        }
        return null;
    }

    function flickable(key) {
        // 123 sits where Esc does on a keyboard, and a flick down is Esc.
        if (key.kind === "num") return activeLayer === "letters" || activeLayer === "symbols";
        return flickOf(key) !== "" || (activeLayer === "letters" && (key.kind === "left" || key.kind === "right"));
    }
    // How far a flick has come, from 0 to 1. Only a move mostly downward
    // counts, so a slide sideways never grows the grey character.
    function flickProgress(state) {
        if (state.dy <= 0 || state.dy < Math.abs(state.dx) * 1.5) return 0;
        return Math.min(1, state.dy / flickDistance);
    }

    // Time nobody watched is not time held. After a stall the finger may have
    // lifted already, with that still to be read, and a short tap must not
    // become an accent, a caret or a run of deletes. One long frame's worth
    // still counts, so holds work on a PC too slow to look more often.
    property real lastWatched: 0
    function watch() {
        const now = Date.now();
        const gap = now - lastWatched;
        lastWatched = now;
        if (gap > longestFrame) {
            for (const id in touches) {
                touches[id].t0 += gap - longestFrame;
                touches[id].nextRepeat = Math.max(touches[id].nextRepeat, now);
            }
        }
        return now;
    }

    // Types whatever character a finger is still on, so overlapping thumbs
    // keep their order.
    function typeWaiting() {
        for (const id in touches) {
            const other = touches[id];
            if (other.done || other.off || !other.key) continue;
            if ((other.key.kind === "char" && !other.popup && other.dy < flickDistance * 0.4)
                    || (other.key.kind === "space" && !other.caret && Math.abs(other.dx) < caretSlide)) {
                activate(other.key);
                other.done = true;
                returnLayer(other);
            }
        }
    }
    // Shift, Ctrl, Alt or 123 with another finger landing is held for it, and
    // for as long as it stays down, as on any keyboard.
    function holdForOthers() {
        for (const id in touches) {
            const other = touches[id];
            if (other.done || !other.key || other.flick >= 0.4) continue;
            const kind = other.key.kind;
            if (kind === "shift" || kind === "ctrl" || kind === "alt") {
                held[kind] = true;
                if (kind === "shift") {
                    shiftOffered = false;
                    shiftActive = true;
                } else if (kind === "ctrl") {
                    controlActive = true;
                } else {
                    altActive = true;
                }
            } else if (kind === "num") {
                turnLayer(other);
            } else {
                continue;
            }
            other.done = true;
            other.holding = kind;
        }
    }
    function letGoOfHeld(state) {
        typeWaiting();
        if (state.holding === "num") {
            returnLayer(state);
            return;
        }
        delete held[state.holding];
        clearOneShots();
    }
    // 123 held or slid off shows its layer until the finger lifts.
    function turnLayer(state) {
        state.layerBefore = activeLayer;
        activeLayer = activeLayer === "letters" ? "symbols" : "letters";
        clearOneShots();
    }
    function returnLayer(state) {
        if (state.layerBefore) activeLayer = state.layerBefore;
        state.layerBefore = "";
    }

    // A finger that leaves a character key takes the one it comes to, so a
    // wrong landing is put right by sliding. From Shift it takes a capital,
    // and from 123 a symbol. Off the characters it takes nothing.
    function slide(state, point) {
        const kind = state.key.kind;
        if (!state.slid && !(kind === "char" || kind === "shift" || (kind === "num" && activeLayer !== "emoji"))) return;
        if (!state.off && inside(state.under, point.x, point.y, leaveSlop)) return;
        if (!state.slid && kind === "num") turnLayer(state);
        if (!state.slid && kind === "shift") {
            shiftOffered = false;
            shiftActive = true;
            state.fromShift = true;
        }
        state.slid = true;
        state.flick = 0;
        const key = keyAt(point.x, point.y);
        state.off = !key || key.kind !== "char";
        if (state.off) return;
        state.key = key;
        state.under = key;
        state.x0 = point.x;
        state.y0 = point.y;
        state.dx = 0;
        state.dy = 0;
        state.t0 = Date.now();
    }

    function press(point) {
        const now = watch();
        typeWaiting();
        holdForOthers();
        if (marks.lifting) marks.finish();
        // The key taken may be a neighbour of the one under the finger, which
        // still says when the finger has left.
        const under = keyAt(point.x, point.y);
        const key = nearMiss(under, point.x, point.y);
        const state = { key: key, under: under, x0: point.x, y0: point.y, lx: point.x, ly: point.y, dx: 0, dy: 0,
                        landed: now, t0: now, cx: 0, cy: 0, nx: 0, ny: 0, flick: 0, caret: false, scrub: false,
                        repeating: false, nextRepeat: 0, repeats: 0, popup: false, done: !key,
                        slid: false, off: false, fromShift: false, holding: "", layerBefore: "" };
        if (key && key.kind === "space" && markRect.width > 0 && point.x >= markRect.x) state.done = true;
        touches[point.pointId] = state;
        activeCount += 1;
        touchRevision += 1;
    }

    function move(point) {
        const state = touches[point.pointId];
        if (!state || state.done) return;
        state.lx = point.x;
        state.ly = point.y;
        state.dx = point.x - state.x0;
        state.dy = point.y - state.y0;
        const kind = state.key.kind;

        if (state.popup) {
            pickAccent(point.x);
        } else if (state.slid) {
            slide(state, point);
        } else if ((flickable(state.key) || kind === "shift") && !state.repeating) {
            state.flick = flickable(state.key) ? flickProgress(state) : 0;
            // A flick is for the character on the key flicked.
            if (state.flick >= 0.4) state.key = state.under;
            if (state.flick === 0) slide(state, point);
        } else if (kind === "space") {
            if (!state.caret && Math.abs(state.dx) > caretSlide) beginCaret(state);
            if (state.caret) {
                // Steps are counted from the stroke's anchor, not from each
                // event, so the same stroke moves the cursor the same distance
                // however the touchscreen divides it.
                const ax = state.dx - state.cx, ay = state.dy - state.cy;
                while (ax - state.nx * caretStepX >= caretStepX) { sendStep(Qt.Key_Right, state.mods); state.nx += 1; }
                while (ax - state.nx * caretStepX <= -caretStepX) { sendStep(Qt.Key_Left, state.mods); state.nx -= 1; }
                while (ay - state.ny * caretStepY >= caretStepY) { sendStep(Qt.Key_Down, state.mods); state.ny += 1; }
                while (ay - state.ny * caretStepY <= -caretStepY) { sendStep(Qt.Key_Up, state.mods); state.ny -= 1; }
            }
        } else if (kind === "delete") {
            // Held first and slid after: the repeat stops where the count begins.
            if (!state.scrub && state.dx < -deleteStart) {
                state.scrub = true;
                marks.begin(state.repeating ? Date.now() : state.landed);
                state.repeating = false;
            }
            if (state.scrub) {
                marks.to(state.dx < -deleteStart ? Math.floor((-state.dx - deleteStart) / deleteStep) + 1 : 0);
            }
        }
        touchRevision += 1;
    }

    function release(point) {
        const state = touches[point.pointId];
        if (!state) return;
        finish(point.pointId);
        if (state.holding) {
            letGoOfHeld(state);
            return;
        }
        if (state.done) return;
        const key = state.key;
        // A flickable key keeps a lift short of a flick below it, so a thumb
        // rolling down as it lifts types the key rather than nothing.
        const under = state.under;
        const within = inside(under, point.x, point.y, key.kind === "char" ? leaveSlop : slideSlop)
                    || (flickable(key) && point.y > under.y && point.y <= under.y + under.h + flickDistance
                        && inside(under, point.x, under.y, slideSlop));

        if (state.popup) {
            // Lifted on the accents or the key: the accent picked. Lifted
            // off them: nothing.
            const popup = accentPopup;
            accentPopup = null;
            const onAccents = popup && point.y >= Math.min(popup.y, key.y) - slideSlop
                           && point.y <= Math.max(popup.y + popup.cellHeight + popup.pad * 2, key.y + key.h) + slideSlop;
            if (onAccents && popup.pick >= 0) typeText(popup.chars[popup.pick]);
            else if (state.fromShift) clearOneShots();
            returnLayer(state);
            return;
        }
        if (state.slid) {
            if (!state.off) activate(key);
            else if (state.fromShift) clearOneShots();
            returnLayer(state);
            return;
        }
        if (state.repeating) return;
        if (flickable(key) && flickProgress(state) >= 1) {
            if (key.kind === "char") typeCharacter(flickOf(key), true);
            else if (key.kind === "num") sendSpecial(Qt.Key_Escape, "");
            else sendSpecial(key.kind === "left" ? Qt.Key_Home : Qt.Key_End, "");
            return;
        }
        if (key.kind === "space" && state.caret) {
            endCaret(state);
            return;
        }
        if (key.kind === "delete" && state.scrub) {
            const quick = Date.now() - state.landed < 240 && state.dx < -wordFlick;
            if (quick) {
                marks.drop();
                deleteWord();
            } else {
                marks.lift();
            }
            return;
        }
        if (within) activate(key);
    }

    function cancel(point) {
        const state = touches[point.pointId];
        if (!state) return;
        finish(point.pointId);
        if (state.caret) endCaret(state);
        if (state.scrub) marks.drop();
        if (state.popup) accentPopup = null;
        if (state.holding) letGoOfHeld(state);
        else returnLayer(state);
        if (state.fromShift) clearOneShots();
    }

    function finish(pointId) {
        delete touches[pointId];
        activeCount = Math.max(0, activeCount - 1);
        touchRevision += 1;
    }

    // Time-held behaviour, read every frame while a finger is down.
    function tick() {
        const now = watch();
        for (const id in touches) {
            const state = touches[id];
            if (state.done || state.off) continue;
            const held = now - state.t0;
            const still = Math.hypot(state.dx, state.dy) < caretSlide;
            const kind = state.key.kind;
            if (kind === "space" && !state.caret && held >= caretHold && still) {
                // Held: the finger's place now is where the steps count from.
                state.cx = state.dx;
                state.cy = state.dy;
                beginCaret(state);
            } else if (kind === "char" && activeLayer === "letters" && accents[state.key.ch] && !state.popup
                       && held >= accentHold && still && state.dy < flickDistance * 0.4) {
                showAccents(state);
            } else if (kind === "delete" && !state.scrub && held >= deleteHold && still) {
                if (!state.repeating) {
                    state.repeating = true;
                    state.nextRepeat = now;
                }
                while (now >= state.nextRepeat) {
                    state.repeats += 1;
                    // By characters, then by words.
                    if (state.repeats <= 14) deleteOne();
                    else if (state.repeats % 3 === 0) deleteWord();
                    state.nextRepeat += 70;
                }
            } else if ((kind === "left" || kind === "right" || kind === "up" || kind === "down")
                       && held >= arrowHold && state.flick < 0.6 && still) {
                if (!state.repeating) {
                    state.repeating = true;
                    state.nextRepeat = now;
                    state.flick = 0;
                }
                while (now >= state.nextRepeat) {
                    arrow(kind);
                    state.nextRepeat += 52;
                }
            }
        }
    }

    // A pending Shift, Ctrl or Alt rides on every step, so Shift selects and
    // Ctrl moves by words, and lets go when the finger lifts. A slide counts
    // its steps from where the finger landed, including the travel that
    // started the slide.
    function beginCaret(state) {
        state.caret = true;
        state.mods = modifierMask(shiftAsked);
        typed = "";
        caretCount += 1;
    }
    function endCaret(state) {
        if (!state.caret) return;
        state.caret = false;
        caretCount = Math.max(0, caretCount - 1);
        if (state.mods !== Qt.NoModifier) clearOneShots();
    }

    // What a slide on Delete marks.
    readonly property DeleteMarks marks: DeleteMarks {
        plain: field.terminal || (field.silent && !field.shares)
        onStep: (key, modifiers) => field.sendStep(key, modifiers)
    }

    function showAccents(state) {
        const upper = shiftActive !== capsActive;
        let chars = Array.from(accents[state.key.ch]).map(c => upper ? KeyLanguages.capital(c) : c);
        const cellWidth = stroke * 0.78, cellHeight = rowHeight * 0.8, pad = 6;
        const width = chars.length * cellWidth + pad * 2;
        const x = Math.max(0, Math.min(field.width - width, state.key.x + state.key.w / 2 - width / 2));
        // Wholly above the key held, so the finger on it never covers them.
        // Over the top row they reach past the card, over the window above,
        // for as long as the key is held.
        const above = state.key.y - cellHeight - pad * 2 - 6;
        const y = above >= ceiling ? above : state.key.y + state.key.h + 6;
        if (languageKeys.near) {
            const under = Math.floor((state.lx - x - pad) / cellWidth);
            chars = KeyLanguages.around(chars, Math.max(0, Math.min(chars.length - 1, under)));
        }
        state.popup = true;
        accentPopup = { chars: chars, x: x, y: y, cellWidth: cellWidth, cellHeight: cellHeight, pad: pad, pick: -1,
                        keyFrom: state.key.x, keyTo: state.key.x + state.key.w };
        pickAccent(state.lx);
    }
    function pickAccent(x) {
        if (!accentPopup) return;
        const p = accentPopup;
        // Half a cell of give at each end, and the key held always has one; a
        // finger further out has slid off them, and lifting there types nothing.
        const along = (x - p.x - p.pad) / p.cellWidth;
        const off = (along < -0.5 || along > p.chars.length + 0.5) && (x < p.keyFrom || x > p.keyTo);
        const pick = off ? -1 : Math.max(0, Math.min(p.chars.length - 1, Math.floor(along)));
        if (pick !== p.pick) accentPopup = Object.assign({}, p, { pick: pick });
    }

    Timer {
        interval: 16
        repeat: true
        running: field.activeCount > 0
        onTriggered: field.tick()
    }

    // ---- Drawing ----

    function labelFor(key) {
        switch (key.kind) {
        case "char": return KeyLanguages.isLetter(key.ch) && (shiftActive !== capsActive) ? KeyLanguages.capital(key.ch) : key.ch;
        case "esc": return "Esc";
        case "tab": return "Tab";
        case "enter": return "Go";
        case "shift": return "Shift";
        case "ctrl": return "Ctrl";
        case "alt": return "Alt";
        case "space": return "Space";
        case "num": return waiting !== "" ? waiting : activeLayer === "letters" ? "123" : "ABC";
        case "delete": return markCount > 0 ? String(markCount) : "";
        }
        return "";
    }
    // What a screen reader calls a key. Those drawn as a sign, and the marks a
    // voice would read as a pause, go by name.
    function spokenFor(key) {
        switch (key.kind) {
        case "hide": return qsTr("Put the keyboard away");
        case "delete": return qsTr("Delete");
        case "emoji": return qsTr("Emoji");
        case "left": return qsTr("Left");
        case "right": return qsTr("Right");
        case "up": return qsTr("Up");
        case "down": return qsTr("Down");
        case "dot": return qsTr("Meta");
        case "num": return waiting !== "" ? waiting : activeLayer === "letters" ? qsTr("Numbers and symbols") : qsTr("Letters");
        }
        switch (labelFor(key)) {
        case ".": return qsTr("Period");
        case ",": return qsTr("Comma");
        case "-": return qsTr("Dash");
        case "'": return qsTr("Apostrophe");
        case ";": return qsTr("Semicolon");
        case "`": return qsTr("Backtick");
        case "!": return qsTr("Exclamation mark");
        case "?": return qsTr("Question mark");
        }
        return labelFor(key);
    }
    function glyphFor(key) {
        if (key.kind === "delete") return markCount > 0 ? "" : "delete";
        if (key.kind === "emoji") return "emoji";
        if (["left", "right", "up", "down", "hide"].indexOf(key.kind) >= 0) return key.kind;
        return "";
    }
    function secondaryFor(key) {
        if (key.kind === "num") return waiting !== "" || (phone && activeLayer !== "letters") ? ""
                                      : activeLayer === "letters" || activeLayer === "symbols" ? "Esc" : "";
        if (activeLayer === "symbols") return flickOf(key);
        if (activeLayer !== "letters") return "";
        if (key.kind === "char") return flickOf(key);
        if (key.kind === "left") return "Home";
        if (key.kind === "right") return "End";
        return "";
    }

    Repeater {
        model: field.layerKeys

        KeyCap {
            id: cap
            required property int index
            required property var modelData
            // Its place now. A layer that is on its way out has none.
            readonly property var spot: field.keys[index] || modelData
            readonly property var touch: field.stateOn(modelData.id)
            colours: field.colours
            pane: field.pane
            paneLine: field.paneLine
            capLook: field.capLook
            onLight: field.onLight
            capStyle: field.capStyle
            phone: field.phone
            labelStrength: field.labelStrength
            secondStrength: field.secondStrength
            resting: field.resting
            x: spot.x
            y: spot.y
            width: spot.w
            height: spot.h
            label: field.labelFor(modelData)
            glyph: field.glyphFor(modelData)
            secondaryLabel: field.secondaryFor(modelData)
            dotGlyph: modelData.kind === "dot"
            wordLabel: modelData.kind !== "char" && modelData.kind !== "delete"
            down: touch !== null
            flick: {
                void field.touchRevision;
                return touch ? touch.flick : 0;
            }
            active: (modelData.kind === "shift" && field.shiftActive && !field.capsActive)
                    || (modelData.kind === "ctrl" && field.controlActive)
                    || (modelData.kind === "alt" && field.altActive)
                    || (modelData.kind === "num" && (field.activeLayer !== "letters" || field.waiting !== ""))
            locked: (modelData.kind === "shift" && field.capsActive)
                    || (modelData.kind === "ctrl" && field.controlLocked)
                    || (modelData.kind === "alt" && field.altLocked)
            emphasised: modelData.kind === "enter"
            quiet: field.caretMoving
            // Over its neighbours, for what it shows above itself.
            z: down ? 1 : 0
            preview: field.previews && modelData.kind === "char" && down && field.accentPopup === null
                     && spot.y - height - 4 >= field.ceiling

            Accessible.role: Accessible.Button
            Accessible.name: field.spokenFor(modelData)
            Accessible.checkable: ["shift", "ctrl", "alt"].indexOf(modelData.kind) >= 0
            Accessible.checked: Accessible.checkable && (active || locked)
            Accessible.onPressAction: field.activate(modelData)

            // The trackpad mark at the space bar's right end.
            Rectangle {
                visible: cap.modelData.kind === "space" && field.markRect.width > 0 && !field.resting
                anchors.right: parent.right
                anchors.rightMargin: (parent.height - width) / 2
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(20, Math.round(parent.height * 0.36))
                height: Math.round(width * 0.7)
                radius: 3
                color: "transparent"
                border.width: 1.5
                border.color: cap.paper
                opacity: 0.55
            }
        }
    }

    MultiPointTouchArea {
        id: surface
        anchors.fill: parent
        anchors.leftMargin: -field.reach
        anchors.rightMargin: -field.reach
        anchors.bottomMargin: -field.reach
        z: 1
        maximumTouchPoints: 10
        // The field's own coordinates, whatever the reach.
        function told(point): var {
            return { pointId: point.pointId, x: point.x - field.reach, y: point.y };
        }
        onPressed: points => { for (const point of points) field.press(told(point)); }
        onUpdated: points => { for (const point of points) field.move(told(point)); }
        onReleased: points => { for (const point of points) field.release(told(point)); }
        onCanceled: points => { for (const point of points) field.cancel(told(point)); }
    }

    // Emoji stand on one pane, as the keys they replace each stand on theirs.
    Rectangle {
        z: 2
        visible: field.activeLayer === "emoji" && field.pane > 0
        width: field.width
        height: field.rowHeight * 3 + field.keyGap * 2
        radius: 10
        color: Qt.alpha(field.colours.ground, field.pane)
    }

    EmojiPanel {
        z: 2
        visible: field.activeLayer === "emoji"
        x: 0
        y: 0
        width: field.width
        height: field.rowHeight * 3 + field.keyGap * 2
        cellWidth: field.stroke * 0.8
        colours: field.colours
        onPicked: text => field.commitEmoji(text)
    }

    LoggingCategory {
        id: feedbackLog
        name: "org.shuffle.keyboard.feedback"
        defaultLogLevel: LoggingCategory.Warning
    }

    // The accents, above the key held.
    Rectangle {
        z: 3
        visible: field.accentPopup !== null
        onVisibleChanged: console.debug(feedbackLog, "accents shown", visible)
        x: field.accentPopup ? field.accentPopup.x : 0
        y: field.accentPopup ? field.accentPopup.y : 0
        width: field.accentPopup ? field.accentPopup.chars.length * field.accentPopup.cellWidth + field.accentPopup.pad * 2 : 0
        height: field.accentPopup ? field.accentPopup.cellHeight + field.accentPopup.pad * 2 : 0
        radius: 10
        color: field.colours.raised
        border.width: 1
        border.color: field.colours.raisedEdge

        Row {
            x: field.accentPopup ? field.accentPopup.pad : 0
            y: x
            Repeater {
                model: field.accentPopup ? field.accentPopup.chars : []
                Rectangle {
                    id: accentCell
                    required property string modelData
                    required property int index
                    readonly property bool picked: field.accentPopup !== null && field.accentPopup.pick === index
                    width: field.accentPopup ? field.accentPopup.cellWidth : 0
                    height: field.accentPopup ? field.accentPopup.cellHeight : 0
                    radius: 7
                    color: picked ? field.colours.ink : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: accentCell.modelData
                        color: accentCell.picked ? field.colours.ground : field.colours.ink
                        font.pixelSize: Math.max(14, Math.min(parent.height * 0.4, 30))
                    }
                }
            }
        }
    }
}
