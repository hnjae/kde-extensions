// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

import assert from "node:assert/strict";

import { loadQmlJsModule } from "./qml-js-module.mjs";

const logic = await loadQmlJsModule(
  new URL(
    "../package/contents/ui/TaskContextMenuTaskCommandLogic.mjs",
    import.meta.url,
  ),
  [
    "contextMenuTaskExecutionResult",
    "contextMenuTaskRequest",
    "executeContextMenuTaskRequest",
  ],
);
const commandLogic = await loadQmlJsModule(
  new URL(
    "../package/contents/ui/TaskContextMenuCommandLogic.mjs",
    import.meta.url,
  ),
  ["contextMenuTaskCommand"],
);
const sourceIndex = 4;

const readyRequest = logic.contextMenuTaskRequest(
  commandLogic.contextMenuTaskCommand("requestMove"),
  {
    requestMove() {},
  },
  sourceIndex,
  { entryKey: "task-1", title: "Task" },
);
assert.equal(readyRequest.code, "ready");
assert.equal(readyRequest.sourceIndex, sourceIndex);
assert.equal(
  logic.contextMenuTaskExecutionResult(readyRequest).code,
  "executed",
);

assert.equal(
  logic.contextMenuTaskRequest(
    commandLogic.contextMenuTaskCommand("requestMove"),
    null,
    sourceIndex,
    {},
  ).code,
  "missing-task-model",
);
assert.equal(
  logic.contextMenuTaskRequest(
    commandLogic.contextMenuTaskCommand("requestMove"),
    { requestMove() {} },
    -1,
    {},
  ).code,
  "invalid-source-index",
);
assert.equal(
  logic.contextMenuTaskRequest(
    commandLogic.contextMenuTaskCommand("requestUnknown"),
    {},
    sourceIndex,
    {},
  ).code,
  "unsupported-request-method",
);

const executedIndexes = [];
const executionRequest = logic.contextMenuTaskRequest(
  commandLogic.contextMenuTaskCommand("requestClose"),
  {
    requestClose(resolvedIndex) {
      executedIndexes.push(resolvedIndex);
    },
  },
  sourceIndex,
  {},
);
const executionResult = logic.executeContextMenuTaskRequest(executionRequest, {
  requestClose(resolvedIndex) {
    executedIndexes.push(resolvedIndex);
  },
});
assert.equal(executionResult.code, "executed");
assert.deepEqual(executedIndexes, [sourceIndex]);
