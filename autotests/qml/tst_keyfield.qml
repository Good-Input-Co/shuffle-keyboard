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
            field.markCount = 0;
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
            touchEvent(field).stationary(0).press(1, field, s.x, s.y).commit();
            compare(texts(), ["a"]);
            touchEvent(field).release(0, field, a.x, a.y).stationary(1).commit();
            compare(texts(), ["a"]);
            touchEvent(field).release(1, field, s.x, s.y).commit();
            compare(texts(), ["a", "s"]);
        }

        function test_slide_off_types_nothing() {
            const q = centre(find("char", "q"));
            touchEvent(field).press(0, field, q.x, q.y).commit();
            touchEvent(field).move(0, field, q.x + 300, q.y).commit();
            touchEvent(field).release(0, field, q.x + 300, q.y).commit();
            compare(sent.count, 0);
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
            touchEvent(field).release(0, field, end, del.y).commit();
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
