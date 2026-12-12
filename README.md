# Zul's Toolkit

A small addon for **WoW: Forever**: a set of five small quality-of-life addons, gathered in one window.

| Addon | What it does | Its command |
|---|---|---|
| **Turn-in Totals** | XP and gold of the quests ready to turn in, above the quest log | `/tit` |
| **Keep Tracking** | Keeps the tracking you choose (Find Herbs, Find Minerals...) on | `/ktr` |
| **DemonGrimoire** | Every demon's spells and ranks, without summoning them | `/dg` |
| **ForeverSurvivalBuffs** | Reminds you of the buffs you're missing | `/fsb` |
| **Refine** | A spellbook button that puts the highest rank of each spell on your bars | `/refine` |

On CurseForge they're the toolkit's optional dependencies: the CurseForge app offers them when you
install the toolkit. Each one is still its own addon and works without the toolkit.

## In the game

- **`/zul`** opens the collection's window: each addon with its version and state (on, off, not
  installed). The check box turns it on or off for this character (on the next `/reload`: a
  **Reload** button shows up), **Open** and **Options** open its window and its options. An addon
  that isn't installed shows dimmed, with a note that the CurseForge app installs it.
- **Shortcuts**: `/zul <addon> ...` is the addon's own command: `/zul ktr options` = `/ktr options`,
  `/zul fsb unlock` = `/fsb unlock`.
- **Minimap button**: left-click opens a bar beside it with an icon for each addon of the collection
  that is on (left-click on an icon opens the addon, right-click its options); right-click opens
  the toolkit's options. Drag it around the minimap. In the game's AddOns menu by the minimap,
  left-click opens the collection's window.
- **Options** (Options > AddOns > Zul's Toolkit, or `/zul options`): show the minimap button,
  **group the collection's minimap buttons** (on by default: their buttons turn invisible and the toolkit's bar
  opens them all; their own settings don't change, so unticking it brings them back), and a button
  to the DemonGrimoire and Refine windows.
- **Other addons**: some addons by other authors can join the toolkit, each chosen by hand under
  Options > AddOns > Zul's Toolkit > Other addons (shown only when one of them is installed). A
  chosen one is in the minimap bar and the collection's window, and its minimap button is grouped
  with the others. Supported for now: EasyRecipe.
- **The collection's options in one place**: Turn-in Totals, Keep Tracking and ForeverSurvivalBuffs
  (from their versions with Zul's Toolkit support) put their options pages under Options > AddOns >
  Zul's Toolkit. Without the toolkit, each keeps its own page as before.

## Commands

| Command | What it does |
|---|---|
| `/zul` | Open the collection's window |
| `/zul list` | Print the collection in the chat: version, state, command or link |
| `/zul <tit\|ktr\|dg\|fsb\|refine> ...` | The same as the addon's own command |
| `/zul options` | Open the toolkit's options |
| `/zul minimap` | Show or hide the minimap button |
| `/zul diag` | What the toolkit sees (for bug reports) |

## Install

Extract the `ZulsToolkit` folder into `World of Warcraft\_forever_\Interface\AddOns\`.

## Languages

English and Português (Brasil).

## License

[MIT](LICENSE)
