# Changelog

## 1.4.1 · 2026-12-23

- Ship a single ProjectZomboidTrainer folder for Windows Build 42.23.0.
- Add local Lua controls for normal single-player sessions.
- Restore temporary effects on death, exit or Disable Active Powers. Keep multiplayer permission checks.

## 1.4.0 · 2026-12-23

- Round saved locations down to the displayed tile before teleporting, including basement levels.
- Check normal solo protection, recovery for all 17 body parts, inventory batches, skills and travel with native game objects.
- Verified Build 42.23.0 zombie damage processing and two simultaneous headless clients with file validation enabled. The test driver handles the earlier validation step outside the shipped mod.
- Use the character bindings for all 24 solo debug powers when the admin panel is unavailable. Keep multiplayer actions behind the original game callbacks and role checks.
- Restore the menu indicator after a rejected or failed power change.
- Replace recursive sorting with iterative merging to prevent Kahlua stack overflows in ordered item catalogs, filters and character lists.
- Include both animation scan directories under each mod root to avoid startup errors on Build 42.23.0.
- Read local God Mode, Invisibility and No Clip switches using Build 42.23.0 cheat flags. Keep the 42.22 getter fallback.
- Show server-only effects as read-only and exclude them from Disable Active Powers. Report multiplayer changes as sent requests.

## 1.3.0 · 2026-12-16

- Ask again if a travel destination or the set of active powers changes during confirmation.
- Ignore item quantities that have not yet appeared in the preview and clicks from closed windows.
- Keep the first player's windows open when a second local character dies and reload skill and trait lists between worlds.
- Disable weight controls outside the supported range to avoid unintended weight changes.
- Reject missing or unreferenced trainer modules before writing a release archive.
- Show active God Mode, Invisibility and No Clip as read-only when the server role cannot change them.
- Ignore stale multiplayer power clicks after a state or permission change.
- Require both server capabilities for Zombies Ignore You and recheck them before changing the player.
- Added headless role tests using the game's Lua callbacks and checks for long-running solo effects.
- Fixed the recipe browser crash on Build 42.22.2 and added literal search by name or ID.
- Ignore stale buttons after search or page changes and close the trainer when leaving a world.
- Verify XP changes and travel destinations before reporting success. Preserve the return location on failed or same-tile trips.
- Added Rapid Heal and Clear Zombie Targets for normal single-player sessions. The native powers remain available in debug mode.
- Added a Windows launcher for single-player debug powers and a startup hint for normal sessions.
- Bind 14 single-player powers directly to the character, including God Mode and Zombies Ignore You, even if the admin panel is missing.
- Check the resulting player state after switching powers and report rejected changes.
- Added a projected carry load, overload warning and unlimited carry indicator.
- Prioritize exact names and prefixes, and narrow the previous matches as the query grows.
- Replaced the native item viewer shortcut with a searchable single-player item spawner. Press Left Ctrl + F9 to toggle it.
- Added category and module filters, icons, weight previews, per-character favorites and a history of 24 distinct items.
- Added keyboard navigation, quantity controls, confirmation above ten items and partial inventory feedback.
- Covered large simulated catalogs, invalid definitions, stale selections, interrupted batches and multiplayer restrictions.

- Added searchable single-player skill and trait editors with confirmation and conflict checks.
- Added three minimum-level presets, a max-all action and an XP multiplier for positive rewards.
- Added regression tests for recursive XP events, per-skill limits and multiplayer restrictions.

## 1.1.1 · 2026-12-14

- Added full restoration, optional Auto Heal and separate treatments for bleeding, pain, zombie infection, local infections and illness.
- Added individual recovery for 17 body parts with current health percentages and confirmation.
- Integrated Auto Heal into Active and covered multiplayer restrictions in headless tests.

## 1.1.0 · 2026-12-14

- Added eight single-player survival locks, movement presets and one-kilogram weight adjustments.
- Integrated temporary effects into Active and restored the original movement modifier when disabled.
- Updated the installation guide, shortcut reference and multiplayer permission notes.
- Verified headless behavior with a simulated player and checked the 24 game power definitions against Build 42.22.2.

## 1.0.5 · 2026-12-14

- Added the Active view, confirmed bulk deactivation and shortcuts to Favorites and Active.

## 1.0.4 · 2026-12-14

- Save and restore hotkey, layout, opacity and pins in three slots. Confirm replacements and resets.

## 1.0.3 · 2026-12-14

- Added F6–F9 selection, a Left Ctrl + F6 recovery shortcut, four layout sizes and background opacity.

## 1.0.2 · 2026-12-14

- Added category glyphs, contextual tooltips and a short tab transition.
- Size the panel from the available screen height and measured labels.

## 1.0.1 · 2026-12-14

- Recover incomplete preferences while keeping valid pins and travel slots.
- Reject malformed destinations and cancel pending trips when travel becomes unavailable.
- Disable incompatible powers and incomplete needs resets. Isolate lookup errors, limit repeated logging and retry failed lookups after five seconds.
- Add headless regression tests for missing APIs, damaged data and travel interruptions.

## 1.0.0 · 2026-12-14

First versioned release for Project Zomboid Build 42.22.

- Added cross-category search, pagination, favorites and a movable F6 panel.
- Added per-character travel slots, return travel and confirmation for overwrites and trips.
- Added a one-click reset for all six needs and shortcuts to six native game editors.
- Kept 24 game powers behind their individual multiplayer role checks.
- Included the license and original project attribution inside the mod package.

The panel targets the first local character. Needs, editors and travel are single-player features. Native editor controls and availability depend on the game build.
