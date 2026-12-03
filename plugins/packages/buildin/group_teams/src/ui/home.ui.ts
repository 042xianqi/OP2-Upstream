import type { ComposeDslContext, ComposeNode } from "../../../../../types/compose-dsl";

/**
 * Explains the nested team model and exposes the current tree summary.
 *
 * This screen intentionally stays read-only: team creation and nesting arrive with
 * the storage layer, and a screen that pretends to save would be worse than one
 * that clearly says what it can do today.
 */
export default function GroupTeamsHome(ctx: ComposeDslContext): ComposeNode {
  const { UI, Modifier: M } = ctx, c = ctx.MaterialTheme.colorScheme;
  const [locale] = ctx.useState("locale", "zh");
  const en = locale.startsWith("en");

  return UI.Column({ modifier: M.padding(16, 16), verticalArrangement: "start" }, [
    UI.Row({ verticalAlignment: "center" }, [
      UI.Icon({ name: "account_tree_rounded", size: 20, tint: c.primary }),
      UI.Spacer({ width: 10 }),
      UI.Text({
        text: en ? "Group teams" : "群组团队",
        style: "titleMedium",
        fontWeight: "600",
        color: c.onSurface,
      }),
    ]),
    UI.Text({
      text: en
        ? "A big group can own several small work groups. Each level has its own lead and its own speaking order; nesting is checked for cycles and depth before anything runs."
        : "大群可以管理多个小工作群。每一层有自己的主控和发言顺序；运行前会检查层级循环与深度，嵌套不合规直接报错，不会静默降级。",
      style: "bodyMedium",
      color: c.onSurfaceVariant,
    }),
    UI.Text({
      text: en
        ? "Depth limit: 3 levels by default, 4 at most. A team with no characters refuses to run instead of falling back to a plain model reply."
        : "层级上限：默认 3 层，最多 4 层。团队里没有角色卡时直接报错，不会退回纯模型回复。",
      style: "bodySmall",
      color: c.onSurfaceVariant,
    }),
  ]);
}