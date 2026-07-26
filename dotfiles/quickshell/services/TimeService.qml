pragma Singleton
import QtQuick
import Quickshell

Scope {
    id: root

    property string selectedTab: "timer"

    property int timerDuration: 25 * 60
    property int timerRemaining: timerDuration
    property bool timerRunning: false

    property int stopwatchMs: 0
    property int stopwatchAccumulatedMs: 0
    property double stopwatchStartedAt: 0
    property bool stopwatchRunning: false
    property var laps: []

    readonly property alias alarms: alarmModel
    property string lastAlarmKey: ""

    function pad(value, width) { return String(value).padStart(width, "0") }

    function formatSeconds(total) {
        const safe = Math.max(0, Math.floor(total))
        const hours = Math.floor(safe / 3600)
        const minutes = Math.floor((safe % 3600) / 60)
        const seconds = safe % 60
        return (hours > 0 ? pad(hours, 2) + ":" : "") + pad(minutes, 2) + ":" + pad(seconds, 2)
    }

    function formatStopwatch(ms) {
        const safe = Math.max(0, Math.floor(ms))
        const minutes = Math.floor(safe / 60000)
        const seconds = Math.floor((safe % 60000) / 1000)
        const centiseconds = Math.floor((safe % 1000) / 10)
        return pad(minutes, 2) + ":" + pad(seconds, 2) + "." + pad(centiseconds, 2)
    }

    function timerPart(part) {
        if (part === "hours") return Math.floor(timerRemaining / 3600)
        if (part === "minutes") return Math.floor((timerRemaining % 3600) / 60)
        return timerRemaining % 60
    }

    function adjustTimer(part, delta) {
        timerRunning = false
        let hours = timerPart("hours")
        let minutes = timerPart("minutes")
        let seconds = timerPart("seconds")
        if (part === "hours") hours = (hours + delta + 24) % 24
        if (part === "minutes") minutes = (minutes + delta + 60) % 60
        if (part === "seconds") seconds = (seconds + delta + 60) % 60
        timerDuration = Math.max(1, hours * 3600 + minutes * 60 + seconds)
        timerRemaining = timerDuration
    }

    function setTimer(seconds) {
        timerRunning = false
        timerDuration = Math.max(1, seconds)
        timerRemaining = timerDuration
    }

    function toggleTimer() { timerRunning = !timerRunning }
    function resetTimer() { timerRunning = false; timerRemaining = timerDuration }

    function toggleStopwatch() {
        if (stopwatchRunning) {
            stopwatchAccumulatedMs = stopwatchMs
            stopwatchRunning = false
        } else {
            stopwatchStartedAt = Date.now()
            stopwatchRunning = true
        }
    }

    function resetStopwatch() {
        stopwatchRunning = false
        stopwatchMs = 0
        stopwatchAccumulatedMs = 0
        laps = []
    }

    function addLap() {
        if (stopwatchMs <= 0) return
        const next = laps.slice()
        next.unshift(stopwatchMs)
        laps = next.slice(0, 8)
    }

    function toggleAlarm(index) {
        alarmModel.setProperty(index, "enabled", !alarmModel.get(index).enabled)
    }

    function addAlarm() {
        const date = new Date(Date.now() + 3600000)
        alarmModel.append({
            hour: date.getHours(),
            minute: date.getMinutes(),
            label: "NEW ALARM",
            repeat: "ONE-SHOT",
            enabled: true
        })
    }

    ListModel {
        id: alarmModel
        ListElement { hour: 6; minute: 30; label: "SHIFT START"; repeat: "MON–FRI"; enabled: true }
        ListElement { hour: 13; minute: 45; label: "DEPOT CHECK"; repeat: "DAILY"; enabled: true }
        ListElement { hour: 21; minute: 0; label: "WIND DOWN"; repeat: "SUN"; enabled: false }
    }

    Timer {
        interval: 1000
        running: root.timerRunning
        repeat: true
        onTriggered: {
            if (root.timerRemaining > 1) {
                root.timerRemaining--
            } else {
                root.timerRemaining = 0
                root.timerRunning = false
                Quickshell.execDetached(["notify-send", "-u", "critical", "TIMER COMPLETE", "MARATHON CHRONO REACHED ZERO."])
            }
        }
    }

    Timer {
        interval: 50
        running: root.stopwatchRunning
        repeat: true
        onTriggered: root.stopwatchMs = root.stopwatchAccumulatedMs + Date.now() - root.stopwatchStartedAt
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            const now = new Date()
            const key = now.getFullYear() + "-" + now.getMonth() + "-" + now.getDate() + "-" + now.getHours() + "-" + now.getMinutes()
            if (now.getSeconds() > 1 || key === root.lastAlarmKey) return
            for (let index = 0; index < alarmModel.count; ++index) {
                const alarm = alarmModel.get(index)
                if (alarm.enabled && alarm.hour === now.getHours() && alarm.minute === now.getMinutes()) {
                    root.lastAlarmKey = key
                    Quickshell.execDetached(["notify-send", "-u", "critical", "ALARM " + root.pad(alarm.hour, 2) + ":" + root.pad(alarm.minute, 2), alarm.label])
                    break
                }
            }
        }
    }
}
