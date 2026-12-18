# tuntop

## Development

- Use Go 1.27+, GNU Make, Bash and golangci-lint v2. Run commands from the
  repository root on Linux or macOS. Follow CONTRIBUTING.md.
- Update a clean checkout with `git pull --ff-only origin main`. Run
  `make lint test build` locally. CI tests both platforms. For a specific
  release, fetch tags and check out the tag in detached HEAD mode.
- Never commit credentials, subscription bodies, private keys or .env files.
  Use synthetic data in tests.

## Releases and installation

- GitHub origin is https://github.com/anton2901/tuntop.git. There is no
  deployment host, SSH transfer or Deploy Key. Users install on demand.
- Keep release notes in CHANGELOG.md. Stable tags require a matching
  version heading without the v. For an RC, [Unreleased] is the fallback.
- Commit and push the intended changes to main before checking a release.
  Wait for CI, then run `make release-dry-run TAG=vX.Y.Z-rc.N` with an
  unused tag. This reads origin and requires a clean checkout at origin/main.
- Only on explicit release approval run `make release TAG=...`. It pushes
  the tag directly to origin. Use `git fetch --tags origin` to sync locally.
  Review the draft and checksums from .github/workflows/release.yml before
  publishing on GitHub. RCs are prereleases.
- Use `TUNTOP_VERSION=X.Y.Z TUNTOP_DOWNLOAD=1 sh scripts/get.sh` to verify
  published downloads without installing. Omit TUNTOP_DOWNLOAD only for
  an intended installation. To revert, select a compatible earlier version.
- Installation restarts the daemon and may interrupt the VPN. Preserve
  systemd/launchd configuration and protect subscription data in
  /var/lib/tuntop (Linux) or /Library/Application Support/tuntop (macOS).
