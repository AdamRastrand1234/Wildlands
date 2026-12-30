# Wildlands Online 3.1

Wildlands is a keyboard-controlled 3D survival audio game for Windows. Follow the sound of the creek, make your first fishing rod and restore five signal stations. Bring a companion on the trails or take a break for a four-minute arena match.

**[Svensk snabbstart](docs/START-SV.md)** · [All controls](docs/CONTROLS.md) · [Building and testing](docs/ARCHITECTURE.md)

## Play on Windows

1. Choose **Code → Download ZIP** and extract the entire folder. Keep `client/banks`, `client/sounds`, `server/maps` and `docs` in place.
2. Open **Wildlands.exe** in the top-level folder.
3. Choose **Play Offline** and press **Enter**. Your world runs on your PC without a separate server, a login or a network connection. Choose the same option next time to continue.

**Offline characters and new world** lets you create a named character or load another one without replacing an earlier save. Each character has its own inventory, buildings, friends and journal. **Play Offline** remembers the last selection.

All 7,985 recordings in the additional sound library ship in 33 directly readable `.dat` files. There is no separate sound download or extraction step. Open **Learn Game Sounds** to search and listen, or change menu music and sound sources in **Settings**. [Audio and packaging details](docs/AUDIO.md)

Use **F11** for help and **Ctrl+R** to repeat speech. The game saves locally every ten seconds. Press **Ctrl+S** to save now, or **Escape → Save and Return to Main Menu** to finish. Offline saves live in `%APPDATA%\WildlandsStudio\WildlandsOnline\offline`. Run `Wildlands.exe --offline` to skip the main menu.

## Your first trip

- Press **Y**, type `Mira, where can I find reeds?` and press **Enter**. Try `Mira, follow me` or `Mira, följ mig`. Offline survivors use local conversation rules in English and Swedish. Their replies use the current world, your equipment and the subject of the conversation. Type `quiz` for three questions.
- In the valley, use **E** at **49, 40** for reeds and **54, 41** for wood. Press **C** to craft a fishing rod. Select the rod with **Enter** in **I** near water, stand still, then press **Space** at the bite. Take the catch to the hearth at **50, 50** and cook it with **C**.
- Press **F7** in a safe outpost for travel, supplies, survivor requests or a PK arena. **J** opens the journal. **M** lists landmarks and guided trails. **Q** turns to face a target and **O** reads the remaining distance.
- In a PK arena, use **1** for a sword, **2** for a bow or **3** for a spear. **T** tracks a rival, **F** attacks, **G** guards and **Tab** reads the score. In offline arenas, **Shift+Q** keeps you facing a moving rival until you turn manually or press it again. **F7** lets you leave with your regular gear.

## Play with other people

Start `server/server.exe` to host a dedicated world. Choose **Connect → Enter Server Address**, enter the host name or IPv4 address, press **Tab** to check the port (default `7100`) and press **Enter**. Use `127.0.0.1` for a server on the same PC. No public server is configured.

The bundled server supports OOC, trading, item transfers, travel, the journal, duels and arenas. In multiplayer, other people fill the arenas. Simulated players, companion requests and bot chat run in **Play Offline**. Online accounts and offline saves are separate.

## Build from source

Use NVGT `0.90.0-dev`. From PowerShell in the repository root, run `.\tools\run_checks.ps1 -Nvgt 'C:\nvgt\nvgt.exe'` to compile the client and server, copy the client to `Wildlands.exe`, and exercise offline and network play. Set `-Nvgt` to your compiler path. [Architecture and tests](docs/ARCHITECTURE.md)
