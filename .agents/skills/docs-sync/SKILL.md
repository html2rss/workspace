---
name: docs-sync
description: >-
  Universal Clean Architecture documentation synchronization engine.
  Extracts domain models, application workflows, interface contracts, and
  infrastructure adapters across git revision ranges and maps them to scalable
  documentation hierarchies with atomic, verified commits.
disable-model-invocation: true
---

# Clean Architecture Docs Sync Engine

Authoritative documentation synchronization engine that maintains structural isomorphism between codebase architecture and public documentation.

## Overview

Use this skill as the sole lifecycle mechanism to synchronize, scale, and verify documentation against codebase changes across any git revision range (e.g. release tags, PR ranges, or `vX.Y.Z..HEAD`).

This engine:
1. **Discovers architectural boundaries**: Identifies source codebase layers (Domain, Application, Adapters, Infrastructure) and target doc hierarchies.
2. **Maps changes by architectural layer**: Routes code diffs to their corresponding documentation tier (Concepts, Guides, Specifications, Infrastructure).
3. **Delegates with fit-for-purpose models**: Routes mechanical, testable tasks to lightweight models with precise instructions, reserving capable models for architectural synthesis.
4. **Resolves ambiguities via grilling**: Interactively confirms ambiguous scope or architectural trade-offs with evidence-backed recommendations.
5. **Applies docs engineering discipline**: Writes forward-facing, concise, runnable documentation respecting target framework invariants (Astro/Starlight, Docusaurus, VitePress, etc.).
6. **Stacks atomic commits**: Produces clean, conventional commits per architectural domain.
7. **Enforces multi-tier quality gates**: Audits diff coverage, runs linters, validates broken links, and executes production static builds.

---

## Clean Architecture Documentation Mapping

All documentation updates are organized and scaled according to four macro architectural tiers:

| Architecture Layer | Codebase Artifacts | Documentation Tier | Target Content & Structure |
| :--- | :--- | :--- | :--- |
| **1. Domain / Core** | Domain models, entity invariants, core types, validation rules | **Concepts & Architecture** | Core conceptual models, lifecycle states, data invariants, and domain definitions. |
| **2. Application / Use Cases** | Pipelines, orchestrators, discovery workflows, engines | **Guides & Workflows** | Task-oriented guides, processing funnels, step-by-step tutorials, and recovery behavior. |
| **3. Interface Adapters** | CLI commands, REST/GraphQL/RPC APIs, YAML/JSON schemas, SDKs | **Specifications & References** | Option tables, command-line flags, schema contracts, types, defaults, and valid ranges. |
| **4. Infrastructure / Drivers** | Transports, scrapers, headless browsers, storage, network guards | **Infrastructure & Adapters** | Driver prerequisites, container setups, connection configs, timeouts, and security policies. |

### Internal Refactor Filtering
Pure internal refactors (private helper restructuring, performance optimizations that preserve contracts, internal namespace reorganizations) do **not** produce public documentation churn. The engine identifies and skips internal-only diffs.

---

## Model Selection & Subagent Delegation Strategy

When delegating sub-tasks to subagents, match the model tier to the cognitive depth and verifiability of the task:

| Model Tier | Selection Criteria | Typical Tasks | Prompting Requirement |
| :--- | :--- | :--- | :--- |
| **Lightweight / Fast**<br/>(`flash_lite`, `flash`) | **Mechanical, deterministic, testable work** with unambiguous success criteria. | • Running diffs, linters, or static builds<br/>• Mechanical formatting transformations (e.g. wrapping code in `<Code>` tags)<br/>• Extracting CLI flag lists or JSON schema key definitions<br/>• Broken link auditing | Give precise, self-contained instructions with exact paths, regexes/examples, and clear terminal verification commands. |
| **Capable / Reasoning**<br/>(`pro`, `inherit`) | **High-ambiguity, architectural synthesis, or judgment calls.** | • Classifying multi-repo Clean Architecture boundaries<br/>• Writing forward-facing conceptual architecture docs<br/>• Resolving breaking change trade-offs | Provide architectural context, system constraints, and target audience goals. |

---

## Inputs & Autonomous Discovery

| Parameter | Purpose | Autonomous Resolution Heuristic |
| :--- | :--- | :--- |
| **`source_repo`** | Source code repository | Active workspace or sibling repository containing application source |
| **`revision_range`** | Revision range to analyze | `git describe --tags --abbrev=0`..`HEAD` or latest tag pair from `git tag --sort=-v:refname` |
| **`target_docs_repo`** | Documentation repository / tree | Sibling docs repo (e.g. `*.github.io`), `./docs`, or workspace doc directory |
| **`formatting_invariants`** | Doc component & style rules | Read target `AGENTS.md` and doc framework configs (Starlight `<Code>`, markdown fences, frontmatter) |
| **`commit_mode`** | Commit creation strategy | Stacked atomic commits on active branch |

### Grilling Protocol for Ambiguities
When parameters or architectural mapping cannot be fully resolved autonomously:
1. **Explore first**: Inspect codebase layers, git tags, and doc project structure.
2. **Grill for decisions**:
   - Ask **one focused question at a time**.
   - Present 2–3 structured options with `(Recommended)` on the optimal default first, citing codebase evidence.
   - For open parameters, ask directly without artificial options.
   - Wait for explicit user confirmation before modifying documentation files.

---

## Documentation Engineering Principles

All documentation authored under this engine MUST follow these macro principles:

- **Evidence Ladder**: Trust the closest source of truth:
  1. Executable code, formal schemas, and unit/integration specs
  2. Interface definitions, CLI option parsers, and API contracts
  3. Generated schema artifacts
  4. Existing documentation
- **Write Forward**: Document the system in its present state (what it is, how to use it, how to configure it, success criteria).
  - Never teach via obsolete patterns, deprecated flags, or historical migration narratives unless authoring an explicit upgrade guide.
- **Run-Ready Examples**: Every code snippet, YAML configuration, or CLI command must be syntactically valid and runnable against the target version.
- **Drift & Orphan Elimination**: When an entity, strategy, or CLI flag is removed or renamed in code, eliminate stale doc references across all tiers.
- **Strict Invariant Adherence**: Adhere to target doc framework rules (e.g., custom Starlight `<Code>` components, tab groups, or strict frontmatter schemas) defined in the target repository's `AGENTS.md`.

---

## Step-by-Step Synchronization Workflow

### Phase 1: Source Discovery & Architectural Scan
1. Run diffstat and log across the revision range in `source_repo`:
   ```bash
   git log --oneline <revision_range>
   git diff --stat <revision_range>
   ```
2. Classify touched files into Clean Architecture tiers (Domain, Application, Interface, Infrastructure).
3. Identify public contract changes: new configuration keys, modified CLI flags, new strategy adapters, altered defaults, or deprecated options.

### Phase 2: Docs Delta & Invariant Audit
1. In `target_docs_repo`, check recent commits on the active branch to identify changes already landed.
2. Read target `AGENTS.md` and package/framework configs to lock in component and styling invariants.
3. Identify any auto-generated data artifacts (e.g. catalog datasets or generated JSON) that must not be edited manually.
4. On each core release, re-check every claim in `html2rss.github.io` `src/content/docs/index.mdx` under `#what-it-handles`, and the operator line in `getting-started.mdx`, against core master and web main.
5. Fix or drop any claim that is no longer true, in the same docs PR.
6. Add a pitch line for each new user-facing value reachable from html2rss-web's paste-URL flow.
7. Audit every page under `/reference/` against source in the owning repo: every env var, CLI verb and flag, config key, MCP tool and error code named in docs must exist there, and every user-facing one in source must appear in docs. Fix drift in the same docs PR.
8. In `html2rss.github.io`, run `node scripts/voice-lint.mjs` (also part of `npm run lint`) and fix every hit.
9. On or after 2027-06-30, delete `/guides/migrate-from-gilcreator/` and add a redirect from it to `/guides/deploy/`.

### Phase 3: Layered Documentation Updates
1. Apply surgical, forward-facing documentation updates matching the architectural tier.
2. Embed valid, runnable examples using target component invariants.
3. Purge obsolete or removed options to prevent documentation drift.

### Phase 4: Atomic Commit Stacking
In `target_docs_repo`:
- Commit each architectural documentation unit as a standalone, conventional commit on the active branch:
  - `docs(domain): update core entity model and invariants`
  - `docs(use-cases): add guide for new multi-step workflow`
  - `docs(adapters): document new cli flags and configuration schema`
  - `docs(infrastructure): document headless browser and transport options`

### Phase 5: Multi-Tier Quality Gate
1. **Diff Audit**: Cross-reference source `git diff --stat` against target doc changes to verify 100% public feature coverage.
2. **Linting**: Execute target repo lint checks (e.g. `make lint`, `npm run lint`).
3. **Static Build & Link Verification**: Execute target doc site production build (e.g. `make build`, `npm run build`, `astro build`) to confirm zero broken links or invalid component syntax.
4. **Commit Log Check**: Verify clean stacked commit history (`git log -n <count> --oneline`).

### Phase 6: Live First-Run Verification
Run after the docs change is merged and deployed, or against the current live site when the sweep produced no deploy. If it runs before the deploy, the report states that it reflects the site before the change.
1. Spawn a fresh-context subagent on the Capable / Reasoning tier (the walkthrough needs judgment; no sweep history) that role-plays the docs funnel reader defined in `product/personas.md`. It starts at the site home and follows links as that user would, from first visit to a running product instance and a first output.
2. It checks:
   - Every command is copy-paste runnable against the product's default branch.
   - Funnel pages carry no verbose or architecture copy the reader does not need.
   - Each step states its value to the reader.
   - Where a first-time reader would drop off.
   - Broken links and assets on the rendered site.
3. It reports ranked friction, each item with page, quote, and proposed fix. Fixes return through Phase 3 and re-run Phases 4-5; after they deploy, re-run Phase 6 once and defer anything left as Residual Notes. Do not loop.

---

## Output & Handoff Contract

When documentation synchronization completes, output a structured report:
- **Source Range & Repository**: Source repository path and git revision range analyzed.
- **Architectural Changes Synchronized**: Layer-by-layer breakdown of domain, application, interface, and infrastructure additions.
- **Target Documentation Updated**: List of modified/created files with clickable links (`file:///...`).
- **Stacked Commits**: Table of commit SHAs and conventional commit titles.
- **Quality Gate Results**: Results of linting, static site compilation, and link auditing.
- **Live First-Run Verification**: Ranked friction from the Phase 6 walkthrough, and which items were fixed or deferred.
- **Residual Notes**: Any upstream coordination, follow-up tickets, or intentional deferrals.
