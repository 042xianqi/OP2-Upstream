// ToolPkg is a type-only import: the host injects the real global at runtime, so
// bundling must not try to resolve the declaration file.
import type { ToolPkg as ToolPkgNamespace } from "../../../../types/toolpkg";
import home from "./ui/home.ui.js";

/** Uses the host-provided ToolPkg global while keeping the declared types. */
declare const ToolPkg: typeof ToolPkgNamespace;

export const HOME_ROUTE = "toolpkg:com.operit.group_teams:ui:home";

/**
 * Registers the nested team surface as one independently disableable plugin.
 *
 * Kept separate from `com.operit.character_cards` on purpose: the character plugin
 * owns the official single-role and flat-group behaviour, and a fork-local team
 * layer must be removable without touching it.
 */
export function registerToolPkg(): boolean {
  ToolPkg.registerUiRoute({
    id: "home",
    route: HOME_ROUTE,
    runtime: "compose_dsl",
    screen: home,
    title: { zh: "群组团队", en: "Group teams" },
  });
  ToolPkg.registerNavigationEntry({
    id: "group_teams_home",
    route: HOME_ROUTE,
    surface: "workspace_home",
    title: { zh: "群组团队", en: "Group teams" },
    icon: "account_tree_rounded",
    order: 120,
  });
  return true;
}