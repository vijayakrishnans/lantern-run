# Epic: lantern-run-launch (LR)

**Lantern Run is a small, original one-button 2D game for players on Windows,
Linux and macOS, built in Godot 4.7.2 with Kenney's free (CC0) art and sound.
Today the repository holds only the Astro site from the baseline. This epic
makes the game: one button to jump, a lantern that dims unless you collect
fireflies, and a score for how far you got. It also turns the site into the
place players download it. The design idea that keeps it small is that Godot
runs on the developer's machine: one script exports all three desktop builds
and publishes them as GitHub Release assets. The Cloudflare site only lists
them, and every pull request gets its own builds that the owner plays before
approving.**

Players get a download page with one zip per operating system, the version and
the size. The owner gets a playable build of every change before it merges,
without installing Godot or reading code. Kenney is credited in the game and on
the site.

## Status

| Field | Value |
|-------|-------|
| Status | In progress |
| Cluster | **LR** (LR0–LR2) |
| Owner(s) | `game/` (the Godot project) · `tooling/game/` (export + publish scripts) · `apps/web` (the site, component `default/lantern-run/web`) |
| Builds on | `astro-boilerplate baseline-v7`: the Astro site on Workers + Static Assets, its stage/prod lanes and smoke |
| Changes | Adds a Godot project and two local scripts, and replaces the boilerplate's sample pages with the game's home, download and credits pages. CI and the deploy shape are untouched. |
| Decisions locked | (1) Godot runs locally, not in CI. (2) Builds are GitHub Release assets on the public repo, not R2. (3) Kenney CC0 assets only, credited on screen and on the site. (4) Desktop first; browser play is LR2. |
| Gate | LR1 is the first player-visible change. |
| Shipped as | |

## Read order

1. `design.md`: the game, the build pipeline, the site, what is out of scope
2. `implementation-plan.md`: the milestones and what "done" means for each
3. `risks-and-open-questions.md`: what could go wrong and what was decided
4. `IMPLEMENTATION-STATUS.md`: what actually shipped (kept distinct from intent)
5. `BACKLOG.md` and `GAPS.md`: what is still to build, and what was not done and why

## Milestones at a glance

| Milestone | What it lands | Done when |
|---|---|---|
| LR0 — the spec | this doc set | merged to `main` |
| LR1 — download and play on desktop | the game, local export + publish, download page, per-PR builds | the prod download page lists Windows, Linux and macOS zips that run |
| LR2 — play in the browser (later) | a web export served by the site | the prod home page's Play button runs the game in Chrome and Firefox |
