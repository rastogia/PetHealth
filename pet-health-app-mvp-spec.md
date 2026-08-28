# Pet Health Record App — MVP Spec

## 1. Positioning

**One-liner:** A portable, always-with-you health record for your pet — vaccinations, medications, vet visits, and allergies in one place, so every vet visit doesn't start from zero.

**Not this (v1):** Not a diagnostic tool. Not a vet-booking marketplace. Not a social network for pets. Records-first, zero medical liability exposure.

**Target user:** Pet owners (dogs/cats primarily) who juggle vaccination schedules, recurring meds, and multiple vet visits, and currently track this in their memory, a notes app, or paper booklets.

---

## 2. MVP Feature List (v1 — Records Core)

Priority order — build top to bottom.

### Must-have (launch blockers)
1. **Pet profiles** — name, species, breed, DOB/age, photo, weight, sex, sterilization status
2. **Vaccination tracker** — log vaccine name, date given, next due date; push notification reminder before due date
3. **Medication tracker** — active/past meds, dosage, frequency, start/end date; daily reminder notifications
4. **Vet visit log** — date, vet/clinic name, reason for visit, notes, optional photo of prescription/report
5. **Allergy & condition list** — simple tagged list (e.g. "allergic to chicken," "hip dysplasia")
6. **Reminders/notifications hub** — single view of all upcoming due items (vaccine, med refill, next checkup)
7. **Local + cloud backup** — data survives phone loss/reinstall (this is the #1 reason users trust a records app)
8. **Scan-to-fill (OCR + auto-parse)** — the core differentiator. User photographs or uploads a vaccination card, prescription, or lab report (image or PDF); app extracts text and pre-fills the record form (vaccine name, date, next due, clinic, medication + dosage, etc). User reviews/edits before saving — never auto-saves without confirmation, since OCR/parsing can make mistakes. Works from camera, gallery, or PDF file picker.

### Should-have (launch-adjacent, can slip to v1.1)
8. **Multi-pet household view** — switch between pets easily if user has 2+
9. **Document/photo attachments** — attach vet-issued PDFs, lab reports, prescription photos to any record
10. **Export/share record** — generate a PDF summary to show a new vet or during travel/boarding
11. **Weight tracking over time** — simple chart, useful for chronic condition monitoring

### Explicitly OUT of v1 scope
- AI symptom checker / triage (phase 2, after legal review + ToS)
- Vet booking / telemedicine
- Social features, community, forums
- Multi-user/family sharing (single account owner for v1)

---

## 3. Data Model (entities)

```
User
 └── id, email/phone, created_at, subscription_tier

Pet
 └── id, user_id (FK), name, species, breed, dob, sex,
     sterilized (bool), weight_current, photo_url, created_at

VaccinationRecord
 └── id, pet_id (FK), vaccine_name, date_given,
     next_due_date, vet_clinic_name, notes, attachment_url,
     source (manual/scanned), ocr_confidence (nullable)

MedicationRecord
 └── id, pet_id (FK), med_name, dosage, frequency,
     start_date, end_date (nullable = ongoing), notes, reminder_time,
     source (manual/scanned), ocr_confidence (nullable)

VetVisitRecord
 └── id, pet_id (FK), visit_date, clinic_name, reason,
     notes, attachment_urls[]

AllergyCondition
 └── id, pet_id (FK), type (allergy/condition), label, notes

WeightLog
 └── id, pet_id (FK), date, weight_value, unit

Reminder (derived/computed, not always its own table)
 └── source_type (vaccine/med/visit), source_id, due_date, status
```

**Notes:**
- Every record type carries `pet_id` — this is the backbone of the whole app.
- `attachment_url` fields point to cloud storage (e.g. Supabase Storage / S3), not stored as blobs in the DB.
- Reminders can be computed on-the-fly from due dates rather than a separate persisted table — simpler for v1.

---

## 4. Screen List

| Screen | Purpose |
|---|---|
| Onboarding / Add first pet | Name, species, breed, DOB, photo — minimal friction |
| Home / Pet switcher | Card per pet, upcoming reminders badge |
| Pet Profile | Overview: photo, basic info, quick links to records |
| Vaccinations | List + add/edit vaccine record |
| Medications | Active meds list + add/edit, "mark as taken" |
| Vet Visits | Timeline of visits + add/edit |
| Allergies & Conditions | Simple tagged list, add/edit |
| Weight Tracker | Chart + log entry |
| Reminders / Notifications hub | All upcoming due items across all pets |
| Export/Share | Generate PDF summary, share via WhatsApp/email |
| Scan & Review | Camera/gallery/PDF picker → OCR extraction → editable pre-filled form before saving |
| Settings | Notification preferences, backup status |

That's ~11 screens for v1 — still lean and buildable.

---

## 5. Suggested Tech Stack (Flutter, AI-coding-friendly)

- **Frontend:** Flutter (Dart) — single codebase for iOS + Android, mature ecosystem, well-documented for AI coding tools (Claude Code handles Flutter well)
- **State management:** Riverpod (or Provider if you want something simpler) — keeps AI-generated code more predictable/testable than scattered setState calls
- **Backend/DB:** Supabase (Postgres + Auth + Storage) via the `supabase_flutter` package — same rationale as before: avoids building custom backend infra, generous free tier
- **Auth:** Supabase Auth with phone OTP (matters for India market)
- **Notifications:** `flutter_local_notifications` for scheduled reminders (vaccine/med due dates)
- **PDF export:** `printing` + `pdf` Flutter packages to generate shareable record summaries

### Scan-to-fill (OCR) pipeline — the new core feature

**Simplified approach using a free multimodal AI API:** rather than a two-stage on-device-OCR-then-LLM pipeline, send the photo/PDF directly to a multimodal model and ask it to return structured JSON in one call. This is simpler to build and debug.

**Free AI providers worth using (no cost at MVP scale):**
- **Google Gemini API (Gemini Flash)** — primary choice. Multimodal (reads images/PDFs directly), free tier gives roughly 1,500 requests/day, more than enough for an early-stage app. Send the document, ask for `{vaccine_name, date_given, next_due_date, clinic_name}` as JSON.
- **Groq** — backup/fallback. Very fast, free tier around 14,400 requests/day, OpenAI-compatible API (easy to swap in). Best for structuring text you've already OCR'd elsewhere, since it isn't natively multimodal for images the way Gemini is.
- **OpenRouter** — optional third layer. One API key routes across several free models (Llama, Qwen, DeepSeek) — useful if you want a fallback when Gemini's daily quota is hit.

**Two things to keep in mind with free tiers:**
- Free-tier usage is generally used to help train the provider's models — fine for pet vaccination data, but worth knowing, and a reason to revisit if you ever add anything more sensitive
- No SLA on free tiers — call volume spikes can hit rate limits, so still worth the soft per-user scan cap mentioned above, and worth having Groq as a coded fallback path even if you don't need it on day one

**Fallback for offline/on-device (optional, not required for MVP):** `google_mlkit_text_recognition` can still be used for pure image text extraction with zero API cost if you want an offline path later — but for v1, calling Gemini directly is the faster route to a working feature.

Always show a review/edit screen before saving — this is both a UX safety net (AI extraction errors) and reduces your liability (user confirms the data, app doesn't silently trust the AI output).

This stack keeps you in a small, well-documented ecosystem — important since you're building primarily with AI assistance rather than deep manual debugging.

---

## 6. Monetization — Free for now, revenue deferred

**v1 decision: the app is entirely free — no paywall, unlimited pets, all features open.** This trades near-term revenue for faster adoption and trust-building, which makes sense for a records app (people won't hand over their pet's health history to something that feels like it's optimizing for upsells).

**Cost control matters even in a free app** — the OCR-structuring LLM calls (§5) are the one feature with real marginal cost per user. The soft scan cap mentioned above is what keeps "free" sustainable while you're pre-revenue.

**Revenue paths to revisit once you have real usage data (don't build these yet):**
- Vet clinic / pet brand partnerships (directory placement, sponsored content) — no user-facing paywall needed
- Optional premium tier later: higher/no scan caps, family sharing, advanced exports — only once free-tier usage proves the core loop works
- Pet insurance referral (nascent but growing in India)
- One-time "support the app" tip jar — low-friction, doesn't gate features

Revisit this section after you have ~500-1000 active users and can see actual usage patterns — guessing at pricing now would be premature.

---

## 7. Phase 2 Roadmap (post-MVP, after traction)

1. **AI symptom triage** (urgency-only, "see a vet soon vs. can wait") — requires proper ToS/disclaimer, no diagnosis language
2. **Vet/clinic directory** — location-based, no booking, just discovery
3. **Family sharing** — multiple users per household
4. **Breed-specific health tips** — content/engagement layer
5. **Insurance integration** — pet insurance is nascent in India but growing

---

## 8. Legal/Disclaimer Checklist (before any public launch)

- [ ] Terms of Service drafted (even a template reviewed by a lawyer once)
- [ ] Privacy policy (required for app store listing regardless)
- [ ] If/when symptom checker ships: explicit "not a diagnosis, not a substitute for veterinary care" language, no vet-client relationship implied
- [ ] Data storage compliance basics (especially if scaling — India's DPDP Act relevance for user data)
- a short in-app line and a slightly longer privacy-policy-style paragraph.

Short version (for a scan screen or settings toggle):

Scanned documents are processed by a third-party AI service to extract details automatically. This helps us pre-fill records without you typing them out.

Slightly longer version (for a privacy policy or "how scanning works" info screen):

When you scan a document, we send it to a third-party AI service to read and organize the details for you. We use their free tier to keep the app free for you, which means the provider may use this data to improve their models, the same way many free apps and tools work. If you'd rather not have a document processed this way, you can always enter details manually instead.

Even shorter, plain-language version (good for a tooltip or FAQ):

Scans are read by an AI service to save you typing. Because it's a free service, that provider may use scanned data to improve their systems — you can skip scanning and enter details by hand any time.
---

## 9. Design Direction

The category (pet health records) tends to default to either "boring medical form" or "twee cartoon pet app" — both are worth avoiding. The differentiation opportunity is a UI that feels **calm, modern, and a little delightful**, without undermining the "trustworthy record-keeper" feel.

Concrete direction:
- **Warm, distinctive color palette** — not generic vet-clinic blue/white, not saccharine pastel-cartoon either. Think a grounded, confident palette (e.g. warm terracotta/clay tones, deep forest green, or a soft charcoal + one bold accent) that feels premium rather than clinical
- **Real typography choices** — pick a distinctive type pairing (not default system font) for headings, keep body text highly legible. This alone makes an app feel considered rather than templated
- **Micro-delight, not gimmick** — a satisfying animation when a vaccine is marked done, a friendly empty-state illustration for "no pets yet," subtle transitions between screens. Small, tasteful moments, not mascot-heavy or juvenile
- **Generous whitespace and clear hierarchy** — this is what separates "modern app" from "form with fields," especially important since the core screens are inherently data-entry-heavy
- **Photo-forward where it fits** — pet photos as the visual anchor on cards/profiles does a lot of work to make the app feel warm rather than sterile, without adding extra design effort

When we get to actually building screens, I'd use the frontend-design guidance to nail this rather than defaulting to generic Material/Cupertino styling — that default look is exactly the "boring" trap for this category.

---

## 10. Suggested Build Order (for AI-assisted solo dev)

1. Set up Flutter + Supabase project skeleton, auth flow (phone OTP)
2. Pet profile CRUD (create/list/edit pet)
3. Vaccination + Medication CRUD with manual entry + reminder scheduling — get the core data model solid before adding OCR on top
4. Vet visit log + attachments (photo/PDF upload to Supabase Storage)
5. **Scan-to-fill:** on-device OCR (ML Kit) → Supabase Edge Function → LLM structuring → review/edit screen → save. Build this after manual entry works, since it feeds the same forms
6. Home dashboard with reminders hub
7. Weight tracker + export/PDF
8. Polish, onboarding flow, app store assets
9. TestFlight/Play internal testing with 10-20 real pet owners before public launch — pay close attention to OCR accuracy on real-world messy documents (handwritten prescriptions, faded stamps) during this phase
