// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

#pragma once

#include <QObject>

class TaskEntryShortcutBackend : public QObject {
  Q_OBJECT

public:
  explicit TaskEntryShortcutBackend(QObject *parent = nullptr);
  ~TaskEntryShortcutBackend() override;

  Q_SIGNAL void activateRequested(int index);

private:
  static void registerShortcuts();
  static void dispatchActivation(int index);
};
