# Pet Health

A portable, always-with-you health record for your pet — vaccinations, medications, vet visits, and allergies in one place.

## Spec-driven development

- **MVP spec:** [`docs/specs/pet-health-app-mvp-spec.md`](docs/specs/pet-health-app-mvp-spec.md)
- **Workflow:** [`docs/SPEC-DRIVEN.md`](docs/SPEC-DRIVEN.md)
- **Full MVP plan:** [`docs/superpowers/plans/2026-08-29-full-mvp.md`](docs/superpowers/plans/2026-08-29-full-mvp.md)

## Features (MVP complete)

- Pet profiles with photo, species, breed, DOB, weight
- Vaccination tracker with due-date reminders
- Medication tracker with "mark as taken" and daily reminders
- Vet visit log with photo attachments
- Allergies & conditions tagged list
- Reminders hub across all pets
- Weight tracker with chart
- Scan-to-fill via Gemini API (review before save)
- PDF export & share
- Local SQLite storage + optional Supabase cloud sync
- Phone OTP auth when Supabase is configured; local mode otherwise

## Tech stack

| Layer | Choice |
|-------|--------|
| Frontend | Flutter (Dart) |
| State | Riverpod + go_router |
| Local DB | SQLite (sqflite) |
| Cloud | Supabase (auth, Postgres, storage) |
| Notifications | flutter_local_notifications |
| Scan-to-fill | Google Gemini API |
| PDF export | pdf + printing |

## Getting started

```bash
git clone https://github.com/rastogia/PetHealth.git
cd PetHealth
flutter pub get
cp .env.example .env   # optional: add Supabase + Gemini keys
flutter run
```

### Environment variables (.env)

| Key | Purpose |
|-----|---------|
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_ANON_KEY` | Supabase anon key |
| `GEMINI_API_KEY` | Google Gemini API for scan-to-fill |

Without `.env`, the app runs in **local-only mode** — all data stored on device.

### Supabase setup

1. Create a Supabase project
2. Run `supabase/migrations/001_initial_schema.sql` in the SQL editor
3. Enable phone auth in Supabase dashboard
4. Create a `pet-attachments` storage bucket
5. Add keys to `.env`

### Verify

```bash
flutter analyze
flutter test
```

## Project structure

```
lib/
├── app/              # App shell, routing
├── core/             # Config, database, services, theme
├── data/             # Repositories, providers
├── features/         # Feature screens
└── shared/           # Models, widgets
supabase/migrations/  # Postgres schema
docs/specs/           # Product specs
```

## License

Private — not yet licensed for distribution.
