#!/bin/sh
set -eu

# Runs on the Mac. Deploys the newest release tag (v*), or the tag given as
# argument: ./deploy.sh v1.2.0. There is no build step (ADR 0004) and nothing
# to upload: the server fetches the repository itself. This script only
# triggers _deploy.sh over SSH.

cd "$(dirname "$0")"

if [ ! -f .env.deploy ]; then
    echo "Error: .env.deploy not found. Copy .env.deploy.example and fill in the server values." >&2
    exit 1
fi

set -a
. ./.env.deploy
set +a

git fetch --quiet --tags origin

TAG="${1:-$(git tag --list 'v*' --sort=-v:refname | head -n 1)}"
if [ -z "$TAG" ]; then
    echo "Deploy aborted: no release tag (v*) found. Make a release first, e.g. v0.1.0." >&2
    exit 1
fi
case "$TAG" in
    v*) ;;
    *)
        echo "Deploy aborted: '$TAG' is not a release tag (v*)." >&2
        exit 1
        ;;
esac
if ! git ls-remote --exit-code --tags origin "refs/tags/$TAG" >/dev/null; then
    echo "Deploy aborted: tag '$TAG' not found on origin." >&2
    exit 1
fi

echo "Deploying $TAG..."
ssh -p "$DEPLOY_PORT" "$DEPLOY_USER@$DEPLOY_HOST" -t \
    "cd '$DEPLOY_PATH' && sh ./_deploy.sh '$TAG'"
