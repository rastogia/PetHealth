# Pet Health

A portable, always-with-you health record for your pet — vaccinations, medications, vet visits, and allergies in one place.

## Spec-driven development

This project is built from written specs. **Read before you code:**

- **MVP spec:** [`docs/specs/pet-health-app-mvp-spec.md`](docs/specs/pet-health-app-mvp-spec.md)
- **Workflow:** [`docs/SPEC-DRIVEN.md`](docs/SPEC-DRIVEN.md)
- **Agent guide:** [`AGENTS.md`](AGENTS.md)
- **Current plan:** [`docs/superpowers/plans/2026-08-29-project-foundation.md`](docs/superpowers/plans/2026-08-29-project-foundation.md)

## Tech stack

| Layer | Choice |
|-------|--------|
| Frontend | Flutter (Dart) |
| State | Riverpod |
| Backend | Supabase (auth, Postgres, storage) — Phase 2 |
| Notifications | flutter_local_notifications — Phase 3 |
| Scan-to-fill | Google Gemini API — Phase 5 |

## Getting started

### Prerequisites

- Flutter 3.24+ ([install guide](https://docs.flutter.dev/get-started/install))
- Android Studio or VS Code with Flutter extension

### Setup

```bash
# Clone the repo
git clone https://github.com/rastogia/PetHealth.git
cd PetHealth

# Install dependencies
flutter pub get

# Copy env template (fill in when Supabase/Gemini are configured)
cp .env.example .env

# Run on Android emulator or device
flutter run
```

### Verify

```bash
flutter analyze
flutter test
```

## Project structure

```
lib/
├── app/           # App shell, routing
├── core/          # Theme, constants
├── features/      # Feature modules (home, onboarding, etc.)
└── shared/        # Shared models, widgets
docs/
├── specs/         # Product specs (source of truth)
└── superpowers/
    └── plans/     # Implementation plans
```

## Build phases

1. **Foundation** (current) — Flutter skeleton, theme, spec docs
2. **Auth** — Supabase phone OTP
3. **Pet profiles** — CRUD
4. **Records** — Vaccinations, medications, vet visits, allergies
5. **Scan-to-fill** — Gemini OCR pipeline
6. **Dashboard** — Reminders hub, home screen
7. **Polish** — Export PDF, onboarding, store assets

## License

Private — not yet licensed for distribution.
