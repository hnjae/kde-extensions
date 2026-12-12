// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

#include "taskentryshortcutbackend.h"

#include "taskentryshortcutlogic.h"

#include <KGlobalAccel>

#include <QAction>
#include <QCoreApplication>
#include <QList>
#include <QString>

#include <mutex>

namespace {

QList<TaskEntryShortcutBackend *> &liveBackends() {
  static QList<TaskEntryShortcutBackend *> backends;
  return backends;
}

} // namespace

TaskEntryShortcutBackend::TaskEntryShortcutBackend(QObject *parent)
    : QObject(parent) {
  registerShortcuts();
  liveBackends().append(this);
}

TaskEntryShortcutBackend::~TaskEntryShortcutBackend() {
  liveBackends().removeAll(this);
}

void TaskEntryShortcutBackend::registerShortcuts() {
  static std::once_flag once;
  std::call_once(once, [] {
    auto *application = QCoreApplication::instance();
    for (int index = 0; index < TaskEntryShortcutLogic::entryCount; ++index) {
      auto *action = new QAction(application);
      action->setObjectName(TaskEntryShortcutLogic::actionName(index));
      action->setText(QStringLiteral("Activate Numbered Task Manager Entry %1")
                          .arg(index + 1));
      action->setProperty("componentName",
                          QStringLiteral("numberedtaskmanager"));
      action->setProperty("componentDisplayName",
                          QStringLiteral("Numbered Task Manager"));
      KGlobalAccel::setGlobalShortcut(
          action, TaskEntryShortcutLogic::defaultShortcut(index));
      QObject::connect(action, &QAction::triggered, action,
                       [index](bool) { dispatchActivation(index); });
    }
  });
}

void TaskEntryShortcutBackend::dispatchActivation(int index) {
  // Every applet instance shows the same activity and virtual-desktop task set,
  // so any live instance can serve the shortcut.
  const QList<TaskEntryShortcutBackend *> &backends = liveBackends();
  if (backends.isEmpty()) {
    return;
  }

  Q_EMIT backends.first()->activateRequested(index);
}
