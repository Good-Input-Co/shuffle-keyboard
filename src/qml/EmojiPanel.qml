pragma ComponentBehavior: Bound

/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

// The emoji panel over the three upper rows: a row of categories above a grid
// that scrolls sideways. It only commits the characters it shows, each one a
// single code point, so every application receives exactly one character
// (docs/KEYBOARD-CONTRACT.md § Not yet included).
Item {
    id: root

    property real cellWidth: 80
    required property KeysPalette colours
    signal picked(string text)

    readonly property var categories: [
        ["Frequent", "👍😂🙏🔥✅👀🎉😅🤔💯🙌😊"],
        ["Smileys", "😀😃😄😁😆😅🤣😂🙂😉😊😇🥰😍🤩😘😋😛😜🤪🤨🧐🤓😎🥳😏😒😞😔😟😕🙁😣😖😫😩🥺😢😭😤😠😡🤯😳🥵🥶😱😨😰🤗🤭🤫🤥😶😐😑😬🙄😯😴🤤😪😵🤐🥴🤢🤮🤧😷🤒🤕"],
        ["People", "👋🤚✋🖖👌🤌🤏🤞🤟🤘🤙👈👉👆👇👍👎✊👊🤛🤜👏🙌👐🤲🤝🙏💪🧠👀👅👄"],
        ["Nature", "🐶🐱🐭🐹🐰🦊🐻🐼🐨🐯🦁🐮🐷🐸🐵🐔🐧🐦🦆🦉🐺🐗🐴🦄🐝🦋🐌🐞🌵🌲🌳🌴🌱🌿🍀🍁🍂🌸🌼🌻🌞🌝🌙⭐🌈⛅🌊"],
        ["Food", "🍏🍎🍐🍊🍋🍌🍉🍇🍓🫐🍒🍑🥭🍍🥥🥝🍅🥑🥦🌽🥕🧄🥐🍞🧀🥚🍳🥓🍔🍟🍕🌮🍣🍜🍪🎂☕🍵🍺🍷"],
        ["Objects", "⌚📱💻📷🎧🎮🔋🔌💡🔦📚📎🔒🔑🔨🧲🧪📦📅📌"],
        ["Symbols", "🧡💛💚💙💜🖤🤍💔💕✨⚡💥💫⭕❌❗❓➕➖➗🔴🟢🔵⚪⚫"]
    ]
    readonly property var entries: {
        const out = [];
        for (let c = 0; c < categories.length; ++c) {
            for (const ch of categories[c][1]) out.push({ text: ch, category: c });
        }
        return out;
    }
    function firstOf(category) {
        for (let i = 0; i < entries.length; ++i) {
            if (entries[i].category === category) return i;
        }
        return 0;
    }
    property int currentCategory: 0
    // No room for the names: each category goes by its first emoji.
    readonly property bool tight: width < 640

    Row {
        id: tabs
        height: Math.round(root.height * (root.tight ? 0.24 : 0.18))
        spacing: 6

        Repeater {
            model: root.categories

            Rectangle {
                id: tab
                required property var modelData
                required property int index
                width: root.tight ? (root.width - tabs.spacing * (root.categories.length - 1)) / root.categories.length : label.implicitWidth + 32
                height: tabs.height
                radius: 10
                color: "transparent"
                border.width: 1
                border.color: root.currentCategory === index ? root.colours.outline : "transparent"
                function go() {
                    root.currentCategory = tab.index;
                    grid.positionViewAtIndex(root.firstOf(tab.index), GridView.Beginning);
                }
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData[0]
                Accessible.selected: root.currentCategory === index
                Accessible.onPressAction: go()

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: root.tight ? String.fromCodePoint(tab.modelData[1].codePointAt(0)) : tab.modelData[0]
                    color: root.colours.ink
                    opacity: root.currentCategory === tab.index ? 0.9 : 0.55
                    font.pixelSize: Math.max(12, Math.min(tabs.height * 0.42, 18))
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: tab.go()
                }
            }
        }
    }

    GridView {
        id: grid
        anchors.top: tabs.bottom
        anchors.topMargin: 6
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        clip: true
        flow: GridView.FlowTopToBottom
        cellWidth: root.cellWidth
        // Rows as near square as the panel allows, never fewer than three: a
        // tall, narrow panel (a portrait screen) takes more rows rather than
        // stretching each cell into a column.
        cellHeight: Math.floor(height / Math.max(3, Math.floor(height / (root.cellWidth * 1.25))))
        boundsBehavior: Flickable.StopAtBounds
        model: root.entries
        onContentXChanged: {
            const index = indexAt(contentX + 1, 1);
            if (index >= 0) root.currentCategory = root.entries[index].category;
        }

        delegate: Item {
            id: cell
            required property var modelData
            width: grid.cellWidth
            height: grid.cellHeight
            Accessible.role: Accessible.Button
            Accessible.name: modelData.text
            Accessible.onPressAction: root.picked(modelData.text)

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: 10
                color: root.colours.outline
                opacity: tap.pressed ? 1 : 0
            }
            Text {
                anchors.centerIn: parent
                text: cell.modelData.text
                // No wider than its cell, so neighbours never overlap.
                font.pixelSize: Math.max(14, Math.min(cell.height * 0.5, cell.width * 0.75, 44))
            }
            MouseArea {
                id: tap
                anchors.fill: parent
                onClicked: root.picked(cell.modelData.text)
            }
        }
    }
}
