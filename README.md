![Project Zomboid Trainer for Build 42.23](docs/header.svg)

<div align="center">

[![Download v1.4.0 for Windows as a ZIP](https://img.shields.io/badge/Download_v1.4.0-Windows_ZIP-7ce7c9?style=for-the-badge&labelColor=142d30)](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.0/ProjectZomboidTrainer-1.4.0.zip)

[**Download ZIP**](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.0/ProjectZomboidTrainer-1.4.0.zip) · [SHA-256](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.0/ProjectZomboidTrainer-1.4.0.zip.sha256) · [Release notes](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/tag/v1.4.0) · [Changelog](CHANGELOG.md)

[Quick start](#quick-start) · [Shortcuts](#keyboard-shortcuts) · [Tools](#choose-a-tool) · [Private LAN](#private-lan) · [License](#license-and-attribution)

</div>

> [!IMPORTANT]
> **v1.4.0 supports [Project Zomboid Stable 42.23](https://projectzomboid.com/blog/news/2026/12/build-42-23-released/).** Tested headlessly on **42.23.0**. See **Development and verification** below for test coverage.

Press <kbd>F6</kbd> to search for items, treat injuries, edit skills or return to a saved location. Pin your favorite actions and switch between three layouts.

| What you want to do | How to start |
| --- | --- |
| Spawn items in single-player | Press <kbd>Left Ctrl</kbd> + <kbd>F9</kbd> in a loaded world. |
| Use God Mode or Zombies Ignore You | Launch with `Start Trainer.cmd` and open **Player** with <kbd>F6</kbd>. |
| Play on a private server | Launch normally. The host controls which powers you can use. |

## What's new in 1.4.0

- **Single-player** · All 24 debug powers work without opening the admin panel. If the game rejects a change, the switch returns to its previous state.
- **Item spawner** · Large, pre-sorted catalogs and filtered lists no longer overflow the Lua stack during sorting.
- **Travel** · Saved destinations use the tile shown in the panel, including basement levels.
- **Private LAN** · Server-controlled powers appear as read-only and stay out of **Disable Active Powers**.

## Quick start

1. Close the game and extract the trainer ZIP. Copy the entire `ProjectZomboidTrainer` folder into `%USERPROFILE%\Zomboid\mods\`.
2. For single-player powers, place `Start Trainer.cmd` beside `ProjectZomboid64.exe` and launch it, or add `-debug` to your launch options. This enables the game's debug tools for that session.
3. Enable **Project Zomboid Trainer** in the game's **Mods** menu. For an existing save, also check **Load → More → Choose Mods**.
4. Load a test world and press <kbd>F6</kbd>. Check for **Debug powers ready**, then click **OFF** beside **God Mode** to turn it on. **Pin** only adds a favorite.

**Starting normally in single-player?** Open **Player** for two alternatives. **Rapid Heal** restores current injuries after confirmation and checks for damage on player updates. It cannot prevent instant death. **Clear Zombie Targets** drops your character from a zombie's target on zombie updates. Zombies can still notice you and attacks in progress may land. Both effects stop on death or return to the menu.

**Debug only** means that switch needs a full restart with `-debug`. Debug sessions show **God Mode** and **Zombies Ignore You** in place of the two alternatives. The item spawner works in either mode. Multiplayer still requires server permissions.

<details>
<summary><strong>Check your folder layout or update an existing copy</strong></summary>

```text
Zomboid/mods/ProjectZomboidTrainer/
├── 42/
│   ├── mod.info
│   └── media/lua/client/
├── common/
├── LICENSE
└── NOTICE
```

Avoid an extra nested folder. If installing from a source archive, use the inner mod directory. When updating, keep a backup of local edits and replace the old mod folder while the game is closed. The SHA-256 file beside each release ZIP lets you verify the download.

</details>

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
| **Player** | Toggle God Mode, invisibility, zombie protection, unlimited endurance, unlimited carry weight and health tools. | Solo · Server role |
| **Actions** | Toggle no clip, fast movement, instant actions, recipes, vehicle mechanics and unlimited ammo. | Solo · Server role |
| **World** | Enable building, furniture, farming, fishing and animal tools. | Solo · Server role |
| **Tools** | Adjust daylight, vision and hearing or enable the brush and loot tools. | Solo · Server role |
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
- **Player** · Unlimited Endurance and Unlimited Carry Weight use the game's existing switches. The movement modifier is separate from Fast Movement. Terrain and other game systems can still affect actual speed.

### What gets saved?

| Data | Lifetime |
| --- | --- |
| Settings, pins and profiles A–C | Per character in solo play. Multiplayer keeps them in the current Lua session. |
| Travel slots and previous position | Per solo character. Travel on foot. Confirm trips and slot replacements within 4.5 seconds. |
| Survival locks and movement override | Temporary. Closing the panel keeps them running. Death or returning to the main menu clears them. |

Profiles store the panel key, size, opacity and pins. Loading or resetting a layout leaves powers and travel coordinates alone. Check that a saved destination is still safe before traveling.

## Private LAN

Install the same version on the host and clients. Add `ProjectZomboidTrainer` to the server's Mods list and restart the server. Grant each player only the capabilities they need. For example, `ToggleGodModHimself` permits personal God Mode.

On Builds 42.22.2 and 42.23.0, **Zombies Ignore You** needs both `ManipulateZombie` for the admin menu and `UseZombieDontAttackCheat` for the character. If either permission is missing, the trainer shows **Locked**. If a power changes between drawing the switch and clicking it, the trainer skips the click. Check the refreshed switch before trying again. Start multiplayer normally. The single-player debug launcher does not grant server permissions.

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

Build 42.23.0 checks run the installed admin menu callbacks in Kahlua with simulated players and seven roles exported from a fresh local server.

A separate headless server fixture ran the trainer logic with a simulated solo context and real game objects. It indexed 4,895 visible items from 5,093 definitions, added three apples to a test character, applied the technician preset and exercised health and survival controls. An admin test character toggled and restored all 24 powers. Two separate player objects retained independent God Mode, Invisibility and No Clip states with simulated network calls. Sorting tests cover 6,001 ordered and reverse-ordered values plus a 5,003-item catalog.

On 42.23.0, an isolated admin character took 250 direct hits from the game's zombie damage routine with God Mode enabled. Each health update cleared the injuries and restored health to 100. With God Mode off, the first hit left an injury and health fell to 99.1. This test exercises damage processing without running a graphical client or zombie pursuit AI.

Two built-in headless clients joined a local 42.23.0 server with checksum validation enabled. The test driver requested the game's file check during loading, before player registration. Both clients tracked each other's movement and received four `ExtraInfo` notifications. All 80 server samples matched the expected God Mode states. The simulator sent an early movement update before each player had an ID. The server ignored those updates. This loopback test does not verify the trainer UI or traffic between physical machines.

### Earlier tests on 42.22.2

Automated single-player scenarios on Build 42.22.2 exercised the trainer at character creation. All 24 debug powers switched on and off. The item browser indexed 4,894 entries and added three apples to the inventory. The recipe browser loaded 965 entries. Counts vary with game version and enabled mods.

In a running single-player world, a zombie entered its attack state 17 times over 950 ticks. With God Mode active and zombie protection and invisibility off, health stayed at 100. The character took damage 28 ticks after God Mode was switched off. Separate normal-mode checks restored a damaged hand and cleared a zombie's target.

The local server accepted connections for an admin and a regular user. The headless tests simulate player and network calls using the game's Lua callbacks. To check a role export, pass a second argument to `tests/panel.lua` with the path to a text file containing one role name and its space-separated capability names per line, including `user` and `admin`.

A separate loopback test connected two built-in headless clients to a local 42.22.2 server. Both tracked each other's movement and received an `ExtraInfo` packet for each of four server-issued God Mode changes. The server applied each change to the intended player. These clients do not run the trainer UI. Packet receipt alone cannot confirm the displayed state, trainer-initiated changes or behavior across separate LAN machines.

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
