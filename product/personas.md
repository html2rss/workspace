# Personas and surface ownership

Canonical product personas for html2rss. A persona without a named surface is a feature magnet — do not invent SPA work for journeys that already have an owning surface.

**Decided against:** the studio-stack plans for a **View as YAML** export and a **Propose for Feed Directory** handoff did not ship with Customize (html2rss-web #1218–#1220) and are dropped. SPA YAML serves no persona beyond MCP `capture` and breaks the zero-YAML budget; site suggestions go through the html2rss-configs "Suggest a site" issue template, linked from the docs feed directory page. Do not cite either as an SPA surface.

Related: [html2rss-web design system](../html2rss-web/docs/design-system.md) (SPA chrome), [html2rss-web contributor guide](../html2rss-web/docs/README.md) (operator flags), gem MCP docs (`mcp-server`, `ai-agent-workflows`), and the `html2rss-config` skill (`.agents/skills/html2rss-config/` in html2rss-configs; `new` / `repair` / `expand`).

## Surface ownership

| Persona | Job | Owning surface | html2rss-web role | Not this surface |
| --- | --- | --- | --- | --- |
| **Sam** (SPA primary) | Follow a site that has no feed | SPA: URL → Result → Copy | Create, token, catalog find, feed workspace (Copy feed URL; Customize for token holders when enabled) | YAML authoring, MCP, in-app directory editor |
| **Alex** (operator) | Run a private instance | Compose + env flags | Token, catalog, `html2rss-web registry add` into the feeds directory, `CUSTOMIZE_ENABLED` | In-browser config IDE |
| **Morgan** (AI/MCP) | Agent scrapes and mass-creates feeds for *their* project | Gem MCP (stdio/http) | Optional: loop `POST /api/v1/feeds` to mint **hosted** feed URLs on Alex’s instance | Result-page selector clicks, batch UI, configs repo metadata |
| **Riley** (configs maintainer) | Automate directory bureaucracy (recon ledger, catalog fields, quality gate) | `html2rss-config` skill + MCP `capture` → `test` → `apply` | Downstream: `GET /api/v1/configs` `last_result` as a repair signal once an image ships the configs release | SPA Customize as directory authoring, hosted feed tokens as the source of truth |

The bookmarklet and the docs funnel reader below are **Sam on-ramps**, not extra personas.

**Docs funnel reader** (first-time self-hoster, "light Alex"): goal is Sam's job, so they need a running instance first. Owning surface: the docs site (html2rss.github.io: home → Getting Started → Deployment). Success: a running html2rss-web instance and the first feed URL copied into a reader. Non-goal: learning how gem, web, Botasaurus, and configs fit together.

## Sam — SPA primary

- **Job:** Paste a listing URL, get a feed URL, subscribe in a reader. Sites may be in any language (see the docs language-support page, `html2rss.github.io` `ruby-gem/reference/language-support`).
- **Owning surface:** html2rss-web SPA.
- **Golden path:** Create → token (if needed) → feed workspace (**Feed ready**) → **Copy feed URL**.
- **Feed workspace:** a created feed opens at `#/result/:token` with **Feed ready**, the feed URL and **Copy feed URL** (focused) in the side pane, and its items in the preview. **Create another feed** starts over. Refresh or a cold deep link lands on the feed's public page.
- **Feed page:** `#/feed/<feed path>` shows any served feed (token or static) without a token: title, source, **Copy feed URL**, Copy JSON Feed URL, the `feed:` link, and its items. A browser that opens a feed URL is redirected there; feed readers get the feed itself. It replaces the XSL browser view.
- **Customize** (access token and `CUSTOMIZE_ENABLED`): the side pane shows a collapsed **Customize** row under the feed URL; opening it swaps the pane to the Customize controls, with a preview that updates as controls change. **Update feed URL** signs a new feed token; the old link keeps working. It corrects an almost-right feed (hide items, language and time zone, fetch method, own item selectors); it is not an authoring product. Copy stays the primary action; Customize is an optional correction, never a required step.
- **Empty extraction:** with Customize available, the create error (`EXTRACTION_EMPTY`) offers **Customize feed**, which opens the workspace without a feed URL; **Create feed** (or **Create anyway** on severe warnings) mints one, **Back** returns.
- **Customize off / no token:** empty extraction stays a create error and selector controls stay hidden. Invalid URL and auth stay on create / token.
- **Non-goal:** Learning YAML, MCP, or directory contribution as a full authoring product through the SPA.

## Alex — operator

- **Job:** Self-host a private instance with the right flags and local feeds.
- **Owning surface:** Docker Compose / env (`AUTO_SOURCE_ENABLED`, `CUSTOMIZE_ENABLED`, `CONFIG_CATALOG_ENABLED`, access token) plus `html2rss-web registry add`, which writes one validated file per feed into the feeds directory (`HTML2RSS_FEEDS_DIR`).
- **html2rss-web role:** Configure capability. `CUSTOMIZE_ENABLED` defaults to on outside production and off in production; when it is off or the caller has no token, Customize and its selector controls stay hidden. Curated YAML reaches the instance through `html2rss-web registry add`, not the SPA.
- **Non-goal:** An in-browser config IDE as a substitute for CLI, MCP, or feed files in the feeds directory.

## Morgan — AI / MCP agent

- **Job:** Agent-driven scrape and durable feed configs for *their* projects (including mass create).
- **Owning surface:** html2rss gem MCP — articles now via `scrape` / `batch_scrape`; durable YAML via `capture` → `test` → `apply`.
- **html2rss-web role (optional):** Authenticated `POST /api/v1/feeds` (and catalog read) to store **hosted** feed URLs on an instance. Without `CUSTOMIZE_ENABLED` that endpoint runs auto-source only and rejects `selectors`; with it, selectors sign into one feed token, not a durable config. Curated YAML reaches an instance through the shared feeds directory (`HTML2RSS_FEEDS_DIR`, the same path for the gem's MCP `apply --save` and for html2rss-web). Selectors belong in MCP first; Customize's `POST /api/v1/feeds/{validate,preview,suggestions}` are not a second MCP.
- **Non-goal:** An SPA batch console, or treating web Customize validate/preview/suggestions as agent tooling.

## Riley — configs maintainer

- **Job:** Ship curated YAML to html2rss-configs (recon BUILD/DEFER/DROP, `directory.*`, quality gate).
- **Owning surface:** `html2rss-config` skill modes + MCP `capture` → `test` → `apply`.
- **html2rss-web role:** Consumes published bundles; `last_result` on `GET /api/v1/configs` is a repair signal after sync — not an in-app repair dashboard. Riley owns the configs quality gate; the SPA never runs it.
- **Non-goal:** Authoring directory configs in the SPA. Customize signs selectors into one feed link; it produces no configs YAML or directory PR.
