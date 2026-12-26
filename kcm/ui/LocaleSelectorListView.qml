/*
    SPDX-FileCopyrightText: 2025 Devin Lin <devin@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami

import "KeyLanguages.js" as KeyLanguages

// The languages the keys are written for, one of which is in use. The system's
// comes first, as the empty name, and is what stands until one is chosen.
ListView {
    id: root

    // What was chosen before in a longer list may have no keys of its own.
    readonly property string chosen: {
        const kept = kcm.enabledLocales[0] || "";
        return KeyLanguages.names.includes(kept) ? kept : "";
    }

    function called(locale) {
        const own = Qt.locale(locale);
        const name = own.nativeLanguageName;
        // Two of a kind are told apart by their country, where the name
        // doesn't say ("British English" does).
        const twice = !name.includes(" ") && KeyLanguages.names.filter(n => n.split("_")[0] === locale.split("_")[0]).length > 1;
        const shown = name.charAt(0).toLocaleUpperCase(own) + name.slice(1);
        return twice ? i18nc("a language and the country it is written for", "%1 (%2)", shown, own.nativeTerritoryName) : shown;
    }

    model: [""].concat(KeyLanguages.names)

    delegate: QQC2.RadioDelegate {
        required property string modelData

        width: root.width
        text: modelData !== "" ? root.called(modelData)
                               : i18n("The system's language (%1)", root.called(KeyLanguages.nameFor(Qt.locale().name)))
        checked: root.chosen === modelData
        onClicked: {
            kcm.chooseLocale(modelData);
            checked = Qt.binding(() => root.chosen === modelData);
        }
    }
}
