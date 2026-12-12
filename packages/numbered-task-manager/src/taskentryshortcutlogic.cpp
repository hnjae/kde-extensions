// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

#include "taskentryshortcutlogic.h"

#include <Qt>

namespace TaskEntryShortcutLogic {

QString actionName(int index) {
  if (index < 0 || index >= entryCount) {
    return {};
  }

  return QStringLiteral("activate numbered task manager entry %1")
      .arg(index + 1);
}

QKeySequence defaultShortcut(int index) {
  if (index < 0 || index >= entryCount) {
    return {};
  }

  const int entryNumber = index + 1;
  if (entryNumber > numberedEntryCount) {
    // Plasma assigns Meta+0 to Zoom to Actual Size.
    return {};
  }

  return {Qt::META | static_cast<Qt::Key>(Qt::Key_0 + entryNumber)};
}

} // namespace TaskEntryShortcutLogic
