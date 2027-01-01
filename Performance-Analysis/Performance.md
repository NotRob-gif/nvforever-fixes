# What slowed down split-screen driving?

On NVForever 0.9.2, a two-player drive could start near 60 FPS and slow down after several minutes. I tested the [vehicle scripts](../Split-Screen-Vehicles/README.md) separately from the game to answer two questions. How much time did the scripts spend finding other actors? What kept getting slower after I fixed those searches?

## 1. Remove expensive searches from the car scripts

The host used `GetFormRefs` once a second to find the second player. A single search took about 50 ms in my setup. A separate collision check called `IsCompassHostile` for every loaded actor about 12 times a second. Each call rebuilt the hostile list.

I kept a reference to the second player and refreshed it from `GetActorsByProcessingLevel 0` every 4 to 12 seconds. I also switched the collision check to one pass over `GetCompassHostiles`. The guest now searches for the host's car every 1.5 seconds or on an input event.

| Host script time per frame in the simulator | Before | After |
| --- | ---: | ---: |
| Average | 0.65 ms | 0.11 ms |
| Worst observed | 34 ms | 1.7 ms |

The average fell by about **83%**. These numbers cover script execution in the simulator. They cannot predict a player's frame rate. In the game, my estimate for the running car scripts was about 1 ms per frame while driving.

## 2. Check what changes during a drive

I compared two stationary samples at the same spot, with five minutes of driving between them. The number of characters the engine tracked grew almost ninefold.

| Engine counter | Before driving | After five minutes |
| --- | ---: | ---: |
| Tracked characters | 104 | 926 |
| Entities | 11,900 | 15,400 |
| Timed AI work per frame | 0.24 ms | 1.65 ms |
| Main thread per frame | 9.2 ms | 13.2 ms |

The AI timing rose by 1.41 ms while the main thread rose by 4 ms. That makes actor processing worth investigating, but the measurements leave some of the increase unexplained.

## 3. Compare scenery settings on the same road

I used an AMD Ryzen 5 7600X and Radeon RX 9060 XT with a 60 FPS cap, Tale of Two Wastelands and my local mod list.

| Full-detail scenery | Distant objects | Driving FPS | Time below 55 FPS |
| --- | --- | ---: | ---: |
| On | On | 55.3 | 39% |
| Off | On | 58.4 | 6% |

Turning off full-detail scenery helped on that road. On a longer drive with both settings off, the game held about 59 to 60 FPS for the first 12 minutes and then slowed to around 55. I left detailed timing off for that drive, so I kept it out of the comparison table. These were individual runs on one installation.

## Collect a local timing log

The [FPS test launcher](../Diagnostic-Tools/FPS%20test.cmd) enables NVForever's built-in timing output for one launch through Mod Organizer 2 (MO2). It expects a configured MO2 executable named `NVForever`. Close the game and MO2 first. Use a regular Windows Command Prompt in the folder containing the launcher.

1. Replace the example path with the folder containing `ModOrganizer.exe`. The first command only checks that the executable exists.

   ```bat
   "FPS test.cmd" "D:\Games\The Best of Times" --check
   ```

2. Run the second command to launch the game with timing enabled.

   ```bat
   "FPS test.cmd" "D:\Games\The Best of Times"
   ```

3. Load the same save and take a stationary sample. Drive a repeatable route, return to the same spot and compare the main thread, AI time and actor counts in the newest NVForever log. Change one setting per run.
4. Exit both programs and start MO2 normally to return to your usual logging. Review logs for private paths and player details before sharing excerpts.

The launcher sets `NVF_FPS_LOG=5`, `NVF_PLAY_TEST_SAMPLE=10`, `NVF_PLAY_TEST_PROFILE=10` and `NVF_PLAY_TEST_PROFILE_COUNTS=1` for that launch. It leaves the game executable and INI files untouched.

Measurements from December 21–22, 2026. Jacob Borton worked with Claude on the tests and with OpenAI Codex on packaging and documentation.
