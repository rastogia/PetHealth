-- Pet Health MVP schema for Supabase
-- Run in Supabase SQL editor or via CLI migrations

-- Pets
CREATE TABLE IF NOT EXISTS pets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  species TEXT NOT NULL,
  breed TEXT,
  dob DATE,
  sex TEXT NOT NULL DEFAULT 'unknown',
  sterilized BOOLEAN NOT NULL DEFAULT false,
  weight_current REAL,
  photo_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Vaccination records
CREATE TABLE IF NOT EXISTS vaccination_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pet_id UUID NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
  vaccine_name TEXT NOT NULL,
  date_given DATE NOT NULL,
  next_due_date DATE,
  vet_clinic_name TEXT,
  notes TEXT,
  attachment_url TEXT,
  source TEXT NOT NULL DEFAULT 'manual',
  ocr_confidence REAL
);

-- Medication records
CREATE TABLE IF NOT EXISTS medication_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pet_id UUID NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
  med_name TEXT NOT NULL,
  dosage TEXT NOT NULL,
  frequency TEXT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE,
  notes TEXT,
  reminder_time TIMESTAMPTZ,
  source TEXT NOT NULL DEFAULT 'manual',
  ocr_confidence REAL,
  last_taken_at TIMESTAMPTZ
);

-- Vet visit records
CREATE TABLE IF NOT EXISTS vet_visit_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pet_id UUID NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
  visit_date DATE NOT NULL,
  clinic_name TEXT,
  reason TEXT,
  notes TEXT,
  attachment_urls JSONB DEFAULT '[]'
);

-- Allergies & conditions
CREATE TABLE IF NOT EXISTS allergy_conditions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pet_id UUID NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  label TEXT NOT NULL,
  notes TEXT
);

-- Weight logs
CREATE TABLE IF NOT EXISTS weight_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  pet_id UUID NOT NULL REFERENCES pets(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  weight_value REAL NOT NULL,
  unit TEXT NOT NULL DEFAULT 'kg'
);

-- Row Level Security
ALTER TABLE pets ENABLE ROW LEVEL SECURITY;
ALTER TABLE vaccination_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE medication_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE vet_visit_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE allergy_conditions ENABLE ROW LEVEL SECURITY;
ALTER TABLE weight_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users own their pets" ON pets
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users access own pet vaccinations" ON vaccination_records
  FOR ALL USING (pet_id IN (SELECT id FROM pets WHERE user_id = auth.uid()));

CREATE POLICY "Users access own pet medications" ON medication_records
  FOR ALL USING (pet_id IN (SELECT id FROM pets WHERE user_id = auth.uid()));

CREATE POLICY "Users access own pet visits" ON vet_visit_records
  FOR ALL USING (pet_id IN (SELECT id FROM pets WHERE user_id = auth.uid()));

CREATE POLICY "Users access own pet allergies" ON allergy_conditions
  FOR ALL USING (pet_id IN (SELECT id FROM pets WHERE user_id = auth.uid()));

CREATE POLICY "Users access own pet weights" ON weight_logs
  FOR ALL USING (pet_id IN (SELECT id FROM pets WHERE user_id = auth.uid()));

-- Storage bucket for attachments (create via dashboard: pet-attachments)
-- Policy: authenticated users can upload/read their own files
