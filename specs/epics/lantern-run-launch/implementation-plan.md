# lantern-run-launch — implementation plan

Milestones land in order. Each task is one pull request. A milestone is marked
✅ here when its "done when" list is true, and recorded in
`IMPLEMENTATION-STATUS.md`.

## LR0 — the spec

This doc set, merged to `main`.

**Done when**
- the five documents are on `main`

## LR1 — download and play on desktop

Two tasks:
- **LR-2**: the game (the Godot project with Kenney assets, credits and version)
  and `tooling/game/export.sh`.
- **LR-3**: `tooling/game/publish.sh`, the site's home, download and credits
  pages, and the first `v0.1.0` release.

Each PR that changes the game carries a `preview-pr-<n>` build comment.

**Done when**
- `tooling/game/export.sh` produces Windows, Linux and macOS zips from a clean checkout on the developer's machine
- the Linux build starts headless and runs the title scene without errors; the title screen shows the version
- the game's Credits screen and the site's `/credits` page credit Kenney with a link to kenney.nl
- the prod `/download` page lists Windows, Linux and macOS zips with version and size, and each link downloads
- every LR1 PR that changes the game has a comment with that PR's three build links

## LR2 — play in the browser (later)

A single-threaded web export, served from the site's static assets if it fits
under Workers' 25 MiB per-file limit, or else from a 2D-only engine build.

**Done when**
- the prod home page's Play button starts the game in current Chrome and Firefox
- each game PR's comment also links a playable browser build

## Sequencing note

LR-3 needs LR-2's export script and a game to publish. LR2 waits on the owner
saying go, after playing LR1.
