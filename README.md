<div align="center">

<img src="resources/branding/sora.svg" width="96" alt="Sora">

# Sora

### Flagship open-source Android media application

Read manga, manhwa, manhua, comics, and light novels, and watch anime in one unified AMOLED-first library.  
No ads, no forced accounts, and built for offline reading.

[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-7C83FD?labelColor=0A0B0F)](LICENSE)

</div>

---

## Features

- **Unified Library**: Manga, manhwa, manhua, comics, anime, and light novels with custom categories, favorites, pinned categories, compact/comfortable density, cover sizing, bulk actions, and reading/watching progress.
- **Discovery & Browsing**: Global and source-specific search, search history, genre/status/language filters, and source health diagnostics.
- **Extension Compatibility**: Built-in Kotlin Extension Host (`host/`) supporting Mihon, Tachiyomi, Aniyomi, and LNReader/Echo extension ecosystems.
- **Manga & Comic Reader**: Continuous webtoon strip, vertical, LTR/RTL horizontal, single/double page, zoom & pan, fit width/height/original, GPU texture preloading, brightness controls, and bookmarks.
- **Anime Player**: Resume playback, episode navigation, playback speed, subtitles, audio tracks, seeking/brightness/volume gestures, and Picture-in-Picture.
- **Light Novel Reader**: Continuous reading, custom fonts/sizing/spacing/margins, themes, bookmarks, offline access, and Android TTS read-aloud.
- **Downloads & Offline Mode**: Persistent download queue with pause/resume/retry/reorder, configurable concurrency, SAF storage support, and offline filtering.
- **Backup & Migration**: Compatible with `.tachibk` and SCANCORE backups with selective restore and validation.
- **AMOLED-First Design & Performance Mode**: True-black `#000000` default theme, cool violet-blue (`#7C83FD`) & soft cyan (`#38BDF8`) accents, adaptive Android 13+ monochrome icon, and **Performance Mode** for smooth 60 FPS scrolling on 4 GB RAM devices.

## Supported Android Versions

- **Minimum SDK**: Android 9 (API 28)
- **Primary Target**: Android 13+ (API 33–36), `arm64-v8a`

## Installation

1. Download `Sora-vX.Y.Z-arm64-v8a.apk` from [GitHub Releases](https://github.com/shadowguarda/Sora/releases).
2. Verify the SHA-256 checksum against `SHA256SUMS.txt`.
3. Open the APK on your Android device and allow installation from your browser or file manager if prompted.

## Architecture Summary

- **Core (`src/core/`)**: C++20 SQLite storage, HTTP networking, image caching, archive/EPUB/PDF parsing, and backup migration.
- **UI & Motion (`src/qml/`)**: Qt 6 Quick / QML interface with centralized `Theme.qml` tokens, `Motion.qml` durations/curves, and `GlassSurface.qml` with Performance Mode fallback.
- **Extension Host (`host/`)**: Multi-module Kotlin/Gradle Android library (`scancore-host.aar`) bridged via JNI (`JniHost.cpp`).
- **Android Platform (`packaging/android/`)**: Java/AndroidX integration (`io.github.shadowguarda.sora`) for WorkManager downloads, foreground services, PiP, biometrics, and SAF storage.

See [docs/FEATURE_PARITY.md](docs/FEATURE_PARITY.md) for the full feature parity matrix.

## Building from Source

### Prerequisites
- Qt 6.12+ (with `android_arm64_v8a`, `qtwebview`, `qtimageformats`, `qtwebchannel`, `qtpositioning`)
- Android SDK (API 36), NDK `27.2.12479018`, Build Tools `35.0.0`
- JDK 17+
- CMake 3.28+ & Ninja

### Build Android `arm64-v8a` APK
```bash
sh "$QT_ROOT_DIR/bin/qt-cmake" -S . -B build -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DQT_HOST_PATH="$HOST_QT_DIR" \
  -DANDROID_SDK_ROOT="$ANDROID_HOME" \
  -DANDROID_NDK_ROOT="$ANDROID_NDK_ROOT" \
  -DSCANCORE_WITH_MPV=OFF
cmake --build build --parallel
cmake --build build --target apk
```

See [docs/SIGNING.md](docs/SIGNING.md) for release signing setup.

## Upstream Credits & License

Sora is licensed under the **GNU General Public License v3.0 or later** ([LICENSE](LICENSE)).

Sora is built upon **SCANCORE** (`4.2.0`, commit `8a51fd5`) by Medium Dev ([medium-gh/scancore](https://github.com/medium-gh/scancore)). See [NOTICE.md](NOTICE.md) for full attribution and third-party license notices.

## Disclaimer

Sora hosts no media content and is not affiliated with any external site or extension. Users are solely responsible for using lawful sources and extensions they are permitted to access.
