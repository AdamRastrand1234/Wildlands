# Wildlands 3.1 keyboard reference

These are the default bindings. Use **Settings → Key Remapping** to change individual actions. The **F11** topics, pause menu, trail directions and audio tutorial read your current keys. **F11 → My current keyboard assignments** lists them all. The list includes actions added in 3.1 even when you load an older profile.

## Menus and sessions

- **Up / Down** move between options. **Home / End** go to the ends. Type the first letter to jump to an item. **Ctrl+F** searches and **Ctrl+G** jumps by index in standard menus.
- **Enter** selects, **Escape** goes back. **Tab / Shift+Tab** move between fields on forms. **Left / Right** change slider values.
- **Play Offline** starts or resumes one local world. You can also launch `Wildlands.exe --offline`. Keep the extracted game folders together.
- **Offline characters and new world** lets you create a separate character or choose a saved character. Play Offline continues with the last one you chose.
- **Ctrl+S** saves offline progress. **F10 / Escape** opens the pause menu, including **Save and Return to Main Menu**. The first pause screen and keyboard help stop the offline clock. Multiplayer keeps running. The game autosaves every ten seconds.
- **Connect → Enter Server Address** accepts a host name or IPv4 address. Tab checks the port (default 7100). In a source build, **F1** selects the configured main server and **F2** selects localhost from the main menu.
- **Learn Game Sounds** includes a searchable recording library. Enter plays a recording. Escape stops it and returns. **Settings** includes sound pack, menu music, speech, mixer, key and bot options.

## Walk, listen and navigate

- **W / Up** move forward. **S / Down** move backward. **A / D** sidestep left or right.
- **Left / Right** turn by 45 degrees (90 optional). Hold **Shift** for smooth turns. Hold **Shift** while walking to sprint. A fracture prevents sprinting.
- **Shift+Space** jumps. If you give Jump a key of its own, use that key without Shift. **Page Up / Page Down** ascend and descend stairs. Walk normally on ramps.
- **X** reads the map, zone, position and surface. **K** reads your heading. **H** reads health, hunger, thirst, stamina, warmth, injury, time and weather.
- **M** lists map landmarks including outposts and portals. On a signal map, choose an outbound or return trail. Follow the spoken stages, turn with **Q**, walk with **W** and use **E** at the station.
- **Minus / Equals** browse nearby targets. Hold **Ctrl** to change category between All, Objects, Items, Animals, Structures and Players. The nearby list covers 30 steps. Tracking can hold a moving target up to 35 steps. Landmarks and trails can guide you beyond that range.
- **Backspace** starts tracking. **Shift+Backspace** stops it. **O** reads direction, distance and height. **Q** turns you toward the target.
- **T** tracks the nearest player or arena rival. **Shift+T** tracks an animal. **V** sends a sonar sweep. **F6** toggles built beacons and map pulses.

## Use your hands and survive

- **E / Enter** interact, gather, take a drop, drink, fill a flask, use a portal, open a door or chest, or restore a signal.
- **I** opens the backpack. Browse with **Up / Down**, assign with **Left / Right**, use with **Enter**, drop a quantity with **Delete**. To carry the same item in both hands you need two.
- **1 / 2** select the left or right hand. Press the same key again to stow that hand. **Space** uses the held item. **F** attacks with it. Hold **F** for repeated strikes or shots. **G** guards.
- **C** opens crafting. **B** places a building kit. **L** locks or unlocks a door or chest. **R** repairs. **Ctrl+Delete** demolishes an owned structure.
- To fish, make a rod from two wood and two reeds or buy one at camp. Within three steps of water, **Space** casts. Stand still. At the bite cue press **Space** within three seconds. Use **C** near a fire to cook.

## Expeditions and PK

- **F7** opens expeditions. At a safe outpost you can travel, buy or sell supplies and join a PK match. Finish your duel and wait six seconds after taking damage before travelling. Walk to a portal to travel on foot.
- **J** opens the journal. **Tab** reads a summary, or your score in a match. **F7 → Requests from survivors** lists eight offline deliveries. Choose a person and **Hand over** when close enough. A normal gift via **F5** is separate.
- **F7 → PK arenas** offers Breakwater Ring, Echo Foundry and Dune Watch. Each has three offline rivals. In multiplayer, wait for a second player.
- In a match **1 / 2 / 3** select a sword, bow or spear. You get twelve arrows at each spawn. **T** and **Q** help you aim. **F** attacks, **G** guards. Respawn protection lasts four seconds or until you attack.
- **Shift+Q** in an offline arena keeps you facing a tracked rival or selects the nearest one. Turning pauses behind walls. Turn manually, press Shift+Q again or stop tracking to cancel. You control movement, attacks and guard.
- First to five points wins. At four minutes the highest score wins, with a draw on a tie. Rounds restart after twelve seconds. **F7** or `/pk leave` returns you to camp. Loan equipment stays in the arena.

## Conversation and messages

- **Y** opens OOC, the out-of-character channel. **Shift+Y** reads its latest line. **Slash** opens general chat. **Ctrl+Y** opens the command line with the slash filled in. Enter sends and Escape cancels. Slash commands entered in OOC use the command parser and stay out of public recall.
- **Left / Right** review characters. Hold **Ctrl** for words. **Home / End** move to either end. **Backspace / Delete** remove a character. **Up / Down** read the line. **Ctrl+Up / Ctrl+Down** recall sent messages and restore your draft. **Ctrl+U** clears and **Ctrl+V** pastes.
- Use `/ooc message`, `/global message`, `/local message`, `/team message`, `/emote text`, `/pm name message`, `/r reply` or `/help`. **F5** also offers private messaging and blocking. Staff can use `/sc message`. Use `/report @name details` for a report.
- Offline, try `Mira, where is the water?`, `tell me more`, `Mira, follow me`, `Mira, stay here`, `Otis, can I help?` or `quiz`. Type A, B or C in the same conversation, or `cancel` to stop the quiz. `/follow Mira` and `/stay Mira` work in quiet mode.
- **F7 → Bot language, chat and difficulty** controls English, Swedish or automatic language, chatter frequency and combat difficulty. In private-only mode, use a PM to speak to a bot.
- **Comma / Period** change channels. **[ / ]** browse older and newer messages. Hold **Shift** to jump to the first or last line. **Ctrl+M** toggles mute, **Ctrl+C** copies the focused line, **Ctrl+R** or **Grave** repeats speech and **F12** copies the last spoken line.

## Players, duels and server tools

- **F1** lists players. **P** reads nearby players. **F2** gives uptime, **F3** measures ping and **F4** reads announcements.
- **F5** opens player actions, friends, profiles, duels and the leaderboard. Use `/duel name` to challenge, `/accept name` to accept. Offline camp survivors accept on the same map. Duels last up to two minutes.
- **F8** opens the [map builder](BUILDER_GUIDE.md) with Builder rank. Use `/maps` to list maps. In cursor mode the arrows and Page keys move the cursor, **M / Shift+M** mark corners, **B / Enter** open the palette, **Ctrl+S** saves the map and **F8** exits cursor mode.
- **F9** opens the [staff panel](STAFF_GUIDE.md) with Moderator rank. **F11 / Shift+F1** opens controls in play and repeats builder help in cursor mode.
