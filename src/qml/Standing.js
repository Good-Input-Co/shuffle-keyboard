// SPDX-FileCopyrightText: 2026 Shuffle Project
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

.pragma library

// Whether the keys float on a display or are docked there, as the person last
// left them on it.

function read(kept) {
    try {
        const all = JSON.parse(kept || "{}");
        return all && typeof all === "object" && !Array.isArray(all) ? all : {};
    } catch (error) {
        return {};
    }
}

function keep(kept, display, floats) {
    const all = read(kept);
    all[display] = floats;
    return JSON.stringify(all);
}

// about: greeter, touch (this display can be touched), anyTouch (some display
// can), kept (floatingOn), and the one choice there used to be for every
// display, oldFloats and oldChosen.
function floats(display, about) {
    const chosen = read(about.kept)[display];
    if (typeof chosen === "boolean") return chosen;
    if (about.oldFloats) return true;
    if (about.greeter) return false;
    // Docked was then where the keys of a touch computer began, on every
    // display, so only where nothing can be touched was it chosen.
    if (about.oldChosen && !about.anyTouch) return false;
    return !about.touch;
}
