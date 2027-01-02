/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtTest
import "../../src/qml"
import "../../src/qml/KeyLanguages.js" as KeyLanguages

// The key field against docs/KEYBOARD-CONTRACT.md § Layout and docs/INPUT.md
// § Keys, § Flicks, § Caret trackpad and § Delete, driven by touch.
Item {
    id: window
    width: 1800
    height: 500

    KeyField {
        id: field
        x: 40
        y: 40
        unitWidth: 100
        keyGap: 8
        width: implicitWidth
        height: 4 * 100 + 3 * 8
    }

    SignalSpy { id: sent; target: field; signalName: "keyRequested" }
    SignalSpy { id: hidden; target: field; signalName: "hideRequested" }
    SignalSpy { id: meta; target: field; signalName: "metaRequested" }

    TestCase {
        name: "KeyField"
        when: windowShown

        function init() {
            field.language = "en_US";
            field.phone = false;
            field.activeLayer = "letters";
            field.shiftActive = false;
            field.capsActive = false;
            field.controlActive = false;
            field.altActive = false;
            field.controlLocked = false;
            field.altLocked = false;
            field.lastControlTap = 0;
            field.lastAltTap = 0;
            field.terminal = false;
            field.silent = false;
            field.unsure = false;
            field.wordAt = 0;
            field.prose = false;
            field.shiftOffered = false;
            field.reach = 0;
            field.catchesMisses = false;
            field.typed = "";
            field.typedAt = 0;
            field.lastSpace = 0;
            field.marks.end();
            field.lastShiftTap = 0;
            sent.clear();
            hidden.clear();
            meta.clear();
        }

        function find(kind, ch) {
            for (const key of field.keys) {
                if (key.kind === kind && (ch === undefined || key.ch === ch)) return key;
            }
            fail("no key " + kind + " " + ch);
        }
        function centre(key) { return Qt.point(key.x + key.w / 2, key.y + key.h / 2); }
        function tap(key) {
            const c = centre(key);
            touchEvent(field).press(0, field, c.x, c.y).commit();
            touchEvent(field).release(0, field, c.x, c.y).commit();
        }
        function tapChar(ch) { tap(find("char", ch)); }
        function texts() {
            const out = [];
            for (let i = 0; i < sent.count; ++i) out.push(sent.signalArguments[i][1]);
            return out;
        }
        function keysSent() {
            const out = [];
            for (let i = 0; i < sent.count; ++i) out.push([sent.signalArguments[i][0], sent.signalArguments[i][2]]);
            return out;
        }

        // ---- Layout ----

        function test_rows_begin_on_the_stagger() {
            const pitch = field.unitPitch;
            compare(find("char", "q").x / pitch, 1);
            compare(find("char", "a").x / pitch, 1.25);
            compare(find("char", "z").x / pitch, 1.75);
            compare(field.implicitWidth, 12.5 * pitch - field.keyGap);
        }

        function test_every_character_key_is_one_unit() {
            for (const key of field.keys) {
                if (key.kind === "char" && key.ch !== "/") compare(key.w, field.unitWidth, key.ch);
            }
            compare(find("char", "/").w, 1.75 * field.unitPitch - field.keyGap);
        }

        function test_right_edge_is_shared() {
            const edge = k => k.x + k.w;
            const right = edge(find("delete"));
            compare(edge(find("enter")), right);
            compare(edge(find("char", "/")), right);
            compare(edge(find("hide")), right);
            compare(right, field.implicitWidth);
        }

        function test_rows_read_as_the_contract() {
            const row = r => field.keys.filter(k => k.row === r).map(k => k.kind === "char" ? k.ch : k.kind).join(" ");
            compare(row(0), "num q w e r t y u i o p delete");
            compare(row(1), "tab a s d f g h j k l enter");
            compare(row(2), "shift z x c v b n m , . /");
            compare(row(3), "ctrl alt space dot hide");
        }

        // ---- Languages ----

        function rowOf(r) { return field.keys.filter(k => k.row === r && k.kind === "char").map(k => k.ch).join(""); }

        function test_each_language_has_its_letters_data() {
            return [
                { tag: "de_DE", rows: ["qwertzuiop", "asdfghjkl", "yxcvbnm,./"], needs: "äöüß" },
                { tag: "fr_FR", rows: ["azertyuiop", "qsdfghjklm", "wxcvbn',./"], needs: "éèêëàâæùûçîïôœÿ" },
                { tag: "es_ES", rows: ["qwertyuiop", "asdfghjklñ", "zxcvbnm,./"], needs: "áéíóúüñ¿¡" },
                { tag: "es_MX", rows: ["qwertyuiop", "asdfghjklñ", "zxcvbnm,./"], needs: "áéíóúüñ¿¡" },
                { tag: "pt_BR", rows: ["qwertyuiop", "asdfghjklç", "zxcvbnm,./"], needs: "ãõáéíóúâêôàç" },
                { tag: "pt_PT", rows: ["qwertyuiop", "asdfghjklç", "zxcvbnm,./"], needs: "ãõáéíóúâêôàç" },
                { tag: "it_IT", rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,./"], needs: "àèéìòù" },
                { tag: "nl_NL", rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,./"], needs: "ëïéóü" },
                { tag: "pl_PL", rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,./"], needs: "ąćęłńóśźż" },
                { tag: "en_GB", rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,./"], needs: "" }
            ];
        }
        function test_each_language_has_its_letters(data) {
            field.language = data.tag;
            for (let r = 0; r < 3; ++r) compare(rowOf(r), data.rows[r]);
            const letters = data.rows.join("");
            for (let at = 0; at < 26; ++at) verify(letters.includes(String.fromCharCode(97 + at)));
            const offered = letters + Object.values(field.accents).join("");
            for (const ch of data.needs) verify(offered.includes(ch), ch);
            for (const held in field.accents) verify(letters.includes(held), held);
            // The block keeps its edge, and no key loses its size.
            for (const kind of ["delete", "enter", "hide"]) {
                const key = find(kind);
                compare(key.x + key.w, field.implicitWidth, kind);
                verify(key.w >= field.unitWidth, kind);
            }
            compare(find("char", "/").x + find("char", "/").w, field.implicitWidth);
            // The digits stay where they are, and no key flicks to nothing.
            compare(rowOf(0).split("").map(ch => field.flicks[ch]).join(""), "1234567890");
            for (const key of field.keys) {
                if (key.kind === "char") verify(field.flicks[key.ch], key.ch);
            }
        }

        function test_every_listed_language_has_keys() {
            for (const name of KeyLanguages.names) compare(KeyLanguages.nameFor(name), name);
        }

        function test_a_locale_finds_its_keys_data() {
            return [
                { tag: "de_AT", keys: "de_DE" }, { tag: "de_CH.UTF-8", keys: "de_DE" }, { tag: "fr_BE", keys: "fr_FR" },
                { tag: "fr_CA", keys: "en_US" }, { tag: "fr_CH", keys: "de_DE" }, { tag: "es_AR", keys: "es_ES" },
                { tag: "pt", keys: "pt_BR" }, { tag: "ja_JP", keys: "en_US" }, { tag: "zh_CN", keys: "en_US" },
                { tag: "ko_KR", keys: "en_US" }, { tag: "C", keys: "en_US" }, { tag: "", keys: "en_US" }
            ];
        }
        function test_a_locale_finds_its_keys(data) {
            compare(KeyLanguages.nameFor(data.tag), data.keys);
        }

        function test_a_letter_key_past_z_has_a_capital() {
            field.language = "es_ES";
            tapChar("ñ");
            field.shiftActive = true;
            compare(field.labelFor(find("char", "ñ")), "Ñ");
            tapChar("ñ");
            compare(texts(), ["ñ", "Ñ"]);
            compare(sent.signalArguments[1][2], Qt.ShiftModifier);
        }

        // Held and lifted, a key types its likeliest accent.
        function test_a_held_key_types_the_likeliest_data() {
            return [
                { tag: "de_DE", ch: "s", types: "ß" }, { tag: "de_DE", ch: "a", types: "ä" }, { tag: "fr_FR", ch: "e", types: "é" },
                { tag: "fr_FR", ch: "a", types: "à" }, { tag: "es_ES", ch: "/", types: "¿" }, { tag: "pt_BR", ch: "a", types: "ã" },
                { tag: "it_IT", ch: "e", types: "è" }, { tag: "nl_NL", ch: "e", types: "ë" }, { tag: "pl_PL", ch: "l", types: "ł" },
                { tag: "pl_PL", ch: "z", types: "ż" }
            ];
        }
        function test_a_held_key_types_the_likeliest(data) {
            field.language = data.tag;
            const c = centre(find("char", data.ch));
            touchEvent(field).press(0, field, c.x, c.y).commit();
            tryVerify(() => field.accentPopup !== null);
            touchEvent(field).release(0, field, c.x, c.y).commit();
            compare(texts(), [data.types]);
        }

        function test_a_held_s_under_caps_is_one_capital() {
            field.language = "de_DE";
            field.capsActive = true;
            const c = centre(find("char", "s"));
            touchEvent(field).press(0, field, c.x, c.y).commit();
            tryVerify(() => field.accentPopup !== null);
            touchEvent(field).release(0, field, c.x, c.y).commit();
            compare(texts(), ["ẞ"]);
        }

        // ---- Keys ----

        function test_every_key_has_a_name_to_be_read() {
            const kept = field.activeLayer;
            for (const layer of ["letters", "symbols", "emoji"]) {
                field.activeLayer = layer;
                for (const key of field.keys) verify(field.spokenFor(key) !== "", layer + " " + key.kind);
            }
            field.activeLayer = kept;
        }

        function test_tap_types_on_lift() {
            const c = centre(find("char", "q"));
            touchEvent(field).press(0, field, c.x, c.y).commit();
            compare(sent.count, 0);
            touchEvent(field).release(0, field, c.x, c.y).commit();
            compare(texts(), ["q"]);
            compare(sent.signalArguments[0][0], Qt.Key_Q);
        }

        function test_overlapping_thumbs_keep_their_order() {
            const a = centre(find("char", "a")), s = centre(find("char", "s"));
            touchEvent(field).press(0, field, a.x, a.y).commit();
            touchEvent(field).move(0, field, a.x, a.y).press(1, field, s.x, s.y).commit();
            compare(texts(), ["a"]);
            touchEvent(field).release(0, field, a.x, a.y).move(1, field, s.x, s.y).commit();
            compare(texts(), ["a"]);
            touchEvent(field).release(1, field, s.x, s.y).commit();
            compare(texts(), ["a", "s"]);
        }

        function test_slide_off_types_nothing() {
            // Off the characters: Delete is not one, and above there is nothing.
            const q = centre(find("char", "q")), del = centre(find("delete"));
            touchEvent(field).press(0, field, q.x, q.y).commit();
            touchEvent(field).move(0, field, del.x, del.y).commit();
            touchEvent(field).release(0, field, del.x, del.y).commit();
            compare(sent.count, 0);
            touchEvent(field).press(0, field, q.x, q.y).commit();
            touchEvent(field).move(0, field, q.x, q.y - 120).commit();
            touchEvent(field).release(0, field, q.x, q.y - 120).commit();
            compare(sent.count, 0);
        }

        function typed() {
            let out = "";
            for (let i = 0; i < sent.count; ++i) out += sent.signalArguments[i][0] === Qt.Key_Backspace ? "<" : sent.signalArguments[i][1];
            return out;
        }
        function test_sliding_takes_the_key_it_comes_to() {
            const from = centre(find("char", "g")), to = centre(find("char", "h"));
            const touch = touchEvent(field);
            touch.press(1, field, from.x, from.y).commit();
            touch.move(1, field, to.x, to.y).commit();
            touch.release(1, field, to.x, to.y).commit();
            compare(typed(), "h");
            // A flick down starts on the key it lands on, and nowhere else.
            touch.press(1, field, from.x, from.y).commit();
            touch.move(1, field, to.x, to.y).commit();
            touch.move(1, field, to.x, to.y + 48).commit();
            touch.release(1, field, to.x, to.y + 48).commit();
            compare(typed(), "hh");
        }
        function test_sliding_from_shift_and_123() {
            const touch = touchEvent(field);
            const shift = centre(find("shift")), z = centre(find("char", "z"));
            touch.press(1, field, shift.x, shift.y).commit();
            touch.move(1, field, z.x, z.y).commit();
            touch.release(1, field, z.x, z.y).commit();
            compare(typed(), "Z");
            verify(!field.shiftActive);
            const num = centre(find("num")), q = centre(find("char", "q"));
            touch.press(1, field, num.x, num.y).commit();
            touch.move(1, field, q.x, q.y).commit();
            tryCompare(field, "activeLayer", "symbols");
            touch.release(1, field, q.x, q.y).commit();
            compare(typed(), "Z1");
            compare(field.activeLayer, "letters");
        }
        function test_held_shift_and_123_are_for_other_fingers() {
            const touch = touchEvent(field);
            const shift = centre(find("shift")), p = centre(find("char", "p")), o = centre(find("char", "o"));
            let held = shift;
            touch.press(1, field, shift.x, shift.y).commit();
            touch.move(1, field, held.x, held.y).press(2, field, p.x, p.y).commit();
            touch.move(1, field, held.x, held.y).release(2, field, p.x, p.y).commit();
            touch.move(1, field, held.x, held.y).press(2, field, o.x, o.y).commit();
            touch.release(1, field, shift.x, shift.y).move(2, field, o.x, o.y).commit();
            touch.release(2, field, o.x, o.y).commit();
            compare(typed(), "PO");
            verify(!field.shiftActive);
            const num = centre(find("num"));
            held = num;
            touch.press(1, field, num.x, num.y).commit();
            touch.move(1, field, held.x, held.y).press(2, field, p.x, p.y).commit();
            touch.move(1, field, held.x, held.y).release(2, field, p.x, p.y).commit();
            compare(field.activeLayer, "symbols");
            touch.release(1, field, num.x, num.y).commit();
            compare(typed(), "PO0");
            compare(field.activeLayer, "letters");
        }
        function test_held_ctrl_is_a_chord() {
            const touch = touchEvent(field);
            const ctrl = centre(find("ctrl")), c = centre(find("char", "c"));
            touch.press(1, field, ctrl.x, ctrl.y).commit();
            touch.move(1, field, ctrl.x, ctrl.y).press(2, field, c.x, c.y).commit();
            touch.move(1, field, ctrl.x, ctrl.y).release(2, field, c.x, c.y).commit();
            compare(sent.signalArguments[0][2], Qt.ControlModifier);
            verify(field.controlActive);
            touch.release(1, field, ctrl.x, ctrl.y).commit();
            verify(!field.controlActive);
        }
        function test_two_spaces_make_a_full_stop() {
            const space = Qt.point(find("space").x + 60, centre(find("space")).y);
            function tapSpace() {
                const touch = touchEvent(field);
                touch.press(1, field, space.x, space.y).commit();
                touch.release(1, field, space.x, space.y).commit();
            }
            let ended = 0;
            field.prose = true;
            field.endSentence = () => { ended += 1; return true; };
            tap(find("char", "a")); tapSpace(); tapSpace();
            compare(typed(), "a ");
            compare(ended, 1);
            tapSpace(); tapSpace();
            compare(typed(), "a   ");
            compare(ended, 1);
            // An application that does not share its text gets both spaces.
            sent.clear();
            field.endSentence = () => false;
            tap(find("char", "a")); tapSpace(); tapSpace();
            compare(typed(), "a  ");
            sent.clear();
            field.prose = false;
            tap(find("char", "a")); tapSpace(); tapSpace();
            compare(typed(), "a  ");
            compare(field.typed, "");
        }
        // A tap this far across from a letter's middle, in keys.
        function tapOff(letter, across) {
            const at = centre(find("char", letter));
            const touch = touchEvent(field);
            const x = at.x + across * field.unitPitch;
            touch.press(1, field, x, at.y).commit();
            touch.release(1, field, x, at.y).commit();
        }
        function test_a_near_miss_takes_the_likelier_letter_data() {
            return [
                { tag: "thats, not thsts", before: "th", under: "s", across: -0.42, want: "a" },
                { tag: "quit, not qyit", before: "q", under: "y", across: 0.45, want: "u" },
                { tag: "the middle is sure", before: "th", under: "s", across: -0.35, want: "s" },
                { tag: "the likelier one stays", before: "th", under: "a", across: 0.45, want: "a" },
                { tag: "nothing known, nothing moved", before: "", under: "s", across: -0.42, want: "s" },
            ];
        }
        function test_a_near_miss_takes_the_likelier_letter(data) {
            field.prose = true;
            field.catchesMisses = true;
            field.typed = data.before;
            tapOff(data.under, data.across);
            compare(typed(), data.want);
        }
        function test_near_misses_stay_where_no_sentence_is_written() {
            field.catchesMisses = true;
            field.prose = false;
            tap(find("char", "t")); tap(find("char", "h"));
            tapOff("s", -0.42);
            compare(typed(), "ths");
            field.prose = true;
            field.catchesMisses = false;
            field.typed = "th";
            sent.clear();
            tapOff("s", -0.42);
            compare(typed(), "s");
        }
        function test_a_flick_is_for_the_key_flicked() {
            field.prose = true;
            field.catchesMisses = true;
            field.typed = "th";
            const at = centre(find("char", "s"));
            const x = at.x - 0.42 * field.unitPitch;
            const touch = touchEvent(field);
            touch.press(1, field, x, at.y).commit();
            for (let step = 1; step <= 6; ++step) touch.move(1, field, x, at.y + field.flickDistance * step / 5).commit();
            touch.release(1, field, x, at.y + field.flickDistance * 1.2).commit();
            compare(typed(), "@");
        }
        function test_nothing_of_a_password_is_kept() {
            field.prose = true;
            tap(find("char", "a"));
            compare(field.typed, "a");
            field.prose = false;
            compare(field.typed, "");
            tap(find("char", "b"));
            compare(field.typed, "");
        }
        function test_letters_return_after_a_symbol_and_a_space() {
            const space = Qt.point(find("space").x + 60, centre(find("space")).y);
            field.prose = true;
            field.activeLayer = "symbols";
            tap(find("char", "1"));
            compare(field.activeLayer, "symbols");
            const touch = touchEvent(field);
            touch.press(1, field, space.x, space.y).commit();
            touch.release(1, field, space.x, space.y).commit();
            compare(field.activeLayer, "letters");
        }
        function test_a_sentence_begins_data() {
            return [
                { tag: "empty", text: "", begins: true }, { tag: "word", text: "Hello ", begins: false },
                { tag: "stop", text: "Hello. ", begins: true }, { tag: "no space", text: "goodinput.", begins: false },
                { tag: "quoted", text: "\"Really?\" ", begins: true }, { tag: "line", text: "Hello\n", begins: true },
                { tag: "comma", text: "Hello, ", begins: false }
            ];
        }
        function test_a_sentence_begins(data) { compare(field.beginsSentence(data.text), data.begins); }
        function test_an_application_may_be_a_letter_behind_data() {
            return [
                { tag: "caught up", shared: "Yes. ", typed: ". ", text: "Yes. " },
                { tag: "a space behind", shared: "Yes.", typed: ". ", text: "Yes. " },
                { tag: "a letter behind", shared: "Yes. ", typed: " t", text: "Yes. t" },
                { tag: "a hard space", shared: "Yes.\u00a0", typed: ". ", text: "Yes.\u00a0" },
                { tag: "the first letter", shared: "", typed: "t", text: "" }
            ];
        }
        function test_an_application_may_be_a_letter_behind(data) {
            field.typed = data.typed;
            field.typedAt = Date.now();
            compare(field.asTyped(data.shared), data.text);
            // Long after, the cursor may be anywhere.
            field.typedAt = Date.now() - 1000;
            compare(field.asTyped(data.shared), data.shared);
        }
        // An emptied message box in Firefox is told of after its first letter.
        function test_no_sentence_begins_right_behind_a_letter() {
            field.unsure = true;
            tapChar("t");
            compare(field.typed, "");
            verify(field.inWord());
            tap(find("space"));
            verify(!field.inWord());
            tapChar("t");
            tap(find("enter"));
            verify(!field.inWord());
            tapChar("t");
            field.wordAt -= 1000;
            // Long after, the cursor may be anywhere.
            verify(!field.inWord());
        }
        // Firefox says a box that asks for capitals is empty once more after its
        // first letter.
        function test_an_empty_field_begins_a_sentence_once() {
            verify(field.mayBegin("", true, null));
            verify(!field.mayBegin("", false, null));
            tapChar("t");
            verify(!field.mayBegin("", true, "t"));
            verify(!field.mayBegin("", true, null));
            verify(!field.mayBegin("\n", true, "\nt"));
            // Emptied by the application, as a message is sent.
            verify(field.mayBegin("", true, ""));
            field.wordAt -= 1000;
            verify(field.mayBegin("", true, null));
        }
        function test_an_offered_capital_is_for_letters_alone() {
            field.offerCapital(true);
            verify(field.shiftActive);
            tap(find("char", "a"));
            compare(typed(), "A");
            verify(!field.shiftActive);
            field.offerCapital(true);
            tap(find("char", "/"));
            compare(typed(), "A/");
            field.offerCapital(true);
            tap(find("enter"));
            compare(sent.signalArguments[2][2], Qt.NoModifier);
            // Tapped off it stays off, and a Shift asked for is left alone.
            field.offerCapital(true);
            field.lastShiftTap = 0;
            tap(find("shift"));
            verify(!field.shiftActive);
            field.lastShiftTap = 0;
            tap(find("shift"));
            field.offerCapital(false);
            verify(field.shiftActive);
        }
        function test_a_touch_past_the_side_finds_its_key() {
            const key = find("num"), del = find("delete");
            field.reach = 8;
            const touch = touchEvent(field);
            touch.press(1, field, del.x + del.w + 6, del.y + 20).commit();
            touch.release(1, field, del.x + del.w + 6, del.y + 20).commit();
            compare(typed(), "<");
            touch.press(1, field, -6, key.y + 20).commit();
            touch.release(1, field, -6, key.y + 20).commit();
            compare(field.activeLayer, "symbols");
        }

        function test_shift_capitalises_and_lets_go() {
            tap(find("shift"));
            verify(field.shiftActive);
            tapChar("g");
            tapChar("g");
            compare(texts(), ["G", "g"]);
            compare(sent.signalArguments[0][2], Qt.ShiftModifier);
        }

        function test_shift_types_each_marks_ansi_shift() {
            const marks = { ",": "<", ".": ">", "/": "?" };
            for (const mark in marks) {
                tap(find("shift"));
                field.lastShiftTap = 0;
                tapChar(mark);
            }
            compare(texts(), Object.keys(marks).map(m => marks[m]));
        }

        function test_double_shift_is_caps_lock() {
            tap(find("shift"));
            tap(find("shift"));
            verify(field.capsActive);
            tapChar("a");
            tapChar("b");
            compare(texts(), ["A", "B"]);
            tap(find("shift"));
            verify(!field.capsActive && !field.shiftActive);
        }

        function test_ctrl_makes_a_chord() {
            tap(find("ctrl"));
            tapChar("c");
            compare(sent.signalArguments[0][0], Qt.Key_C);
            compare(sent.signalArguments[0][2], Qt.ControlModifier);
            verify(!field.controlActive);
        }

        function test_go_tab_and_esc() {
            tap(find("enter"));
            tap(find("tab"));
            tap(find("num"));
            tap(find("esc"));
            compare(keysSent().map(k => k[0]), [Qt.Key_Return, Qt.Key_Tab, Qt.Key_Escape]);
        }

        function flickDown(key) {
            const c = centre(key);
            touchEvent(field).press(0, field, c.x, c.y).commit();
            touchEvent(field).move(0, field, c.x, c.y + field.flickDistance).commit();
            touchEvent(field).release(0, field, c.x, c.y + field.flickDistance).commit();
        }

        function test_flicking_123_is_esc_with_its_modifiers() {
            compare(field.secondaryFor(find("num")), "Esc");
            flickDown(find("num"));
            compare(field.activeLayer, "letters");
            tap(find("ctrl"));
            tap(find("alt"));
            flickDown(find("num"));
            tap(find("shift"));
            flickDown(find("num"));
            compare(keysSent(), [[Qt.Key_Escape, 0],
                                 [Qt.Key_Escape, Qt.ControlModifier | Qt.AltModifier],
                                 [Qt.Key_Escape, Qt.ShiftModifier]]);
            verify(!field.controlActive && !field.altActive && !field.shiftActive);
            tap(find("num"));
            flickDown(find("num"));
            compare(field.activeLayer, "symbols");
            compare(sent.signalArguments[3][0], Qt.Key_Escape);
        }

        // Shift reaches the application with Go, Tab and Space, as a key press
        // with Shift held, so Shift+Enter, Shift+Tab and Shift+Space work.
        function test_shift_rides_on_go_tab_and_space() {
            for (const kind of ["enter", "tab", "space"]) {
                tap(find("shift"));
                field.lastShiftTap = 0;
                tap(find(kind));
            }
            compare(keysSent(), [[Qt.Key_Return, Qt.ShiftModifier], [Qt.Key_Tab, Qt.ShiftModifier], [Qt.Key_Space, Qt.ShiftModifier]]);
            for (let i = 0; i < sent.count; ++i) {
                const a = sent.signalArguments[i];
                verify(field.asShortcut(a[0], a[1], a[2]), "sent as a key press: " + a[0]);
            }
            verify(!field.shiftActive);
        }

        function test_tab_is_a_key_not_a_typed_tab() {
            tap(find("tab"));
            compare(sent.signalArguments[0][0], Qt.Key_Tab);
            compare(sent.signalArguments[0][1], "");
        }

        function test_shifted_letters_are_typed_not_pressed() {
            tap(find("shift"));
            tapChar("a");
            compare(texts(), ["A"]);
            verify(!field.asShortcut(Qt.Key_A, "A", Qt.ShiftModifier));
            verify(!field.asShortcut(Qt.Key_Space, " ", Qt.NoModifier));
            verify(!field.asShortcut(Qt.Key_Return, "\n", Qt.NoModifier));
            verify(field.asShortcut(Qt.Key_C, "c", Qt.ControlModifier));
        }

        function test_caret_carries_a_pending_modifier() {
            tap(find("shift"));
            const space = find("space");
            const start = Qt.point(space.x + space.w * 0.4, space.y + space.h / 2);
            touchEvent(field).press(0, field, start.x, start.y).commit();
            for (let i = 1; i <= 10; ++i) touchEvent(field).move(0, field, start.x + i * 10, start.y).commit();
            verify(field.shiftActive);
            touchEvent(field).release(0, field, start.x + 100, start.y).commit();
            verify(keysSent().length >= 4);
            verify(keysSent().every(k => k[0] === Qt.Key_Right && k[1] === Qt.ShiftModifier));
            verify(!field.shiftActive);
            sent.clear();
            tap(find("ctrl"));
            touchEvent(field).press(0, field, start.x + 100, start.y).commit();
            for (let i = 1; i <= 10; ++i) touchEvent(field).move(0, field, start.x + 100 - i * 10, start.y).commit();
            touchEvent(field).release(0, field, start.x, start.y).commit();
            verify(keysSent().every(k => k[0] === Qt.Key_Left && k[1] === Qt.ControlModifier));
            verify(!field.controlActive);
        }

        function test_double_ctrl_holds_ctrl_until_tapped() {
            tap(find("ctrl"));
            tap(find("ctrl"));
            verify(field.controlLocked);
            tapChar("z");
            tapChar("z");
            tapChar("z");
            compare(keysSent(), [[Qt.Key_Z, Qt.ControlModifier], [Qt.Key_Z, Qt.ControlModifier], [Qt.Key_Z, Qt.ControlModifier]]);
            verify(field.controlLocked);
            tap(find("ctrl"));
            verify(!field.controlLocked && !field.controlActive);
            sent.clear();
            tapChar("z");
            compare(keysSent(), [[Qt.Key_Z, 0]]);
        }

        function test_double_alt_holds_alt_and_shift_still_lets_go() {
            tap(find("alt"));
            tap(find("alt"));
            verify(field.altLocked);
            tap(find("shift"));
            tap(find("tab"));
            tap(find("tab"));
            compare(keysSent(), [[Qt.Key_Tab, Qt.AltModifier | Qt.ShiftModifier], [Qt.Key_Tab, Qt.AltModifier]]);
            verify(field.altLocked && !field.shiftActive);
        }

        function test_holds_let_go_when_the_keys_go() {
            tap(find("ctrl"));
            tap(find("ctrl"));
            tap(find("alt"));
            tap(find("alt"));
            verify(field.controlLocked && field.altLocked);
            field.releaseHolds();
            verify(!field.controlLocked && !field.altLocked);
        }

        function test_hide_and_tette_dot() {
            tap(find("hide"));
            tap(find("dot"));
            compare(hidden.count, 1);
            compare(meta.count, 1);
            compare(sent.count, 0);
        }

        // ---- Layers ----

        function test_symbols_layer() {
            tap(find("num"));
            compare(field.activeLayer, "symbols");
            compare(field.labelFor(find("num")), "ABC");
            const row = r => field.keys.filter(k => k.row === r).map(k => k.kind === "char" ? k.ch : k.kind).join(" ");
            compare(row(0), "num 1 2 3 4 5 6 7 8 9 0 delete");
            compare(row(1), "esc - = [ ] \\ ; ' ` / enter");
            compare(row(2), "emoji ! @ # $ % ^ & * ( )");
            tapChar("1");
            tap(find("delete"));
            compare(keysSent().map(k => k[0]), ["1".charCodeAt(0), Qt.Key_Backspace]);
            tap(find("num"));
            compare(field.activeLayer, "letters");
        }

        // ---- A phone's layout ----

        function test_a_phones_layout() {
            field.phone = true;
            const row = r => field.keys.filter(k => k.row === r).map(k => k.kind === "char" ? k.ch : k.kind).join(" ");
            compare(row(0), "q w e r t y u i o p");
            compare(row(1), "a s d f g h j k l");
            compare(row(2), "shift z x c v b n m delete");
            compare(row(3), "num dot space . enter hide");
            for (const layer of ["letters", "symbols"]) {
                field.activeLayer = layer;
                for (const key of field.keys)
                    verify(key.x >= 0 && key.x + key.w <= field.implicitWidth + 0.01, layer + " " + key.id);
            }
            field.activeLayer = "letters";
            tapChar("h");
            tapChar(".");
            flickDown(find("char", "q"));
            flickDown(find("char", "."));
            compare(texts(), ["h", ".", "1", ","]);
        }
        // Every letter and mark the full layout types, the phone's does as well,
        // whatever the language.
        function test_a_phone_types_every_mark_data() {
            return KeyLanguages.names.map(name => ({ tag: name }));
        }
        function test_a_phone_types_every_mark(data) {
            field.language = data.tag;
            const marks = () => {
                const all = new Set();
                for (const layer of ["letters", "symbols"]) {
                    field.activeLayer = layer;
                    for (const key of field.keys) {
                        if (key.kind !== "char") continue;
                        all.add(key.ch);
                        if (field.flickOf(key) !== "") all.add(field.flickOf(key));
                    }
                }
                return all;
            };
            const full = marks();
            field.phone = true;
            const phone = marks();
            for (const mark of full) verify(phone.has(mark), mark);
        }
        function test_a_phones_rows_follow_the_language() {
            field.phone = true;
            const rows = () => [0, 1, 2].map(r => field.keys.filter(k => k.row === r && k.kind === "char").map(k => k.ch).join(""));
            field.language = "de_DE";
            compare(rows(), ["qwertzuiop", "asdfghjkl", "yxcvbnm"]);
            field.language = "fr_FR";
            compare(rows(), ["azertyuiop", "qsdfghjklm", "wxcvbn'"]);
            field.language = "es_ES";
            compare(rows(), ["qwertyuiop", "asdfghjklñ", "zxcvbnm"]);
            for (const key of field.keys)
                verify(key.x >= 0 && key.x + key.w <= field.implicitWidth + 0.01, key.id);
        }
        function test_a_phones_ctrl_waits_for_a_letter() {
            field.phone = true;
            tap(find("num"));
            compare(field.labelFor(find("num")), "ABC");
            tap(find("ctrl"));
            compare(field.activeLayer, "letters");
            compare(field.labelFor(find("num")), "Ctrl");
            tapChar("c");
            compare(sent.signalArguments[0][2], Qt.ControlModifier);
            compare(field.labelFor(find("num")), "123");
            tap(find("num"));
            tap(find("alt"));
            tap(find("num"));
            compare(field.altActive, false);
            compare(field.activeLayer, "letters");
            tap(find("num"));
            tap(find("space"));
            tap(find("esc"));
            compare(sent.signalArguments[sent.count - 1][0], Qt.Key_Escape);
            compare(sent.signalArguments[sent.count - 2][1], " ");
        }

        function test_symbols_flick_to_their_ansi_shift() {
            tap(find("num"));
            const marks = { "-": "_", "=": "+", "[": "{", "]": "}", "\\": "|", ";": ":", "'": "\"", "`": "~", "/": "?" };
            for (const mark in marks) {
                const c = centre(find("char", mark));
                touchEvent(field).press(0, field, c.x, c.y).commit();
                touchEvent(field).move(0, field, c.x, c.y + field.flickDistance).commit();
                touchEvent(field).release(0, field, c.x, c.y + field.flickDistance).commit();
            }
            compare(texts(), Object.keys(marks).map(m => marks[m]));
        }

        function test_emoji_is_on_the_symbols_layer() {
            compare(field.keys.filter(k => k.kind === "emoji").length, 0);
            tap(find("num"));
            const emoji = find("emoji");
            compare(emoji.row, 2);
            compare(emoji.x, 0);
        }

        function test_emoji_panel_replaces_the_upper_rows() {
            tap(find("num"));
            tap(find("emoji"));
            compare(field.activeLayer, "emoji");
            compare(field.keys.filter(k => k.row < 3).length, 0);
            compare(field.labelFor(find("num")), "ABC");
            tap(find("num"));
            compare(field.activeLayer, "letters");
        }

        // ---- Flicks ----

        function test_flick_types_the_grey_character() {
            const q = centre(find("char", "q"));
            touchEvent(field).press(0, field, q.x, q.y).commit();
            touchEvent(field).move(0, field, q.x, q.y + field.flickDistance).commit();
            touchEvent(field).release(0, field, q.x, q.y + field.flickDistance).commit();
            compare(texts(), ["1"]);
        }

        function test_flick_leaves_shift_pending() {
            tap(find("shift"));
            const sc = centre(find("char", ","));
            touchEvent(field).press(0, field, sc.x, sc.y).commit();
            touchEvent(field).move(0, field, sc.x, sc.y + field.flickDistance).commit();
            touchEvent(field).release(0, field, sc.x, sc.y + field.flickDistance).commit();
            compare(texts(), ["<"]);
            verify(field.shiftActive);
        }

        function test_short_flick_is_a_tap() {
            const w = centre(find("char", "w"));
            touchEvent(field).press(0, field, w.x, w.y).commit();
            touchEvent(field).move(0, field, w.x, w.y + field.flickDistance * 0.3).commit();
            touchEvent(field).release(0, field, w.x, w.y + field.flickDistance * 0.3).commit();
            compare(texts(), ["w"]);
        }

        // A thumb rolling down as it lifts, the distance that typed "§" for
        // "n" on the device when a flick fired at a fifth of a key.
        function test_a_rolling_thumb_types_the_key() {
            const n = find("char", "n");
            const x = n.x + n.w / 2, y = n.y + n.h - 10;
            touchEvent(field).press(0, field, x, y).commit();
            touchEvent(field).move(0, field, x, y + field.rowHeight * 0.3).commit();
            touchEvent(field).release(0, field, x, y + field.rowHeight * 0.3).commit();
            compare(texts(), ["n"]);
        }

        function test_flick_short_of_full_types_the_key() {
            const e = centre(find("char", "e"));
            touchEvent(field).press(0, field, e.x, e.y).commit();
            touchEvent(field).move(0, field, e.x, e.y + field.flickDistance * 0.9).commit();
            touchEvent(field).release(0, field, e.x, e.y + field.flickDistance * 0.9).commit();
            compare(texts(), ["e"]);
        }

        function test_a_slanted_slide_is_not_a_flick() {
            const r = centre(find("char", "r"));
            const d = field.flickDistance;
            touchEvent(field).press(0, field, r.x, r.y).commit();
            touchEvent(field).move(0, field, r.x + d, r.y + d).commit();
            touchEvent(field).release(0, field, r.x + d, r.y + d).commit();
            verify(texts().indexOf("4") < 0);
        }

        // ---- Accents ----

        function test_held_vowel_offers_accents() {
            const e = find("char", "e");
            const c = centre(e);
            touchEvent(field).press(0, field, c.x, c.y).commit();
            wait(600);
            verify(field.accentPopup !== null);
            const p = field.accentPopup;
            // Above the key held, even on the top row, so the finger on the
            // key never covers them.
            verify(p.y + p.cellHeight + p.pad * 2 <= e.y);
            const second = p.x + p.pad + p.cellWidth * 1.5;
            touchEvent(field).move(0, field, second, c.y).commit();
            touchEvent(field).release(0, field, second, c.y).commit();
            compare(texts(), ["é"]);
            verify(field.accentPopup === null);
        }

        // Floating keys at the top of the display have no room above them.
        function test_accents_open_below_where_there_is_no_room() {
            field.ceiling = 0;
            const e = find("char", "e");
            const c = centre(e);
            touchEvent(field).press(0, field, c.x, c.y).commit();
            tryVerify(() => field.accentPopup !== null, 1500);
            const p = field.accentPopup;
            verify(p.y >= e.y + e.h);
            const second = p.x + p.pad + p.cellWidth * 1.5;
            const over = p.y + p.pad + p.cellHeight / 2;
            touchEvent(field).move(0, field, second, over).commit();
            touchEvent(field).release(0, field, second, over).commit();
            field.ceiling = -Infinity;
            compare(texts(), ["é"]);
        }

        function test_lifting_off_the_accents_types_nothing() {
            const c = centre(find("char", "a"));
            touchEvent(field).press(0, field, c.x, c.y).commit();
            wait(600);
            verify(field.accentPopup !== null);
            touchEvent(field).move(0, field, c.x, c.y + field.rowHeight * 2).commit();
            touchEvent(field).release(0, field, c.x, c.y + field.rowHeight * 2).commit();
            compare(sent.count, 0);
        }

        // ---- Caret trackpad ----

        function test_sliding_space_moves_the_cursor() {
            const space = find("space");
            const start = Qt.point(space.x + space.w * 0.4, space.y + space.h / 2);
            touchEvent(field).press(0, field, start.x, start.y).commit();
            for (let i = 1; i <= 10; ++i) touchEvent(field).move(0, field, start.x + i * 10, start.y).commit();
            verify(field.caretMoving);
            touchEvent(field).release(0, field, start.x + 100, start.y).commit();
            verify(!field.caretMoving);
            verify(keysSent().length >= 4);
            verify(keysSent().every(k => k[0] === Qt.Key_Right && k[1] === 0));
            verify(texts().indexOf(" ") < 0);
        }

        // The same stroke, however the touchscreen divides it into events,
        // moves the cursor the same number of steps: the travel that starts
        // the slide counts, and no event's remainder is lost.
        function test_the_same_slide_always_moves_the_same_distance_data() {
            return [
                { tag: "one event", events: 1 },
                { tag: "four events", events: 4 },
                { tag: "ten events", events: 10 },
                { tag: "thirty-three events", events: 33 },
                { tag: "a hundred events", events: 100 },
            ];
        }
        function test_the_same_slide_always_moves_the_same_distance(data) {
            const space = find("space");
            const travel = field.unitWidth;
            const steps = Math.floor(travel / field.caretStepX);
            for (const direction of [1, -1]) {
                sent.clear();
                const start = Qt.point(space.x + space.w * 0.4, space.y + space.h / 2);
                touchEvent(field).press(0, field, start.x, start.y).commit();
                for (let i = 1; i <= data.events; ++i) {
                    touchEvent(field).move(0, field, start.x + direction * travel * i / data.events, start.y).commit();
                }
                touchEvent(field).release(0, field, start.x + direction * travel, start.y).commit();
                const arrow = direction > 0 ? Qt.Key_Right : Qt.Key_Left;
                compare(keysSent().length, steps);
                verify(keysSent().every(k => k[0] === arrow && k[1] === 0));
            }
        }

        function test_holding_space_moves_the_cursor_up_and_down() {
            const space = find("space");
            const start = Qt.point(space.x + space.w * 0.4, space.y + space.h / 2);
            touchEvent(field).press(0, field, start.x, start.y).commit();
            wait(450);
            verify(field.caretMoving);
            touchEvent(field).move(0, field, start.x, start.y - field.caretStepY * 2.2).commit();
            touchEvent(field).release(0, field, start.x, start.y - field.caretStepY * 2.2).commit();
            compare(keysSent(), [[Qt.Key_Up, 0], [Qt.Key_Up, 0]]);
        }

        function test_tapping_space_types_a_space() {
            tap(find("space"));
            compare(texts(), [" "]);
        }

        function test_the_trackpad_mark_is_not_a_space() {
            const mark = field.markRect;
            touchEvent(field).press(0, field, mark.x + mark.width / 2, mark.y + mark.height / 2).commit();
            touchEvent(field).release(0, field, mark.x + mark.width / 2, mark.y + mark.height / 2).commit();
            compare(sent.count, 0);
        }

        function test_no_trackpad_mark_where_there_is_no_touchscreen() {
            verify(field.markRect.width > 0);
            field.trackpad = false;
            compare(field.markRect.width, 0);
            const space = find("space");
            touchEvent(field).press(0, field, space.x + space.w - 6, space.y + space.h / 2).commit();
            touchEvent(field).release(0, field, space.x + space.w - 6, space.y + space.h / 2).commit();
            compare(texts(), [" "]);
            field.trackpad = true;
        }

        // ---- Delete ----

        function dragDelete(steps, back) {
            const del = centre(find("delete"));
            const to = del.x - field.deleteStart - field.deleteStep * (steps - 0.5);
            touchEvent(field).press(0, field, del.x, del.y).commit();
            for (let x = del.x - 10; x >= to; x -= 10) touchEvent(field).move(0, field, x, del.y).commit();
            let end = to;
            if (back) {
                end = to + field.deleteStep * back;
                for (let x = to; x <= end; x += 10) touchEvent(field).move(0, field, x, del.y).commit();
            }
            wait(260);
            // Whatever the application shows, the key says how many.
            compare(field.labelFor(find("delete")), String(steps - (back || 0)));
            compare(field.glyphFor(find("delete")), "");
            touchEvent(field).release(0, field, end, del.y).commit();
            compare(field.labelFor(find("delete")), "");
            compare(field.glyphFor(find("delete")), "delete");
        }

        function test_delete_scrub_selects_then_deletes() {
            dragDelete(5, 2);
            const ks = keysSent();
            const lefts = ks.filter(k => k[0] === Qt.Key_Left && k[1] === Qt.ShiftModifier).length;
            const rights = ks.filter(k => k[0] === Qt.Key_Right && k[1] === Qt.ShiftModifier).length;
            compare(lefts - rights, 3);
            compare(ks[ks.length - 1], [Qt.Key_Backspace, 0]);
            compare(ks.filter(k => k[0] === Qt.Key_Backspace).length, 1);
            compare(field.markCount, 0);
        }

        function test_delete_scrub_counts_in_a_terminal() {
            field.terminal = true;
            dragDelete(4);
            const ks = keysSent();
            compare(ks.length, 4);
            verify(ks.every(k => k[0] === Qt.Key_Backspace && k[1] === 0));
        }

        function test_delete_sends_only_backspaces_where_no_text_is_shared() {
            field.silent = true;
            dragDelete(4);
            compare(keysSent(), [1, 2, 3, 4].map(() => [Qt.Key_Backspace, 0]));
            sent.clear();
            const del = centre(find("delete"));
            touchEvent(field).press(0, field, del.x, del.y).commit();
            touchEvent(field).move(0, field, del.x - field.wordFlick * 1.5, del.y).commit();
            touchEvent(field).release(0, field, del.x - field.wordFlick * 1.5, del.y).commit();
            compare(keysSent(), [[Qt.Key_Backspace, 0]]);
        }
        function test_marks_stay_marks_once_begun() {
            // Marked back to the start, the text before the cursor is gone.
            const del = centre(find("delete"));
            touchEvent(field).press(0, field, del.x, del.y).commit();
            touchEvent(field).move(0, field, del.x - field.deleteStart - field.deleteStep * 0.5, del.y).commit();
            wait(260);
            field.silent = true;
            touchEvent(field).move(0, field, del.x - field.deleteStart - field.deleteStep * 1.5, del.y).commit();
            touchEvent(field).release(0, field, del.x - field.deleteStart - field.deleteStep * 1.5, del.y).commit();
            compare(keysSent(), [[Qt.Key_Left, Qt.ShiftModifier], [Qt.Key_Left, Qt.ShiftModifier], [Qt.Key_Backspace, 0]]);
        }
        function test_nothing_is_kept_where_a_password_may_be_asked() {
            field.prose = true;
            field.unsure = true;
            tap(find("char", "a"));
            compare(field.typed, "");
        }

        function test_flicking_delete_deletes_a_word() {
            const del = centre(find("delete"));
            touchEvent(field).press(0, field, del.x, del.y).commit();
            touchEvent(field).move(0, field, del.x - field.wordFlick * 1.5, del.y).commit();
            touchEvent(field).release(0, field, del.x - field.wordFlick * 1.5, del.y).commit();
            const ks = keysSent();
            compare(ks[ks.length - 1], [Qt.Key_Backspace, Qt.ControlModifier]);
            compare(ks.filter(k => k[0] === Qt.Key_Backspace).length, 1);
        }

        function test_terminal_word_is_ctrl_w() {
            field.terminal = true;
            const del = centre(find("delete"));
            touchEvent(field).press(0, field, del.x, del.y).commit();
            touchEvent(field).move(0, field, del.x - field.wordFlick * 1.5, del.y).commit();
            touchEvent(field).release(0, field, del.x - field.wordFlick * 1.5, del.y).commit();
            compare(keysSent(), [[Qt.Key_W, Qt.ControlModifier]]);
        }

        function test_tapping_delete_deletes_one() {
            tap(find("delete"));
            compare(keysSent(), [[Qt.Key_Backspace, 0]]);
        }

        function test_holding_delete_repeats() {
            const del = centre(find("delete"));
            touchEvent(field).press(0, field, del.x, del.y).commit();
            wait(800);
            touchEvent(field).release(0, field, del.x, del.y).commit();
            verify(sent.count >= 3, "repeated " + sent.count);
            verify(keysSent().every(k => k[0] === Qt.Key_Backspace));
        }

        function test_a_slide_after_a_hold_stops_the_repeat_and_counts() {
            field.silent = true;
            const del = centre(find("delete"));
            touchEvent(field).press(0, field, del.x, del.y).commit();
            wait(800);
            const held = sent.count;
            verify(held >= 3, "repeated " + held);
            const at = steps => del.x - field.deleteStart - field.deleteStep * (steps - 0.5);
            for (let steps = 1; steps <= 4; ++steps) touchEvent(field).move(0, field, at(steps), del.y).commit();
            wait(300);
            compare(field.labelFor(find("delete")), "4");
            compare(sent.count, held);
            // Back at the key nothing is marked, and the repeat stays stopped.
            touchEvent(field).move(0, field, del.x, del.y).commit();
            wait(600);
            compare(field.markCount, 0);
            compare(sent.count, held);
            touchEvent(field).move(0, field, at(2), del.y).commit();
            touchEvent(field).release(0, field, at(2), del.y).commit();
            compare(sent.count, held + 2);
        }

        // ---- Stalls ----

        // Nothing is read for a while, then the look at the fingers comes
        // before what they did meanwhile.
        function stall(ms) {
            const until = Date.now() + (ms || 600);
            while (Date.now() < until) {}
            field.tick();
        }

        function test_a_tap_in_a_stall_is_a_tap_data() {
            return [
                { tag: "accents", key: find("char", "e"), sends: [[Qt.Key_E, 0]] },
                { tag: "caret", key: find("space"), sends: [[Qt.Key_Space, 0]] },
                { tag: "deletes", key: find("delete"), sends: [[Qt.Key_Backspace, 0]] }
            ];
        }
        function test_a_tap_in_a_stall_is_a_tap(data) {
            const c = centre(data.key);
            touchEvent(field).press(0, field, c.x, c.y).commit();
            wait(40);
            stall();
            verify(field.accentPopup === null);
            verify(!field.caretMoving);
            touchEvent(field).release(0, field, c.x, c.y).commit();
            compare(keysSent(), data.sends);
        }

        function test_a_stall_before_the_tap_changes_nothing() {
            stall();
            tapChar("e");
            compare(texts(), ["e"]);
        }

        function test_a_hold_goes_on_after_a_stall() {
            const c = centre(find("char", "e"));
            touchEvent(field).press(0, field, c.x, c.y).commit();
            wait(40);
            stall();
            tryVerify(() => field.accentPopup !== null, 1500);
            touchEvent(field).release(0, field, c.x, c.y).commit();
        }

        // A second finger that lands as the stall ends still holds from then.
        function test_a_finger_landing_after_a_stall_can_hold() {
            const ctrl = centre(find("ctrl")), c = centre(find("char", "e"));
            touchEvent(field).press(0, field, ctrl.x, ctrl.y).commit();
            wait(40);
            const until = Date.now() + 1200;
            while (Date.now() < until) {}
            touchEvent(field).stationary(0).press(1, field, c.x, c.y).commit();
            wait(field.accentHold + 200);
            verify(field.accentPopup !== null);
            touchEvent(field).stationary(0).release(1, field, c.x, c.y).commit();
            touchEvent(field).release(0, field, ctrl.x, ctrl.y).commit();
        }

        function test_deletes_do_not_run_on_through_a_stall() {
            const del = centre(find("delete"));
            touchEvent(field).press(0, field, del.x, del.y).commit();
            tryVerify(() => sent.count >= 3, 2000);
            field.tick();
            const before = sent.count;
            stall();
            verify(sent.count <= before + 1, before + " became " + sent.count);
            const after = sent.count;
            touchEvent(field).release(0, field, del.x, del.y).commit();
            compare(sent.count, after);
        }

        // Every look at the fingers comes late: holds take longer, and work.
        function test_holds_work_on_a_slow_pc() {
            const c = centre(find("char", "e")), del = centre(find("delete"));
            touchEvent(field).press(0, field, c.x, c.y).commit();
            for (let i = 0; i < 6; ++i) stall(130);
            verify(field.accentPopup !== null);
            touchEvent(field).release(0, field, c.x, c.y).commit();
            sent.clear();
            touchEvent(field).press(0, field, del.x, del.y).commit();
            for (let i = 0; i < 9; ++i) stall(130);
            touchEvent(field).release(0, field, del.x, del.y).commit();
            verify(sent.count >= 3, "repeated " + sent.count);
        }
    }
}
