# Spec-Driven Development Workflow

## Overview

All features are designed and built from written specs. Code follows specs; specs do not follow code.

## Documents

| Document | Purpose |
|----------|---------|
| `docs/specs/pet-health-app-mvp-spec.md` | Product requirements, data model, screens, tech stack |
| `docs/superpowers/plans/*.md` | Implementation plans — task-by-task build instructions |
| `AGENTS.md` | Quick reference for AI agents and contributors |

## Workflow

```
MVP Spec → Implementation Plan → Code → Tests → Commit
```

### 1. Read the spec

Before starting work, read the relevant section of the MVP spec. The spec defines:
- What to build (features, screens)
- What NOT to build (explicit out-of-scope items)
- Data model and relationships
- Tech stack choices

### 2. Write or follow a plan

For each phase, create a plan in `docs/superpowers/plans/YYYY-MM-DD-<feature>.md` with:
- Goal and architecture summary
- Global constraints from the spec
- Bite-sized tasks with exact file paths, code snippets, and test commands

### 3. Implement task-by-task

Each task should:
- Produce a independently testable deliverable
- Include tests where applicable
- End with a focused commit

### 4. Verify

```bash
flutter analyze
flutter test
```

## Current phase

**Phase 1: Project foundation** — see `docs/superpowers/plans/2026-08-29-project-foundation.md`
