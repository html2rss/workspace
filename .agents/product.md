# html2rss product

Product state for the html2rss ecosystem. Personas and the surface that owns each job live in [product/personas.md](../product/personas.md); this file does not repeat them.

## Doctrine

### Primary mental model

- `html2rss-web` is a zero-config, automatic **URL-to-RSS feed generator**.
- **Hero golden path:** paste any article or news URL → receive an instant, valid RSS 2.0 feed link.
- **Default production stack:** `html2rss-web` and `botasaurus-scrape-api` running together via Docker Compose with `AUTO_SOURCE_ENABLED=true`.
- **Interaction budget:** ≤ 3 clicks, < 60 seconds, zero YAML or CSS selectors touched.

### Legacy demotion

- Manual YAML selector authoring is **demoted** to an advanced power-user escape hatch. Never present manual config authoring as the primary entry point, onboarding sequence, or homepage pitch.
- No backward compatibility for obsolete mental models, no legacy apologies, no multi-path confusion. Documentation, interfaces, and code face forward.

### Operator golden path

- **Persona:** Alex, who self-hosts a private instance ([product/personas.md](../product/personas.md)).
- **Golden path:** add a custom feed. Alex has a config YAML that passes `html2rss test` (written by hand or by MCP `capture` → `test`), puts it on the running instance, and the feed URL serves items.
- **Interaction budget:**
  - At most 2 operator actions per feed after first setup.
  - No container restart.
  - No edits to files that also hold unrelated settings, such as accounts or headers.
  - No Compose change after first setup.
- **Fail before live:** an invalid config is rejected with a message when it is added. The instance keeps serving its other feeds.
- **Scope:** curated feeds only. Feeds the operator did not write (third-party sources) reuse this path and stay separate from official configs.

### Botasaurus as first-class companion

- Modern web surfaces rely on JavaScript hydration, client-side rendering, and anti-bot challenges.
- `botasaurus-scrape-api` is not an optional debugging fallback; it is the default companion engine for production instances and auto-source extraction.

### AI curation and MCP

- When pages need curated configs, use the bare MCP tool names. The curation loop is `inspect`, `recon`, `capture`, `validate`, `test`, `apply` and `scrape`; `batch_scrape`, `batch_inspect` and `batch_recon` run the first three over many URLs; `feeds` and `remove` manage feeds saved with `apply`. The server registers these twelve tools (`html2rss/lib/html2rss/mcp/server/tools.rb`). Never use deprecated `*_url` or `*_config` suffixes.
- The `html2rss` MCP server combined with the `html2rss-config` skill in `html2rss-configs` (`.agents/skills/html2rss-config`) is the canonical workflow for AI assistants to inspect, capture, test, and ship curated feeds.

### Documentation and UX quality

- Zero tolerance for robotic AI meta-prose, repetitive bullet lists, circular documentation stubs, or premature CLI flag dumps.
- Plain HTTP and private LAN address deployments must work out of the box: no browser HTTPS upgrade loops, HSTS failures, or blank screens.
- Every Getting Started guide is concrete, single-path, and copy-paste runnable in under 60 seconds.
