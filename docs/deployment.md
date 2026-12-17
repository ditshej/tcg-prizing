# Deployment

The server values (host, port, path) are not in the repository; they are in
[#30](https://github.com/ditshej/tcg-prizing/issues/30), step 10. The app has
no packages, no database and no build step (ADR 0004), so the deploy is plain
Git on the server.

## Deploy

```bash
cp .env.deploy.example .env.deploy   # once, fill in the server values
./deploy.sh          # newest release tag (v*)
./deploy.sh v1.2.0   # a given release tag
```

`.env.deploy` stays on the Mac (gitignored) and has `DEPLOY_USER`,
`DEPLOY_HOST`, `DEPLOY_PORT` and `DEPLOY_PATH`. `DEPLOY_BRANCH` is no longer
used; remove it from an old `.env.deploy`.

What happens: `deploy.sh` takes the newest `v*` tag (or the one given),
connects to the server over SSH, then `_deploy.sh` checks for a clean working
tree, fetches the tags and checks the tag out (detached HEAD). `main` is never
deployed: what is not released does not go live. The server checkout is on a
detached tag, not on a branch.

### Switch from branch to tag deploys (once)

Until the first deploy with the new scripts, the server has the old
`_deploy.sh`, which expects the branch `main`. Before that deploy, run once on
the server (with the release tag that contains the new scripts):

```bash
cd <DEPLOY_PATH>
git fetch origin && git fetch --tags origin && git checkout --detach vX.Y.Z
```

From then on `./deploy.sh` on the Mac does the rest.

## Rollback

Deploy the older release tag: `./deploy.sh <older tag>`. Never change files on
the server: the next deploy aborts on a dirty working tree.

## When the deploy aborts

- "no release tag (v*) found": make a release first (e.g. `v0.1.0`) and push
  the tag.
- "tag … not found on origin": the tag is missing on GitHub or misspelt; push
  it or check `git tag --list 'v*'`.
- "uncommitted changes …": on the server `git status`, find out where the
  change came from, then `git checkout -- <file>`.
- Permission denied (publickey) towards GitHub: `ssh -T` with the host alias
  of the server's `origin` on the server; is the deploy key still on GitHub?
