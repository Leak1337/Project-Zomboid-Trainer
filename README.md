![Project Zomboid Trainer for Build 42.23](docs/header.svg)

<div align="center">

[![Download v1.4.1 for Windows as a ZIP](https://img.shields.io/badge/Download_v1.4.1-Windows_ZIP-7ce7c9?style=for-the-badge&labelColor=142d30)](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.1/ProjectZomboidTrainer-1.4.1.zip)

[**Download ZIP**](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.1/ProjectZomboidTrainer-1.4.1.zip) · [SHA-256](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.1/ProjectZomboidTrainer-1.4.1.zip.sha256) · [Release notes](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/tag/v1.4.1) · [Changelog](CHANGELOG.md) | [Nexus Mods](https://www.nexusmods.com/projectzomboid/mods/547)

[Quick start](#quick-start) · [Shortcuts](#keyboard-shortcuts) · [Tools](#choose-a-tool) · [Private LAN](#private-lan) · [License](#license-and-attribution)

</div>

**Version 1.4.1 for Windows · Project Zomboid Build 42.23.0**

Press **F6** in a loaded world to spawn items, edit skills and traits, treat injuries or return to a saved location. Pin frequent actions and save up to three panel layouts. Use **Left Ctrl + F9** to go straight to the item spawner.

## Quick start

1. Close the game and back up your save. Download the release ZIP above and extract it.
2. Open File Explorer, paste `%USERPROFILE%\Zomboid\mods` into the address bar and press Enter. Create the mods folder if needed.
3. Copy the single **ProjectZomboidTrainer** folder there. If updating, replace the previous folder. Check that `%USERPROFILE%\Zomboid\mods\ProjectZomboidTrainer\42\mod.info` exists.
4. Start the game normally and enable **Project Zomboid Trainer** in **Mods**. For an existing save, check **Load → More → Choose Mods**.
5. Load your world and press **F6**. Click **OFF** to switch on an effect. **Pin** adds it to Favorites.

No installer, debug mode, extra Java component or game folder edits are required. If you used the old launcher, start the game directly and remove any old `-debug` launch option.

## What works in normal single-player

**Hit Guard + Heal** blocks supported hits and restores injuries on player updates. Confirm a second time to heal current wounds. **It cannot prevent instant death.** Clear Zombie Targets makes zombies drop you as a target on update. They can notice you again and attacks already in progress may land.

The four power tabs offer 20 local controls on the tested build. Their labels describe their actual effects. The game still enforces some limits. High Carry Capacity raises character capacity to 1,000 while container limits remain. Refill Equipped Gun needs a compatible firearm and a magazine where applicable. Reduced Collision does not guarantee passage through every obstacle. Fade Out hides the character model and does not guarantee stealth.

All Recipes, Animal Details, See All and Hear All remain visible as **Not supported** in normal single-player. The Recipe Browser remains available. See the table below for other tools.

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| <kbd>F6</kbd> | Toggle the panel. Choose F6, F7, F8 or F9 in Settings. |
| <kbd>Left Ctrl</kbd> + <kbd>F6</kbd> | Toggle the panel regardless of your configured key. |
| <kbd>Left Ctrl</kbd> + <kbd>F7</kbd> | Jump to Favorites. |
| <kbd>Left Ctrl</kbd> + <kbd>F8</kbd> | Review active powers. |
| <kbd>Left Ctrl</kbd> + <kbd>F9</kbd> | Toggle the item spawner in single-player. |

Drag the header to move the panel. Search across categories or choose a tab to clear the search. Use **‹** and **›** below the results to change pages. Hover over buttons for context.

## Choose a tool

Open **Editors → Recipe Browser** to search the game's recipe overview by name or ID. The trainer opens the overview directly to avoid an icon tab crash in Build 42.22.2.

| Tab | What you can do | Availability |
| --- | --- | --- |
| **Player** | Hit Guard + Heal, Fade Out, Clear Zombie Targets, Unlimited Endurance, High Carry Capacity and Health Tools. | Solo |
| **Actions** | Reduced Collision, Arrow Step, Fast Timed Actions, Mechanics Tools and Refill Equipped Gun. | Solo |
| **World** | Building, furniture, farming, fast fishing and animal tools. | Solo |
| **Tools** | Daylight, Brush Tool Menu, Loot Inspector and Loot Log. | Solo |
| **Needs** | Reset six needs once, individually or together. | Solo |
| **Survival** | Maintain character values, change movement speed and adjust body weight. | Solo |
| **Health** | Heal the whole character or one body part, treat specific conditions and enable Auto Heal. | Solo |
| **Skills** | Edit individual skills, apply presets, maximize all skills or multiply earned XP. | Solo |
| **Traits** | Add or remove traits with conflict checks. | Solo |
| **Editors** | Open the custom item spawner or the game's vehicle, character, climate, horde and recipe windows. | Solo |
| **Travel** | Save three locations and return to the last departure point. | Solo |
| **Favorites** | Pin any entry. Its original permissions still apply. | Both |
| **Active** | Review and disable available powers and ongoing survival controls. | Both |
| **Settings** | Adjust the panel key, size and opacity. Save or load a profile. | Both |

> [!IMPORTANT]
> Closing the panel leaves active effects running. **Disable Active Powers** asks for confirmation and includes available powers enabled outside the trainer. It cannot undo edits to items, character weight or the world. Try changes on a test save first.

### Item spawner

Open **Editors → Item Spawner** or press **Left Ctrl + F9**. The first open indexes visible items from the game and enabled mods in batches. The index is reused until you return to the main menu.

1. **Find** · Search by display name, full ID, category or module. Try `apple`, `Base.Apple` or `apple food`. All words must match. Exact names and IDs come first, followed by prefix matches. Recent keeps its chronological order.
2. **Narrow** · Combine the category and module dropdowns. A module is an item namespace. Mods can also add items to `Base`. **Reset** clears the filters.
3. **Inspect** · Check the icon, full ID and estimated weight. The load preview compares your current inventory plus the batch with your carry limit. Amber indicates a likely overload. Containers and variable items may differ from their base weight. Use the arrow keys in the search field to move between rows and pages.
4. **Add** · Choose 1, 5, 10 or 25, use **− / +**, or type a whole number from 1 to 100. Above ten, confirm within 4.5 seconds. The counter reports how many items the inventory accepted. A failed batch stops at the first rejection.

**Favorites** and the **24 most recent distinct items** are stored per character. The amber mark beside a row indicates a favorite. Filters apply to both lists. Switching items or changing quantity cancels a pending confirmation.

**Back** returns to the trainer. **Esc** dismisses an open dropdown, cancels a pending batch or closes the window. Spawning targets the first local character. Added items may exceed carry capacity.

### Skills and traits

Select the level beside a skill to open its editor. **Raise Level** and **Lower Level** move to the start of the target level. **XP Step** cycles through 10, 50, 100, 500 and 1,000 XP. Confirm changes with a second click. **Back** returns to the previous search results.

| Preset | Raises these skills to at least level 5 |
| --- | --- |
| Technician | Mechanics and Electrical |
| Homesteader | Farming and Cooking |
| Outdoors | Fishing and Trapping |

Presets preserve higher levels. **Max All Skills** targets level 10 for all listed skills. **XP Multiplier** cycles through 2×, 3×, 5×, 10× and off for positive XP events. Manual changes through this editor skip the bonus. Disable it in **Active** or return to the main menu.

**Traits** lists game definitions with their in-game labels. Hover over the action for a description. Remove conflicting traits first. Changes to skills and traits can persist in the save. Use a test character before editing an established one.

### Health manager

The first page contains seven actions. Click twice within 4.5 seconds to apply a treatment or enable **Auto Heal**.

| Action | Effect |
| --- | --- |
| Full Heal | Runs the game's full body restoration once. |
| Auto Heal | Checks for injury or health loss once per second and runs full restoration when needed. Disable it in Health or Active. |
| Stop Bleeding · Clear Pain | Clears current bleeding or pain. Untreated wounds can cause symptoms to return. |
| Clear Zombie Infection | Resets the infection flags, timers and fever. Keeps local wound infections separate. |
| Clear Wound Infections | Clears local wound infection levels without treating the zombie virus. |
| Clear Illness | Resets cold, sickness, food sickness and poison. |

Pages 2–4 list all 17 body parts. The percentage is the part's current health. Confirming restores the selected part. Auto Heal starts off and stops on death or return to the main menu. It can act while the panel is closed and cannot prevent instant death.

### Survival controls

- **Page 1** · Keep hunger, thirst, fatigue, panic, unhappiness, boredom and stress at their defaults. The trainer checks these values every quarter second while the player updates.
- **Page 2** · Maintain normal temperature, cycle the movement modifier through **1.25× → 1.5× → 2× → original**, or change weight in **1 kg** steps within the game's 30–130 kg range.
- **Player** · Unlimited Endurance and High Carry Capacity apply during player updates. The movement modifier is separate from Arrow Step. Terrain and other game systems can still affect actual speed.

### What gets saved?

| Data | Lifetime |
| --- | --- |
| Settings, pins and profiles A–C | Per character in solo play. Multiplayer keeps them in the current Lua session. |
| Travel slots and previous position | Per solo character. Travel on foot. Confirm trips and slot replacements within 4.5 seconds. |
| Survival locks and movement override | Temporary. Closing the panel keeps them running. Death or returning to the main menu clears them. |

Profiles store the panel key, size, opacity and pins. Loading or resetting a layout leaves powers and travel coordinates alone. Check that a saved destination is still safe before traveling.

## Private LAN

Install the same version on the host and clients. Add `ProjectZomboidTrainer` to the server's Mods list and restart the server. Grant each player only the capabilities they need. For example, `ToggleGodModHimself` permits personal God Mode.

On Builds 42.22.2 and 42.23.0, **Zombies Ignore You** needs both `ManipulateZombie` for the admin menu and `UseZombieDontAttackCheat` for the character. If either permission is missing, the trainer shows **Locked**. If a power changes between drawing the switch and clicking it, the trainer skips the click. Check the refreshed switch before trying again. Local Lua effects are disabled in multiplayer. Only server-authorized powers are available.

The trainer targets the first local player. It checks the current role again when an action is clicked. The same permissions apply in search, Favorites and Active.

<details>
<summary><strong>Troubleshooting</strong></summary>

| Symptom | What to check |
| --- | --- |
| Panel will not open | Load a live character, check the save's mod list and try Left Ctrl + F6. |
| Locked | Ask the host to review the matching role capability. |
| ON (locked) | God Mode, Invisibility or No Clip is active on your character. Your role lacks permission or the server keeps the effect active while your local switch is off. |
| Solo only | This action is disabled in multiplayer. |
| Unavailable | Look for `[PZT]` in `Zomboid\console.txt`. Failed lookups retry after five seconds. |
| Invalid location | Save a fresh position and confirm replacement of the affected slot. |
| Editor window opens instead of the trainer | Native editors take focus. Use your panel key to reopen the trainer. |

</details>

<details>
<summary><strong>Development and verification</strong></summary>

The client [panel](ProjectZomboidTrainer/42/media/lua/client/PZTPanel.lua) reads the [catalog](ProjectZomboidTrainer/42/media/lua/client/PZT/Catalog.lua). [Actions](ProjectZomboidTrainer/42/media/lua/client/PZT/Actions.lua) resolves permissions. [Settings](ProjectZomboidTrainer/42/media/lua/client/PZT/Settings.lua) manages profiles and [Survival](ProjectZomboidTrainer/42/media/lua/client/PZT/Survival.lua) handles temporary player effects.

Run from the repository root with Lua 5.1 or LuaJIT and Python 3.

```sh
lua tests/panel.lua
lua tests/panel.lua "D:/Games/Project.Zomboid.v42.23.0/ProjectZomboid"
python tools/package_mod.py
```

The optional installation path checks 24 power definitions against the local game. The headless tests use a simulated inventory and 5,003 searchable items, plus duplicate, hidden, obsolete and malformed definitions. They also cover the player, skills, traits, body parts, UI and permissions.

Version 1.4.1 was tested in a separate Windows 42.23.0 sandbox world with debug mode off. The test exercised the local switches, item spawning, skill and trait edits, healing, movement speed and saving a travel location. The damage test used the game’s zombie damage routine and player updates. The test character survived 50 attacks with Hit Guard + Heal enabled. With protection off the first attack caused damage. Directly setting health to zero killed the character even with protection enabled.

The Lua tests exercise simulated panel input, item filtering, body parts, settings, travel and role checks. Supply an optional second argument to the panel test for a local roles file. The tests do not establish that every context menu works in every situation or verify live LAN gameplay.

</details>

## License and attribution

Original project code is licensed under [GPL-3.0-only](LICENSE) with the
[attribution term in NOTICE](NOTICE) under GPLv3 section 7(b).
You may use, modify and share the trainer, including commercially.
Private use and private modifications do not require publication.

When sharing covered code, including copyrightable excerpts, keep the
[original repository URL](https://github.com/Leak1337/Project-Zomboid-Trainer)
in the accompanying license or notices. Distribute covered derivative works
under the GPL and meet its corresponding source requirements.
Keep LICENSE and NOTICE with the mod when packaging it.

This license covers the trainer. Project Zomboid and its game files remain
the property of their respective rights holders.
