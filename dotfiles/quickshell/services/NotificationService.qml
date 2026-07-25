pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Scope {
    readonly property var notifications: server.trackedNotifications
    readonly property int count: server.trackedNotifications.values?.length ?? 0

    function dismissAll() {
        const entries = server.trackedNotifications.values ?? []
        for (let i = entries.length - 1; i >= 0; --i)
            entries[i].dismiss()
    }

    NotificationServer {
        id: server
        actionsSupported: true
        actionIconsSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        keepOnReload: true
        onNotification: notification => notification.tracked = true
    }
}
