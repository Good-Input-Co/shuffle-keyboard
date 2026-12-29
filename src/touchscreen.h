/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <QDir>
#include <QFile>
#include <QList>
#include <QSizeF>
#include <QStringList>

#include <algorithm>
#include <cmath>

/**
 * Whether this computer has no touchscreen, by udev's own record of its input
 * devices. False where there is no record to go by.
 *
 * The compositor cannot say: KWin counts every program that may move the
 * pointer, this one among them, as a touchscreen too.
 */
inline bool noTouchscreen(const QString &record = QStringLiteral("/run/udev/data"))
{
    const QDir devices(record);
    // 13 is the kernel's number for input devices.
    const QStringList inputs = devices.entryList({QStringLiteral("c13:*")}, QDir::Files);
    for (const QString &input : inputs) {
        QFile file(devices.filePath(input));
        if (!file.open(QIODevice::ReadOnly) || file.readAll().contains("E:ID_INPUT_TOUCHSCREEN=1\n")) {
            return false;
        }
    }
    return !inputs.isEmpty();
}

/// A touchscreen as KWin describes it: its size in millimetres, and the
/// display the person tied it to, if they did.
struct Touchscreen {
    QSizeF size;
    QString output;
};
struct DisplaySize {
    QString name;
    QSizeF size;
};

/// Whether the glass could lie over that display, either way up. A panel and
/// its display differ by some millimetres; a size nobody told rules nothing out.
inline bool couldCover(const Touchscreen &touchscreen, const DisplaySize &display)
{
    if (touchscreen.size.isEmpty() || display.size.isEmpty()) {
        return true;
    }
    const auto near = [](qreal one, qreal other) {
        return std::abs(one - other) <= 0.2 * std::max(one, other);
    };
    const auto covers = [&](const QSizeF &glass) {
        return near(glass.width(), display.size.width()) && near(glass.height(), display.size.height());
    };
    return covers(touchscreen.size) || covers(touchscreen.size.transposed());
}

/**
 * The displays that can be touched. KWin ties each touchscreen to one display
 * and tells nobody which, so this follows its rule (libinput/connection.cpp,
 * applyScreenToDevice): the display the person chose, else the one of its
 * size, else the computer's own. KWin's last resort is any display at all,
 * and there this parts from it: with the computer's own display off, its
 * touch panel does not make the monitor one that can be touched.
 */
inline QStringList touchDisplays(const QList<DisplaySize> &displays, const QList<Touchscreen> &touchscreens)
{
    const auto where = [&displays](const auto &fits) {
        const auto found = std::find_if(displays.cbegin(), displays.cend(), fits);
        return found == displays.cend() ? QString() : found->name;
    };
    QStringList touched;
    for (const Touchscreen &touchscreen : touchscreens) {
        QString name = where([&](const DisplaySize &display) {
            return !touchscreen.output.isEmpty() && display.name == touchscreen.output;
        });
        if (name.isEmpty()) {
            name = where([&](const DisplaySize &display) {
                return !display.size.isEmpty() && std::round(display.size.width()) == std::round(touchscreen.size.width())
                    && std::round(display.size.height()) == std::round(touchscreen.size.height());
            });
        }
        if (name.isEmpty()) {
            name = where([](const DisplaySize &display) {
                return display.name.startsWith(QLatin1String("eDP")) || display.name.startsWith(QLatin1String("LVDS"))
                    || display.name.startsWith(QLatin1String("DSI"));
            });
        }
        if (name.isEmpty()) {
            name = where([&](const DisplaySize &display) {
                return couldCover(touchscreen, display);
            });
        }
        if (!name.isEmpty() && !touched.contains(name)) {
            touched << name;
        }
    }
    return touched;
}
