#!/usr/bin/env bash
set -euo pipefail

resolve_configs() {
  if [[ "$#" -gt 0 ]]; then
    printf "%s\n" "$@"
    return 0
  fi

  {
    printf "%s\n" "$HOME/.ssh/config"
    printf "%s\n" "/root/.ssh/config"
    printf "%s\n" "/home/$USER/.ssh/config"
    printf "%s\n" "/mnt/c/Users/$USER/.ssh/config"
    printf "%s\n" "/mnt/c/Users/Public/.ssh/config"
    compgen -G "/home/*/.ssh/config" || true
    compgen -G "/mnt/c/Users/*/.ssh/config" || true
  } | awk '!seen[$0]++'
}

parse_config() {
  local config_file="$1"
  [[ -f "$config_file" ]] || return 0

  awk -v config_file="$config_file" '
function emit_aliases(    i, alias) {
  for (i = 1; i <= alias_count; i++) {
    alias = aliases[i]
    if (alias ~ /[*?]/) {
      continue
    }
    printf "%s\t%s\t%s\t%s\t%s\t%s\n", alias, host, port, user, identity, config_file
  }
}
function reset_block() {
  delete aliases
  alias_count = 0
  host = ""
  port = "22"
  user = ""
  identity = ""
}
BEGIN {
  reset_block()
}
/^[[:space:]]*#/ { next }
/^[[:space:]]*$/ { next }
/^[[:space:]]*[Mm]atch[[:space:]]/ {
  if (alias_count > 0) {
    emit_aliases()
    reset_block()
  }
  next
}
/^[[:space:]]*[Hh][Oo][Ss][Tt][[:space:]]+/ {
  if (alias_count > 0) {
    emit_aliases()
    reset_block()
  }
  for (i = 2; i <= NF; i++) {
    aliases[++alias_count] = $i
  }
  next
}
tolower($1) == "hostname" { host = $2; next }
tolower($1) == "port" { port = $2; next }
tolower($1) == "user" { user = $2; next }
tolower($1) == "identityfile" {
  identity = $2
  next
}
END {
  if (alias_count > 0) {
    emit_aliases()
  }
}
' "$config_file"
}

while IFS= read -r config_file; do
  [[ -n "$config_file" ]] || continue
  parse_config "$config_file"
done < <(resolve_configs "$@")
