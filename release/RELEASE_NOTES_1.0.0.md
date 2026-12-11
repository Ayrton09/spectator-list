# Spectator List 1.0.0

Shows who is spectating you, in the box on the right side of the screen. Based on the original Spectator List by GoD-Tony.

## Install

Extract `speclist-1.0.0.zip` into the game folder (for example `cstrike/`, `csgo/`, `tf/` or `dod/`) and restart the server or change the map. The translation file is required.

## Included Files

```text
addons/sourcemod/plugins/speclist.smx
addons/sourcemod/scripting/speclist.sp
addons/sourcemod/translations/speclist.phrases.txt
```

## Features

- Alive players see who is watching them; dead players and spectators see who else is watching the same player.
- Only players watching in first or third person are listed. SourceTV, Replay and free look are left out.
- `!speclist` and the `!settings` menu turn the list on or off, and the choice is saved with clientprefs.
- Optional admin-only mode (`sm_speclist_adminonly`) and optional hiding of admins from non-admin players (`sm_speclist_hideadmins`).
- Translated into English, Spanish, Portuguese, Russian, German, French, Italian, Polish, Turkish and Chinese (Simplified).
- Works on any Source game. On games without `KeyHintText` the list falls back to the hint text at the bottom center of the screen.

## Notes

- Requires SourceMod 1.12 or newer with the `clientprefs` extension.
- Built against SourceMod 1.12.0-git7264.
- Not tested on CS:GO and DoD:S, but it should work the same there.
- If the server already has `cfg/sourcemod/plugin.speclist.cfg` from the original plugin, add `sm_speclist_hideadmins` to it by hand or delete it so it is generated again.
