pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

/**
 * MangoWM-backed replacement for the Hyprland `hyprctl -j` data service.
 * Keeps the hyprctl-compatible shapes (`address`, `class`, `workspace.id`,
 * monitor `activeWorkspace`, layer `levels`, ...) that the rest of the shell
 * was written against, but reads them from the JSON `mmsg` IPC:
 *   mmsg get all-clients | all-monitors | all-tags | all-layers
 *   mmsg watch all-clients | all-monitors | all-tags | keyboardlayout
 * Dispatches go through `mmsg dispatch <func>,<args> [client,<id>]`.
 */
Singleton {
    id: root

    property var windowList: []
    property var addresses: []
    property var windowByAddress: ({})
    property var workspaces: []
    property var workspaceIds: []
    property var workspaceById: ({})
    property var activeWorkspace: null
    property var monitors: []
    property var focusedMonitor: null
    property string focusedMonitorName: ""
    property var layers: ({})
    property int tagCount: 9

    signal focusedWorkspaceChanged(int id)

    property var _clients: []
    property var _monitors: []
    property var _allTags: null
    property var _layersRaw: []
    property int _prevActiveWsId: -1

    // ── helpers ──────────────────────────────────────────────────────
    function _hex(id) { return "0x" + Number(id).toString(16); }
    function _idFromAddr(addr) {
        if (addr === null || addr === undefined) return -1;
        const s = String(addr).trim();
        if (/^0x[0-9a-fA-F]+$/.test(s)) return parseInt(s, 16);
        const n = parseInt(s, 10);
        return isNaN(n) ? -1 : n;
    }
    function _isMango() {
        return WM.compositor === "mango";
    }
    property int _clientsBackoff: 1000
    property int _monitorsBackoff: 1000
    property int _tagsBackoff: 1000
    function _scheduleWatchRestart(timer, prop) {
        timer.interval = root[prop];
        timer.restart();
        root[prop] = Math.min(root[prop] * 2, 30000);
    }
    function _execMmsg(args) {
        Quickshell.execDetached(["mmsg"].concat(args));
    }
    function dispatchMango(func, params, clientId) {
        let cmd = func;
        if (params && String(params).length > 0) cmd += "," + params;
        const id = _idFromAddr(clientId);
        if (id > 0) _execMmsg(["dispatch", cmd, "client," + id]);
        else _execMmsg(["dispatch", cmd]);
    }

    function _monitorNameForId(id) {
        const m = root._monitors.find(x => x.id === id);
        return m ? m.monitor : "";
    }
    function _workspaceIdForClient(c) {
        const tags = c.tags ?? [];
        // tags_mask_to_array() prepends 0 when TAG0 (all-tags) is set;
        // the visible tag is the first positive entry. TAG0-only clients
        // (global/special) get sentinel 0 - not attributed to the active tag.
        const positive = tags.find(x => x > 0);
        return positive ?? 0;
    }

    function _normalizeClient(c) {
        const addr = _hex(c.id);
        const monId = root._monitors.findIndex(m => m.monitor === c.monitor);
        const wsId = _workspaceIdForClient(c);
        return {
            address: addr,
            id: String(c.id),
            mangoId: c.id,
            class: c.appid ?? "",
            appId: c.appid ?? "",
            title: c.title ?? "",
            pid: c.pid ?? 0,
            foreign_toplevel_id: c.foreign_toplevel_id ?? "",
            workspace: { id: wsId, name: String(wsId) },
            monitorName: c.monitor ?? "",
            monitor: monId >= 0 ? monId : 0,
            at: [c.x ?? 0, c.y ?? 0],
            size: [c.width ?? 0, c.height ?? 0],
            x: c.x ?? 0, y: c.y ?? 0, width: c.width ?? 0, height: c.height ?? 0,
            floating: c.is_floating ?? false,
            fullscreen: c.is_fullscreen ?? false,
            maximized: c.is_maximized ?? false,
            mapped: !(c.is_minimized ?? false),
            visible: c.is_visible ?? false,
            focused: c.is_focused ?? false,
            urgent: c.is_urgent ?? false,
            pinned: c.is_global ?? false,
            xwayland: c.is_xwayland ?? false,
            wayland: { fullscreen: c.is_fullscreen ?? false }
        };
    }

    function _normalizeMonitor(m, idx) {
        const activeTags = m.active_tags ?? [];
        // active_tags[0]==0 in mango overview (ipc.c) - keep previous active.
        const activeWsId = (activeTags.length > 0 && activeTags[0] > 0) ? activeTags[0]
            : (root._prevActiveWsId > 0 ? root._prevActiveWsId : 1);
        const transformMap = { "normal": 0, "90": 1, "180": 2, "270": 3,
                               "flipped": 4, "flipped-90": 5, "flipped-180": 6, "flipped-270": 7 };
        return {
            id: idx,
            name: m.name,
            x: m.x ?? 0, y: m.y ?? 0,
            width: m.width ?? 0, height: m.height ?? 0,
            scale: m.scale ?? 1,
            transform: transformMap[m.transform ?? "normal"] ?? 0,
            focused: m.active ?? false,
            active: m.active ?? false,
            reserved: [0, 0, 0, 0],
            activeWorkspace: { id: activeWsId, name: String(activeWsId) },
            specialWorkspace: { id: -99, name: "" },
            layout: m.layout_symbol ?? "",
            layoutSymbol: m.layout_symbol ?? "",
            layout_index: m.layout_index ?? 0,
            active_client: m.active_client ?? null,
            tags: m.tags ?? [],
            active_tags: activeTags,
            tag_num: m.tag_num ?? root.tagCount,
            last_open_surface: m.last_open_surface ?? ""
        };
    }

    function _rebuild() {
        // monitors
        root.monitors = root._monitors.map((m, i) => _normalizeMonitor(m, i));
        const fm = root.monitors.find(m => m.focused) ?? root.monitors[0] ?? null;
        root.focusedMonitor = fm;
        root.focusedMonitorName = fm ? fm.name : "";
        if (fm && fm.tag_num) root.tagCount = fm.tag_num;

        // windows
        const wins = root._clients.map(c => _normalizeClient(c));
        root.windowList = wins;
        const byAddr = {};
        for (const w of wins) {
            byAddr[w.address] = w;
            byAddr[w.address.slice(2)] = w;
            byAddr[String(w.mangoId)] = w;
        }
        root.windowByAddress = byAddr;
        root.addresses = wins.map(w => w.address);

        // workspaces (tags): from all-tags if we have it, else monitor.tags
        const wsList = [];
        const byId = {};
        const ids = [];
        const tagSources = [];
        if (root._allTags && root._allTags.length > 0) {
            for (const e of root._allTags) tagSources.push({ monitor: e.monitor, tags: e.tags ?? [] });
        } else {
            for (const m of root._monitors) tagSources.push({ monitor: m.monitor, tags: m.tags ?? [] });
        }
        for (const src of tagSources) {
            for (const t of src.tags) {
                const monWins = wins.filter(w => w.monitorName === src.monitor && w.workspace.id === t.index);
                const ws = {
                    id: t.index,
                    name: String(t.index),
                    monitor: src.monitor,
                    windows: t.client_count ?? monWins.length,
                    clients: t.client_count ?? monWins.length,
                    occupied: (t.client_count ?? 0) > 0,
                    active: t.is_active ?? false,
                    focused: t.is_active ?? false,
                    urgent: t.is_urgent ?? false,
                    layout: t.layout ?? "",
                    hasfullscreen: monWins.some(w => w.fullscreen || w.maximized),
                    lastwindow: (wins.find(w => w.focused && w.monitorName === src.monitor && w.workspace.id === t.index)?.address) ?? ""
                };
                wsList.push(ws);
                if (!byId[t.index] || ws.active) byId[t.index] = ws;
                if (ids.indexOf(t.index) < 0) ids.push(t.index);
            }
        }
        ids.sort((a, b) => a - b);
        root.workspaces = wsList;
        root.workspaceById = byId;
        root.workspaceIds = ids;

        // active workspace = focused monitor's active tag
        let active = null;
        if (fm) {
            active = wsList.find(w => w.monitor === fm.name && w.id === fm.activeWorkspace.id) ?? null;
        }
        root.activeWorkspace = active;
        if (active && active.id !== root._prevActiveWsId) {
            root._prevActiveWsId = active.id;
            root.focusedWorkspaceChanged(active.id);
        }

        // layers: hyprctl shape {mon: {levels: {0:[],1:[],2:[],3:[]}}}
        const levelMap = { "background": 0, "bottom": 1, "top": 2, "overlay": 3 };
        const layers = {};
        for (const m of root.monitors) layers[m.name] = { levels: { 0: [], 1: [], 2: [], 3: [] } };
        for (const l of root._layersRaw) {
            if (!layers[l.monitor]) layers[l.monitor] = { levels: { 0: [], 1: [], 2: [], 3: [] } };
            const lvl = levelMap[l.layer] ?? 2;
            layers[l.monitor].levels[lvl].push({
                address: "", namespace: l.name ?? "", name: l.name ?? "",
                x: 0, y: 0, w: 0, h: 0, layer: lvl
            });
        }
        root.layers = layers;
    }

    // ── public API (hyprctl-shaped, used across the shell) ──────────
    function toplevelsForWorkspace(workspace) {
        const wsId = (workspace && typeof workspace === "object") ? workspace.id : workspace;
        return ToplevelManager.toplevels.values.filter(toplevel => {
            const win = root.clientForToplevel(toplevel);
            return win && win.workspace.id === wsId;
        });
    }
    function hyprlandClientsForWorkspace(workspace) {
        const wsId = (workspace && typeof workspace === "object") ? workspace.id : workspace;
        return root.windowList.filter(win => win.workspace && win.workspace.id === wsId);
    }
    function clientForToplevel(toplevel) {
        if (!toplevel) return null;
        const direct = toplevel.HyprlandToplevel?.address;
        if (direct !== undefined && direct !== null) {
            const hit = root.windowByAddress[_hex(direct)] ?? root.windowByAddress[String(direct)];
            if (hit) return hit;
        }
        const addr = toplevel.address ?? toplevel.var?.address;
        if (addr !== null && addr !== undefined) {
            const hit = root.windowByAddress[String(addr)] ?? root.windowByAddress[_hex(_idFromAddr(addr))];
            if (hit) return hit;
        }
        // Generic Wayland toplevels (Mango): match by foreign_toplevel_id
        // or numeric mango id only (no appId/title guessing).
        const ftId = toplevel.foreign_toplevel_id ?? toplevel.foreignToplevelId ?? toplevel.identifier;
        if (ftId !== undefined && ftId !== null && ftId !== "") {
            const hit = root.windowList.find(w => w.foreign_toplevel_id === String(ftId));
            if (hit) return hit;
        }
        const numId = toplevel.mangoId ?? toplevel.id;
        if (numId !== undefined && numId !== null && /^\d+$/.test(String(numId))) {
            const hit = root.windowByAddress[String(numId)];
            if (hit) return hit;
        }
        return null;
    }
    function biggestWindowForWorkspace(workspaceId) {
        const wins = root.windowList.filter(w => w.workspace && w.workspace.id == workspaceId);
        return wins.reduce((maxWin, win) => {
            const maxArea = (maxWin?.size?.[0] ?? 0) * (maxWin?.size?.[1] ?? 0);
            const winArea = (win?.size?.[0] ?? 0) * (win?.size?.[1] ?? 0);
            return winArea > maxArea ? win : maxWin;
        }, null);
    }
    function monitorFor(screen) {
        if (!screen) return root.focusedMonitor;
        return root.monitors.find(m => m.name === screen.name) ?? root.focusedMonitor;
    }
    function updateWindowList() { if (_isMango()) { getClients.running = false; getClients.running = true; } }
    function updateLayers() { if (_isMango()) { getLayers.running = false; getLayers.running = true; } }
    function _scheduleLayersRefresh() {
        // Layer refresh is on-demand: coalesce bursts of apply events into
        // one updateLayers() after a short debounce. Skip while a
        // get all-layers fetch is already running.
        if (root.getLayers.running) return;
        layersRefreshDebounce.restart();
    }
    function updateMonitors() { if (_isMango()) { getMonitors.running = false; getMonitors.running = true; getTags.running = false; getTags.running = true; } }
    function updateWorkspaces() { updateMonitors(); }
    function updateAll() { updateWindowList(); updateMonitors(); updateLayers(); }

    // Legacy `hl.dsp.*` translator, kept for waffle/taskView callers.
    function dispatch(cmd) {
        if (!cmd || typeof cmd !== "string" || cmd.length === 0) return;
        let m = cmd.match(/hl\.dsp\.focus\(\{\s*workspace\s*=\s*["']r([+-])(\d+)["']?\s*\}/);
        if (m) { dispatchMango(m[1] === "-" ? "viewtoleft" : "viewtoright", "0"); return; }
        m = cmd.match(/hl\.dsp\.focus\(\{\s*workspace\s*=\s*["']?(\d+)["']?\s*\}/);
        if (m) { dispatchMango("view", m[1] + ",0"); return; }
        m = cmd.match(/hl\.dsp\.focus\(\{\s*window\s*=\s*"address:([^"]+)"\s*\}/);
        if (m) { dispatchMango("focusid", "", m[1]); return; }
        m = cmd.match(/hl\.dsp\.window\.close\(\{\s*window\s*=\s*"address:([^"]+)"\s*\}/);
        if (m) { dispatchMango("killclient", "", m[1]); return; }
        m = cmd.match(/hl\.dsp\.window\.move\(\{\s*workspace\s*=\s*(\d+)([^}]*)\}/);
        if (m) {
            const addrM = m[2].match(/window\s*=\s*"address:([^"]+)"/);
            const addr = addrM ? addrM[1] : "";
            // follow=true -> plain move (tag follows); false/absent -> tagsilent.
            if (/follow\s*=\s*true/.test(m[2])) dispatchMango("tag", m[1] + ",1", addr);
            else dispatchMango("tagsilent", m[1], addr);
            return;
        }
        m = cmd.match(/hl\.dsp\.window\.swap\(\{\s*window\s*=\s*"address:([^"]+)"/);
        if (m) { dispatchMango("exchange_client", "", m[1]); return; }
        if (/hl\.dsp\.window\.pin\(/.test(cmd)) {
            const mm = cmd.match(/window\s*=\s*"address:([^"]+)"/);
            dispatchMango("toggleglobal", "", mm ? mm[1] : ""); return;
        }
        // toggle_special is bound natively in Keybinds.conf (toggle_special_tag); no translator branch.
        m = cmd.match(/hl\.dsp\.window\.move\(\{\s*x\s*=\s*"?(-?[\d.]+)"?\s*,\s*y\s*=\s*"?(-?[\d.]+)"?([^}]*)\}/);
        if (m) {
            const addrM = m[3].match(/window\s*=\s*"address:([^"]+)"/);
            dispatchMango("movewin", Math.round(parseFloat(m[1])) + "," + Math.round(parseFloat(m[2])), addrM ? addrM[1] : "");
            return;
        }
        console.log("[MangoData] untranslated dispatch:", cmd);
    }

    // ── get (one-shot) ───────────────────────────────────────────────
    function _applyClientsJson(text) {
        try { const j = JSON.parse(text); if (j && j.error) return; root._clients = j.clients ?? []; root._rebuild(); root._scheduleLayersRefresh(); }
        catch (e) { console.log("[MangoData] clients parse:", e); }
    }
    function _applyMonitorsJson(text) {
        try { const j = JSON.parse(text); if (j && j.error) return; root._monitors = j.monitors ?? []; root._rebuild(); root._scheduleLayersRefresh(); }
        catch (e) { console.log("[MangoData] monitors parse:", e); }
    }
    function _applyTagsJson(text) {
        try { const j = JSON.parse(text); if (j && j.error) return; root._allTags = j.all_tags ?? j.tags ?? null; root._rebuild(); root._scheduleLayersRefresh(); }
        catch (e) { console.log("[MangoData] tags parse:", e); }
    }
    function _applyLayersJson(text) {
        try { const j = JSON.parse(text); if (j && j.error) return; root._layersRaw = j.layers ?? []; root._rebuild(); }
        catch (e) { console.log("[MangoData] layers parse:", e); }
    }

    Process { id: getClients; command: ["mmsg", "get", "all-clients"]; stdout: StdioCollector { onStreamFinished: root._applyClientsJson(text) } }
    Process { id: getMonitors; command: ["mmsg", "get", "all-monitors"]; stdout: StdioCollector { onStreamFinished: root._applyMonitorsJson(text) } }
    Process { id: getTags; command: ["mmsg", "get", "all-tags"]; stdout: StdioCollector { onStreamFinished: root._applyTagsJson(text) } }
    Process { id: getLayers; command: ["mmsg", "get", "all-layers"]; stdout: StdioCollector { onStreamFinished: root._applyLayersJson(text) } }

    // ── watch (streams) ──────────────────────────────────────────────
    Process {
        id: watchClients; command: ["mmsg", "watch", "all-clients"]
        stdout: SplitParser { splitMarker: "\n"; onRead: (line) => { if (line.trim().length > 0) { root._clientsBackoff = 1000; root._applyClientsJson(line); } } }
        onExited: (code, status) => root._scheduleWatchRestart(clientsRestart, "_clientsBackoff")
    }
    Process {
        id: watchMonitors; command: ["mmsg", "watch", "all-monitors"]
        stdout: SplitParser { splitMarker: "\n"; onRead: (line) => { if (line.trim().length > 0) { root._monitorsBackoff = 1000; root._applyMonitorsJson(line); } } }
        onExited: (code, status) => root._scheduleWatchRestart(monitorsRestart, "_monitorsBackoff")
    }
    Process {
        id: watchTags; command: ["mmsg", "watch", "all-tags"]
        stdout: SplitParser { splitMarker: "\n"; onRead: (line) => { if (line.trim().length > 0) { root._tagsBackoff = 1000; root._applyTagsJson(line); } } }
        onExited: (code, status) => root._scheduleWatchRestart(tagsRestart, "_tagsBackoff")
    }
    Timer { id: clientsRestart; interval: 1000; onTriggered: { if (root._isMango()) watchClients.running = true; } }
    Timer { id: monitorsRestart; interval: 1000; onTriggered: { if (root._isMango()) watchMonitors.running = true; } }
    Timer { id: tagsRestart; interval: 1000; onTriggered: { if (root._isMango()) watchTags.running = true; } }
    // Coalesces on-demand layer refreshes: one updateLayers() per event burst.
    Timer {
        id: layersRefreshDebounce
        interval: 150
        onTriggered: {
            if (!root._isMango() || root.getLayers.running) return;
            root.updateLayers();
        }
    }
    // covers layer-only changes (no mango watch for all-layers)
    Timer {
        id: layersFallbackPoll
        interval: 3000
        repeat: true
        running: root._isMango()
        onTriggered: {
            if (!root._isMango() || root.getLayers.running) return;
            root.updateLayers();
        }
    }

    // Layers have no watch stream upstream (ipc.c watch list), so they are
    // refreshed on demand: the _apply*Json handlers schedule a coalesced
    // updateLayers() via _scheduleLayersRefresh() (short debounce timer),
    // at startup via updateAll(), and manually by callers.
    // Layer-only changes (mango layer.c arrange_layers / last_open_surface)
    // emit no watch for all-layers, so a slow fallback poll also calls
    // updateLayers().

    Component.onCompleted: {
        if (!_isMango()) return;
        updateAll();
        watchClients.running = true;
        watchMonitors.running = true;
        watchTags.running = true;
    }
}
