# Wildlands Online

Wildlands is a keyboard-controlled 3D survival audio game.

## Play on Windows

1. Extract the whole game folder. Keep `client/sounds` and `server/maps` in place.
2. Open `Wildlands.exe` in the top-level folder.
3. Choose **Play Offline** and press **Enter**. The game hosts the world in the same process. You can play without a network, an account or a separate server.

Press **F11** for help. Use **Escape** and **Save and Return to Main Menu** to leave the world. The game saves every ten seconds and when you leave. Choose **Play Offline** again to resume. On Windows the default save folder is `%APPDATA%\WildlandsStudio\WildlandsOnline\offline`.

Use `Wildlands.exe --offline` to skip the main menu.

## Join a multiplayer server

This build has no public server address. Choose **Connect** and then **Enter Server Address** to join a running Wildlands server. Enter the hostname or IPv4 address supplied by a trusted server operator, press **Tab** to check the port (default `7100`), then press **Enter**. The game remembers the address after the server responds.

You can also run `Wildlands.exe --connect-now --host 127.0.0.1 --port 7100` for a dedicated server running on your own computer. Replace the address and port to join another host. For single-player, choose **Play Offline**.

## Build from source

If the root executable is missing, compile with NVGT using `nvgt -c client/client.nvgt`. Extract `client/client.exe` from `client/client.zip` if the compiler produces an archive. Copy the new executable to `Wildlands.exe` at the top level. Only multiplayer hosts need a separate server build.

See the [controls](docs/CONTROLS.md) and [architecture and test instructions](docs/ARCHITECTURE.md).
