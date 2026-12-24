<p align="center">
  <a href="https://sanctum.haus">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sanctum-haus/.github/main/assets/le-sanctum-banner-dark.png">
      <img alt="Sanctum. A private AI council on a Mac that you own. Built in Québec." src="https://raw.githubusercontent.com/sanctum-haus/.github/main/assets/le-sanctum-banner-light.png" width="100%">
    </picture>
  </a>
</p>

<h1 align="center">homebrew-sanctum</h1>

<p align="center">
  <strong>Install Sanctum with <a href="https://brew.sh">Homebrew</a>.</strong>
</p>

<p align="center">
  <a href="https://github.com/sanctum-haus/sanctum-cli/releases/latest"><img alt="The newest release of Sanctum" src="https://img.shields.io/github/v/release/sanctum-haus/sanctum-cli?label=sanctum-cli"></a>
  <a href="https://github.com/sanctum-haus/homebrew-sanctum/actions/workflows/test-formula.yml"><img alt="The state of the install test" src="https://github.com/sanctum-haus/homebrew-sanctum/actions/workflows/test-formula.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="License of this repository: Apache 2.0" src="https://img.shields.io/badge/license-Apache_2.0-blue"></a>
</p>

[Sanctum](https://sanctum.haus) is a private AI council on a Mac that you own. This repository tells Homebrew how to install it. The program itself is in [sanctum-cli](https://github.com/sanctum-haus/sanctum-cli).

## Install

```sh
brew install sanctum-haus/sanctum/sanctum-cli
sanctum onboard
```

You need a Mac with Apple Silicon. On macOS 15 or newer, Homebrew downloads the finished program. On an older macOS it builds the program on your Mac, and that takes longer.

| To | Type |
|---|---|
| Get the newest version | `sanctum update` |
| See what is installed | `sanctum --version` |
| Remove it, and see the list first | `sanctum uninstall --dry-run` |

Something does not work? [Troubleshooting](https://sanctum.run/getting-started/troubleshooting/) has the usual cases, and we read each [bug report](https://github.com/sanctum-haus/sanctum-cli/issues/new/choose).

## What is here

| Part | What it is |
|---|---|
| `Formula/sanctum-cli.rb` | The recipe. It names each file that goes on your Mac, with its SHA-256 |
| Releases `bottles-v...` | The finished command line, for macOS 15 and macOS 26 |
| Releases `rust-v...` | The engine that runs the model on your Mac. `sanctum haus install` brings it |
| Releases `dragon-...` | An optional adapter for the larger model |

## Can you trust the download?

- **Each file has a fixed SHA-256.** Homebrew stops when 1 of them is different.
- **GitHub builds the finished files** from this repository, on its own Macs. You can read the [workflow](.github/workflows/bottle.yml).
- **The engine carries our Apple signature.** `sanctum haus install` checks it on each program before anything runs.

A weak point in this chain is a security problem. [Tell us in private](SECURITY.md).

## License

The recipe is under the [Apache License 2.0](LICENSE). Sanctum has its own license: [FSL-1.1-ALv2](https://github.com/sanctum-haus/sanctum-cli/blob/main/LICENSE). You can use, read, change, and share it for any purpose, except to make a competing product. 2 years after its release, each version also has the Apache License 2.0.
