/*
    SPDX-FileCopyrightText: 2024 Aleix Pol i Gonzalez <aleixpol@kde.org>
    SPDX-FileCopyrightText: 2025 Devin Lin <devin@kde.org>
    SPDX-FileCopyrightText: 2025 Kristen McWilliam <kristen@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <QQuickItem>
#include <QQuickWindow>
#include <QVirtualKeyboardInputEngine>
#include <qqmlintegration.h>

#include <xkbcommon/xkbcommon.h>

#include "inputplugin.h"

class OverlayController;

class InputListenerItem : public QQuickItem
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QVirtualKeyboardInputEngine *engine READ engine WRITE setEngine)
    Q_PROPERTY(bool keyboardNavigationActive MEMBER m_keyboardNavigationActive)
    Q_PROPERTY(int contentPurpose READ contentPurpose NOTIFY contentPurposeChanged)
    /// Whether the field takes writing: not a password, an address, a number
    /// or a command, and not the sign-in screen's name.
    Q_PROPERTY(bool prose READ prose NOTIFY contentPurposeChanged)
    /// Whether it also asks for a capital where a sentence begins. A terminal
    /// says nothing of what it is, so it is known by not asking.
    Q_PROPERTY(bool sentences READ sentences NOTIFY contentPurposeChanged)
    Q_PROPERTY(bool fieldless READ fieldless NOTIFY contentPurposeChanged)

    /**
     * Controller for overlay popups (diacritics, emoji, text expansion).
     *
     * Exposed to QML for connecting overlay windows.
     */
    Q_PROPERTY(OverlayController *overlayController READ overlayController CONSTANT)

public:
    InputListenerItem();

    void setEngine(QVirtualKeyboardInputEngine *engine);
    QVirtualKeyboardInputEngine *engine() const;

    QVariant inputMethodQuery(Qt::InputMethodQuery query) const override;

    void keyPressEvent(QKeyEvent *event) override;
    void keyReleaseEvent(QKeyEvent *event) override;
    void inputMethodEvent(QInputMethodEvent *event) override;

    /**
     * Get the overlay controller.
     */
    OverlayController *overlayController() const;
    int contentPurpose() const;
    bool prose() const;
    bool sentences() const;
    // The window in front has named no text field: a window without one, or an
    // X11 application, which never can. KWin then says Latin and no more.
    bool fieldless() const;

    /// The text before the cursor, as far as the application shares it.
    Q_INVOKABLE QString textBefore() const;
    /// The same, up to the end of what is selected.
    Q_INVOKABLE QString textToSelectionEnd() const;
    /// All the text the application shares, both sides of the cursor.
    Q_INVOKABLE QString wholeText() const;
    /// Whether anything is selected.
    Q_INVOKABLE bool selects() const;
    /// Whether the field is a password's.
    Q_INVOKABLE bool secret() const;
    /// The places a cursor stops at going back through a text, and where in
    /// it the cursor stands after some of them.
    Q_INVOKABLE int steps(const QString &text) const;
    Q_INVOKABLE int stepsBefore(const QString &text, int steps) const;
    Q_INVOKABLE bool sendShortcut(int qtKey, int qtModifiers);
    Q_INVOKABLE bool triggerGlobalShortcut(int qtKey);

    /// One line in the keys' trace, $XDG_RUNTIME_DIR/shuffle-keyboard-trace.log,
    /// which says in order what moved, hid or showed the keys. The compositor
    /// keeps nothing the Keyboard writes, so this is where a hand test reads it.
    Q_INVOKABLE void trace(const QString &line) const;

Q_SIGNALS:
    void keyNavigationPressed(int key);
    void keyNavigationReleased(int key);
    void contentPurposeChanged();
    void textBeforeChanged();
    /// The text went to another field, or to none.
    void fieldChanged();

private:
    void watchCompositorKeys();

    InputPlugin m_input;
    OverlayController *m_overlayController = nullptr;
    bool m_keyboardNavigationActive = false;
    QVirtualKeyboardInputEngine *m_engine = nullptr;
    // Whether the compositor has shown the keys since the current field
    // arrived, as the Bottom Surface coordinator hears it.
    bool m_keysShownForField = false;
    bool m_compositorKeysWatched = false;
};
