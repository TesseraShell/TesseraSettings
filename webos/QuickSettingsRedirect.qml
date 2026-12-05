import QtQuick 2.12
import SystemUIComponent 1.0
import WebOSServices 1.0

StarfishSystemUIWindow {
    id: root
    objectName: "starfishSystemUIWindow"

    Service {
        id: samService
        appId: "com.webos.app.quicksettings"
    }

    Connections {
        target: root.lifeCycleStatus
        onLaunch: {
            if (payload && payload.reason === "preload") {
                return;
            }
            root.hide();
            var params = (payload && payload.params) ? payload.params : {};
            params.source = "quicksettings";
            samService.call(
                "luna://com.webos.applicationManager",
                "/launch",
                JSON.stringify({
                    "id": "com.palm.app.settings",
                    "params": params
                })
            );
        }
        onClose: {
            if (payload && payload.reason === "powerSuspend") {
                root.exit();
            } else {
                root.hide();
            }
        }
    }
}
