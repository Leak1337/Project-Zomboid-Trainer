# Project Zomboid Trainer

![Project Zomboid Trainer for Build 42.23](docs/header.svg)

<div align="center">

[![Download v1.4.1 for Windows as a ZIP](https://img.shields.io/badge/Download_v1.4.1-Windows_ZIP-7ce7c9?style=for-the-badge&labelColor=142d30)](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.1/ProjectZomboidTrainer-1.4.1.zip)

[**Download ZIP**](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.1/ProjectZomboidTrainer-1.4.1.zip) · [SHA-256](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.1/ProjectZomboidTrainer-1.4.1.zip.sha256) · [Release notes](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/tag/v1.4.1) · [All releases](https://github.com/Leak1337/Project-Zomboid-Trainer/releases) · [Changelog](CHANGELOG.md) · [Nexus Mods](https://www.nexusmods.com/projectzomboid/mods/547)

[Features](#features) · [Quick start](#quick-start) · [Shortcuts](#keyboard-shortcuts) · [Screenshots](#screenshots) · [Compatibility](#compatibility--troubleshooting) · [Private LAN](#private-lan) · [Development](#development) · [License](#license-and-attribution)

</div>

An in-game Lua trainer for Project Zomboid. Press **F6** in a loaded world to spawn items, edit skills and traits, treat injuries, adjust survival settings or return to a saved location. Pin frequently used actions, save your preferred layout and keep playing without an external launcher or forced debug mode.

| Compatibility | Details |
| --- | --- |
| Trainer version | **1.4.1** |
| Tested game version | **Build 42.23.0** |
| Platform | Windows (tested) |
| Installation | Native Build 42 mod · ZIP |
| Menu | <kbd>F6</kbd> · item spawner: <kbd>Left Ctrl</kbd> + <kbd>F9</kbd> |
| Game mode | Normal single-player; private LAN with server-authorized powers only |

> [!IMPORTANT]
> Try changes on a separate save or back up your world first. **Hit Guard + Heal is not absolute invulnerability**, and some edits persist in the save. Closing the menu leaves active effects running. Multiplayer restrictions are not bypassed.

## What's new in v1.4.1

- Supports local Lua controls in regular single-player without starting the game in debug mode.
- Ships one install-ready mod folder for Build 42.23.0, with no old debug launcher or extra Java component.
- Temporary effects are cleaned up on death, return to the main menu or when you disable them. Private LAN retains the game's original permission checks.

See the [complete changelog](CHANGELOG.md) for previous releases.

## Features

### Choose a tool

The menu groups player effects and editing tools into dedicated tabs. Search across categories, pin frequently used entries to **Favorites**, then review ongoing effects in **Active**.

These are the features for **normal single-player** on Build 42.23.0. Open the detailed guide below for usage instructions and limits.

| Category | Features |
| --- | --- |
| **Player protection** | **Hit Guard + Heal** · **Fade Out** (hide character model) · **Clear Zombie Targets** · Unlimited Endurance · High Carry Capacity (1,000; container limits remain) · Health Tools |
| **Actions & movement** | Reduced Collision · Arrow Step (on foot) · Fast Timed Actions · Mechanics Tools · Refill Equipped Gun (compatible firearms) |
| **World** | Building Tools · Furniture Tools · Farming Tools · Fast Fishing · Animal Tools |
| **Tools** | Daylight (does not change time) · Brush Tool Menu · Loot Inspector · Loot Log |
| **Needs** | Satisfy Hunger · Quench Thirst · Clear Fatigue · Relieve Stress · Clear Boredom · Clear Unhappiness · Reset All Six Needs |
| **Survival** | No Hunger · No Thirst · No Fatigue · No Panic · No Unhappiness · No Boredom · No Stress · Normal Temperature · Movement Speed (1.25× / 1.5× / 2× / original) · Weight +1 kg / −1 kg (30–130 kg) |
| **Health** | Full Heal · Auto Heal · Stop Bleeding · Clear Pain · Clear Zombie Infection · Clear Wound Infections · Clear Illness · Restore any of 17 individual body parts |
| **Skills & XP** | Raise Level · Lower Level · Add XP · Remove XP · Max This Skill · Max All Skills · XP Step (10–1,000) · XP Multiplier (2× / 3× / 5× / 10× / off) |
| **Skill presets** | Technician (Mechanics & Electrical) · Homesteader (Farming & Cooking) · Outdoors (Fishing & Trapping) — raise relevant skills to at least level 5 |
| **Traits** | Search and inspect traits · Add Trait · Remove Trait · Conflict checks |
| **Item spawner** | Search by name, ID, category or module · Find items from enabled mods · Item icon and weight preview · Projected carry-load warning · Quantity 1–100 · Batch confirmation · Favorites · 24-item recent history |
| **Native game editors** | Vehicle Spawner · Skills, XP and Traits · Weather and Climate · Horde Manager · Recipe Browser |
| **Travel** | Save Location 1 / 2 / 3 · Travel to a Saved Location · Return to Previous Position (on foot) · Confirm travel or replacement |
| **Favorites & active effects** | Pin / unpin any available entry · Review active powers · Disable Active Powers with confirmation |
| **Settings & profiles** | Movable panel · F6–F9 key choice · Four panel sizes · Four opacity presets · Save / load / reset settings and pins · Three layout profiles (A–C) |

**Important limits:** Hit Guard + Heal cannot prevent instant death. Reduced Collision is not unrestricted no-clip; Fade Out is not guaranteed stealth. Four options are not supported in normal single-player: All Recipes, Animal Details, See All and Hear All. The Recipe Browser still works.

**Private LAN:** Favorites, Active and Settings are available, but the custom spawner, local effects, needs, editors, travel, health manager and skill/trait editing are restricted to single-player. Only the matching native game powers granted by the server can be available in LAN. Their native labels (such as God Mode, Invisibility, Zombies Ignore You and No Clip) differ from the local effects described above. See [Private LAN](#private-lan) for permission requirements; the trainer does not bypass them.

## Installation & updates

### Quick start

1. Close the game and back up your save. Download the release ZIP above and extract it.
2. Open File Explorer, paste `%USERPROFILE%\Zomboid\mods` into the address bar and press Enter. Create the mods folder if needed.
3. Copy the single **ProjectZomboidTrainer** folder there. If updating, replace the previous folder. Check that `%USERPROFILE%\Zomboid\mods\ProjectZomboidTrainer\42\mod.info` exists.
4. Start the game normally and enable **Project Zomboid Trainer** in **Mods**. For an existing save, check **Load → More → Choose Mods**.
5. Load your world and press **F6**. Click **OFF** to switch on an effect. **Pin** adds it to Favorites.

No installer, debug mode, extra Java component or game folder edits are required. If you used the old launcher, start the game directly and remove any old `-debug` launch option.

<details>
<summary><strong>Verify the download and check the folder layout</strong></summary>

The release contains the single `ProjectZomboidTrainer` folder, including its license and notice. Its Build 42 manifest must be at:

~~~text
%USERPROFILE%\Zomboid\mods\ProjectZomboidTrainer\42\mod.info
~~~

Avoid an extra nesting level such as `ProjectZomboidTrainer-1.4.1\ProjectZomboidTrainer` inside the mods directory. To verify the ZIP before extraction, use PowerShell in the download folder:

~~~powershell
Get-FileHash .\ProjectZomboidTrainer-1.4.1.zip -Algorithm SHA256
~~~

Compare the displayed digest with the [published SHA-256 file](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/download/v1.4.1/ProjectZomboidTrainer-1.4.1.zip.sha256).

</details>

To update, close the game, keep a backup of your save, and replace the old mod folder rather than combining multiple trainer versions. To remove the trainer, disable its active powers, exit the game, disable the mod in the relevant save and remove the trainer folder. Removing the trainer does not reverse changes already saved to a character or world.

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| <kbd>F6</kbd> | Toggle the panel. Choose F6, F7, F8 or F9 in Settings. |
| <kbd>Left Ctrl</kbd> + <kbd>F6</kbd> | Toggle the panel regardless of your configured key. |
| <kbd>Left Ctrl</kbd> + <kbd>F7</kbd> | Jump to Favorites. |
| <kbd>Left Ctrl</kbd> + <kbd>F8</kbd> | Review active powers. |
| <kbd>Left Ctrl</kbd> + <kbd>F9</kbd> | Toggle the item spawner in single-player. |

Drag the header to move the panel. Search across categories or choose a tab to clear the search. Use **‹** and **›** below the results to change pages. Hover over buttons for context.

## Feature reference

### What works in normal single-player

**Hit Guard + Heal** blocks supported hits and restores injuries on player updates. Confirm a second time to heal current wounds. **It cannot prevent instant death.** Clear Zombie Targets makes zombies drop you as a target on update. They can notice you again and attacks already in progress may land.

The four power tabs offer 20 local controls on the tested build, but do not override every game rule. In particular, Fade Out does not guarantee stealth, and High Carry Capacity does not change container limits. Four options remain marked **Not supported** in normal single-player: All Recipes, Animal Details, See All and Hear All. The Recipe Browser remains available.

<details>
<summary><strong>Player, actions, world and tools — local effects and limitations</strong></summary>

The normal single-player implementation uses local game controls. The four power tabs expose twenty supported controls on the documented build; an effect still requires the relevant game API and context.

| Control group | What to expect |
| --- | --- |
| Player | **Hit Guard + Heal** guards supported hits and restores injuries. **Fade Out** hides the model; **Clear Zombie Targets** clears pursuit during zombie updates. Unlimited Endurance keeps endurance full; High Carry Capacity raises the character limit to 1,000. Health Tools adds supported treatment options. |
| Actions | Reduced Collision is not unrestricted no-clip. **Arrow Step** steps onto free floor tiles while on foot. Fast Timed Actions completes supported started, finite actions (not continuous ones). Mechanics Tools enables supported menu shortcuts; some tasks still need tools. Refill Equipped Gun replenishes compatible firearms without bypassing the normal magazine/chamber requirements. |
| World | Building, Furniture and Farming Tools expose supported context actions and extra details. Fast Fishing reduces the wait on compatible casts in valid water. Animal Tools adds supported animal information and actions. |
| Tools | Daylight brightens the scene without changing the clock; Brush Tool Menu opens from the ground context menu. Loot Inspector and Loot Log enable their local tools. |

To inspect recipes, use **Editors → Recipe Browser**, which opens the game's overview directly (avoiding the known Build 42.22.2 icon-tab crash). Native game editors have their own capabilities and may make permanent edits.

> [!IMPORTANT]
> Closing the panel leaves active effects running. **Disable Active Powers** asks for confirmation and includes available powers enabled outside the trainer. It cannot undo edits to items, character weight or the world. Try changes on a test save first.

</details>

<details>
<summary><strong>Item spawner — search, preview, favorite and add items</strong></summary>

### Item spawner

Open **Editors → Item Spawner** or press **Left Ctrl + F9**. The first open indexes visible items from the game and enabled mods in batches. The index is reused until you return to the main menu.

1. **Find** · Search by display name, full ID, category or module. Try `apple`, `Base.Apple` or `apple food`. All words must match. Exact names and IDs come first, followed by prefix matches. Recent keeps its chronological order.
2. **Narrow** · Combine the category and module dropdowns. A module is an item namespace. Mods can also add items to `Base`. **Reset** clears the filters.
3. **Inspect** · Check the icon, full ID and estimated weight. The load preview compares your current inventory plus the batch with your carry limit. Amber indicates a likely overload. Containers and variable items may differ from their base weight. Use the arrow keys in the search field to move between rows and pages.
4. **Add** · Choose 1, 5, 10 or 25, use **− / +**, or type a whole number from 1 to 100. Above ten, confirm within 4.5 seconds. The counter reports how many items the inventory accepted. A failed batch stops at the first rejection.

**Favorites** and the **24 most recent distinct items** are stored per character. The amber mark beside a row indicates a favorite. Filters apply to both lists. Switching items or changing quantity cancels a pending confirmation.

**Back** returns to the trainer. **Esc** dismisses an open dropdown, cancels a pending batch or closes the window. Spawning targets the first local character. Added items may exceed carry capacity.

</details>

<details>
<summary><strong>Skills and traits — XP, presets and conflict checks</strong></summary>

### Skills and traits

Select the level beside a skill to open its editor. **Raise Level** and **Lower Level** move to the start of the target level. **XP Step** cycles through 10, 50, 100, 500 and 1,000 XP. Confirm changes with a second click. **Back** returns to the previous search results.

| Preset | Raises these skills to at least level 5 |
| --- | --- |
| Technician | Mechanics and Electrical |
| Homesteader | Farming and Cooking |
| Outdoors | Fishing and Trapping |

Presets preserve higher levels. **Max All Skills** targets level 10 for all listed skills. **XP Multiplier** cycles through 2×, 3×, 5×, 10× and off for positive XP events. Manual changes through this editor skip the bonus. Disable it in **Active** or return to the main menu.

**Traits** lists game definitions with their in-game labels. Hover over the action for a description. Remove conflicting traits first. Changes to skills and traits can persist in the save. Use a test character before editing an established one.

</details>

<details>
<summary><strong>Health manager — individual treatments and body parts</strong></summary>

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

</details>

<details>
<summary><strong>Survival controls — needs, temperature, movement and weight</strong></summary>

### Survival controls

- **Page 1** · Keep hunger, thirst, fatigue, panic, unhappiness, boredom and stress at their defaults. The trainer checks these values every quarter second while the player updates.
- **Page 2** · Maintain normal temperature, cycle the movement modifier through **1.25× → 1.5× → 2× → original**, or change weight in **1 kg** steps within the game's 30–130 kg range.
- **Player** · Unlimited Endurance and High Carry Capacity apply during player updates. The movement modifier is separate from Arrow Step. Terrain and other game systems can still affect actual speed.

</details>

<details>
<summary><strong>Travel, layout profiles and what gets saved</strong></summary>

### What gets saved?

| Data | Lifetime |
| --- | --- |
| Settings, pins and profiles A–C | Per character in solo play. Multiplayer keeps them in the current Lua session. |
| Travel slots and previous position | Per solo character. Travel on foot. Confirm trips and slot replacements within 4.5 seconds. |
| Survival locks and movement override | Temporary. Closing the panel keeps them running. Death or returning to the main menu clears them. |

Profiles store the panel key, size, opacity and pins. Loading or resetting a layout leaves powers and travel coordinates alone. Check that a saved destination is still safe before traveling.

</details>

## Screenshots

See the menu, item spawner and other in-game views in the [Nexus Mods gallery](https://www.nexusmods.com/projectzomboid/mods/547?tab=images).

## Compatibility & troubleshooting

**Build 42.23.0** is the tested target. The manifest declares a minimum Build 42.23; that is not a promise of compatibility with every future game update. No extra loader, installer or debug launch option is needed for normal single-player. The trainer targets the first local character.

<details>
<summary><strong>Common problems and what the status labels mean</strong></summary>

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
<summary><strong>Private LAN — server-authorized features only</strong></summary>

### Private LAN

Install the same version on the host and clients. Add `ProjectZomboidTrainer` to the server's Mods list and restart the server. Grant each player only the capabilities they need. For example, `ToggleGodModHimself` permits personal God Mode.

On Builds 42.22.2 and 42.23.0, **Zombies Ignore You** needs both `ManipulateZombie` for the admin menu and `UseZombieDontAttackCheat` for the character. If either permission is missing, the trainer shows **Locked**. If a power changes between drawing the switch and clicking it, the trainer skips the click. Check the refreshed switch before trying again. Local Lua effects are disabled in multiplayer. Only server-authorized powers are available.

The trainer targets the first local player. It checks the current role again when an action is clicked. The same permissions apply in search, Favorites and Active.

</details>

## Development

This is a native Build 42 Lua mod using the game's own UI and APIs. You can inspect and build the source without an external injector. Changes that touch game-dependent features need verification against the actual installed game, not just headless tests.

<details>
<summary><strong>Build from source</strong></summary>

### Requirements

- Git (to clone the repository).
- Lua 5.1 or LuaJIT for headless tests.
- Python 3 for the release packager (standard library only).
- A local installation of Project Zomboid Build 42.23.0 to check game-specific definitions and run an in-game smoke test.

From the repository root:

~~~sh
git clone https://github.com/Leak1337/Project-Zomboid-Trainer.git
cd Project-Zomboid-Trainer
lua tests/panel.lua
python tools/package_mod.py
~~~

To test the game's installed power definitions as well, pass the game directory to the test command. On Windows, for example:

~~~sh
lua tests/panel.lua "C:/path/to/ProjectZomboid"
~~~

The optional installation directory compares 24 game power definitions. An additional fixture containing role names and space-separated capabilities can be supplied as a second argument to the panel test for role checks. The packager writes `dist/ProjectZomboidTrainer-1.4.1.zip` and its matching `.zip.sha256`. It validates version consistency, license/NOTICE copies, the Lua module references and archive contents. Install the generated ZIP using the same instructions as the release.

### Source layout

| Path | Purpose |
| --- | --- |
| [ProjectZomboidTrainer/42/mod.info](ProjectZomboidTrainer/42/mod.info) | Game-visible mod metadata and minimum build |
| [PZTPanel.lua](ProjectZomboidTrainer/42/media/lua/client/PZTPanel.lua) · [Catalog.lua](ProjectZomboidTrainer/42/media/lua/client/PZT/Catalog.lua) | Panel and tool definitions |
| [PZT/](ProjectZomboidTrainer/42/media/lua/client/PZT) | Feature modules, including [Actions](ProjectZomboidTrainer/42/media/lua/client/PZT/Actions.lua), [Settings](ProjectZomboidTrainer/42/media/lua/client/PZT/Settings.lua), [Survival](ProjectZomboidTrainer/42/media/lua/client/PZT/Survival.lua), health, character and item tools |
| [tests/](tests) | Headless regression tests |
| [tools/package_mod.py](tools/package_mod.py) | Reproducible mod archive and checksum |
| [CHANGELOG.md](CHANGELOG.md) | Version history |

Keep the game-version target, panel version, manifest and changelog in sync for a new release. Do not mix development test harnesses into the release ZIP.

</details>

<details>
<summary><strong>Verification and known test boundaries</strong></summary>

Version 1.4.1 was tested in a separate Windows 42.23.0 sandbox world with debug mode off. The test exercised local switches, item spawning, skill and trait edits, healing, movement speed and saving travel locations. The damage test used the game's zombie damage routine and player updates: the character survived 50 attacks with Hit Guard + Heal enabled; the first attack caused damage when protection was off. Directly setting health to zero killed the character even with protection enabled.

The Lua tests exercise simulated panel input, an inventory and 5,003 searchable items (including duplicate, hidden, obsolete and malformed definitions), character data, 17 body parts, settings, travel, long-running updates and role checks. They do not prove every native context action works in every circumstance and do not establish live multiplayer behavior.

Before distributing a modified build, test the packaged archive in a disposable world. Keep private LAN permission checks intact.

</details>

## Contributing & support

Bug reports and suggestions are welcome through [GitHub Issues](https://github.com/Leak1337/Project-Zomboid-Trainer/issues) or the [Nexus Mods page](https://www.nexusmods.com/projectzomboid/mods/547).

For a useful bug report, include the trainer version, exact Project Zomboid build, whether the save is single-player or private LAN, enabled mods relevant to the problem, reproduction steps and any relevant `[PZT]` log lines from `Zomboid\console.txt`. Remove private identifiers and do not post a full save unless necessary. For proposed changes, describe the use case, affected game build and what you tested.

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

