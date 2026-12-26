pragma Singleton
import QtQuick
import Scancore

// Motion tokens. Durations collapse to zero when "Reduce motion" is on and
// stretch or shrink with the animation speed setting, so every animation in
// the app respects both by using these.
QtObject {
    id: motion
    // Safely guarded Android OS signals (works on desktop & QML test stubs).
    readonly property bool lowRamDevice: typeof App.lowRamDevice === "boolean" && App.lowRamDevice
    readonly property bool systemReducedMotion: typeof App.systemReducedMotion === "boolean" && App.systemReducedMotion
    // Auto-enable performanceMode on low-RAM devices only when user has not explicitly set it.
    readonly property bool performanceMode: App.settings.performanceMode !== undefined
        ? App.settings.performanceMode === true
        : lowRamDevice
    // E-ink screens redraw slowly and ghost: no motion there either.
    readonly property bool reducedMotion: App.settings.reducedMotion === true || systemReducedMotion || App.settings.eink === true
    readonly property bool reduced: reducedMotion
    // Animation speed multiplier (0.5..2.0, default 1.0). Accepts both numeric
    // values from Appearance Studio and legacy preset strings.
    readonly property real speed: {
        const raw = App.settings.motionSpeed
        if (raw === undefined || raw === null || raw === "") return 1.0
        if (typeof raw === "string") {
            if (raw === "relaxed") return 0.74
            if (raw === "snappy") return 1.43
            if (raw === "default") return 1.0
        }
        const n = Number(raw)
        return !isNaN(n) && n > 0 ? Math.min(2.0, Math.max(0.5, n)) : 1.0
    }
    // Animation intensity (0.0..1.5, default 1.0) controlling overshoot/scale amplitude.
    readonly property real intensity: {
        if (reduced) return 0.0
        const raw = App.settings.motionIntensity
        if (raw === undefined || raw === null || raw === "") return performanceMode ? 0.5 : 1.0
        const n = Number(raw)
        return isNaN(n) ? 1.0 : Math.min(1.5, Math.max(0.0, n))
    }
    readonly property bool sharedTransitions: !reduced && App.settings.sharedTransitions !== false
    // Duration multiplier derived from speed and performance mode.
    readonly property real scale: performanceMode ? Math.min(0.65, 1.0 / speed) : (1.0 / speed)

    function ms(base) { return reduced ? 0 : Math.round(base * scale) }

    readonly property int instant: ms(90)
    readonly property int fast: ms(150)
    readonly property int standardMs: ms(220)
    readonly property int normal: ms(240)
    readonly property int expressiveMs: ms(340)
    readonly property int slow: ms(380)
    readonly property int emphasizedMs: ms(420)
    readonly property int page: ms(420)
    readonly property int hero: ms(520)
    // One page taking over from another: the old one is gone before the new
    // one shows, so neither is ever seen through the other.
    readonly property int leave: ms(80)
    readonly property int arriveDelay: ms(60)
    readonly property int arrive: ms(220)
    // From one tab to the next, side by side.
    readonly property int turn: ms(300)

    // Cubic bezier control points for Easing.BezierSpline.
    readonly property var standard: [0.2, 0, 0, 1, 1, 1]
    readonly property var expressive: [0.22, 1.0, 0.36, 1.0, 1, 1]
    readonly property var emphasized: [0.3, 0, 0, 1, 1, 1]
    readonly property var decelerate: [0.05, 0.7, 0.1, 1, 1, 1]
    readonly property var accelerate: [0.3, 0, 0.8, 0.15, 1, 1]
    readonly property var spring: [0.34, 1.36, 0.64, 1, 1, 1]

    // Material 3 Expressive spring tokens:
    // Spatial (position/size/scale/shape — subtle overshoot).
    readonly property var spatialFast: ({ dampingRatio: 0.6, stiffness: 800, durationMs: ms(260) })
    readonly property var spatialDefault: ({ dampingRatio: 0.8, stiffness: 380, durationMs: ms(360) })
    readonly property var spatialSlow: ({ dampingRatio: 0.8, stiffness: 200, durationMs: ms(500) })
    // Effects (opacity/color — critically damped, zero overshoot).
    readonly property var effectsFast: ({ dampingRatio: 1.0, stiffness: 3800, durationMs: ms(150) })
    readonly property var effectsDefault: ({ dampingRatio: 1.0, stiffness: 1600, durationMs: ms(220) })
    readonly property var effectsSlow: ({ dampingRatio: 1.0, stiffness: 800, durationMs: ms(320) })

    function dampingFor(token) {
        if (!token || !token.stiffness) return 17
        const zeta = token.dampingRatio !== undefined ? token.dampingRatio : 0.8
        return 2 * zeta * Math.sqrt(token.stiffness)
    }

    // Flings. Android lets a finger throw a list at up to 8000 dp/s and lets
    // it glide out for a second or two; Qt's own limits (2500 px/s, braking
    // at 1500 px/s²) and the harder braking used before stopped a swipe
    // within a second of the finger lifting (#22). Settings → Interface →
    // Fling glide picks the braking.
    readonly property string flingGlide: App.settings.flingGlide || "default"
    readonly property real flickVelocity: Theme.touch ? 11000 : 5000
    readonly property real flickDeceleration: Theme.touch ? (({ short: 3000, long: 1000 })[flingGlide] || 1600)
                                                          : (({ short: 3500, long: 1250 })[flingGlide] || 2000)

    function stagger(index) {
        return ms(Math.min(index, 16) * 24)
    }

    // How a dialog, a sheet or a panel comes and goes: the same everywhere
    // (some used to appear and vanish in one frame).
    readonly property Transition popIn: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: motion.normal; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 1 - 0.05 * motion.intensity; to: 1; duration: motion.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: motion.spring }
        }
    }
    readonly property Transition popOut: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; to: 0; duration: motion.fast }
            NumberAnimation { property: "scale"; to: 1 - 0.03 * motion.intensity; duration: motion.fast }
        }
    }
}
