# Remote Server Ops

[![English README](https://img.shields.io/badge/README-English-blue)](./README.md)
[![CI](https://img.shields.io/github/actions/workflow/status/vbs666666/remote-server-ops/ci.yml?branch=main&label=CI)](https://github.com/vbs666666/remote-server-ops/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

`remote-server-ops` 是一个面向 Codex 的技能，用于通过 SSH 将本地工作负载运行到远程服务器。它可以帮助代理发现 SSH 目标、识别远程操作系统、检查 GPU 空闲情况、仅同步必要文件、启动后台任务、监控日志，并将结果拉回本地。

它适合代理驱动的工程任务，例如远程训练、评测、批处理执行以及在 Linux 和 Windows 主机上的日志排查。

## 功能特性

- 从常见本地 SSH 配置路径中发现可用主机
- 同时支持 POSIX 与 Windows OpenSSH 远程目标
- 支持密钥认证和密码认证流程
- 启动前检查远程环境，包括 `nvidia-smi`
- 仅同步变更文件，而不是重复上传整个项目
- 使用稳定的日志和 PID 文件启动任务，便于后续监控

## 典型使用场景

- 在远程 GPU 服务器上运行训练或评测，而不是整仓重复上传
- 在启动任务前检查一台陌生远程主机的运行环境
- 安全选择空闲 GPU，避免占用正在使用的设备
- 只拉回当前任务需要的日志和结果文件

## 仓库结构

```text
skills/remote-server-ops/
├── SKILL.md                 # 主流程与操作规则
├── agents/openai.yaml       # 代理元数据
├── references/
│   ├── posix-remote.md      # POSIX 命令参考
│   └── windows-remote.md    # Windows 命令参考
└── scripts/
    ├── git-changed-files.sh # 本地 Git 变更检测脚本
    └── list-ssh-hosts.sh    # SSH 主机发现脚本
```

## 安装方式

将技能目录复制到本机 Codex 的 skills 目录中：

```bash
mkdir -p ~/.codex/skills
cp -r skills/remote-server-ops ~/.codex/skills/
```

请保持目录名为 `remote-server-ops`，这样才能稳定地通过 `$remote-server-ops` 调用该技能。

## 快速开始

在 Codex 提示词中直接调用：

- `Use $remote-server-ops to discover available SSH hosts from local SSH config files.`
- `Use $remote-server-ops to inspect a remote server, choose an idle GPU, sync changed files, and start training.`
- `Use $remote-server-ops to monitor the remote log and pull the run outputs back.`

## 工作流程

该技能遵循固定操作流程：

1. 发现 SSH 目标。
2. 确认认证方式。
3. 识别远程操作系统和 Shell。
4. 执行预检查，重点确认 GPU 是否空闲。
5. 只同步必要的本地变更。
6. 启动远程任务。
7. 监控运行状态和日志。
8. 拉回结果文件。

## 内置辅助组件

- `skills/remote-server-ops/scripts/list-ssh-hosts.sh`：解析常见 SSH 配置文件并输出可用主机
- `skills/remote-server-ops/scripts/git-changed-files.sh`：列出本地 Git 工作区中的新增、修改和删除文件
- `skills/remote-server-ops/references/posix-remote.md`：Linux 和其他 POSIX 目标的命令模板
- `skills/remote-server-ops/references/windows-remote.md`：Windows OpenSSH 目标的 PowerShell 模板

## 本地校验

本仓库没有单独的构建系统，主要校验方式是脚本语法检查和文档一致性检查。

```bash
bash skills/remote-server-ops/scripts/list-ssh-hosts.sh
bash skills/remote-server-ops/scripts/git-changed-files.sh .
bash -n skills/remote-server-ops/scripts/*.sh
```

如果本地安装了 `shellcheck`，建议额外执行：

```bash
shellcheck skills/remote-server-ops/scripts/*.sh
```

## 依赖要求

该技能基于 shell 工作流，不依赖 Python 环境。根据目标主机和具体流程，可能会使用：

- `ssh`
- `scp`
- `rsync`
- `bash`
- `powershell`
- `sshpass`，用于可选的非交互密码认证

## 开源说明

- 跟踪文件中不包含凭据、私钥、固定主机 IP 或机器专属敏感信息
- 仓库内仅保留通用 SSH 发现路径和命令模板
- 技能规则明确要求删除远程文件前必须获得用户批准

## 使用说明

- 当存在多个有效 SSH 目标时，不要擅自猜测使用哪台服务器。
- 在 GPU 忙碌时不要启动新任务。
- 未经用户明确批准，不要删除远程文件。
- 仅有少量文件变更时，不要执行全量同步。

## License

本仓库采用 [MIT License](./LICENSE) 开源。
