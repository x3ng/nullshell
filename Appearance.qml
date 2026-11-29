pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Notify Hyprland's opted-in appearance hook when the effective mode changes.
// Compositor palette colours belong to the user's Hyprland configuration.
// The optional native Settings portal independently reads the persisted mode.
Scope {
    id: root
    property string mode: ""
    property string compositorError: ""
    readonly property string error: compositorError
    property string applyingMode: ""
    property string appliedMode: ""
    property int compositorGeneration: 0
    property int applyingGeneration: 0

    onModeChanged: Qt.callLater(apply)

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "configreloaded") return;
            // Reload restores the disk snapshot, which can lag a live mode
            // change or be stale after a failed save. Reassert observed state.
            root.compositorGeneration++;
            root.appliedMode = "";
            Qt.callLater(root.apply);
        }
    }

    function apply() {
        if (mode !== "dark" && mode !== "light") return;
        if (update.running || mode === appliedMode || !Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")) return;
        applyingMode = mode;
        applyingGeneration = compositorGeneration;
        compositorError = "";
        update.command = ["hyprctl", "eval",
            "if type(_G.nullshellAppearance) == 'table' and type(_G.nullshellAppearance.apply) == 'function' then _G.nullshellAppearance.apply('" + applyingMode + "') end"];
        update.running = true;
    }

    Process {
        id: update
        stderr: StdioCollector {
            onStreamFinished: { if (text.trim()) console.warn("Hyprland appearance:", text.trim()); }
        }
        onExited: (code, status) => {
            if (code !== 0 || status !== 0) {
                root.compositorError = "Hyprland colour update failed (" + code + ")";
                console.error(root.compositorError);
            } else if (root.applyingGeneration === root.compositorGeneration) {
                root.appliedMode = root.applyingMode;
            }
            // Coalesce rapid changes, then apply the newest shell mode.
            if (root.mode !== root.applyingMode
                    || root.applyingGeneration !== root.compositorGeneration)
                Qt.callLater(root.apply);
        }
    }
}
