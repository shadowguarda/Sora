# Changelog

All notable changes to **Sora** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-26

### Added
- Initial flagship release of **Sora** (`io.github.shadowguarda.sora`), built on the SCANCORE (`medium-gh/scancore` @ `8a51fd5`) Qt 6 / C++20 / QML + Kotlin Extension Host architecture.
- **AMOLED-First Visual Identity**: True-black AMOLED default theme (`#000000` / `#0A0B0F`), deep graphite theme, light theme, system theme, and cool violet-blue (`#7C83FD`) + soft cyan (`#38BDF8`) accent system.
- **Original Sora Branding**: Custom adaptive launcher icon with Android 13+ monochrome themed icon support and AMOLED near-black cold-start splash background (`#050508`).
- **Centralized Motion & Performance Mode**: Added `Motion.performanceMode` (`App.settings.performanceMode`) to disable per-frame glass shaders/blur and tighten transitions for smooth 60 FPS scrolling on 4 GB RAM Android 13 devices.
- **CI/CD & Release Automation**: Added GitHub Actions workflows for schema/host testing, `arm64-v8a` Android APK builds, manifest/secret auditing, SHA-256 checksums, and tagged GitHub Releases.

### Upstream Attribution
- Based on SCANCORE `4.2.0` (`8a51fd5`) under `GPL-3.0-or-later`.
