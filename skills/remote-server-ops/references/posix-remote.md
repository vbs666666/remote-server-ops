# POSIX Remote Patterns

Use this file when the remote host is Linux or another POSIX target reachable by SSH.

## SSH Discovery

List concrete hosts from all common local SSH config locations:

```bash
bash .codex/skills/remote-server-ops/scripts/list-ssh-hosts.sh
```

Output columns:

```text
alias<TAB>hostname<TAB>port<TAB>user<TAB>identityfile<TAB>config_path
```

Optional: inspect a specific config file only:

```bash
bash .codex/skills/remote-server-ops/scripts/list-ssh-hosts.sh /root/.ssh/config
```

## Basic Probe

```bash
ssh <target> 'hostname && whoami && pwd && uname -s && uname -r'
```

Check disk and Python:

```bash
ssh <target> 'df -h . && (command -v python3 || command -v python || true)'
```

Check GPUs:

```bash
ssh <target> 'command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L'
```

## Select An Idle GPU

Pick a GPU only if it has no compute process and stays near idle:

```bash
ssh <target> '
set -e
if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo NO_GPU_TOOL
  exit 2
fi
used_uuids="$(nvidia-smi --query-compute-apps=gpu_uuid --format=csv,noheader 2>/dev/null | sed "/^$/d" | sort -u)"
nvidia-smi --query-gpu=index,uuid,memory.used,utilization.gpu --format=csv,noheader,nounits |
while IFS=, read -r idx uuid mem util; do
  idx="$(echo "$idx" | xargs)"
  uuid="$(echo "$uuid" | xargs)"
  mem="$(echo "$mem" | xargs)"
  util="$(echo "$util" | xargs)"
  if ! printf "%s\n" "$used_uuids" | grep -Fxq "$uuid" && [ "$mem" -le 256 ] && [ "$util" -le 10 ]; then
    echo "$idx"
    exit 0
  fi
done
exit 1
'
```

Interpretation:

- returns a GPU index: safe to use
- returns `NO_GPU_TOOL`: no NVIDIA tooling on that host
- exit code `1`: all GPUs currently look busy

If all GPUs are busy, stop and tell the user.

## Sync Changed Files Only

If the local repo is git-based:

```bash
bash .codex/skills/remote-server-ops/scripts/git-changed-files.sh .
```

Prefer `rsync` for many files:

```bash
bash .codex/skills/remote-server-ops/scripts/git-changed-files.sh . | awk -F "\t" '$1 != "D" { print $2 }' > /tmp/changed-files.txt
rsync -av --files-from=/tmp/changed-files.txt ./ <target>:<remote_root>/
```

For a small number of files, `scp` per file is acceptable.

## Start A Job With `nohup`

Before start, clear the old log:

```bash
ssh <target> '
mkdir -p <remote_root>/.agent_runs
: > <remote_root>/.agent_runs/nohup.log
rm -f <remote_root>/.agent_runs/nohup.pid
'
```

Then launch:

```bash
ssh <target> '
cd <remote_root> &&
export CUDA_VISIBLE_DEVICES=<gpu_index> &&
nohup bash -lc "<your_command>" >> .agent_runs/nohup.log 2>&1 < /dev/null &
echo $! > .agent_runs/nohup.pid
cat .agent_runs/nohup.pid
'
```

## Monitor

```bash
ssh <target> 'cd <remote_root> && cat .agent_runs/nohup.pid && tail -n 100 .agent_runs/nohup.log'
```

```bash
ssh <target> 'pid=$(cat <remote_root>/.agent_runs/nohup.pid 2>/dev/null || true); [ -n "$pid" ] && ps -fp "$pid"'
```

```bash
ssh <target> 'nvidia-smi'
```

## Pull Back Results

Pull the log first:

```bash
scp <target>:<remote_root>/.agent_runs/nohup.log ./nohup.remote.log
```

Then pull the concrete result directory or files:

```bash
scp -r <target>:<remote_root>/<result_path> <local_destination>
```
