pragma Singleton
import QtQuick
import Scancore

// Sora Appearance Presets singleton: built-in looks plus validated user preset
// CRUD persisted in App.settings.appearancePresets as JSON.
QtObject {
    id: presets

    readonly property int formatVersion: 1
    readonly property int maxUserPresets: 32
    readonly property int maxNameLength: 48
    readonly property int maxImportBytes: 16384
    property int idCounter: 0

    // Strict allowlists used by save/apply/import validation.
    readonly property var enumRules: ({
        theme: ["light", "dark", "black", "graphite", "highContrast", "system", "custom"],
        uiMode: ["standard", "glass", "retro"],
        roundness: ["square", "subtle", "default", "round"],
        pageSpacing: ["compact", "default", "spacious"],
        coverSize: ["small", "default", "large", "extraLarge"],
        navStyle: ["sidebar", "floating", "standard", "rail", "dock"],
        navPreset: ["classic", "sora"]
    })

    readonly property var boolKeys: ["dynamicColor", "performanceMode", "reducedMotion", "sharedTransitions", "navLabels", "eink"]

    readonly property var numRules: ({
        glassOpacity: { min: 0.25, max: 1.0 },
        glassBlur: { min: 0.0, max: 1.0 },
        glassTint: { min: 0.0, max: 0.65 },
        glassBorderOpacity: { min: 0.0, max: 1.0 },
        glassHighlight: { min: 0.0, max: 1.0 },
        glassShadow: { min: 0.0, max: 1.0 },
        textScale: { min: 0.8, max: 1.5 },
        motionIntensity: { min: 0.0, max: 1.5 }
    })

    readonly property var allowedAccents: [
        "sora", "violet", "indigo", "sky", "emerald", "amber", "ember", "rose", "mono", "custom",
        "retro-lime", "retro-green", "retro-emerald", "retro-teal", "retro-cyan",
        "retro-cobalt", "retro-indigo", "retro-violet", "retro-pink", "retro-magenta",
        "retro-crimson", "retro-red", "retro-orange", "retro-amber", "retro-yellow",
        "retro-brown", "retro-olive", "retro-steel", "retro-mauve", "retro-taupe"
    ]

    readonly property var defaultSettings: ({
        theme: "dark",
        accent: "sora",
        dynamicColor: false,
        uiMode: "glass",
        performanceMode: false,
        reducedMotion: false,
        sharedTransitions: true,
        glassOpacity: 0.72,
        glassBlur: 0.55,
        glassTint: 0.12,
        glassBorderOpacity: 0.14,
        glassHighlight: 0.16,
        glassShadow: 0.45,
        roundness: "default",
        pageSpacing: "default",
        coverSize: "default",
        textScale: 1.0,
        navStyle: "floating",
        navPreset: "sora",
        navLabels: true,
        motionSpeed: 1.0,
        motionIntensity: 1.0,
        eink: false
    })

    // Built-in Sora presets (read-only).
    readonly property var builtInPresets: [
        {
            id: "sora-amoled",
            name: qsTr("Sora AMOLED"),
            description: qsTr("Deep #08090D canvas, cool violet-blue accent, balanced glass."),
            builtIn: true,
            previewBg: "#08090D",
            previewSurface: "#12141B",
            previewAccent: "#7C83FD",
            settings: {
                theme: "dark", accent: "sora", dynamicColor: false, uiMode: "glass",
                performanceMode: false, glassOpacity: 0.72, glassBlur: 0.55, glassTint: 0.12,
                glassBorderOpacity: 0.14, glassHighlight: 0.16, glassShadow: 0.45,
                roundness: "default", pageSpacing: "default", motionSpeed: 1.0, motionIntensity: 1.0
            }
        },
        {
            id: "sora-graphite",
            name: qsTr("Sora Graphite"),
            description: qsTr("Layered graphite surfaces with refined translucency."),
            builtIn: true,
            previewBg: "#101218",
            previewSurface: "#181B24",
            previewAccent: "#818CF8",
            settings: {
                theme: "graphite", accent: "indigo", dynamicColor: false, uiMode: "glass",
                performanceMode: false, glassOpacity: 0.78, glassBlur: 0.45, glassTint: 0.16,
                glassBorderOpacity: 0.18, glassHighlight: 0.18, glassShadow: 0.40,
                roundness: "default", pageSpacing: "default", motionSpeed: 1.0, motionIntensity: 0.9
            }
        },
        {
            id: "midnight-glass",
            name: qsTr("Midnight Glass"),
            description: qsTr("Pure black canvas with crisp cyan highlights and deep glass."),
            builtIn: true,
            previewBg: "#000000",
            previewSurface: "#0A0B0F",
            previewAccent: "#38BDF8",
            settings: {
                theme: "black", accent: "sky", dynamicColor: false, uiMode: "glass",
                performanceMode: false, glassOpacity: 0.62, glassBlur: 0.75, glassTint: 0.10,
                glassBorderOpacity: 0.20, glassHighlight: 0.26, glassShadow: 0.55,
                roundness: "round", pageSpacing: "default", motionSpeed: 1.0, motionIntensity: 1.15
            }
        },
        {
            id: "performance-light",
            name: qsTr("Performance Light"),
            description: qsTr("Zero-blur translucent surfaces tuned for 4 GB RAM devices."),
            builtIn: true,
            previewBg: "#08090D",
            previewSurface: "#12141B",
            previewAccent: "#7C83FD",
            settings: {
                theme: "dark", accent: "sora", dynamicColor: false, uiMode: "glass",
                performanceMode: true, glassOpacity: 0.84, glassBlur: 0.0, glassTint: 0.14,
                glassBorderOpacity: 0.16, glassHighlight: 0.14, glassShadow: 0.0,
                roundness: "subtle", pageSpacing: "compact", motionSpeed: 1.35, motionIntensity: 0.5
            }
        },
        {
            id: "high-contrast",
            name: qsTr("High Contrast"),
            description: qsTr("Maximum legibility with stark ink and crisp borders."),
            builtIn: true,
            previewBg: "#000000",
            previewSurface: "#0B0C10",
            previewAccent: "#9AA2FF",
            settings: {
                theme: "highContrast", accent: "sora", dynamicColor: false, uiMode: "standard",
                performanceMode: true, glassOpacity: 0.94, glassBlur: 0.0, glassTint: 0.08,
                glassBorderOpacity: 0.36, glassHighlight: 0.24, glassShadow: 0.0,
                roundness: "subtle", pageSpacing: "default", motionSpeed: 1.0, motionIntensity: 0.6
            }
        }
    ]

    readonly property var userPresets: parseStoredPresets(App.settings.appearancePresets)
    readonly property var allPresets: builtInPresets.concat(userPresets)

    function cleanName(name) {
        if (typeof name !== "string") return ""
        return name.trim().replace(/\s+/g, " ").slice(0, maxNameLength)
    }

    function isValidHex(value) {
        return typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value)
    }

    function sanitizeSettings(raw) {
        const clean = {}
        if (!raw || typeof raw !== "object" || Array.isArray(raw)) return clean

        const enumKeys = Object.keys(enumRules)
        for (let i = 0; i < enumKeys.length; i++) {
            const k = enumKeys[i]
            const v = raw[k]
            if (typeof v === "string" && enumRules[k].indexOf(v) >= 0) {
                clean[k] = v
            }
        }

        if (typeof raw.accent === "string" && allowedAccents.indexOf(raw.accent) >= 0) {
            clean.accent = raw.accent
        }

        if (isValidHex(raw.customAccent)) {
            clean.customAccent = raw.customAccent.toUpperCase()
        }

        for (let i = 0; i < boolKeys.length; i++) {
            const k = boolKeys[i]
            if (typeof raw[k] === "boolean") {
                clean[k] = raw[k]
            }
        }

        const numKeys = Object.keys(numRules)
        for (let i = 0; i < numKeys.length; i++) {
            const k = numKeys[i]
            const v = raw[k]
            if (typeof v === "number" && isFinite(v)) {
                const rule = numRules[k]
                clean[k] = Math.round(Math.min(rule.max, Math.max(rule.min, v)) * 1000) / 1000
            }
        }

        if (raw.motionSpeed !== undefined) {
            if (typeof raw.motionSpeed === "string"
                && (raw.motionSpeed === "relaxed" || raw.motionSpeed === "default" || raw.motionSpeed === "snappy")) {
                clean.motionSpeed = raw.motionSpeed
            } else if (typeof raw.motionSpeed === "number" && isFinite(raw.motionSpeed)) {
                clean.motionSpeed = Math.round(Math.min(2.0, Math.max(0.5, raw.motionSpeed)) * 100) / 100
            }
        }

        return clean
    }

    function parseStoredPresets(raw) {
        if (typeof raw !== "string" || raw.length === 0) return []
        try {
            const parsed = JSON.parse(raw)
            if (!Array.isArray(parsed)) return []
            const out = []
            const seen = {}
            for (let i = 0; i < parsed.length && out.length < maxUserPresets; i++) {
                const item = parsed[i]
                if (!item || typeof item !== "object" || Array.isArray(item)) continue
                const id = typeof item.id === "string" ? item.id.trim() : ""
                const name = cleanName(item.name)
                if (!id || !name || seen[id] || isBuiltInId(id)) continue
                const settings = sanitizeSettings(item.settings)
                if (Object.keys(settings).length === 0) continue
                seen[id] = true
                out.push({
                    id: id,
                    name: name,
                    description: typeof item.description === "string" ? item.description.slice(0, 120) : qsTr("Custom preset"),
                    builtIn: false,
                    previewBg: previewBgFor(settings),
                    previewSurface: previewSurfaceFor(settings),
                    previewAccent: previewAccentFor(settings),
                    settings: settings
                })
            }
            return out
        } catch (err) {
            return []
        }
    }

    function isBuiltInId(id) {
        for (let i = 0; i < builtInPresets.length; i++) {
            if (builtInPresets[i].id === id) return true
        }
        return false
    }

    function previewBgFor(settings) {
        const mode = settings && settings.theme ? settings.theme : "dark"
        const pal = Theme.palettes[mode] || Theme.palettes.dark
        return pal.bg
    }

    function previewSurfaceFor(settings) {
        const mode = settings && settings.theme ? settings.theme : "dark"
        const pal = Theme.palettes[mode] || Theme.palettes.dark
        return pal.surface
    }

    function previewAccentFor(settings) {
        if (!settings) return Theme.accents.sora.dark
        if (settings.accent === "custom" && isValidHex(settings.customAccent)) return settings.customAccent
        if (settings.accent && Theme.retroAccents[settings.accent]) return Theme.retroAccents[settings.accent]
        const set = settings.accent && Theme.accents[settings.accent] ? Theme.accents[settings.accent] : Theme.accents.sora
        return settings.theme === "light" ? set.light : set.dark
    }

    function persistUserPresets(list) {
        const slim = []
        for (let i = 0; i < list.length && slim.length < maxUserPresets; i++) {
            const p = list[i]
            if (!p || p.builtIn) continue
            slim.push({
                id: p.id,
                name: cleanName(p.name),
                description: typeof p.description === "string" ? p.description.slice(0, 120) : "",
                settings: sanitizeSettings(p.settings)
            })
        }
        App.setSetting("appearancePresets", JSON.stringify(slim))
    }

    function makeUserId() {
        idCounter += 1
        return "user-" + Date.now() + "-" + idCounter
    }

    function captureCurrent() {
        const snapshot = {
            theme: App.settings.theme || "dark",
            accent: App.settings.accent || "sora",
            dynamicColor: App.settings.dynamicColor === true,
            uiMode: App.settings.uiMode || "standard",
            performanceMode: Motion.performanceMode,
            reducedMotion: App.settings.reducedMotion === true,
            sharedTransitions: App.settings.sharedTransitions !== false,
            glassOpacity: Theme.glassOpacity,
            glassBlur: Theme.glassBlur,
            glassTint: Theme.glassTint,
            glassBorderOpacity: Theme.glassBorderOpacity,
            glassHighlight: Theme.glassHighlight,
            glassShadow: Theme.glassShadow,
            roundness: App.settings.roundness || "default",
            pageSpacing: App.settings.pageSpacing || "default",
            coverSize: App.settings.coverSize || "default",
            textScale: Theme.userTextScale,
            navStyle: App.settings.navStyle || "floating",
            navPreset: App.settings.navPreset || "classic",
            navLabels: App.settings.navLabels !== false,
            motionSpeed: App.settings.motionSpeed !== undefined ? App.settings.motionSpeed : Motion.speed,
            motionIntensity: Motion.intensity,
            eink: App.settings.eink === true
        }
        if (App.settings.accent === "custom" && isValidHex(App.settings.customAccent)) {
            snapshot.customAccent = App.settings.customAccent
        }
        return sanitizeSettings(snapshot)
    }

    function presetById(id) {
        if (typeof id !== "string" || id.length === 0) return null
        const list = allPresets
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === id) return list[i]
        }
        return null
    }

    function savePreset(name) {
        const cleaned = cleanName(name)
        if (cleaned.length === 0) return ""
        const current = userPresets.slice()
        if (current.length >= maxUserPresets) return ""
        const settings = captureCurrent()
        const id = makeUserId()
        current.push({
            id: id,
            name: cleaned,
            description: qsTr("Custom preset"),
            builtIn: false,
            settings: settings
        })
        persistUserPresets(current)
        return id
    }

    function applyPreset(id) {
        const preset = presetById(id)
        if (!preset || !preset.settings) return false
        const clean = sanitizeSettings(preset.settings)
        const keys = Object.keys(clean)
        if (keys.length === 0) return false
        for (let i = 0; i < keys.length; i++) {
            const k = keys[i]
            App.setSetting(k, clean[k])
        }
        return true
    }

    function renamePreset(id, name) {
        if (isBuiltInId(id)) return false
        const cleaned = cleanName(name)
        if (cleaned.length === 0) return false
        const current = userPresets.slice()
        for (let i = 0; i < current.length; i++) {
            if (current[i].id === id) {
                current[i] = Object.assign({}, current[i], { name: cleaned })
                persistUserPresets(current)
                return true
            }
        }
        return false
    }

    function duplicatePreset(id) {
        const source = presetById(id)
        if (!source) return ""
        const current = userPresets.slice()
        if (current.length >= maxUserPresets) return ""
        const copyName = cleanName(source.name + " " + qsTr("Copy"))
        const newId = makeUserId()
        current.push({
            id: newId,
            name: copyName || qsTr("Custom Copy"),
            description: source.description || qsTr("Custom preset"),
            builtIn: false,
            settings: sanitizeSettings(source.settings)
        })
        persistUserPresets(current)
        return newId
    }

    function deletePreset(id) {
        if (isBuiltInId(id)) return false
        const current = userPresets.slice()
        const next = []
        let removed = false
        for (let i = 0; i < current.length; i++) {
            if (current[i].id === id) {
                removed = true
            } else {
                next.push(current[i])
            }
        }
        if (!removed) return false
        persistUserPresets(next)
        return true
    }

    function exportPreset(id) {
        const preset = presetById(id)
        if (!preset) return ""
        const payload = {
            format: "sora-preset",
            version: formatVersion,
            name: cleanName(preset.name),
            description: typeof preset.description === "string" ? preset.description.slice(0, 120) : "",
            settings: sanitizeSettings(preset.settings)
        }
        return JSON.stringify(payload, null, 2)
    }

    function importPreset(jsonString) {
        if (typeof jsonString !== "string" || jsonString.length === 0 || jsonString.length > maxImportBytes) return ""
        let parsed = null
        try {
            parsed = JSON.parse(jsonString)
        } catch (err) {
            return ""
        }
        if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) return ""
        if (parsed.format !== undefined && parsed.format !== "sora-preset") return ""
        if (parsed.version !== undefined && parsed.version !== formatVersion) return ""

        const settingsSource = parsed.settings && typeof parsed.settings === "object" && !Array.isArray(parsed.settings)
            ? parsed.settings
            : null
        if (!settingsSource) return ""
        const settings = sanitizeSettings(settingsSource)
        if (Object.keys(settings).length === 0) return ""

        const current = userPresets.slice()
        if (current.length >= maxUserPresets) return ""
        const name = cleanName(parsed.name) || qsTr("Imported Preset")
        const id = makeUserId()
        current.push({
            id: id,
            name: name,
            description: typeof parsed.description === "string" ? parsed.description.slice(0, 120) : qsTr("Imported preset"),
            builtIn: false,
            settings: settings
        })
        persistUserPresets(current)
        return id
    }

    function restoreDefaults() {
        const clean = sanitizeSettings(defaultSettings)
        clean.performanceMode = Motion.lowRamDevice
        const keys = Object.keys(clean)
        for (let i = 0; i < keys.length; i++) {
            const k = keys[i]
            App.setSetting(k, clean[k])
        }
        return true
    }
}
