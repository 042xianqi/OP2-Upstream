// Public contract copied next to the package so dependency packages stay self-contained.

/** Preserves the host JSON object contract without an external type import. */
export type JsonObject = Record<string, unknown>;

/** Identifies what one team member points at. */
export type TeamMemberKind = "card" | "group";

/**
 * Declares one member of a team.
 *
 * `card` points at a character card; `group` points at another team, which is how
 * a big group owns several small work groups. The nesting is resolved by
 * `resolveTeamTree`, which also rejects cycles.
 */
export interface TeamMemberRef {
  kind: TeamMemberKind;
  /** Character card id for `card`, group id for `group`. */
  id: string;
  displayOrder: number;
}

/** Declares how a leader hands work to the rest of the team. */
export type TeamDispatchMode = "leader_only" | "by_supervisor";

/** Declares one durable team record, including optional parent nesting. */
export interface TeamRecord {
  id: string;
  name: string;
  description: string;
  /** Character card id of the group lead. Empty means the team has no lead yet. */
  leadCardId: string;
  /** Wraps the team inside another team; null means a root team. */
  parentGroupId: string | null;
  members: TeamMemberRef[];
  dispatchMode: TeamDispatchMode;
  createdAt: number;
  updatedAt: number;
}

/** Declares one recorded dispatch from a leader to a member. */
export interface TeamAssignmentRecord {
  id: string;
  teamId: string;
  /** Character card id or nested group id that receives the work. */
  assigneeKind: TeamMemberKind;
  assigneeId: string;
  /** Parent assignment id, or null for a dispatch started by the lead. */
  parentAssignmentId: string | null;
  status: "queued" | "running" | "completed" | "failed" | "cancelled";
  createdAt: number;
  updatedAt: number;
}

/** Reports the resolved nesting of one root team down to every reachable member. */
export interface ResolvedTeamNode {
  /** Team id at this level. */
  teamId: string;
  name: string;
  /** Zero-based level index from the root; the root is 0. */
  depth: number;
  /** Character card ids that speak at this level, in declared order. */
  cardIds: string[];
  /** Nested team ids, in declared order. */
  childTeamIds: string[];
}

/** Publishes the resolution result including the flattened speaking order. */
export interface ResolvedTeamTree {
  rootTeamId: string;
  /** Every reachable level, breadth first from the root. */
  levels: ResolvedTeamNode[];
  /** Number of levels actually reached, counting the root as level one. */
  maxDepth: number;
  /** Speaking order when the whole tree is run once: each level's cards, in order. */
  speakingOrder: string[];
}
