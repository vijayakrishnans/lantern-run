# lantern-run-launch — design

## 1. The game

Lantern Run is an endless side-scroller at night. The runner moves right on its
own, and **one input** (Space, left click, or a tap) jumps. Holding the input
jumps higher, up to a cap.

- **The lantern.** The world is dark (`CanvasModulate`); the runner carries a
  `PointLight2D`. Its oil drains over time and the light radius shrinks with it.
- **Fireflies** float along the route. Touching one refills the oil.
- **Hazards**: gaps in the ground and spikes. Falling, touching a spike, or the
  lantern going out ends the run.
- **Score** is distance in metres, plus a bonus per firefly. The best score is
  kept on the player's machine in `user://save.cfg`.
- **Screens**: Title (name, version, Play, Credits, Quit), Run (score and oil
  meter), Game over (score, best, retry), Credits.
- **Version**: `game/version.txt` (semver) is read at start and drawn on the
  title screen as `v0.1.0`, and the export embeds it in the window title.

Art, sound and font come from **Kenney** (kenney.nl), all CC0: Pixel Platformer
(tiles, runner, spikes), a sound pack for jump, pick-up and game over, and a
Kenney font. Every pack's `License.txt` is kept under `game/assets/kenney/<pack>/`.
The Credits screen reads: *"Art, sound and font by Kenney — kenney.nl. Thank you
Kenney for the free CC0 assets that made this game possible."*

```
game/
  project.godot           Godot 4.7.2, GL Compatibility renderer
  version.txt             0.1.0
  export_presets.cfg      Windows Desktop, Linux, macOS (universal, unsigned)
  scenes/                 title, run, game_over, credits
  scripts/                runner.gd, world.gd, lantern.gd, save.gd
  assets/kenney/<pack>/   the packs used, each with its License.txt
```

## 2. The build pipeline (local)

Godot 4.7.2 and its export templates live on the developer's machine
(`~/sdk/godot`), not in CI.

- `tooling/game/export.sh` exports the three presets headless into
  `dist/game/<version>/` and zips them as
  `lantern-run-<version>-{windows,linux,macos}.zip`. A failed export exits non-zero,
  so a broken game never reaches a pull request.
- `tooling/game/publish.sh <tag>` uploads the zips to a GitHub Release with
  `gh release`:
  - **preview**: tag `preview-pr-<n>`, a prerelease. The script adds or updates
    a comment on PR `<n>` with the three download links. These are the builds the
    owner plays before approving.
  - **release**: tag `v<version>`, a full release, published after the merge.
    It also writes `apps/web/src/data/release.json` (version, date, and per OS the
    file name, size and URL), which is committed so the site lists the release.

## 3. The site (`apps/web`)

The boilerplate's sample pages (`ssr`, `ssr-with-swr-caching`, `image`) go.

- `/`: the game's name, a one-line pitch, a screenshot, and a Download button.
- `/download`: one card per OS from `release.json` with the file size, the version
  and release date, and a note on the unsigned macOS build (right-click → Open).
- `/credits`: Kenney, with a link to kenney.nl and the CC0 licence, plus Godot.
- The component's `smokeCommand` checks `/download` and not the removed sample
  pages.

## 4. Secrets and integrations

None new. Publishing uses the developer's own `gh` login. The site needs no
binding: the download links point at `github.com/.../releases/download/...`.

## 5. Out of scope

- Browser play (LR2).
- Exporting in CI, code signing (macOS notarisation, Windows Authenticode),
  stores (Steam, itch.io), online leaderboards, accounts.
