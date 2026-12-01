# Licensing

This repository holds two kinds of code under two licences. This page says which is which.

## Apache License 2.0: the upstream code

Everything that comes from the [Codex CLI](https://github.com/openai/codex) is licensed under the Apache License 2.0: see [LICENSE](LICENSE) and [NOTICE](NOTICE). That includes:

- `codex-rs/`, `codex-cli/`, `sdk/`, `docs/`, `scripts/`, `tools/`, `third_party/`, `patches/`, `bazel/` and the other files imported on the `upstream` branch;
- SayCode's small changes to those files, listed in [PATCHES.md](PATCHES.md). Changes to Apache-2.0 files stay Apache-2.0.

Its original copyright and attribution notices are kept unchanged.

## Functional Source License 1.1, ALv2 Future License: SayCode's own additions

SayCode's own work in this repository is licensed under [FSL-1.1-ALv2](LICENSE-FSL.md):

- `saycode/` (installers, default configuration, the model catalog and its generator);
- `.github/workflows/saycode-*.yml`;
- the documents written for SayCode: `README.md`, `LICENSING.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `TRADEMARKS.md`, `PATCHES.md`;
- any new file added later whose header says it is part of SayCode.

In plain words: you may read, run, change, fork and contribute to this code for any purpose **except** offering a product or service that competes with SayCode or Saywork using it. Two years after each version is published, that version also becomes available under the Apache License 2.0. The [licence text](LICENSE-FSL.md) is what counts; this summary is only a guide.

## What is not in this repository

The model behind SayCode, Saywork's skills and prompts, and the Saywork service are not part of this repository and are not licensed here. Using them requires a Saywork account and is governed by Saywork's terms at [getsaywork.com](https://www.getsaywork.com).

## Names

"SayCode", "Saywork" and their logos are trademarks of Saywork and are not licensed by either licence. See [TRADEMARKS.md](TRADEMARKS.md).

## Contributions

By contributing, you agree that your contribution is licensed under the licence of the files it changes: Apache-2.0 for upstream files, FSL-1.1-ALv2 for SayCode's files. See [CONTRIBUTING.md](CONTRIBUTING.md).
