import assert from "node:assert/strict";
import test from "node:test";
import { fileURLToPath } from "node:url";
// Resolve the compiled module by absolute URL: a hand-counted relative path broke
// twice here, and a wrong "../" count silently points outside the package.
const {
  TEAM_DEFAULT_DEPTH,
  TEAM_MAX_DEPTH,
  assertNoCycle,
  normalizeTeamDepth,
  resolveDispatchTargets,
  resolveTeamSpeakers,
  resolveTeamTree,
  validateTeam,
} = await import(fileURLToPath(new URL("../.test-dist/tree.js", import.meta.url)));

/** Builds one team record with deterministic timestamps so assertions stay stable. */
function team(over) {
  return Object.assign({
    id: "t1",
    name: "大群",
    description: "",
    leadCardId: "lead",
    parentGroupId: null,
    members: [],
    dispatchMode: "leader_only",
    createdAt: 1,
    updatedAt: 1,
  }, over);
}

/** Builds one card member reference. */
function card(id, displayOrder) {
  return { kind: "card", id, displayOrder };
}

/** Builds one nested-group member reference. */
function subgroup(id, displayOrder) {
  return { kind: "group", id, displayOrder };
}

test("tree: a big group owns small work groups and flattens the speaking order", () => {
  const teams = [
    team({ id: "big", name: "大群", leadCardId: "boss", members: [card("boss", 0), subgroup("small-a", 1), subgroup("small-b", 2)] }),
    team({ id: "small-a", name: "小群A", parentGroupId: "big", leadCardId: "a1", members: [card("a1", 0), card("a2", 1)] }),
    team({ id: "small-b", name: "小群B", parentGroupId: "big", leadCardId: "b1", members: [card("b1", 0)] }),
  ];
  const tree = resolveTeamTree("big", teams);
  assert.equal(tree.rootTeamId, "big");
  // Two levels are reached: the big group and its two small groups.
  assert.equal(tree.maxDepth, 2);
  assert.deepEqual(tree.levels.map(l => l.teamId), ["big", "small-a", "small-b"]);
  assert.deepEqual(tree.levels[0].childTeamIds, ["small-a", "small-b"]);
  // Speaking order is each level's cards in declared order, depth first.
  assert.deepEqual(tree.speakingOrder, ["boss", "a1", "a2", "b1"]);
  assert.deepEqual(resolveTeamSpeakers("big", teams), ["boss", "a1", "a2", "b1"]);
});

test("tree: member order honours displayOrder rather than array order", () => {
  const teams = [
    team({ id: "g", members: [card("second", 5), card("first", 1)] }),
  ];
  assert.deepEqual(resolveTeamTree("g", teams).speakingOrder, ["first", "second"]);
});

test("tree: three levels resolve, a fourth is rejected by the default level budget", () => {
  // l0 -> l1 -> l2 is exactly three levels, which the default budget allows.
  const teams = [
    team({ id: "l0", members: [subgroup("l1", 0)] }),
    team({ id: "l1", parentGroupId: "l0", members: [subgroup("l2", 0)] }),
    team({ id: "l2", parentGroupId: "l1", members: [card("c", 0)] }),
  ];
  const tree = resolveTeamTree("l0", teams, 3);
  assert.equal(tree.maxDepth, 3);
  assert.deepEqual(tree.speakingOrder, ["c"]);
  // Adding a fourth level exceeds the default budget and must be reported.
  const four = [
    team({ id: "l0", members: [subgroup("l1", 0)] }),
    team({ id: "l1", parentGroupId: "l0", members: [subgroup("l2", 0)] }),
    team({ id: "l2", parentGroupId: "l1", members: [subgroup("l3", 0)] }),
    team({ id: "l3", parentGroupId: "l2", members: [card("deep", 0)] }),
  ];
  assert.throws(() => resolveTeamTree("l0", four), /超过 3 层/);
});

test("tree: parent chain cycles are rejected instead of recursing forever", () => {
  // a -> b -> a, an ordinary parent cycle.
  const cyclic = [
    team({ id: "a", parentGroupId: "b" }),
    team({ id: "b", parentGroupId: "a" }),
  ];
  assert.throws(() => assertNoCycle(cyclic), /循环/);
  assert.throws(() => resolveTeamTree("a", cyclic), /循环/);
  // A team listing itself as a nested member is also a cycle.
  assert.throws(() => validateTeam(team({ id: "self", members: [subgroup("self", 0)] })), /不能把自己作为成员/);
  // A team cannot be its own parent either.
  assert.throws(() => validateTeam(team({ id: "p", parentGroupId: "p" })), /不能把自己设为上级/);
});

test("tree: a dangling parent or missing nested team is an error, not a silent drop", () => {
  const danglingParent = [team({ id: "a", parentGroupId: "ghost" })];
  assert.throws(() => assertNoCycle(danglingParent), /上级团队不存在/);
  const missingChild = [team({ id: "a", members: [subgroup("ghost", 0)] })];
  assert.throws(() => resolveTeamTree("a", missingChild), /不存在的团队/);
  assert.throws(() => resolveTeamTree("nope", [team({ id: "a" })]), /团队不存在/);
});

test("tree: a team with no speakers throws instead of falling back to the plain model", () => {
  const empty = [team({ id: "a", members: [] })];
  assert.throws(() => resolveTeamSpeakers("a", empty), /没有可发言的角色卡/);
  // Only nested group members and no cards anywhere: still no speakers.
  const groupsOnly = [
    team({ id: "a", members: [subgroup("b", 0)] }),
    team({ id: "b", parentGroupId: "a", members: [] }),
  ];
  assert.throws(() => resolveTeamSpeakers("a", groupsOnly), /没有可发言的角色卡/);
});

test("tree: duplicate ids, duplicate members and bad ids are rejected", () => {
  assert.throws(() => validateTeam(team({ members: [card("x", 0), card("x", 1)] })), /团队成员重复/);
  assert.throws(() => resolveTeamTree("a", [team({ id: "a" }), team({ id: "a" })]), /团队 ID 重复/);
  assert.throws(() => validateTeam(team({ id: "" })), /不能为空/);
  assert.throws(() => validateTeam(team({ id: "a", name: "x".repeat(201) })), /过长/);
  assert.throws(() => validateTeam(team({ members: [{ kind: "robot", id: "x", displayOrder: 0 }] })), /card 或 group/);
  assert.throws(() => validateTeam(team({ dispatchMode: "anything" })), /leader_only 或 by_supervisor/);
});

test("tree: dispatch targets follow the declared mode and require the real lead", () => {
  const teams = [
    team({ id: "big", leadCardId: "boss", dispatchMode: "leader_only", members: [card("boss", 0), subgroup("small", 1)] }),
    team({ id: "small", parentGroupId: "big", leadCardId: "s1", dispatchMode: "by_supervisor", members: [card("s1", 0), card("s2", 1)] }),
  ];
  // leader_only reaches only the direct members of the root team.
  assert.deepEqual(resolveDispatchTargets("big", "boss", teams).map(m => m.id), ["boss", "small"]);
  // by_supervisor reaches every level, so the lead can hand work into the sub team.
  const wide = [Object.assign({}, teams[0], { dispatchMode: "by_supervisor" }), teams[1]];
  assert.deepEqual(resolveDispatchTargets("big", "boss", wide).map(m => m.id), ["boss", "small", "s1", "s2"]);
  // A non-lead cannot dispatch at all.
  assert.throws(() => resolveDispatchTargets("big", "someone-else", teams), /只有主控才能派单/);
});

test("tree: the depth limit is configurable within its hard cap", () => {
  assert.equal(TEAM_DEFAULT_DEPTH, 3);
  assert.equal(TEAM_MAX_DEPTH, 4);
  assert.equal(normalizeTeamDepth(undefined), 3);
  assert.equal(normalizeTeamDepth(1), 1);
  assert.equal(normalizeTeamDepth(4), 4);
  for (const bad of [0, -1, 5, 1.5, NaN, Infinity]) {
    assert.throws(() => normalizeTeamDepth(bad), /1 到 4/);
  }
  const chain = [
    team({ id: "l0", members: [subgroup("l1", 0)] }),
    team({ id: "l1", parentGroupId: "l0", members: [subgroup("l2", 0)] }),
    team({ id: "l2", parentGroupId: "l1", members: [subgroup("l3", 0)] }),
    team({ id: "l3", parentGroupId: "l2", members: [card("deep", 0)] }),
  ];
  // Four levels fit the hard cap but not the default three.
  assert.throws(() => resolveTeamTree("l0", chain), /超过 3 层/);
  assert.equal(resolveTeamTree("l0", chain, 4).maxDepth, 4);
});