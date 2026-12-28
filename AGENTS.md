# Repository Guidelines

## Project Structure & Module Organization

This directory is an organization workspace containing multiple checked-out repositories, not a single application. Work inside the relevant repo:

- `html2rss/`: core Ruby gem for scraping, extraction, validation, and RSS generation.
- `html2rss-configs/`: curated feed YAML under `lib/html2rss/configs/`, packaged as the `html2rss-configs` gem.
- `html2rss-web/`: Ruby/Roda web app with a Preact frontend in `frontend/`.
- `html2rss.github.io/`: Astro/Starlight documentation site.
- `botasaurus-scrape-api/`: scraper API bridge between html2rss and Botasaurus for rendered-page fetching.
- `.github/`: org-level GitHub profile, templates, and shared metadata.

Check for repo-local instructions first. `html2rss/AGENTS.md` and `html2rss-web/AGENTS.md` already define stricter workflows.

Canonical personas and which surface owns each job: [product/personas.md](product/personas.md).

### Repo Roles

- `html2rss/` is the runtime and extraction core. It owns config normalization, request/session policy, selectors, auto-source, schema export, and feed builders.
- `html2rss-configs/` is the official feed config set. It owns YAML under `lib/html2rss/configs/`, validation, fetch tests, and `Html2rss::Configs::Catalog` (catalog entries).
- `html2rss-web/` is the product surface. It owns the API, auth/access rules, feed creation UX, frontend app, and OpenAPI contract.
- `html2rss.github.io/` is the public documentation site and feed-directory presentation. The browse UI reads catalog metadata from a running `html2rss-web` instance (`GET /api/v1/configs`).

### Layering

Core owns every capability; web is a thin product surface on top of it.

- `html2rss/` owns config facts, schema and validation, extraction, quality/verdict/diagnostic signals, and a typed `Html2rss::Error` hierarchy that callers rescue by class.
- `html2rss-web/` owns authentication, feature flags, token signing, HTTP/OpenAPI, and UX. It maps core errors to HTTP status and error code in one classifier; it never re-validates config facts or re-implements extraction or quality heuristics.
- When web needs a capability or check core lacks, open the core PR first. A web shim is allowed only with a linked follow-up issue that deletes it after the core release and web gem bump.
- Config keys that `html2rss-web` signs into feed tokens (Customize selectors and options) are a stable contract: subscribers keep those links for years. A core change to such a key ships with a web migration for the signed document version in the same release; web's golden-token specs fail otherwise.
  - Exception, the WHATWG release (workspace#24): `CustomizeSchema::VERSION` 2 rejects version-1 tokens that carry selectors, because the HTML5 parser can change what they match. See `product/whatwg.md`.
- `html2rss-configs/` consumes core's schema; `html2rss.github.io/` describes behavior from the owning repo.

### Feed Directory catalog pipeline

| Layer | Owner | Responsibility |
| --- | --- | --- |
| Schema | `html2rss/` | `directory.*` in JSON schema and `Html2rss::Config::Validator` (`DirectoryConfig`) |
| YAML + catalog rows | `html2rss-configs/` | Config files under `lib/html2rss/configs/`; `Html2rss::Configs::Catalog` builds wire-ready entries |
| API | `html2rss-web/` | `Catalog::Merge` over `Html2rss::Configs::Catalog.entries` (`html2rss-configs` gem), `GET /api/v1/configs`, `CONFIG_CATALOG_ENABLED` |
| Browse UI | `html2rss.github.io/` | Client fetches catalog from the user's instance; no duplicate YAML expansion |

Do not reintroduce `bin/data-update` or hand-edit catalog JSON in the docs repo.

### Cross-Repo Coordination

- Before starting substantial work, classify the task as `core`, `configs`, `web`, `docs`, or `cross-repo`.
- When a task spans repos, state which repo is the source of truth and which repos are downstream consumers before making changes.
- Keep commits and staging scoped to one repo and one logical change whenever possible. Do not mix unrelated edits across child repos.
- Expect follow-up work in downstream repos when core contracts change.

Common dependency paths:

- Changes in `html2rss/` → regenerate schema; update `html2rss-configs` validation; bump `html2rss-web` gem dependency when schema or catalog contract changes.
- Changes in `html2rss-configs/` → `make ready`; `html2rss-web` picks them up by updating its `html2rss-configs` gem ref. No docs `make update`.
- Changes in `html2rss-web/` catalog API → regenerate OpenAPI and frontend client; update docs feed-directory client if wire shape changes.

### Generated Artifacts

Treat these as generated outputs with repo-native owner commands:

- `html2rss/schema/html2rss-config.schema.json`: regenerate from `html2rss` schema tasks/CLI.
- `html2rss-web/public/openapi.yaml`: regenerate from `html2rss-web` request specs and OpenAPI tasks.
- `html2rss-web/frontend/src/api/generated/`: regenerate from `html2rss-web` OpenAPI client tasks.

Do not hand-edit generated artifacts unless the owning workflow explicitly requires it.

### Docs follow behavior

This section owns the rule; each child `AGENTS.md` carries one pointer line to it:
`- Docs: a change to a user-facing surface (config keys or defaults, env vars or flags, CLI/MCP verbs, feed output, user-visible error kinds, operator signals such as logs, health, metrics) updates its page on https://html2rss.github.io in a linked docs PR. The README is an entry point: keep only what a reader needs before a first run or first PR; depth lives on the docs site. Rule owner: html2rss/workspace AGENTS.md.`
- Refactors and internal changes are exempt; when unsure, update the page if one exists. The docs PR may merge after the code PR, within the same release.
- `docs-sync` re-checks the landing-page pitch against core each release.

## Workspace

This root is itself a repo (`html2rss/workspace`). It owns the make-driven chores across the child repos, the planning-board rules in [.agents/tracker.md](.agents/tracker.md), product notes under `product/`, and shared agent skills (`.agents/skills/`, pinned in `skills-lock.json`). Each child is its own clone and stays gitignored here.

- Start sessions at the workspace root, then work inside the child repo the task belongs to.
- Product doctrine (mental model, golden path, interaction budget) lives in [.agents/product.md](.agents/product.md); the `product-owner` skill reads it.
- Incident playbooks live in `.agents/playbooks/`; the `triage` skill loads the one whose signals match.
- `make bootstrap` clones any missing child repo. `make sync` fetches every repo and fast-forwards a default branch only when it is checked out and clean; it never switches branches or touches dirty trees. `make status` prints branch, ahead/behind, dirty count, and worktree count per repo. `make help` lists the rest; writing targets accept `DRY=1`.
- Contributor setup (docs site entry, `make doctor`, committed `.mcp.json`) is decided in [product/dev-setup.md](product/dev-setup.md).
- Workspace changes land by pull request, like every child repo; the bootstrap commit was the only direct push to `main`.
- Skills listed in `skills-lock.json` are installed, not committed: `make skills` installs each from the source and commit pinned in the lock (run it after a fresh clone so the `.claude/skills/` links resolve). `docs-sync` and `release-chain` are owned here and tracked.

## Coding Style & Naming Conventions

Follow each repo's existing conventions and formatter setup. Refer to repo-local `AGENTS.md` and configuration files for language-specific rules and linter commands.

## Commit & Pull Request Guidelines

Recent history uses Conventional Commit prefixes such as `feat:`, `fix:`, `docs:`, and `chore(deps):`. Keep commits scoped to one repo and one logical change. PRs should include a concise description, linked issue or discussion when applicable, and screenshots for UI/docs changes. If a repo has its own contributor or agent guide, treat that as authoritative.
