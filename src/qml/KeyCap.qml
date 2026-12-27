/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// One key as it is drawn. It handles no touch of its own: the key field
// beneath reads every finger and tells each key whether it is down.
Rectangle {
    id: root

    property string label: ""
    // The small grey character a flick down types, drawn above the label.
    property string secondaryLabel: ""
    property string glyph: ""
    property bool dotGlyph: false
    property bool down: false
    property bool active: false
    property bool locked: false
    property bool emphasised: false
    property bool quiet: false
    property bool wordLabel: false
    // How far a flick down has come, from 0 to 1: the grey character grows
    // into the key's centre as the label fades.
    property real flick: 0
    required property KeysPalette colours
    // Floating keys are panes of the card's own ground, this solid, so a label
    // never sits straight on the app beneath. 0 is a docked key, which is only
    // an outline on a solid card.
    property real pane: 0
    property real paneLine: 0.19
    property real labelStrength: 0.86
    property real secondStrength: 0.45
    // Only the outlines, while the work beneath is being scrolled.
    property bool resting: false
    // The character shown again above the key, clear of the finger on it.
    property bool preview: false

    // What the key draws as a finger works it, for the sealed sessions; off
    // unless org.shuffle.keyboard.feedback is enabled.
    LoggingCategory {
        id: feedbackLog
        name: "org.shuffle.keyboard.feedback"
        defaultLogLevel: LoggingCategory.Warning
    }
    onDownChanged: console.debug(feedbackLog, "key", label, "down", down)
    onFlickChanged: if (flick > 0) console.debug(feedbackLog, "key", label, "flick", flick.toFixed(2))

    readonly property color paper: colours.ink
    readonly property color outline: pane > 0 ? colours.wash(paneLine) : colours.outline
    // A tone over the key's own ground.
    function face(tone: color): color {
        return pane > 0 ? Qt.tint(Qt.alpha(colours.ground, pane), tone) : tone;
    }

    // Keys are paper: round keys would read as dots.
    radius: pane > 0 ? Math.max(6, Math.min(height * 0.14, 10)) : 10
    scale: down ? 0.99 : 1
    color: resting ? "transparent"
         : locked ? paper
         : emphasised ? face(colours.wash(down ? 0xD9 / 255 : 0xB3 / 255))
         : active ? face(colours.wash(0x38 / 255))
         : down ? (pane > 0 ? face(colours.wash(0x38 / 255)) : outline) : face("transparent")
    border.width: 1
    border.color: resting ? Qt.alpha(colours.ground, 0.28) : emphasised ? colours.wash(0xB3 / 255) : (active ? colours.wash(0x80 / 255) : outline)
    opacity: quiet ? 0.12 : 1

    readonly property color ink: (locked || emphasised) ? colours.ground : paper
    readonly property bool hasSecondary: secondaryLabel.length > 0

    // Lit at once, and gone softly.
    Behavior on color { enabled: !root.down; ColorAnimation { duration: 70 } }
    Behavior on scale { NumberAnimation { duration: 55; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 100 } }

    Text {
        id: secondary
        visible: root.hasSecondary && !root.resting
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.12 + root.flick * root.height * 0.24)
        text: root.secondaryLabel
        color: root.ink
        opacity: root.secondStrength + root.flick * (1 - root.secondStrength)
        scale: 1 + root.flick * 0.7
        font.pixelSize: Math.max(10, Math.min(root.height * 0.2, 17))
    }

    Text {
        visible: !root.resting && !root.dotGlyph && root.glyph.length === 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.hasSecondary ? Math.round(root.height * 0.1 + root.flick * root.height * 0.22) : 0
        text: root.label
        color: root.ink
        opacity: (root.locked || root.active ? 1 : root.labelStrength) * (1 - root.flick * 0.85)
        font.pixelSize: root.wordLabel ? Math.max(12, Math.min(root.height * 0.24, 20))
                                       : Math.max(14, Math.min(root.height * 0.32, 27))
    }

    KeyGlyph {
        visible: root.glyph.length > 0 && !root.resting
        name: root.glyph
        color: root.ink
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.hasSecondary ? Math.round(root.height * 0.1 + root.flick * root.height * 0.22) : 0
        width: Math.round(Math.max(18, Math.min(root.height * 0.36, 34)))
        height: width
        opacity: root.labelStrength * (1 - root.flick * 0.85)
    }

    Rectangle {
        visible: root.preview
        z: 1
        anchors.horizontalCenter: parent.horizontalCenter
        y: -height - 4
        width: Math.round(root.width * 1.2)
        height: root.height
        radius: root.radius
        color: root.colours.raised
        border.width: 1
        border.color: root.colours.raisedEdge
        Text {
            anchors.centerIn: parent
            text: root.flick > 0.5 ? root.secondaryLabel : root.label
            color: root.colours.ink
            font.pixelSize: Math.round(parent.height * 0.56)
        }
    }

    // The Tette Dot.
    Rectangle {
        visible: root.dotGlyph && !root.resting
        anchors.centerIn: parent
        width: Math.min(16, Math.round(root.height * 0.3))
        height: width
        radius: width / 2
        color: root.paper
        opacity: root.down ? 1 : 0.82
    }

    // A light line inside the dark one, so the outline shows over any page.
    Rectangle {
        visible: root.resting
        anchors.fill: parent
        anchors.margins: 1
        radius: root.radius - 1
        color: "transparent"
        border.width: 1
        border.color: root.colours.wash(0.22)
    }
}
