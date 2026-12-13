# Tracker

Read by the `ticket` skill and any agent that files, moves or closes work. This file lives only in html2rss/workspace; child repos do not keep copies.

- kind: github
- Board: org Project 3, https://github.com/orgs/html2rss/projects/3 (`--owner html2rss`). It holds open issues and pull requests from html2rss/workspace and every child repo (html2rss, html2rss-configs, html2rss-web, html2rss.github.io, botasaurus-scrape-api, .github).
- Every new issue and PR goes on the board: `gh project item-add 3 --owner html2rss --url <url>`. `make board-sync` in the workspace catches the rest (`DRY=1` to preview).
- Status field `Status` owns flow only. Use the existing options; do not edit the field:
  - `Backlog / No Prio`: untriaged or not started.
  - `Upcoming deliveries`: picked; the build-now queue.
  - `In progress`: a branch or PR is open.
  - `Done`: closed or merged.
- Admission is labels, not Status: `build-now` (ready to pick up), `build-later` (not picked up until relabelled `build-now`), `research-further` (needs evidence first). Pick work from the board or `gh issue list --label build-now`.
- Roadmap: parent issues labelled `tranche`. No roadmap or task lists in markdown files.
- Hierarchy: sub-issues (`gh issue edit <parent> --add-sub-issue <url>`). Cross-repo work starts as a parent issue in html2rss/workspace, with sub-issues in the child repos. Single-repo work stays in its repo.
- Hard order: `gh issue edit <n> --add-blocked-by <url>`. A core issue that changes the config schema or catalog contract blocks the configs and web issues that consume it.
- Close: only the PR that finishes an issue carries `Closes <owner/repo#N>`. Earlier PRs in a stack say `Part of <owner/repo#N>`. A duplicate or superseded issue is closed with a comment naming the canonical issue.
- New user-facing scope goes through `product-owner` `gate` before it gets `build-now`.
