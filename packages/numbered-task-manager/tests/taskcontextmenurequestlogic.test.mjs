// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

import assert from "node:assert/strict";

import { loadQmlJsModule } from "./qml-js-module.mjs";

const logic = await loadQmlJsModule(
  new URL(
    "../package/contents/ui/TaskContextMenuRequestLogic.mjs",
    import.meta.url,
  ),
  ["contextMenuCreationResult", "contextMenuRequestResult"],
);
assert.equal(
  logic.contextMenuRequestResult({
    sourceIndex: 4,
    task: { entryKey: "task-1", title: "Task" },
    taskRolePort: {},
    visualParent: { width: 320 },
  }).code,
  "ready",
);
assert.equal(
  logic.contextMenuRequestResult({
    sourceIndex: 4,
    taskRolePort: {},
  }).code,
  "missing-visual-parent",
);
assert.equal(
  logic.contextMenuRequestResult({
    sourceIndex: -1,
    taskRolePort: {},
    visualParent: { width: 320 },
  }).code,
  "invalid-source-index",
);
assert.equal(logic.contextMenuCreationResult(null, {}).code, "create-failed");
assert.equal(
  logic.contextMenuCreationResult({ objectName: "menu" }, {}).ok,
  true,
);
