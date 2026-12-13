-- IKNOWRISK advisor microsites and portal
-- Apply to the Cloudflare D1 database before enabling advisor routes.
-- Never store plaintext passwords, raw session tokens, or unverified credentials.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS advisors (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  password_hash TEXT,
  auth_status TEXT NOT NULL DEFAULT 'invited'
    CHECK (auth_status IN ('invited', 'active', 'locked')),
  approval_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (approval_status IN ('pending', 'active', 'suspended', 'rejected')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  last_login_at TEXT
);

CREATE TABLE IF NOT EXISTS advisor_profiles (
  advisor_id TEXT PRIMARY KEY REFERENCES advisors(id) ON DELETE CASCADE,
  slug TEXT NOT NULL UNIQUE COLLATE NOCASE,
  display_name TEXT NOT NULL,
  city TEXT NOT NULL DEFAULT '',
  languages_json TEXT NOT NULL DEFAULT '[]',
  bio TEXT NOT NULL DEFAULT '',
  phone TEXT NOT NULL DEFAULT '',
  whatsapp TEXT NOT NULL DEFAULT '',
  photo_key TEXT,
  availability_status TEXT NOT NULL DEFAULT 'available'
    CHECK (availability_status IN ('available', 'unavailable')),
  profile_updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (length(slug) BETWEEN 3 AND 40),
  CHECK (slug NOT GLOB '*[^a-z0-9-]*'),
  CHECK (substr(slug, 1, 1) GLOB '[a-z0-9]'),
  CHECK (substr(slug, -1, 1) GLOB '[a-z0-9]')
);

CREATE TABLE IF NOT EXISTS advisor_credentials (
  id TEXT PRIMARY KEY,
  advisor_id TEXT NOT NULL REFERENCES advisors(id) ON DELETE CASCADE,
  credential_type TEXT NOT NULL,
  credential_reference TEXT,
  insurer_association TEXT,
  verification_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (verification_status IN ('pending', 'verified', 'rejected')),
  verified_by TEXT,
  verified_at TEXT,
  admin_notes TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS advisor_leads (
  id TEXT PRIMARY KEY,
  advisor_id TEXT NOT NULL REFERENCES advisors(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  mobile TEXT NOT NULL,
  email TEXT,
  city TEXT NOT NULL,
  interest TEXT NOT NULL,
  preferred_callback TEXT NOT NULL,
  consent INTEGER NOT NULL DEFAULT 0 CHECK (consent IN (0, 1)),
  lead_status TEXT NOT NULL DEFAULT 'new'
    CHECK (lead_status IN ('new', 'contacted', 'in_progress', 'closed')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS advisor_sessions (
  id TEXT PRIMARY KEY,
  advisor_id TEXT NOT NULL REFERENCES advisors(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  last_seen_at TEXT
);

CREATE TABLE IF NOT EXISTS admin_users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  password_hash TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_advisors_approval_status
  ON advisors(approval_status);
CREATE INDEX IF NOT EXISTS idx_credentials_advisor
  ON advisor_credentials(advisor_id);
CREATE INDEX IF NOT EXISTS idx_credentials_verification
  ON advisor_credentials(verification_status);
CREATE INDEX IF NOT EXISTS idx_leads_advisor_created
  ON advisor_leads(advisor_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_leads_status
  ON advisor_leads(advisor_id, lead_status);
CREATE INDEX IF NOT EXISTS idx_sessions_advisor_expiry
  ON advisor_sessions(advisor_id, expires_at);
