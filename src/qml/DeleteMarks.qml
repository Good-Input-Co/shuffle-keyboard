/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// What a slide on Delete has marked, and the number the key shows for it.
//
// Marks are a selection grown with Shift+Left, so the application shows exactly
// what lifting deletes. Where it says what stands before the cursor, the number
// never passes that. Most applications share one line or paragraph only, so at
// its start one more mark is tried: an application that answers with other text
// had a line above, and one that does not is at the start of everything.
//
// A terminal, or an application that shares no text, is sent plain Backspaces
// when the finger lifts, and nothing says where its text starts. Right-to-left
// text is counted the same way, as Shift+Left goes forward in it, but its start
// is known.
QtObject {
    id: marks

    // The marks standing, as the key shows them.
    property int count: 0
    // From the slide's first mark until its keys are sent.
    property bool running: false
    // The finger is up, and the application's last answer is awaited.
    property bool lifting: false

    // No text is shared, so nothing is marked.
    property bool plain: false
    // The application says where the cursor is after each key.
    property bool answers: false
    // What stands before the cursor, or null where that is not known:
    // { steps, whole, rtl, selected }.
    property var room: () => null

    signal step(int key, int modifiers)
    // This many went.
    signal took(int count)

    property bool counting: false
    property real landed: 0
    // Where the finger is, in marks, and how far of that lay past the start.
    property int raw: 0
    property int over: 0
    // The most that can be marked, as far as is known.
    property real most: Infinity
    // The most is the start of the text.
    property bool ended: false
    // What the application said last: its text, and the steps before the
    // cursor in it, or -1 where that is not of the marks as they stand.
    property string whole: ""
    property int said: -1
    // A mark past the line's start was tried and isn't answered; or wasn't in
    // time, and may be yet.
    property bool asking: false
    property bool late: false
    // Something was selected before the slide, and is being let go of.
    property bool settling: false
    property var selected: null

    // A flick is over within this, so nothing is tried before.
    readonly property int flick: 240
    property Timer edge: Timer {
        interval: 150
        onTriggered: marks.waited()
    }

    function begin(landedAt) {
        landed = landedAt;
        count = 0;
        raw = 0;
        lifting = asking = settling = false;
        selected = null;
        edge.stop();
        running = true;
        const known = plain ? null : room();
        if (known && known.selected) {
            // Its end is where the count starts, so what was selected goes
            // first and the number holds for it too.
            selected = known;
            settling = true;
            step(known.rtl ? Qt.Key_Left : Qt.Key_Right, Qt.NoModifier);
            edge.restart();
        } else {
            base(known);
        }
    }
    function base(known) {
        counting = plain || (known !== null && known.rtl);
        most = known ? known.steps : Infinity;
        whole = known ? known.whole : "";
        said = most === 0 && answers ? 0 : -1;
        ended = counting;
        over = 0;
        late = false;
    }
    function settle(known) {
        const up = lifting;
        lifting = settling = false;
        edge.stop();
        base(known);
        follow();
        if (up) lift();
    }

    function to(next) {
        raw = Math.max(0, next);
        follow();
    }
    function follow() {
        if (settling || asking || lifting) return;
        let want = raw - over;
        if (want < 0) {
            over = raw;
            want = 0;
        }
        set(Math.min(want, most));
        if (want <= most) {
            edge.stop();
        } else if (ended) {
            // Sliding back counts down from here at once.
            over = raw - most;
        } else if (said === 0 && Date.now() - landed >= flick) {
            asking = true;
            step(Qt.Key_Left, Qt.ShiftModifier);
            edge.restart();
        } else if (!edge.running) {
            edge.start();
        }
    }
    function set(next) {
        if (next === count) return;
        late = false;
        said = -1;
        if (!counting) {
            for (let i = count; i < next; ++i) step(Qt.Key_Left, Qt.ShiftModifier);
            for (let i = count; i > next; --i) step(Qt.Key_Right, Qt.ShiftModifier);
        }
        count = next;
    }

    // What the application says, while a slide runs.
    function heard(told) {
        if (!running) return;
        if (settling) {
            if (!told.selected) settle(told);
            return;
        }
        if (counting) return;
        if ((asking || late) && (told.whole !== whole || told.steps > 0)) {
            // There was a line above, and its break is marked.
            asking = late = ended = false;
            edge.stop();
            most += 1 + told.steps;
            count += 1;
        }
        whole = told.whole;
        said = told.steps;
        if (lifting && !asking) finish();
        else follow();
    }
    function waited() {
        if (settling) return settle(selected);
        if (asking) {
            asking = false;
            late = ended = true;
            if (lifting) return finish();
        } else if (said !== 0) {
            ended = true;
        }
        follow();
    }

    function lift() {
        if (settling || asking) lifting = true;
        else finish();
    }
    function finish() {
        edge.stop();
        if (count > 0) {
            for (let i = counting ? count : 1; i > 0; --i) step(Qt.Key_Backspace, Qt.NoModifier);
            took(count);
        }
        end();
    }
    // Lets go of the marks and deletes nothing.
    function drop() {
        if (!counting && count > 0) step(Qt.Key_Right, Qt.NoModifier);
        end();
    }
    function end() {
        edge.stop();
        lifting = asking = settling = running = false;
        count = 0;
    }
}
