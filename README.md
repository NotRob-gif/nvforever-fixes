# NVForever fixes

I troubleshoot [NVForever](https://github.com/LootJunkieAzza/NVForever) in split screen with [Tale of Two Wastelands](https://taleoftwowastelands.com/) (TTW) and Mod Organizer 2 (MO2). These notes and tools come from my Windows setup on NVForever 0.9.2. Check the version before applying a workaround. Newer builds may already include a fix.

## Fixes merged into NVForever

Both were merged in December 2026 and came out of my report in [#10087](https://github.com/LootJunkieAzza/NVForever/issues/10087). I wrote them with Claude and OpenAI Codex.

| My pull request | What it changes |
| --- | --- |
| [#10096 · Pause before radio songs](https://github.com/LootJunkieAzza/NVForever/pull/10096) | Reads an MP3's length from its header when it has one, instead of decoding the whole song first. In a test outside the game, checking 55 real songs took about 0.05 ms each instead of about 220 ms. |
| [#10097 · World Map button press](https://github.com/LootJunkieAzza/NVForever/pull/10097) | After you confirm fast travel with A, hides that press from mod scripts until you let go. It can no longer also trigger something like getting into a parked car. |

## Reports to NVForever

| My report and diagnosis | Upstream work |
| --- | --- |
| [#9839 · Iron sights drift during early fire](https://github.com/LootJunkieAzza/NVForever/issues/9839). I reproduced the timing problem, tested a local patch and proposed waiting for the sights to finish rising before saving the pose. | drac38 reproduced the bug and implemented the [merged fix in #9859](https://github.com/LootJunkieAzza/NVForever/pull/9859). |
| [#9842 · Replacement animations fail to load](https://github.com/LootJunkieAzza/NVForever/issues/9842). I traced the invisible launcher to exact filename matching and tested a workaround with 238 animation files. | flAMeDev96 implemented the [merged fix in #10028](https://github.com/LootJunkieAzza/NVForever/pull/10028). |

## Split-screen test results

I play-tested the TTW black-screen workaround, Makarov paths and player 2 camera adjustment on my 0.9.2 setup. I also profiled split-screen driving and tested three vehicle changes. The [fast-travel fix](https://github.com/NotRob-gif/fnv-split-screen-cars#fast-travel-and-controller-input) keeps a menu press from putting a player into a car. The [CPU optimization](https://github.com/NotRob-gif/fnv-split-screen-cars#reducing-cpu-time) cuts repeated actor searches. The [dashboard fix](https://github.com/NotRob-gif/fnv-split-screen-cars#vehicle-movement-and-dashboard) makes the instruments render with compatible textures.

## Find a fix

| Symptom | Tool or notes |
| --- | --- |
| Player 2 sees a black screen in TTW | [Start quest workaround](#split-screen-on-an-existing-ttw-save) |
| Player 2 cannot zoom out with a controller | [Camera save tool](#player-2-camera-distance) |
| Makarov variants have missing models | [Model path fix](#makarov-model-paths) |
| Wrong animations or invisible rocket launcher | [Copy-AnimNames.ps1](Copy-AnimNames.ps1) |
| Monster Mod creatures are missing after a load | [Build-SpawnLists.ps1](Build-SpawnLists.ps1) |
| Most ghouls become Tyrants | [Spawn list flags](gl_NotRobMoModListFlags.txt) |
| Visible enemies take no hits | [Ghost flag fix](gl_NotRobGhostSpawnFix.txt) |
| A radio song causes a hitch | [Convert-RadioSongs.ps1](Convert-RadioSongs.ps1) |
| Iron sights stay off center | [Reversible patch for Windows 0.9.2 only](#iron-sights) |
| 38 weapons lose poison support | [TTW compatibility plugin](NotRob%20TTW%20Patch.esp) |
| Frame rate drops while driving | [FPS test launcher](FPS%20test.cmd) and [performance analysis](Performance.md) |

The spawn-list persistence and ghost issues were still present in 0.10.2 when I checked. Later engine code addressed both. The newer helpers below target the 0.9.2 setup I tested.

## Split screen on an existing TTW save

Player 2's half stayed black because TTW's opening quest ran over the guest's load screen. Changing the upscaler did not resolve it. I tested the following workaround with an existing campaign, quit completely, restarted through MO2 and confirmed both characters were visible again.

1. Close NVForever and back up both INI files. In the NVForever user data folder, look for `NVForever.ini` and `split/p2-home/NVForever.ini`.
2. For an **existing campaign**, set `sCharGenQuest=001290C2` under `[General]` in both files. This selects an empty quest in place of TTW's introduction.
3. Load the host's save first, add player 2, then use the controller to load the guest's save.

**Before starting a new campaign**, restore the original settings. My TTW start quest was `001FFFF8`. Leaving the empty quest selected skips character creation. Switch back to the workaround only after the new character has a save.

## Player 2 camera distance

The controller had no equivalent to mouse-wheel zoom in my setup. NVForever saves one `engine.distance` value for both driving and walking. I matched the host's view by changing a guest save from 170 to 438.79993.

[New-CameraSave.ps1](New-CameraSave.ps1) writes a **new file**. Close the game and make a backup outside the active saves folder. Use an existing manual save from `split/p2-home/saves`. The example assumes you copied that save to a working folder beside the script. Use PowerShell 7 and run the preview first.

```powershell
./New-CameraSave.ps1 -Source './Manual.nvfsave' -Output './Wide.nvfsave' -Distance 438.79993 -WhatIf
```

Remove `-WhatIf` to create the copy. With the game closed, put the new file in the guest's saves folder under an unused name and load it. To undo, load the original. The tool accepts distances from 60 through 450 in version 1 NVFSAVE files and rejects ambiguous fields. Premade characters are regenerated at startup.

## Makarov model paths

Seven Another Millenia variants looked for meshes under `weapons/MMP/Makarov`. The files were under `weapons/AnotherMil/Makarov` instead. Matching those paths cleared the missing-model warnings. This is separate from the animation fix below.

[Copy-MakarovModels.ps1](Copy-MakarovModels.ps1) reads the seven meshes from your copy of Another Millenia and verifies each copy with SHA-256. Set `-Source` to the mod folder containing `meshes` and `-Output` to a new, separate MO2 mod folder. Close MO2 and run this preview in PowerShell 7 with your own paths.

```powershell
./Copy-MakarovModels.ps1 -Source 'D:/MO2/mods/Another Millenia' -Output 'D:/MO2/mods/Makarov Paths' -WhatIf
```

Remove `-WhatIf` to build the folder. In MO2, enable the new mod and give it higher file priority than Another Millenia. Disable it to undo the fix. The source meshes stay in place.

## Verifying the helpers

Run `pwsh -NoProfile -File ./Test-Helpers.ps1` from this directory. The [13 checks](Test-Helpers.ps1) use synthetic saves and dummy files, including a truncated save, a duplicate field and missing mesh input. On Windows, the generated camera save also matched an earlier adjusted save byte for byte, and all seven models matched the installed fix. The packaged launcher also passed its `--check` path test. These file checks complement the in-game tests of the original changes.

## Monster Mod

For Monster Mod Lite TTW-NV. The two `gl_` files go in `NVSE\plugins\scripts` inside a mod folder.

**Creatures never spawn.** Monster Mod adds its creatures to the spawn lists from the main menu. NVForever loses those changes when a save loads. Files that start with `gl_` run after the load, so I moved the same changes there. They're Monster Mod's own scripts, so `Build-SpawnLists.ps1` makes the files from your copy of `momod.esp`.

**Too many Tyrants.** Monster Mod adds its creatures at higher levels than the game's own, and these lists only pick from the highest level you've reached. From level 9, every ghoul from them was a Ghoul Tyrant with 500 health. The fix changes 166 lists so the old and new creatures mix.

**Enemies that can't be hit.** Some spawn lists have an invisible "no spawn" creature that's marked as a ghost. NVForever could show a real enemy but check your shots against the ghost. The fix takes the ghost mark off. In an engine-level check of one save, the count of unhittable spawns went from 23 of 3,646 to zero. That check did not include a full split-screen playthrough.

### Ghoul Tyrant model optimization

I grouped mesh shapes that used the same textures, material and flags. This left the visible geometry intact and reduced the number of shapes and bone matrices the engine had to process.

| Model data | Original | Optimized |
| --- | ---: | ---: |
| Shapes | 40 | 6 |
| Bone matrices per actor | 135 | 82 |
| Triangles | 13,710 | 13,710 |

The NVForever reader decoded and re-encoded all 102 blocks identically. I compared 25 poses and checked 32 limb combinations. Those tests verified the mesh data. I have no isolated frame-rate measurement for this change. The mesh belongs to Monster Mod and stays out of this repository.

## Weapon animations

NVForever only uses a replacement animation if its file name matches the game's exactly. Another Millenia puts version numbers in the names, like `2hlAim v1.9.kf`, so those get skipped. `Copy-AnimNames.ps1` finds them and copies the right one to the plain name in a new mod folder. I also needed this for the Another Millenia Gun Add-on and Classic Fallout Weapons Remastered.

## Radio stutter

Every time a CONELRAD song started, the game froze for 100 to 183 ms. NVForever was decoding the whole MP3 just to find out how long it was. With an Ogg file it can read the length right away, and it already looks for a `_mono.ogg` next to each song. `Convert-RadioSongs.ps1` makes those. Song changes now take 13 to 18 ms.

## Iron sights

NVForever saves the gun's position while it's still coming up, then lines the sights up on that if you fire early. The patch makes it wait until the gun is all the way up.

It only works on the Windows version of NVForever 0.9.2. Put `sightfix.ps1`, `Apply sight fix.cmd` and `Undo sight fix.cmd` in the folder with `nvforever.exe`, close the game, and run `Apply sight fix.cmd`. It checks the game file first and keeps a backup, and `Undo sight fix.cmd` puts it back. I reported the bug with the source code fix in [NVForever issue #9839](https://github.com/LootJunkieAzza/NVForever/issues/9839). NVForever is GPL-3.0, so this change is too.

## Poisonable weapons

Beyond Boulder Dome replaces TTW's list of weapons you can poison, which drops 38 of them. This plugin merges the lists from TTW, A World of Pain, and Beyond Boulder Dome. It needs all three, including A World of Pain for Fallout 3. Load it last.

## What isn't here

- **The Frontier's start-up messages:** my patch has one of The Frontier's scripts in it, so I can't post it. To make your own, take the `GetIsLAA` "not 4GB patched" check and the uGridsToLoad warning out of `TFGenericScript`.
- **Two-seat cars:** those have [their own repo](https://github.com/NotRob-gif/fnv-split-screen-cars).

There are no game files or other people's mod files here. You need your own copies.

## Credits

The mods belong to the people who made them: Monster Mod and Monster Mod Lite, Another Millenia, CONELRAD 640-1240, Beyond Boulder Dome, A World of Pain, The Frontier, and Tale of Two Wastelands. NVForever is by LootJunkieAzza and its contributors.

**Author:** Jacob Borton | **AI assistance:** Claude and OpenAI Codex
