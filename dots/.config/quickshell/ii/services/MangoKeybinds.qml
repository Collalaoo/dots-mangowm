pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.common.functions

/**
 * Parses ~/.config/mango/Keybinds.conf (and optional CustomKeybinds.conf).
 * Exposes both shapes consumers expect:
 *  - `keybinds`: flat [{description, category, modmask, key, action}]
 *    (dots cheatsheet) plus {comment, mods, key} fields (launcher search)
 *  - `keybindTree`: {children: [{keybinds: [...]}]} (end4-pC launcher)
 */
Singleton {
    id: root
    property var keybinds: []
    property var keybindCategories: []
    property var keybindTree: ({ children: [] })

    readonly property string keybindsPath: FileUtils.trimFileProtocol(`${Directories.config}/mango/Keybinds.conf`)
    readonly property string customKeybindsPath: FileUtils.trimFileProtocol(`${Directories.config}/mango/CustomKeybinds.conf`)

    function _parseContent(content, binds, groups) {
        const lines = String(content).split("\n");
        for (const raw of lines) {
            const line = raw.trim();
            if (!line || line.startsWith("#")) continue;
            const m = line.match(/^(?:bind[lsrpcn]*|mousebind|axisbind|gesturebind)\s*=\s*(.*)$/);
            if (!m) continue;
            const rest = m[1];
            const descMatch = rest.match(/#"(.*?)"/);
            const desc = descMatch ? descMatch[1] : "";
            const body = descMatch ? rest.slice(0, descMatch.index).trim() : rest;
            const parts = body.split(",");
            if (parts.length < 3) continue;
            // Mango format: MODS(+joined),KEY,DISPATCHER,ARGS.
            // Also accept the old Hyprland comma-modifier form
            // (SUPER,SHIFT,KEY,...) by consuming leading modifier fields
            // only while the NEXT field is itself a known modifier.
            const MOD_NAMES = ["SUPER", "CTRL", "CONTROL", "ALT", "SHIFT", "MOD1", "MOD2", "MOD3", "MOD4", "MOD5", "NONE"];
            let modEnd = 0;
            while (modEnd + 1 < parts.length && MOD_NAMES.indexOf(parts[modEnd + 1].trim().toUpperCase()) >= 0)
                modEnd++;
            const mods = parts.slice(0, modEnd + 1)
                .flatMap(field => field.split("+"))
                .map(s => s.trim()).filter(s => s.length > 0)
                .map(s => s.charAt(0).toUpperCase() + s.slice(1).toLowerCase())
                .filter(s => !/^none$/i.test(s));
            const key = (parts[modEnd + 1] ?? "").trim();
            const action = parts.slice(modEnd + 2).join(",").trim();
            if (!key) continue;
            let category = "General";
            const catMatch = desc.match(/^([^:]+):\s*(.*)$/);
            if (catMatch) category = catMatch[1].trim();
            // The cheatsheet splits "Category: Text" itself (isCategory /
            // transformDescription), so keep the prefix in description.
            const description = desc || action;
            // Cheatsheet renders mods from an int bitmask (Hyprland layout:
            // Shift=1<<0, Caps=1<<1, Ctrl=1<<2, Alt=1<<3, Mod2=1<<4,
            // Mod3=1<<5, Super=1<<6, Mod5=1<<7).
            const MOD_BITS = { "Shift": 1, "Caps": 2, "CapsLock": 2, "Ctrl": 4, "Control": 4, "Alt": 8, "Mod1": 8, "Mod2": 16, "Mod3": 32, "Super": 64, "Mod4": 64, "Mod5": 128 };
            let modmask = 0;
            for (const m of mods) modmask |= (MOD_BITS[m] ?? 0);
            binds.push({
                description: description,
                comment: desc || description,
                category: category,
                modmask: modmask,
                mods: mods,
                key: key,
                action: action
            });
            // Only real "Category: ..." prefixes become cheatsheet sections;
            // undescribed binds fall into the cheatsheet's Uncategorized list.
            if (catMatch && groups.indexOf(category) < 0) groups.push(category);
        }
    }

    function parseKeybinds(content, customContent) {
        const binds = [];
        const groups = [];
        root._parseContent(content ?? "", binds, groups);
        if (customContent) root._parseContent(customContent, binds, groups);
        root.keybinds = binds;
        root.keybindCategories = groups;
        root.keybindTree = ({ children: [{ keybinds: binds }] });
    }

    FileView {
        id: keybindsFile
        path: root.keybindsPath
        watchChanges: true
        onLoaded: { customView.reload(); }
        onFileChanged: reload()
    }
    FileView {
        id: customView
        path: root.customKeybindsPath
        watchChanges: true
        onLoaded: root.parseKeybinds(keybindsFile.text, text)
        onLoadFailed: error => root.parseKeybinds(keybindsFile.text, "")
        onFileChanged: reload()
    }

    Component.onCompleted: { keybindsFile.reload(); }
}
