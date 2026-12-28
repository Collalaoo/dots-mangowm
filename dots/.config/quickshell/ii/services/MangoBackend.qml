pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// MangoWM backend for WM.qml. State comes from MangoData (the mmsg JSON
// service); actions go through `mmsg dispatch`. Window ids are Mango client
// ids (decimal strings), workspace ids are tag numbers (1..tag_num).
Scope {
    id: root
    property var windowList: []
    property var workspaces: []
    property var workspaceById: ({})
    property var activeWorkspace: null
    property var monitors: []
    property var focusedMonitor: null

    function switchWorkspaceRelative(direction) {
        MangoData.dispatchMango(direction === "next" ? "viewtoright" : "viewtoleft", "0");
    }
    function normalizeWindow(w) {
        return {
            id: String(w.mangoId ?? MangoData._idFromAddr(w.address)),
            address: w.address,
            title: w.title ?? "",
            appId: w.class ?? w.appId ?? "",
            class: w.class ?? w.appId ?? "",
            workspaceId: w.workspace?.id ?? -1,
            focused: w.focused ?? false,
            width: w.width ?? w.size?.[0] ?? 0,
            height: w.height ?? w.size?.[1] ?? 0,
            monitorName: w.monitorName ?? ""
        };
    }
    function focusWindow(id) { MangoData.dispatchMango("focusid", "", id); }
    function closeWindow(id) { MangoData.dispatchMango("killclient", "", id); }
    function switchWorkspace(id) { MangoData.dispatchMango("view", String(id) + ",0"); }
    function moveWindowToWorkspace(id, wsId) { MangoData.dispatchMango("tagsilent", String(wsId), id); }

    function monitorFor(screen) {
        if (!screen) return root.focusedMonitor;
        return root.monitors.find(m => m.name === screen.name) ?? root.focusedMonitor;
    }
    function activeWorkspaceForMonitor(monitorName) {
        if (!monitorName) return root.activeWorkspace;
        return root.workspaces.find(ws => ws.monitor === monitorName && ws.active)
            ?? root.workspaces.find(ws => ws.monitor === monitorName) ?? null;
    }
    function biggestWindowForWorkspace(wsId) {
        const wins = root.windowList.filter(w => w.workspaceId == wsId);
        if (wins.length === 0) return null;
        return wins.reduce((a, b) => (a.width * a.height >= b.width * b.height ? a : b));
    }
    function fullscreenOnMonitor(monitorName) {
        const ws = root.activeWorkspaceForMonitor(monitorName);
        return ws ? (ws.hasfullscreen ?? false) : false;
    }
    function monitorGeometry(screen) {
        const m = root.monitorFor(screen);
        if (!m) return { x: 0, y: 0, scale: 1 };
        return { x: m.x, y: m.y, scale: m.scale };
    }

    function refresh() {
        windowList = MangoData.windowList.map(normalizeWindow);
        workspaces = MangoData.workspaces;
        workspaceById = MangoData.workspaceById;
        activeWorkspace = MangoData.activeWorkspace;
        monitors = MangoData.monitors;
        focusedMonitor = MangoData.focusedMonitor;
    }
    Component.onCompleted: refresh()

    Connections {
        target: MangoData
        function onWindowListChanged() { root.refresh(); }
        function onWorkspacesChanged() { root.refresh(); }
        function onMonitorsChanged() { root.refresh(); }
        function onFocusedMonitorChanged() { root.refresh(); }
    }
}
