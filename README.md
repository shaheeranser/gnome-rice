# gnome-rice

A small, reversible GNOME Shell setup, applied with one command:

- **Swipe between apps** on a single workspace: three fingers left/right switch the focused window, three fingers up opens the Overview ([Touchpad Gesture Customization](https://extensions.gnome.org/extension/7850/touchpad-gesture-customization/)).
- **Super opens the app grid**, and **Super+W opens the window Overview** ([Start Overlay in Application View](https://extensions.gnome.org/extension/5040/start-overlay-in-application-view/) changes only the Super key).
- **A global menu** in the top bar ([Global Menu for GNOME](https://github.com/ShiroOSL/global-menu-for-gnome)).
- **One static workspace**, plus `scripts/workspace.sh` to add or remove workspaces from the command line.
- Optional: the Orchis GTK/Shell theme and Fluent icons (`--theme`), settings for Dash to Dock, Blur My Shell, Just Perfection and AppIndicator (`--extras`), and hiding apps' own in-window menu bars (`--app-menus`).

Every change is snapshotted first and can be rolled back.

## Install

```
curl -fsSL https://raw.githubusercontent.com/shaheeranser/gnome-rice/main/install.sh | bash -s -- -y
```

Or from a clone: `./install.sh`. Without `-y` it prints what it will do and asks first (needs a terminal). Then **log out and back in**: a running shell cannot load newly installed extensions.

| Option | Effect |
|---|---|
| `--theme` | install Orchis and Fluent (needs `git` and network), then select them. Needs the User Themes extension. |
| `--extras` | apply settings for Dash to Dock, Blur My Shell, Just Perfection, AppIndicator; enable Continuum |
| `--app-menus` | hide in-window menu bars of VS Code, Cursor, Antigravity and Slack (backed up; `scripts/app-menus.sh restore` undoes it) |

The repo is cloned to `~/.local/share/gnome-rice` (override with `RICE_DIR`).

## Requirements

- **GNOME Shell 50 on Wayland.** The bundled extensions are pinned for it (Touchpad Gesture Customization: 49-51, Global Menu for GNOME: 47-51, Start Overlay: 45-51). The installer warns on other versions.
- A touchpad that reports three- and four-finger gestures (libinput).
- Tools: `git`, `python3`, `unzip`, `dconf`, `gsettings`, `gnome-extensions` (ships with `gnome-shell`), plus `curl` for the one-liner. Fedora: `sudo dnf install git python3 unzip dconf`.
- No root is needed to run the setup; nothing outside your home directory is touched.

## Prerequisites you install yourself

Shipped in `vendor/` and installed for you: Touchpad Gesture Customization 28, Global Menu for GNOME 28, Start Overlay in Application View 15 (each keeps its own license; see its project page).

Not shipped, install from your distro or [extensions.gnome.org](https://extensions.gnome.org/):

| Extension | Needed for | Fedora package |
|---|---|---|
| User Themes | `--theme` (the Shell theme) | `gnome-shell-extension-user-theme` |
| Dash to Dock | `--extras` | `gnome-shell-extension-dash-to-dock` |
| Blur My Shell | `--extras` | `gnome-shell-extension-blur-my-shell` |
| Just Perfection | `--extras` | `gnome-shell-extension-just-perfection` |
| AppIndicator and KStatusNotifierItem Support | `--extras` | `gnome-shell-extension-appindicator` |
| [Continuum](https://github.com/sharjeelmazhar/continuum) | `--extras`; shows your Android phone in Quick Settings and only works with the Continuum phone app installed | from its repository |

The installer warns when something it enables is missing; it never fails on that.

**Load order.** The shell enables extensions in list order at login. Just Perfection must be listed before Dash to Dock, otherwise it errors at startup (`showAppsButton.connect is not a function`). The installer keeps that order and keeps the position of anything already enabled. The profile also keeps `workspaces-in-app-grid` on, which avoids the failing code path altogether.

## Workspaces and keys

- `scripts/workspace.sh count | add | remove | set N` changes the number of workspaces right away. GNOME has no command to create one, but with static workspaces the count is a setting. Windows on a removed workspace move to the last remaining one.
- The **Workspace Control** extension adds `+` / `−` tiles at the end of the Overview's workspace row to add or remove workspaces, and hides the workspace strip in the app grid. No top-bar icon. See `docs/workspace-control.md`.
- Super+W is the Overview key (`org.gnome.shell.keybindings toggle-overview`). Super+S is Quick Settings and Super+O is the rotation lock in GNOME 50, so they are not used. Change it in `profiles/overview-keys.ini` or Settings > Keyboard.

## Keeping the repo in sync with your desktop

After you change settings, run `scripts/save-config.sh`. It rewrites `profiles/*.ini` from your live settings, skipping personal and machine-specific keys (pinned apps, history, monitor names). Review `git diff` before committing.

## Notes and limits

- **Hiding in-app menus** (`--app-menus`) only edits apps whose config exists. VS Code takes effect live; the Slack change is unverified (Slack may rewrite the file) and is skipped while Slack runs. Firefox and Thunderbird already hide theirs.
- Tested on Fedora 44, GNOME Shell 50.6, one laptop. Other distros are untested.

## Undo and recovery

```
~/.local/share/gnome-rice/scripts/rollback.sh before-all     # restore your settings from before the install
```

If the shell will not load: Ctrl+Alt+F3, log in, run `~/.local/share/gnome-rice/scripts/panic.sh` (turns off all user extensions), then reboot or `sudo systemctl restart gdm`, log in, and run the rollback.

Rollback restores the settings and the enabled-extension list; it does not delete installed extension files or themes (they do nothing unless enabled or selected). Snapshots are in `~/.local/state/ricing/snapshots`.

## What is in here

| Path | Purpose |
|---|---|
| `install.sh` | clone/update, then apply |
| `scripts/apply-all.sh` | snapshot (`before-all`), then apply the default steps |
| `scripts/apply.sh <step>...` | apply `manifests/<step>.conf`: install pinned zips (checksum-verified against `vendor/SHA256SUMS`), load dconf profiles, enable extensions |
| `scripts/snapshot.sh`, `rollback.sh`, `panic.sh` | checkpoint, restore, emergency off-switch (all work from a TTY) |
| `scripts/save-config.sh` | export your live settings into `profiles/` |
| `scripts/workspace.sh` | add/remove workspaces |
| `extensions/workspace-control@ricing.local/` | Overview workspaces pill (`docs/workspace-control.md`) |
| `scripts/install-themes.sh` | install Orchis and Fluent (pinned commits) |
| `scripts/app-menus.sh` | hide in-app menu bars; `restore` undoes |
| `manifests/`, `profiles/` | the steps and the settings they load (only the GNOME dconf paths listed in `scripts/lib.sh` can be written) |
