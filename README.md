# Project Zomboid Trainer

**1.0.5** · Build 42.22 · Windows · Single-player and role-based multiplayer

Press **F6** in a loaded game to open or close the trainer. Drag the header to move it. Search across all 44 entries or use **Pin** to keep frequent actions in **Favorites**. Selecting a category clears the search.

## Install or update

1. Close the game and unpack the release archive. If installing from source, use the inner `ProjectZomboidTrainer` directory.
2. Place the whole folder in `%USERPROFILE%\Zomboid\mods\`. Check for `ProjectZomboidTrainer\42\mod.info` and the adjacent `common` folder. Avoid an extra nested project folder.
3. Enable **Project Zomboid Trainer** in Mods. For an existing save, enable it under **Load → More → Choose Mods** as well.
4. Try the trainer in a test world first. Character, item and world changes can persist in your save.

## Panel guide

**Left Ctrl + F7** opens Favorites. **Left Ctrl + F8** opens Active. Bulk disable includes available powers switched on outside the trainer.

Use **Settings → Profile Slot** to choose A, B or C. Profiles exclude powers and travel coordinates.

**Settings** cycles the panel key, size and opacity. Press **Left Ctrl + F6** to recover access.

Icons distinguish toggles, one-time actions, editors and travel. Hover over the buttons for guidance.

| Section | Controls |
| --- | --- |
| Favorites | Pin or unpin any action. Solo pins follow the character. Multiplayer pins last for the Lua session. |
| Player | God Mode, invisibility, zombie protection, endurance, carry weight, health tools |
| Actions | No clip, fast movement, instant actions, recipes, vehicle mechanics, unlimited ammo |
| World | Building, furniture, farming, fishing, animal tools, animal details |
| Tools | Daylight, vision, hearing, brush tool, loot inspector, loot log |
| Needs | Reset hunger, thirst, fatigue, stress, boredom or unhappiness individually or together |
| Editors | Open the game's item, vehicle, character, climate, horde and recipe windows |
| Travel | Save three locations per character, travel to a slot or return to the last departure point |

The panel targets the first local player. Green **ON** toggles stay active when you close the panel. Switch them off before removing the mod. Tool toggles enable the corresponding game menus. Editor buttons hand control to the game and close the trainer. Open it again with **F6**.

Travel works on foot. Hover over the action for saved coordinates. Confirm travel or replacement of a saved location with a second click within 4.5 seconds. Check that the destination is still safe. The trainer cannot check changes to unloaded buildings or terrain.

## LAN with friends

Install the same version on the host and each client. Add `ProjectZomboidTrainer` to the server's Mods list and restart the server. Assign only the capabilities each player needs. For example, `ToggleGodModHimself` permits personal God Mode.

- **Locked** means your role lacks the game capability. The panel checks it again at click time.
- **Solo only** applies to Needs, Editors and Travel, including pinned and search results.
- **Unavailable** indicates a missing game option or failed state lookup. Check `Zomboid\console.txt` for `[PZT]` entries. Failed lookups retry after five seconds. Each action reports its first lookup error per Lua session.
- **Invalid** indicates unreadable coordinates. Save a new position in the affected slot and confirm replacement.

## Development

[Panel](ProjectZomboidTrainer/42/media/lua/client/PZTPanel.lua) handles navigation and rendering. [Catalog](ProjectZomboidTrainer/42/media/lua/client/PZT/Catalog.lua) defines the entries. [Actions](ProjectZomboidTrainer/42/media/lua/client/PZT/Actions.lua) resolves permissions and applies changes. Power IDs come from the game's `ISAdminPowerUI.OptionById`.

From the repository root, run the tests with Lua 5.1 or LuaJIT. Pass the game directory to check power definitions against the installation.

```sh
lua tests/panel.lua
lua tests/panel.lua "D:/Games/Project-Zomboid/Project Zomboid"
```

Tests simulate the UI, character and role. Before releasing, check the panel on a test save and verify multiplayer permissions with an authorized host and an unprivileged client. See [release notes](CHANGELOG.md).

Build the release archive and SHA-256 checksum with `python tools/package_mod.py` from the repository root.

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
