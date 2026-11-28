-- Add IP tracking columns to page_views
ALTER TABLE page_views ADD COLUMN IF NOT EXISTS ip TEXT;
ALTER TABLE page_views ADD COLUMN IF NOT EXISTS user_agent TEXT;

-- Original tables
CREATE TABLE subscriptions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email TEXT NOT NULL,
  artist TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Email sending log
CREATE TABLE sent_emails (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email TEXT NOT NULL,
  artist TEXT NOT NULL,
  concert_artist TEXT,
  concert_date TEXT,
  venue_name TEXT,
  type TEXT NOT NULL DEFAULT 'subscription',
  sent_at TIMESTAMPTZ DEFAULT now()
);

-- 2026 总结（recap）埋点：PV / UV / 导出次数
CREATE TABLE IF NOT EXISTS recap_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event TEXT NOT NULL,          -- 'view' | 'export'
  visitor_id TEXT,
  ip TEXT,
  user_agent TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);
ALTER TABLE recap_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "anon_select_recap_events" ON recap_events FOR SELECT TO anon USING (true);
CREATE POLICY "anon_insert_recap_events" ON recap_events FOR INSERT TO anon WITH CHECK (true);
