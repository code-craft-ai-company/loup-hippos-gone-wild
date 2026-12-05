# Hippos Gone Wild

An original maze-chase game written in [Loup](https://github.com/code-craft-ai-company/loup), running on Loup's
Win32 game backend.

<p align="center">
  <img src="docs/screenshots/title.png" width="260" alt="The title screen: Hattie and the four game wardens">
  <img src="docs/screenshots/maze.png" width="260" alt="Hattie in the maze, with the wardens leaving the pen and the portals at the tunnel ends">
  <img src="docs/screenshots/portal.png" width="260" alt="The portal's title card for Hog Cycle">
</p>

Hattie the hippo munches her way round the watering-hole maze while four game wardens try to catch her:

- **CHIEF** chases her straight on.
- **TRACKER** follows the trail she leaves.
- **ROOKIE** wanders half the time.
- **GUARD** defends the nearest mango.

A golden mango gives her poop power. Space lifts her tail and fires behind her, and a warden who is hit slips and is
carried back to the pen (200, 400, 800, then 1600 points). A melon bonus turns up now and then. When she clears a stage,
she dances.

## Where does she go when she leaves the screen?

The age-old question, answered. The side tunnels are portals. When Hattie runs out of one, she is pulled into a bonus
game, and she has to win it to come out of the far tunnel. If she loses, the portal bounces her back out the way she
came (she keeps her lives). The bonus games come round in turn and get harder with the stage:

| Key | Bonus game | |
|---|---|---|
| 1 | **Hog Cycle** | Hattie rides a scooter-bike round a savanna arena. Every bike's trail is a wall: make the warden bikers crash, or outlast them for 40 seconds. |
| 2 | **Mud Blaster** | From a melon patch at sunrise, she blasts a flock of crop-raiding weavers and hornbills that swoop down at her. |
| 3 | **Rhino Rampage** | A grumpy rhino kicks logs and coconuts down a cliff of rock ledges and rope ladders. Climb to the top and knock him off. |
| 4 | **Mango Grove** | A caterpillar winds down through the tree stumps; every hit splits it. Splat every segment. |
| 5 | **Watering Hole Dash** | Cross the safari road, then the river on logs and crocodile backs (hippos can't really swim), and fill all five mud wallows. |

Press 1 to 5 on the title screen to practise one.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/hog-cycle.png" width="260" alt="Hog Cycle"><br><b>Hog Cycle</b></td>
    <td align="center"><img src="docs/screenshots/mud-blaster.png" width="260" alt="Mud Blaster"><br><b>Mud Blaster</b></td>
    <td align="center"><img src="docs/screenshots/rhino-rampage.png" width="260" alt="Rhino Rampage: the rhino tumbles off the cliff"><br><b>Rhino Rampage</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/mango-grove.png" width="260" alt="Mango Grove"><br><b>Mango Grove</b></td>
    <td align="center"><img src="docs/screenshots/watering-hole-dash.png" width="260" alt="Watering Hole Dash"><br><b>Watering Hole Dash</b></td>
    <td></td>
  </tr>
</table>

## Controls

| Key | Action |
|---|---|
| Arrows or W A S D | Move |
| Space | Fire (poop power in the maze; fire or jump in the bonus games) |
| P | Pause |
| Enter | Start |
| Esc | Quit |

## Building (Windows)

You need:

- A Loup checkout carrying the `loup.ui` Win32 backend and the `loup.game` packages (the `game-engine` branch, with
  [loup#2509](https://github.com/code-craft-ai-company/loup/pull/2509) for the close fix).
- That checkout's self-hosted toolchain in `target/toolchain` (`packaging/windows/build-toolchain.ps1`).
- [llvm-mingw](https://github.com/mstorsjo/llvm-mingw), either on `PATH` or installed under
  `%LOCALAPPDATA%\Programs`.

From Git Bash:

```bash
LOUP_ROOT=C:/Users/me/repos/loup ./build.sh
./target/hippos-gone-wild.exe
```

Give `LOUP_ROOT` as a Windows-style path (`C:/...`): a `/c/...` path in `LOUPPATH` is not found.
Set `LOUP_TOOLCHAIN` if the toolchain is somewhere else.

## Layout

- `src/main.lphc`: the game (maze, Hattie, wardens, scoring, stages, the dance).
- `src/hippos/bonus.loup`: what the bonus games share: the keys, sound requests, result codes, palette and helpers.
- `src/hippos/cycle.loup`, `blaster.loup`, `rhino.loup`, `grove.loup`, `dash.loup`: the five bonus games.
- `src/hippos/arcade.loup`: the screen and sound. A 224 × 256 framebuffer with a 5 × 7 font, scaled into the window,
  and a small synthesiser for the sound effects.
