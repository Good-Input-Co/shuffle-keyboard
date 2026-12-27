/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// One key as it is drawn. It handles no touch of its own: the key field
// beneath reads every finger and tells each key whether it is down.
Rectangle {
    id: root

    // What a key carries besides its label, which moves with its cap.
    default property alias extras: capBody.data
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
    // One of a phone's keys, taller than it is wide: its label is bigger for
    // its size, as there are no more pixels to spare than a letter takes.
    property bool phone: false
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
    onDownChanged: {
        console.debug(feedbackLog, "key", label, "down", down);
        if (down) {
            seen.stop();
            touched = true;
            if (cap) seen.start();
        } else if (!seen.running) {
            touched = false;
        }
    }
    onFlickChanged: if (flick > 0) console.debug(feedbackLog, "key", label, "flick", flick.toFixed(2))

    // Clear caps have no ground of their own, so their ink goes with the glass.
    readonly property color paper: clear && onLight ? "#141414" : colours.ink
    readonly property color outline: pane > 0 ? colours.wash(paneLine) : colours.outline
    // A tone over the key's own ground.
    function face(tone: color): color {
        return pane > 0 ? Qt.tint(Qt.alpha(colours.ground, pane), tone) : tone;
    }

    // A keycap's travel: 0 at rest, 1 down. It is down while touched and for
    // as long as it is in force.
    readonly property bool cap: capLook !== null
    property bool touched: false
    readonly property bool sunk: cap && (touched || active || locked)
    property real travel: 0
    onSunkChanged: {
        sinking.stop();
        springing.stop();
        (sunk ? sinking : springing).start();
    }
    NumberAnimation {
        id: sinking
        target: root
        property: "travel"
        to: 1
        duration: root.cap ? root.capLook.capDown : 0
        easing.type: Easing.OutQuad
    }
    NumberAnimation {
        id: springing
        target: root
        property: "travel"
        to: 0
        duration: root.cap ? root.capLook.capUp : 0
        easing.type: Easing.OutBack
        easing.overshoot: root.cap ? root.capLook.capSpring : 0
    }
    Timer {
        id: seen
        interval: root.cap ? root.capLook.capShown : 0
        onTriggered: if (!root.down) root.touched = false
    }

    // Its colours: black, darker in the shade of its well, and white for Go.
    readonly property bool white: emphasised || (locked && !cap)
    readonly property bool clear: cap && capStyle === "clear"
    readonly property real solid: !cap ? 0 : capStyle === "solid" ? 1 : onLight ? capLook.capOnLight : capLook.capOnDark
    readonly property color capTop: white ? (clear && onLight ? (touched ? "#3A3A3C" : "#1A1A1A") : touched ? "#CACAD2" : "#F8F8FF")
                                  : sunk ? (clear ? Qt.rgba(0, 0, 0, onLight ? 0.1 : 0.3) : Qt.rgba(0.03, 0.03, 0.03, capStyle === "solid" ? 1 : 0.86))
                                  : clear ? Qt.alpha(paper, 0.05) : Qt.rgba(0.118, 0.118, 0.118, solid)
    readonly property color capFoot: white || clear ? capTop
                                   : sunk ? Qt.rgba(0.094, 0.094, 0.094, capStyle === "solid" ? 1 : 0.86) : Qt.rgba(0.07, 0.07, 0.07, solid)
    readonly property color capLine: active || locked ? paper
                                   : white ? (clear && onLight ? "#6A6A6E" : "#B9B9C0")
                                   : clear ? Qt.alpha(paper, 0.34) : capStyle === "solid" ? "#6A6A6E" : Qt.rgba(0.745, 0.745, 0.776, 0.42)

    // Keys are paper: round keys would read as dots.
    radius: cap ? height * capLook.capRadius : pane > 0 ? Math.max(6, Math.min(height * 0.14, 10)) : 10
    scale: down && !cap ? 0.99 : 1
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

    // The well a cap sinks into, which shows only round one that is down.
    Rectangle {
        anchors.fill: parent
        visible: root.cap && !root.resting && root.travel > 0
        opacity: Math.min(1, root.travel)
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(0, 0, 0, root.clear && root.onLight ? 0.22 : 0.85) }
            GradientStop { position: 0.12; color: Qt.rgba(0, 0, 0, root.clear && root.onLight ? 0.12 : 0.62) }
        }
        border.width: 1
        border.color: Qt.rgba(0.97, 0.97, 1, 0.1)
    }

    Item {
        id: capBody
        anchors.fill: parent
        transform: [
            Scale {
                origin.x: capBody.width / 2
                origin.y: capBody.height / 2
                xScale: root.cap && capBody.width > 0 ? 1 - root.travel * root.capLook.capSink * 2 * capBody.height / capBody.width : 1
                yScale: root.cap ? 1 - root.travel * root.capLook.capSink * 2 : 1
            },
            Translate { y: root.cap ? root.travel * root.capLook.capDrop * root.height : 0 }
        ]

        // The keycap: its face, and the one hairline inside. The mark's light along
        // the top edge is left out: on dark glass it reads as a second line.
        Loader {
            anchors.fill: parent
            active: root.cap
            visible: !root.resting
            sourceComponent: Item {
                readonly property real inset: root.height * root.capLook.capInset
                Rectangle {
                    anchors.fill: parent
                    radius: root.radius
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: root.capTop
                            Behavior on color { enabled: !root.sunk; ColorAnimation { duration: 90 } }
                        }
                        GradientStop {
                            position: 1
                            color: root.capFoot
                            Behavior on color { enabled: !root.sunk; ColorAnimation { duration: 90 } }
                        }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: parent.inset
                    radius: root.radius - parent.inset
                    color: "transparent"
                    border.width: Math.max(1, root.height * root.capLook.capHairline * (root.active || root.locked ? 1.35 : 1))
                    border.color: root.capLine
                }
                Rectangle {
                    visible: root.locked
                    width: Math.max(5, root.height * root.capLook.capLamp)
                    height: width
                    radius: width / 2
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: root.height * 0.17
                    color: root.paper
                }
            }
        }

        Text {
            id: secondary
            visible: root.hasSecondary && !root.resting
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(root.height * (root.phone ? 0.105 : root.cap ? 0.15 : 0.12) + root.flick * root.height * 0.24)
            text: root.secondaryLabel
            color: root.ink
            opacity: second + root.flick * (1 - second)
            readonly property real second: root.cap ? 0.94 : root.secondStrength
            font.weight: root.cap ? Font.DemiBold : Font.Normal
            scale: 1 + root.flick * 0.7
            font.pixelSize: root.phone ? root.height * 0.235 : Math.max(10, Math.min(root.height * 0.2, 17))
        }

        Text {
            visible: !root.resting && !root.dotGlyph && root.glyph.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: root.hasSecondary ? Math.round(root.height * (root.phone ? 0.105 : root.cap ? 0.13 : 0.1) + root.flick * root.height * 0.22) : 0
            text: root.label
            color: root.ink
            opacity: (root.locked || root.active || root.cap ? 1 : root.labelStrength) * (1 - root.flick * 0.85)
            font.weight: root.cap ? Font.DemiBold : Font.Normal
            font.pixelSize: root.phone ? root.height * (root.wordLabel ? 0.31 : root.hasSecondary ? 0.39 : 0.46)
                          : root.wordLabel ? Math.max(12, Math.min(root.height * 0.24, 20))
                                           : Math.max(14, Math.min(root.height * 0.32, 27))
        }

        KeyGlyph {
            visible: root.glyph.length > 0 && !root.resting
            name: root.glyph
            color: root.ink
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: root.hasSecondary ? Math.round(root.height * (root.phone ? 0.105 : root.cap ? 0.13 : 0.1) + root.flick * root.height * 0.22) : 0
            width: Math.round(root.phone ? root.height * 0.46 : Math.max(18, Math.min(root.height * 0.36, 34)))
            height: width
            opacity: (root.cap ? 1 : root.labelStrength) * (1 - root.flick * 0.85)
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
