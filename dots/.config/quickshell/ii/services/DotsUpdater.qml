pragma Singleton

import qs
import QtQuick
import Quickshell

Singleton {
    id: root

    function runSystemUpdate() {
        Quickshell.execDetached([
            "kitty", "--hold",
            "fish", "-i", "-l", "-c",
            "if type -q yay; yay -Syu --combinedupgrade=false; else if type -q paru; paru -Syu; else; sudo pacman -Syu; end"
        ])
        Qt.callLater(() => GlobalStates.settingsOpen = false)
    }

    function runUpdateDots() {
        const updateScript = `
            set -e
            DIR="$HOME/.config/quickshell/ii"
            TMP=$(mktemp -d)
            git clone --depth 1 https://github.com/Collalaoo/dots-mangowm.git "$TMP/repo"
            rm -rf "$DIR-old"
            mv "$DIR" "$DIR-old"
            mv "$TMP/repo/dots/.config/quickshell/ii" "$DIR"

            pkill -f 'qs -c ii' 2>/dev/null || true
            for i in $(seq 20); do pgrep -f 'qs -c ii' >/dev/null || break; sleep 0.1; done
            setsid qs -c ii >/tmp/qs.log 2>&1 < /dev/null &
            disown

            rm -rf "$DIR-old" "$TMP"
        `

        Quickshell.execDetached(["kitty", "--hold", "bash", "-c", updateScript])
        Qt.callLater(() => GlobalStates.settingsOpen = false)
    }
}
