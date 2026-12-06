# Panel Order

Puts the **Places** menu at the far left of the top bar and the **AppIndicator (tray) icons**
directly to its right, so the icons of running apps sit next to Places instead of in the
right-hand status area.

`profiles/appindicator.ini` sets `tray-pos='left'` (AppIndicator's own "Tray Horizontal
Alignment: Left"). AppIndicator inserts its icons at index 1 of the panel's left box, which is
*before* Places (the hidden Activities button is index 0, Places is index 1). This extension
fixes the order: Places at index 0, tray icons at the end of the left box.

## How it works

- On enable, and whenever the left box gains a child, the extension moves the Places
  container to index 0 and re-appends the AppIndicator containers at the end of the left box,
  keeping their existing order.
- `remove_child` + `add_child` is used for the tray group because `set_child_at_index` shifts
  the neighbours and would flip the icon order.
- It only reorders actors; it does not create, hide, or style anything, and it writes no
  settings.

## Install

```
scripts/apply.sh panel-order      # install zip + enable
```

Part of `scripts/apply-all.sh` by default. Then log out and back in (a running shell cannot
discover or reload extension code).

## Undo

```
gnome-extensions disable panel-order@ricing.local
```

The order stays as it is until the next login. Set
`org.gnome.shell.extensions.appindicator tray-pos` back to `right` to return the tray to the
status area.
