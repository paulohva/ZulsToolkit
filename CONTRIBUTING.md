# Contributing to Zul's Toolkit

Thanks for helping out! Bug reports, ideas and pull requests are all welcome.

## Reporting a bug

Open an issue and include:

- what you did, what you expected, and what happened instead;
- the output of `/zul diag`;
- the full Lua error text, if there was one ([BugSack](https://www.curseforge.com/wow/addons/bugsack) makes this easy).

## Development setup

1. Clone the repository anywhere you like.
2. Link the folder into the game, so `/reload` picks up your changes. From a Command Prompt:

   ```bat
   mklink /J "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\ZulsToolkit" "C:\path\to\your\clone"
   ```

   The link must be called `ZulsToolkit` (the addon's name), whatever your clone's folder is called.

   On macOS, use `ln -s` into `/Applications/World of Warcraft/_forever_/Interface/AddOns/`.

3. Log in, make changes, and type `/reload`.

## Code layout

| File | Purpose |
|---|---|
| `Locales.lua` | Translations: the English text is the key, `ptBR` below |
| `Core.lua` | Namespace, printing, events, saved data, and each addon's state from the game's AddOns API |
| `Collection.lua` | The collection: one data entry per addon, and running its own slash command |
| `Panel.lua` | The `/zul` window |
| `Options.lua` | Options > AddOns > Zul's Toolkit |
| `Minimap.lua` | The minimap button, its menu, the AddOns menu entry, and grouping the collection's minimap buttons |
| `Slash.lua` | `/zul` |
| `Media/Icon.tga` | The addon's icon in the game's AddOns list (64×64, 32-bit TGA) |
| `Media/Portrait.tga` | The `/zul` window's portrait (128×128, the logo at 71% on its own background) |
| `Media/Minimap.tga` | The minimap button's icon (64×64, the logo at 80%: the ring hides the edges) |

## How it works

- **The toolkit never changes the addons of the collection.** It reads their state with the game's
  AddOns API (`C_AddOns`), opens their windows and options by calling their own slash commands
  (`SlashCmdList`), and turns them on or off in this character's AddOns list (on the next `/reload`).
- Adding an addon to the collection: a new entry in `Collection.lua` and its CurseForge slug under
  `optional-dependencies` in `.pkgmeta`.
- **Options pages:** the toolkit makes its options category as it loads and shares it as the global
  `ZulsToolkit_SettingsCategory`. An addon of the collection that has options puts its page under it
  (`Settings.RegisterVerticalLayoutSubcategory`) when the global is there, and on its own otherwise;
  it has `## OptionalDeps: ZulsToolkit` so the toolkit loads first. None of them needs the toolkit.
- If an addon of the collection renames its slash command or the arguments the toolkit passes
  (`options`, `ignored`...), the toolkit says so in the chat instead of failing: update its entry.
- Grouping the minimap buttons sets their alpha to 0 and turns their mouse off; they're never hidden,
  so whether they're shown stays their own addon's setting. Protected frames are never touched.

## Guidelines

- **Indentation:** use tabs in Lua, matching the existing code.
- **Language:** write player-facing text in English as `L["..."]`, and add the translation to the
  `ptBR` block in `Locales.lua`.
- **One change per pull request**, with a short description of what it does and how you tested it
  in game.
- **Changelog:** add a line under *Unreleased* in `CHANGELOG.md`.

## Releasing (maintainers)

1. In the release pull request, move the *Unreleased* changelog entries under a new `## X.Y.Z` heading.
2. Merging it runs `.github/workflows/release.yml`: it builds `ZulsToolkit-vX.Y.Z.zip`
   (without the files listed under `ignore` in `.pkgmeta`, and with `@project-version@` in the `.toc`
   replaced by the version), uploads it to CurseForge with the collection as optional dependencies,
   and creates the GitHub release `vX.Y.Z`. It needs the repository secret `CF_API_KEY` and the
   `X-Curse-Project-ID` line in the `.toc`.

By contributing, you agree that your contributions are licensed under the project's
[MIT License](LICENSE).
