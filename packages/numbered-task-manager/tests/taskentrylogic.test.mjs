// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

import assert from "node:assert/strict";

import { loadQmlJsModule } from "./qml-js-module.mjs";

const logic = await loadQmlJsModule(
  new URL("../package/contents/ui/TaskEntryLogic.mjs", import.meta.url),
  [
    "boolValue",
    "createBaseTaskEntry",
    "isActionableSourceIndex",
    "launcherUrlFromRoles",
    "normalTaskIconFallback",
    "numberValue",
    "remoteAttentionIconFallback",
    "stringValue",
    "taskEntryDiagnostics",
    "taskIconSource",
    "taskTitle",
  ],
);
const plain = (value) => JSON.parse(JSON.stringify(value));

assert.equal(logic.isActionableSourceIndex(undefined), false);
assert.equal(logic.isActionableSourceIndex(null), false);
assert.equal(logic.isActionableSourceIndex(-1), false);
assert.equal(logic.isActionableSourceIndex("3"), true);
assert.equal(logic.isActionableSourceIndex(0), true);
assert.equal(logic.isActionableSourceIndex(12), true);
assert.equal(logic.isActionableSourceIndex(1.5), false);

assert.equal(logic.boolValue(1), true);
assert.equal(logic.boolValue(0), false);
assert.equal(logic.stringValue(null), "");
assert.equal(logic.stringValue(42), "42");
assert.equal(logic.numberValue(undefined, -1), -1);
assert.equal(logic.numberValue("5", -1), 5);
assert.equal(logic.numberValue("not-a-number", -1), -1);
assert.equal(logic.taskTitle("", "Fallback App"), "Fallback App");
assert.equal(logic.taskIconSource("", "fallback-icon"), "fallback-icon");
assert.equal(
  logic.launcherUrlFromRoles("without-icon.desktop", "with-icon.desktop"),
  "without-icon.desktop",
);
assert.equal(
  logic.launcherUrlFromRoles("", "with-icon.desktop"),
  "with-icon.desktop",
);
assert.equal(logic.normalTaskIconFallback(), "application-x-executable");
assert.equal(logic.remoteAttentionIconFallback(), "dialog-warning");

assert.deepEqual(
  plain(
    logic.taskEntryDiagnostics(
      {
        index: "not-a-number",
        activities: "work",
        demandingAttention: "yes",
        isOnAllVirtualDesktops: 1,
        isLauncher: "launcher",
        isWindow: {},
        virtualDesktops: {},
      },
      {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
    ),
  ),
  [
    {
      code: "invalid-number",
      context: {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
      field: "index",
    },
    {
      code: "invalid-boolean",
      context: {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
      field: "demandingAttention",
    },
    {
      code: "invalid-boolean",
      context: {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
      field: "isOnAllVirtualDesktops",
    },
    {
      code: "invalid-boolean",
      context: {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
      field: "isLauncher",
    },
    {
      code: "invalid-boolean",
      context: {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
      field: "isWindow",
    },
    {
      code: "invalid-list",
      context: {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
      field: "activities",
    },
    {
      code: "invalid-list",
      context: {
        publicationKey: "normal:1",
        sourceModel: "normal",
        sourceRow: 3,
      },
      field: "virtualDesktops",
    },
  ],
);
assert.deepEqual(
  plain(
    logic.taskEntryDiagnostics(
      {
        index: 1,
        activities: ["work"],
        demandingAttention: false,
        isOnAllVirtualDesktops: false,
        isLauncher: false,
        isWindow: true,
        virtualDesktops: { 0: "desktop-a", length: 1 },
      },
      {
        sourceModel: "remoteAttention",
        sourceRow: 1,
      },
    ),
  ),
  [],
);
assert.deepEqual(
  plain(
    logic.taskEntryDiagnostics({
      index: 1,
      activities: ["work"],
      demandingAttention: false,
      isOnAllVirtualDesktops: false,
      isLauncher: false,
      isWindow: true,
      virtualDesktops: { 0: "desktop-a", length: 1 },
    }),
  ),
  [],
);

const baseTask = logic.createBaseTaskEntry(
  {
    activities: ["work"],
    appName: "Fallback App",
    demandingAttention: 1,
    iconSource: "app-icon",
    index: 7,
    isOnAllVirtualDesktops: false,
    isWindow: true,
    launcherUrl: "app.desktop",
    virtualDesktops: ["desktop-a"],
  },
  "application-x-executable",
);

assert.deepEqual(plain(baseTask.activities), ["work"]);
assert.equal(baseTask.demandingAttention, true);
assert.equal(baseTask.iconSource, "app-icon");
assert.equal(baseTask.index, 7);
assert.equal(baseTask.isOnAllVirtualDesktops, false);
assert.equal(baseTask.isWindow, true);
assert.equal(baseTask.launcherUrl, "app.desktop");
assert.equal(baseTask.title, "Fallback App");
assert.deepEqual(plain(baseTask.virtualDesktops), ["desktop-a"]);
assert.equal("modelIndex" in baseTask, false);
