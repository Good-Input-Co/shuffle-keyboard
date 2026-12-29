/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include "touchscreen.h"

#include <QDBusContext>
#include <QObject>
#include <QPointF>
#include <QRectF>
#include <QSizeF>
#include <QStringList>
#include <qqmlintegration.h>

/**
 * Where floating keys stand, and what they float over.
 *
 * Floating keys are drawn on a surface of their own, placed from the corner of
 * the panel KWin seats at the bottom centre of the display's free area. Where
 * that is depends on the docks there, and a Wayland client is told neither. A
 * small KWin script (scripts/keys-seat.js) reads it and tells this object;
 * until it has, or where scripts cannot run, the panel is taken to stand on
 * the display's own bottom edge, which is right wherever nothing reserves it,
 * as at the sign-in and lock screens.
 *
 * Kadunce, where it runs, also says where the line being typed on is and when
 * the work under the keys is being scrolled. Without it neither is known, and
 * the keys stay where they were put.
 *
 * Every place here is in the display's own coordinates.
 */
class KeysSeat : public QObject, protected QDBusContext
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.shuffle.Keyboard")
    QML_ELEMENT

    /// Whether anything floats. The script runs only from the first time.
    Q_PROPERTY(bool wanted READ wanted WRITE setWanted NOTIFY wantedChanged)
    /// The display Qt says the panel is on, used until KWin has said.
    Q_PROPERTY(QString fallbackOutput READ fallbackOutput WRITE setFallbackOutput NOTIFY fallbackOutputChanged)

    /// The display the keys are on, or would come up on: KWin's own word, or
    /// Qt's until KWin has said.
    Q_PROPERTY(QString display READ display NOTIFY seatChanged)
    Q_PROPERTY(bool displaySaid READ displaySaid NOTIFY seatChanged)
    /// The displays that can be touched.
    Q_PROPERTY(QStringList touchDisplays READ touchDisplays NOTIFY touchDisplaysChanged)
    /// Whether there is a touchscreen at all, also one whose display is off.
    Q_PROPERTY(bool hasTouchscreen READ hasTouchscreen NOTIFY hasTouchscreenChanged)
    /// The sign-in screen.
    Q_PROPERTY(bool greeter READ greeter CONSTANT)

    /// The display the place below is on: the keys' own, always.
    Q_PROPERTY(QString output READ output NOTIFY seatChanged)
    /// Whether KWin has said where the panel stands on that display, or
    /// nothing is there to say it.
    Q_PROPERTY(bool settled READ settled NOTIFY seatChanged)
    Q_PROPERTY(QSizeF size READ size NOTIFY seatChanged)
    Q_PROPERTY(qreal pixelDensity READ pixelDensity NOTIFY seatChanged)
    Q_PROPERTY(QPointF seat READ seat NOTIFY seatChanged)
    /// When KWin stood the panel there, on the clock touches are told by; 0
    /// where it has not said.
    Q_PROPERTY(qreal since READ since NOTIFY seatChanged)

public:
    explicit KeysSeat(QObject *parent = nullptr);
    ~KeysSeat() override;

    bool wanted() const;
    void setWanted(bool wanted);
    QString fallbackOutput() const;
    void setFallbackOutput(const QString &name);

    QString display() const;
    bool displaySaid() const;
    QStringList touchDisplays() const;
    bool hasTouchscreen() const;
    bool greeter() const;
    QString output() const;
    bool settled() const;
    QSizeF size() const;
    /// Logical pixels to the millimetre, 0 if the display does not say.
    qreal pixelDensity() const;
    QPointF seat() const;
    qreal since() const;

    /// Reads what the script said. False for anything that is not a panel
    /// standing at the bottom centre of a display.
    bool readSeat(const QString &told);

public Q_SLOTS:
    Q_SCRIPTABLE void seated(const QString &told);
    Q_SCRIPTABLE void displayed(const QString &name);

Q_SIGNALS:
    void wantedChanged();
    void fallbackOutputChanged();
    void seatChanged();
    void touchDisplaysChanged();
    void hasTouchscreenChanged();
    /// The line the text cursor is on, on the display the keys are on.
    void typingLine(const QRectF &line);
    void workScrolled();

private Q_SLOTS:
    void onTypingLine(const QString &output, double x, double y, double width, double height);
    void onWorkScrolled();
    void askTouchscreens();

private:
    void hearTouchscreens(const QList<Touchscreen> &touchscreens);
    void findTouchDisplays();
    /// Whether what KWin said of the panel is of the keys' display.
    bool seatKnown() const;
    void startScript();
    void stopScript();
    bool fromCompositor() const;

    bool m_wanted = false;
    bool m_scriptAsked = false;
    QString m_scriptName;
    QString m_fallbackOutput;
    QString m_display;
    /// A display KWin named before Qt knew it.
    QString m_earlyDisplay;
    bool m_scriptRuns = false;
    QList<Touchscreen> m_touchscreens;
    int m_touchAsked = 0;
    QStringList m_touchDisplays;
    QString m_output;
    QSizeF m_size;
    QPointF m_seat;
    qreal m_since = 0;
    /// The last word that named a display Qt does not know, or knows as
    /// another size: a display that has just come or changed.
    QString m_early;
    void displayChanged();
};
