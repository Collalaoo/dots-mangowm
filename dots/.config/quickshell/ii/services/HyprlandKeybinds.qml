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
            const m = line.match(/^bind[lsrpcn]*\s*=\s*(.*)$/);
            if (!m) continue;
            const rest = m[1];
            const descMatch = rest.match(/#"(.*?)"/);
            const desc = descMatch ? descMatch[1] : "";
            const body = descMatch ? rest.slice(0, descMatch.index).trim() : rest;
            const parts = body.split(",");
            if (parts.length < 3) continue;
            const modField = parts[0].trim();
            const mods = (modField === "" || /^none$/i.test(modField))
                ? [] : modField.split("+").map(s => s.trim()).filter(s => s.length > 0)
                      .map(s => s.charAt(0).toUpperCase() + s.slice(1).toLowerCase());
            // old comma-separated modifiers (SUPER,CTRL,Key,...) support
            let idx = 0;
            const modNames = ["SUPER", "CTRL", "CONTROL", "ALT", "SHIFT", "MOD1", "MOD2", "MOD3", "MOD4", "NONE"];
            const extraMods = [];
            while (idx + 1 < parts.length && modNames.indexOf(parts[idx].trim().toUpperCase()) >= 0
                   && parts[idx + 1].trim().length > 0
                   && !/^(spawn|spawn_shell|killclient|view|tag|focusdir|focusmon|setlayout|switch_layout|reload_config|quit|toggle|toggleglobal|togglefloating|togglefullscreen|zoom|exchange_client|move_client|incnmaster|setmfact|incgaps|togglegaps|minimized|centerwin|smartmovewin|smartresizewin|movewin|resizewin)/i.test(parts[idx + 1].trim())) {
                // Only consume comma-mods if the first field was a lone modifier
                // and there are 4+ comma fields before the dispatcher.
                if (parts.length < 4) break;
                extraMods.push(parts[idx].trim());
                idx++;
                const probe = parts[idx + 1]?.trim().toUpperCase() ?? "";
                if (modNames.indexOf(probe) < 0) break;
            }
            const allMods = mods.concat(extraMods.map(s => s.charAt(0).toUpperCase() + s.slice(1).toLowerCase())
                .filter(s => /^none$/i.test(s) === false));
            const key = (parts[idx + 1] ?? "").trim();
            const action = parts.slice(idx + 2).join(",").trim();
            if (!key) continue;
            let category = "General";
            let description = desc;
            const catMatch = desc.match(/^([^:]+):\s*(.*)$/);
            if (catMatch) { category = catMatch[1].trim(); description = catMatch[2].trim(); }
            if (!description) description = action;
            const displayMods = allMods.filter(s => !/^none$/i.test(s));
            binds.push({
                description: description,
                comment: desc || description,
                category: category,
                modmask: (displayMods.join(" + ") + (displayMods.length ? " + " : "") + key).trim(),
                mods: displayMods,
                key: key,
                action: action
            });
            if (groups.indexOf(category) < 0) groups.push(category);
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
