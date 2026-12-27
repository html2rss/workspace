---
name: release-chain
description: >-
  Run the html2rss release chain end to end: release the core gem to RubyGems,
  bump html2rss (and optionally html2rss-configs) in html2rss-web, then cut a
  web release so the Docker Hub image publishes. Use when the user says
  "release core", "ship 0.x to rubygems", "bump html2rss in web", "pick up the
  new gem in web", "publish a new docker image", "cut a web release", or any
  part of that chain, even when they name only one step.
disable-model-invocation: true
---

# html2rss release chain

Four hops across two repos. Each hop waits on the previous one being *published*,
not merely merged: a merged version PR is not on RubyGems yet, and a merged web
bump is not on Docker Hub until its GitHub release is published.

```text
core (html2rss)            web (html2rss-web)
1. bump PR → merge
   publish draft release
   → release_gem.yml ──▶ 2. lockfile PR: bundle update html2rss
                          3. (+ html2rss-configs, same PR)
                          → merge
                          4. bump PR → merge
                             publish draft release
                             → release.yml → Docker Hub html2rss/web
5. docs-sync (optional, per released repo)
```

Per-hop mechanics have one owner each, and that owner wins on conflict:

- Core release: `html2rss/AGENTS.md` → `## Release`
- Web gem pickup and app bump: `html2rss-web/AGENTS.md` → `## Ship follow-through`

Read those sections first; this skill adds only the cross-repo order, the wait
gates, the configs decision, and how to run it efficiently.

## Working style

- The upfront `AskUserQuestion` (hop 0) is the sole planned interruption: no
  check-ins, no confirmation before merges or publishes. Mid-run blockers are
  reported, not asked; only a genuinely blocking choice gets one more
  `AskUserQuestion`.
- Long waits (workflow runs, PR checks, RubyGems index, Docker image) run via
  Bash `run_in_background` (`gh run watch --exit-status`,
  `gh pr checks --watch --required`) or Monitor with an until-loop. You are
  re-invoked when they exit; no foreground sleeps or polling loops.
- Issue independent tool calls in one block.
- Release notes and judgment stay in this session. A mechanical step (the
  `bundle update` + `make ready` gate) may go to a `sonnet` or `haiku` subagent,
  only when it saves meaningful context; you still check the diff.

## Execution timeline

```text
main  0 plan → 1 core bump PR → publish core → [RubyGems gate] → 2–3 lockfile PR → merge → 4 bump PR → merge → notes → publish web → proof
side            └ while core CI / release_gem runs: draft notes, prepare web branch
docs                              after core publish ┘ docs-sync agent       after web publish ┘ docs-sync agent  (PRs, not merged)
```

Parallel:

- While core CI or `release_gem` runs: draft core and web notes (read-only `gh`)
  and prepare the web branch from `origin/main`.
- After a release is published: docs-sync for that repo's range runs as a
  background agent (hop 5) while the web hops continue.

Strictly sequential:

- Core publish → web bundle update (the RubyGems gate).
- Lockfile PR merge → web bump dispatch (the workflow branches from `main`).
- Bump PR merge → that merge's `release-drafter.yml` run completes → publish.
  A publish during that run is reverted to draft (see "Publishing a draft").
- Never two publishes racing on the same repo, and never a publish racing the
  drafter.

## 0. Plan once, then run

Gather state in one batch (parallel Bash calls):

```sh
gh release list -R html2rss/html2rss -L 3
gh release list -R html2rss/html2rss-web -L 3
curl -s https://rubygems.org/api/v1/versions/html2rss/latest.json
grep -A3 'remote: https://github.com/html2rss/html2rss-configs' html2rss-web/Gemfile.lock
git ls-remote https://github.com/html2rss/html2rss-configs HEAD
gh pr list -R html2rss/html2rss-web --author app/dependabot --search html2rss
```

Release-drafter keeps a draft release per repo whose tag is the suggested next
version (from PR labels). Ask **one** `AskUserQuestion` call with up to four
questions, each with the state-derived default first, labelled "(Recommended)",
then a skip option:

1. Core version: the core draft tag; "Skip" when RubyGems already has the
   version wanted; "Other" carries a custom semver.
2. html2rss-configs: "Yes" when the configs `HEAD` differs from the web lockfile
   revision, else "No".
3. Web version: the web draft tag; "Skip"; "Other" for a custom semver.
4. docs-sync for the released ranges: "Yes" when any release in the plan has
   Highlights or Behavior changes, else "No".

Versions come from the user; drafts are only defaults. The user chose a single
upfront approval for this skill: the answer approves every merge and both
draft-release publishes in the plan, standing in for the per-step asks in both
repos' `AGENTS.md`. A RubyGems push cannot be undone, so stop and report,
without improvising, when a required check goes red, a workflow fails, or the
state differs from the plan.

Decide each hop on its own state:

- Hop 1: skip when RubyGems already has the target core version.
- Hops 2–3: run when the web lockfile lags the target html2rss *or* the configs
  revision; a configs-only run (no core release) is valid.
- Hop 4: run when the user wants a new image.

Offer the shape that fits the state as the default:

| Shape | Hops |
| --- | --- |
| Full chain | 1 → 2 (html2rss + configs) → 4 → 5 |
| Core without configs | 1 → 2 (html2rss only) → 4 → 5 |
| Configs only (new feeds, no core release) | 2 (configs only) → 4 → 5 |
| Web only (web changes merged, gems current) | 4 → 5 |
| Core only (web picks it up later) | 1 → 5 |

Run exactly the hops the answers leave, with no extra confirmation.

## 1. Core gem → RubyGems

Follow `html2rss/AGENTS.md` `## Release`: dispatch `bump-version.yml` on
`master`, then "Bump PRs and CI" below with branch `release/vX.Y.Z` and required
checks `Ruby 3.3`, `Ruby 3.4`, `Ruby 4.0`, `Ruby 4.1`, `lint`. Wait for the drafter run on
the merge commit, then publish the draft (see "Publishing a draft") in
`html2rss/html2rss`, branch `master`.

Gate: watch the `release gem` run to `success`, then confirm
`"version": "X.Y.Z"` from the RubyGems API above. Starting hop 2 earlier makes
`bundle update html2rss` resolve the old version without error.

## 2–3. Web lockfile PR (html2rss + configs)

Follow `html2rss-web/AGENTS.md` `### html2rss gem pickup`: fresh branch from
`origin/main` (for example `chore/bump-html2rss-X.Y.Z`), everything inside the
`dev` image. Name only the gems in the plan, because a bare `bundle update`
moves everything:

```sh
docker compose -f docker-compose.dev.yml run --rm dev bundle update GEMS
```

`GEMS` is `html2rss html2rss-configs`, `html2rss`, or `html2rss-configs`.
Update both in **one** PR when both move, because html2rss-configs pins
`html2rss ~> 0.N` and often needs the new core.

Check `git diff Gemfile.lock` against the plan:

- Matches (html2rss at `X.Y.Z` and/or a new configs revision): continue.
- Unchanged: open no PR. For html2rss the RubyGems index may lag the publish:
  recheck the API, wait a few minutes (background until-loop), retry once.
  Configs unchanged means `main` already has it. Drop the hop and continue to
  hop 4.
- html2rss stays on the old version because configs (or the `~> 0.34` Gemfile
  constraint) blocks it: stop and report the conflict from `bundle update`'s
  output.
- A configs-only update pulls a newer html2rss along with it: the plan changed,
  so stop and report.

New catalog fields change the API, so when `make ready` fails on
`openapi-verify`, run `make openapi openapi-client` and commit the generated
files. Previous release commit for reference:
`chore(deps): bump html2rss to 0.37.0 and html2rss-configs`.

Gate: `make ready` green, then open the PR. When an open Dependabot PR bumps
only html2rss-configs, close it as superseded and link this PR. Watch the
required checks; with auto-merge armed it merges on green.

## 4. Web version → Docker Hub

Follow `html2rss-web/AGENTS.md` `### App version bump`: dispatch
`bump-version.yml --ref main -f version=X.Y.Z`, then "Bump PRs and CI" with
branch `bump-version/vX.Y.Z` and required checks `frontend`, `ruby`,
`docker-test (false)`, `docker-test (true)`. Merge the hop 2–3 lockfile PR
first: the bump workflow branches from `main` when dispatched.

Finalize the web notes after the bump PR merges and its drafter run completes,
then publish the web draft in
`html2rss/html2rss-web`, branch `main`. Docker tags come from the release tag,
not `config/version.rb`, so a wrong tag ships a wrongly named image.

Gate: the `release` workflow run is `success`, and the image exists:

```sh
docker buildx imagetools inspect html2rss/web:X.Y.Z
```

## 5. Docs sync (when chosen)

`docs-sync` is manual-only (`disable-model-invocation`), so it cannot be invoked
as a skill. Once a repo's release is published, start a background `Agent` for
that repo's `vPREV..vX.Y.Z` range (the same range as its release notes). Tell it
to follow `.agents/skills/docs-sync/SKILL.md`, target `html2rss.github.io/`,
open a docs PR there, and not merge it. The upfront answer covers opening that
PR; leave it for the user to review.

Both docs agents write to the same `html2rss.github.io/` clone. Start each with
`isolation: "worktree"` and its own branch (`docs/sync-html2rss-vX.Y.Z`,
`docs/sync-web-vX.Y.Z`). If the core agent is still running when web publishes,
send the web range to it with `SendMessage` so one agent owns one docs PR.

## Bump PRs and CI

Both bump workflows bump the version file, regenerate artifacts (core: config
schema; web: OpenAPI spec and frontend client), and open the PR with
`peter-evans/create-pull-request` using the `BUMP_VERSION_TOKEN` secret, a user
PAT. That token is what makes CI run on the PR: when the secret is missing, the
workflow falls back to `github.token`, and GitHub does not start workflows for
events created by that token, so the PR shows no checks.

Act as soon as the next step can start. Both repos allow auto-merge, so arm it the
moment a PR exists. GitHub then squash-merges when the required checks pass,
without waiting for this session to wake up:

```sh
gh workflow run bump-version.yml -R REPO --ref BRANCH -f version=X.Y.Z
# a fresh dispatch can take seconds to appear: wait for a run newer than the dispatch
gh run list -R REPO --workflow bump-version.yml -L 1 --json databaseId,createdAt
gh run watch RUN_ID -R REPO --exit-status                 # run_in_background
gh pr merge BUMP_BRANCH -R REPO --auto --squash --delete-branch
gh pr checks BUMP_BRANCH -R REPO --watch --required --fail-fast   # run_in_background
```

Your own lockfile PR (hops 2–3) works the same way: arm `--auto` right after `gh pr create`.

When the background watch exits, act on its result right away:

- Green: confirm `gh pr view BUMP_BRANCH -R REPO --json state` shows `MERGED`
  (auto-merge can lag a few seconds; Monitor until it does), then start the
  next hop in the same turn.
- Red (`--fail-fast` exits on the first failing required check): auto-merge
  stays armed but never fires. Run `gh pr merge --disable-auto`, read the failed
  log (`gh run view --log-failed | tail -60`), and report.

Each publish starts a release workflow (`release gem` or `release`). Watch that
run in the background as well, and when it exits run the gate check from that hop
immediately: the RubyGems API, or `imagetools inspect`.

- PR exists but has no checks after a minute: the PAT fell back. Close and
  reopen the PR with your own `gh` (`gh pr close` then `gh pr reopen`) to fire
  `pull_request` events, and tell the user to restore the secret.
- The bump workflow run fails: stop and report; do not hand-edit the version
  file.
- Release-drafter (`update_release_draft`) runs on each merge, so the draft body
  changes after every merge, and a publish during that run is reverted. Notes
  drafted earlier are provisional.

## Release notes

Every PR mention is a Markdown link with the short reference as its text:
`[#717](https://github.com/html2rss/html2rss/pull/717)`. Never paste a bare
URL or a bare `#N`. Other links work the same way: the text names the target
(`[html2rss v0.37.0](…/releases/tag/v0.37.0)`, `[v0.36.2...v0.37.0](…/compare/…)`).

Drafts list one line per PR. Replace that list with notes written for users
before publishing. Model them on the published `html2rss/html2rss` v0.37.0 and
`html2rss/html2rss-web` v1.20.0 releases:

```markdown
<One paragraph: what this release gives users, in plain words.>

## Highlights

- **<Bold lead naming the user gain.>** What it does, how to turn it on (config
  key, CLI flag, MCP arg, env var), and the default. ([#N](PR URL))

## Fixes

- **<What now works.>** Old symptom → new behavior. ([#N](PR URL))

## Behavior changes

Check these before upgrading.

- **<What changed.>** Who is affected and what to change. ([#N](PR URL))

## Maintenance

- One or two compressed lines: dependency bumps (name notable versions), tests, CI.

**Full Changelog**: [vPREV...vX.Y.Z](https://github.com/html2rss/REPO/compare/vPREV...vX.Y.Z)
```

- Source: the merged PRs between the previous tag and the release commit
  (`gh api repos/html2rss/REPO/compare/vPREV...BRANCH --jq '.commits[].commit.message'`
  plus `gh pr view N` per PR, in parallel). Group by what users get, not by commit.
- Leave out empty sections. Put internal-only refactors under Maintenance or drop them.
- Web notes: when html2rss moved, one Highlight summarizes the core gains and
  links the core release as `[html2rss vX.Y.Z](https://github.com/html2rss/html2rss/releases/tag/vX.Y.Z)`;
  Behavior changes repeats core breaks that reach web users.
- `vPREV` is the latest published (non-draft) tag; the compare link uses
  `vPREV...vX.Y.Z` with the final tag.
- Before publishing: `grep -nE '(^|[^(])https?://|(^|[^[])#[0-9]+' NOTES.md`
  must print nothing, so every URL and PR number sits inside a Markdown link.
- Follow the outward-text rules: no hosts, secrets, or customer content.

## Publishing a draft

Every merge to the default branch starts `release-drafter.yml` (`push`, no
concurrency group). That run reads the draft, then writes it back with
`draft: true`, its resolved tag, and its commit-list body. A publish that lands
between the read and the write is silently reverted: the release returns to
draft under the drafter's tag with the commit-list body, while the tag and the
release workflow it fired (gem push, image) remain. This happened with core
v0.38.0. So:

1. **Wait for the drafter run on the merge commit.** Take the bump PR's merge
   SHA and watch the drafter run for it to completion before touching the
   draft:

   ```sh
   SHA=$(gh pr view BUMP_BRANCH -R html2rss/REPO --json mergeCommit --jq .mergeCommit.oid)
   gh run list -R html2rss/REPO --workflow release-drafter.yml --commit "$SHA" --json databaseId,status
   gh run watch RUN_ID -R html2rss/REPO --exit-status   # run_in_background
   ```

   No run listed yet means it has not started: wait for it; do not publish.
   Also check that no other drafter run is `in_progress` or `queued` on the
   repo (`--status in_progress`, `--status queued`).

2. **Publish by release id.** Release-drafter's tag is only a suggestion (it
   re-resolves from labels and is often a patch bump). Address the draft by
   id, not tag, and set tag, title, target, notes and `draft=false` in one
   call:

   ```sh
   ID=$(gh api repos/html2rss/REPO/releases --jq '[.[] | select(.draft)][0].id')
   gh api -X PATCH repos/html2rss/REPO/releases/$ID -f tag_name=vX.Y.Z \
     -f name=vX.Y.Z -f target_commitish=BRANCH -F body=@NOTES.md \
     -F draft=false -F make_latest=true --jq '{tag_name,draft,html_url}'
   ```

3. **Verify after the release workflow finishes.** Then re-check that the
   release is still published with your notes, so a late drafter write is
   caught:

   ```sh
   gh release list -R html2rss/REPO -L 3 --json tagName,isDraft,isLatest
   gh release view vX.Y.Z -R html2rss/REPO --json body --jq '.body | split("\n")[0]'
   ```

   `release view vX.Y.Z` returning "not found", while a draft exists under
   another tag, means it was reverted.

**Recovery from a reverted publish.** Re-run step 2 on the reverted draft's id.
Re-publishing fires the release workflow again. Core's second `release gem`
run fails with "Repushing of gem versions is not allowed", which is harmless
because the first push stands; confirm the RubyGems API still shows `X.Y.Z` and
say so in the report. Web's `release` run rebuilds and re-pushes the same
Docker tags; let it finish and re-run the `imagetools inspect` gate.

## Report

One line per hop: version, PR link, release link, and the final proof (RubyGems
version, Docker tag digest), plus the docs-sync PR links if it ran. Name any hop
that was skipped and why.
