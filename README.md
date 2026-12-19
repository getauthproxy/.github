# getauthproxy/.github

Shared files for the [getauthproxy](https://github.com/getauthproxy) organization.

## Community health files

GitHub uses these for every repository in the organization that has no file of its own:

- [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) (Contributor Covenant 2.1)
- [`CONTRIBUTING.md`](CONTRIBUTING.md): Conventional Commit PR titles, squash merges, licensing of contributions
- [`SECURITY.md`](SECURITY.md): how to report a vulnerability
- [`SUPPORT.md`](SUPPORT.md)
- issue forms and the pull request template in [`.github/`](.github)
- [`profile/README.md`](profile/README.md): the organization's profile page

## Reusable workflows

Pin them by commit SHA, with the release tag as a comment, as for any action. Renovate updates the
pins.

| Workflow | What it does | Caller permissions |
|----------|--------------|--------------------|
| [`rust-ci.yml`](.github/workflows/rust-ci.yml) | fmt, clippy `-D warnings`, tests on Linux/macOS/Windows, MSRV, cargo-deny, a static musl build check, TruffleHog secret scan | `contents: read` |
| [`rust-release-build.yml`](.github/workflows/rust-release-build.yml) | builds and packages a binary for Linux musl x86_64/aarch64, macOS x86_64/arm64 and Windows x86_64, the raw binaries (`<bin>-<target>[.exe]`, for self-update) and `SHA256SUMS` (artifact `release-dist`). `targets: all` (the default, for releases) needs every target; a PR dry run can use `no-macos` + `macos` so macOS never blocks (see below) | `contents: read` |
| [`rust-release-publish.yml`](.github/workflows/rust-release-publish.yml) | attests build provenance (the signer is this workflow: verify with `--signer-workflow getauthproxy/.github/.github/workflows/rust-release-publish.yml`), uploads `release-dist` to the draft release, publishes it | `contents: write`, `id-token: write`, `attestations: write`, `artifact-metadata: write` |
| [`pr-title.yml`](.github/workflows/pr-title.yml) | fails a pull request whose title is not a Conventional Commit | none |

[getauthproxy/cli](https://github.com/getauthproxy/cli) shows them wired together: `ci.yml`
(checks and a release dry run on every PR), `pr-title.yml`, and `release.yml` (release-plz opens the
release PR; merging it tags, builds, attests and publishes).

### macOS on pull requests is best effort

GitHub Free gives an organization a handful of macOS runners, shared by every repository, so a
macOS job can sit queued for a long time. Pull requests must not wait on them, but a release must
still ship both macOS binaries. So in a caller:

- **Required checks** are the Linux and Windows jobs only: `rust / test (ubuntu-24.04)`,
  `rust / test (windows-2025)`, `release-dry-run / checksums`, the Linux and Windows installer
  tests, and the Linux-only jobs. `rust / test (macos-15)` still runs, but is not required.
- **The dry run is two calls:** `targets: no-macos` (Linux + Windows + `SHA256SUMS`, required)
  and `targets: macos` (both macOS builds, best effort). No required job `needs` a macOS job.
- **The release build keeps `targets: all`:** every leg must succeed and the checksums job
  refuses a partial set, so a release without its macOS binaries fails instead of publishing.

## Renovate preset

[`default.json`](default.json) is the shared Renovate configuration: unlimited PRs, a weekly
schedule, actions pinned to digests, grouped Cargo and Actions updates, and digest updates for
images run from workflows. A repository uses it with:

```json
{ "extends": ["github>getauthproxy/.github"] }
```

## Repository settings

[`scripts/apply-repo-settings.sh`](scripts/apply-repo-settings.sh) applies the standard settings to
a repository with `gh api`: squash-only merges with the PR title as the commit, a read-only default
`GITHUB_TOKEN`, Dependabot alerts, private vulnerability reporting, secret scanning with push
protection, CodeQL default setup (languages detected by GitHub), and a `main` ruleset (PR required, required
checks, linear history, no force-push or deletion).

```bash
scripts/apply-repo-settings.sh getauthproxy/<repo> "<check name>" ...
```

On GitHub Free, rulesets, secret scanning and code scanning need a public repository.

## License

[Apache License, Version 2.0](LICENSE).
