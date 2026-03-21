# Windows Remote Patterns

Use this file when the remote host is a Windows machine with OpenSSH enabled.

## Basic Probe

```bash
ssh <target> 'powershell -NoProfile -Command "$env:COMPUTERNAME; $env:USERNAME; Get-Location; [System.Environment]::OSVersion.VersionString"'
```

Check disk and Python:

```bash
ssh <target> 'powershell -NoProfile -Command "Get-PSDrive -PSProvider FileSystem | Select-Object Name,Free,Used; Get-Command python -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source"'
```

Check GPUs:

```bash
ssh <target> 'powershell -NoProfile -Command "if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) { nvidia-smi -L }"'
```

## Select An Idle GPU

```bash
ssh <target> '\''powershell -NoProfile -Command "
$used = @{}
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
  $compute = nvidia-smi --query-compute-apps=gpu_uuid --format=csv,noheader 2>$null
  foreach ($line in $compute) {
    $uuid = $line.Trim()
    if ($uuid) { $used[$uuid] = $true }
  }
  $rows = nvidia-smi --query-gpu=index,uuid,memory.used,utilization.gpu --format=csv,noheader,nounits
  foreach ($row in $rows) {
    $parts = $row -split \",\"
    $idx = $parts[0].Trim()
    $uuid = $parts[1].Trim()
    $mem = [int]$parts[2].Trim()
    $util = [int]$parts[3].Trim()
    if (-not $used.ContainsKey($uuid) -and $mem -le 256 -and $util -le 10) {
      Write-Output $idx
      exit 0
    }
  }
  exit 1
}
exit 2
"'\'''
```

Interpretation:

- returns a GPU index: safe to use
- exit code `1`: all GPUs currently look busy
- exit code `2`: NVIDIA tooling is unavailable

If all GPUs are busy, stop and tell the user.

## Sync Changed Files Only

Prefer `scp` or `rsync` from the local machine. Build the changed file list locally first:

```bash
bash skills/remote-server-ops/scripts/git-changed-files.sh .
```

Push only changed files, not the entire project.

## Start A Job

Windows does not support `nohup`. Use a background PowerShell process with stable log and PID files.

Clear the old log:

```bash
ssh <target> 'powershell -NoProfile -Command "
$root = \"<remote_root>\"
$state = Join-Path $root \".agent_runs\"
New-Item -ItemType Directory -Force -Path $state | Out-Null
$log = Join-Path $state \"nohup.log\"
$pidFile = Join-Path $state \"nohup.pid\"
Set-Content -Path $log -Value $null
Remove-Item -Force -ErrorAction SilentlyContinue $pidFile
"'
```

Launch:

```bash
ssh <target> 'powershell -NoProfile -Command "
$root = \"<remote_root>\"
$state = Join-Path $root \".agent_runs\"
$log = Join-Path $state \"nohup.log\"
$pidFile = Join-Path $state \"nohup.pid\"
$env:CUDA_VISIBLE_DEVICES = \"<gpu_index>\"
$proc = Start-Process -FilePath powershell -ArgumentList \"-NoProfile\", \"-Command\", \"Set-Location '$root'; <your_command>\" -RedirectStandardOutput $log -RedirectStandardError $log -PassThru
$proc.Id | Set-Content -Path $pidFile
Get-Content $pidFile
"'
```

## Monitor

```bash
ssh <target> 'powershell -NoProfile -Command "
$root = \"<remote_root>\"
$state = Join-Path $root \".agent_runs\"
$log = Join-Path $state \"nohup.log\"
$pidFile = Join-Path $state \"nohup.pid\"
Get-Content $pidFile
Get-Content -Tail 100 $log
"'
```

```bash
ssh <target> 'powershell -NoProfile -Command "
$pidValue = Get-Content \"<remote_root>\\.agent_runs\\nohup.pid\" -ErrorAction SilentlyContinue
if ($pidValue) { Get-Process -Id $pidValue -ErrorAction SilentlyContinue }
"'
```

## Pull Back Results

```bash
scp <target>:"<remote_root>/.agent_runs/nohup.log" ./nohup.remote.log
```

Then pull the specific output files or directories the run produced.
