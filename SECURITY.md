# Security policy

This policy covers every repository in the [getauthproxy](https://github.com/getauthproxy)
organization (the `authproxy` CLI and the other open-source AuthProxy tools), their release
binaries, and the AuthProxy service itself (`authproxy.app`, `dash.authproxy.app`,
`*.on.authproxy.app`).

## Reporting a vulnerability

Please report security issues privately. Do **not** open a public issue, pull request or
discussion for a vulnerability.

- Use GitHub's **private vulnerability reporting** ("Report a vulnerability" on the repository's
  Security tab), or
- email **hello@authproxy.app** with "Security" in the subject.

Include what you can of:

- the affected repository, version (for example `authproxy --version`) and platform;
- what an attacker can do, and the steps to reproduce it;
- any proof of concept, logs or suggested fix.

We will acknowledge your report, keep you updated while we work on a fix, and credit you in the
release notes if you wish.

## Supported versions

Fixes go into the latest release. Please upgrade before reporting.

## Verifying what you run

Release archives carry signed build-provenance attestations, created by the shared release
workflow in this repository (`rust-release-publish.yml`, called by each project's release run).
Verify one with:

```bash
gh attestation verify <archive> --repo getauthproxy/<repository> \
  --signer-workflow getauthproxy/.github/.github/workflows/rust-release-publish.yml
```

`--repo` checks the source repository; `--signer-workflow` is needed because the signer is the
reusable workflow, not the project's own.
