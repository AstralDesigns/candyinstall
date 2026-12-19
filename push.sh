#!/usr/bin/env bash
# Push Candy_Update.sh, install.sh, and hyprcandy-qs/PKGBUILD to
# AstralDesigns/candyinstall and optionally tag a v* release to trigger
# .github/workflows/build-qs.yml (prebuilt hyprcandy-qs.pkg.tar.zst).
#
# Usage:
#   ./push.sh                  # auto-bump latest v1.2.X tag, commit & push
#   ./push.sh v1.2.73          # push with explicit release tag
#   ./push.sh --no-tag         # push branch commits only (no CI release tag)
#   ./push.sh -m "message"     # custom commit message
set -euo pipefail

WS_CANDY="$HOME/.hyprcandy/.candyinstall"
GIT_CANDY="$HOME/.candyinstall"

TAG=""
NO_TAG=0
COMMIT_MSG=""

while [ $# -gt 0 ]; do
    case "$1" in
        --no-tag)
            NO_TAG=1
            shift
            ;;
        -m|--message)
            COMMIT_MSG="${2:-}"
            shift 2
            ;;
        v*)
            TAG="$1"
            shift
            ;;
        -h|--help)
            sed -n '2,10p' "$0"
            exit 0
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

# Sync workspace source of truth -> ~/.candyinstall git repo if present
if [ -d "$WS_CANDY" ] && [ -d "$GIT_CANDY/.git" ]; then
    install -Dm755 "$WS_CANDY/Candy_Update.sh" "$GIT_CANDY/Candy_Update.sh"
    #install -Dm755 "$WS_CANDY/install.sh" "$GIT_CANDY/install.sh"
    if [ -f "$WS_CANDY/push.sh" ]; then
        install -Dm755 "$WS_CANDY/push.sh" "$GIT_CANDY/push.sh"
    fi
    if [ -f "$WS_CANDY/hyprcandy-qs/PKGBUILD" ]; then
        install -Dm644 "$WS_CANDY/hyprcandy-qs/PKGBUILD" "$GIT_CANDY/hyprcandy-qs/PKGBUILD"
    fi
fi

cd "$GIT_CANDY"
git fetch --tags origin >/dev/null 2>&1 || true

git add Candy_Update.sh hyprcandy-qs/PKGBUILD #install.sh
[ -f .github/workflows/build-qs.yml ] && git add .github/workflows/build-qs.yml

if ! git diff --cached --quiet; then
    if [ -z "$COMMIT_MSG" ]; then
        COMMIT_MSG="Update Candy_Update.sh and hyprcandy-qs PKGBUILD" #, install.sh,
    fi
    git commit -m "$COMMIT_MSG"
else
    echo "No staged changes in Candy_Update.sh or hyprcandy-qs/PKGBUILD." #, install.sh,
fi

BRANCH=$(git rev-parse --abbrev-ref HEAD)
git push origin "$BRANCH"

if [ "$NO_TAG" -eq 1 ]; then
    echo "Pushed $BRANCH (no release tag)."
    exit 0
fi

if [ -z "$TAG" ]; then
    LATEST=$(git tag -l 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -n1 || true)
    if [ -n "$LATEST" ]; then
        MAJOR=$(printf '%s' "$LATEST" | cut -d. -f1)
        MINOR=$(printf '%s' "$LATEST" | cut -d. -f2)
        PATCH=$(printf '%s' "$LATEST" | cut -d. -f3)
        TAG="${MAJOR}.${MINOR}.$((PATCH + 1))"
    else
        TAG="v1.2.73"
    fi
fi

if git rev-parse "$TAG" >/dev/null 2>&1; then
    echo "Tag $TAG already exists locally; pushing existing tag..."
else
    git tag "$TAG"
fi

git push origin "$TAG"
echo "✅ Pushed $BRANCH and tag $TAG (triggers build-hyprcandy-qs CI workflow)."
