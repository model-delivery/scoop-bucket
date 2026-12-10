# CLAUDE.md

Context for AI assistants working in this repository.

The Scoop bucket for the Model Delivery registry
(<https://github.com/model-delivery/registry>). One manifest, `modelctl`,
which installs the released Windows binary. Read `README.md` first.

- **`bucket/modelctl.json` is written by `scripts/update.sh`.** Change the
  script, run it (`task update -- <version>`), commit both. `scripts/test.sh`
  fails when the committed manifest differs from what the script writes.
- **The manifest installs release archives only**, each checked against the
  SHA-256 in the release's own `checksums.txt`. No download from anywhere
  but the registry's GitHub releases.
- **Nothing is committed by the schedule until it installs.** The
  `schedule.yaml` workflow writes the manifest for the latest release, runs
  `quality.yaml` on it (a real `scoop install` on Windows, then
  `modelctl version`), and commits only if that passes. It uses the
  repository's own token; do not add a secret or a token from another
  repository.
- The `checkver` and `autoupdate` entries are there so Scoop's own tools
  can read the manifest. `$version` and `$baseurl` in them are Scoop's
  placeholders and stay as written.
- `task check` must pass before a commit; it needs no network and no
  Scoop. `task scoop` is the real check and runs in CI.
- Workflows are named for their trigger (`pull-request.yaml`, `merge.yaml`,
  `schedule.yaml`); the checks live once, in `quality.yaml`. Actions are
  pinned by commit SHA.
- This repository is public. Nothing about private repositories, hosting
  or company setup goes into it.
