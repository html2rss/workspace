# Development setup

Every contributor, human or coding agent, starts from this workspace. The [Development setup](https://html2rss.github.io/get-involved/development-setup/) page on the docs site is the single entry; this file records the decisions behind it (2026-12-28) and the options rejected.

## Decisions

- **Entry:** Development setup starts every contributor with `git clone` of the workspace and `make bootstrap`, then sends them to the repo their change belongs to. The docs page owns the depth; the workspace README is the entry point and links there.
- **Single repo:** the page keeps one line for contributors who only need one repo, such as a single config fix in `html2rss-configs`.
- **Prerequisites:** one table, one row per repo, naming the host tools it needs.
- **`make doctor`:** checks the tools each repo's gate needs (`gh` included, because `make clean-merged` calls it), a running Docker daemon, core's Ruby version from `html2rss/.tool-versions` through mise, and Ruby 3.3 or later for `html2rss-configs` (both gemspecs require it). It exits non-zero when any prerequisite is missing. It also warns about leftovers per repo: dirty files, extra worktrees, and local branches merged into origin's default branch. `make clean-merged` clears agent worktrees whose work landed; merged branches elsewhere are deleted by hand.
- **MCP:** the committed `.mcp.json` registers the `html2rss` MCP server and runs the workspace's own core checkout, resolved through the main checkout so it also starts from a linked worktree. `MISE_EXEC_AUTO_INSTALL=false` keeps the first start from building Ruby. `BOTASAURUS_SCRAPER_URL` passes through from the shell; core treats an empty value as unset.
- **Devcontainers:** deleted in `html2rss` and `html2rss.github.io`.
- **Core and web together:** no section until a local-core mount in web's Docker dev setup is verified.
- **Pointers:** child READMEs, the `.github` CONTRIBUTING guide, and the get-involved pages keep one-line pointers to Development setup.
- **Finish a change:** the page ends with the loop: repo gate, PR (plus a linked docs PR when behavior changes), then after merge `make sync` and `make clean-merged`, until `make status` is clean.
- **Chores:** cross-repo chores live in the workspace Makefile; repo-specific chores stay in each repo.

## Rejected

- **Workspace README owns the depth:** the docs-site depth rule in `AGENTS.md` puts depth on the docs site.
- **Fix the devcontainers:** they would be a third setup path that has already gone stale.
- **Installed gem for MCP:** it lags the checkout contributors are changing.
- **A `make finish` target:** it would only chain existing targets.
