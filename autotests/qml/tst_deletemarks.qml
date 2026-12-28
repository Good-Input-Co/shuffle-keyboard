/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtTest
import "../../src/qml"

// INPUT.md § Delete, against an application that holds lines of text and
// answers each key a moment later, as real ones do.
Item {
    id: app

    property var lines: []
    property int line: 0
    property int cursor: 0
    property var anchor: null
    property int keys: 0
    // Says where the cursor is after each key.
    property bool speaks: true
    // Says so again where it reads the same as before.
    property bool echoes: true
    property string saidLast: ""
    property bool rtl: false
    property var queue: []

    function at(l, c) { return { line: l, cursor: c }; }
    function told() {
        const a = anchor, before = a && a.line === line ? Math.min(a.cursor, cursor) : cursor;
        return { steps: before, whole: lines[line], rtl: rtl, selected: a !== null };
    }
    function press(key, modifiers) {
        keys += 1;
        const was = JSON.stringify([line, cursor, anchor, lines]);
        const move = by => {
            if (by < 0 && cursor > 0) cursor -= 1;
            else if (by < 0 && line > 0) { line -= 1; cursor = lines[line].length; }
            else if (by > 0 && cursor < lines[line].length) cursor += 1;
            else if (by > 0 && line < lines.length - 1) { line += 1; cursor = 0; }
        };
        if (key === Qt.Key_Backspace) {
            if (anchor === null) anchor = at(line, cursor), move(-1);
            const [a, b] = [anchor, at(line, cursor)].sort((x, y) => x.line - y.line || x.cursor - y.cursor);
            lines.splice(a.line, b.line - a.line + 1, lines[a.line].slice(0, a.cursor) + lines[b.line].slice(b.cursor));
            line = a.line;
            cursor = a.cursor;
            anchor = null;
        } else if (modifiers & Qt.ShiftModifier) {
            if (anchor === null) anchor = at(line, cursor);
            move(key === Qt.Key_Left ? -1 : 1);
            if (anchor.line === line && anchor.cursor === cursor) anchor = null;
        } else if (anchor !== null) {
            const ends = [anchor, at(line, cursor)].sort((x, y) => x.line - y.line || x.cursor - y.cursor);
            const to = ends[key === Qt.Key_Left ? 0 : 1];
            line = to.line;
            cursor = to.cursor;
            anchor = null;
        } else {
            move(key === Qt.Key_Left ? -1 : 1);
        }
        if (speaks && JSON.stringify([line, cursor, anchor, lines]) !== was) {
            const now = JSON.stringify([line === (anchor || {}).line && anchor.cursor, cursor, lines[line]]);
            if (echoes || now !== saidLast) {
                queue.push(told());
                answer.start();
            }
            saidLast = now;
        }
    }
    function marked() {
        if (anchor === null) return 0;
        const place = p => lines.slice(0, p.line).reduce((n, l) => n + l.length + 1, 0) + p.cursor;
        return Math.abs(place(anchor) - place(at(line, cursor)));
    }
    Timer {
        id: answer
        interval: 12
        onTriggered: {
            while (app.queue.length > 0) marks.heard(app.queue.shift());
        }
    }

    DeleteMarks {
        id: marks
        room: () => {
            const known = app.told();
            if (known.selected && app.anchor.line === app.line) known.steps = Math.max(app.anchor.cursor, app.cursor);
            return known;
        }
        onStep: (key, modifiers) => app.press(key, modifiers)
    }
    SignalSpy { id: took; target: marks; signalName: "took" }

    TestCase {
        name: "DeleteMarks"
        when: windowShown

        function init() {
            app.speaks = app.echoes = true;
            marks.newField();
            marks.answers = true;
            app.rtl = false;
            app.queue = [];
            marks.plain = false;
            marks.end();
            took.clear();
        }
        function text(lines, line, cursor) {
            app.lines = lines;
            app.line = line === undefined ? lines.length - 1 : line;
            app.cursor = cursor === undefined ? lines[app.line].length : cursor;
            app.anchor = null;
            app.keys = 0;
            app.queue = [];
            app.saidLast = JSON.stringify([false, app.cursor, app.lines[app.line]]);
        }
        function slide(...stops) {
            marks.begin(Date.now() - 300);
            for (const stop of stops) go(stop);
        }
        function asks() {
            for (let i = 0; i < 200 && !marks.asking; ++i) wait(2);
            verify(marks.asking);
        }
        function go(stop) {
            const from = marks.raw;
            for (let i = 1; i <= 5; ++i) {
                marks.to(Math.round(from + (stop - from) * i / 5));
                wait(16);
            }
            tryVerify(() => !marks.asking && !marks.checking && !marks.settling && !marks.edge.running);
            wait(20);
            compare(marks.count, app.marked(), "at " + stop);
        }

        function test_stops_at_the_start_and_counts_down_at_once() {
            text(["eleven char"]);
            slide(30);
            compare(marks.count, 11);
            go(28);
            compare(marks.count, 9);
            go(30);
            compare(marks.count, 11);
            go(15);
            compare(marks.count, 0);
            go(18);
            compare(marks.count, 3);
            marks.lift();
            compare(app.lines, ["eleven c"]);
            compare(took.count, 1);
        }
        function test_goes_on_over_line_breaks() {
            text(["one", "", "two", "three"]);
            slide(6);
            compare(marks.count, 6);
            go(12);
            compare(marks.count, 12);
            go(30);
            compare(marks.count, 14);
            go(23);
            compare(marks.count, 7);
            marks.lift();
            compare(app.lines, ["one", "", "tw"]);
        }
        function test_a_lift_waits_for_the_answer() {
            text(["one", "two"]);
            marks.begin(Date.now() - 300);
            marks.to(3);
            wait(40);
            marks.to(6);
            asks();
            marks.lift();
            wait(200);
            compare(marks.running, false);
            compare(app.lines, ["one"]);
            // Nothing above: nothing more goes.
            text(["", "x"], 0, 0);
            marks.begin(Date.now() - 300);
            marks.to(2);
            marks.lift();
            wait(200);
            compare(app.lines, ["", "x"]);
            compare(app.cursor, 0);
        }
        function test_a_flick_tries_nothing_past_the_start() {
            text(["one", "two"], 1, 0);
            marks.begin(Date.now());
            marks.to(3);
            compare(app.keys, 0);
            verify(!marks.counting);
            marks.drop();
            compare(app.keys, 0);
        }
        function test_empty_lines_one_above_another_data() {
            return [{ tag: "said again", echoes: true }, { tag: "not said again", echoes: false }];
        }
        function test_empty_lines_one_above_another(row) {
            app.echoes = row.echoes;
            text(["x", "", "", "", "ab"]);
            for (const stop of [3, 4, 5, 6, 7, 12]) {
                const lines = app.lines.slice();
                slide(stop);
                go(stop);
                marks.lift();
                wait(60);
                compare(took.count > 0 ? took.signalArguments[took.count - 1][0] : 0, lines.join("\n").length - app.lines.join("\n").length, "slide " + stop);
                compare(app.anchor, null);
                took.clear();
                text(["x", "", "", "", "ab"]);
            }
            // From an empty line, with others above, below and neither.
            for (const from of [0, 1, 2]) {
                text(["", "", "", "b"], from, 0);
                marks.begin(Date.now() - 300);
                marks.to(6);
                wait(400);
                // Said again, the start is known; otherwise it is counted.
                compare(marks.count, row.echoes ? from : 6);
                marks.lift();
                wait(60);
                compare(app.anchor, null);
                compare(app.lines.length, 4 - from);
                took.clear();
            }
        }
        function test_asks_only_where_a_key_was_answered() {
            marks.newField();
            text(["one", "two"], 1, 0);
            marks.begin(Date.now() - 300);
            marks.to(3);
            wait(200);
            compare(app.keys, 0);
            compare(marks.count, 3);
            marks.lift();
            compare(app.lines, ["otwo"]);
            text(["one", "two"]);
            slide(2);
            verify(marks.answers);
            go(5);
            compare(marks.count, 5);
        }
        function test_a_slide_taken_back_while_asking() {
            text(["one", "two"], 1, 0);
            marks.begin(Date.now() - 300);
            marks.to(2);
            asks();
            marks.drop();
            wait(200);
            compare(app.lines, ["one", "two"]);
            compare(app.anchor, null);
            compare(marks.running, false);
        }
        function test_turning_back_fast_at_a_lines_start_data() {
            return [{ tag: "quick", late: 12 }, { tag: "slow", late: 70 }];
        }
        // An answer to an earlier key is not one to the mark tried last.
        function test_turning_back_fast_at_a_lines_start(row) {
            answer.interval = row.late;
            // Enough that a busy machine's answers are still in time.
            marks.answer = 700;
            for (const stops of [[3, 4, 1, 4], [2, 1, 4, 1, 5], [3, 1, 3], [5, 0, 5]]) {
                text(["", "a"]);
                marks.begin(Date.now() - 300);
                for (const stop of stops) {
                    marks.to(stop);
                    wait(20);
                }
                wait(200);
                tryVerify(() => !marks.edge.running && app.queue.length === 0, 5000);
                compare(marks.count, app.marked(), JSON.stringify(stops));
                marks.lift();
                wait(100);
                compare(app.anchor, null);
            }
            answer.interval = 12;
            marks.answer = 150;
        }
        function test_the_cursor_in_the_middle() {
            text(["one two three"], 0, 7);
            slide(20);
            compare(marks.count, 7);
            marks.lift();
            compare(app.lines, [" three"]);
        }
        function test_what_was_selected_goes_first_and_is_counted_data() {
            return [{ tag: "forwards", from: 4, to: 7 }, { tag: "backwards", from: 7, to: 4 }];
        }
        function test_what_was_selected_goes_first_and_is_counted(row) {
            for (const speaks of [true, false]) {
                app.speaks = speaks;
                text(["one two three"], 0, row.to);
                app.anchor = app.at(0, row.from);
                slide(5);
                compare(marks.count, 5);
                go(20);
                compare(marks.count, 7);
                go(18);
                marks.lift();
                compare(app.lines, ["on three"]);
            }
        }
        function test_says_nothing_of_the_cursor() {
            app.speaks = false;
            marks.newField();
            text(["one", "two"]);
            slide(10);
            compare(marks.count, 3);
            go(9);
            compare(marks.count, 2);
            marks.lift();
            compare(app.lines, ["one", "t"]);
            // At a line's start it can't be told what is above.
            text(["one", "two"], 1, 0);
            marks.begin(Date.now() - 300);
            marks.to(2);
            compare(app.keys, 0);
            marks.lift();
            compare(app.lines, ["ontwo"]);
        }
        function test_right_to_left_is_counted_to_its_start() {
            app.rtl = true;
            text(["\u05e9\u05dc\u05d5\u05dd"]);
            marks.begin(Date.now() - 300);
            marks.to(9);
            compare(marks.count, 4);
            marks.to(8);
            compare(marks.count, 3);
            compare(app.keys, 0);
            marks.lift();
            compare(app.lines, ["\u05e9"]);
        }
        function test_no_text_shared_has_no_start() {
            marks.plain = true;
            text(["ab"]);
            marks.begin(Date.now() - 300);
            marks.to(9);
            compare(marks.count, 9);
            compare(app.keys, 0);
            marks.lift();
            compare(app.keys, 9);
        }
    }
}
