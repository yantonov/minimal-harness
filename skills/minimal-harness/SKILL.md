---
name: minimal-harness
description: Use when a project lacks `AGENTS.md` or `make check`, or when asked to bootstrap an agent harness.
---

# Minimal Harness

Creates the two files every agent harness starts from, for a project with a working codebase.

- **`AGENTS.md`**: the router agents read first. A router names where to look; deep detail lives in `docs/*.md` behind pointers.
- **`Makefile`**: `make check` runs lint + types + tests (+ e2e) and returns one green/red verdict.

Done when the cold start test (Step 4) passes.

---

## Step 1: Gather project information

Discover each item from the repo (manifests, configs, imports, existing scripts); ask the user only for what the repo does not show. Record only components and tools that the repository actually uses. Omit absent or undetected components; do not add `TODO` entries for things such as a database or cache that the project does not have.

- Language and version, framework, database, cache/queue
- Package manager, test framework, type checker, linter
- Exact dev server command
- E2E command, if any
- Hard constraints: auth requirements, SQL rules, security rules, forbidden operations (the user is the only source)

If an important fact cannot be determined from the repo, ask the user when it is needed. Do not put unresolved `TODO` placeholders in `AGENTS.md`.

---

## Step 2: Create `AGENTS.md`

Write it in the repository root, ≤150 lines. It is a router: when it outgrows the limit, move detail to `docs/*.md` and point to it.

- Put critical rules at the top or bottom (recall is weakest mid-file).
- Give every rule its reason, so a later reader can tell when it expires.
- Leave style to the linter: say "run `make lint`" instead of listing style rules.

### Template

```markdown
# AGENTS.md

## Project
<One or two sentences: what this is and why it exists.>
Stack: <detected language + version and framework, followed by any detected database, cache, or queue components>.

## Commands
- Setup: `<package manager install command>`
- Dev server: `<dev server command>`
- Tests: `<test command>`
- Types: `<type check command>`
- Lint: `<lint command>`
<if E2E exists:>- E2E: `<e2e command>`</if>
- **Full verification: `make check`**

## Validation
- **Full verification: `make check`** runs the project's lint, type, and test commands, plus E2E when present.
- Run the specific verification relevant to a change, such as a focused test or build command.
- List only validation commands that are available in the repository. If a command needed for `make check` cannot be determined, ask the user instead of putting a `TODO` in `AGENTS.md`.

## Hard constraints (MUST / MUST NOT)
<Only the project's real constraints, each with its reason. Examples:>
1. MUST: all endpoints use <auth mechanism>.
2. MUST: all SQL is parameterized (injection).
3. MUST NOT: change `migrations/` or `infra/` without explicit human approval.
4. MUST NOT: commit secrets; all values come from environment variables.

## Details (read when needed)
- `docs/api-patterns.md`: before adding any endpoint
- `docs/db-rules.md`: before changing models or migrations
- `docs/testing.md`: when writing tests
- `docs/security.md`: when working with auth, payments, or personal data
```

Keep only `Details` entries whose file exists or that you create now. Omit unavailable optional commands and absent stack components. If a command required for `make check` cannot be determined from the repo, ask the user; do not leave a `TODO` in `AGENTS.md`.

Done when the template contains the facts detected in the repo, any required missing information has been resolved with the user, and every file it names exists.

---

## Step 3: Create `Makefile`

Write it in the repository root. Every target runs the real command; a target that only echoes is a lie.

### Grouping targets

Split targets into two tiers:

- **Public** — the targets a casual user or contributor needs day-to-day.
  Minimum: `check`. Typically also: `dev`, `build`, `test`, `run`, `install`.
- **Internal** — individual steps that a public target already calls (`lint`, `types`, `e2e`),
  plus maintenance tools (`outdated`, `setup`). They exist and are callable,
  but are hidden from the default help.

`make help` shows only public targets, plus a pointer: `Run 'make help-all' for the full list.`
`make help-all` shows both groups, clearly separated.

Use plain `@echo` lines for `help` and `help-all`. Do not use `grep`+`##` (self-documenting comments): it requires every target to carry a `##` comment, is fragile, and produces inconsistent output formatting.

This keeps `make` friendly for first-time users while preserving full discoverability.

### Template

```makefile
.PHONY: help help-all setup dev test types lint check
<if E2E exists:.PHONY: e2e</if>

.DEFAULT_GOAL := help

help:
<TAB>@echo "Usage: make [target]"
<TAB>@echo ""
<TAB>@echo "  check   - run lint + types + test<if E2E exists:> + e2e</if>"
<TAB>@echo "  dev     - start dev server"
<TAB>@echo "  test    - run tests"
<TAB>@echo ""
<TAB>@echo "Run 'make help-all' for the full list, including internal targets."

help-all:
<TAB>@echo "Public targets:"
<TAB>@echo "  check   - run lint + types + test<if E2E exists:> + e2e</if>"
<TAB>@echo "  dev     - start dev server"
<TAB>@echo "  test    - run tests"
<TAB>@echo ""
<TAB>@echo "Internal targets (typically called via check):"
<TAB>@echo "  lint    - run linter"
<TAB>@echo "  types   - run type checker"<if E2E exists:>
<TAB>@echo "  e2e     - run end-to-end tests"</if>
<TAB>@echo "  setup   - <package manager> install"

setup:
<TAB><package manager install command>

dev:
<TAB><dev server command>

test:
<TAB><test command>

types:
<TAB><type check command>

lint:
<TAB><lint command>
<if E2E exists:>
e2e:
<TAB><e2e test command>
</if>
check: lint types test <if E2E exists:e2e</if>
<TAB>@echo "ALL CHECKS PASSED"
```

For every target whose command is unknown, emit a `TODO` comment and `exit 1` so `make check` stays red until filled. Example: `<TAB># TODO: fill in test command` plus `<TAB>@exit 1`.

Done when `make check` has run, and every red result is either fixed or traced to a `TODO`.

---

## Step 4: Cold start test

Reread only the two files and answer from them:

1. What is this system and why does it exist? (`Project`)
2. How do I run it? (`Commands`)
3. What validation commands are available? (`Commands`)
4. What rules must never be broken? (`Hard constraints`)
5. How do I validate a specific change? (`Validation`)

Each unanswered question is a gap the agent will fill by guessing, and writing the answer once costs less. Done when all five are answered; report remaining `TODO`s to the user.
