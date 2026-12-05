#!/usr/bin/env bash
# Test-build entrypoint. Runs the same steps as .github/workflows/fork-release.yml,
# except it builds the UNSTABLE debug chain (per AGENTS.md, production builds only
# happen via the GitHub Action) and needs no signing secrets: debug builds sign
# with the bundled java/shared.keystore.
#
# Mounts expected:
#   /repo/patches  - bot repo patches dir (read-only)
#   /out           - APK output dir
# Env:
#   UPSTREAM_TAG   - upstream tag to build (e.g. v1.2.3). Empty = default branch.
set -euo pipefail

REPO_DIR="${REPO_DIR:-/repo}"
OUT_DIR="${OUT_DIR:-/out}"
SRC_DIR="${SRC_DIR:-/build/origin}"
UPSTREAM_TAG="${UPSTREAM_TAG:-}"
UPSTREAM_REPO="${UPSTREAM_REPO:-https://github.com/futo-org/android-keyboard.git}"

mkdir -p "$OUT_DIR"

# 1. Clone upstream (full clone + submodules, like the action's --recursive clone)
if [ -n "$UPSTREAM_TAG" ]; then
    echo "==> Cloning $UPSTREAM_REPO at tag $UPSTREAM_TAG"
    git clone --recursive --branch "$UPSTREAM_TAG" "$UPSTREAM_REPO" "$SRC_DIR"
else
    echo "==> Cloning $UPSTREAM_REPO (default branch)"
    git clone --recursive "$UPSTREAM_REPO" "$SRC_DIR"
fi

cd "$SRC_DIR"

# 2. Version info, same env vars the action sets (used by unstable builds too)
export VERSION_NAME
VERSION_NAME="$(git describe --tags --dirty 2>/dev/null || echo dev)"
export VERSION_CODE
VERSION_CODE="$(git rev-list --first-parent --count HEAD)"
export BRANCH_NAME="local-test-${VERSION_NAME}"
echo "==> VERSION_NAME=$VERSION_NAME VERSION_CODE=$VERSION_CODE"

# 3. Apply fork patches (3-way merge first, plain apply as fallback — as in the action)
for patch in "$REPO_DIR"/patches/*.patch; do
    echo "==> Applying $patch"
    git apply --3way "$patch" || git apply "$patch"
done

# 4. Build the unstable debug chain (test builds only; prod = GitHub Action)
echo "==> Building assembleUnstableDebug"
./gradlew --no-daemon assembleUnstableDebug

# 5. Copy the APK(s) to the output dir
APK_DIR="build/outputs/apk/unstable/debug"
ls "$APK_DIR"/*.apk
cp "$APK_DIR"/*.apk "$OUT_DIR/"
echo "==> Done. APK(s) in $OUT_DIR:"
ls -la "$OUT_DIR"
