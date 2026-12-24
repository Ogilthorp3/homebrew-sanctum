# Security

This repository decides which files Homebrew puts on your Mac. A mistake here is a security problem.

## Report it in private

- [Write a private report](https://github.com/sanctum-haus/homebrew-sanctum/security/advisories/new) on GitHub.
- Or send an email to security@sanctum.run.

Please do not open a public issue.

Tell us the version (`sanctum --version`), your macOS version, `brew --version`, the steps, and what an attacker gets.

A problem in the program itself belongs to [sanctum-cli](https://github.com/sanctum-haus/sanctum-cli/security/advisories/new). When in doubt, write to either.

## What happens then

The [security page of the organisation](https://github.com/sanctum-haus/.github/blob/main/SECURITY.md#what-happens-then) has our goals: an answer in 3 working days, an assessment in 7, and a repair in 90 days or less.

## How the download is protected

- **Fixed sums.** The formula names each file with its SHA-256: our release, the 66 Python packages, and the finished files.
- **No other downloads.** The formula installs offline from these files (`PIP_NO_INDEX=1`).
- **Built in the open.** GitHub builds the finished files on its own Macs. The job that publishes them compares each file with its sum first, and never changes an existing release.
- **Signed releases.** Each release of sanctum-cli has a Sigstore signature and a proof of its origin: `gh attestation verify FILE --repo sanctum-haus/sanctum-cli`.
- **Small rights.** The tests of a pull request can only read.
