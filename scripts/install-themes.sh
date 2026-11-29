#!/usr/bin/env bash
# Usage: install-themes.sh   Installs the Orchis GTK/Shell theme and the Fluent icon theme into your home directory (no root).
# Pinned to the commits this setup was built with. Backs up ~/.config/gtk-3.0 and gtk-4.0 first, because Orchis links
# its libadwaita CSS into gtk-4.0. Then run `apply.sh theme` to select them.
set -euo pipefail
ORCHIS=(https://github.com/vinceliuice/Orchis-theme.git a4c48a425e63808345e824495964bd9c2f462e04)
FLUENT=(https://github.com/vinceliuice/Fluent-icon-theme.git c8a244f571ef8fb47812bdc9dbce76546cedce69)

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fetch() { # url sha dir
  git init -q "$3" && git -C "$3" fetch -q --depth 1 "$1" "$2" && git -C "$3" checkout -q FETCH_HEAD
}
fetch "${ORCHIS[0]}" "${ORCHIS[1]}" "$tmp/orchis"
fetch "${FLUENT[0]}" "${FLUENT[1]}" "$tmp/fluent"

b=${XDG_STATE_HOME:-$HOME/.local/state}/ricing/app-config/gtk-config-$(date +%Y%m%d-%H%M%S)
mkdir -p "$b"; for d in gtk-3.0 gtk-4.0; do [[ -d $HOME/.config/$d ]] && cp -a "$HOME/.config/$d" "$b/"; done
echo "backup of gtk-3.0/gtk-4.0: $b"

# not passing the `dock` tweak: it runs sudo to back up Dash to Dock's system stylesheet
bash "$tmp/orchis/install.sh" -t default -c light dark -s standard --tweaks compact -l
bash "$tmp/fluent/install.sh"
echo "Themes installed. Select them with: scripts/apply.sh theme"
