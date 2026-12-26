#!/usr/bin/env bash
# Cutting a Sora release, in the order the workflows expect.
#
#   tools/release.sh prepare 2.0.0 "One line summary for release notes"
#       Sets the version in CMakeLists.txt (and Flatpak/AppStream files if
#       present) and checks what is written by hand: the CHANGELOG.md entry
#       ("## [2.0.0] - date" or "## 2.0.0 — date") and the Android store notes
#       (fastlane/…/changelogs/<version code>.txt).
#       Commit the result as "Release Sora 2.0.0: …" on main.
#
#   tools/release.sh publish 2.0.0
#       Pushes that commit to main (no force-push), waits for ci.yml to pass
#       on that exact commit, and tags v2.0.0 to trigger release.yml.
set -euo pipefail
cd "$(dirname "$0")/.."

die() { echo "release: $*" >&2; exit 1; }
[ $# -ge 2 ] || die "usage: tools/release.sh prepare <version> \"<summary>\" | publish <version>"
step=$1 version=$2
[[ $version =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] || die "$version is not a version like 2.0.0"
major=${BASH_REMATCH[1]} minor=${BASH_REMATCH[2]} patch=${BASH_REMATCH[3]}
# Matches CMakeLists.txt (SCANCORE_ANDROID_VERSION_CODE).
code=$((major * 100000 + minor * 1000 + patch * 10))
fastlane="fastlane/metadata/android/en-US/changelogs/$code.txt"

checks() {
    local ok=1
    grep -qE "^## (\[$version\]|$version)( |$)" CHANGELOG.md || { echo "  CHANGELOG.md has no \"## [$version] - $(date +%F)\" entry"; ok=0; }
    [ -s "$fastlane" ] || { echo "  $fastlane is missing (three short lines for the Android stores)"; ok=0; }
    # Verify extension host version consistency across C++ and Kotlin.
    local app host main
    app=$(sed -nE 's/.*HostVersion = "([^"]+)".*/\1/p' src/extensions/Runtime.h)
    host=$(sed -nE 's/^val hostVersion = "([^"]+)"\r?$/\1/p' host/desktop/build.gradle.kts)
    main=$(sed -nE 's/^const val HOST_VERSION = "([^"]+)"\r?$/\1/p' host/desktop/src/main/kotlin/com/mediumdev/scancore/host/desktop/Main.kt)
    if [ "$app" != "$host" ] || [ "$app" != "$main" ]; then
        echo "  host versions differ: Runtime.h $app, build.gradle.kts $host, Main.kt $main"; ok=0
    fi
    # Warn (non-fatal) if no desktop extensions-runtime tag is published in this repo.
    if [ -n "$app" ] && [ -z "$(git tag --list "extensions-runtime-$app" "extensions-runtime-$app-*" --sort=-creatordate | head -1)" ]; then
        echo "  note: no extensions-runtime-$app tag in this repository (Android bundles the host in the APK)"
    fi
    [ $ok = 1 ]
}

case $step in
prepare)
    summary=${3:-}
    [ -n "$summary" ] || die "prepare needs a one-line summary for the release notes"
    sed -i -E "/^project\\(/,/\\)/ s/^([[:space:]]*VERSION[[:space:]]+)[0-9]+\\.[0-9]+\\.[0-9]+/\\1$version/" CMakeLists.txt
    if [ -f com.mediumdev.scancore.yml ]; then
        sed -i -E "/url: https:\\/\\/github.com\\/shadowguarda\\/Sora.git/{n;s/tag: v[0-9.]+[^[:space:]]*/tag: v$version/}" com.mediumdev.scancore.yml
    fi
    metainfo=packaging/linux/com.mediumdev.scancore.metainfo.xml
    if [ -f "$metainfo" ] && ! grep -q "<release version=\"$version\"" "$metainfo"; then
        escaped=$(printf '%s' "$summary" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/[\/|]/\\&/g')
        sed -i "0,/<releases>/s|<releases>|<releases>\\n    <release version=\"$version\" date=\"$(date +%F)\">\\n      <description>\\n        <p>$escaped</p>\\n      </description>\\n    </release>|" "$metainfo"
    fi
    grep -qE "^[[:space:]]*VERSION[[:space:]]+$version" CMakeLists.txt || die "could not set VERSION in CMakeLists.txt"
    echo "Version $version set (Android version code $code)."
    if checks; then
        echo "Ready: commit \"Release Sora $version: …\" on main, then tools/release.sh publish $version."
    else
        die "write the missing parts above, then run prepare again"
    fi
    ;;
publish)
    command -v gh > /dev/null || die "publish needs the GitHub CLI (gh)"
    [ -z "$(git status --porcelain --untracked-files=no)" ] || die "commit everything first"
    [ "$(git branch --show-current)" = main ] || die "publish from main"
    grep -qE "^[[:space:]]*VERSION[[:space:]]+$version" CMakeLists.txt || die "CMakeLists.txt is not $version: run prepare"
    grep -q 'set(SCANCORE_PRERELEASE "")' CMakeLists.txt || die "SCANCORE_PRERELEASE is set: this script publishes final releases"
    git rev-parse -q --verify "refs/tags/v$version" > /dev/null && die "v$version is tagged already"
    checks || die "not ready"
    git fetch -q origin main
    git merge-base --is-ancestor origin/main HEAD || die "origin/main has commits this main has not: pull first"
    sha=$(git rev-parse HEAD)
    # Fast-forward push to main (never force-push) and wait for CI on that commit.
    git push origin "$sha:refs/heads/main"
    echo "Waiting for CI on ${sha:0:7}…"
    run=""
    for _ in $(seq 1 60); do
        run=$(gh run list -R shadowguarda/Sora --workflow ci.yml --branch main --event push --commit "$sha" --json databaseId -q '.[0].databaseId // empty')
        [ -n "$run" ] && break
        sleep 10
    done
    [ -n "$run" ] || die "no ci.yml run started for $sha"
    gh run watch "$run" -R shadowguarda/Sora --exit-status --interval 60 > /dev/null || die "ci.yml run $run failed: gh run view $run -R shadowguarda/Sora --log-failed"
    echo "ci.yml run $run passed."
    [ "$(git rev-parse HEAD)" = "$sha" ] || die "main moved to $(git rev-parse --short HEAD) during CI of ${sha:0:7}: nothing tagged"
    git tag -a "v$version" -m "Sora $version" "$sha"
    git push origin "refs/tags/v$version"
    echo "Tagged v$version: release.yml will build and verify the APK."
    ;;
*)
    die "unknown step $step (prepare or publish)"
    ;;
esac
