-- Mandatory date-of-birth step for client signup.
-- Nullable: existing clients keep working with no value.
ALTER TABLE clients ADD COLUMN date_of_birth date;