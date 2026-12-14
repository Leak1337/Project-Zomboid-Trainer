![Project Zomboid Trainer for Build 42](docs/header.svg)

<div align="center">

**1.1.2 · Local build**  ·  Windows  ·  Project Zomboid 42.22  ·  GPL-3.0-only

[**Latest published build**](https://github.com/Leak1337/Project-Zomboid-Trainer/releases/latest)　 · 　[All releases](https://github.com/Leak1337/Project-Zomboid-Trainer/releases)　 · 　[Changelog](CHANGELOG.md)　 · 　[License](LICENSE)

</div>

Control your character, manage supplies and explore a test world from one searchable in-game panel. Pin frequently used actions, save three layouts and see which powers are running at a glance.

> [!TIP]
> **Local preview · 1.1.2** · Search for a skill to change its level or XP, try three skill presets and manage traits. The published release may be older.

## Quick start

1. Close the game and extract the **mod ZIP** from the release. Copy the entire `ProjectZomboidTrainer` folder into `%USERPROFILE%\Zomboid\mods\`.
2. Enable **Project Zomboid Trainer** in the game's **Mods** menu. For an existing save, also check **Load → More → Choose Mods**.
3. Load a test world and press <kbd>F6</kbd>. Search for **God Mode**, press **Pin**, then open **Favorites** to find it again.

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

Drag the header to move the panel. Search across categories or choose a tab to clear the search. Use **‹** and **›** below the results to change pages. Hover over buttons for context.

## Choose a tool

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
| **Editors** | Launch the game's item, vehicle, character, climate, horde and recipe windows. | Solo |
| **Travel** | Save three locations and return to the last departure point. | Solo |
| **Favorites** | Pin any entry. Its original permissions still apply. | Both |
| **Active** | Review and disable available powers and ongoing survival controls. | Both |
| **Settings** | Adjust the panel key, size and opacity. Save or load a profile. | Both |

> [!IMPORTANT]
> Closing the panel leaves active effects running. **Disable Active Powers** asks for confirmation and includes available powers enabled outside the trainer. It cannot undo edits to items, character weight or the world. Try changes on a test save first.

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

The trainer targets the first local player. It checks the current role again when an action is clicked. The same permissions apply in search, Favorites and Active.

<details>
<summary><strong>Troubleshooting</strong></summary>

| Symptom | What to check |
| --- | --- |
| Panel will not open | Load a live character, check the save's mod list and try Left Ctrl + F6. |
| Locked | Ask the host to review the matching role capability. |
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
lua tests/panel.lua "D:/Games/Project-Zomboid/Project Zomboid"
python tools/package_mod.py
```

The optional installation path checks 24 power definitions against the local game. The 1.1.2 tests simulate the player, skills, XP events, traits, body parts, UI and permissions. Live gameplay, visual layout and a two-client LAN session still need verification on Build 42.22.2.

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
