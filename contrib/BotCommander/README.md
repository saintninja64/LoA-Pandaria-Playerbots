# Bot Commander (experimental)

> **Experimental:** this addon is new and has only had light testing. Expect rough edges in the layout and
> behaviour, and report problems (with any Lua error text) so they can be fixed.

A control panel for the playerbots in this server, for the Mists of Pandaria 5.4.8 client (interface 50400).
It only sends chat commands the server already understands, so it needs no extra server setup beyond this
repository's worldserver.

## Install

Copy the `BotCommander` folder into `World of Warcraft\Interface\AddOns\` on the computer you play from, then
click the Bot Commander button on the minimap (or type `/botc`) to open or close the panel.

The minimap button: left-click opens or closes the panel, right-click opens the Saved bots panel, and dragging
moves it around the minimap (its place is remembered). `/botc minimap` hides or shows the button.

**Compact mode** keeps the panel small for an encounter: it shows only the group orders and each bot's
Follow/Stay, and hides adding bots, Spec, Level, Save, remove and the Saved bots panel. Switch with the
Compact/Full button at the top left of the panel, Shift-click on the minimap button, or `/botc compact` and
`/botc full`. The mode is remembered between sessions.

## What it does

- **Add a bot by class**: one button per class (`.playerbots bot addclass <class>`).
- **Add or remove by name**: `.playerbots bot add|remove <name>`.
- **Orders to the whole group** (party/raid chat): Follow, Stay, Attack, Tank, Max DPS, Flee, Summon, Revive.
- **Per group member**:
  - Spec: pick a specialization or auto-pick talents (`talents spec <name>` whisper).
  - Follow / Stay.
  - Level: bring the bot to your level with gear near your gear score, keeping its spec
    (`.playerbots bot init=auto <name>`). This replaces its gear, empties its bags and resets its quests and
    professions, so be careful with your own alt characters.
  - Save: add the bot to your friends list and the Saved bots panel.
  - X: log the bot out.
- **Level all / Remove all**: the same for every bot in the group.
- **Saved bots panel**: Call (log the bot back in to your group) or Forget each saved bot.

## Known limits

- The group list shows at most 10 members.
- Group orders show up in your party/raid chat (instance chat in a dungeon finder group), and bots answer with
  whispers.
- In a dungeon finder group, Level and X act on the random bots you were matched with: Level re-gears them and X
  logs them out of your dungeon.
