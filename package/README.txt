HOLLOW KNIGHT CO-OP
===================
Package @COOPVERSION@ for Hollow Knight @GAMEVERSION@

Play through Hollow Knight together online, in one shared world. This is built on
HKMP (Hollow Knight Multiplayer) and its new "full synchronisation": enemies,
bosses, doors, levers and pickups are the same for everyone.

This co-op build adds:
  * Shared progress. When anyone picks up an ability, spell, charm, mask shard,
    vessel fragment, key, nail upgrade, map and so on, everyone gets it. You see
    "[Co-op] A teammate found ..." in the chat, and the item vanishes from the
    room for the others.
  * Personal things stay personal: geo, health, soul, the charms you have
    equipped, your bench (respawn point) and your shade.
  * Enemy HP scaling: enemies and bosses get +60% health for every extra player
    in the same room (adjustable, see SETTINGS). Damage you take is unchanged.
  * Normal deaths: you respawn at your own bench and leave a shade behind.
  * Head colours: every player gets a different coloured head automatically
    (red, orange, yellow, green...), and their name above it has the same colour.
  * Map heads with names: open the map to see every player's head in their
    colour with their name under it, with or without the Wayward Compass. Your
    own head shows too.
  * Arena gates don't lock you out: if a fight already started and the gates
    are shut, walk into the gate and you go through to join your team.
  * The host's game saves by itself about 20 seconds after shared progress, so
    a crash or a quit doesn't lose it.


BEFORE YOU START
----------------
1. Everyone needs Hollow Knight @GAMEVERSION@ AND the same co-op package.
   "Check Version.bat" shows both, plus a fingerprint everyone can compare.
2. Close the game before you install or uninstall.


INSTALL (every player)
----------------------
1. If you downloaded the zip: right-click it > Properties > tick "Unblock" > OK.
   Then extract it anywhere.
2. Double-click Install.bat.
   It finds your game (or asks you for the folder), checks the version, backs up
   the original files to hollow_knight_Data\Managed.coop-backup, then installs.
   If Windows says "Windows protected your PC", click More info > Run anyway.
3. Start the game. The main menu now has a "Start Multiplayer" button.


PLAYING
-------
The host is the player whose save everyone plays in.

Host:
  1. Main menu > Start Multiplayer.
  2. Type a username (letters and numbers only, up to 20) and the port 26950.
  3. Click "Start Hosting" and pick a save slot: an empty slot for a new co-op
     run, or the co-op save you used before to continue it.
  4. If Windows Firewall asks about hollow_knight.exe, click Allow.

Friends:
  1. Main menu > Start Multiplayer.
  2. Type your username, the host's IP address and the port 26950.
  3. Click "Connect". You load straight into the host's world.
     The first time, you start a new character at the beginning of the game, but
     with all the shared progress already unlocked. Use the Stag Stations the
     group has opened to catch up. After that, you continue from your own bench.
     Your own save slots are never used while you play in someone else's world
     (the game keeps your copy in a hidden slot, user.dat).

Progress lives in the host's save slot, so keep playing with the same host.
Back up that save now and then (see TROUBLESHOOTING for where saves are).

Chat: press T.

Head colour: Options > Mods > HKMP > "Head colour", or type in the chat:
  /coop colour red     (red, orange, yellow, green, cyan, blue, purple, pink,
                        white, or auto)
Your choice is remembered for next time. "Automatic" picks one nobody has.


CONNECTING OVER THE INTERNET
----------------------------
Friends in other cities need a way to reach the host's PC. Pick one:

A) Tailscale (easiest, free). Everyone installs Tailscale (tailscale.com), and
   the host invites the others into their tailnet. Friends then connect to the
   host's Tailscale IP (starts with 100., shown in the Tailscale app).
   ZeroTier and Radmin VPN work the same way.
B) Port forwarding. The host forwards UDP port 26950 on their router to their
   PC. Friends connect to the host's public IP (search "what is my ip").
   This does not work if the internet provider uses CG-NAT.
C) playit.gg. The host runs playit and makes a UDP tunnel to port 26950.
   Friends connect to the address and port that playit shows.

On the same Wi-Fi, friends can use the host's local IP (run ipconfig, IPv4).


SETTINGS
--------
In the game: Options > Mods > HKMP.
  Client Settings > Full Synchronisation: must be On for the host. It is on by
  default, and if you played with HKMP before, the first start of this package
  switches it on once.
  Server Settings > Enemy HP per Extra Player: 0% to 200% (default 60%).

The host can also type these in the chat:
  /set enemyhp 100    enemies get +100% health per extra player (0 turns it off)
  /set enemyhp        shows the current value
  /set pvp true       lets players hurt each other (off by default)


CHAT COMMANDS
-------------
Press T, type the command, press Enter. <...> = fill in, [...] = optional.
"Admin" commands work for the host (automatic) and players given /auth.

Everyone:
  /coop                  players in your room and current enemy health bonus
  /coop colour <colour>  your head colour: red orange yellow green cyan blue
                         purple pink white auto (remembered for next time)
  /skin <colour>         same as /coop colour
  /list                  who is online
  /team <name>           None, Moss, Hive, Grimm or Lifeblood (PvP teams, only
                         when the host turned teams on)
  /addon <enable|disable|list> [name]   only for extra HKMP add-on mods

Admin, settings ("/set <name>" shows the value, "/set <name> <value>" sets it):
  /set enemyhp <0-200>   extra enemy HP % per extra player in the room (60)
  /set pvp true|false    players can hurt each other (false)
  /set bodydamage t|f    with PvP, touching a player hurts (true)
  /set teams true|false  allow /team (false)
  /set globalmapicons t|f  everyone's head on the map (true, keep it on)
  /set compassicon t|f   if globalmapicons is off: only with Wayward Compass
  /set names true|false  names above heads (true)
  /set skins true|false  head colours (true)
  /set parries t|f       with PvP, parry nail hits (true)
  /set naildmg <n>       PvP masks per nail hit (1); spells and nail arts have
                         their own: vsdmg shadesouldmg ddivedmg ddarkdmg
                         wraithsdmg shriekdmg greatslashdmg dashslashdmg
                         cyclonedmg elegydmg sporeshroomdmg dungshroomdmg
                         thornsdmg sharpshadowdmg

Admin, players:
  /announce <message>    message to everyone
  /kick <name>           disconnect a player (they can rejoin)
  /ban <name>            ban a player's key; /unban <key> undoes it
  /banip <name or IP>    ban an IP address; /unbanip <IP> undoes it
  /auth <name>           give admin commands; /deauth <name> takes them away
  /whitelist on|off      only whitelisted players can join
  /whitelist add|remove <name>   (offline names go on a pre-list)
  /whitelist prelist     show the pre-list
  /whitelist clear [prelist]     empty the whitelist (or only the pre-list)
  /copysave <from> <to>  copy one player's character onto another (both
                         online; the second is disconnected to reload it)


WHAT IS SHARED
--------------
Shared with everyone (if one player picks it up, everybody has it):
  abilities (dash, claw, wings, crystal heart, tear, shade cloak...), spells,
  nail arts, the Dream Nail, masks and mask shards, soul vessels and fragments,
  nail upgrades, owned charms, charm notches, keys, Pale Ore, Rancid Eggs,
  relics, maps, map pins and markers, the lantern, the tram pass, the Hunter's
  Journal, Grubfather and Seer rewards, Kingsoul pieces, and the whole world:
  opened doors and shortcuts, levers, broken walls, chests (like the one with the
  City Crest), NPC gifts, defeated bosses, stag stations, tolls...
Personal:
  geo, current health and soul, equipped charms, your bench (respawn point),
  your shade, and where you are.


UNINSTALL
---------
Close the game and double-click Uninstall.bat. It puts the original files back
from the backup. Your saves are not touched.


TROUBLESHOOTING
---------------
* No "Start Multiplayer" button: run "Check Version.bat". If it says the mod is
  not installed, run Install.bat again.
* Friends can't connect: check the IP and port, check that the host allowed
  hollow_knight.exe in Windows Firewall, and see CONNECTING above (Tailscale is
  the most reliable).
* "Username already in use": every player needs a different username.
* Updating to a new co-op package: everyone installs the new one. Progress is
  kept: the host's save slot and your own character carry over.
* Stuttering: this package logs far less and does less work per frame than
  the first one. If someone still stutters, they should send their ModLog.txt.
* Saves and logs are in:
    %USERPROFILE%\AppData\LocalLow\Team Cherry\Hollow Knight
  (user1.dat is save slot 1, and so on). If something goes wrong, send
  ModLog.txt from that folder to whoever set this up.
* HKMP's own settings (username, last address, your player key) are in
  HkmpMod.GlobalSettings.json in that same folder. Keep that file: your player
  key is how the host's world recognises your character.


CREDITS AND LICENSES
--------------------
HKMP by Extremelyd1 and contributors (LGPL-2.1): github.com/Extremelyd1/HKMP
Hollow Knight Modding API by the hk-modding team (MIT): github.com/hk-modding/api
This package contains modified builds of both, for game version @GAMEVERSION@.
The source changes are in the "source" folder, the licenses in "licenses".
Hollow Knight is made by Team Cherry.
