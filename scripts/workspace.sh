#!/usr/bin/env bash
# Usage: workspace.sh count | add | remove | set N      (static workspaces only; 1-36)
# GNOME has no command-line API to create a workspace, but with static workspaces the count IS a setting,
# so changing it creates or removes workspaces immediately. Windows on a removed workspace move to the last remaining one.
set -euo pipefail
[[ $(gsettings get org.gnome.mutter dynamic-workspaces) == false ]] ||
  { echo "dynamic workspaces are on; turn them off first: gsettings set org.gnome.mutter dynamic-workspaces false" >&2; exit 1; }
n=$(gsettings get org.gnome.desktop.wm.preferences num-workspaces)
set_n() { [[ $1 =~ ^[0-9]+$ && $1 -ge 1 && $1 -le 36 ]] || { echo "workspace count must be 1-36" >&2; exit 2; }
          gsettings set org.gnome.desktop.wm.preferences num-workspaces "$1"; echo "workspaces: $1"; }
case ${1:-} in
  count) echo "$n" ;;
  add) set_n $((n + 1)) ;;
  remove) set_n $((n - 1)) ;;
  set) set_n "${2:?usage: workspace.sh set N}" ;;
  *) echo "usage: workspace.sh count|add|remove|set N" >&2; exit 2 ;;
esac
