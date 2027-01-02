/*
    SPDX-FileCopyrightText: 2025 Devin Lin <devin@kde.org>
    SPDX-FileCopyrightText: 2026 Kristen McWilliam <kristen@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include "inputpanelrole.h"

#include <QObject>
#include <QQuickWindow>
#include <QTimer>
#include <qqmlintegration.h>

class InputPanelWindow : public QQuickWindow
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QRect interactiveRegion READ interactiveRegion WRITE setInteractiveRegion NOTIFY interactiveRegionChanged)
    Q_PROPERTY(int standingWidth READ standingWidth NOTIFY standingWidthChanged)
    /// The display the compositor said the window stands on, if it has.
    Q_PROPERTY(QString standingDisplay READ standingDisplay WRITE setStandingDisplay NOTIFY standingDisplayChanged)

public:
    explicit InputPanelWindow(QWindow *parent = nullptr);

    // The interactive part of the keyboard that is reserved on the screen for the input panel.
    // The space outside of it will be overlaid will have input passed to underlying windows by the compositor.
    // This is required for some visual items (ex. popovers) to show outside of the input panel.
    QRect interactiveRegion() const;
    void setInteractiveRegion(QRect interactiveRegion);

    /// How wide the window is: as wide as the display it stands on, and never
    /// wider. The compositor chooses that display and may change it while the
    /// keys are up. Where it has said which one (standingDisplay), that is all
    /// there is to it. Otherwise Qt names the display a window entered first, so a window
    /// moved from a wide display to a narrower one still reaches onto the wide
    /// one, and goes on being told it stands there. Whenever the displays it
    /// lies on change, the window therefore takes the narrowest display's
    /// width, which fits wherever it has been put, and takes the width of the
    /// display Qt then names once that has settled.
    int standingWidth() const;
    QString standingDisplay() const;
    void setStandingDisplay(const QString &name);

    Q_INVOKABLE void showSettings();

    /**
     * Initialize this window as an input panel for the compositor.
     *
     * @param role The intended compositor role for the window.
     * @return True if integration was initialized successfully, otherwise false.
     */
    Q_INVOKABLE bool initInputPanel(InputPanelRole::Role role);
    Q_INVOKABLE void refreshInteractiveRegion();

    /// Make this window Qt's focus window again. The compositor never gives
    /// an input panel the focus; Qt is told directly when the panel is
    /// configured, and the keyboard types into whatever Qt considers focused.
    /// Another of this process's surfaces taking the compositor's focus moves
    /// Qt's focus with it, and this puts it back.
    Q_INVOKABLE void reclaimFocus();

Q_SIGNALS:
    void interactiveRegionChanged();
    void standingWidthChanged();
    void standingDisplayChanged();

protected:
    bool event(QEvent *event) override;

private Q_SLOTS:
    void displaysChanged();

private:
    void followSurface();
    void setStandingWidth(int width);

    int m_standingWidth = 0;
    QString m_standingDisplay;
    QTimer m_standingSettle;
    QMetaObject::Connection m_standingScreen;
    QRect m_interactiveRegion;
    bool m_refreshPending = false;
    bool m_regionWaits = false;
};
