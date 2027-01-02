/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

// Run by KWin. Tells the Shuffle Keyboard where KWin stands its panel, which
// a Wayland client is never told: the panel's bottom centre, and the display
// it is on. Before the panel is up it tells the display it would come up on.
// Reads only; it moves nothing.
let keys = null;
let said = "";
function sayDisplay(output) {
    if (!output || output.name === said) {
        return;
    }
    said = output.name;
    callDBus("org.shuffle.Keyboard", "/Keys", "org.shuffle.Keyboard", "displayed", said);
}
function tell(panel) {
    if (!panel || panel.deleted || !panel.output) {
        return;
    }
    sayDisplay(panel.output);
    // Docked keys stand on the edge themselves; only floating ones, whose
    // panel takes no room, need telling. The accents' overlay has a size too.
    const frame = panel.frameGeometry;
    if (frame.width >= 1) {
        return;
    }
    const display = panel.output.geometry;
    callDBus("org.shuffle.Keyboard", "/Keys", "org.shuffle.Keyboard", "seated", JSON.stringify({
        output: panel.output.name,
        x: frame.x + frame.width / 2 - display.x,
        y: frame.y + frame.height - display.y,
        width: display.width,
        height: display.height,
        at: Date.now()
    }));
}
// KWin puts the panel on the display last worked on.
function expect() {
    if (!keys || keys.deleted || keys.hidden) {
        sayDisplay(workspace.activeScreen);
    }
}
function watch(window) {
    if (!window.inputMethod) {
        return;
    }
    keys = window;
    window.frameGeometryChanged.connect(() => tell(window));
    window.outputChanged.connect(() => tell(window));
    window.hiddenChanged.connect(() => window.hidden ? expect() : tell(window));
    tell(window);
}
workspace.stackingOrder.forEach(watch);
workspace.windowAdded.connect(watch);
workspace.windowActivated.connect(expect);
workspace.screensChanged.connect(expect);
expect();
