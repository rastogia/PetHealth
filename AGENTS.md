# Pet Health — Agent Guide

This project uses **spec-driven development**. Read specs before writing code.

## Spec hierarchy

1. **MVP spec (source of truth):** [`docs/specs/pet-health-app-mvp-spec.md`](docs/specs/pet-health-app-mvp-spec.md)
2. **Implementation plans:** [`docs/superpowers/plans/`](docs/superpowers/plans/) — bite-sized, task-level plans derived from the MVP spec
3. **Workflow:** [`docs/SPEC-DRIVEN.md`](docs/SPEC-DRIVEN.md)

## Build order (from MVP spec §10)

1. Flutter + Supabase skeleton, phone OTP auth
2. Pet profile CRUD
3. Vaccination + medication CRUD + reminders
4. Vet visit log + attachments
5. Scan-to-fill (Gemini OCR pipeline)
6. Home dashboard + reminders hub
7. Weight tracker + PDF export
8. Polish, onboarding, store assets

## Tech stack

- **Flutter** (Dart) — Android + iOS
- **Riverpod** — state management
- **Supabase** — auth, Postgres, storage
- **flutter_local_notifications** — reminders
- **Gemini API** — scan-to-fill (multimodal OCR)

## Conventions

- Feature code lives under `lib/features/<feature>/`
- Shared models under `lib/shared/models/`
- App shell, theme, routing under `lib/app/`
- Never auto-save scanned data — always show review/edit screen
- Secrets in `.env` (never committed); use `.env.example` as template

## Before implementing a feature

1. Read the relevant MVP spec section
2. Check for an existing plan in `docs/superpowers/plans/`
3. If no plan exists, write one before coding
4. Run `flutter analyze` and `flutter test` before committing
