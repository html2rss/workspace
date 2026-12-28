<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://html2rss.github.io/brand/wordmark-on-dark.svg">
  <img alt="html2rss" src="https://html2rss.github.io/brand/wordmark-on-light.svg" height="48">
</picture>

# html2rss workspace

The parent checkout for the html2rss repositories: shared chores, planning rules, and agent skills. Clone it once, run `make bootstrap`, and every html2rss repository is checked out side by side.

This is the starting point for contributors, humans and coding agents alike. To use html2rss, start at the [docs site](https://html2rss.github.io).

## Quick start

```sh
git clone https://github.com/html2rss/workspace html2rss && cd html2rss && make bootstrap && make doctor
```

`make doctor` checks the host tools each repository needs, including `gh`, which `make clean-merged` calls, and lists leftovers to tidy. Core runs on the Ruby on `PATH`, pinned in `html2rss/.ruby-version` for any version manager; mise is not required. The full setup, prerequisites per repository, and the loop for finishing a change are on [Development setup](https://html2rss.github.io/get-involved/development-setup/).

If you work with an AI coding agent, run `make skills` to install the agent skills pinned in `skills-lock.json`. The committed `.mcp.json` registers the html2rss MCP server from your local `html2rss` checkout.

Each child repository is its own clone and is ignored by this repository. Work inside the child repo your change belongs to, and follow its own contributor guide.

## Repositories

| Repository | Role |
| --- | --- |
| [html2rss](https://github.com/html2rss/html2rss) | Ruby gem that generates RSS 2.0 feeds from HTML or JSON pages using CSS selectors or auto-detection. |
| [html2rss-web](https://github.com/html2rss/html2rss-web) | Ruby/Roda web app and Preact frontend for creating feeds and serving the Feed Directory. |
| [html2rss-configs](https://github.com/html2rss/html2rss-configs) | Curated feed configs, packaged as the `html2rss-configs` gem and listed in the Feed Directory. |
| [html2rss.github.io](https://github.com/html2rss/html2rss.github.io) | Documentation site and feed directory presentation. |
| [botasaurus-scrape-api](https://github.com/html2rss/botasaurus-scrape-api) | Dockerized API that fetches JavaScript-rendered pages with Botasaurus. |
| [.github](https://github.com/html2rss/.github) | Organization profile, issue and PR templates, and contributing guide. |

## Everyday commands

- `make doctor`: host prerequisites per repository (fails when one is missing), plus leftovers.
- `make status`: branch, ahead/behind, dirty files, and worktree count per repository.
- `make sync`: fetch everything, and fast-forward a default branch only when it is checked out and clean.
- `make help`: list every target.

Writing targets accept `DRY=1` to preview, for example `make sync DRY=1`.

## Documentation

User docs live on [html2rss.github.io](https://html2rss.github.io). Behavior changes update the docs site in a linked PR; the rule is in [AGENTS.md](AGENTS.md#docs-follow-behavior).

## Planning

Work is planned on the [org project board](https://github.com/orgs/html2rss/projects/3). Board rules are in [.agents/tracker.md](.agents/tracker.md).

## Contributing

Read the [contributing guide](https://github.com/html2rss/.github/blob/main/CONTRIBUTING.md) and the [contributing page on the docs site](https://html2rss.github.io/get-involved/contributing). Changes to this repository land by pull request.

## Layout

- `Makefile`: the chores listed by `make help`.
- `bin/`: scripts behind the Makefile targets.
- `.mcp.json`: the html2rss MCP server for coding agents, run from the local core checkout.
- `product/`: product notes, starting with [personas](product/personas.md) and [development setup decisions](product/dev-setup.md).
- `.agents/`: planning-board rules, product doctrine, and shared agent skills.
- `AGENTS.md`: the guide for coding agents; it also holds the cross-repo rules.

## License

[MIT](LICENSE)
