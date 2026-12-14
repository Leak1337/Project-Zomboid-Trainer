# Project Zomboid Trainer

Lua mod for single-player and authorized multiplayer sessions targeting Project Zomboid Build 42.20.4 on Windows.

## Install

1. Close the game.
2. Copy the entire `ProjectZomboidTrainer` folder into `%USERPROFILE%\Zomboid\mods\`. Keep both `common` and `42` inside it.
3. Enable **Project Zomboid Trainer** in the Mods menu. For an existing save, enable it under **Load → More → Choose Mods** as well.
4. Load a single-player game and press **F6** to open or close the draggable panel.

**God Mode** toggles the first local player's built-in God Mode. Closing the panel leaves the setting unchanged. Turn it off with the same button before removing the mod. Use a test save for development.

## LAN with friends

Install the same mod on the host and each client. Add `ProjectZomboidTrainer` to the server's Mods list and restart the server. The host should assign participating players a role with `ToggleGodModHimself`. Full admin privileges are unnecessary.

Press **F6** after joining. The panel only opens for authorized players and only controls their own character. Access follows server roles regardless of network type.

## Development

The client entry point is [PZTPanel.lua](ProjectZomboidTrainer/42/media/lua/client/PZTPanel.lua). No game files are included.

Run the smoke test from the repository root using Lua 5.1 or LuaJIT.

```sh
lua tests/panel.lua
```

The test uses stand-ins for the game UI and player. Verify mod discovery, rendering and keyboard input in the game after making changes.
