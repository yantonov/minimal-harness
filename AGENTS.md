# AGENTS.md

## Project
This repository contains reusable agent skills.

## Commands
- Setup: not applicable; this repository has no package manifest or install step.
- Dev server: not applicable; this repository has no application runtime.
- **Full verification: `make check`**

## Validation
- **Full verification: `make check`** is the repository's available verification entry point. There are no test, type check, or lint commands in this checkout.
- For a content change, review the changed Markdown and confirm referenced paths exist.

## Hard constraints (MUST / MUST NOT)
- MUST add `agents/openai.yaml` to every skill, with `interface.display_name` and `interface.short_description`, so Codex can show skill metadata.
- MUST keep skill guidance grounded in commands and files that exist in the repository, so agents do not guess at unavailable tooling.

## Details (read when needed)
- `src/minimal-harness/SKILL.md`: when applying the minimal harness to a project.
- `src/export-findings/SKILL.md`: when exporting code findings as a Markdown report.
