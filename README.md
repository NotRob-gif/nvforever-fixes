# NVForever fixes

Fixes I made for a heavily modded Fallout: New Vegas and [Tale of Two Wastelands](https://taleoftwowastelands.com/) setup that runs on [NVForever](https://github.com/LootJunkieAzza/NVForever), a fan-made rebuild of the New Vegas engine. I play it in split screen with all of these on.

| Problem | Fix | Still needed in 0.10.2? |
|---|---|---|
| Monster Mod's creatures never spawn | `Build-SpawnLists.ps1` | Yes |
| Almost every ghoul turns into a Ghoul Tyrant | `gl_NotRobMoModListFlags.txt` | Yes |
| Some enemies can't be hit | `gl_NotRobGhostSpawnFix.txt` | Yes |
| Invisible rocket launcher, wrong weapon animations | `Copy-AnimNames.ps1` | Yes |
| The game stutters when a radio song starts | `Convert-RadioSongs.ps1` | Yes |
| Iron sights sit off center if you shoot too soon | `sightfix.ps1` | Yes, but this patch only fits 0.9.2 |
| 38 weapons can't be poisoned with Beyond Boulder Dome on | `NotRob TTW Patch.esp` | Yes |

I made these on 0.9.2. The first and third problems are already fixed in NVForever's newer code, so the release after 0.10.2 may not need them.

## Monster Mod

For Monster Mod Lite TTW-NV. The two `gl_` files go in `NVSE\plugins\scripts` inside a mod folder.

**Creatures never spawn.** Monster Mod adds its creatures to the spawn lists from the main menu. NVForever loses those changes when a save loads. Files that start with `gl_` run after the load, so I moved the same changes there. They're Monster Mod's own scripts, so `Build-SpawnLists.ps1` makes the files from your copy of `momod.esp`.

**Too many Tyrants.** Monster Mod adds its creatures at higher levels than the game's own, and these lists only pick from the highest level you've reached. From level 9, every ghoul from them was a Ghoul Tyrant with 500 health. The fix changes 166 lists so the old and new creatures mix.

**Enemies that can't be hit.** Some spawn lists have an invisible "no spawn" creature that's marked as a ghost. NVForever could show a real enemy but check your shots against the ghost. The fix takes the ghost mark off. In one of my saves, 23 of 3,646 spawns couldn't be hit before, and 0 after.

## Weapon animations

NVForever only uses a replacement animation if its file name matches the game's exactly. Another Millenia puts version numbers in the names, like `2hlAim v1.9.kf`, so those get skipped. `Copy-AnimNames.ps1` finds them and copies the right one to the plain name in a new mod folder. I also needed this for the Another Millenia Gun Add-on and Classic Fallout Weapons Remastered.

## Radio stutter

Every time a CONELRAD song started, the game froze for 100 to 183 ms. NVForever was decoding the whole MP3 just to find out how long it was. With an Ogg file it can read the length right away, and it already looks for a `_mono.ogg` next to each song. `Convert-RadioSongs.ps1` makes those. Song changes now take 13 to 18 ms.

## Iron sights

NVForever saves the gun's position while it's still coming up, then lines the sights up on that if you fire early. The patch makes it wait until the gun is all the way up.

It only works on the Windows version of NVForever 0.9.2. Put `sightfix.ps1` and both `.cmd` files in the folder with `nvforever.exe`, close the game, and run `Apply sight fix.cmd`. It checks the game file first and keeps a backup, and `Undo sight fix.cmd` puts it back. I reported the bug with the source code fix in [NVForever issue #9839](https://github.com/LootJunkieAzza/NVForever/issues/9839). NVForever is GPL-3.0, so this change is too.

## Poisonable weapons

Beyond Boulder Dome replaces TTW's list of weapons you can poison, which drops 38 of them. This plugin merges the lists from TTW, A World of Pain, and Beyond Boulder Dome. It needs all three, including A World of Pain for Fallout 3. Load it last.

## What isn't here

- **The Frontier's start-up messages:** my patch has one of The Frontier's scripts in it, so I can't post it. To make your own, take the `GetIsLAA` "not 4GB patched" check and the uGridsToLoad warning out of `TFGenericScript`.
- **A lighter Ghoul Tyrant:** I merged the model's 40 parts into 6 so it's easier on the GPU, but it's still Monster Mod's model.
- **Two-seat cars:** those have [their own repo](https://github.com/NotRob-gif/fnv-split-screen-cars).

There are no game files or other people's mod files here. You need your own copies.

## Credits

The mods belong to the people who made them: Monster Mod and Monster Mod Lite, Another Millenia, CONELRAD 640-1240, Beyond Boulder Dome, A World of Pain, The Frontier, and Tale of Two Wastelands. NVForever is by LootJunkieAzza and its contributors.

Made by Jacob Borton with assistance from Claude.
