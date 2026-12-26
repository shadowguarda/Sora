# Sora — Feature Parity Matrix

Comparison between upstream **SCANCORE** (`4.2.0`, commit `8a51fd5`) and **Sora** (`v0.1.0`).

| Feature | Upstream implementation | Sora implementation | Verification |
|---|---|---|---|
| **A. Unified Library** | | | |
| Manga, Manhwa, Manhua, Comics, Anime, Light Novels | C++20 `Library` + SQLite `Database` + QML `LibraryPage` | Preserved C++20 `Library` & SQLite schema | Schema upgrade test (`tests/schema_upgrade.py`) |
| Categories, Favorites, Pinned, Density, Cover Sizes, Sorting/Filtering | `Library.cpp`, `LibraryPage.qml`, `LibrarySettings.qml` | Preserved + AMOLED-first card styling | Verified in QML & `App.cpp` defaults |
| Unread/Unwatched, Downloaded Indicators, Progress, Bulk Actions | `Library.cpp`, `LibraryPage.qml` | Preserved | Verified in `LibraryPage.qml` |
| **B. Discovery & Browsing** | | | |
| Global & Source Search, History, Popular/Latest, Filters | `Catalogue.cpp`, `ComicsPage.qml`, `NovelsPage.qml`, `AnimeBrowse.qml` | Preserved | Verified in source registries |
| Source Management, Ordering, Enable/Disable, Health, Errors | `ExtensionsPage.qml`, `ExtensionsDiagnostics.qml` | Preserved | Verified in `ExtensionsPage.qml` |
| **C. Extension Compatibility** | | | |
| Mihon / Tachiyomi / Aniyomi / LNReader | Kotlin Extension Host (`host/`) + `JniHost.cpp` + QuickJS plugin runtime | Preserved `host/` AAR & QuickJS runtime | Gradle unit tests (`:api:test`, `:core:test`, `:compat:test`) |
| **D. Manga & Comic Reader** | | | |
| Vertical, Continuous Webtoon, LTR/RTL, Single/Double Page, Zoom/Pan | `ComicReader.qml` + `Images.cpp` GPU texture preloader + `Touch.cpp` fling physics | Preserved + Performance Mode blur bypass | Verified in `ComicReader.qml` & `Images.cpp` |
| Fit Width/Height/Original, Spacing, Brightness, Bookmarks, Preloading | `ComicReader.qml`, `ReadingSettings.qml` | Preserved | Verified in `ComicReader.qml` |
| **E. Anime Player** | | | |
| Resume, Episode Nav, Speed, Subtitles, Audio Tracks, Gestures, Fullscreen, PiP | `WatchPage.qml`, `PlayerPage.qml`, `WebPlayer.java`, `Pip.java` | Preserved (WebPlayer + Android PiP) | Verified in `WatchPage.qml` & `Pip.java` |
| **F. Light Novel Reader** | | | |
| Chapter Nav, Continuous Reading, Font/Size/Line/Margins, Themes, Bookmarks, Offline | `NovelReader.qml`, `Epub.cpp`, `ReadAloudService.java` | Preserved | Verified in `NovelReader.qml` |
| **G. Downloads & Offline** | | | |
| Queue, Pause/Resume/Cancel/Retry/Reorder, Concurrency, SAF Storage, Notifications | `Downloads.cpp`, `DownloadWork.java`, `DownloadService.java`, `DownloadsPage.qml` | Preserved with `io.github.shadowguarda.sora` package | Verified in `AndroidManifest.xml` & `Downloads.cpp` |
| **H. History & Tracking** | | | |
| Unified History, Continue Reading/Watching, Trackers (AniList, MAL, Kitsu, etc.) | `Activity.cpp`, `Trackers.cpp`, `HistoryPage.qml` | Preserved | Verified in `HistoryPage.qml` |
| **I. Backup & Migration** | | | |
| Local Backup, Selective Restore, `.tachibk` & SCANCORE Compatibility, Versioning | `Backups.cpp`, `Migration.cpp`, `tests/backup_roundtrip.py` | Preserved | Verified in `Backups.cpp` |
| **Sora Enhancements** | | | |
| AMOLED-first Theme & Violet-Blue/Cyan Accent System | Dark/Mono defaults | `#000000` AMOLED default, `#7C83FD` / `#38BDF8` Sora accents | Verified in `Theme.qml` & `App.cpp` |
| Performance Mode (4 GB RAM / Low-end fallback) | Manual Reduce Motion only | `Motion.performanceMode` disables per-frame glass blur & scales transitions | Verified in `Motion.qml` & `GlassSurface.qml` |
| Original Adaptive Icon & Monochrome Themed Icon | SCANCORE icon | Original Sora vector emblem + Android 13+ `<monochrome>` | Verified in `ic_launcher.xml` |
