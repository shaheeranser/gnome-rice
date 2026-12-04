#!/usr/bin/env bash
# Usage: save-config.sh   Rewrites profiles/*.ini from your CURRENT dconf settings, so the repo matches your desktop.
# Personal or machine-specific keys (pinned apps, history, monitor names, ...) are skipped. Review `git diff` afterwards.
. "$(dirname "$0")/lib.sh"
python3 -I - "$REPO/profiles" <<'PY'
import re, subprocess, sys
out = sys.argv[1]
E = "/org/gnome/shell/extensions/"
# profile name: [(dconf path, allowed keys or None for all)]
SPEC = {
    "swipe-windows": [(E + "touchpad-gesture-customization/", None)],
    "just-perfection": [(E + "just-perfection/", None)],
    "dash-to-dock": [(E + "dash-to-dock/", None)],
    "blur-my-shell": [(E + "blur-my-shell/", None)],
    "appindicator": [(E + "appindicator/", None)],
    "global-menu": [(E + "globalmenu/", None)],
    "workspaces": [("/org/gnome/mutter/", {"dynamic-workspaces"}),
                   ("/org/gnome/desktop/wm/preferences/", {"num-workspaces", "focus-mode"})],
    "theme": [("/org/gnome/desktop/interface/", {"gtk-theme", "icon-theme"}), (E + "user-theme/", None)],
    "overview-keys": [("/org/gnome/shell/keybindings/", {"toggle-overview"})],
}
# never export: personal data, history, hardware names
DENY = re.compile(r"(pinned-apps|favorite-apps|app-picker-layout|playback-history|history|layout-json|github-username|"
                  r"preferred-monitor|appchooser|welcome-dialog|last-selected|recently-installed|enabled-extensions|disabled-extensions)")
# never copy the live value: a different value breaks login. workspaces-in-app-grid=false makes Just Perfection
# call .connect on Dash to Dock's startup placeholder dash and error out.
FORCE = {"just-perfection": {"workspaces-in-app-grid": "true"}}

for name, parts in SPEC.items():
    lines = ["# Exported from the live desktop by scripts/save-config.sh. Personal and machine-specific keys are omitted."]
    n = 0
    for path, allow in parts:
        dump = subprocess.run(["dconf", "dump", path], capture_output=True, text=True).stdout
        base = path.strip("/")
        sec, buf = None, []

        def flush():
            global n
            if sec is not None and buf:
                head = base if sec == "/" else f"{base}/{sec}"
                lines.append(f"[{head}]")
                lines.extend(buf)
                lines.append("")
                n += len(buf)

        for ln in dump.splitlines():
            m = re.match(r"\[(.*)\]$", ln)
            if m:
                flush()
                sec, buf = m.group(1), []
            elif "=" in ln:
                key = ln.split("=", 1)[0]
                if DENY.search(key) or (allow is not None and key not in allow):
                    continue
                if key in FORCE.get(name, {}):
                    buf.append(f"{key}={FORCE[name][key]}")
                else:
                    buf.append(ln)
        flush()
    open(f"{out}/{name}.ini", "w").write("\n".join(lines) + "\n")
    print(f"{name}: {n} keys")
PY
