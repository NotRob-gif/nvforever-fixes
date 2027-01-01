# Two-seat cars in Fallout: New Vegas split screen

[Project overview](../README.md) · [Driving performance](../Performance-Analysis/Performance.md)

Either player can drive one of seven vehicles in [NVForever](https://github.com/Forever-Engine/NVForever) split screen. I adapted [The Frontier](https://www.nexusmods.com/newvegas/mods/68009) for two game instances that share a world but handle their own input. When the driver leaves, the passenger can take the wheel without respawning the car.

The two [scripts in this folder](#files) handle the keys, passenger, driver handoff and control locks. The working setup also needs my local changes to The Frontier's driving scripts, models and dashboard textures. Those assets remain with their original authors. This page covers how I made the pieces work together on **NVForever 0.9.2 with Tale of Two Wastelands**.

## What it does

- Car keys in the Pip-Boy call one of seven cars, put it away, or bring it back to you.
- Either player can get in and drive. The other one can ride along.
- When the driver gets out, the passenger takes the wheel.

## The problem

NVForever is a fan-made rebuild of the New Vegas engine. In split screen it runs two copies of the game. Player 1's copy is the host, and it owns everything in the world, including the car. Player 2's copy is a guest. If a script on the guest moves the car, the host puts it right back.

Mod scripts can't send messages between the two copies either. So player 2's game had no way to know who was driving, and player 1's game had no way to know player 2 wanted to.

## How the two games talk

I used things the game already shares between the copies.

| From | Signal | Meaning |
|---|---|---|
| Player 1's game | The car's lock level is 11 | Player 1 is driving |
| Player 1's game | The car's lock level is 12 | Player 2 is driving |
| Player 2's game | Player 2 floats 30 units up in the middle of the car | Player 2 is taking the wheel or giving it back |

Nobody picks a lock on a car, so the lock level is a free number that both games can see.

The other direction was harder. Player 1's game knows where player 2 is, but it can't see their button presses. That position gives the host a recognizable signal without a new network message.

## Riding along

The car's position only reaches player 2's game about ten times a second, so the real car would look choppy. On the passenger's screen, the script hides it and shows a copy that moves smoothly instead.

## Player 2 driving

Player 2's game handles steering locally and draws the car around the driver. Player 1's game moves the shared vehicle to follow player 2. I tested both roles in split screen, including a session where player 2 drove and I rode along.

## Vehicle movement and dashboard

I play-tested the movement, dashboard, fast-travel behavior and CPU changes in my 0.9.2 installation. The timings below identify which measurements came from simulation.

In my first test, the car's wheels could not detect the ground and applying velocity to the vehicle did nothing. Moving the player by repeatedly teleporting them triggered loading screens. I made the driver's body carry the motion instead.

1. The driving script applies velocity to the player and hides the player model. It updates the car's position and angle to follow the driver.
2. Ground checks at the front, back and sides set the slope of the car. The passenger sees a smoothed copy between network updates.
3. I converted **14 dashboard images** stored as PNG data under DDS filenames into actual DDS textures. I moved the speedometer up to leave room for the AP and ammo displays.

I kept the compass and health bar visible by clearing movement flags each frame. Disabling the whole movement control group had hidden both. This version leaves out fuel consumption, car damage and companion teleporting.

## Fast travel and controller input

The same A press that confirmed a map destination could also tell the script to enter a parked vehicle. After the game moved the player, the old script tried to pull them back to the car.

| Situation | How I handled it |
| --- | --- |
| A player confirms a menu or uses the Pip-Boy | Ignore that press for vehicle entry and exit. |
| The car is put away or more than 900 units away during entry | Cancel the pending entry. |
| A driver travels to another area | Move the vehicle to the driver's destination, including across worldspaces. |

I tested on-foot and in-car travel in a script simulator at 30, 60 and 144 FPS. An in-game trip to Freeside's North Gate also brought the car along without a script error.

## Reducing CPU time

I replaced a repeated world search with a cached reference to the second player and a shorter search through active actors. Collision checks now read the hostile list once per pass. In the two-player simulator, average host script time fell from **0.65 to 0.11 ms per frame** and the worst observed frame went from **34 to 1.7 ms**.

The game still slowed down on long drives. I used a separate [MO2 timing launcher and three driving tests](../Performance-Analysis/Performance.md) to compare script cost, actor counts and scenery settings.

## Frame timing

The car shook against the camera because `GetSecondsPassed` advanced in 1/64-second steps. Using `GameGetSecondsPassed` in both scripts gave the movement and camera calculations the same frame time.

## Files

- [`NFCarMateScript.txt`](NFCarMateScript.txt): the keys, riding, player 2 driving, and handing over the wheel
- [`NFCarHoldFn.txt`](NFCarHoldFn.txt): stops the player from fighting or crouching in the car

The fast-travel changes span `NFCarMateScript` and my local overrides of `TFDCController` and `TFDCDrive`. I tested this setup on 0.9.2 only. For player 2 camera distance and the TTW black screen, see [NVForever fixes](../Documentation/README.md#split-screen-on-an-existing-ttw-save).

## Credits

- **The Frontier's team** made the cars.
- **NVForever** is by LootJunkieAzza and its contributors.

**Author:** [NotRob-gif](https://github.com/NotRob-gif) | **AI assistance:** Claude for development and testing, OpenAI Codex for documentation
