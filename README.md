# Remote Server Ops

[![中文文档](https://img.shields.io/badge/README-%E4%B8%AD%E6%96%87-blue)](./README_CN.md)
[![CI](https://img.shields.io/github/actions/workflow/status/vbs666666/remote-server-ops/ci.yml?branch=main&label=CI)](https://github.com/vbs666666/remote-server-ops/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

`remote-server-ops` is a portable agent skill for running local work on remote servers over SSH. It helps an agent discover SSH targets, detect the remote OS, check GPU availability, sync only necessary files, start background jobs, monitor logs, and pull results back.

It is designed for agent-driven engineering tasks such as remote training, evaluation, batch execution, and log inspection on Linux and Windows hosts.

## Features

- Discovers concrete SSH hosts from common local SSH config locations
- Supports both POSIX and Windows OpenSSH targets
- Handles key-based and password-based authentication flows
- Checks remote environment details before launch, including `nvidia-smi`
- Syncs changed files instead of re-uploading the entire project
- Starts jobs with stable log and PID files for later monitoring

## Typical Use Cases

- Run training or evaluation on a remote GPU server without copying the whole project
- Inspect an unknown remote host before launching a job
- Choose an idle GPU safely instead of attaching to a busy device
- Pull back only logs and result artifacts that matter to the current run

## Repository Layout

```text
skills/remote-server-ops/
├── SKILL.md                 # Main workflow and operating rules
├── servers.example.json     # Local server store schema example
├── agents/openai.yaml       # Agent metadata
├── references/
│   ├── posix-remote.md      # POSIX command patterns
│   └── windows-remote.md    # Windows command patterns
└── scripts/
    ├── git-changed-files.sh # Local git diff helper
    └── list-ssh-hosts.sh    # SSH host discovery helper
```

## Installation

Copy the skill directory into the skills or instruction directory supported by your agent:

```bash
cp -r skills/remote-server-ops <agent-skills-dir>/
```

Keep the directory name as `remote-server-ops` so the skill can be invoked consistently as `$remote-server-ops`.

Alternatively, point the agent at `skills/remote-server-ops/SKILL.md` and its referenced files.

## Quick Start

Use the skill directly in agent prompts:

- `Use $remote-server-ops to discover available SSH hosts from local SSH config files.`
- `Use $remote-server-ops to inspect a remote server, choose an idle GPU, sync changed files, and start training.`
- `Use $remote-server-ops to monitor the remote log and pull the run outputs back.`

## How It Works

The skill follows a fixed operational flow:

1. Discover SSH targets.
2. Resolve authentication.
3. Detect the remote OS and shell.
4. Run preflight checks, especially GPU availability.
5. Sync only needed local changes.
6. Start the remote job.
7. Monitor status and logs.
8. Pull results back.

## Included Helpers

- `skills/remote-server-ops/scripts/list-ssh-hosts.sh`: parse common SSH config files and emit concrete host entries
- `skills/remote-server-ops/scripts/git-changed-files.sh`: list added, modified, and deleted files from a local Git worktree
- `skills/remote-server-ops/servers.example.json`: example schema for the private `servers.local.json` server store
- `skills/remote-server-ops/references/posix-remote.md`: ready-to-adapt command patterns for Linux and other POSIX targets
- `skills/remote-server-ops/references/windows-remote.md`: PowerShell-based patterns for Windows OpenSSH targets

## Server Store

The skill first looks for `skills/remote-server-ops/servers.local.json`. This file is ignored by git and may hold local server details such as aliases, hosts, usernames, key paths, passwords, and remote roots.

If the user gives server credentials in natural language, the agent should save or update that server in `servers.local.json` by default, including passwords for password auth. Do not save only when the user explicitly asks for one-time use or says not to remember the server. Set `chmod 600` when possible, and avoid printing passwords back to the user.

When updating `servers.local.json`, the agent must use a JSON parser, rewrite the full file with 2-space indentation, validate it after writing, and never append raw text.

If no stored server matches, the skill falls back to SSH config discovery with `list-ssh-hosts.sh`.

## Local Validation

This repository has no build system. The main validation is checking scripts and documentation consistency.

```bash
bash skills/remote-server-ops/scripts/list-ssh-hosts.sh
bash skills/remote-server-ops/scripts/git-changed-files.sh .
bash -n skills/remote-server-ops/scripts/*.sh
```

If available, run:

```bash
shellcheck skills/remote-server-ops/scripts/*.sh
```

## Requirements

This skill is shell-driven and does not require a Python environment. Depending on the target and workflow, it may use:

- `ssh`
- `scp`
- `rsync`
- `bash`
- `powershell`
- `sshpass` for optional non-interactive password flows

## Open Source Notes

- No credentials, private keys, fixed host IPs, or machine-specific secrets are stored in tracked files
- `servers.local.json` is intentionally ignored because it may contain local credentials
- The repository only contains generic SSH discovery paths and command templates
- Remote deletion is intentionally gated by explicit user approval in the skill rules

## Usage Notes

- Do not guess a server when multiple valid SSH targets exist.
- Do not start work on a busy GPU.
- Do not delete remote files unless the user explicitly approves it.
- Do not broad-sync the whole repository when only a few files changed.

## License

This repository is released under the [MIT License](./LICENSE).
