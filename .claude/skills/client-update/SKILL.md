---
name: client-update
description: Handle a new WoW Forever client build for AltStableSync - check the newest API dump in C:\Projects\WoW\References\Forever\api against what this addon calls, and at an Interface bump re-verify the measured behaviour that sync depends on and record it. Use when the owner says there is a new build/API bump, "apidump done" or "new api build".
version: 1.0.0
allowed-tools: [Bash, Read, Edit, Write, Grep, Glob]
---

# A new Forever client build

The dump, its conversion and the diff are shared by every project: run the `forever-api-dump`
skill (`C:\Projects\WoW\.claude\skills\forever-api-dump\SKILL.md`) first. This skill covers what
is specific to AltStableSync.

**Which of the two is it?** `GetBuildInfo()`'s 4th value, the Interface, decides (the root
`CLAUDE.md`, "Forever API reference and new client builds"):
- **The same Interface:** the build is a diff. Do step 3 only. No hit: nothing to do here, no PR. A
  hit: an issue to verify that name, and `tests/kit.pin`'s `build=` moves only if verifying it needs
  the build's kit data.
- **A new Interface:** steps 3 to 5, even when the diff is empty.

The addon itself records and announces no build (#124).

## Who does what

| Step | Who | What |
|---|---|---|
| 1-2. Dump, convert, diff | owner + you | the shared `forever-api-dump` skill |
| 3. Sync-surface check | you | grep this repo for every changed name (below) |
| 4. Behaviour (Interface bump) | **owner** pastes `/run` lines; you judge them | the probe lines recorded with each `## Build` section of `docs/forever-api-notes.md` (from #2 on) |
| 5. Interface PR | you | edits, tests, branch, PR (commit/push only when asked; never merge without approval) |

If no dump exists for the new build, say so and stop.

## 3. Sync-surface check

The diff's documented sections are the client. For every changed or removed function, event or
enum, grep `*.lua`, `tests/wow_stubs.lua` and `docs/forever-api-notes.md`. The surface this addon
lives on — any change here is a **finding, not a note**:

- action bars: `GetActionInfo`, `PickupAction`, `PlaceAction`, `GetCursorInfo`, `ClearCursor`, `C_ActionBar.*`
- spells/items: `C_Spell.*`, `C_SpellBook.*`, `FindBaseSpellByID`, `C_Item.PickupItem`
- macros: `GetMacroInfo`, `CreateMacro`, `EditMacro`, `GetNumMacros`, `PickupMacro`, `Constants.MacroConsts`
- bindings: `GetBinding`, `SetBinding`, `SaveBindings`, `LoadBindings`, `GetCurrentBindingSet`, `Enum.BindingSet`, `C_KeyBindings.*`
- `C_EditMode.*`, `C_CVar.*`, `C_EncodingUtil.*`, `C_SpecializationInfo.*`
- events: `ACTIONBAR_SLOT_CHANGED`, `SPELLS_CHANGED`, `UPDATE_MACROS`, `UPDATE_BINDINGS`, `PLAYER_REGEN_*`

## 4. Behaviour

The dump proves shape, not behaviour. The `/run` lines recorded with the `## Build` sections of
`docs/forever-api-notes.md` are re-run by the owner; compare against the recorded values. Chat
lines are capped at 255 characters — anything longer belongs in a probe slash command, not chat.
"It persisted" needs a **full client exit**, never a `/reload`.

## 5. The Interface PR

Branch `interface-<interface>` from `main`:

1. `## Interface:` in `AltStableSync.toc`, `Plugins/Link/AltStableSyncLink.toc` and the probe's TOC.
2. `tests/kit.pin` (`build=`, and a kit commit that has its data), and `tests/wow_stubs.lua`:
   `WoW.build` in `WoW.reset()` and the Interface `GetBuildInfo()` returns (the tests override
   `WoW.build`, so never hard-code the build there).
3. `docs/forever-api-notes.md` — a `## Build <version>.<build>` section: the diff summary, the
   behaviour lines as pasted, the verdict.

Then `luac -p` on touched files, `pwsh tests/run.ps1` green, `pwsh Tools/deploy.ps1`. Open the PR
only when the owner asks, and **never merge without the owner's approval**.
