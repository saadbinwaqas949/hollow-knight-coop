# Hollow Knight Co-op

Play through Hollow Knight together over the internet, in **one shared world**.

This is a co-op build of [HKMP](https://github.com/Extremelyd1/HKMP) (Hollow Knight Multiplayer), rebuilt for game version **1.5.68.11808**.

## How it works

- **The host** has the world. It's their save file: the map, the opened doors, the beaten bosses.
- **Friends** walk into the host's world with their own knight.
- **The host's game is also the "server".** It keeps the shared notebook of everything the group has found. When anyone picks up an ability, a mask shard, a charm or a map, the server writes it down and tells every other player: *"[Co-op] A teammate found Mothwing Cloak. You have it too!"* The item disappears from the room for the others.
- **Some things stay yours:** your geo, health, soul, equipped charms, bench (where you respawn) and shade. If you die, you go back to *your* bench and leave *your* shade, like in the normal game.
- **Enemies get tougher with company.** For every extra player in the same room, enemies have 60% more health. The host can change this.
- **Everyone has a different coloured head**, so you can tell who is who. The map shows each player's head in their colour, with their name under it, even without the Wayward Compass.
- **Arena gates don't lock you out.** If your team already started a fight and the gates are shut, walk into the gate and you go through to join them.

Nobody can play in the shared world while the host is offline: the world lives on the host's PC.

---

## Step 1: Install (every player, once)

1. **Close Hollow Knight.**
2. **Download the zip.** On this page, click **Releases** on the right, then click `HK-Coop-<version>.zip` to download it.
3. **Unblock it.** Right-click the zip, choose **Properties**, tick **Unblock** at the bottom, and click **OK**. This stops Windows from blocking the installer.
4. **Extract it.** Right-click the zip, choose **Extract All…**, then **Extract**. Any folder works.
5. **Install.** Open the extracted folder and double-click **`Install.bat`**.
   - It finds your game by itself. If it can't, it asks you to pick the Hollow Knight folder.
   - It checks the game version, backs up your original game files and installs the mod.
   - If Windows says *"Windows protected your PC"*, click **More info**, then **Run anyway**.
   - If it says it can't change files, right-click `Install.bat` and choose **Run as administrator**.
6. **Compare fingerprints.** At the end, the window shows a line like `Your co-op fingerprint: BFA7029E`. **Everyone's fingerprint must be the same.** If one is different, that person has a different version.

**Updating to a new version:** everyone does the same steps with the new zip. Your progress stays: the host's world and each friend's character carry over.

To check later, double-click **`Check Version.bat`**. To remove the mod, double-click **`Uninstall.bat`**: it puts your original game files back and never touches your saves.

## Step 2: Connect your PCs (once)

Your friends' games need a way to reach the host's PC over the internet. The easiest free way is **Tailscale**, which works like a private tunnel between your PCs.

1. **Everyone:** install Tailscale from <https://tailscale.com/download> and sign in (a Google, Microsoft or GitHub account works).
2. **Host:** open <https://login.tailscale.com/admin/machines>. Find your PC, click the **⋯** button next to it and choose **Share…**. Copy the invite link and send it to your friends.
3. **Friends:** open the link and accept it. The host's PC now appears in your Tailscale.
4. **Host:** find your Tailscale address. Click the Tailscale icon by the clock, or look at the admin page. It starts with **100.** (like `100.101.102.103`). Send it to your friends: **this is the IP they'll type in the game.**

Other ways also work: ZeroTier, Radmin VPN, opening **UDP port 26950** on the host's router, or the host's local IP when you're on the same Wi-Fi.

## Step 3: Host a game (the host)

1. Start Hollow Knight. The main menu now has **Start Multiplayer**. Click it.
2. **Username:** type a name, using only letters and numbers (up to 20). Example: `Knight1`.
3. **Port:** type `26950`. Leave the IP box empty: the host doesn't need it.
4. Click **Start Hosting**.
5. Pick a save slot:
   - **First time:** pick an **empty slot** ("New Game"). This becomes the co-op world.
   - **Next times:** pick **that same slot** again to continue the world.
6. The first time, Windows Firewall may ask about `hollow_knight.exe`. Tick **both** boxes (Private and Public) and click **Allow**. If you missed it, see *Troubleshooting*.
7. You're in. Tell your friends you're online.

## Step 4: Join the host (each friend)

1. Start Hollow Knight and click **Start Multiplayer**.
2. **Username:** your own name. **It must be different from everyone else's.**
3. **IP Address:** the host's address from Step 2 (the `100.…` one).
   After you type it and move the mouse away, the box shows **"Hidden"**. That's normal: it hides the address in case you're streaming.
4. **Port:** `26950`.
5. Click **Connect** once and wait a moment.
6. You load straight into the host's world.
   - **First time:** you start as a new knight at the beginning of the game, but with all the group's progress already unlocked. Use the Stag Stations the group has opened to catch up.
   - **Next times:** you continue from your own bench.

Your own save slots are never used while you're in someone else's world. The game keeps your copy in a hidden slot (`user.dat`).

## While you play

- **Chat:** press **T**, type, press **Enter**.
- **Commands:** see *Chat commands* below. The most useful one is **`/coop`**: it shows how many players are in your room and how much extra health enemies have right now.
- **Map:** open it to see everyone's head in their colour, with their name under it. You don't need the Wayward Compass. Your own head shows too.
- **Head colour:** every player gets a different one automatically. To pick your own, type `/coop colour red` in chat (red, orange, yellow, green, cyan, blue, purple, pink, white or auto), or use **Options → Mods → HKMP → Head colour**. Your choice is remembered.
- **Boss arenas:** if the gates are already shut when you arrive, walk into the gate to go through and join the fight. It only lets you in, never out.
- **Saving:** the host's game saves by itself about 20 seconds after shared progress, so a crash doesn't lose it.
- **Enemy health (host only):** type `/set enemyhp 100` for +100% per extra player, `/set enemyhp 0` to turn it off, or `/set enemyhp` to see the current value. You can also change it in **Options → Mods → HKMP → Server Settings**.
- **PvP:** `/set pvp true` lets players hurt each other. It's off by default.
- **Back up the world:** the host should copy their save now and then. It lives in `%USERPROFILE%\AppData\LocalLow\Team Cherry\Hollow Knight`, where `user1.dat` is slot 1, `user2.dat` is slot 2, and so on.

## Chat commands

Press **T** to open the chat, type a command and press **Enter**. Words in `<angle brackets>` are what you fill in. Words in `[square brackets]` are optional.

**Admin** commands only work for the host and for players the host has authorized with `/auth`. The host is authorized automatically.

### For everyone

| Command | What it does |
| --- | --- |
| `/coop` | Shows how many players are in your room and how much extra health enemies have because of it. |
| `/coop colour <colour>` | Changes your head colour, which also changes your name and your head on the map. The colours are `red`, `orange`, `yellow`, `green`, `cyan`, `blue`, `purple`, `pink`, `white`, or `auto` (any colour nobody else has). It's remembered for next time. `/coop color` also works. |
| `/skin <colour>` | The same as `/coop colour`. It also accepts a number if someone has installed custom skin packs. |
| `/list` | Lists everyone who is online. |
| `/team <name>` | Joins a team: `None`, `Moss`, `Hive`, `Grimm` or `Lifeblood`. Only matters for PvP, and only works when the host has turned teams on (`/set teams true`). |
| `/addon <enable\|disable\|list> [name]` | Turns HKMP add-on mods on or off. You only need this if you've installed extra HKMP add-ons, which this package doesn't include. |

### Admin: game settings (`/set`)

`/set <setting>` shows the current value, and `/set <setting> <value>` changes it. Everyone gets the change right away, and the host's game remembers it.

| Command | Default | What it does |
| --- | --- | --- |
| `/set enemyhp <0-200>` | `60` | Extra enemy and boss health for every extra player in the room, in percent. `100` means double health with 2 players, `0` turns scaling off. Also: `enemyhealth`, `hpscaling`. |
| `/set pvp <true\|false>` | `false` | Lets players hurt each other. |
| `/set bodydamage <true\|false>` | `true` | With PvP on, touching another player hurts like touching an enemy. |
| `/set teams <true\|false>` | `false` | Lets players join teams with `/team`. Players on the same team can't hurt each other. |
| `/set globalmapicons <true\|false>` | `true` | Shows everyone's head on the map. Leave it on for co-op. |
| `/set compassicon <true\|false>` | `false` | When `globalmapicons` is off, players only show on the map while wearing the Wayward Compass. |
| `/set names <true\|false>` | `true` | Shows names above players' heads. |
| `/set skins <true\|false>` | `true` | Allows head colours. Turning it off makes everyone white. |
| `/set parries <true\|false>` | `true` | With PvP on, lets players parry each other's nail hits. |
| `/set naildmg <number>` | `1` | PvP only: how many masks a nail hit takes from another player. The spells and nail arts have their own settings: `vsdmg`, `shadesouldmg`, `ddivedmg`, `ddarkdmg`, `wraithsdmg`, `shriekdmg`, `greatslashdmg`, `dashslashdmg`, `cyclonedmg`, `elegydmg`, `sporeshroomdmg`, `dungshroomdmg`, `thornsdmg`, `sharpshadowdmg`. |

You can also change all of these in **Options → Mods → HKMP → Server Settings** while hosting.

### Admin: managing players

| Command | What it does |
| --- | --- |
| `/announce <message>` | Shows a message to everyone. |
| `/kick <name>` | Disconnects a player. They can rejoin. |
| `/ban <name>` | Bans a player's key so they can't rejoin. `/unban <key>` lifts it. |
| `/banip <name or IP>` | Bans a player's IP address. `/unbanip <IP>` lifts it. |
| `/auth <name>` | Lets a player use the admin commands. `/deauth <name>` takes that away. |
| `/whitelist on` / `off` | When the whitelist is on, only players on it can join. |
| `/whitelist add <name>` / `remove <name>` | Adds or removes a player. If the player is offline, their name goes on a "pre-list" and gets added when they join. |
| `/whitelist prelist` | Shows the names waiting on the pre-list. |
| `/whitelist clear [prelist]` | Empties the whitelist, or only the pre-list. |
| `/copysave <from> <to>` | Copies one player's character progress (bench, health, charms and so on) onto another player, then disconnects the second player so it loads when they rejoin. Use it if someone has to play with a new player key. Both players must be online. |

## What is shared

If one player picks something up, everyone has it, except geo.

| Shared with everyone | Stays personal |
| --- | --- |
| Abilities (dash, claw, wings, crystal heart, tear, shade cloak…), spells, nail arts, Dream Nail | Geo |
| Masks, mask shards, soul vessels and fragments, nail upgrades | Current health and soul |
| Owned charms, charm notches, keys, Pale Ore, Rancid Eggs, relics | Equipped charms |
| Maps, map pins and markers, lantern, tram pass, Hunter's Journal | Your bench (respawn point) |
| The world: doors, shortcuts, levers, broken walls, chests (like the City Crest one), NPC gifts, beaten bosses, stag stations, tolls | Your shade, and where you are |

## Troubleshooting

- **No "Start Multiplayer" button:** run `Check Version.bat`. If it says the mod isn't installed, run `Install.bat` again with the game closed.
- **A friend can't connect:**
  1. Check that the IP is the host's `100.…` Tailscale address and the port is `26950`.
  2. Check that both PCs show as connected in Tailscale.
  3. Check the host's firewall: open **Windows Security → Firewall & network protection → Allow an app through firewall**, find **hollow_knight**, and tick both boxes.
- **"Username already in use":** every player needs a different name.
- **Enemies don't get more health, or items aren't shared:** the host needs **Options → Mods → HKMP → Client Settings → Full Synchronisation** turned on. It's on by default.
- **A player stutters:** version 3.0.0-coop.2 logs far less and does less work every frame than coop.1. If it still stutters, send that player's `ModLog.txt`.
- **Something else went wrong:** send the file `ModLog.txt` from `%USERPROFILE%\AppData\LocalLow\Team Cherry\Hollow Knight` to whoever set this up.
- **Keep `HkmpMod.GlobalSettings.json`** in that same folder. It holds your player key, which is how the host's world recognises your character.

## Status and known issues

- Tested on one PC with two game windows (host and joiner):
  - joining
  - the shared world state
  - live movement
  - `/coop`
  - enemy health scaling turning on
  - the hidden joiner save
- **3.0.0-coop.2 fixes** from the first real session: pickups that only the "room owner" could share (the City Crest chest, NPC gifts, many doors and walls) are now shared whoever gets them. The stutter is fixed: logging cost a stack walk per line, and the save check boxed every field every frame. A crash in room setup that left enemies frozen is also fixed.
- **Tested live in coop.2** (two windows on one PC): automatic head colours (red host, orange joiner), coloured names, `/coop colour green`, map heads in each player's colour with the name under it, your own head on the map without the Wayward Compass, and rejoining with the same character.
- **Not yet tested live:** walking through a closed arena gate, and a non-room-owner picking up a chest item (the City Crest case). The sharing fix is checked against the save mapping, but not played yet. Please report how it goes.
- After a teammate dies, you may see a leftover copy of their knight, with no name, where they died. It's a display glitch in HKMP.

---

## For developers

This repository holds the installer, the build scripts and the source changes as patches. The patches are against:

- **HKMP** commit `b20abb3` ([Extremelyd1/HKMP](https://github.com/Extremelyd1/HKMP), LGPL-2.1)
- **Hollow Knight Modding API** tag `1.5.78.11833-77` ([hk-modding/api](https://github.com/hk-modding/api), MIT)

They're rebuilt for game version 1.5.68.11808. Original game files are never part of this repository.

**Get the sources.** Run this from the repository root:

```powershell
git clone https://github.com/Extremelyd1/HKMP.git HKMP
git -C HKMP checkout -b coop b20abb3
git -C HKMP apply ../patches/hkmp-coop.patch

git clone https://github.com/hk-modding/api.git api
git -C api checkout -b coop-1.5.68 1.5.78.11833-77
git -C api apply ../patches/modding-api-coop.patch
```

**Set up the game files.** Use the original, unmodded `hollow_knight_Data\Managed` folder from game 1.5.68.11808:
- Copy everything in it into `api\Vanilla\` and into `build\Managed\`.
- Copy `HKMP\HKMP\LocalBuildProperties_example.props` to `LocalBuildProperties.props`.
- Set `<References>` in that file to the full path of `build\Managed`.

**Build.** You need the .NET SDK. Then run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\build_all.ps1
```

This builds the API, then HKMP, then the friend package in `dist\`. It also refreshes `patches\`. Add `-Install -GamePath "<game folder>"` to install the result into a game (close the game first).

**Other tools:**
- `tools/make_coop_mapping.py` regenerates `HKMP/Resource/save-data.json`: it decides which save fields are shared and which can be sent by any player instead of only the room's scene host. Run `python tools/make_coop_mapping.py <upstream save-data.json> HKMP/HKMP/Resource/save-data.json HKMP/HKMP/Resource/entity-registry.json`. Get the upstream file with `git -C HKMP show b20abb3:HKMP/Resource/save-data.json`.
- `package/` holds the installer (`scripts/coop.ps1`) and the friend guide that goes into the zip.

## Credits

- HKMP by Extremelyd1 and contributors (LGPL-2.1)
- Hollow Knight Modding API by the hk-modding team (MIT)
- Hollow Knight is made by Team Cherry. This project is not affiliated with Team Cherry.
