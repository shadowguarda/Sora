import QtQuick
import QtQuick.Effects
import Scancore

// One liquid glass surface: up to four rounded shapes (in this item's
// coordinates) joined by a smooth union, over GlassScene.backdrop.
//   shapes: [{ x, y, w, h, r, lift (0..1), inset (a lens inside) }]
// Things on the glass go in a GlassInk on top (they are inked by what is
// behind). Where shaders cannot run, a plain see-through fill instead.
Item {
    id: surface
    property var shapes: []
    property real merge: 18
    property real blurPx: 3
    property real wave: 8
    property real waveScale: 70
    property real seed: 3
    property real tint: 0.12
    property color tintColor: "white"
    property real bend: 12
    property real rimWidth: 16
    // A soft, close shadow under the outer shapes.
    property bool shadow: true

    // What this glass shows: the window's stage for the bars; glass inside
    // a page sets the layer right behind it (the hero art, the wallpaper).
    property Item backdrop: GlassScene.backdrop
    readonly property bool shaded: !Motion.performanceMode && !!backdrop && GraphicsInfo.api !== GraphicsInfo.Software

    // Effective shader parameters driven by centralized Theme.glass* tokens.
    readonly property real opacityScale: Theme.dark ? (Theme.glassOpacity / 0.72) : (Theme.glassOpacity / 0.82)
    readonly property real effectiveBlurPx: surface.blurPx * (Theme.glassBlur / 0.55)
    readonly property real effectiveWave: surface.wave * Math.min(1.5, Math.max(0, Motion.intensity))
    readonly property real effectiveTint: Theme.clamp(surface.tint * opacityScale + (Theme.glassTint - 0.12), 0.0, 0.92, surface.tint)
    readonly property real effectiveBend: surface.bend * Math.min(1.8, Math.max(0, Theme.glassHighlight / 0.16))

    // Where this item is on the backdrop, 0..1. mapToItem is not a binding:
    // every ancestor's position is read here, so a move anywhere redoes it.
    readonly property rect area: {
        if (!surface.visible || !surface.shaded) return Qt.rect(0, 0, 1, 1)
        const b = surface.backdrop
        if (!b || b.width <= 0 || b.height <= 0) return Qt.rect(0, 0, 1, 1)
        let moved = b.x + b.y + b.width + b.height + surface.width + surface.height
        for (let p = surface; p; p = p.parent) moved += p.x + p.y + p.scale
        const at = surface.mapToItem(b, 0, 0)
        return Qt.rect(at.x / b.width, at.y / b.height, surface.width / b.width, surface.height / b.height)
    }

    // A shape with no size (a droplet melted away) is moved far off the
    // surface: at zero width it would still leave a one-pixel line.
    function shape(i) {
        const s = shapes[i]
        return s && s.w >= 1 && s.h >= 1 ? Qt.vector4d(s.x, s.y, s.w, s.h) : Qt.vector4d(-10000, -10000, 1, 1)
    }
    function field(i, key, fallback) { const s = shapes[i]; return s && s[key] !== undefined ? s[key] : fallback }
    function isDefaultTint() {
        return Math.abs(surface.tintColor.r - 1) < 0.01
            && Math.abs(surface.tintColor.g - 1) < 0.01
            && Math.abs(surface.tintColor.b - 1) < 0.01
    }

    // Shadows: strictly gated off in performance mode, software rendering, or zero shadow.
    Item {
        id: shadowShapes
        anchors.fill: parent
        visible: surface.shadow && !Motion.performanceMode && surface.shaded && Theme.glassShadow > 0.01
        layer.enabled: visible
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Theme.alpha("#000000", Math.min(0.85, 0.55 * Theme.glassShadow))
            shadowBlur: Math.max(0.15, Math.min(0.85, 0.25 + 0.55 * Theme.glassShadow))
            shadowVerticalOffset: 6
        }
        Repeater {
            model: shadowShapes.visible ? surface.shapes.length : 0
            Rectangle {
                required property int index
                readonly property var s: surface.shapes[index] || ({})
                visible: !s.inset && s.w > 6 && s.h > 6
                x: (s.x || 0) + 2; y: (s.y || 0) + 2
                width: Math.max(0, (s.w || 0) - 4); height: Math.max(0, (s.h || 0) - 4)
                radius: Math.max(0, Math.min(s.r || 0, Math.min(width, height) / 2))
                color: "black"
            }
        }
    }

    ShaderEffect {
        anchors.fill: parent
        visible: surface.shaded
        property Item backdrop: surface.backdrop
        readonly property size size: Qt.size(width, height)
        readonly property rect area: surface.area
        readonly property size texel: surface.backdrop ? Qt.size(1 / surface.backdrop.width, 1 / surface.backdrop.height) : Qt.size(0, 0)
        readonly property vector4d s0: surface.shape(0)
        readonly property vector4d s1: surface.shape(1)
        readonly property vector4d s2: surface.shape(2)
        readonly property vector4d s3: surface.shape(3)
        readonly property vector4d radii: Qt.vector4d(surface.field(0, "r", 0), surface.field(1, "r", 0), surface.field(2, "r", 0), surface.field(3, "r", 0))
        readonly property vector4d lift: Qt.vector4d(surface.field(0, "lift", 0), surface.field(1, "lift", 0), surface.field(2, "lift", 0), surface.field(3, "lift", 0))
        readonly property vector4d inset: Qt.vector4d(surface.field(0, "inset", false) ? 1 : 0, surface.field(1, "inset", false) ? 1 : 0,
                                                     surface.field(2, "inset", false) ? 1 : 0, surface.field(3, "inset", false) ? 1 : 0)
        readonly property real count: Math.min(4, surface.shapes.length)
        readonly property real merge: surface.merge
        readonly property real blurPx: surface.effectiveBlurPx
        readonly property real wave: surface.effectiveWave
        readonly property real waveScale: surface.waveScale
        readonly property real seed: surface.seed
        readonly property real tint: surface.effectiveTint
        readonly property color tintColor: surface.tintColor
        readonly property real bend: surface.effectiveBend
        readonly property real rimWidth: surface.rimWidth
        fragmentShader: "qrc:/shaders/glass.frag.qsb"
    }

    // Zero-blur layered translucent graphite glass fallback (performanceMode /
    // software renderer / no backdrop). Zero offscreen FBOs, zero MultiEffect.
    Repeater {
        model: surface.shaded ? 0 : surface.shapes.length
        Rectangle {
            required property int index
            readonly property var s: surface.shapes[index] || ({})
            readonly property bool isInset: s.inset === true
            readonly property color baseFill: (surface.isDefaultTint() && Theme.dark) ? Theme.palette.surface : surface.tintColor
            readonly property real edgeInset: Math.max(4, radius * 0.65)
            visible: (s.w || 0) >= 1 && (s.h || 0) >= 1
            x: s.x || 0; y: s.y || 0; width: Math.max(0, s.w || 0); height: Math.max(0, s.h || 0)
            radius: Math.max(0, Math.min(s.r || 0, Math.min(width, height) / 2))
            color: isInset
                ? Theme.alpha(Theme.text, Theme.dark ? 0.13 : 0.09)
                : Theme.alpha(baseFill, Math.min(0.96, Math.max(0.28, Theme.glassOpacity)))
            border.width: 1
            border.color: Theme.alpha(Theme.dark ? "#FFFFFF" : "#0F172A",
                isInset ? Theme.glassBorderOpacity * 0.7 : Theme.glassBorderOpacity)

            // Subtle vertical inner sheen for layered depth without GPU blur.
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                visible: !parent.isInset && width > 4 && height > 4 && Theme.glassHighlight > 0.01
                radius: Math.max(0, parent.radius - 1)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.alpha("#FFFFFF", Theme.glassHighlight * (Theme.dark ? 0.55 : 0.85)) }
                    GradientStop { position: 0.4; color: Theme.alpha("#FFFFFF", Theme.glassHighlight * 0.1) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            // Crisp 1px directional specular top hairline.
            Rectangle {
                x: parent.edgeInset
                y: 0
                width: Math.max(0, parent.width - parent.edgeInset * 2)
                height: 1
                visible: !parent.isInset && width > 8 && parent.height > 12 && Theme.glassHighlight > 0.01
                color: Theme.alpha("#FFFFFF", Math.min(1, Theme.glassHighlight * (Theme.dark ? 0.95 : 1.0)))
            }

            // Subtle bottom rim hairline for grounded surface separation.
            Rectangle {
                x: parent.edgeInset
                y: Math.max(0, parent.height - 1)
                width: Math.max(0, parent.width - parent.edgeInset * 2)
                height: 1
                visible: !parent.isInset && width > 8 && parent.height > 12 && Theme.glassBorderOpacity > 0.01
                color: Theme.alpha(Theme.dark ? "#000000" : "#0F172A", Math.min(0.6, Theme.glassBorderOpacity * (Theme.dark ? 1.4 : 0.6)))
            }
        }
    }
}
