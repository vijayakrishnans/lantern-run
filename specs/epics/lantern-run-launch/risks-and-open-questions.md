# lantern-run-launch — risks and open questions

## LR-A — Builds depend on one machine (ACCEPTED)

Godot runs only locally, so nothing on GitHub re-exports the game, and a PR can
merge a project that no longer exports. Mitigation: `export.sh` runs before
every PR, and its preview comment is the proof. Moving the export to CI later
needs no change to what players see.

## LR-B — Where the builds live (RESOLVED)

R2 was planned, because the site cannot serve files over 25 MiB and the repo
was going to be private. The openproduct account's workspaces are public, so
the repo must be public too (the covenant). Public release assets need no
bucket, token or Terraform root. Decision: GitHub Releases.

## LR-C — Unsigned builds (ACCEPTED)

macOS Gatekeeper and Windows SmartScreen will warn. The download page says how
to open the game anyway. Signing needs paid developer accounts, which is out of
scope.

## LR-D — Kenney licensing (RESOLVED)

The assets are CC0, so no attribution is required. We credit Kenney anyway, by
the owner's choice, on the Credits screen and the site, and keep each pack's
`License.txt` in the repo.

## LR-E — Preview releases pile up (RISK, mitigated)

Each PR leaves a `preview-pr-<n>` prerelease. `publish.sh` deletes a PR's
preview once that PR is merged or closed.
