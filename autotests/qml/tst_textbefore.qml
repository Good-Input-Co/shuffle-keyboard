/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtTest
import "../../src/qml"

// What the keys take to stand before the cursor, for applications that say it
// after every key, a letter behind, or not at all.
Item {
    TextBefore { id: written; kept: true }

    TestCase {
        name: "TextBefore"

        // An application: what it truly holds before the cursor, and how it
        // tells. "prompt" says each change; "behind" says, as text is put in,
        // what was there before that, and is silent of Delete and the arrows,
        // as Firefox does; "silent" never says anything.
        property string held
        property string kind
        function start(how, text) {
            kind = how;
            held = text;
            written.kept = true;
            written.reset();
            written.heard("");
            if (kind !== "silent") written.heard(text);
        }
        function put(count, text) {
            const before = held;
            held = held.slice(0, held.length - count) + text;
            if (kind === "prompt") written.heard(held);
            else if (kind === "behind") written.heard(before);
        }
        function type(text) {
            for (const c of text) { written.typed(c); put(0, c); }
        }
        function backspace() {
            written.deleted(false);
            held = held.slice(0, -1);
            if (kind === "prompt") written.heard(held);
        }
        function arrowLeft(to) {
            written.lost();
            held = to;
            if (kind === "prompt") written.heard(held);
        }
        // The finger moves the cursor: every application says so.
        function touched(to) {
            if (kind === "behind") written.heard(held);
            held = to;
            if (kind !== "silent") written.heard(held);
        }
        function later() { written.keyAt -= written.settle + 1; }

        function test_letters_data() { return [{ tag: "prompt" }, { tag: "behind" }]; }
        function test_letters(data) {
            start(data.tag, "Go ");
            type("hell");
            compare(written.text, "Go hell");
            later();
            verify(written.stands("hell"));
        }
        function test_deleting_is_followed_data() { return [{ tag: "prompt" }, { tag: "behind" }]; }
        function test_deleting_is_followed(data) {
            start(data.tag, "Go ");
            type("help");
            backspace();
            backspace();
            compare(written.text, held);
            verify(!written.stands("help"));
            later();
            verify(written.stands("he"));
            type("n");
            compare(written.text, "Go hen");
        }
        function test_a_moved_cursor_data() { return [{ tag: "prompt" }, { tag: "behind" }]; }
        function test_a_moved_cursor(data) {
            start(data.tag, "Go ");
            type("hel");
            touched("G");
            verify(!written.stands("hel"));
            compare(written.text, "G");
            // One letter to the left, just what one a letter behind said last.
            start(data.tag, "Go ");
            type("hel");
            later();
            touched("Go he");
            verify(!written.stands("hel"));
        }
        function test_a_key_that_moves_the_cursor() {
            start("prompt", "Go ");
            type("hel");
            arrowLeft("Go he");
            compare(written.text, "Go he");
            // Not told: not known, until what is said can be told by.
            start("behind", "Go ");
            type("now");
            arrowLeft("Go no");
            compare(written.text, null);
            compare(written.offerable(), null);
            written.typed("x");
            written.heard("Go now");
            held = "Go nox";
            compare(written.text, null);
            type("y");
            compare(written.text, "Go noxy");
        }
        function test_a_word_taken_data() { return [{ tag: "prompt" }, { tag: "behind" }]; }
        function test_a_word_taken(data) {
            start(data.tag, "Go ");
            type("hel");
            written.replaced(3, "help ");
            put(3, "help ");
            compare(written.text, "Go help ");
            later();
            verify(written.stands("help "));
            type("m");
            compare(written.text, "Go help m");
            touched("Go");
            verify(!written.stands("help "));
        }
        // One that is behind never confirms letters just typed, so nothing
        // typed there is ever changed; one that answers at once does.
        function test_only_the_application_confirms_data() { return [{ tag: "prompt" }, { tag: "behind" }, { tag: "silent" }]; }
        function test_only_the_application_confirms(data) {
            const prompt = data.tag === "prompt";
            start(data.tag, "Go ");
            type("teh");
            compare(written.confirms("teh"), prompt);
            verify(!written.confirms("eteh"));
            later();
            compare(written.confirms("teh"), prompt);
            // The first of two letters was there before.
            start(data.tag, "Go t");
            type("eh");
            verify(!written.confirms("teh"));
        }
        // Whatever is typed, deleted and moved, letters said to be confirmed
        // stand there.
        function test_what_is_confirmed_stands_there_data() { return [{ tag: "prompt" }, { tag: "behind" }, { tag: "silent" }]; }
        function test_what_is_confirmed_stands_there(data) {
            let seed = 7, confirmed = 0;
            const random = most => { seed = (seed * 48271) % 2147483647; return seed % most; };
            for (let round = 0; round < 400; ++round) {
                start(data.tag, ["", "a", "ba ab", "aa aab "][random(4)]);
                for (let step = 0; step < 30; ++step) {
                    const what = random(12);
                    if (what < 7) type("ab "[random(3)]);
                    else if (what === 7) backspace();
                    else if (what === 8) arrowLeft(held.slice(0, -1));
                    else if (what === 9) touched(held.slice(0, random(held.length + 1)));
                    else if (what === 10) later();
                    else { written.replaced(0, "ab"); put(0, "ab"); }
                    for (const letters of [/[ab]*$/.exec(written.text || "")[0], "a", "ab", "ba", "aab"]) {
                        if (!written.confirms(letters)) continue;
                        ++confirmed;
                        verify(held.endsWith(letters), "'" + letters + "' in '" + held + "'");
                    }
                }
            }
            if (data.tag === "prompt") verify(confirmed > 1000);
            if (data.tag === "silent") compare(confirmed, 0);
        }
        function test_a_doubled_letter_after_the_cursor_moved() {
            start("behind", "hel");
            arrowLeft("hel");
            written.typed("l");
            written.heard("hel");
            compare(written.text, null);
        }
        function test_said_between_out_and_in() {
            start("behind", "Go ");
            type("help ");
            written.replaced(1, ".");
            written.heard("Go help");
            compare(written.text, "Go help.");
            written.typed(" ");
            written.heard("Go help.");
            compare(written.guess("Go help."), "Go help. ");
        }
        function test_first_letters_not_kept() {
            // An empty field that may be a password's keeps nothing until it
            // is seen to share its text.
            start("behind", "");
            written.kept = false;
            written.typed("h");
            written.heard("");
            written.typed("e");
            written.kept = true;
            written.heard("h");
            compare(written.text, null);
            compare(written.guess("h"), null);
            held = "he";
            type("l");
            compare(written.text, "hel");
            type("l");
            compare(written.text, "hell");
        }
        function test_nothing_is_kept_of_a_password() {
            start("prompt", "Go ");
            type("ab");
            written.kept = false;
            compare([written.text, written.said, written.past.length, written.last, written.since], [null, null, 0, "", ""]);
            written.typed("s");
            written.heard("s");
            compare([written.text, written.past.length, written.last, written.since], [null, 0, null, ""]);
        }
        function test_one_that_never_tells() {
            start("silent", "");
            type("hel");
            compare(written.offerable(), null);
            verify(written.stands("hel"));
            later();
            verify(!written.stands("hel"));
        }
        function test_with_something_selected_only_that_goes() {
            start("behind", "Go ");
            written.deleted(true);
            compare(written.text, "Go ");
        }
        function test_the_application_changes_the_text() {
            start("prompt", "");
            type("te");
            written.typed("h");
            held = "the ";
            written.heard(held);
            compare(written.text, "the ");
        }
        function test_a_guess_for_the_capital() {
            start("behind", "Yes.");
            type(" ");
            compare(written.guess("Yes."), "Yes. ");
            compare(written.guess("Yes.\u00a0"), "Yes. ");
        }
    }
}
