# Licensing

This repository holds two kinds of code under two licences. This page says which is which.

## SayCode's own code: PolyForm Noncommercial 1.0.0

SayCode's own work in this repository is licensed under the [PolyForm Noncommercial License 1.0.0](LICENSE-POLYFORM-NC.md):

- `saycode/` (installers, default configuration, the model catalog and its generator);
- `.github/workflows/saycode-*.yml`, `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md`;
- the documents written for SayCode: `README.md`, `LICENSING.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `TRADEMARKS.md`, `PATCHES.md`;
- any new file added later whose header says it is part of SayCode.

In plain words:

- **Allowed:** personal use, hobby projects, learning, research, and use by charities, schools, public-research and government organisations, as the licence defines them. You may read the code, run it, change it and contribute back.
- **Not allowed:** any commercial use. Companies and startups may not use this code, build products or services on it, or sell it. That includes using it for work you are paid to do.

The [licence text](LICENSE-POLYFORM-NC.md) is what counts; this summary is only a guide.

### Using SayCode for work

The licence above governs the **source code in this repository**. People and companies who use SayCode through an **official Saywork release** (the installer from download.getsaywork.com or the SayCode extension for VS Code) with a **Saywork account** are licensed by Saywork under Saywork's own terms at [getsaywork.com](https://www.getsaywork.com), and may use SayCode for any work those terms allow, including paid work. For any other commercial use of this code, ask Saywork for a commercial licence.

## Apache License 2.0: the upstream code

Everything that comes from the [Codex CLI](https://github.com/openai/codex) is licensed under the Apache License 2.0: see [LICENSE](LICENSE) and [NOTICE](NOTICE). That includes:

- `codex-rs/`, `codex-cli/`, `sdk/`, `docs/`, `scripts/`, `tools/`, `third_party/`, `patches/`, `bazel/` and the other files imported on the `upstream` branch;
- SayCode's small changes to those files, listed in [PATCHES.md](PATCHES.md). Changes to Apache-2.0 files stay Apache-2.0, as that licence requires.

Its original copyright and attribution notices are kept unchanged. The Apache License lets anyone use that code, as it is upstream.

## What is not in this repository

The model behind SayCode, Saywork's skills and prompts, and the Saywork service are not part of this repository and are not licensed here.

## Names

"SayCode", "Saywork" and their logos are trademarks of Saywork and are not licensed by either licence. See [TRADEMARKS.md](TRADEMARKS.md).

## Contributions

By contributing, you agree that your contribution is licensed under the licence of the files it changes (Apache-2.0 for upstream files, PolyForm Noncommercial 1.0.0 for SayCode's files), and that Saywork may also license your contribution to SayCode's files to users of official Saywork releases under Saywork's terms. See [CONTRIBUTING.md](CONTRIBUTING.md).
