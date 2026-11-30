# jankwins: Connect4 in jank (design)

2026-11-30

## Intent

An experiment: port the Clojure Connect4 GUI to jank, the native Clojure dialect, to see how
far jank's alpha can be pushed on a small real program, and end up with a game that looks
better than the Quil version.

## Goals

- Play Connect4 in a window: human (red, moves first) against the computer (cyan), searching
  at depth 3, as in the Quil GUI. Click a column to drop a piece; click anywhere after the game
  ends to play again.
- Look polished: smooth shaded discs, sharp on a Retina display, a proper system font,
  pieces that fall into place, and the winning four highlighted.
- Build to a single native executable, `jankwins`, that starts in under a second.
- Reuse the existing game logic rather than rewriting it.

## Non-goals

- A terminal version (the Clojure CLI stays the terminal version).
- Options for search depth, who moves first, or computer-vs-computer.
- Making the search faster. Depth 3 takes about 0.3 s compiled, which is enough.
- Running on anything but this Mac. Paths to Homebrew libraries are fixed in the build.
- Sound, menus, preferences, an app bundle or icon.

## Anti-goals

- C++ doing the real work. `cpp/raw` is for the few one-line wrappers jank needs (C macros);
  the game, the state handling and the drawing calls are written in jank.
- A game that only works compiled. It must also run from source for quick iteration.

## Constraints

- Homebrew jank 0.1-alpha as installed, driven by the plain `jank` command. lein-jank is not
  used: the installed route for passing library flags through it is unconfirmed, and the plain
  command is the one that was tested.
- SDL3 and cairo from Homebrew, both already installed. Nothing new to install.
- A jank function cannot be handed to C as a callback, and native values (pointers, structs)
  cannot be stored in jank data without boxing. So game state is plain jank data, and native
  handles stay inside the functions that use them.

## Approaches considered

1. **SDL3 + cairo (chosen).** SDL3 provides the window and mouse; cairo draws each frame into
   an image that SDL copies to the window. Best-looking, nothing to install, and a throwaway
   test on this machine already ran it end to end, including a compiled binary. Two libraries
   and a little glue.
2. **raylib.** The route most jank projects take, with an official package and examples. One
   library for everything. Not tried here; needs a newer lein-jank and builds raylib from
   source on first run. Plainer drawing than cairo.
3. **Dear ImGui.** Bindings exist, but it is a toolkit for developer panels, not game boards.

Jonathan picked SDL3 + cairo.

## Design

### Files

```
jankwins/
  Makefile                  make run | make build | make test
  README.md
  src/jankwins/game.jank    board, rules, minimax (copied from connect4/game.clj)
  src/jankwins/ui.jank      game state and how it changes; no native calls
  src/jankwins/draw.jank    draws a state with cairo
  src/jankwins/main.jank    SDL window, event loop, -main
  test/jankwins/...         tests for game and ui, plus a runner
```

### game.jank

`connect4/src/connect4/game.clj` with the namespace renamed. It already runs under jank
unchanged. One addition: `winning-squares`, returning the four board indices of a win, so the
window can highlight them.

### ui.jank (pure)

The state is a map, as in the Quil version: board, current player, winner, hover column,
plus a `:falling` entry while a piece is in the air and the winning squares once there are
any. Functions take a state and return a new one:

- `click` (column, or anywhere when the game is over), `hover` (column or none)
- `tick`: advances a falling piece; when it lands, checks for a win or tie; when it is the
  computer's turn, first marks the state as thinking so one frame can show that, then on the
  next tick runs the search and starts the computer's piece falling
- layout helpers that turn a mouse x into a column

Clicks are ignored while a piece is falling or the computer is thinking, and for the first
0.6 s after a game ends, so a click aimed at the board as the last piece lands cannot wipe
the result before it is seen. The search blocks the
window for its 0.3 s, as it does in the Quil version.

### draw.jank

One function draws a whole state with cairo: board, discs with a light gradient and soft
edge, the falling piece, a faint preview disc in the square where a piece dropped in the hovered
column would land, a ring or glow on the
winning four, and the status line ("Your turn", "Thinking…", "Red wins! Click to play again").
The starting look is the test render from the feasibility check, plus that polish; colours and
sizes are constants at the top of the file, to be tuned once it is on screen.

### main.jank

Opens a 700 × 670 window (100-point cells, 70-point status bar) at the display's pixel
density, so cairo draws at 2× on Retina. Each frame: collect mouse events into `ui` calls,
call `tick`, and if the state changed or a piece is falling, redraw and copy to the window.
Quits on window close, Escape or Cmd-Q.

### Build

`make run` runs from source; `make build` compiles `target/jankwins` with `-O2`; `make test`
runs the tests. All three pass the Homebrew include and library paths and link `SDL3` and
`cairo`.

### Tests

`clojure.test`, which runs under jank. Game: dropping, full columns, wins in all four
directions, tie, `winning-squares`. UI: a click drops in the right column, clicks are ignored
when they should be, a falling piece lands where it should, the computer replies, game-over
click restarts. Drawing and the window are checked by running the game.

## Left to the builder

- Exact colours, gradient, fall speed and win highlight.
- Whether the static board is redrawn every frame or cached (redraw costs 0.6 ms compiled,
  18 ms from source).
- How Retina scaling is wired (`SDL_WINDOW_HIGH_PIXEL_DENSITY` and `cairo_scale` are the
  expected route; this part was not covered by the feasibility test).

## Calls made by Claude, not yet confirmed by Jonathan

- GUI only, same rules and depth as the Quil GUI, no options.
- Added polish: falling animation, hover preview disc, winning-four highlight, Retina
  sharpness.
- Plain `jank` plus a Makefile instead of lein-jank.
- Game logic copied into this project rather than shared with `connect4`.
- Resolved 2026-11-30: Jonathan asked for `jankwins` to be its own git repository, with
  `origin` at github.com/jonathanhuston/jankwins.
