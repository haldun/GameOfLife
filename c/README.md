# GameOfLife (C port)

A C11 port of the Swift/raylib Game of Life, using the same [raylib](https://www.raylib.com/) API.

![Screenshot of the simulation mid-run](docs/screenshot.png)

## Layout

- `src/grid.h` — generic `Grid` (flat array-backed) + `Cell` enum, mirroring `Sources/GameOfLife/Game.swift`'s `Grid<T>`
- `src/patterns.h` / `src/patterns.c` — classic pattern data (glider gun, pulsar, spaceships, ...) and `PlacePattern`
- `src/main.c` — window setup, input handling, simulation step, and rendering
- `raylib-6.0_linux/` — vendored raylib 6.0 static lib + headers for Linux (used to build/test this port in this environment)
- `raylib-6.0_macos/` (repo root) — vendored raylib for macOS, reused by the Makefile's Darwin branch

## Build & run

```sh
cd c
make        # builds ./GameOfLife (auto-detects macOS vs Linux)
make run    # build + run
```

On Linux, linking against the vendored static lib additionally requires the system
OpenGL/X11 runtime libraries (`libGL`, `libX11`) to be present (dev headers not required,
just the shared objects used by the linker/loader).

## Controls

Same as the Swift version: `Space` pause/resume, `R` randomize, `G` Gosper glider gun,
`1`-`9`/`0` load pulsar/pentadecathlon/R-pentomino/acorn/diehard/LWSS/MWSS/HWSS/Simkin
gun/toad, `B` beacon.
