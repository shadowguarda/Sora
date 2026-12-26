pragma Singleton
import QtQuick
import Scancore

// Colour, type and shape tokens. The default palette follows the Sora AMOLED
// design language: deep #08090D canvas, layered graphite surfaces, cool
// violet-blue primary, soft cyan secondary and crisp neutral typography.
// The custom theme makes a whole palette from one window colour, and can add
// a background picture and a see-through window.
QtObject {
    id: theme

    readonly property string mode: App.settings.theme || "dark"
    // E-ink screens (Settings → Interface): black on white whatever the theme.
    readonly property bool eink: App.settings.eink === true
    readonly property bool custom: mode === "custom" && !eink
    // Settings → Theme: {name, base, windowOpacity, panelOpacity, background,
    // backgroundAnimated, backgroundFit, backgroundDim, backgroundBlur}.
    readonly property var customTheme: App.settings.customTheme || ({})
    readonly property color customBase: hexOr(customTheme.base, "#12141B")
    readonly property bool black: mode === "black" && !eink
    readonly property bool graphite: mode === "graphite" && !eink
    readonly property bool highContrast: mode === "highContrast" && !eink
    readonly property bool dark: eink ? false : custom ? isDark(customBase)
        : mode === "dark" || mode === "black" || mode === "graphite" || mode === "highContrast"
          || (mode === "system" && Qt.styleHints.colorScheme !== Qt.ColorScheme.Light)
    // Settings → Interface → Look: the Retro mode (tiles, panoramas and
    // pivots in the Windows Phone manner, retro/*.qml) instead of the
    // standard pages and navigation.
    readonly property bool retro: App.settings.uiMode === "retro"
    // The Glass mode: liquid glass navigation, controls, menus and sheets
    // over the pages (glass/*.qml, resources/shaders/glass.frag). Not on
    // e-ink, which cannot show it (GlassSurface falls back to a zero-blur
    // layered translucent surface in performance mode or without shaders).
    readonly property bool glass: App.settings.uiMode === "glass" && !eink

    // Base colours per theme. Settings draws its theme previews from these.
    readonly property var palettes: ({
        light: { bg: "#f7f8fa", sidebar: "#eef0f4", surface: "#ffffff", surface2: "#f1f3f7", surface3: "#e4e7ee",
                 border: "#e0e3ec", borderStrong: "#c8cddb", text: "#111318", textMuted: "#555966", textFaint: "#6e7382" },
        dark: { bg: "#08090D", sidebar: "#0C0E14", surface: "#12141B", surface2: "#1A1D27", surface3: "#232735",
                border: "#1E2230", borderStrong: "#30364B", text: "#F5F7FA", textMuted: "#9BA3B8", textFaint: "#717990" },
        graphite: { bg: "#101218", sidebar: "#141720", surface: "#181B24", surface2: "#222634", surface3: "#2C3142",
                    border: "#282D3E", borderStrong: "#3B4259", text: "#F3F5F9", textMuted: "#A2AABE", textFaint: "#7A8299" },
        highContrast: { bg: "#000000", sidebar: "#050608", surface: "#0B0C10", surface2: "#161922", surface3: "#212633",
                        border: "#4A5268", borderStrong: "#7A86A6", text: "#FFFFFF", textMuted: "#D6DCE8", textFaint: "#B4BDD0" },
        eink: { bg: "#ffffff", sidebar: "#ffffff", surface: "#ffffff", surface2: "#f2f2f2", surface3: "#dcdcdc",
                border: "#9a9a9a", borderStrong: "#000000", text: "#000000", textMuted: "#202020", textFaint: "#4a4a4a" },
        black: { bg: "#000000", sidebar: "#050508", surface: "#0a0b0f", surface2: "#12141b", surface3: "#1b1e28",
                 border: "#1f2330", borderStrong: "#2f3548", text: "#f5f6fa", textMuted: "#9ea4b8", textFaint: "#798096" }
    })
    readonly property var palette: eink ? palettes.eink
        : custom ? generate(customBase)
        : highContrast ? palettes.highContrast
        : graphite ? palettes.graphite
        : black ? palettes.black
        : dark ? palettes.dark
        : palettes.light

    // Centralized Sora Glass & Elevation tokens bound to App.settings.
    readonly property real glassOpacity: eink ? 1
        : numSetting(App.settings.glassOpacity, 0.25, 1.0, highContrast ? 0.92 : dark ? 0.72 : 0.82)
    readonly property real glassBlur: eink || Motion.performanceMode ? 0
        : numSetting(App.settings.glassBlur, 0.0, 1.0, 0.55)
    readonly property real glassTint: eink ? 0
        : numSetting(App.settings.glassTint, 0.0, 0.65, 0.12)
    readonly property real glassBorderOpacity: eink ? 0.6
        : numSetting(App.settings.glassBorderOpacity, 0.0, 1.0, highContrast ? 0.36 : dark ? 0.14 : 0.18)
    readonly property real glassHighlight: eink ? 0
        : numSetting(App.settings.glassHighlight, 0.0, 1.0, highContrast ? 0.24 : dark ? 0.16 : 0.28)
    readonly property real glassShadow: eink || Motion.performanceMode ? 0
        : numSetting(App.settings.glassShadow, 0.0, 1.0, 0.45)

    // Refined directional rim and elevation tokens.
    readonly property color rim: alpha(dark ? "#FFFFFF" : "#0F172A", glassBorderOpacity)
    readonly property color rimTop: alpha("#FFFFFF", Math.min(1, glassBorderOpacity + glassHighlight * 0.55))
    readonly property color rimBottom: alpha(dark ? "#FFFFFF" : "#0F172A", Math.max(0, glassBorderOpacity * 0.45))
    readonly property color elevation1: palette.surface
    readonly property color elevation2: palette.surface2
    readonly property color elevation3: palette.surface3
    readonly property color surfaceGlass: alpha(palette.surface, glassOpacity)

    // Surfaces over a background picture or a see-through window let it show:
    // panels by the theme's panel opacity, the page itself entirely.
    readonly property real windowOpacity: custom && Customize.translucentWindow ? clamp(Number(customTheme.windowOpacity), 0.3, 1, 1) : 1
    readonly property real panelOpacity: custom ? clamp(Number(customTheme.panelOpacity), 0.2, 1, 0.85) : 1
    readonly property string backgroundSource: custom && typeof customTheme.background === "string" ? customTheme.background : ""
    readonly property bool layered: backgroundSource.length > 0 || windowOpacity < 0.999

    // The window colour, always opaque; `bg` is the page, clear when layered.
    readonly property color base: palette.bg
    // Glass: the pages are over the wallpaper (or ambient wash), so cards are
    // layered translucent surfaces governed by glassOpacity.
    readonly property color bg: layered || glass ? alpha(palette.bg, 0) : palette.bg
    readonly property color sidebar: layered ? alpha(palette.sidebar, panelOpacity) : palette.sidebar
    readonly property color surface: glass ? alpha(palette.surface, glassOpacity)
        : layered ? alpha(palette.surface, Math.max(0.55, panelOpacity)) : palette.surface
    readonly property color surface2: glass ? alpha(palette.surface2, Math.min(1, glassOpacity + 0.06)) : palette.surface2
    readonly property color surface3: palette.surface3
    readonly property color border: highContrast ? palette.border : glass ? rim : palette.border
    readonly property color borderStrong: highContrast ? palette.borderStrong
        : glass ? alpha(palette.text, Math.min(1, glassBorderOpacity * 1.8)) : palette.borderStrong
    readonly property color text: palette.text
    // Glass, or a picture behind the pages: secondary text is the text
    // colour, see-through (as the drafts' 70% white): a grey mixed toward the
    // base vanishes over coloured ground.
    readonly property color textMuted: glass || layered ? alpha(palette.text, highContrast ? 0.88 : 0.72) : palette.textMuted
    readonly property color textFaint: glass || layered ? alpha(palette.text, highContrast ? 0.76 : 0.58) : palette.textFaint
    readonly property color overlay: dark ? Qt.rgba(0, 0, 0, 0.65) : Qt.rgba(0.1, 0.1, 0.12, 0.35)
    readonly property color danger: dark ? "#f87171" : "#dc2626"
    readonly property color success: dark ? "#4ade80" : "#16a34a"
    readonly property color warning: dark ? "#fbbf24" : "#d97706"
    // Filled rating stars (reviews): amber, black on e-ink.
    readonly property color starColor: eink ? "#000000" : dark ? "#fbbf24" : "#f59e0b"

    // Sora secondary accent: soft cyan, paired with cool violet-blue primary.
    readonly property color secondary: eink ? "#000000" : highContrast ? "#67E8F9" : dark ? "#38BDF8" : "#0284C7"
    readonly property color accentSecondary: secondary

    // Accent options; "sora" is the default cool violet-blue.
    readonly property var accents: ({
        sora: { dark: "#7c83fd", light: "#5b63f6", on: { dark: "#090a1a", light: "#ffffff" } },
        mono: { dark: "#f2f2f3", light: "#141416", on: { dark: "#0c0c0d", light: "#ffffff" } },
        violet: { dark: "#a78bfa", light: "#7c3aed", on: { dark: "#120a24", light: "#ffffff" } },
        ember: { dark: "#fb923c", light: "#ea580c", on: { dark: "#1f0d02", light: "#ffffff" } },
        sky: { dark: "#38bdf8", light: "#0284c7", on: { dark: "#02131d", light: "#ffffff" } },
        rose: { dark: "#fb7185", light: "#e11d48", on: { dark: "#22050b", light: "#ffffff" } },
        emerald: { dark: "#34d399", light: "#059669", on: { dark: "#03140d", light: "#ffffff" } },
        amber: { dark: "#fbbf24", light: "#b45309", on: { dark: "#1f1402", light: "#ffffff" } },
        indigo: { dark: "#818cf8", light: "#4f46e5", on: { dark: "#0b0c24", light: "#ffffff" } }
    })
    // In the order Settings shows them.
    readonly property var accentNames: ["sora", "violet", "indigo", "sky", "emerald", "amber", "ember", "rose", "mono"]
    // Windows Phone 8's twenty accents, for the Retro mode: one colour in
    // light and dark, white on it, as on the phones' tiles.
    readonly property var retroAccents: ({
        "retro-lime": "#a4c400", "retro-green": "#60a917", "retro-emerald": "#008a00", "retro-teal": "#00aba9",
        "retro-cyan": "#1ba1e2", "retro-cobalt": "#0050ef", "retro-indigo": "#6a00ff", "retro-violet": "#aa00ff",
        "retro-pink": "#f472d0", "retro-magenta": "#d80073", "retro-crimson": "#a20025", "retro-red": "#e51400",
        "retro-orange": "#fa6800", "retro-amber": "#f0a30a", "retro-yellow": "#e3c800", "retro-brown": "#825a2c",
        "retro-olive": "#6d8764", "retro-steel": "#647687", "retro-mauve": "#76608a", "retro-taupe": "#87794e"
    })
    readonly property var retroAccentNames: ["retro-lime", "retro-green", "retro-emerald", "retro-teal", "retro-cyan",
        "retro-cobalt", "retro-indigo", "retro-violet", "retro-pink", "retro-magenta", "retro-crimson", "retro-red",
        "retro-orange", "retro-amber", "retro-yellow", "retro-brown", "retro-olive", "retro-steel", "retro-mauve", "retro-taupe"]
    readonly property string retroAccent: retroAccents[App.settings.accent] || ""
    readonly property var accentSet: retroAccent ? ({ dark: retroAccent, light: retroAccent, on: { dark: "#ffffff", light: "#ffffff" } })
        : accents[App.settings.accent] || accents.sora
    // Optional Android 12+ Material You dynamic accent, safely guarded for stubs/desktop.
    readonly property string systemDynamicAccent: typeof App.dynamicAccent === "string" ? hexOr(App.dynamicAccent, "") : ""
    readonly property bool dynamicColorEnabled: App.settings.dynamicColor === true && !eink && !retro
    readonly property bool dynamicAccentActive: dynamicColorEnabled && systemDynamicAccent !== ""
    // Any colour, from the colour wheel.
    readonly property bool customAccent: App.settings.accent === "custom" && hexOr(App.settings.customAccent, "") !== ""
    readonly property color accent: eink ? "#000000"
        : customAccent ? App.settings.customAccent
        : dynamicAccentActive ? systemDynamicAccent
        : highContrast ? (dark ? "#9AA2FF" : "#3730A3")
        : retro && accentIsMono ? "#fa6800"
        : dark ? accentSet.dark : accentSet.light
    // Text and icons on the accent colour. (A name starting with "on" would be
    // read as a signal handler and silently never bound.)
    readonly property color accentInk: eink ? "#ffffff"
        : (customAccent || dynamicAccentActive || highContrast) ? contrastInk(accent)
        : retro && accentIsMono ? "#ffffff"
        : dark ? accentSet.on.dark : accentSet.on.light
    // Retro tiles (and its accent) are a colour, never white or black: the
    // website's "mono" accent gives the phones' orange instead.
    readonly property bool accentIsMono: !customAccent && !dynamicAccentActive && !retroAccent
        && (accents[App.settings.accent] || accents.sora) === accents.mono
    readonly property color tile: eink ? "#000000" : accentIsMono ? "#fa6800" : accent
    readonly property color tileInk: eink || accentIsMono || retroAccent ? "#ffffff" : accentInk

    // Novel reader page colours; "app" follows the app theme.
    readonly property var readingThemes: ({
        app: { label: qsTr("App"), bg: base, text: text, muted: textMuted, chrome: palette.surface },
        paper: { label: qsTr("Paper"), bg: "#f7f4ec", text: "#2a2925", muted: "#79766d", chrome: "#efebe1" },
        sepia: { label: qsTr("Sepia"), bg: "#efe3c8", text: "#4a3826", muted: "#8a7457", chrome: "#e6d8b9" },
        dark: { label: qsTr("Dark"), bg: "#17171a", text: "#d9d9de", muted: "#8b8b93", chrome: "#1f1f23" },
        black: { label: qsTr("Black"), bg: "#000000", text: "#c9c9ce", muted: "#77777e", chrome: "#0d0d0f" }
    })
    // A reading theme by name, "custom" being the colours chosen in the
    // reader (novelCustomBg, novelCustomText).
    function readingLook(name) {
        if (name === "custom") {
            const bg = hexOr(App.settings.novelCustomBg, "#1b1a17")
            const fg = hexOr(App.settings.novelCustomText, "#e6dfd2")
            return { label: qsTr("Custom"), bg: bg, text: fg, muted: Qt.tint(bg, alpha(fg, 0.6)), chrome: Qt.tint(bg, alpha(fg, 0.06)) }
        }
        return readingThemes[name] || readingThemes.app
    }

    // Selawik (Microsoft's open Segoe UI stand-in) in the Retro mode.
    // Settings → Interface → Font: one font for everything, in place of the
    // app's own pair.
    readonly property string uiFont: App.bundledFont(App.settings.uiFont || "")
    readonly property string fontSans: uiFont !== "" ? uiFont : retro ? App.bundledFont("Selawik") : "DM Sans"
    readonly property string fontMono: App.monoFont
    readonly property string fontDisplay: uiFont !== "" ? uiFont : retro ? App.bundledFont("Selawik") : "Space Grotesk"
    readonly property string fontSerif: "Literata"

    // Settings → Interface → Corners: square, subtle, default or round.
    readonly property real roundness: {
        // Retro is square.
        if (retro) return 0
        const scales = { square: 0, subtle: 0.5, round: 1.6 }
        const v = App.settings.roundness
        return scales.hasOwnProperty(v) ? scales[v] : 1
    }
    readonly property int radiusSm: Math.round(6 * roundness)
    readonly property int radiusMd: Math.round(10 * roundness)
    readonly property int radiusCover: Math.round(12 * roundness)
    readonly property int radiusLg: Math.round(14 * roundness)
    readonly property int radiusXl: Math.round(20 * roundness)

    // Settings → Interface → Spacing: the gap between a page's sections.
    readonly property real spacingScale: ({ compact: 0.6, spacious: 1.4 })[App.settings.pageSpacing] || 1
    readonly property int sectionGap: Math.round(26 * spacingScale)

    // Settings → Interface → Text size combined safely with Android font scale.
    readonly property real systemFontScale: {
        const raw = typeof App.systemFontScale === "number" ? App.systemFontScale : 1.0
        return raw > 0 && !isNaN(raw) ? clamp(raw, 0.8, 1.5, 1.0) : 1.0
    }
    readonly property real userTextScale: {
        const v = Number(App.settings.textScale)
        return v >= 0.8 && v <= 1.5 ? v : 1.0
    }
    readonly property real textScale: clamp(userTextScale * systemFontScale, 0.8, 1.5, 1.0)
    readonly property int textXs: Math.round(11 * textScale)
    readonly property int textSm: Math.round(13 * textScale)
    readonly property int textMd: Math.round(14 * textScale)
    readonly property int textLg: Math.round(16 * textScale)
    readonly property int textXl: Math.round(20 * textScale)
    readonly property int text2xl: Math.round((compact ? 22 : 26) * textScale)
    readonly property int text3xl: Math.round((compact ? 26 : 34) * textScale)

    // Settings → Interface → Cover size: how large covers are in grids and
    // shelves.
    function scaleForCover(size) {
        return ({ small: 0.82, large: 1.22, extraLarge: 1.6 })[size] || 1
    }
    readonly property real coverScale: scaleForCover(App.settings.coverSize)

    // Set by Main.qml: true on phones and very narrow windows.
    property bool compact: Qt.platform.os === "android" && !App.tv && App.androidLaunchSize.width < 720
    // Set by Main.qml: room for two pages side by side. Not on a phone, nor
    // on the outer screen of one that folds.
    property bool pairs: !App.mobile
    readonly property bool touch: App.mobile
    readonly property int gutter: compact ? 16 : 32

    // A pill's corner for its height: square in the Retro mode.
    function pill(h) { return retro ? 0 : h / 2 }

    function alpha(c, a) {
        // "#rrggbb" strings have no r, g, b until they are made colours.
        const k = typeof c === "string" ? Qt.color(c) : c
        return Qt.rgba(k.r, k.g, k.b, a)
    }

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1)
    }

    function clamp(v, low, high, fallback) {
        return isNaN(v) ? fallback : Math.min(high, Math.max(low, v))
    }

    function numSetting(value, low, high, fallback) {
        if (value === undefined || value === null || value === "") return fallback
        const n = Number(value)
        return isNaN(n) ? fallback : Math.min(high, Math.max(low, n))
    }

    function hexOr(value, fallback) {
        return typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value) ? value : fallback
    }

    // Relative luminance (WCAG), 0 for black to 1 for white.
    function luminance(value) {
        const c = typeof value === "string" ? Qt.color(value) : value
        const f = (v) => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b)
    }

    // Contrast-safe foreground ink (#08090D or #FFFFFF) using WCAG contrast ratio.
    function contrastInk(bgColor) {
        const lum = luminance(bgColor)
        const whiteRatio = 1.05 / (lum + 0.05)
        const darkRatio = (lum + 0.05) / (luminance("#08090D") + 0.05)
        return darkRatio >= whiteRatio ? "#08090D" : "#FFFFFF"
    }

    function isDark(c) { return luminance(c) < 0.2 }

    // A full palette from one window colour: surfaces step away from it in
    // lightness (lighter on dark windows, darker on light ones), borders are
    // calmer versions, and text keeps a hint of the hue.
    function generate(base) {
        const h = Math.max(0, base.hslHue)
        const s = base.hslSaturation
        const l = base.hslLightness
        const at = (dl, ds) => Qt.hsla(h, Math.min(1, s * ds), Math.min(1, Math.max(0, l + dl)), 1)
        const darkBase = isDark(base)
        const ink = darkBase ? Qt.hsla(h, Math.min(s, 0.12), 0.95, 1) : Qt.hsla(h, Math.min(s, 0.2), 0.09, 1)
        return {
            bg: base,
            sidebar: at(darkBase ? 0.02 : -0.025, 1),
            surface: at(darkBase ? 0.045 : 0.035, 1),
            surface2: at(darkBase ? 0.075 : -0.035, 1),
            surface3: at(darkBase ? 0.12 : -0.075, 1),
            border: at(darkBase ? 0.1 : -0.09, 0.6),
            borderStrong: at(darkBase ? 0.17 : -0.16, 0.6),
            text: ink,
            textMuted: mix(ink, base, 0.32),
            textFaint: mix(ink, base, 0.44)
        }
    }
}
