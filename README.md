# homebrew-sanctum

The official Homebrew tap for [Sanctum](https://sanctum.haus) — a privacy-first
AI platform that runs on your own hardware.

## Install

```sh
brew tap sanctum-haus/sanctum
brew install sanctum-cli
```

Then:

```sh
sanctum --version
sanctum doctor          # honest health across the LaunchAgent constellation
```

## What's here

| Formula | What it installs |
|---|---|
| `sanctum-cli` | The `sanctum` binary — routes prompts to Claude / Gemini / local MLX, provisions cloud backups and credentials, and reports service health. |

Source and full documentation:

- **CLI** — <https://github.com/sanctum-haus/sanctum-cli>
- **Docs** — <https://sanctum.run>
- **Project** — <https://sanctum.haus>

## Licensing

The tap itself (this repository — the formula files) is trivial packaging
metadata. The software it installs is licensed separately: `sanctum-cli` is
**FSL-1.1-Apache-2.0** (Functional Source License with an Apache 2.0 future
grant; SPDX ID: `FSL-1.1-ALv2`). Because Homebrew's SPDX check does not accept
`FSL-1.1-Apache-2.0` verbatim, the formula declares `license :cannot_represent`
— see the formula for the note.

Read the licence in the [sanctum-cli
repository](https://github.com/sanctum-haus/sanctum-cli/blob/main/LICENSE) before
redistributing.

## Security

See [`SECURITY.md`](./SECURITY.md) for our vulnerability disclosure policy and
supply-chain posture. Report vulnerabilities privately to `security@sanctum.run`
or through [GitHub Security Advisories](https://github.com/sanctum-haus/homebrew-sanctum/security/advisories/new) —
not as a public issue.
