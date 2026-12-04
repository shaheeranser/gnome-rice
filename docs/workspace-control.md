# Workspace Control

Adds workspace tiles to the Overview's workspace-thumbnail row, Windows/Mac style:

- a **+ tile** at the end of the row adds a workspace;
- a **− tile** next to it removes the last workspace (dimmed at one);
- the row is always shown while the Overview is open, so the `+` is reachable even with one
  workspace;
- the workspace strip is suppressed inside the **app grid**.

Source lives in `extensions/workspace-control@ricing.local/`; `manifests/workspace-control.conf`
installs the pinned zip and enables it.

## How it works

- The tiles are real children of the shell's `ThumbnailsBox`, styled with the theme's
  `workspace-thumbnail` class. They are positioned after the last thumbnail on every relayout.
- Static workspaces: the buttons write `org.gnome.desktop.wm.preferences num-workspaces`.
  Dynamic workspaces: they call `Meta.WorkspaceManager.appendNewWorkspace()` / `removeWorkspace()`.
  Never below one workspace; capped at 36.
- Two small, reversible shell patches, restored on disable:
  - `ThumbnailsBox._updateShouldShow` keeps the row visible while the Overview is open (and hidden
    in the app grid).
  - `ControlsManagerLayout._computeWorkspacesBoxForState` sets the app-grid workspace box height to
    0, so the app grid uses the full height.
- No panel/top-bar icon.
- Three-finger swipe up opens the app grid directly: the gesture extension's CYCLIC snap points
  are changed from HIDDEN → WINDOW_PICKER → APP_GRID to HIDDEN → APP_GRID. Restored on disable.
- The dock's show-apps pill icon is set to `view-app-grid-symbolic` (Dash to Dock otherwise asks
  for the missing `view-app-grid-user-symbolic`).

## Install

```
scripts/apply.sh workspace-control      # install zip + enable
```
Then log out and back in (a running shell cannot discover or reload an extension).

## Test

1. Press Super (or Super+W). The workspace row shows the current thumbnails, then a `+` and `−`
   tile at the end.
2. Click `+` twice: two new thumbnails appear and the tiles move right.
3. Click `−`: the last thumbnail goes away. At one workspace, `−` is dimmed and does nothing.
4. Click `+` at one workspace: the row is still visible, so this works.
5. Press Super and open the app grid: the workspace row and the small workspace strip are gone; the
   app grid fills the screen.
6. Log out/in: the workspace count persists (static mode).

## Undo

```
gnome-extensions disable workspace-control@ricing.local
```
The extension installs no settings and writes nothing outside the workspace count.
