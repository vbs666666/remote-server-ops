#!/usr/bin/env bash
set -euo pipefail

repo_root="${1:-.}"

git -C "$repo_root" rev-parse --is-inside-work-tree >/dev/null 2>&1

git -C "$repo_root" status --porcelain=v1 --untracked-files=all | awk '
{
  status = substr($0, 1, 2)
  path = substr($0, 4)
  if (substr(path, 1, 1) == "\"" && substr(path, length(path), 1) == "\"") {
    path = substr(path, 2, length(path) - 2)
  }
  if (status ~ /D/) {
    printf "D\t%s\n", path
  } else if (status == "??") {
    printf "A\t%s\n", path
  } else {
    printf "M\t%s\n", path
  }
}'
