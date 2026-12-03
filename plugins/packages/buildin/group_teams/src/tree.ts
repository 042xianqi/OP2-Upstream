import type {
  ResolvedTeamNode,
  ResolvedTeamTree,
  TeamMemberRef,
  TeamRecord,
} from "./api";

/**
 * Absolute nesting depth ceiling, counted in levels.
 *
 * The reference group-team design keeps its management tree to three levels
 * (root + middle + leaf). Work-group nesting reuses the same budget, so the hard
 * cap here is four levels and the default is the reference three.
 */
export const TEAM_MAX_DEPTH = 4;
/** Default number of levels, matching the reference three-level organisation tree. */
export const TEAM_DEFAULT_DEPTH = 3;

/** Rejects a non-identifier or blank id before it can reach storage. */
function requireId(value: unknown, what: string): string {
  if (typeof value !== "string") throw new Error(what + " 必须是字符串");
  const trimmed = value.trim();
  if (trimmed === "") throw new Error(what + " 不能为空");
  if (!/^[A-Za-z0-9._:-]+$/.test(trimmed)) throw new Error(what + " 含有非法字符: " + trimmed);
  return trimmed;
}

/**
 * Requires a human-readable label such as a team name.
 *
 * Names are shown to the user and are allowed to contain spaces and non-ASCII
 * text; only ids must stay identifier-safe. Using the id rule for names rejected
 * every Chinese team name.
 */
function requireLabel(value: unknown, what: string): string {
  if (typeof value !== "string") throw new Error(what + " 必须是字符串");
  const trimmed = value.trim();
  if (trimmed === "") throw new Error(what + " 不能为空");
  if (trimmed.length > 200) throw new Error(what + " 过长（最多 200 字）");
  return trimmed;
}

/** Requires a whole-number depth inside the supported range. */
export function normalizeTeamDepth(value: number | undefined): number {
  if (value === undefined) return TEAM_DEFAULT_DEPTH;
  if (!Number.isSafeInteger(value) || value < 1 || value > TEAM_MAX_DEPTH) {
    throw new Error("团队嵌套深度必须是 1 到 " + TEAM_MAX_DEPTH + " 的整数");
  }
  return value;
}

/** Validates one member reference without guessing a kind from its id. */
export function validateMember(value: TeamMemberRef): TeamMemberRef {
  if (value === null || typeof value !== "object") throw new Error("团队成员必须是对象");
  if (value.kind !== "card" && value.kind !== "group") {
    throw new Error("团队成员类型只能是 card 或 group");
  }
  const id = requireId(value.id, "团队成员 ID");
  if (!Number.isSafeInteger(value.displayOrder)) {
    throw new Error("团队成员顺序必须是整数");
  }
  return { kind: value.kind, id, displayOrder: value.displayOrder };
}

/**
 * Validates one team record.
 *
 * A member pointing at its own team id is rejected here because it is always a
 * cycle regardless of the rest of the graph; the full cycle check needs the whole
 * collection and lives in `assertNoCycle`.
 */
export function validateTeam(value: TeamRecord): TeamRecord {
  if (value === null || typeof value !== "object") throw new Error("团队必须是对象");
  const id = requireId(value.id, "团队 ID");
  const name = requireLabel(value.name, "团队名称");
  if (typeof value.description !== "string") throw new Error("团队描述必须是字符串");
  const leadCardId = value.leadCardId === "" ? "" : requireId(value.leadCardId, "主控角色卡 ID");
  const parentGroupId = value.parentGroupId === null
    ? null
    : requireId(value.parentGroupId, "上级团队 ID");
  if (parentGroupId === id) throw new Error("团队不能把自己设为上级团队: " + id);
  if (!Array.isArray(value.members)) throw new Error("团队成员必须是数组");
  const members = value.members.map(validateMember);
  const seen = new Set<string>();
  for (const member of members) {
    const key = member.kind + ":" + member.id;
    if (seen.has(key)) throw new Error("团队成员重复: " + key);
    seen.add(key);
    if (member.kind === "group" && member.id === id) {
      throw new Error("团队不能把自己作为成员: " + id);
    }
  }
  if (value.dispatchMode !== "leader_only" && value.dispatchMode !== "by_supervisor") {
    throw new Error("派单模式只能是 leader_only 或 by_supervisor");
  }
  if (!Number.isSafeInteger(value.createdAt) || !Number.isSafeInteger(value.updatedAt)) {
    throw new Error("团队时间戳必须是整数");
  }
  return {
    id,
    name,
    description: value.description,
    leadCardId,
    parentGroupId,
    members: members.sort((a, b) => a.displayOrder - b.displayOrder),
    dispatchMode: value.dispatchMode,
    createdAt: value.createdAt,
    updatedAt: value.updatedAt,
  };
}

/** Indexes teams by id and rejects duplicates so later lookups cannot be ambiguous. */
export function indexTeams(teams: readonly TeamRecord[]): Map<string, TeamRecord> {
  const byId = new Map<string, TeamRecord>();
  for (const team of teams) {
    const valid = validateTeam(team);
    if (byId.has(valid.id)) throw new Error("团队 ID 重复: " + valid.id);
    byId.set(valid.id, valid);
  }
  return byId;
}

/**
 * Walks up the parent chain and rejects cycles.
 *
 * This is the check the reference design relies on for its management tree: a
 * single root, no cycles. A missing parent is reported instead of being silently
 * dropped, because a dangling parent is exactly the kind of quiet rewrite that
 * made chat roles fall back to the plain model before.
 */
export function assertNoCycle(teams: readonly TeamRecord[]): void {
  const byId = indexTeams(teams);
  for (const team of byId.values()) {
    const visited = new Set<string>([team.id]);
    let current = team.parentGroupId;
    while (current !== null) {
      if (visited.has(current)) {
        throw new Error("团队层级出现循环: " + [...visited, current].join(" -> "));
      }
      visited.add(current);
      const parent = byId.get(current);
      if (parent === undefined) {
        throw new Error("团队「" + team.name + "」的上级团队不存在: " + current);
      }
      current = parent.parentGroupId;
    }
  }
}

/**
 * Returns every team reachable from `rootTeamId`, breadth first.
 *
 * Depth is measured from the root. Exceeding `maxDepth` is an error rather than a
 * truncation, so a user who nests too deeply is told instead of silently losing
 * their work groups.
 */
export function resolveTeamTree(
  rootTeamId: string,
  teams: readonly TeamRecord[],
  maxDepth: number = TEAM_DEFAULT_DEPTH,
): ResolvedTeamTree {
  const limit = normalizeTeamDepth(maxDepth);
  const root = requireId(rootTeamId, "根团队 ID");
  assertNoCycle(teams);
  const byId = indexTeams(teams);
  if (!byId.has(root)) throw new Error("团队不存在: " + root);

  const levels: ResolvedTeamNode[] = [];
  const speakingOrder: string[] = [];
  const seen = new Set<string>();

  /**
   * Visits one level and queues its nested teams.
   *
   * `depth` is zero-based here; the user-facing level count is `depth + 1`, so a
   * tree that reaches `depth === limit` already exceeds the configured number of
   * levels and is reported instead of being truncated.
   */
  const visit = (teamId: string, depth: number): void => {
    if (depth >= limit) throw new Error("团队嵌套超过 " + limit + " 层: " + teamId);
    if (seen.has(teamId)) throw new Error("团队在树中重复出现: " + teamId);
    seen.add(teamId);
    const team = byId.get(teamId);
    if (team === undefined) throw new Error("嵌套成员指向不存在的团队: " + teamId);
    const cardIds = team.members.filter(m => m.kind === "card").map(m => m.id);
    const childTeamIds = team.members.filter(m => m.kind === "group").map(m => m.id);
    levels.push({ teamId, name: team.name, depth, cardIds, childTeamIds });
    for (const cardId of cardIds) speakingOrder.push(cardId);
    for (const childId of childTeamIds) visit(childId, depth + 1);
  };

  visit(root, 0);
  const maxReached = levels.reduce((max, level) => Math.max(max, level.depth), 0);
  return { rootTeamId: root, levels, maxDepth: maxReached + 1, speakingOrder };
}

/**
 * Resolves the speaking cards for one team, following the same rule the character
 * plugin now uses: a team that cannot produce speakers is an error, never a quiet
 * fallback to the plain model.
 */
export function resolveTeamSpeakers(
  teamId: string,
  teams: readonly TeamRecord[],
  maxDepth: number = TEAM_DEFAULT_DEPTH,
): string[] {
  const tree = resolveTeamTree(teamId, teams, maxDepth);
  if (tree.speakingOrder.length === 0) {
    throw new Error("团队「" + tree.levels[0].name + "」没有可发言的角色卡，请先添加成员");
  }
  return tree.speakingOrder;
}

/**
 * Resolves the dispatch target set for a leader.
 *
 * `leader_only` means the lead may only hand work to direct children;
 * `by_supervisor` allows each nested level to hand work to its own children. Both
 * modes still come from the resolved tree, so a dispatch target can never be a
 * team the lead does not actually own.
 */
export function resolveDispatchTargets(
  teamId: string,
  leadCardId: string,
  teams: readonly TeamRecord[],
  maxDepth: number = TEAM_DEFAULT_DEPTH,
): TeamMemberRef[] {
  const tree = resolveTeamTree(teamId, teams, maxDepth);
  const byId = indexTeams(teams);
  const root = byId.get(tree.rootTeamId);
  if (root === undefined) throw new Error("团队不存在: " + tree.rootTeamId);
  if (leadCardId !== "" && root.leadCardId !== leadCardId) {
    throw new Error("只有主控才能派单: " + leadCardId);
  }
  if (root.dispatchMode === "leader_only") return [...root.members];
  // by_supervisor: the lead may reach every member at every nested level.
  const targets: TeamMemberRef[] = [];
  for (const level of tree.levels) {
    const team = byId.get(level.teamId);
    if (team === undefined) continue;
    targets.push(...team.members);
  }
  return targets;
}