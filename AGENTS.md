# AGENTS.md — futo-keyboard-speechservice

## Layout

- `.github/workflows/fork-release.yml` — the only tracked automation: clones an upstream FUTO Keyboard tag into `./origin`, applies `patches/*.patch`, builds a signed stable-release APK, and publishes it as a `fork-<tag>` GitHub release on this repo.
- `patches/` — fork patches applied on top of upstream in filename order: `01-system-speech-recognizer.patch` adds voice input via Android's system SpeechRecognizer, `02`–`05` remove the built-in voice input (build wiring, shared-asset moves, module/native/tool deletions, java source cleanup). The numeric prefixes are load-bearing: `01` must stay first because the later patches' hunks are based on its output. To change fork behavior, edit the files in `origin/`, then regenerate the matching patch there with `git diff` (split into per-concern files as above) and replace it under `patches/`. Base patches on the latest upstream *release tag* (what `fork-release.yml` builds via `releases/latest`), not on master HEAD — master is typically months ahead of the newest tag, and patches written against master will not apply to the tag.
- `origin/` — local checkout of upstream `futo-org/android-keyboard`. Gitignored; kept on disk only, never committed.

## Rules

1. **Source code lives in `origin/`, not in this repo.** This repo only holds the workflow and the patch files. Make code changes by editing the patch(es), not by adding source files here.
2. **Test builds run inside Podman containers. No build dependencies (JDK, Android SDK/NDK, Gradle caches, etc.) may be installed on the host system.**
3. **Test builds use the unstable build chain** (e.g. `assembleUnstableDebug`). **Production/release builds happen only via the GitHub Action** (`fork-release.yml`).
4. **Deploy the app to the phone via ADB wireless only when explicitly instructed.** Never install or push an APK to a device unprompted.
