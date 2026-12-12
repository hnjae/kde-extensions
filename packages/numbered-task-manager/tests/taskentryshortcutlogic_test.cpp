// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

#include "../src/taskentryshortcutlogic.h"

#include <QTest>

class TaskEntryShortcutLogicTest : public QObject {
  Q_OBJECT

private Q_SLOTS:
  void assignsMetaNumberToNumberedEntries();
  void leavesTheFinalEntryUnassigned();
  void namesActionsByEntryNumber();
  void rejectsOutOfRangeIndexes();
};

void TaskEntryShortcutLogicTest::assignsMetaNumberToNumberedEntries() {
  for (int index = 0; index < TaskEntryShortcutLogic::numberedEntryCount;
       ++index) {
    const QKeySequence expected(Qt::META |
                                static_cast<Qt::Key>(Qt::Key_1 + index));
    QCOMPARE(TaskEntryShortcutLogic::defaultShortcut(index), expected);
  }
}

void TaskEntryShortcutLogicTest::leavesTheFinalEntryUnassigned() {
  QVERIFY(TaskEntryShortcutLogic::defaultShortcut(
              TaskEntryShortcutLogic::numberedEntryCount)
              .isEmpty());
}

void TaskEntryShortcutLogicTest::namesActionsByEntryNumber() {
  QCOMPARE(TaskEntryShortcutLogic::actionName(0),
           QStringLiteral("activate numbered task manager entry 1"));
  QCOMPARE(TaskEntryShortcutLogic::actionName(9),
           QStringLiteral("activate numbered task manager entry 10"));
}

void TaskEntryShortcutLogicTest::rejectsOutOfRangeIndexes() {
  QVERIFY(TaskEntryShortcutLogic::actionName(-1).isEmpty());
  QVERIFY(TaskEntryShortcutLogic::actionName(TaskEntryShortcutLogic::entryCount)
              .isEmpty());
  QVERIFY(TaskEntryShortcutLogic::defaultShortcut(-1).isEmpty());
  QVERIFY(TaskEntryShortcutLogic::defaultShortcut(
              TaskEntryShortcutLogic::entryCount)
              .isEmpty());
}

QTEST_GUILESS_MAIN(TaskEntryShortcutLogicTest)

#include "taskentryshortcutlogic_test.moc"
