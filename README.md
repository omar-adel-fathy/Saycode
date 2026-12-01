<p align="center">
  <strong>SayCode</strong><br>
  The coding agent that does the work, in your terminal and in VS Code.
</p>

<p align="center">
  <a href="https://www.getsaywork.com">getsaywork.com</a> ·
  <a href="#install">Install</a> ·
  <a href="#what-it-does">What it does</a> ·
  <a href="#how-it-is-built">How it is built</a> ·
  <a href="CONTRIBUTING.md">Contribute</a> ·
  <a href="LICENSING.md">Licensing</a>
</p>

---

SayCode is Saywork's AI worker for software. You describe what you want, in plain words or out loud, and it plans the work, edits your files, runs your commands and tests, checks the result in a real browser, and tells you honestly what is finished and what is not.

It is built for the way people actually work: one person who wants a whole web app built, a team that wants a bug fixed without regressions, a designer who wants a page redesigned without breaking it.

## Install

| Platform | Command |
|---|---|
| Windows (PowerShell) | `irm https://download.getsaywork.com/saycode/install.ps1 \| iex` |
| Linux | `curl -fsSL https://download.getsaywork.com/saycode/install.sh \| sh` |
| macOS | `curl -fsSL https://download.getsaywork.com/saycode/install.sh \| sh` (when the macOS build is published) |
| VS Code | Search **SayCode** in the Extensions view. It installs SayCode for you and keeps it current. |

The installers set up Node.js if your computer does not have it, check every download against its published SHA-256, and never overwrite settings you changed. Then sign in once and start in any project folder:

```
saycode login
saycode
```

## What it does

**Works like an engineer, not a chat box.** It reads the project before it changes it, edits with small targeted patches, runs the build and the tests, and fixes what fails. A run ends with what changed, what was checked, and anything it could not verify.

**A crew when the job is big.** Independent parts of a task go to helpers that work side by side, each owning its own files, and the results are merged and reviewed once at the end. Small tasks stay with one agent, so you do not pay for a crowd.

**Your real browser.** With Saywork for Chrome connected, SayCode researches references, reads current documentation and checks your deployed pages in your own Chrome, with your own logins, while you watch.

**Design that holds up.** It studies references first (your brand, your folders, the best work in your category), then designs with real type, spacing and color systems, renders the result at desktop, tablet and phone widths, and looks at it before calling it done.

**Images, video, voice and sound with code.** Rendered stills and frame-exact videos from HTML, promo scenes, voice-overs, sound effects and mixing, and transcripts: all made on your computer, as files you keep.

**It asks when it matters.** Where to deploy, which direction to take, whether to touch anything outside the project folder. Inside the project it gets on with the work. You choose: **Ask**, or **Auto-approve** for full access.

**Bring your history with you.** Conversations, skills, tools (MCP servers) and memory from Claude Code come in with one import you choose item by item. Claude Code conversations show up tagged, and you can continue them in SayCode.

**Memory.** It remembers what it learns about you and your projects across conversations, and project decisions live in `AGENTS.md` where your whole team can read them.

**Safe by default.** Commands run in your operating system's sandbox, writes stay inside the project unless you allow more, and a Stop ends everything the agent started.

## Modes

| Mode | What it is for |
|---|---|
| **Auto** | The default. Today it works as Normal; choosing Normal or Pro per request is on the way. |
| **Normal** | Fast answers and edits. |
| **Pro** | Thinks before acting and checks its own work, for the hard problems. |

## How it is built

SayCode stands on the open-source [Codex CLI](https://github.com/openai/codex) (Apache-2.0) and adds Saywork's own layer on top of it:

```
saycode (this repository)                     Saywork (hosted)
 ├─ agent core: tools, sandbox, sessions  ──►  the model, the skills and the prompts,
 ├─ terminal UI and the app-server for          metered on your Saywork plan
 │  VS Code and other editors
 ├─ the crew: parallel helpers
 ├─ SayCode tools (MCP): Chrome, render,
 │  video, voice, sound, transcripts, skills
 └─ installers and update channel
```

We keep our changes to the upstream code small and listed one by one in [PATCHES.md](PATCHES.md), so every upstream release can be merged in. Everything Saywork-specific lives in [`saycode/`](saycode/) and the companion package.

Branches: `upstream` holds untouched upstream releases, one commit each. `main` is SayCode.

### Building

Releases are built by GitHub Actions: [Windows](.github/workflows/saycode-windows.yml), [Linux and macOS](.github/workflows/saycode-unix.yml). To build locally you need the Rust toolchain pinned in `codex-rs/rust-toolchain.toml` and about 20 GB of free disk:

```
cd codex-rs
cargo build --release --bin codex
```

## Contributing

Contributions are welcome: bug reports with a reproduction, fixes, new SayCode tools, installers for more platforms, documentation. Read [CONTRIBUTING.md](CONTRIBUTING.md) first; it explains where each kind of change belongs and how we review.

Security issues: please do not open a public issue. See [SECURITY.md](SECURITY.md).

## Licensing

- Code that comes from the Codex CLI, including our small patches to it, stays under the **Apache License 2.0** ([LICENSE](LICENSE), [NOTICE](NOTICE)), as upstream.
- SayCode's own code is under the **PolyForm Noncommercial License 1.0.0** ([LICENSE-POLYFORM-NC.md](LICENSE-POLYFORM-NC.md)): free for individual developers, students, researchers and non-profits to use, change and contribute to. **No company or startup may use it to build or sell products or services.**
- Using SayCode for your work through an official Saywork release and a Saywork account is licensed by Saywork's own terms.
- "SayCode" and "Saywork" are Saywork's trademarks. See [TRADEMARKS.md](TRADEMARKS.md).

[LICENSING.md](LICENSING.md) says exactly which files are under which licence.

SayCode is not affiliated with or endorsed by OpenAI.
