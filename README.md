# Fallout: New Vegas — NVForever Engineering & Contributions

In split screen, pressing **A** to confirm fast travel could also put a player into a parked car. I traced the problem to a button press that reached both the World Map and a vehicle script. NVForever merged my fix along with a separate change that removed a pause before radio playback.

I also adapted seven vehicles from The Frontier for two players. Either player can drive, ride along or take the wheel when the other gets out. The vehicle folder contains two scripts and a technical write-up. The full setup requires additional changes to The Frontier and its assets.

| Explore the project | What you'll find |
| --- | --- |
| [Split-screen vehicles](Split-Screen-Vehicles/README.md) | How the host and guest coordinate steering, passenger movement and driver changes |
| [Troubleshooting guide](Documentation/README.md) | Setup instructions, tested versions and ways to undo changes |
| [Compatibility fixes](Compatibility-Fixes/) | PowerShell helpers, mod scripts, a TTW patch and [13 automated checks](Compatibility-Fixes/Test-Helpers.ps1) |
| [Driving performance](Performance-Analysis/Performance.md) | Script timings, in-game driving tests and what still slowed down |
| [Diagnostic tools](Diagnostic-Tools/) | A Windows launcher for collecting frame timing data through Mod Organizer 2 |

I tested on Windows with [NVForever](https://github.com/Forever-Engine/NVForever) 0.9.2, [Tale of Two Wastelands](https://taleoftwowastelands.com/) (TTW) and Mod Organizer 2 (MO2). Check your version before applying a workaround. Newer builds may already include a fix.

## Fixes merged into NVForever

Both were merged in December 2026 and came out of my report in [#10087](https://github.com/Forever-Engine/NVForever/issues/10087). I wrote them with Claude and OpenAI Codex.

| My pull request | What it changes |
| --- | --- |
| [#10096 · Pause before radio songs](https://github.com/Forever-Engine/NVForever/pull/10096) | Reads an MP3's length from its header when it has one, instead of decoding the whole song first. In a test outside the game, checking 55 real songs took about 0.05 ms each instead of about 220 ms. |
| [#10097 · World Map button press](https://github.com/Forever-Engine/NVForever/pull/10097) | After you confirm fast travel with A, hides that press from mod scripts until you let go. It can no longer also trigger something like getting into a parked car. |

## Reports to NVForever

| My report and diagnosis | Upstream work |
| --- | --- |
| [#9839 · Iron sights drift during early fire](https://github.com/Forever-Engine/NVForever/issues/9839). I reproduced the timing problem, tested a local patch and proposed waiting for the sights to finish rising before saving the pose. | drac38 reproduced the bug and implemented the [merged fix in #9859](https://github.com/Forever-Engine/NVForever/pull/9859). |
| [#9842 · Replacement animations fail to load](https://github.com/Forever-Engine/NVForever/issues/9842). I traced the invisible launcher to exact filename matching and tested a workaround with 238 animation files. | flAMeDev96 implemented the [merged fix in #10028](https://github.com/Forever-Engine/NVForever/pull/10028). |

## Split-screen test results

I play-tested the TTW black-screen workaround, Makarov paths and player 2 camera adjustment on my 0.9.2 setup. I also profiled split-screen driving and tested three vehicle changes. The [fast-travel fix](Split-Screen-Vehicles/README.md#fast-travel-and-controller-input) keeps a menu press from putting a player into a car. The [CPU optimization](Split-Screen-Vehicles/README.md#reducing-cpu-time) cuts repeated actor searches. The [dashboard fix](Split-Screen-Vehicles/README.md#vehicle-movement-and-dashboard) makes the instruments render with compatible textures.

## Find a fix

See the [troubleshooting guide](Documentation/README.md) for installation steps. Keep the sight fix launchers together with their PowerShell script.

| Symptom | Tool or notes |
| --- | --- |
| Player 2 sees a black screen in TTW | [Start quest workaround](Documentation/README.md#split-screen-on-an-existing-ttw-save) |
| Player 2 cannot zoom out with a controller | [Camera save tool](Documentation/README.md#player-2-camera-distance) |
| Makarov variants have missing models | [Model path fix](Documentation/README.md#makarov-model-paths) |
| Wrong animations or invisible rocket launcher | [Copy-AnimNames.ps1](Compatibility-Fixes/Copy-AnimNames.ps1) |
| Monster Mod creatures are missing after a load | [Build-SpawnLists.ps1](Compatibility-Fixes/Build-SpawnLists.ps1) |
| Most ghouls become Tyrants | [Spawn list flags](Compatibility-Fixes/gl_NotRobMoModListFlags.txt) |
| Visible enemies take no hits | [Ghost flag fix](Compatibility-Fixes/gl_NotRobGhostSpawnFix.txt) |
| A radio song causes a hitch | [Convert-RadioSongs.ps1](Compatibility-Fixes/Convert-RadioSongs.ps1) |
| Iron sights stay off center | [Reversible patch for Windows 0.9.2 only](Documentation/README.md#iron-sights) |
| 38 weapons lose poison support | [TTW compatibility plugin](Compatibility-Fixes/NotRob%20TTW%20Patch.esp) |
| Frame rate drops while driving | [FPS test launcher](Diagnostic-Tools/FPS%20test.cmd) and [performance analysis](Performance-Analysis/Performance.md) |

The spawn-list persistence and ghost issues were still present in 0.10.2 when I checked. Later engine code addressed both. The PowerShell helpers target the 0.9.2 setup I tested.

## What isn't here

- **The Frontier's start-up messages:** my patch has one of The Frontier's scripts in it, so I can't post it. To make your own, take the `GetIsLAA` "not 4GB patched" check and the uGridsToLoad warning out of `TFGenericScript`.

There are no game files or other people's mod files here. You need your own copies.

## Credits

The mods belong to the people who made them: Monster Mod and Monster Mod Lite, Another Millenia, CONELRAD 640-1240, Beyond Boulder Dome, A World of Pain, The Frontier, and Tale of Two Wastelands. NVForever is by LootJunkieAzza and its contributors.

**Author:** [NotRob-gif](https://github.com/NotRob-gif) | **AI assistance:** Claude and OpenAI Codex
