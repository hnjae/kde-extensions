// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

#pragma once

#include <QKeySequence>
#include <QString>

namespace TaskEntryShortcutLogic {

inline constexpr int entryCount = 10;
inline constexpr int numberedEntryCount = 9;

[[nodiscard]] QString actionName(int index);
[[nodiscard]] QKeySequence defaultShortcut(int index);

} // namespace TaskEntryShortcutLogic
