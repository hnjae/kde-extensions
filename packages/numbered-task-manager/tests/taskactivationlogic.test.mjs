// SPDX-FileCopyrightText: 2026 KIM Hyunjae
// SPDX-License-Identifier: AGPL-3.0-or-later

import assert from "node:assert/strict";

import { loadQmlJsModule } from "./qml-js-module.mjs";

const logic = await loadQmlJsModule(
  new URL("../package/contents/ui/TaskActivationLogic.mjs", import.meta.url),
  [
    "activationExecutionContext",
    "activationExecutionResult",
    "shortcutActivationRequest",
    "taskActivationRequest",
  ],
);
const plain = (value) => JSON.parse(JSON.stringify(value));
const normalTask = {
  entryKey: "normal-task",
  sourceIndex: 1,
  title: "Normal Task",
};

assert.deepEqual(
  plain(
    logic.taskActivationRequest("activateTask", normalTask, {
      sourceModel: "normal",
    }),
  ),
  {
    action: "activateTask",
    code: "ready",
    context: {
      entryKey: "normal-task",
      sourceIndex: 1,
      sourceModel: "normal",
      title: "Normal Task",
    },
    diagnostic: false,
    ok: true,
    sourceIndex: 1,
    sourceModel: "normal",
  },
);

assert.equal(
  logic.taskActivationRequest("activateTask", null, {
    sourceModel: "normal",
  }).code,
  "missing-task",
);

assert.equal(
  logic.taskActivationRequest(
    "activateTask",
    { entryKey: "bad-task", sourceIndex: -1, title: "Bad Task" },
    { sourceModel: "normal" },
  ).code,
  "invalid-source-index",
);

assert.equal(
  logic.taskActivationRequest(
    "activateTask",
    {
      entryKey: "stale-task",
      modelIndex: { valid: false },
      sourceIndex: 2,
      title: "Stale Task",
    },
    { sourceModel: "normal" },
  ).code,
  "ready",
);

const readyRequest = logic.taskActivationRequest("activateTask", normalTask, {
  sourceModel: "normal",
});
assert.equal(
  logic.activationExecutionResult(readyRequest, {
    requestActivate() {},
  }).code,
  "executed",
);
assert.equal(
  logic.activationExecutionResult(readyRequest, null).code,
  "missing-activation-target",
);
assert.equal(
  logic.activationExecutionResult(readyRequest, {}).code,
  "missing-request-activate",
);

const executionContext = logic.activationExecutionContext(readyRequest);
assert.equal(executionContext.sourceIndexValid, true);
assert.equal(
  logic.activationExecutionContext({
    context: { sourceIndexValid: false },
    sourceIndex: 1,
  }).sourceIndexValid,
  false,
);

assert.equal(logic.shortcutActivationRequest([], 0).code, "no-target");

const normalDescriptor = {
  entry: normalTask,
  kind: "normal",
  numbered: true,
  slotNumber: 1,
  sourceIndex: 0,
  sourceModel: "normal",
};
const normalShortcutRequest = logic.shortcutActivationRequest(
  [normalDescriptor],
  0,
);
assert.equal(normalShortcutRequest.code, "ready");
assert.equal(normalShortcutRequest.sourceIndex, 1);
assert.equal(normalShortcutRequest.context.shortcutIndex, 0);

const remoteDescriptor = {
  count: 2,
  entry: {
    entryKey: "attention:1",
    sourceIndex: 4,
    title: "Attention Task",
  },
  isMeta0Target: true,
  kind: "remoteAttention",
  numbered: false,
  slotNumber: 0,
  sourceIndex: -1,
  sourceModel: "remoteAttention",
};
const remoteShortcutRequest = logic.shortcutActivationRequest(
  [normalDescriptor, remoteDescriptor],
  9,
);
assert.equal(remoteShortcutRequest.code, "ready");
assert.equal(remoteShortcutRequest.sourceIndex, 4);
assert.equal(remoteShortcutRequest.sourceModel, "remoteAttention");

const invalidNormalDescriptor = {
  entry: normalTask,
  kind: "normal",
  numbered: true,
  slotNumber: 2,
  sourceIndex: 0,
  sourceModel: "normal",
};
assert.equal(
  logic.shortcutActivationRequest([invalidNormalDescriptor], 0).code,
  "no-target",
);
