pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.panels.lock
import QtQuick
import Quickshell
import Quickshell.Io
LockScreen {
    id: root

    property var savedWorkspaces: ({})
    property var pushedTargets: ({})
    property string lastProcessedLockWall: ""
    property bool lastProcessedDarkmode: Appearance.m3colors.darkmode

    function occupiedWorkspaceIds() {
        var ids = new Set()
        var list = HyprlandData.workspaces
        for (var k = 0; k < list.length; ++k) {
            if ((list[k].clients ?? list[k].windows ?? 0) > 0) {
                ids.add(list[k].id)
            }
        }
        return ids
    }

    function nearestEmptyWorkspace(from, taken) {
        var id = Math.max(from, 0) + 1
        var maxTag = HyprlandData.tagCount || 9
        while (id <= maxTag && taken.has(id)) {
            id++
        }
        return id <= maxTag ? id : Math.max(from, 1)
    }

    function _focusMonitorAndTag(monName, tagId) {
        HyprlandData.dispatchMango("focusmon", "name:" + monName);
        HyprlandData.dispatchMango("view", tagId + ",0");
    }

    function pushWorkspaces() {
        var currents = {}
        var taken = root.occupiedWorkspaceIds()
        for (var i = 0; i < Quickshell.screens.length; ++i) {
            var current = HyprlandData.monitorFor(Quickshell.screens[i])?.activeWorkspace?.id
            if (current == undefined) {
                return
            }
            currents[Quickshell.screens[i].name] = current
            taken.add(current)
        }

        var saved = {}
        var targets = {}
        for (var name in currents) {
            if (root.pushedTargets[name] === currents[name]) {
                saved[name] = root.savedWorkspaces[name]
                targets[name] = currents[name]
                continue
            }
            var target = root.nearestEmptyWorkspace(currents[name], taken)
            taken.add(target)
            saved[name] = currents[name]
            targets[name] = target
            if (target !== currents[name]) root._focusMonitorAndTag(name, target)
        }
        root.savedWorkspaces = saved
        root.pushedTargets = targets
    }

    Timer {
        id: restoreTimer
        interval: 150
        repeat: false
        onTriggered: {
            for (var j = 0; j < Quickshell.screens.length; ++j) {
                var monName = Quickshell.screens[j].name
                var wsId = root.savedWorkspaces[monName]
                if (wsId !== undefined) root._focusMonitorAndTag(monName, wsId)
            }
            root.pushedTargets = ({})
        }
    }

    lockSurface: LockSurface {
        context: root.context
    }

    Process {
        id: lockThemeProc
        command: ["bash", "-c",
            `${Directories.wallpaperSwitchScriptPath} --mode ${Appearance.m3colors.darkmode ? "dark" : "light"} --colors_lock --image '${Config.options.background.lockWall}'`
        ]
        onExited: {
            MaterialThemeLoader.useLockTheme()
            root.lastProcessedLockWall = Config.options.background.lockWall
            root.lastProcessedDarkmode = Appearance.m3colors.darkmode
        }
    }

    Connections {
        target: GlobalStates
        function onScreenLockedChanged() {
            var wallChanged = Config.options.background.lockWall !== root.lastProcessedLockWall
            var modeChanged = Appearance.m3colors.darkmode !== root.lastProcessedDarkmode

            if (GlobalStates.screenLocked) {
                if (Config.options.background.lockWall !== "" && (wallChanged || modeChanged)) {
                    lockThemeProc.running = true
                } else if (Config.options.background.lockWall !== "") {
                    MaterialThemeLoader.useLockTheme()
                }
                
                if (WM.compositor === "niri") {
                    return;
                }

                root.pushWorkspaces()
            } else {
                if (Config.options.background.lockWall !== "") {
                    MaterialThemeLoader.useLiveTheme()
                }
                if (WM.compositor !== "niri") {
                    restoreTimer.start()
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens
        delegate: Scope {
            required property ShellScreen modelData
            property bool shouldPush: GlobalStates.screenLocked
            property string targetMonitorName: modelData.name
            property int verticalMovementDistance: modelData.height
            property int horizontalSqueeze: modelData.width * 0.2
        }
    }
}
