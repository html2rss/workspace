# Development setup

Every contributor, human or coding agent, starts from this workspace. The [Development setup](https://html2rss.github.io/get-involved/development-setup/) page on the docs site is the single entry; this file records the decisions behind it (2026-12-28) and the options rejected.

## Decisions

- **Entry:** Development setup starts every contributor with `git clone` of the workspace and `make bootstrap`, then sends them to the repo their change belongs to. The docs page owns the depth; the workspace README is the entry point and links there.
- **Single repo:** the page keeps one line for contributors who only need one repo, such as a single config fix in `html2rss-configs`.
- **Core's Ruby:** core runs on the Ruby on `PATH`. It pins one in `.ruby-version`, which rbenv and chruby read as is; asdf reads it with `legacy_version_file = yes`, and mise after `mise settings add idiomatic_version_file_enable_tools ruby`. mise is not required.
- **Prerequisites:** one table, one row per repo, naming the host tools it needs.
- **`make doctor`:** checks the tools each repo's gate needs (`gh` included, because `make clean-merged` calls it), a running Docker daemon, and Ruby 3.3 or later on `PATH` for `html2rss` and `html2rss-configs` (both gemspecs require it). It exits non-zero when any prerequisite is missing, and warns when core's Ruby differs from its pin in `.ruby-version` (or `.tool-versions` on older checkouts). It also warns about leftovers per repo: dirty files, extra worktrees, and local branches merged into origin's default branch. `make clean-merged` clears agent worktrees whose work landed; merged branches elsewhere are deleted by hand.
- **MCP:** the committed `.mcp.json` registers the `html2rss` MCP server and runs the workspace's own core checkout, resolved through the main checkout so it also starts from a linked worktree. It takes `PATH` from an interactive login shell (5-second timeout where `timeout` exists, falling back to the inherited `PATH`), so a desktop client that has no shell activation still finds the version manager's Ruby; the server itself runs from plain `sh`, so shell startup output cannot reach the JSON-RPC stream. `BOTASAURUS_SCRAPER_URL` passes through from the shell; core treats an empty value as unset.
- **Devcontainers:** deleted in `html2rss` and `html2rss.github.io`.
- **Core and web together:** no section until a local-core mount in web's Docker dev setup is verified.
- **Pointers:** child READMEs, the `.github` CONTRIBUTING guide, and the get-involved pages keep one-line pointers to Development setup.
- **Finish a change:** the page ends with the loop: repo gate, PR (plus a linked docs PR when behavior changes), then after merge `make sync` and `make clean-merged`, until `make status` is clean.
- **Chores:** cross-repo chores live in the workspace Makefile; repo-specific chores stay in each repo.

## Rejected

- **Workspace README owns the depth:** the docs-site depth rule in `AGENTS.md` puts depth on the docs site.
- **Fix the devcontainers:** they would be a third setup path that has already gone stale.
- **mise for core:** a contributor should not need one specific version manager.
- **Run core in Docker:** perf baselines and the MCP server would carry container overhead.
- **Installed gem for MCP:** it lags the checkout contributors are changing.
- **A `make finish` target:** it would only chain existing targets.
