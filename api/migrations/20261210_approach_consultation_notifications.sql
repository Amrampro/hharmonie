-- Ajouts uniquement : les données existantes sont conservées.
ALTER TABLE parameters
  ADD COLUMN approach_title TEXT DEFAULT NULL,
  ADD COLUMN approach_intro TEXT DEFAULT NULL,
  ADD COLUMN approach_description TEXT DEFAULT NULL,
  ADD COLUMN approach_phyto_title TEXT DEFAULT NULL,
  ADD COLUMN approach_phyto_text TEXT DEFAULT NULL,
  ADD COLUMN approach_gemmo_title TEXT DEFAULT NULL,
  ADD COLUMN approach_gemmo_text TEXT DEFAULT NULL,
  ADD COLUMN approach_nutri_title TEXT DEFAULT NULL,
  ADD COLUMN approach_nutri_text TEXT DEFAULT NULL,
  ADD COLUMN approach_note TEXT DEFAULT NULL;

ALTER TABLE appointments
  ADD COLUMN admin_notification_sent_at DATETIME DEFAULT NULL,
  ADD COLUMN admin_notification_started_at DATETIME DEFAULT NULL;
