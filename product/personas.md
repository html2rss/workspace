# Personas and surface ownership

Canonical product personas for html2rss. A persona without a named surface is a feature magnet — do not invent SPA work for journeys that already have an owning surface.

**Status:** items marked *(planned: studio stack)* describe the html2rss-web studio PRs (#1218–#1220, open; #1152 was closed unmerged). Items marked *(planned: registry)* describe html2rss-web #1097 and html2rss-configs #317. Neither is on `main` yet. Remove each marker when its PRs merge.

Related: [html2rss-web design system](../html2rss-web/docs/design-system.md) (SPA chrome), [html2rss-web contributor guide](../html2rss-web/docs/README.md) (operator flags), gem MCP docs (`mcp-server`, `ai-agent-workflows`), and the `html2rss-config` skill (`.agents/skills/html2rss-config/` in html2rss-configs; `new` / `repair` / `expand`).

## Surface ownership

| Persona | Job | Owning surface | html2rss-web role | Not this surface |
| --- | --- | --- | --- | --- |
| **Sam** (SPA primary) | Follow a site that has no feed | SPA: URL → Result → Copy | Create, token, catalog find, result workspace (unresolved → ready), directory issue handoff *(planned: studio stack)* | YAML authoring, MCP, in-app directory editor |
| **Alex** (operator) | Run a private instance | Compose + env flags | Token, catalog, `html2rss-web registry add` / local path registry *(planned: registry)*, `STUDIO_ENABLED` *(planned: studio stack)* | In-browser config IDE |
| **Morgan** (AI/MCP) | Agent scrapes and mass-creates feeds for *their* project | Gem MCP (stdio/http) | Optional: loop `POST /api/v1/feeds` to mint **hosted** feed URLs on Alex’s instance | Result-page selector clicks, batch UI, configs repo metadata |
| **Riley** (configs maintainer) | Automate directory bureaucracy (recon ledger, catalog fields, quality gate, registry) | `html2rss-config` skill + MCP `capture` → `test` → `apply` | Downstream: `GET /api/v1/configs` `last_result` as a repair signal after sync; may receive SPA GitHub-issue stubs *(planned: studio stack)* | SPA studio as directory authoring, hosted feed tokens as the source of truth *(planned: studio stack)* |

The bookmarklet and the docs funnel reader below are **Sam on-ramps**, not extra personas.

**Docs funnel reader** (first-time self-hoster, "light Alex"): goal is Sam's job, so they need a running instance first. Owning surface: the docs site (html2rss.github.io: home → Getting Started → Deployment). Success: a running html2rss-web instance and the first feed URL copied into a reader. Non-goal: learning how gem, web, Botasaurus, and configs fit together.

## Sam — SPA primary

- **Job:** Paste a listing URL, get a feed URL, subscribe in a reader. Sites may be in any language (see the docs language-support page, `html2rss.github.io` `ruby-gem/reference/language-support`).
- **Owning surface:** html2rss-web SPA.
- **Golden path:** Create → token (if needed) → Result (ready) → **Copy feed URL**. On `main` today, an empty extraction ends in a create error.
- *(planned: studio stack)* **Result workspace:** one frame, two phases. Empty extraction (`EXTRACTION_EMPTY`) with studio enabled and an access token opens **unresolved** (`#/result`, no feed token): listing URL as subject, wire `Decision#message` as notice, refine open, **Save and generate feed** as the only primary. A successful save with items becomes **ready** (`#/result/:token`): **Feed ready**, **Copy feed URL** primary with focus, refine demoted/collapsed, meadow shows the minted preview. Refresh or a cold deep link does not rehydrate — same unmatched-result recovery to create.
- *(planned: studio stack)* **Recovery:** wrong list or missing Title/Link/Published stay on ready behind demoted **Refine selectors** (collapsed by default). A different listing is **Create another feed**. It is not an authoring product.
- *(planned: studio stack)* **Directory handoff:** on ready only, demoted **Propose for Feed Directory** opens a prefilled html2rss-configs GitHub issue (channel URL + selectors + blank `directory.*`). Not an in-app configs editor; Riley still runs the configs quality gate.
- **Studio off / no token:** empty extraction stays a create error. Invalid URL and auth stay on create / token.
- **Non-goal:** Learning YAML, MCP, or directory contribution as a full authoring product through the SPA.

## Alex — operator

- **Job:** Self-host a private instance with the right flags and local feeds.
- **Owning surface:** Docker Compose / env (`AUTO_SOURCE_ENABLED`, `STUDIO_ENABLED` *(planned: studio stack)*, `CONFIG_CATALOG_ENABLED`, access token) plus `html2rss-web registry add` (or a local path registry in `registries.yml`) *(planned: registry)*.
- **html2rss-web role:** Configure capability. *(planned: studio stack)* When studio is off or the caller has no token, selector controls and Refine stay hidden. *(planned: studio stack)* **View as YAML** on an authenticated result is a read-only `channel.url` plus selectors export for that page, suitable to copy into a local registry feed via `html2rss-web registry add`. *(planned: studio stack)* **Propose for Feed Directory** is a GitHub-issue handoff with blank `directory.*` fields — not a `directory.*` configs PR from the SPA.
- **Non-goal:** An in-browser config IDE as a substitute for CLI, MCP, or local registry YAML.

## Morgan — AI / MCP agent

- **Job:** Agent-driven scrape and durable feed configs for *their* projects (including mass create).
- **Owning surface:** html2rss gem MCP — articles now via `scrape` / `batch_scrape`; durable YAML via `capture` → `test` → `apply`.
- **html2rss-web role (optional):** Authenticated `POST /api/v1/feeds` (and catalog read) to store **hosted** feed URLs on an instance. That endpoint runs auto-source only and ignores curated selectors; curated YAML reaches an instance through the shared local registry directory (`HTML2RSS_REGISTRY_DIR` = the instance's local registry path) *(planned: registry)*. Selectors belong in MCP first; studio POST bodies *(planned: studio stack)* are not a second MCP.
- **Non-goal:** An SPA batch console, or treating web studio validate/preview/suggest *(planned: studio stack)* as agent tooling.

## Riley — configs maintainer

- **Job:** Ship curated YAML to html2rss-configs (recon BUILD/DEFER/DROP, `directory.*`, quality gate, registry bundle).
- **Owning surface:** `html2rss-config` skill modes + MCP `capture` → `test` → `apply`, then `registry-build` *(planned: registry)*.
- **html2rss-web role:** Consumes published bundles; `last_result` on `GET /api/v1/configs` is a repair signal after sync — not an in-app repair dashboard. May receive prefilled GitHub-issue stubs from the SPA ready handoff *(planned: studio stack)*; still owns the configs quality gate.
- **Non-goal:** Authoring directory configs in the SPA. **View as YAML** / issue stubs *(planned: studio stack)* are `channel.url` plus selectors (plus blank `directory.*` on the issue), not SPA-owned directory PRs.
