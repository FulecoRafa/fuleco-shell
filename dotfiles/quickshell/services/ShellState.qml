pragma Singleton
import QtQuick

QtObject {
    property string panel: ""

    function toggle(name) {
        panel = panel === name ? "" : name
    }

    function close() {
        panel = ""
    }
}
