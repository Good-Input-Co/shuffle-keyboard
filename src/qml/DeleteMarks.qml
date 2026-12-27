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
// its start one more mark is tried: an application that answers had a line
// above, and one that does not is at the start of everything. It is tried only
// where the application has answered such a key in this field before; a slide
// that begins at a line's start before that is counted, not marked.
//
// A terminal, or an application that shares no text, is sent plain Backspaces
// when the finger lifts, and nothing says where its text starts. So is a slide
// counted from a line's start. Right-to-left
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
    // The application was seen to say where its cursor went after a key, and to
    // say so where that reads the same, as on one empty line and the next.
    property bool answers: false
    property bool echoes: false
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
    // On an empty line no answer can also mean another empty line above. One
    // mark back tells: from the start of everything it goes to the line below,
    // and that is answered.
    property bool checking: false
    // The marks are to be let go of, not deleted, once that is known.
    property bool dropping: false
    // The last key sent and the last thing said, and the slowest answer seen in
    // this field. An answer to an earlier key reads like one to the last.
    property real keyAt: 0
    property real toldAt: 0
    property real asked: 0
    property real lag: 0
    // Something was selected before the slide, and is being let go of.
    property bool settling: false
    property var selected: null

    // A flick is over within this, so nothing is tried before.
    readonly property int flick: 240
    // An application answers a key within this, and has said all it had to
    // say of the keys before it once it is quiet for as long as that.
    readonly property int answer: 150
    readonly property real quiet: Math.max(60, Math.min(answer, lag * 2))
    function settled() {
        return Date.now() - Math.max(keyAt, toldAt) >= quiet;
    }
    property Timer edge: Timer { onTriggered: marks.waited() }
    function wait(time) {
        edge.interval = time;
        edge.restart();
    }
    function newField() {
        answers = echoes = false;
        lag = 0;
    }

    function begin(landedAt) {
        landed = landedAt;
        count = 0;
        raw = 0;
        lifting = asking = checking = dropping = settling = false;
        selected = null;
        asked = 0;
        edge.stop();
        running = true;
        const known = plain ? null : room();
        if (known && known.selected) {
            // Its end is where the count starts, so what was selected goes
            // first and the number holds for it too.
            selected = known;
            settling = true;
            step(known.rtl ? Qt.Key_Left : Qt.Key_Right, Qt.NoModifier);
            wait(answer);
        } else {
            base(known);
        }
    }
    function base(known) {
        // At a line's start, where a mark tried couldn't be told from none.
        const blind = known !== null && known.steps === 0 && (!answers || (known.whole === "" && !echoes));
        counting = plain || blind || (known !== null && known.rtl);
        most = known && !blind ? known.steps : Infinity;
        whole = known ? known.whole : "";
        said = most === 0 ? 0 : -1;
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
        if (settling || asking || checking || lifting) return;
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
        } else if (said === 0 && !answers) {
            ended = true;
            over = raw - most;
        } else if (said === 0 && Date.now() - landed >= flick && settled()) {
            asking = true;
            step(Qt.Key_Left, Qt.ShiftModifier);
            wait(answer);
        } else if (!edge.running) {
            wait(said === 0 ? quiet : answer);
        }
    }
    function set(next) {
        if (next === count) return;
        late = false;
        said = -1;
        if (!counting) {
            for (let i = count; i < next; ++i) step(Qt.Key_Left, Qt.ShiftModifier);
            for (let i = count; i > next; --i) step(Qt.Key_Right, Qt.ShiftModifier);
            keyAt = Date.now();
            if (asked === 0 && keyAt - toldAt > answer) asked = keyAt;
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
        toldAt = Date.now();
        if (asked > 0) {
            lag = Math.max(lag, toldAt - asked);
            asked = 0;
        }
        if (checking) {
            // The start of everything: marked again up to there.
            checking = false;
            step(Qt.Key_Left, Qt.ShiftModifier);
            return stopHere();
        }
        const moved = told.whole !== whole || told.steps > 0;
        if ((asking && (moved || whole === "")) || (late && moved)) {
            // There was a line above, and its break is marked.
            if (!moved) echoes = true;
            asking = late = ended = false;
            edge.stop();
            most += 1 + told.steps;
            count += 1;
        } else if (count > 0 && told.whole === whole && told.steps < most) {
            answers = true;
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
            if (whole === "" && !echoes) {
                checking = true;
                step(Qt.Key_Right, Qt.ShiftModifier);
                return wait(answer);
            }
            late = true;
            return stopHere();
        }
        if (checking) {
            // Another empty line was above, and the mark on it is back off.
            checking = false;
            return stopHere();
        }
        if (said !== 0) ended = true;
        follow();
    }
    // No more can be marked in this slide.
    function stopHere() {
        ended = true;
        edge.stop();
        if (lifting) finish();
        else follow();
    }

    function lift() {
        if (settling || asking || checking) lifting = true;
        else finish();
    }
    function finish() {
        edge.stop();
        if (dropping) return drop();
        if (count > 0) {
            for (let i = counting ? count : 1; i > 0; --i) step(Qt.Key_Backspace, Qt.NoModifier);
            took(count);
        }
        end();
    }
    // Lets go of the marks and deletes nothing.
    function drop() {
        if (!lifting && (asking || checking)) {
            lifting = dropping = true;
            return;
        }
        if (!counting && count > 0) step(Qt.Key_Right, Qt.NoModifier);
        end();
    }
    function end() {
        edge.stop();
        lifting = asking = checking = dropping = settling = running = false;
        count = 0;
    }
}
