// Corner + registration marks used on every panel — exact design detail
import QtQuick
import ".."

Item {
    anchors.fill: parent

    readonly property color markColor: Appearance.lineStrong
    readonly property string markText: "+"
    readonly property int    markSize: 14

    // Top-left
    Text { x: 0; y: 0; text: markText; color: markColor; font { family: Appearance.fontMono; pixelSize: markSize } }
    // Top-right
    Text { x: parent.width - markSize; y: 0; text: markText; color: markColor; font { family: Appearance.fontMono; pixelSize: markSize } }
    // Bottom-left
    Text { x: 0; y: parent.height - markSize; text: markText; color: markColor; font { family: Appearance.fontMono; pixelSize: markSize } }
    // Bottom-right
    Text { x: parent.width - markSize; y: parent.height - markSize; text: markText; color: markColor; font { family: Appearance.fontMono; pixelSize: markSize } }
}
