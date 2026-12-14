#!/usr/bin/env bash
# Link dotfiles into place. Safe to run repeatedly.
set -euo pipefail

ROOT="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

is_nixos() {
  [[ -f /etc/NIXOS ]] || grep -qx 'ID=nixos' /etc/os-release 2>/dev/null
}

# link SRC DEST [sudo]
link() {
  local src=$1 dest=$2 sudo=""
  if [[ -n ${3:-} ]]; then sudo=sudo; fi

  if [[ ! -e $src ]]; then
    echo "missing source: $src" >&2
    return 1
  fi

  if [[ -L $dest && "$(readlink "$dest")" == "$src" ]]; then
    echo "ok       $dest"
    return 0
  fi

  if [[ -L $dest ]]; then
    $sudo rm "$dest"
  elif [[ -e $dest ]]; then
    local backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    $sudo mv "$dest" "$backup"
    echo "backup   $backup"
  fi

  $sudo mkdir -p "$(dirname "$dest")"
  $sudo ln -s "$src" "$dest"
  echo "linked   $dest -> $src"
}

branch="$(git -C "$ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
if [[ -n $branch && $branch != main ]]; then
  echo "warning: linking from branch '$branch', not main" >&2
fi

if is_nixos; then
  echo "NixOS detected, linking Nix configuration"
  link "$ROOT/configuration.nix" /etc/nixos/configuration.nix sudo
  host_file="$ROOT/hosts/$(hostname).nix"
  if [[ -f $host_file ]]; then
    link "$host_file" /etc/nixos/local.nix sudo
  fi
else
  echo "Not NixOS, skipping Nix configuration"
fi

link "$ROOT/config/nvim" "$HOME/.config/nvim"
