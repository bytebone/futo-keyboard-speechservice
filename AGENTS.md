# AGENTS.md — futo-keyboard-speechservice

## Layout

- `.github/workflows/fork-release.yml` — the only tracked automation: clones an upstream FUTO Keyboard tag into `./origin`, applies `patches/*.patch`, builds a signed stable-release APK, and publishes it as a `fork-<tag>` GitHub release on this repo.
- `patches/` — fork patches applied on top of upstream (currently `system-voice-input.patch`).
- `origin/` — local checkout of upstream `futo-org/android-keyboard`. Gitignored; kept on disk only, never committed.

## Rules

1. **Source code lives in `origin/`, not in this repo.** This repo only holds the workflow and the patch files. Make code changes by editing the patch(es), not by adding source files here.
2. **Test builds run inside Podman containers. No build dependencies (JDK, Android SDK/NDK, Gradle caches, etc.) may be installed on the host system.**
3. **Test builds use the unstable build chain** (e.g. `assembleUnstableDebug`). **Production/release builds happen only via the GitHub Action** (`fork-release.yml`).
4. **Deploy the app to the phone via ADB wireless only when explicitly instructed.** Never install or push an APK to a device unprompted.
