.pragma library

/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

// What each language changes on the letters (docs/KEYBOARD-CONTRACT.md
// § Languages): its three rows, what a flick down types from each, and what a
// held key offers, the likeliest first. The settings page lists these and no
// others, so a language can be chosen only where choosing it does something.
//
// The top row is always ten keys and the bottom row nine, the last of the home
// row's keys taking a unit from Go where a language has ten letters there.

var english = {
    rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,."],
    flicks: ["1234567890", "!@#$%^&*(", ")~`€£§…"],
    held: {
        a: "àáâäãåæ", e: "èéêëē", i: "ìíîï", o: "òóôöõøœ", u: "ùúûü",
        n: "ñń", c: "çć", s: "ßś", y: "ÿý"
    }
};

var languages = {
    en_US: english,
    en_GB: english,
    de_DE: {
        rows: ["qwertzuiop", "asdfghjkl", "yxcvbnm,."],
        flicks: ["1234567890", "!@#$%^&*(", ")„“€£§…"],
        near: true,
        held: {
            a: "äàáâæãå", o: "öôòóœõø", u: "üûùú", s: "ßśš", e: "éèêë", i: "îïìí", c: "çćč", n: "ñń", y: "ÿý"
        }
    },
    fr_FR: {
        rows: ["azertyuiop", "qsdfghjklm", "wxcvbn',."],
        flicks: ["1234567890", "!@#$%^&*(°", ")«»€…§"],
        near: true,
        held: {
            e: "éèêë", a: "àâæäáãå", u: "ùûüú", c: "çćč", i: "îïìí", o: "ôœöòóõø", y: "ÿý", n: "ñń", s: "ßśš"
        }
    },
    es_ES: {
        rows: ["qwertyuiop", "asdfghjklñ", "zxcvbnm,."],
        flicks: ["1234567890", "!@#$%^&*(¿", ")«»€¡§…"],
        near: true,
        held: {
            a: "áàäâªãå", e: "éèëê", i: "íïìî", o: "óòöôºõø", u: "úüùû", n: "ñń", c: "çćč", s: "ßśš", y: "ýÿ",
            "/": "¿", ".": "¡"
        }
    },
    pt_BR: {
        rows: ["qwertyuiop", "asdfghjklç", "zxcvbnm,."],
        flicks: ["1234567890", "!@#$%^&*(º", ")~`€£§…"],
        near: true,
        held: {
            a: "ãáàâªäå", e: "éêèë", i: "íîìï", o: "õóôòºöø", u: "úüùû", c: "çćč", n: "ñń", s: "ßśš", y: "ýÿ"
        }
    },
    it_IT: {
        rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,."],
        flicks: ["1234567890", "!@#$%^&*(", ")«»€£§…"],
        near: true,
        held: {
            a: "àáâäªãå", e: "èéêë", i: "ìíîï", o: "òóôöºõø", u: "ùúûü", c: "çćč", n: "ñń", s: "ßśš", y: "ýÿ"
        }
    },
    nl_NL: {
        rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,."],
        flicks: ["1234567890", "!@#$%^&*(", ")~`€£§…"],
        near: true,
        held: {
            e: "ëéèê", i: "ïíìî", o: "öóòôœõø", a: "äáàâæãå", u: "üúùû", c: "çćč", n: "ñń", s: "ßśš", y: "ÿý"
        }
    },
    pl_PL: {
        rows: ["qwertyuiop", "asdfghjkl", "zxcvbnm,."],
        flicks: ["1234567890", "!@#$%^&*(", ")„”€£§…"],
        near: true,
        held: {
            a: "ąáàâäãå", c: "ćčç", e: "ęéèêë", l: "ł", n: "ńñ", o: "óöòôœõø", s: "śšß", z: "żźž", u: "úüùû", i: "íîìï", y: "ýÿ"
        }
    }
};
languages.es_MX = languages.es_ES;
languages.pt_PT = languages.pt_BR;

// In the order the settings page lists them.
var names = ["de_DE", "en_GB", "en_US", "es_ES", "es_MX", "fr_FR", "it_IT", "nl_NL", "pl_PL", "pt_BR", "pt_PT"];

// Canada and Switzerland write French on other keys.
var elsewhere = { fr_CA: "en_US", fr_CH: "de_DE" };

// The language whose keys a locale gets: its own, else its country's cousin's,
// else English, as before there was a choice.
function nameFor(locale) {
    const name = String(locale || "").split(/[.@]/)[0].replace("-", "_");
    if (languages[name]) return name;
    if (elsewhere[name]) return elsewhere[name];
    const language = name.split("_")[0];
    const first = { de: "de_DE", es: "es_ES", fr: "fr_FR", it: "it_IT", nl: "nl_NL", pl: "pl_PL", pt: "pt_BR" };
    return first[language] || "en_US";
}

// fr_CA and fr_CH borrow another language's rows and keep French's accents.
function forLocale(locale) {
    const keys = languages[nameFor(locale)];
    if (!/^fr[_-](CA|CH)/.test(String(locale || ""))) return keys;
    return { rows: keys.rows, flicks: keys.flicks, near: true, held: languages.fr_FR.held };
}

// Each letter's flick, from the rows. What follows them is a mark's own shift.
function flicksOf(keys) {
    const out = {};
    for (let r = 0; r < keys.rows.length; ++r) {
        for (let i = 0; i < keys.flicks[r].length; ++i) out[keys.rows[r][i]] = keys.flicks[r][i];
    }
    return out;
}

function isLetter(ch) {
    return ch.length === 1 && ch.toLowerCase() !== ch.toUpperCase();
}

// "ß" has a capital of its own; JavaScript writes "SS".
function capital(ch) {
    return ch === "ß" ? "ẞ" : ch.toUpperCase();
}

// The likeliest first, laid out from the place under the finger, so holding
// and lifting types it and the next ones are a short slide to either side.
function around(chars, place) {
    const out = new Array(chars.length);
    let next = 0;
    for (let away = 0; next < chars.length; ++away) {
        for (const at of away === 0 ? [place] : [place + away, place - away]) {
            if (at >= 0 && at < chars.length) out[at] = chars[next++];
        }
    }
    return out;
}
