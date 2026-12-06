#!/usr/bin/env bash
# Usage: apply-all.sh [-y] [--extras]
# Snapshots (label before-all), then applies the setup in ONE go. Log out and in afterwards.
#   -y        skip the confirmation prompt (needed when there is no terminal)
#   default   swipe-windows + global-menu + super-appgrid + workspaces
#   --extras  also apply settings for Dash to Dock, Blur My Shell, Just Perfection, AppIndicator and enable Continuum
#             (install them first, see README)
# Undo: scripts/rollback.sh before-all   (works from a TTY too)
. "$(dirname "$0")/lib.sh"
steps=(swipe-windows global-menu super-appgrid workspaces workspace-control panel-order)
for a in "$@"; do
  case $a in
    -y) export YES=1 ;;
    --extras) steps+=(extras) ;;
    *) echo "unknown option $a" >&2; exit 2 ;;
  esac
done
"$REPO/scripts/snapshot.sh" before-all
exec "$REPO/scripts/apply.sh" "${steps[@]}"
