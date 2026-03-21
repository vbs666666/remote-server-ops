# Remote Server Ops

[![中文文档](https://img.shields.io/badge/README-%E4%B8%AD%E6%96%87-blue)](./README_CN.md)

`remote-server-ops` is a Codex skill for running local work on remote servers over SSH. It helps an agent discover SSH targets, detect the remote OS, check GPU availability, sync only necessary files, start background jobs, monitor logs, and pull results back.

## Features

- Discovers concrete SSH hosts from common local SSH config locations
- Supports both POSIX and Windows OpenSSH targets
- Handles key-based and password-based authentication flows
- Checks remote environment details before launch, including `nvidia-smi`
- Syncs changed files instead of re-uploading the entire project
- Starts jobs with stable log and PID files for later monitoring

## Repository Layout

```text
skills/remote-server-ops/
├── SKILL.md                 # Main workflow and operating rules
├── agents/openai.yaml       # Agent metadata
├── references/
│   ├── posix-remote.md      # POSIX command patterns
│   └── windows-remote.md    # Windows command patterns
└── scripts/
    ├── git-changed-files.sh # Local git diff helper
    └── list-ssh-hosts.sh    # SSH host discovery helper
```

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

## Usage Notes

- Do not guess a server when multiple valid SSH targets exist.
- Do not start work on a busy GPU.
- Do not delete remote files unless the user explicitly approves it.
- Do not broad-sync the whole repository when only a few files changed.

## License

This repository is released under the [MIT License](./LICENSE).
