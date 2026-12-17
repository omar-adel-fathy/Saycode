# SayCode patch ledger

Every change SayCode makes to the upstream Codex source, newest last. Keep this list short: each entry is a cost on every upstream merge. Prefer configuration, MCP servers, skills and the server over patches to `codex-rs`.

Upstream base: `rust-v0.172.0` (imported on branch `upstream`, commit `d7618b3`).

| # | Area | Files | What and why |
|---|------|-------|--------------|
| 0 | Import | `.github/workflows/` | Upstream CI workflows are not imported; they target OpenAI's runners and secrets. Upstream `.github/actions/` are kept and reused. |
| 1 | Repo | `README.md`, `SECURITY.md`, `NOTICE`, new: `LICENSING.md`, `LICENSE-POLYFORM-NC.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `TRADEMARKS.md`, `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md`, `PATCHES.md` | SayCode README and security policy replace upstream's (upstream's pointed reports to OpenAI); NOTICE keeps upstream's text and adds SayCode's. `LICENSE` is upstream's Apache-2.0, unchanged. |
| 2 | CI | `.github/workflows/saycode-windows.yml` | Windows x64 build; the `codex` binary is shipped as `saycode.exe`. |
| 3 | Home folder | `codex-rs/utils/home-dir/src/lib.rs` | `SAYCODE_AGENT_HOME` (not `SAYCODE_HOME`, which the Node companion and the desktop app own), then `CODEX_HOME` (inherited by child processes), then `~/.saycode`. Never `~/.codex`, so a Codex install is never read. |
| 4 | Branding | `codex-rs/tui/src/history_cell/session.rs`, `codex-rs/cli/src/main.rs` | "SayCode" in the session header and status card; `saycode` in help and usage. Snapshot tests that expect the old title are not updated yet. |
| 5 | Sign-in | `codex-rs/cli/src/main.rs` | `saycode login` (and `login status`) run the Saywork sign-in in the Node companion; `saycode logout` says the account stays linked (owner rule: no logout). Guard arms in front of the upstream arms, which stay untouched and still run when no companion is installed. |
| 6 | Distribution | `saycode/` (new folder) | Installers (`install.ps1` Windows, `install.sh` macOS/Linux), default `config.toml`/`pro.config.toml`, `models.json` from `make-catalog.mjs`. New files only. |
| 7 | CI | `.github/workflows/saycode-unix.yml` | Linux x64 on every change; macOS arm64 + x64 only when started by hand (10x billed minutes on a private repo). |
| 8 | Shell timeout | `codex-rs/core/src/exec.rs` | `DEFAULT_EXEC_COMMAND_TIMEOUT_MS` 10 s -> 120 s. One-shot commands without a timeout_ms (tsc, tests, deploys) were killed at 10 s. One constant; re-apply on every upstream merge. |
| 9 | Hook trust | `codex-rs/hooks/src/engine/discovery.rs` | SayCode's own done-gate and guard hooks (written into the user's `hooks.json` by the companion's `engine-config.mjs`) count as builtin, so they run without a review prompt. Only the user layer, and only the exact form `"<...>/node(.exe)" "<...>/node_modules/@saywork/saycode/lib/verify.mjs|guard.mjs"`. One function and one line at the `builtin` decision, plus a unit test. |

Configuration, not patches (1.4.3, 09 items 4 and 5): `saycode/config.toml` sets `[agents] max_threads = 4, max_depth = 1` (12-13: helpers read and review, only the lead writes), `[features] hooks = true`, `tool_output_token_limit = 6000`, a 400k window compacting at 300k; `saycode/make-catalog.mjs` replaces upstream's 21k-character `instructions_template` with SayCode's own short one and cuts `truncation_policy` to 6k tokens. The VS Code extension passes the same keys as `-c` overrides, because the installer keeps an existing config.toml. Run `node saycode/make-catalog.mjs` after each upstream merge.

## Planned (not done yet)

- Branding: 12-17 every user-visible "Codex" in TUI string literals reads "SayCode" (tests not updated), the composer reads "Ask SayCode to build, fix or explain anything", and the upstream blossom mark is never drawn (empty_state_animation.rs SAYCODE_NO_MARK). Still to do: ChatGPT/OpenAI wording on plugin, remote-control and login paths SayCode does not use; TUI colours. Crate names stay `codex-*`.
- Defaults are NOT patched: the installer writes `~/.saycode/config.toml` (provider `saywork` at `https://api.getsaywork.com/api/saycode/v1`, model `saycode`, modes as profiles). Config, not code, so no merge cost.
- Removed or disabled: OpenAI / ChatGPT sign-in, telemetry, OpenAI update checks and hosts.

## Merging a new upstream release

1. On `upstream`: replace the tree with the new release tarball (keep `.github/workflows` out), commit "Import Codex rust-vX.Y.Z".
2. On `main`: `git merge upstream`, resolve against this ledger, run the build and the SayCode eval set before any release.
