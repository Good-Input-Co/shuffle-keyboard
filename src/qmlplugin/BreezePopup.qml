// SPDX-FileCopyrightText: 2025 Devin Lin <devin@kde.org>
// SPDX-FileCopyrightText: 2026 Jared Carlson
// SPDX-License-Identifier: LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL

import QtQuick

import org.kde.kirigami as Kirigami

// The keyboard's pop-ups (the language list and a key's other letters) as
// Itasca 2.0 notes: 12 px corners on the page's ground with one hairline, as
// Plasma's own pop-ups in the Shuffle style. Nothing casts a shadow.
Rectangle {
    property BreezeConstants theme

    readonly property bool dark: Kirigami.ColorUtils.brightnessForColor(theme.popupBackgroundColor) === Kirigami.ColorUtils.Dark

    color: theme.popupBackgroundColor
    radius: 12
    border {
        width: 1
        color: dark ? Qt.tint(color, Qt.rgba(1, 1, 1, 0.13))
                    : Qt.tint(color, Qt.rgba(theme.popupTextColor.r, theme.popupTextColor.g, theme.popupTextColor.b, 0.16))
    }
}
