# Hippos Gone Wild

An original maze-chase game written in [Loup](https://github.com/code-craft-ai-company/loup), running on Loup's
Win32 game backend.

Hattie the hippo munches her way round the watering-hole maze while four game wardens try to catch her:

- **CHIEF** chases her straight on.
- **TRACKER** follows the trail she leaves.
- **ROOKIE** wanders half the time.
- **GUARD** defends the nearest mango.

A golden mango gives her poop power. Space lifts her tail and fires behind her, and a warden who is hit slips and is
carried back to the pen (200, 400, 800, then 1600 points). A melon bonus turns up now and then. When she clears a stage,
she dances.

## Controls

| Key | Action |
|---|---|
| Arrows or W A S D | Move |
| Space | Fire (during poop power) |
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
- `src/hippos/arcade.loup`: the screen and sound. A 224 × 256 framebuffer with a 5 × 7 font, scaled into the window,
  and a small synthesiser for the sound effects.
