# SayCode patch ledger

Every change SayCode makes to the upstream Codex source, newest last. Keep this list short: each entry is a cost on every upstream merge. Prefer configuration, MCP servers, skills and the server over patches to `codex-rs`.

Upstream base: `rust-v0.172.0` (imported on branch `upstream`, commit `d7618b3`).

| # | Area | Files | What and why |
|---|------|-------|--------------|
| 0 | Import | `.github/workflows/` | Upstream CI workflows are not imported; they target OpenAI's runners and secrets. Upstream `.github/actions/` are kept and reused. |
| 1 | Repo | `README.md`, `PATCHES.md` | SayCode README replaces the upstream one (it says where the code comes from); this ledger. |
| 2 | CI | `.github/workflows/saycode-windows.yml` | Windows x64 build; the `codex` binary is shipped as `saycode.exe`. |
| 3 | Home folder | `codex-rs/utils/home-dir/src/lib.rs` | `SAYCODE_HOME`, then `CODEX_HOME` (inherited by child processes), then `~/.saycode`. Never `~/.codex`, so a Codex install is never read. |
| 4 | Branding | `codex-rs/tui/src/history_cell/session.rs`, `codex-rs/cli/src/main.rs` | "SayCode" in the session header and status card; `saycode` in help and usage. Snapshot tests that expect the old title are not updated yet. |

## Planned (not done yet)

- Branding: binary `saycode`, home `~/.saycode` / `SAYCODE_HOME` (`codex-rs/utils/home-dir`), user-visible strings and TUI colours. Crate names stay `codex-*`.
- Defaults are NOT patched: the installer writes `~/.saycode/config.toml` (provider `saywork` at `https://api.getsaywork.com/api/saycode/v1`, model `saycode`, modes as profiles). Config, not code, so no merge cost.
- Removed or disabled: OpenAI / ChatGPT sign-in, telemetry, OpenAI update checks and hosts.

## Merging a new upstream release

1. On `upstream`: replace the tree with the new release tarball (keep `.github/workflows` out), commit "Import Codex rust-vX.Y.Z".
2. On `main`: `git merge upstream`, resolve against this ledger, run the build and the SayCode eval set before any release.
