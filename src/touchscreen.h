/*
    SPDX-FileCopyrightText: 2026 Shuffle Project
    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

#pragma once

#include <QDir>
#include <QFile>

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
