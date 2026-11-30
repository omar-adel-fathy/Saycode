# SayCode

SayCode is Saywork's coding agent for the terminal and VS Code. It works in your project, runs your commands, edits your files and checks its own work.

Install and sign-in instructions live at [getsaywork.com](https://www.getsaywork.com).

## Where this code comes from

SayCode is built on the open-source [Codex CLI](https://github.com/openai/codex) by OpenAI, used under the Apache License 2.0. The original `LICENSE` and `NOTICE` files are kept unchanged in this repository. SayCode is not affiliated with or endorsed by OpenAI.

Every change SayCode makes to that code is listed in [PATCHES.md](PATCHES.md).

## Branches

- `upstream`: untouched snapshots of each upstream release, one commit per release.
- `main`: SayCode. Each new upstream snapshot is merged into it.

## Building (Windows)

The `SayCode Windows build` workflow builds `x86_64-pc-windows-msvc` on GitHub Actions and uploads the binary as an artifact. Run it from the Actions tab, or push to `main`.

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
