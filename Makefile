# Workspace umbrella: git and board chores across this repo and its child repos.
# Each child repo's own Makefile owns its gates; this file only keeps checkouts current.
# Preview any writing target with DRY=1 (`make sync DRY=1` or `DRY=1 make sync`).

OWNER    := html2rss
CHILDREN := html2rss html2rss-configs html2rss-web html2rss.github.io botasaurus-scrape-api .github
# A linked worktree has no child checkouts; fall back to the main checkout's.
MAIN      := $(abspath $(dir $(shell git rev-parse --path-format=absolute --git-common-dir)))
CHILDDIRS := $(foreach c,$(CHILDREN),$(if $(wildcard $(c)/.git),$(c),$(MAIN)/$(c)))
REPOS     := . $(CHILDDIRS)
DRYFLAG    = $(if $(DRY),--dry-run)
SKILLS_CLI_VERSION := 1.10.1

.DEFAULT_GOAL := help
.PHONY: help bootstrap skills doctor sync status clean-merged prune board-sync what-next-inputs

help: ## List targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-18s %s\n", $$1, $$2}'

bootstrap: ## Clone any missing child repo (needs gh, or falls back to HTTPS git clone)
	@for r in $(CHILDREN); do \
	  if [ -e $$r/.git ]; then echo "== $$r present"; \
	  elif command -v gh >/dev/null; then gh repo clone $(OWNER)/$$r $$r; \
	  else git clone https://github.com/$(OWNER)/$$r.git $$r; fi \
	  || exit 1; \
	done

# `skills install` rewrites the lock with re-sorted keys; restore the committed bytes.
skills: ## Install the agent skills pinned in skills-lock.json into .agents/skills/
	@command -v npx >/dev/null || { echo "make skills: npx (Node.js) is required" >&2; exit 1; }
	@cp skills-lock.json skills-lock.json.orig && \
	  npx -y skills@$(SKILLS_CLI_VERSION) install -y </dev/null; rc=$$?; \
	  mv skills-lock.json.orig skills-lock.json; exit $$rc

doctor: ## Check host prerequisites per repo (fails when one is missing) and warn about leftovers
	@bin/doctor $(REPOS)

sync: ## Fetch all; fast-forward the default branch only when checked out and clean (DRY=1 to preview)
	@bin/sync $(DRYFLAG) $(REPOS)

status: ## Branch, ahead/behind, dirty files, worktree count per repo
	@bin/status $(REPOS)

clean-merged: ## Remove clean agent worktrees + branches whose work landed (DRY=1 to preview)
	@bin/clean-merged $(DRYFLAG) $(REPOS)

prune: ## Drop worktree records whose directories are gone (locked ones stay; DRY=1 to preview)
	@for r in $(REPOS); do \
	  echo "== $$r"; \
	  git -C $$r worktree prune --verbose $(if $(DRY),--dry-run); \
	done

board-sync: ## Add every open issue and PR of all repos to org Project 3 (DRY=1 to preview)
	@DRY=$(DRY) bin/board-sync

what-next-inputs: ## Print the weekly repo and board signals for a what-next review
	@bin/what-next-inputs
