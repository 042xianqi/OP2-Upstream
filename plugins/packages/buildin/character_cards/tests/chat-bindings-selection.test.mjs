import assert from "node:assert/strict";
import test from "node:test";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

// Compile the plugin's binding module on demand: the package has no separate test
// build step for it, and importing the TypeScript directly would need a loader.
const require = createRequire(import.meta.url);
const { buildSync } = require("esbuild");
const root = fileURLToPath(new URL("../", import.meta.url));
const bundle = buildSync({
  absWorkingDir: root,
  entryPoints: [root + "src/chat-bindings.ts"],
  bundle: true,
  format: "cjs",
  platform: "neutral",
  target: "es2020",
  write: false,
});
const module = { exports: {} };
new Function("module", "exports", "require", bundle.outputFiles[0].text)(module, module.exports, require);
const { parseChatSelection, requireChatSelection, resolveChatSelection, selectionForActive } = module.exports;

const cards = [{ id: "c1", name: "A" }, { id: "c2", name: "B" }];
const groups = [
  { id: "g1", name: "大群", members: [{ characterCardId: "c1", orderIndex: 0 }] },
  { id: "g-empty", name: "空群", members: [] },
  { id: "g-broken", name: "坏群", members: [{ characterCardId: "gone", orderIndex: 0 }] },
];

test("bindings: a chat that never bound a role stays model-only", () => {
  // This is the initial state of a brand new chat, not a downgrade.
  assert.equal(resolveChatSelection(null, cards, groups), "model:chat");
  assert.equal(resolveChatSelection("model:chat", cards, groups), "model:chat");
});

test("bindings: a usable card or group selection is preserved exactly", () => {
  assert.equal(resolveChatSelection("card:c1", cards, groups), "card:c1");
  assert.equal(resolveChatSelection("group:g1", cards, groups), "group:g1");
});

test("bindings: a deleted card or group is reported, never silently rewritten", () => {
  // Before this change these cases returned "model:chat", and the assistant then
  // wrote the raw model id into the message author field.
  assert.throws(() => resolveChatSelection("card:gone", cards, groups), /已被删除/);
  assert.throws(() => resolveChatSelection("group:gone", cards, groups), /已被删除/);
});

test("bindings: an unusable group is reported with the reason", () => {
  assert.throws(() => resolveChatSelection("group:g-empty", cards, groups), /没有成员/);
  assert.throws(() => resolveChatSelection("group:g-broken", cards, groups), /位成员已被删除/);
});

test("bindings: malformed selection tokens are rejected before any lookup", () => {
  for (const bad of ["", "card", "card:", ":c1", "model:other", "robot:c1"]) {
    assert.throws(() => parseChatSelection(bad));
  }
  assert.deepEqual(parseChatSelection("card:c1"), { kind: "card", id: "c1" });
  assert.deepEqual(parseChatSelection("group:g1"), { kind: "group", id: "g1" });
  assert.deepEqual(parseChatSelection("model:chat"), { kind: "model", id: "chat" });
});

test("bindings: requireChatSelection refuses a group with no real participants", () => {
  assert.throws(() => requireChatSelection("group:g-empty", cards, groups), /participant|参与者/);
});

test("bindings: the serialized global selection maps to a chat selection", () => {
  assert.equal(selectionForActive({ Model: { id: "chat" } }), "model:chat");
  assert.equal(selectionForActive({ CharacterCard: { id: "c1" } }), "card:c1");
  assert.equal(selectionForActive({ CharacterGroup: { id: "g1" } }), "group:g1");
});