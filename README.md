# Spectator List

[![Release](https://img.shields.io/github/v/release/Ayrton09/spectator-list?label=release&color=blue)](https://github.com/Ayrton09/spectator-list/releases/latest)
[![Compile](https://github.com/Ayrton09/spectator-list/actions/workflows/compile.yml/badge.svg)](https://github.com/Ayrton09/spectator-list/actions/workflows/compile.yml)
![SourceMod](https://img.shields.io/badge/SourceMod-1.12%2B-orange)
![Game](https://img.shields.io/badge/game-any%20Source%20game-orange)
[![License](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)

Shows who is spectating you. Alive players see the list of people watching them, and dead players or spectators see who else is watching the same player. Based on the original Spectator List by GoD-Tony.

**[Download the latest release](https://github.com/Ayrton09/spectator-list/releases/latest)** · [Installation](#installation) · [ConVars](#convars) · [Command](#command) · [Admin overrides](#admin-overrides) · [Translations](#translations)

---

## Features

- List of spectators in the box on the right side of the screen, updated every second.
- Only players watching in first or third person are listed. SourceTV, Replay and free look are left out.
- Each player turns the list on or off with `!speclist` or from the `!settings` menu, and the choice is saved with clientprefs across map changes and reconnects.
- Optional admin-only mode.
- Optional hiding of admins from the list of non-admin players. Admins still see each other.
- Every player reads the messages in their own game language: English, Spanish, Portuguese, Russian, German, French, Italian, Polish, Turkish and Chinese (Simplified).
- Never erases the key hints of other plugins: it only clears its own text, once.
- Safe to load or reload with players on the server.

## Requirements

- SourceMod 1.12 or newer, with the `clientprefs` extension that comes with SourceMod.
- Any Source game. Not tested on CS:GO and DoD:S, but it should work the same there. See [Other games](#other-games).

## Installation

1. Download `speclist-X.Y.Z.zip` from the [latest release](https://github.com/Ayrton09/spectator-list/releases/latest).
2. Extract it into the game folder (for example `cstrike/`, `csgo/`, `tf/` or `dod/`).
3. Restart the server or change the map.

Installed files:

```text
addons/sourcemod/plugins/speclist.smx
addons/sourcemod/scripting/speclist.sp
addons/sourcemod/translations/speclist.phrases.txt
```

The translation file is required: without it the plugin does not load.

## ConVars

| ConVar | Default | Description |
| --- | --- | --- |
| `sm_speclist_enabled` | `1` | `1` shows the list by default to players who never chose, `0` hides it. |
| `sm_speclist_allowed` | `1` | `1` lets players turn the list on with `!speclist` when it is off by default. |
| `sm_speclist_adminonly` | `0` | `1` lets only admins use the plugin. |
| `sm_speclist_hideadmins` | `0` | `1` hides admins from the list of non-admin players. |
| `sm_speclist_version` | | Plugin version, read only. |

ConVars are written to `cfg/sourcemod/plugin.speclist.cfg` on first run. A server that already has that file keeps it as it is: add new ConVars to it by hand, or delete it so it is generated again.

- A player's saved choice always wins over `sm_speclist_enabled`. Changing that ConVar only affects players who never chose.
- With `sm_speclist_enabled 0` and `sm_speclist_allowed 0` nobody sees the list, whatever they saved.

## Command

| Command | Description |
| --- | --- |
| `sm_speclist` / `!speclist` | Turns the list on or off for you. The choice is saved. |

The same option is in the `!settings` menu as "Spectator List".

## Admin overrides

Both checks use the Generic flag (`b`) by default. Change them in `configs/admin_overrides.cfg`:

```text
"sm_speclist_admin"   "b"   // Who can use the plugin when sm_speclist_adminonly is 1
"sm_speclist_hidden"  "b"   // Who is hidden by sm_speclist_hideadmins, and who still sees hidden admins
```

## Translations

Messages live in `addons/sourcemod/translations/speclist.phrases.txt` and can be edited freely.

| Code | Language |
| --- | --- |
| `en` | English |
| `es` | Spanish |
| `pt` | Portuguese (Brazil) |
| `ru` | Russian |
| `de` | German |
| `fr` | French |
| `it` | Italian |
| `pl` | Polish |
| `tr` | Turkish |
| `chi` | Chinese (Simplified) |

Each player gets the language their game is set to. When that language is missing, SourceMod uses the server language (`ServerLang` in `configs/core.cfg`), then English. To add a language, add a line with its code from `configs/languages.cfg` to every phrase. Reload the file with `sm_reload_translations`.

The list fits about 250 bytes, so long lists stop at the last name that fits whole.

## Other games

The plugin works on any Source game. The list is drawn with the `KeyHintText` user message, in the box on the right side of the screen. On a game that does not have that message, the plugin falls back to the hint text at the bottom center of the screen instead of logging errors.

CS:GO and DoD:S are not tested, but the plugin should work the same there.

## Building

```text
spcomp -i <sourcemod>/addons/sourcemod/scripting/include addons/sourcemod/scripting/speclist.sp
```

Every push is compiled by GitHub Actions against the latest SourceMod 1.12 build with warnings treated as errors.

## Credits

- GoD-Tony, author of the original Spectator List.

## License

Released under the GNU General Public License v3.0 or later. See [LICENSE](LICENSE).
