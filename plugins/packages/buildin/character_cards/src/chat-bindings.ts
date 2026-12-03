import type { ActivePrompt, Card, Group } from "./model";
import { requireId } from "./validation";

/** Describes the plugin-owned meaning of an opaque chat selection token. */
export type ChatSelection = { kind: "card" | "group" | "model"; id: string };

/** Parses the exact plugin selection format without guessing or selecting a default. */
export function parseChatSelection(selection: string): ChatSelection {
  requireId(selection, "chat selection");
  const parsed = /^(card|group|model):([^\s]+)$/u.exec(selection);
  if (parsed === null) throw new Error("Invalid plugin chat selection: " + selection);
  const kind = parsed[1];
  if (kind === "model" && parsed[2] !== "chat") throw new Error("Invalid model selection: " + selection);
  if (kind !== "card" && kind !== "group" && kind !== "model") throw new Error("Invalid chat selection kind: " + kind);
  return { kind, id: parsed[2] };
}

/** Requires the persisted selection to reference exactly one genuine plugin record. */
export function requireChatSelection(selection: string, cards: Card[], groups: Group[]): ChatSelection {
  const parsed = parseChatSelection(selection);
  if (parsed.kind === "model") return parsed;
  const records = parsed.kind === "card" ? cards : groups;
  let matches = 0;
  for (const record of records) if (record.id === parsed.id) matches += 1;
  if (matches !== 1) throw new Error("Chat selection does not identify exactly one stored record: " + selection);
  if (parsed.kind === "group") for (const group of groups) if (group.id === parsed.id && group.members.length === 0) throw new Error("A bound chat group must have actual participants: " + group.id);
  return parsed;
}

/** Treats absent role associations as model-only without changing their persisted identities. */
export function resolveChatSelection(selection: string | null, cards: readonly Card[], groups: readonly Group[]): string {
  // A conversation that never bound a role stays model-only. This is the initial
  // state of a brand new chat, not a downgrade of an existing selection.
  if (selection === null) return "model:chat";
  const parsed = parseChatSelection(selection);
  if (parsed.kind === "model") return selection;
  // From here on the conversation *did* bind a role. Silently rewriting it to
  // "model:chat" made the assistant write the raw model id into the message
  // author field and then fail to read that history back, so an unusable
  // binding is reported instead of being replaced behind the user's back.
  const recordKind = parsed.kind === "card" ? "角色卡" : "角色组";
  if (!(parsed.kind === "card" ? cards : groups).some(record => record.id === parsed.id)) {
    throw new Error(`本会话绑定的${recordKind}已被删除（${parsed.id}），请在输入框重新选择角色`);
  }
  if (parsed.kind === "group") {
    const group = groups.find(record => record.id === parsed.id)!;
    if (group.members.length === 0) {
      throw new Error(`本会话绑定的角色组「${group.name}」没有成员，请先添加成员`);
    }
    const missing = group.members.filter(member => !cards.some(card => card.id === member.characterCardId));
    if (missing.length > 0) {
      throw new Error(`本会话绑定的角色组「${group.name}」有 ${missing.length} 位成员已被删除，请修复后再使用`);
    }
  }
  requireChatSelection(selection, [...cards], [...groups]);
  return selection;
}

/** Serializes the actual current product selection for an explicit new-chat binding. */
export function selectionForActive(active: ActivePrompt): string {
  if ("Model" in active) return "model:chat";
  if ("CharacterCard" in active) return "card:" + active.CharacterCard.id;
  return "group:" + active.CharacterGroup.id;
}

/** Owns the plugin's bindings and creation drafts after repository initialization. */
export interface CharacterChatBindings {
  findChatBinding(chatId: string): Promise<import("./model").ChatBinding | null>;
  readChatBinding(chatId: string): Promise<import("./model").ChatBinding>;
  listChatBindings(): Promise<import("./model").ChatBinding[]>;
  bindingsForChats(chatIds: readonly string[]): Promise<Map<string, string>>;
  chatsForMemoryOwner(ownerKey: string): Promise<string[]>;
  writeChatBinding(binding: import("./model").ChatBinding): Promise<import("./model").ChatBinding>;
  prepareChatBinding(binding: import("./model").ChatBinding): Promise<void>;
  readDraftBinding(chatId: string): Promise<import("./model").ChatBinding>;
  commitDraftBinding(chatId: string): Promise<void>;
  abortDraftBinding(chatId: string): Promise<void>;
  deleteChatBinding(chatId: string): Promise<{ chatId: string; deleted: boolean }>;
}
