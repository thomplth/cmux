# cmux Personal Fork Customizations

Product definition for all customizations on `thomplth/cmux` relative to `manaflow-ai/cmux`.
Use this as a reference when pulling from upstream to verify nothing is broken or overwritten.

## 1. Minimal Mode as Default

**Behavior:** New installs default to "minimal" workspace presentation mode — traffic light controls hidden, cleaner sidebar.

| Item | Detail |
|------|--------|
| Setting key | `workspacePresentationMode` |
| Default | `.minimal` (upstream: `.standard`) |
| Files | `App/WorkspaceRuntimeSettings.swift` (defaultMode), `WindowDecorationsController.swift` (hide traffic lights), `AppDelegate.swift` (v1 migration) |

## 2. Sidebar Background Matches Terminal

**Behavior:** Sidebar background color matches the terminal background instead of system chrome. Enabled by default.

| Item | Detail |
|------|--------|
| Setting key | `sidebarMatchTerminalBackground` |
| Default | `true` (upstream: `false`) |
| Files | `cmuxApp.swift` (debug view + reset), `AppDelegate.swift` (v1 migration) |

## 3. Top Scrim Disabled by Default

**Behavior:** The blur overlay at the sidebar top (behind traffic light area) is disabled by default. Users can re-enable via Settings > Sidebar > Top Scrim.

| Item | Detail |
|------|--------|
| Setting key | `sidebarTopScrimEnabled` |
| Default | `false` (upstream: N/A, feature added by fork) |
| Files | `ContentView.swift` (@AppStorage), `cmuxApp.swift` (settings toggle), `AppDelegate.swift` (v1 migration) |

**Important:** The sidebar should have NO top padding/margin and NO grey overlay when this is disabled. The workspace list should start flush from the top.

## 4. Claude Orange Selection Color

**Behavior:** Default workspace selection highlight color is Claude orange `#D87C5E` (`rgba(216, 124, 94, 1)`) instead of the upstream blue accent.

| Item | Detail |
|------|--------|
| Setting key | `sidebarSelectionColorHex` |
| Default | `#D87C5E` (upstream: system accent / blue) |
| Files | `AppDelegate.swift` (v2 migration) |

## 5. Pane Cycling (Focus Previous / Focus Next)

**Behavior:** Cmd+[ cycles to the previous pane in reading order, Cmd+] cycles to the next. Pure `allPaneIds` traversal — visits every pane in a depth-first tree order, wrapping at boundaries.

| Item | Detail |
|------|--------|
| Shortcuts | Cmd+[ (previous), Cmd+] (next) |
| Algorithm | Pure `allPaneIds` cycling, no spatial navigation fallback |
| Files | `TabManager.swift` (movePaneFocusPrevious/Next), `KeyboardShortcutSettings.swift`, `AppDelegate.swift` |

**Note:** This reassigned browser back/forward from Cmd+[/] to Cmd+Arrow Left/Right.

## 6. Workspace Pinning

**Behavior:** Cmd+Option+O toggles pin on the current workspace. Pinned workspaces:
- Stay at the top of the sidebar, separated from unpinned by a horizontal line
- Show a close confirmation dialog (including for running processes)
- Are excluded from "Reorder on Notification"

Unpinned workspaces close immediately without confirmation, even with running processes.

| Item | Detail |
|------|--------|
| Shortcut | Cmd+Option+O |
| Separator color | Light: `rgb(247,247,247)`, Dark: `rgb(45,46,45)` |
| Files | `KeyboardShortcutSettings.swift`, `TabManager.swift` (togglePinCurrentWorkspace, closeWorkspaceWithConfirmation), `ContentView.swift` (separator + lastPinnedIndex), `AppDelegate.swift` (shortcut handler) |

**Note:** The pin.fill icon next to pinned workspace titles was intentionally removed.

## 7. Two-Row Sidebar Title + Activity Detection

**Behavior:** Sidebar workspace rows show two text rows:
- **Row 1:** Workspace title (custom or default "Terminal N")
- **Row 2:** Auto-detected activity from panes (prioritizes Claude/Codex sessions)

| Item | Detail |
|------|--------|
| Activity color (inactive) | `#D77757` (`rgb(215, 119, 87)`) — warm orange-brown |
| Activity color (selected) | `activePrimaryTextColor` (white when inverted) |
| Activity font | system 12.5pt regular (matches title size, not bold) |
| Files | `Workspace.swift` (prioritizedAutoTitle, defaultTitle), `ContentView.swift` (rendering), `SessionPersistence.swift` (defaultTitle persistence) |

## 8. Auto-Update Disabled

**Behavior:** Sparkle updater does not start. "Check for Updates" removed from app menu, menu bar extra, command palette, and help menu. Info.plist Sparkle keys removed.

| Item | Detail |
|------|--------|
| Files | `AppDelegate.swift` (startUpdaterIfNeeded commented out), `cmuxApp.swift` (menu items removed), `ContentView.swift` (palette + help menu), `MenuBarExtraController.swift`, `Info.plist` |

## 9. Build Script: crash-report-subdir Removed

**Behavior:** `-Dcrash-report-subdir` flag removed from GhosttyKit and CLI helper build scripts because the ghostty fork doesn't support it.

| Item | Detail |
|------|--------|
| Files | `scripts/ensure-ghosttykit.sh`, `scripts/build-ghostty-cli-helper.sh` |

## 10. Sidebar Bottom Scrim and Help Button Hidden

**Behavior:** The grey gradient overlay at the bottom of the sidebar and the help (?) button in the bottom-left corner are hidden in Release builds. They remain visible in Debug builds.

| Item | Detail |
|------|--------|
| Files | `ContentView.swift` (bottom scrim overlay and `SidebarFooter` gated with `#if DEBUG`) |

## 11. Shortcut Hints Disabled

**Behavior:** The keyboard shortcut hints (⌘1/2/3, ⌃1/2/3) that appear when holding Command or Control keys are disabled by default.

| Item | Detail |
|------|--------|
| Setting | `defaultShowHintsOnCommandHold = false`, `defaultShowHintsOnControlHold = false` |
| Files | `ContentView.swift` (`ShortcutHintDebugSettings`) |

## 12. Defaults Migration

One-time migrations applied on first launch:

| Version | Key | What it sets |
|---------|-----|-------------|
| v1 | `defaultsMigrationApplied_v1` | `sidebarMatchTerminalBackground=true`, `sidebarTopScrimEnabled=false`, `workspacePresentationMode=minimal` |
| v2 | `defaultsMigrationApplied_v2` | `sidebarSelectionColorHex=#D87C5E` (only if not already set) |

---

## Upstream Pull Checklist

When pulling from `manaflow-ai/cmux`, verify:

- [ ] `WorkspaceRuntimeSettings.defaultMode` is still `.minimal`
- [ ] `sidebarMatchTerminalBackground` default is still `true` in debug view and reset
- [ ] Pane cycling uses pure `allPaneIds` (no spatial fallback)
- [ ] Browser back/forward shortcuts are still Cmd+Arrow (not Cmd+bracket)
- [ ] `pinWorkspace` action exists in KeyboardShortcutSettings
- [ ] Sidebar pinned separator renders with correct colors
- [ ] `closeWorkspaceWithConfirmation` skips confirmation for unpinned
- [ ] No "Check for Updates" in any menu
- [ ] `startUpdaterIfNeeded()` is still commented out
- [ ] Sparkle keys not in Info.plist
- [ ] `-Dcrash-report-subdir` not in build scripts
- [ ] `prioritizedAutoTitle` and activity row rendering intact
- [ ] Defaults migrations (v1, v2) intact
- [ ] No top padding/scrim overlay when `sidebarTopScrimEnabled=false`
- [ ] Bottom scrim and `SidebarFooter` still gated with `#if DEBUG`
- [ ] `defaultShowHintsOnCommandHold` and `defaultShowHintsOnControlHold` are still `false`
