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
    // On glass, the numbers a keycap is cut by (FloatingLook.qml), and whether
    // the glass is light.
    property var capLook: null
    property bool onLight: false
    // Black glass, or "clear" or "solid" (keycaps in the settings file).
    property string capStyle: ""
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

    // Clear caps have no ground of their own, so their ink goes with the glass.
    readonly property color paper: clear && onLight ? "#141414" : colours.ink
    readonly property color outline: pane > 0 ? colours.wash(paneLine) : colours.outline
    // A tone over the key's own ground.
    function face(tone: color): color {
        return pane > 0 ? Qt.tint(Qt.alpha(colours.ground, pane), tone) : tone;
    }

    // A keycap's own colours: black, lit while held or in force, and white for
    // Go and for a key locked on.
    readonly property bool cap: capLook !== null
    readonly property bool white: locked || emphasised
    readonly property bool clear: cap && capStyle === "clear"
    readonly property real solid: !cap ? 0 : capStyle === "solid" ? 1 : onLight ? capLook.capOnLight : capLook.capOnDark
    readonly property color capTop: white ? (clear && onLight ? (down ? "#3A3A3C" : "#1A1A1A") : down ? "#D4D4DC" : "#F8F8FF")
                                  : down || active ? (clear && onLight ? Qt.alpha(paper, 0.3) : Qt.rgba(0.36, 0.36, 0.385, 0.95))
                                  : clear ? Qt.alpha(paper, 0.05) : Qt.rgba(0.118, 0.118, 0.118, solid)
    readonly property color capFoot: white || down || active || clear ? capTop : Qt.rgba(0.07, 0.07, 0.07, solid)
    readonly property color capLine: white ? (clear && onLight ? "#6A6A6E" : "#B9B9C0")
                                   : clear ? Qt.alpha(paper, 0.34) : capStyle === "solid" ? "#6A6A6E" : Qt.rgba(0.745, 0.745, 0.776, 0.42)

    // Keys are paper: round keys would read as dots.
    radius: cap ? height * capLook.capRadius : pane > 0 ? Math.max(6, Math.min(height * 0.14, 10)) : 10
    scale: down ? 0.99 : 1
    color: resting || cap ? "transparent"
         : locked ? paper
         : emphasised ? face(colours.wash(down ? 0xD9 / 255 : 0xB3 / 255))
         : active ? face(colours.wash(0x38 / 255))
         : down ? (pane > 0 ? face(colours.wash(0x38 / 255)) : outline) : face("transparent")
    border.width: cap && !resting ? 0 : 1
    border.color: resting ? Qt.alpha(colours.ground, 0.28) : emphasised ? colours.wash(0xB3 / 255) : (active ? colours.wash(0x80 / 255) : outline)
    opacity: quiet ? 0.12 : 1

    readonly property color ink: !white ? paper : clear && onLight ? colours.ink : colours.ground
    readonly property bool hasSecondary: secondaryLabel.length > 0

    // Lit at once, and gone softly.
    Behavior on color { enabled: !root.down; ColorAnimation { duration: 70 } }
    Behavior on scale { NumberAnimation { duration: 55; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 100 } }

    // The keycap: its face, the light along its top edge and the shade along
    // its foot, and the hairline inside.
    Loader {
        anchors.fill: parent
        active: root.cap
        visible: !root.resting
        sourceComponent: Item {
            readonly property real edge: Math.max(1, root.height * root.capLook.capEdge)
            readonly property real inset: root.height * root.capLook.capInset
            Rectangle {
                anchors.fill: parent
                radius: root.radius
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: root.capTop
                        Behavior on color { enabled: !root.down; ColorAnimation { duration: 90 } }
                    }
                    GradientStop {
                        position: 1
                        color: root.capFoot
                        Behavior on color { enabled: !root.down; ColorAnimation { duration: 90 } }
                    }
                }
            }
            component Edge: Rectangle {
                id: line
                required property color tone
                x: root.radius * 0.7
                width: parent.width - x * 2
                height: parent.edge
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.alpha(line.tone, 0) }
                    GradientStop { position: 0.12; color: line.tone }
                    GradientStop { position: 0.88; color: line.tone }
                    GradientStop { position: 1; color: Qt.alpha(line.tone, 0) }
                }
            }
            Edge { visible: !root.white; tone: Qt.rgba(1, 1, 1, 0.18) }
            Edge { y: parent.height - height; tone: Qt.rgba(0, 0, 0, root.white ? 0.18 : 0.45) }
            Rectangle {
                anchors.fill: parent
                anchors.margins: parent.inset
                radius: root.radius - parent.inset
                color: "transparent"
                border.width: Math.max(1, root.height * root.capLook.capHairline)
                border.color: root.capLine
            }
        }
    }

    Text {
        id: secondary
        visible: root.hasSecondary && !root.resting
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * (root.cap ? 0.15 : 0.12) + root.flick * root.height * 0.24)
        text: root.secondaryLabel
        color: root.ink
        opacity: second + root.flick * (1 - second)
        readonly property real second: root.cap ? 0.94 : root.secondStrength
        font.weight: root.cap ? Font.DemiBold : Font.Normal
        scale: 1 + root.flick * 0.7
        font.pixelSize: Math.max(10, Math.min(root.height * 0.2, 17))
    }

    Text {
        visible: !root.resting && !root.dotGlyph && root.glyph.length === 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.hasSecondary ? Math.round(root.height * (root.cap ? 0.13 : 0.1) + root.flick * root.height * 0.22) : 0
        text: root.label
        color: root.ink
        opacity: (root.locked || root.active || root.cap ? 1 : root.labelStrength) * (1 - root.flick * 0.85)
        font.weight: root.cap ? Font.DemiBold : Font.Normal
        font.pixelSize: root.wordLabel ? Math.max(12, Math.min(root.height * 0.24, 20))
                                       : Math.max(14, Math.min(root.height * 0.32, 27))
    }

    KeyGlyph {
        visible: root.glyph.length > 0 && !root.resting
        name: root.glyph
        color: root.ink
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.hasSecondary ? Math.round(root.height * (root.cap ? 0.13 : 0.1) + root.flick * root.height * 0.22) : 0
        width: Math.round(Math.max(18, Math.min(root.height * 0.36, 34)))
        height: width
        opacity: (root.cap ? 1 : root.labelStrength) * (1 - root.flick * 0.85)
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
        z: 1
        radius: root.radius - 1
        color: "transparent"
        border.width: 1
        border.color: root.colours.wash(0.22)
    }
}
