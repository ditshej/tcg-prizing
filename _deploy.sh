#!/bin/sh
set -eu

# Runs on the server, inside the checkout. Checks out the release tag that
# deploy.sh passes in. No composer, no migrations, no cache: the app has no
# packages, no database and no build step (ADR 0004).

TAG="${1:?usage: _deploy.sh <tag>}"

case "$TAG" in
    v*) ;;
    *)
        echo "Deploy aborted: '$TAG' is not a release tag (v*)." >&2
        exit 1
        ;;
esac

git fetch --quiet --tags origin

# diff-index compares stat data; refresh first so a touched but unchanged
# file (Plesk fixing permissions) does not count as a change.
git update-index -q --refresh || true
if ! git -c core.fileMode=false diff-index --quiet HEAD --; then
    echo "Deploy aborted: uncommitted changes in the server working tree." >&2
    echo "Inspect on the server with: git status" >&2
    exit 1
fi

git checkout --quiet --detach "refs/tags/$TAG"

echo "Deployed: $TAG ($(git rev-parse --short HEAD))"
