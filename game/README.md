# Lantern Run (the game)

A one-button night runner made in **Godot 4.7.2**. Jump with Space, Up, W, a
left click or gamepad A, and hold to jump higher. The lantern dims as you run:
touch fireflies to keep it lit. The run ends if you fall, hit spikes, or the
light goes out.

- **Play in the editor:** open this folder in Godot 4.7.2 and press F5.
- **Export the desktop builds:** run `tooling/game/export.sh` from the repo root.
  It writes `dist/game/<version>/lantern-run-<version>-{windows,linux,macos}.zip`.
- **Self-test:** `godot --headless --path game -- --smoke` prints `SMOKE OK v<version>`.
- **Screenshot:** `godot --path game -- --shot out.png [--screen run|credits]`.
- **Version:** `version.txt`. The title screen shows it, and so do the window title and the macOS bundle.

Art, sound and fonts are by **Kenney** (https://kenney.nl), CC0. See
`assets/kenney/README.md`. Thank you, Kenney!
