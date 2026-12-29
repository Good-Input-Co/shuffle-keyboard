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

// about: greeter, touch (this display can be touched), anyTouch (the computer
// has a touchscreen), kept (floatingOn), and the one choice there used to be for every
// display, oldFloats and oldChosen.
function floats(display, about) {
    const chosen = read(about.kept)[display];
    if (typeof chosen === "boolean") return chosen;
    // Lifted once, they floated everywhere, wherever that was done. A display
    // that can be touched begins docked all the same.
    if (about.oldFloats && !about.touch) return true;
    if (about.greeter) return false;
    // Docked was then where the keys of a touch computer began, on every
    // display, so only where nothing can be touched was it chosen.
    if (about.oldChosen && !about.anyTouch) return false;
    return !about.touch;
}
