# lantern-run-launch — gaps register

What isn't done, why, what's missing, and what was done instead. Updated in
every PR.

| # | Not done | Why | Missing | What was done |
|---|---|---|---|---|
| G1 | Windows build not run | no Windows or Wine on the build machine | a run on Windows | export succeeds (PE `MZ` header); the same project passes its smoke on the Linux build |
| G2 | macOS build not run | no Mac | a run on a Mac | exported universal, ad-hoc signed (Godot's built-in codesign); unsigned for Gatekeeper (risk LR-C) |
| G3 | Assets not fetched from kenney.nl | the site's download link refuses scripted requests | none | the same CC0 packs taken from Kenney's own uploads on OpenGameArt (author Kenney, CC0), with their licence files |
| G4 | No real-player playtest yet | the owner plays each PR's preview build | owner feedback | an autopilot run in `--smoke`, and 40 s of attract mode with no errors |
