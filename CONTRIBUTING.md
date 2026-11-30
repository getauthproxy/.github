# Contributing to AuthProxy's open-source projects

Thanks for helping. This guide applies to every repository in the
[getauthproxy](https://github.com/getauthproxy) organization. A repository's own
`CONTRIBUTING.md`, when it has one, adds the details for that project (how to build and test it).

## Before you start

- **Bugs:** open an issue with the bug template, including the version and how to reproduce it.
- **Features:** open an issue first to agree on the approach before you write a large change.
- **Security issues:** never in public. See the [security policy](SECURITY.md).
- Everyone taking part follows the [Code of Conduct](CODE_OF_CONDUCT.md).

## Pull requests

- Keep each pull request to one change, with tests where they make sense.
- **The pull request title must follow [Conventional Commits](https://www.conventionalcommits.org/)**,
  for example `fix: refuse a symlinked config directory` or `feat(login): add --scope`. A CI check
  enforces it. Pull requests are squash-merged, so the title becomes the commit on `main`, and the
  release tooling uses it to pick the next version and write the changelog:
  - `fix:` and `perf:` → patch release; `feat:` → minor release;
  - a `!` after the type or scope (`feat!:`, `fix(api)!:`) → major release;
  - while a project is at `0.x`, a breaking change is a minor release instead of a major one;
    features stay minor releases (our Rust projects set release-plz's
    `features_always_increment_minor = true`, unlike Cargo's 0.x default where a feature is a
    patch);
  - `docs:`, `chore:`, `ci:`, `refactor:`, `test:`, `build:`, `style:`, `revert:` → no release on
    their own; they ship with the next release that has a `feat`, `fix` or `perf` change.
  - Mark a breaking change with `!` in the title, not only with a `BREAKING CHANGE:` footer: the
    title is what the release tooling reads first.
- All CI checks must pass. `main` is protected: no direct pushes, linear history.
- Don't bump versions or edit `CHANGELOG.md` by hand: a release pull request does it.

## Licensing of contributions

Unless a repository says otherwise, its code is licensed under the Apache License, Version 2.0.
By submitting a contribution, you agree that it is licensed under the same terms (section 5 of
the license), and that you have the right to submit it.

The AuthProxy name and logo are not licensed for other uses; see each repository's
`TRADEMARKS.md`.
