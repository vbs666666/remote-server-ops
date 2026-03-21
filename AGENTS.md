# Repository Guidelines

## Project Structure & Module Organization
This repository is a Codex skill package, not a conventional application. Core content lives under `skills/remote-server-ops/`.

- `skills/remote-server-ops/SKILL.md`: primary workflow and operating rules.
- `skills/remote-server-ops/references/`: command references for POSIX and Windows remotes.
- `skills/remote-server-ops/scripts/`: reusable Bash helpers such as `list-ssh-hosts.sh` and `git-changed-files.sh`.
- `skills/remote-server-ops/agents/openai.yaml`: agent metadata and default prompt wiring.
- `README.md` and `README_CN.md`: public-facing repository documentation for GitHub.

## Build, Test, and Development Commands
There is no build system in this repository. Validate changes directly against the skill files and shell scripts.

- `bash skills/remote-server-ops/scripts/list-ssh-hosts.sh`: list concrete SSH host entries from discovered config files.
- `bash skills/remote-server-ops/scripts/git-changed-files.sh .`: print changed, added, and deleted files for a Git worktree.
- `bash -n skills/remote-server-ops/scripts/*.sh`: check shell syntax before submitting script changes.

If `shellcheck` is installed locally, run `shellcheck skills/remote-server-ops/scripts/*.sh` for extra script linting.

## Coding Style & Naming Conventions
Use Markdown for guidance files, YAML for agent metadata, and portable Bash for helper scripts.

- Bash: start with `#!/usr/bin/env bash` and `set -euo pipefail`.
- Indentation: 2 spaces in YAML and Markdown lists; 2 spaces or consistent block indentation in shell.
- Filenames: lowercase with hyphens for scripts and docs, such as `git-changed-files.sh`.
- Write direct, procedural instructions; prefer concrete commands over abstract description.

## Testing Guidelines
No automated test suite is bundled. Treat validation as lightweight and file-specific.

- Run `bash -n` on every edited shell script.
- Exercise changed scripts with representative inputs when possible.
- Keep examples in `SKILL.md` and `references/` aligned with actual script behavior.

## Commit & Pull Request Guidelines
Git history is not available in this workspace, so follow a simple imperative style for commits, for example: `Add Windows SSH config parsing note`.

For pull requests, include:

- a short summary of the behavior change
- affected paths, such as `skills/remote-server-ops/scripts/`
- sample command output when script behavior changes
- linked issue or task context if one exists

## Security & Operations Notes
Do not hardcode hosts, usernames, passwords, private keys, or server-specific paths. Keep examples generic and preserve the repository’s current safety posture: no destructive remote actions without explicit user approval.
