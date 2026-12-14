# Project Zomboid Trainer

Lua mod for single-player and authorized multiplayer sessions targeting Project Zomboid Build 42.22 on Windows.

## Install

1. Close the game.
2. Copy the entire `ProjectZomboidTrainer` folder into `%USERPROFILE%\Zomboid\mods\`. Keep both `common` and `42` inside it.
3. Enable **Project Zomboid Trainer** in the Mods menu. For an existing save, enable it under **Load → More → Choose Mods** as well.
4. Load a single-player game and press **F6** to open or close the draggable panel.

## Controls

The panel targets the first local player. Green toggles are active. Closing the panel leaves the settings unchanged. Turn off active powers before removing the mod. Use a test save for development.

| Tab | Features |
| --- | --- |
| Player | God Mode, invisibility, zombie protection, endurance, carry weight, health tools |
| Actions | No clip, fast movement, instant actions, recipes, vehicle mechanics, unlimited ammo |
| World | Building, furniture, farming, fishing, animal tools and animal details |
| Tools | Daylight, vision, hearing, brush tool, loot inspector and loot log |
| Needs | One-time resets for hunger, thirst, fatigue, stress, boredom and unhappiness |

Tool toggles enable the game's corresponding tools. Open the relevant game menu to use them. **Unavailable** indicates a missing game option or a failed state lookup.

## LAN with friends

Install the same mod on the host and each client. Add `ProjectZomboidTrainer` to the server's Mods list and restart the server. The host should assign participating players a role with `ToggleGodModHimself`. Full admin privileges are unnecessary.

Press **F6** after joining. Each toggle checks its own game capability before use. For example, the capability above grants God Mode only. **Locked** means the current role lacks permission. The Needs tab is single-player only. Access follows server roles regardless of network type.

## Development

The client entry point is [PZTPanel.lua](ProjectZomboidTrainer/42/media/lua/client/PZTPanel.lua). Add tabs and actions in [Catalog.lua](ProjectZomboidTrainer/42/media/lua/client/PZT/Catalog.lua). Power IDs refer to the game's ISAdminPowerUI.OptionById table. The game supplies each getter, setter and role capability. No game files are included.

Run the smoke test from the repository root using Lua 5.1 or LuaJIT.

```sh
lua tests/panel.lua
```

The test uses stand-ins for the game UI and player. Verify mod discovery, rendering and keyboard input in the game after making changes.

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
