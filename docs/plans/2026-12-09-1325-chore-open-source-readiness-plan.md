---
title: Prepare repository for open-source release with Every Frontier badge and compound.yaml
date: 2026-12-09
type: chore
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Prepare repository for open-source release

## Goal Capsule

- **Objective:** Anyone can clone, install, test, and contribute to Ambient Town from a public GitHub repository under a clear MIT license, with Every Frontier attribution, `compound.yaml` agent contribution terms, working HTTPS dependency setup, and no stray internal workflow artifacts in the working tree.
- **Means:** Add `LICENSE` and `compound.yaml`; add the Every Frontier badge kit and "Agents welcome" table to `README.md`; add the outside-contribution clause to `AGENTS.md`; update `bin/setup` to use `script/install-js`; remove untracked-intent/stray internal directories (`.compound-engineering/`, `bb-plugin-ambient-live/`, `docs/ideation/`, `docs/dogfood-reports/`, `docs/residual-review-findings/`); and clean up package metadata and workflow comments.
- **Authority hierarchy:** The user's request ("clean this up and get it ready to open source, also add the frontier badge and compound yml stuff to the readme") and Every Frontier's official `frontier-badge` spec (`EveryInc/frontier/.claude/skills/frontier-badge/SKILL.md` and `docs/badges.md`) govern badge markup, `compound.yaml` schema, and `AGENTS.md` wording. Repo invariants in `AGENTS.md` govern tests and checks.
- **Stop conditions:** Stop if any irreversible action would be required (rewriting git history, force-pushing, changing GitHub repository visibility) or if existing test suites fail unexpectedly.
- **Execution profile:** Single PR on the current branch (`t3/assess-open-source-readiness`).

## Product Contract

### Problem Frame

The repository is currently private and ready in most architectural respects (no working-tree secrets, public MIT dependencies), but lacks a `LICENSE`, has stray internal/prototype directories committed (`.compound-engineering/`, `bb-plugin-ambient-live/`, internal scratch docs), breaks `bin/setup` for external contributors without GitHub SSH keys, and is missing the Every Frontier badge kit and `compound.yaml` contribution contract.

### Requirements

- R1. Add an MIT `LICENSE` at the repo root (`Copyright (c) 2026 Kieran Klaassen`, matching `@kieranklaassen/live-mix` and `@kieranklaassen/swiss-grid`) and declare `"license": "MIT"` in `package.json` and `desktop/package.json`.
- R2. Add `compound.yaml` at the repo root following the Every Frontier `welcome` contract (`contract: 1`, `owner: kieranklaassen`, `late_answers_go_to: kieranklaassen`, `uses: []`), welcoming scoped work (`bugs`, `docs`, `speed`, and team-only `dependencies`) with explicit verification commands and off-limits rules.
- R3. Update `README.md` with the Every Frontier v2 badge kit (`open-source.svg` linking to `https://frontier.every.to/experiments/ambient-town` with standard UTM tags, `welcome.svg` linking to `compound.yaml`, the `## Agents welcome` table after the opening lines, and `strip.svg` as the final line), plus `## Contributing` and `## License` (including the JUCE AGPLv3 and Ableton Link GPLv2+ notice for compiled desktop binaries).
- R4. Update `AGENTS.md` with the `## Contributing from outside` section from the `frontier-badge` spec and clarify under `## Git` that external contributors open pull requests per `compound.yaml`.
- R5. Remove stray internal/prototype files from the working tree: `.compound-engineering/` (and ignore `/.compound-engineering/` in `.gitignore`), `bb-plugin-ambient-live/`, `docs/ideation/`, `docs/dogfood-reports/` (updating the single stale reference in `docs/push.md`), and `docs/residual-review-findings/`.
- R6. Make `bin/setup` work for external contributors without GitHub SSH keys by delegating JS dependency installation to `script/install-js` (which rewrites `ssh://git@github.com/` to `https://github.com/` and sets Node's heap limit), pin `@kieranklaassen/swiss-grid` in `package.json` + `package-lock.json` to its locked commit, and remove the stale "on a private repository" note in `.github/workflows/desktop-app.yml`.

### Scope Boundaries

- **In scope:** Working-tree cleanup, `LICENSE`, `compound.yaml`, `README.md`, `AGENTS.md`, `.gitignore`, `package.json` / `package-lock.json` / `desktop/package.json` / `desktop/package-lock.json`, `bin/setup`, `docs/push.md`, and `.github/workflows/desktop-app.yml`.
- **Out of scope (not performed automatically):** Rewriting git history (`git filter-repo` for early `config/master.key` / `node_modules/`), flipping GitHub repo visibility to public, deleting remote branches, modifying `desktop/agent-model.mjs` model IDs, or removing `docs/plans/` (which `AGENTS.md` documents as project knowledge).

## Planning Contract

### Key Technical Decisions

- KTD1. **MIT license with desktop binary licensing note** — Chosen to match `@kieranklaassen/live-mix` and `@kieranklaassen/swiss-grid`. `README.md` documents that compiled desktop plug-in host binaries link JUCE (AGPLv3) and Ableton Link (GPLv2+) unless built with commercial licenses or `--no-link`. Governs R1, R3.
- KTD2. **Frontier badge label `Open source` linked to `/experiments/ambient-town`** — `https://frontier.every.to/experiments/ambient-town` is live (HTTP 200) and all `v2/*.svg` assets return HTTP 200. `open-source.svg` matches the open-source release intent and is trivial to swap to `shipped.svg` if desired. Governs R3.
- KTD3. **`compound.yaml` terms modeled on `EveryInc/riffrec/compound.yaml`** — Uses Kieran's established open-source terms (`bugs`, `docs`, `speed` open to `team` 3 days / `anyone` 7 days; `dependencies` open to `team` 3 days; `not_listed: refused`; strict `off_limits` covering secrets, auth/Every OAuth, sharing permissions, deploys, desktop signing/releases, CI workflows, license, and new runtime dependencies). Governs R2, R3, R4.
- KTD4. **`bin/setup` calls `script/install-js`** — Reuses the repository's existing HTTPS-rewrite + 4 GB heap wrapper instead of duplicating git config logic. `package.json` and `package-lock.json` stay in sync for `@kieranklaassen/swiss-grid` and `"license": "MIT"` so `npm ci` passes cleanly. Governs R6.

### Assumptions

- MIT is the desired license (`Copyright (c) 2026 Kieran Klaassen`), and the 20 welcome MP3s plus vendored Lilt files are owned by Kieran and cleared for open-source distribution under it.
- Keeping `docs/plans/` and `docs/optimize/` is desired as documented project history; only scratch artifacts (`docs/ideation/`, `docs/dogfood-reports/`, `docs/residual-review-findings/`) and unreferenced directories (`.compound-engineering/`, `bb-plugin-ambient-live/`) are removed.
- Git history is left intact in this PR; any optional history scrub (`git filter-repo`) is left as a separate maintainer decision before toggling the repo public.

## Implementation Units

### U1. Add MIT license and sync package metadata

- **Covers:** R1, R6 (pinning `swiss-grid`)
- **Files:** `LICENSE`, `package.json`, `package-lock.json`, `desktop/package.json`, `desktop/package-lock.json`
- **Approach:** Create root `LICENSE` (MIT, Copyright (c) 2026 Kieran Klaassen). Add `"license": "MIT"` to `package.json`, `package-lock.json` (`packages[""]`), `desktop/package.json`, and `desktop/package-lock.json` (`packages[""]`). Pin `@kieranklaassen/swiss-grid` in `package.json` and `package-lock.json` (`packages[""].dependencies`) to `github:kieranklaassen/swiss-grid#6083e185b7782c3fda768ba89d5ec3e24a17912b`.
- **Test expectation:** `npm run check`, `npm test`, and `npm run standalone` succeed with the updated manifest and lockfile.

### U2. Add `compound.yaml`, Every Frontier badge kit, and open-source README/AGENTS updates

- **Covers:** R2, R3, R4
- **Files:** `compound.yaml`, `README.md`, `AGENTS.md`
- **Approach:** Create `compound.yaml` following `frontier-badge/SKILL.md` and `EveryInc/riffrec/compound.yaml`. Update `README.md` to add the `Open source` Frontier badge + `Agents welcome` badge directly under `# Ambient Town`, add the `## Agents welcome` table after the opening lines, note `script/install-js` in Development, add `## Contributing` and `## License` (with JUCE/Link binary notice), and place the Frontier closing strip on the final line. Update `AGENTS.md` with `## Contributing from outside` and clarify external PRs under `## Git`.
- **Test expectation:** Validate `compound.yaml` parses cleanly as valid YAML with Ruby's `YAML.safe_load`, verify all local links in `README.md` exist on disk, and verify no tests break (`npm test`, `bin/rails test`).

### U3. Remove stray internal directories and update setup/workflow traces

- **Covers:** R5, R6
- **Files:** `.gitignore`, `bin/setup`, `docs/push.md`, `.github/workflows/desktop-app.yml`, delete `.compound-engineering/`, `bb-plugin-ambient-live/`, `docs/ideation/`, `docs/dogfood-reports/`, `docs/residual-review-findings/`
- **Approach:** Delete the five stray directories, add `/.compound-engineering/` to `.gitignore`, replace the stale reference to `docs/dogfood-reports/...` in `docs/push.md` with plain prose describing the virtual-Push session findings, update `bin/setup` to run `script/install-js` instead of `npm install` (while keeping `bin/setup` Ruby style clean for RuboCop), and reword the "private repository" comment in `.github/workflows/desktop-app.yml`.
- **Test expectation:** `bin/rubocop` passes on `bin/setup`, no tracked file references the removed directories, and `desktop/test/shell-holds.test.mjs` + all unit suites pass.

## Verification Contract

- `ruby -ryaml -e 'YAML.safe_load_file("compound.yaml"); puts "OK"'` — validates `compound.yaml` syntax.
- Local markdown link check on `README.md` — verifies zero broken local links and exact Frontier badge URLs.
- `npm run check` — frontend & standalone TypeScript check.
- `npm test` — full Vitest suite (`app/frontend`, `standalone`, `bridge`).
- `bin/rails db:test:prepare test` — full Rails test suite.
- `bin/rubocop` — Ruby lint (including `bin/setup`).
- `npm run standalone` — verifies standalone static build.
- `node --test desktop/test/shell-holds.test.mjs` — verifies desktop shell invariants.

## Definition of Done

- All three implementation units (`U1`–`U3`) completed and committed on the branch.
- Zero references remain to removed internal directories (`bb-plugin-ambient-live`, `docs/ideation`, `docs/dogfood-reports`, `docs/residual-review-findings`, `.compound-engineering`).
- All verification commands in the Verification Contract exit 0.
- `ce-simplify-code`, `ce-code-review`, and PR shipping steps completed cleanly.
