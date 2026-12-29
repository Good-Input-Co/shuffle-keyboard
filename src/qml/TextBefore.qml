/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// What stands before the cursor, made out from what the application says and
// from the keys sent since. Most applications say it after every key. Firefox
// says it a letter behind, and says nothing at all of Delete or of the cursor
// moved by a key, so what it says is held against what the text was a moment
// ago. Where neither tells, the text is not known, and nothing is offered for
// it or taken out of it. It is held in memory only, for the field written in.
QtObject {
    id: root

    // Whether anything may be kept: not where a password may be asked for.
    property bool kept: false
    onKeptChanged: if (!kept) reset()

    // The text, or null where it is not known.
    property var text: null
    // What the application said last, or null before it says anything.
    property var said: null

    // An application answers a key within this long. What it says later is
    // of the cursor having been moved.
    readonly property int settle: 1000

    // The text after each of the last few keys, the newest last.
    property var past: []
    // The last key's character; "" for a key that types none, null for one
    // that wasn't kept.
    property var last: ""
    property string since: ""
    // The characters typed one after another with nothing else between.
    property string run: ""
    property real keyAt: 0
    // Seen to be a letter behind.
    property bool behind: false
    // A key moved the cursor or took out more than one character.
    property bool stale: false

    function plain(shared) { return shared.replace(/[^\S\n]/g, " "); }
    // An application may share only the text near the cursor.
    function same(a, b) {
        return a === b || (a.length > 60 && b.length > 60 && a.slice(-60) === b.slice(-60));
    }
    function reset() {
        text = null;
        said = null;
        past = [];
        last = "";
        since = "";
        run = "";
        keyAt = 0;
        behind = false;
        stale = false;
    }
    function set(shared) {
        text = shared;
        past = [shared];
        since = "";
        run = "";
        stale = false;
    }
    function push(next) {
        text = next;
        past = past.slice(-7).concat([next]);
    }
    function noteKey(character) {
        // Settled a letter behind, or caught up.
        if (past.length > 1 && said !== null && Date.now() - keyAt < 60000)
            behind = !same(said, past[past.length - 1]) && same(said, past[past.length - 2]);
        last = character;
        keyAt = Date.now();
    }

    // A character key.
    function typed(character) {
        if (!kept) {
            last = null;
            keyAt = Date.now();
            return;
        }
        const unseen = last === null;
        noteKey(character);
        since = (since + character).slice(-2);
        run = (run + character).slice(-40);
        if (text !== null) push(text + character);
        else if (unseen) stale = false;
    }
    // Backspace alone; with something selected, that goes and no more.
    function deleted(selection) {
        if (!kept) return;
        if (text === null) return lost();
        noteKey("");
        since = "";
        run = "";
        push(selection ? text : Array.from(text).slice(0, -1).join(""));
    }
    // The last characters replaced by others.
    function replaced(count, by) {
        if (!kept || text === null) return;
        noteKey(by.slice(-1));
        since = "";
        run = "";
        // Taken out and put in are two changes, and one a letter behind may
        // say the text as it was between them.
        const between = text.slice(0, text.length - count);
        if (count > 0) push(between);
        push(between + by);
    }
    // Any other key: where it left the cursor only the application can say.
    function lost() {
        if (!kept) return;
        noteKey("");
        text = null;
        past = [];
        since = "";
        run = "";
        stale = true;
    }

    // What the application says is before the cursor.
    function heard(shared) {
        const now = plain(shared), again = now === said;
        const recent = Date.now() - keyAt < settle;
        said = now;
        if (!kept) return;
        if (!recent) {
            if (!again || (text === null && !behind)) set(now);
            return;
        }
        if (text !== null) {
            // Something it was a moment ago: the rest is still to be said.
            const at = past.map(each => same(each, now)).lastIndexOf(true);
            const unbroken = at === past.length - 1 ? run : "";
            if (at < 0 || at === past.length - 1) {
                set(now);
                run = unbroken;
            }
            return;
        }
        if (last === null) return;
        if (last === "") {
            if (!behind) set(now);
            return;
        }
        if (now.endsWith(last) && !behind) {
            // Of a letter typed twice it can't be told which of them is there.
            if (since.length === 2 && now.endsWith(since) && since[0] !== since[1]) set(now);
        } else if (stale ? since.length === 2 && now.endsWith(since[0]) : true) {
            behind = true;
            const letter = last;
            set(now);
            push(now + letter);
        }
    }

    // The likeliest text, for a guess that takes nothing out; null where a
    // letter was typed that wasn't kept.
    function guess(shared) {
        if (text !== null) return text;
        if (last === null && Date.now() - keyAt < settle) return null;
        const now = plain(shared);
        return now !== "" && last && Date.now() - keyAt < 400 && !now.endsWith(last) ? now + last : now;
    }
    // Whether this stands before the cursor, as far as can be told. One that
    // shares no text can't say that the cursor was moved, so there it holds
    // only just after a key.
    function stands(what) {
        return text !== null && text.endsWith(what) && (!!said || Date.now() - keyAt < settle);
    }
    // Whether the application itself says that these letters stand there, all
    // of them typed since anything else happened. While letters are typed, one
    // that is behind says a shorter text, so it never confirms them.
    function confirms(letters) {
        return letters !== "" && run.endsWith(letters) && text !== null && said !== null
            && said.endsWith(letters) && same(said, text);
    }
    // The text to offer words for, or null.
    function offerable() {
        return text !== null && (said || text.length < 2) ? text : null;
    }
}
