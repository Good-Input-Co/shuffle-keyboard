/*
    SPDX-FileCopyrightText: 2025 Devin Lin <devin@kde.org>
    SPDX-FileCopyrightText: 2026 Kristen McWilliam <kristen@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#include "inputpanelwindow.h"

#include "inputpanelintegration.h"
#include "plasmakeyboardsettings.h"

#include <QtWaylandClient/private/qwaylanddisplay_p.h>
#include <QtWaylandClient/private/qwaylandsurface_p.h>
#include <QtWaylandClient/private/qwaylandwindow_p.h>

#include <KSandbox>
#include <QDesktopServices>
#include <QGuiApplication>
#include <QProcess>
#include <QScreen>
#include <QTimer>
#include <qnamespace.h>

#include <utility>

InputPanelWindow::InputPanelWindow(QWindow *parent)
    : QQuickWindow{parent}
{
    setFlag(Qt::FramelessWindowHint);

    // This thread stands still while a frame takes what it is to draw, and the
    // frame before has been handed over.
    connect(
        this,
        &QQuickWindow::afterSynchronizing,
        this,
        [this] {
            if (std::exchange(m_regionWaits, false)) {
                setMask(QRegion(m_interactiveRegion));
            }
        },
        Qt::DirectConnection);

    // Long enough for the compositor to have placed the narrowed window again
    // and said which displays it no longer lies on.
    m_standingSettle.setSingleShot(true);
    m_standingSettle.setInterval(150);
    connect(&m_standingSettle, &QTimer::timeout, this, [this] {
        if (const QScreen *standing = screen()) {
            setStandingWidth(standing->size().width());
        }
    });
    const auto follow = [this] {
        disconnect(m_standingScreen);
        if (const QScreen *standing = screen()) {
            m_standingScreen = connect(standing, &QScreen::geometryChanged, this, &InputPanelWindow::displaysChanged);
        }
        displaysChanged();
    };
    connect(this, &QWindow::screenChanged, this, follow);
    connect(qGuiApp, &QGuiApplication::screenAdded, this, &InputPanelWindow::displaysChanged);
    connect(qGuiApp, &QGuiApplication::screenRemoved, this, &InputPanelWindow::displaysChanged);
    follow();
    if (const QScreen *standing = screen()) {
        m_standingWidth = standing->size().width();
    }
}

int InputPanelWindow::standingWidth() const
{
    return m_standingWidth;
}

QString InputPanelWindow::standingDisplay() const
{
    return m_standingDisplay;
}

void InputPanelWindow::setStandingDisplay(const QString &name)
{
    if (m_standingDisplay == name) {
        return;
    }
    m_standingDisplay = name;
    displaysChanged();
    Q_EMIT standingDisplayChanged();
}

void InputPanelWindow::setStandingWidth(int width)
{
    if (width <= 0 || width == m_standingWidth) {
        return;
    }
    m_standingWidth = width;
    Q_EMIT standingWidthChanged();
}

void InputPanelWindow::displaysChanged()
{
    int narrowest = 0;
    const auto screens = QGuiApplication::screens();
    for (const QScreen *one : screens) {
        if (!m_standingDisplay.isEmpty() && one->name() == m_standingDisplay) {
            m_standingSettle.stop();
            setStandingWidth(one->size().width());
            return;
        }
    }
    for (const QScreen *one : screens) {
        const int width = one->size().width();
        if (width > 0 && (narrowest == 0 || width < narrowest)) {
            narrowest = width;
        }
    }
    setStandingWidth(narrowest);
    m_standingSettle.start();
}

void InputPanelWindow::followSurface()
{
    // Qt says when the window's display changes, but not when the window
    // comes to lie on a second one, which is the case that matters here: its
    // surface says that. QWaylandSurface is Qt's private API, so a Qt that no
    // longer has it leaves the keys following the window's display alone.
    auto *wayland = dynamic_cast<QtWaylandClient::QWaylandWindow *>(handle());
    if (!wayland) {
        return;
    }
    // Qt does not export the surface's class, so its signal is found by name
    // as the program runs; a Qt without it warns once and connects nothing.
    if (QObject *surface = wayland->waylandSurface()) {
        connect(surface, SIGNAL(screensChanged()), this, SLOT(displaysChanged()), Qt::UniqueConnection);
    }
}

bool InputPanelWindow::event(QEvent *event)
{
    const bool handled = QQuickWindow::event(event);
    // The surface is made anew each time the window is shown.
    if (event->type() == QEvent::PlatformSurface || event->type() == QEvent::Expose) {
        if (auto *wayland = dynamic_cast<QtWaylandClient::QWaylandWindow *>(handle())) {
            connect(wayland, &QtWaylandClient::QWaylandWindow::wlSurfaceCreated, this, &InputPanelWindow::followSurface, Qt::UniqueConnection);
        }
        followSurface();
    }
    return handled;
}

QRect InputPanelWindow::interactiveRegion() const
{
    return m_interactiveRegion;
}

void InputPanelWindow::setInteractiveRegion(QRect interactiveRegion)
{
    if (interactiveRegion == m_interactiveRegion) {
        return;
    }
    m_interactiveRegion = interactiveRegion;
    Q_EMIT interactiveRegionChanged();

    // Set only a part of the window to be interactive. The region goes with the
    // frame it belongs to: set at once, it would leave with the frame still
    // being drawn, and whatever the compositor lays under the keys by it would
    // run a frame ahead of them.
    if (isExposed()) {
        m_regionWaits = true;
        update();
    } else {
        m_regionWaits = false;
        setMask(QRegion(m_interactiveRegion));
    }
}

void InputPanelWindow::showSettings()
{
    if (KSandbox::isInside()) {
        QProcess::startDetached(QStringLiteral("kcmshell6"), {QStringLiteral("kcm_shufflekeyboard")});
    } else {
        QDesktopServices::openUrl(QUrl(QStringLiteral("systemsettings:kcm_shufflekeyboard")));
    }
}

bool InputPanelWindow::initInputPanel(InputPanelRole::Role role)
{
    return initInputPanelIntegration(this, role);
}

void InputPanelWindow::refreshInteractiveRegion()
{
    // The compositor places an input panel again only when a committed input
    // region differs from the one before it, and a mask change reaches it only
    // with the next frame. Clearing the mask and restoring it at once therefore
    // arrives as no change at all. So one frame goes out with the region a
    // pixel shorter at the top, and the region is restored on the frame after:
    // two real changes, each of which places the panel against the work area
    // as it is now. Shortening rather than clearing keeps the panel's bottom
    // edge, which is all the placement reads, and never presents the whole
    // window as the panel for a frame.
    if (m_interactiveRegion.height() < 2 || m_refreshPending) {
        return;
    }
    m_refreshPending = true;
    setMask(QRegion(m_interactiveRegion.adjusted(0, 1, 0, 0)));
    connect(
        this,
        &QQuickWindow::frameSwapped,
        this,
        [this] {
            m_refreshPending = false;
            setMask(QRegion(m_interactiveRegion));
            update();
        },
        Qt::SingleShotConnection);
    update();
}

void InputPanelWindow::reclaimFocus()
{
    // Qt's focus window is the most recently activated one it holds, and an
    // activation of a window it already holds is ignored, so this one is
    // taken out and put back at the end. QWaylandDisplay is Qt's private API,
    // with no promise between releases (FEASIBILITY.md § What KWin does that
    // it does not promise), so a Qt that no longer does this says so rather
    // than leaving the keys typing into nothing without a word.
    auto *wayland = dynamic_cast<QtWaylandClient::QWaylandWindow *>(handle());
    if (!wayland) {
        qWarning("KWin dependency: the keys' window is not a Qt Wayland window, so Qt's focus cannot be put back on it");
        return;
    }
    wayland->display()->handleWindowDeactivated(wayland);
    wayland->display()->handleWindowActivated(wayland);
    // Qt hands activation to its focus logic through its queue of window
    // system events, so whether it took is known only once that has run.
    QTimer::singleShot(100, this, [this] {
        if (QGuiApplication::focusWindow() != this) {
            qWarning("KWin dependency: Qt did not make the keys' window its focus window again; typing may go nowhere");
        }
    });
}

#include "moc_inputpanelwindow.cpp"
