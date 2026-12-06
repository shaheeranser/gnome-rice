import GLib from 'gi://GLib';

import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

// The Places menu sits at index 1 of the left box (the Activities button is index 0),
// and AppIndicator inserts its icons at index 1 as well, so they end up to the left of
// Places. Keep Places first and move the tray icons to the end of the left box: Places
// is at the extreme left, the running-app (tray) icons directly to its right.
const PLACES_ROLE = 'places-menu';
const TRAY_ROLE_PREFIX = 'appindicator-';

export default class PanelOrderExtension extends Extension {
    enable() {
        this._leftBox = Main.panel._leftBox;
        this._idleId = 0;
        this._childAddedId = this._leftBox.connect('child-added', () => this._queueReorder());
        this._queueReorder();
    }

    disable() {
        if (this._idleId) {
            GLib.source_remove(this._idleId);
            this._idleId = 0;
        }
        if (this._childAddedId) {
            this._leftBox.disconnect(this._childAddedId);
            this._childAddedId = 0;
        }
        this._leftBox = null;
    }

    _queueReorder() {
        if (this._idleId)
            return;
        this._idleId = GLib.idle_add(GLib.PRIORITY_DEFAULT_IDLE, () => {
            this._idleId = 0;
            this._reorder();
            return GLib.SOURCE_REMOVE;
        });
    }

    _reorder() {
        const leftBox = this._leftBox;
        if (!leftBox)
            return;

        const places = Main.panel.statusArea[PLACES_ROLE]?.container;
        if (places?.get_parent() === leftBox && leftBox.get_child_at_index(0) !== places)
            leftBox.set_child_at_index(places, 0);

        const tray = new Set(Object.entries(Main.panel.statusArea)
            .filter(([role]) => role.startsWith(TRAY_ROLE_PREFIX))
            .map(([, indicator]) => indicator?.container)
            .filter(Boolean));

        const ordered = [...leftBox].filter(child => tray.has(child));
        if (ordered.length === 0)
            return;

        const start = leftBox.get_n_children() - ordered.length;
        const alreadyAtEnd = ordered.every((child, i) =>
            leftBox.get_child_at_index(start + i) === child);
        if (alreadyAtEnd)
            return;

        // Re-add in visual order: remove_child/add_child preserves the tray order,
        // unlike set_child_at_index, which shifts the neighbours.
        for (const child of ordered)
            leftBox.remove_child(child);
        for (const child of ordered)
            leftBox.add_child(child);
    }
}
