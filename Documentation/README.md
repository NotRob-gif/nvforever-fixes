# NVForever troubleshooting guide

[Project overview](../README.md) · [Find a fix](../README.md#find-a-fix) · [Vehicle setup](../Split-Screen-Vehicles/README.md)

I tested these steps on Windows with NVForever 0.9.2, Tale of Two Wastelands (TTW) and Mod Organizer 2 (MO2). Check your engine version first and back up your saves and configuration. Run the PowerShell examples from [Compatibility-Fixes](../Compatibility-Fixes/) using PowerShell 7.

## Split screen on an existing TTW save

Player 2's half stayed black because TTW's opening quest ran over the guest's load screen. Changing the upscaler did not resolve it. I tested the following workaround with an existing campaign, quit completely, restarted through MO2 and confirmed both characters were visible again.

1. Close NVForever and back up both INI files. In the NVForever user data folder, look for `NVForever.ini` and `split/p2-home/NVForever.ini`.
2. For an **existing campaign**, set `sCharGenQuest=001290C2` under `[General]` in both files. This selects an empty quest in place of TTW's introduction.
3. Load the host's save first, add player 2, then use the controller to load the guest's save.

**Before starting a new campaign**, restore the original settings. My TTW start quest was `001FFFF8`. Leaving the empty quest selected skips character creation. Switch back to the workaround only after the new character has a save.

## Player 2 camera distance

The controller had no equivalent to mouse-wheel zoom in my setup. NVForever saves one `engine.distance` value for both driving and walking. I matched the host's view by changing a guest save from 170 to 438.79993.

[New-CameraSave.ps1](../Compatibility-Fixes/New-CameraSave.ps1) writes a **new file**. Close the game and make a backup outside the active saves folder. Use an existing manual save from `split/p2-home/saves`. The example assumes you copied that save to a working folder beside the script. Use PowerShell 7 and run the preview first.

```powershell
./New-CameraSave.ps1 -Source './Manual.nvfsave' -Output './Wide.nvfsave' -Distance 438.79993 -WhatIf
```

Remove `-WhatIf` to create the copy. With the game closed, put the new file in the guest's saves folder under an unused name and load it. To undo, load the original. The tool accepts distances from 60 through 450 in version 1 NVFSAVE files and rejects ambiguous fields. Premade characters are regenerated at startup.

## Makarov model paths

Seven Another Millenia variants looked for meshes under `weapons/MMP/Makarov`. The files were under `weapons/AnotherMil/Makarov` instead. Matching those paths cleared the missing-model warnings. This is separate from the animation fix below.

[Copy-MakarovModels.ps1](../Compatibility-Fixes/Copy-MakarovModels.ps1) reads the seven meshes from your copy of Another Millenia and verifies each copy with SHA-256. Set `-Source` to the mod folder containing `meshes` and `-Output` to a new, separate MO2 mod folder. Close MO2 and run this preview in PowerShell 7 with your own paths.

```powershell
./Copy-MakarovModels.ps1 -Source 'D:/MO2/mods/Another Millenia' -Output 'D:/MO2/mods/Makarov Paths' -WhatIf
```

Remove `-WhatIf` to build the folder. In MO2, enable the new mod and give it higher file priority than Another Millenia. Disable it to undo the fix. The source meshes stay in place.

## Verifying the helpers

Run `pwsh -NoProfile -File ./Test-Helpers.ps1` from the [Compatibility-Fixes folder](../Compatibility-Fixes/). The [13 checks](../Compatibility-Fixes/Test-Helpers.ps1) use synthetic saves and dummy files, including a truncated save, a duplicate field and missing mesh input. On Windows, the generated camera save also matched an earlier adjusted save byte for byte, and all seven models matched the installed fix. The packaged launcher also passed its `--check` path test. These file checks complement the in-game tests of the original changes.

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

It only works on the Windows version of NVForever 0.9.2. From [Compatibility-Fixes](../Compatibility-Fixes/), put `sightfix.ps1`, `Apply sight fix.cmd` and `Undo sight fix.cmd` in the folder with `nvforever.exe`, close the game, and run `Apply sight fix.cmd`. It checks the game file first and keeps a backup, and `Undo sight fix.cmd` puts it back. I reported the bug with the source code fix in [NVForever issue #9839](https://github.com/Forever-Engine/NVForever/issues/9839). NVForever is GPL-3.0, so this change is too.

## Poisonable weapons

Beyond Boulder Dome replaces TTW's list of weapons you can poison, which drops 38 of them. This plugin merges the lists from TTW, A World of Pain, and Beyond Boulder Dome. It needs all three, including A World of Pain for Fallout 3. Load it last.
