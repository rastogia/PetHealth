# Project Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Establish a Flutter + Riverpod app skeleton with spec-driven docs, warm design tokens, and placeholder navigation — ready for Supabase auth integration in Phase 2.

**Architecture:** Feature-first folder layout under `lib/features/`. App shell (`lib/app/`) owns theme and routing. Riverpod `ProviderScope` wraps the app at the root. No backend wiring yet; env placeholders prepared.

**Tech Stack:** Flutter 3.24+, Dart 3.5+, flutter_riverpod, google_fonts

## Global Constraints

- Package name: `pet_health`, org: `com.pethealth`
- State management: Riverpod (per MVP spec §5)
- Design: warm terracotta/clay + forest green palette (per MVP spec §9)
- Scan-to-fill must never auto-save without user confirmation (per MVP spec §2)
- v1 is entirely free — no paywall (per MVP spec §6)
- Phone OTP auth via Supabase (Phase 2 — not this plan)

---

### Task 1: Dependencies and environment template

**Files:**
- Modify: `pubspec.yaml`
- Create: `.env.example`
- Modify: `.gitignore`

**Interfaces:**
- Produces: dependency versions locked in `pubspec.yaml`
- Produces: `.env.example` with `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GEMINI_API_KEY` placeholders

- [x] **Step 1:** Add `flutter_riverpod`, `google_fonts` to `pubspec.yaml`
- [x] **Step 2:** Create `.env.example` with documented keys
- [x] **Step 3:** Add `.env` to `.gitignore`
- [x] **Step 4:** Run `flutter pub get`

---

### Task 2: App theme and design tokens

**Files:**
- Create: `lib/core/theme/app_colors.dart`
- Create: `lib/core/theme/app_theme.dart`
- Create: `lib/core/constants/app_strings.dart`

**Interfaces:**
- Produces: `AppColors` — static color constants
- Produces: `AppTheme.light` — `ThemeData` with Google Fonts (Fraunces headings, Source Sans 3 body)

- [x] **Step 1:** Define warm palette in `app_colors.dart`
- [x] **Step 2:** Build `ThemeData` in `app_theme.dart`
- [x] **Step 3:** Add app name and tagline strings in `app_strings.dart`

---

### Task 3: App shell and placeholder home screen

**Files:**
- Create: `lib/app/app.dart`
- Create: `lib/features/home/home_screen.dart`
- Modify: `lib/main.dart`
- Modify: `test/widget_test.dart`

**Interfaces:**
- Produces: `PetHealthApp` widget — root `MaterialApp` with theme
- Produces: `HomeScreen` — empty-state placeholder per MVP spec

- [x] **Step 1:** Create `PetHealthApp` with `ProviderScope`
- [x] **Step 2:** Create `HomeScreen` with "Add your first pet" empty state
- [x] **Step 3:** Wire `main.dart` to `PetHealthApp`
- [x] **Step 4:** Update widget test to verify app title renders

---

### Task 4: Data model stubs

**Files:**
- Create: `lib/shared/models/pet.dart`
- Create: `lib/shared/models/vaccination_record.dart`
- Create: `lib/shared/models/medication_record.dart`

**Interfaces:**
- Produces: `Pet`, `VaccinationRecord`, `MedicationRecord` classes matching MVP spec §3

- [x] **Step 1:** Define `Pet` model with all spec fields
- [x] **Step 2:** Define `VaccinationRecord` with `source` enum (manual/scanned)
- [x] **Step 3:** Define `MedicationRecord` with nullable `endDate`

---

### Task 5: Verify and commit foundation

- [x] **Step 1:** Run `flutter analyze` — expect no issues
- [x] **Step 2:** Run `flutter test` — expect pass
- [x] **Step 3:** Commit as "Initial project foundation with spec-driven structure"

---

## Next plan (Phase 2)

`2026-08-29-supabase-auth.md` — Supabase project setup, phone OTP auth flow, session persistence.
