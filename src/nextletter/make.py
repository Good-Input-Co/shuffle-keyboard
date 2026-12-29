#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Shuffle Project
# SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
"""Writes qml/NextLetter.js: how likely each letter is after the two before it.

  make.py TEXT > ../qml/NextLetter.js

TEXT is English prose. The table in the repository is from Jane Austen's six
novels, which are in the public domain, as the R package janeaustenr holds
them. It holds how often letters follow one another and none of the text."""
import collections
import math
import re
import sys

HEAD = """// SPDX-FileCopyrightText: 2026 Shuffle Project
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

// Written by nextletter/make.py; not edited by hand. How likely each English
// letter is after the two before it, as steps of the natural logarithm: one
// character for each of 26 letters, for each pair before it.
.pragma library

const STEP = 0.16;

// a to z as 1 to 26; anything else, or nothing, as 0.
function place(ch) {
    const at = ch ? ch.toLowerCase().charCodeAt(0) - 96 : 0;
    return at >= 1 && at <= 26 ? at : 0;
}
// How much likelier one letter is than another after these characters: the
// natural logarithm of how many times.
function likelier(before, letter, than) {
    const last = place(before[before.length - 1]);
    const start = (last ? place(before[before.length - 2]) : 0) * 702 + last * 26 - 1;
    return (TABLE.charCodeAt(start + place(than)) - TABLE.charCodeAt(start + place(letter))) * STEP;
}

const TABLE =
"""
LETTERS = "abcdefghijklmnopqrstuvwxyz"
STEP, FIRST, LAST = 0.16, 35, 91  # printable, without a quote or a backslash


def main():
    words = collections.Counter(re.findall("[a-z]+", open(sys.argv[1], encoding="utf-8").read().lower()))
    after = collections.defaultdict(float)
    for word, times in words.items():
        # The commonest words count for less: they are one author's.
        weight = times ** 0.75
        before = "  "
        for letter in word:
            after[before + letter] += weight
            before = before[1] + letter
    every = " " + LETTERS
    ones = {c: sum(after[a + b + c] for a in every for b in every) for c in LETTERS}
    whole = sum(ones.values())
    text = ""
    for a in every:
        for b in every:
            here = sum(after[a + b + c] for c in LETTERS)
            pairs = {c: sum(after[x + b + c] for x in every) for c in LETTERS}
            paired = sum(pairs.values())
            for c in LETTERS:
                # A pair seldom seen leans on its last letter alone.
                one = (pairs[c] + 20 * ones[c] / whole) / (paired + 20)
                likely = (after[a + b + c] + 8 * one) / (here + 8)
                text += chr(min(LAST, FIRST + round(-math.log(likely) / STEP)))
    lines = [text[i:i + 104] for i in range(0, len(text), 104)]
    sys.stdout.write(HEAD + " +\n".join('    "%s"' % line for line in lines) + ";\n")


main()
