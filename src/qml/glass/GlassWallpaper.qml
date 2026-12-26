import QtQuick
import QtQuick.Effects
import Scancore

// The Glass mode's wallpaper behind the pages: uses only locally cached
// history art from the SQLite database (no automatic network calls). When no
// art is available, shows a subtle static Sora ambient dark gradient wash.
// Both MultiEffect blur layers are strictly gated off in performance mode or
// when Theme.glassBlur <= 0.01.
Item {
    id: wall
    property string section: "home"
    readonly property string media: ({ comics: "comic", novels: "novel", anime: "anime" })[section] || ""
    readonly property bool blurActive: !Motion.performanceMode && Theme.glassBlur > 0.01 && GraphicsInfo.api !== GraphicsInfo.Software

    // What was last opened locally, of this section's kind (or of any, when none).
    property var task: null
    property var anyTask: null
    function reload() {
        if (!visible) return
        task = Library.continueItems(media, 1)
        if (media !== "" && !anyTask) anyTask = Library.continueItems("", 1)
    }
    onMediaChanged: reload()
    onVisibleChanged: reload()
    Component.onCompleted: reload()
    Connections {
        target: Library
        // The art follows what was opened last, without reloading on every
        // progress save.
        function onChanged() { if (wall.visible) refresh.restart() }
    }
    Timer { id: refresh; interval: 1500; onTriggered: { wall.anyTask = null; wall.reload() } }

    function first(t) { return t && t.ok && t.result.length ? t.result[0] : null }
    readonly property var entry: first(task) || first(anyTask)
    readonly property string art: entry ? ((entry.extra && entry.extra.banner) || entry.cover || "") : ""
    readonly property string url: art ? App.image(art, entry ? entry.referer || "" : "") : ""

    // Two pictures: the one showing, and the next one loading behind it.
    property int front: 0
    onUrlChanged: {
        const back = front === 0 ? pictureB : pictureA
        if (url === (front === 0 ? pictureA : pictureB).source.toString()) return
        back.source = url
        if (back.status === Image.Ready) front = 1 - front
    }
    // Theme ground with a tasteful static Sora ambient gradient wash.
    Rectangle { anchors.fill: parent; color: Theme.base }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.alpha("#7C83FD", Theme.dark ? 0.07 : 0.05) }
            GradientStop { position: 0.42; color: Theme.alpha("#38BDF8", Theme.dark ? 0.03 : 0.02) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Two pictures: the one showing, and the next one loading behind it.
    // Reused directly (no MultiEffect, no duplicate decode) when blur is off.
    component Picture: Image {
        property bool shown: false
        anchors.fill: parent
        visible: !wall.blurActive && shown && status === Image.Ready
        opacity: wall.blurActive ? 1.0 : (Theme.dark ? 0.22 : 0.14)
        sourceSize.width: Motion.performanceMode ? 400 : 600
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Picture { id: pictureA; shown: wall.front === 0 && wall.url !== ""; onStatusChanged: if (status === Image.Ready && wall.front !== 0 && source.toString() === wall.url) wall.front = 0 }
    Picture { id: pictureB; shown: wall.front === 1 && wall.url !== ""; onStatusChanged: if (status === Image.Ready && wall.front !== 1 && source.toString() === wall.url) wall.front = 1 }

    component Blurred: MultiEffect {
        property bool shown: false
        anchors.fill: parent
        visible: wall.blurActive && opacity > 0
        opacity: shown && wall.blurActive ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.hero; easing.type: Easing.InOutQuad } }
        autoPaddingEnabled: false
        blurEnabled: wall.blurActive
        blur: wall.blurActive ? Math.min(1.0, Theme.glassBlur * 1.45) : 0
        blurMax: Math.round(40 * Math.min(1.25, Math.max(0.25, Theme.glassBlur / 0.55)))
        brightness: Theme.dark ? -0.3 : 0.42
        saturation: Theme.dark ? 0.35 : 0.05
    }
    Blurred { source: pictureA; shown: wall.blurActive && wall.front === 0 && pictureA.status === Image.Ready && wall.url !== "" }
    Blurred { source: pictureB; shown: wall.blurActive && wall.front === 1 && pictureB.status === Image.Ready && wall.url !== "" }
    // Light art (a pale banner) would still leave the ground pale: black,
    // not the theme's grey, takes it down further and keeps its colour.
    Rectangle {
        anchors.fill: parent
        visible: Theme.dark && wall.url !== ""
        color: "black"
        opacity: wall.blurActive ? 0.4 : 0.58
    }
}
