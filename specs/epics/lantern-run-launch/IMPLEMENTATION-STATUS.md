# lantern-run-launch (LR) — Implementation status

As-built ≠ intent. This file records what actually shipped, and every place
the code departed from `design.md`.

| Milestone | State | PR |
|---|---|---|
| LR0 — the spec | ✅ merged | #3 |
| LR1 — download and play on desktop | in progress: LR-2 the game | #4 |
| LR2 — play in the browser | | |

## Departures from the design

### One scene, not four (LR-2)
The design listed `scenes/` for title, run, game over and credits. As built,
there is one `main.tscn`, and `scripts/main.gd` builds each screen in code.
That gives fewer files to keep in sync, and there are no hand-edited `.tscn`
layouts to break.

### Fireflies wear Kenney's coin (LR-2)
Pixel Platformer has no firefly, so a firefly is the pack's spinning coin
(tiles 151 and 152), scaled down, with its own small warm light.

### Assets from OpenGameArt (LR-2)
These are the same Kenney CC0 packs, but downloaded from Kenney's OpenGameArt
uploads, because kenney.nl's download link refuses scripted requests (GAPS G3).
Sounds come from Kenney's Digital SFX set, not the newer "Digital Audio" pack.
