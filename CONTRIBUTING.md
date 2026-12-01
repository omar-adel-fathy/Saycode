# Contributing to SayCode

Thank you for helping. SayCode is meant to be the coding agent developers trust with real work, and that only happens with people who use it every day telling us where it falls short and fixing it with us.

## Ways to help

- **Report a bug** with a reproduction: what you asked, what happened, what you expected, your platform, and `saycode --version`. The session file of a failing run helps most (`~/.saycode/sessions/…`). Remove anything private first.
- **Fix a bug or improve a tool.** Small, focused pull requests are reviewed fastest.
- **Add a platform.** Installers and builds for systems we do not cover yet.
- **Improve the SayCode tools** (`saycode/` and the companion package): rendering, video, voice, sound, browser.
- **Improve the docs.** If something confused you, it will confuse the next person.

For a large change, open an issue first and describe the plan, so nobody spends a week on something that cannot be merged.

## Where a change belongs

SayCode follows the upstream Codex CLI closely so every upstream release can be merged in. That decides where your change goes:

| You want to change… | Put it in… |
|---|---|
| Installers, default config, model catalog, release tooling | `saycode/` |
| Build and release workflows | `.github/workflows/saycode-*.yml` |
| Agent behaviour that configuration can express | `saycode/config.toml`, not Rust code |
| The agent core itself (`codex-rs/`) | Only when there is no other way. Keep it minimal and add a row to [PATCHES.md](PATCHES.md) saying what and why. |
| A general improvement to the core that every user of Codex would want | Consider proposing it upstream at [openai/codex](https://github.com/openai/codex) too; we will pick it up on the next merge. |

Changes to the `upstream` branch are never accepted: it only ever holds untouched upstream releases.

## Development

Requirements: Git, the Rust toolchain pinned in `codex-rs/rust-toolchain.toml`, Node.js 22+, and about 20 GB of disk for a full build.

```
cd codex-rs
cargo build --bin codex
cargo nextest run -p <crate>      # tests for the crate you changed
```

Point a development build at your own config folder so it never touches your real one:

```
SAYCODE_AGENT_HOME=/tmp/saycode-dev ./target/debug/codex
```

Before you open a pull request:

1. Build, and run the tests for the crates you touched.
2. Run `cargo fmt` and `cargo clippy` on the crates you touched.
3. For installer changes, run the installer on a clean machine or VM of that platform.
4. Explain in the pull request what changed, why, and how you checked it.

## Pull request rules

- One change per pull request.
- No new dependencies without a reason in the description.
- Do not add telemetry, analytics or calls to third-party services.
- Do not commit secrets, tokens, personal data or private logs.
- Keep user-visible text plain and short; SayCode never names the model behind it.

## Sign-off

Every commit must carry a Developer Certificate of Origin sign-off (`git commit -s`), which certifies that you wrote the change or have the right to submit it under the licence of the files it touches: Apache-2.0 for upstream files, PolyForm Noncommercial 1.0.0 for SayCode's own files (see [LICENSING.md](LICENSING.md)). The full text is at [developercertificate.org](https://developercertificate.org).

## Conduct

Everyone taking part is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Security

Never report a vulnerability in a public issue or pull request. Follow [SECURITY.md](SECURITY.md).
