-- ADHD Monitoring App - Parent Dashboard Schema
-- Extends initial schema with auth-linked tables

-- Children table (linked to Supabase auth.users)
CREATE TABLE children (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parent_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  date_of_birth DATE,
  avatar_emoji TEXT DEFAULT '👦',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Link sessions to children
ALTER TABLE sessions ADD COLUMN child_id UUID REFERENCES children(id) ON DELETE CASCADE;

-- Medications table
CREATE TABLE medications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID NOT NULL REFERENCES children(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  dose_amount NUMERIC,
  dose_unit TEXT, -- 'mg', 'ml', etc.
  frequency TEXT, -- 'morning', 'twice daily', etc.
  started_at DATE NOT NULL,
  ended_at DATE,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Medication logs (daily dose taken)
CREATE TABLE medication_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  medication_id UUID NOT NULL REFERENCES medications(id) ON DELETE CASCADE,
  taken_at TIMESTAMPTZ NOT NULL,
  notes TEXT
);

-- Session tags for intervention tracking
CREATE TABLE session_tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  tag_type TEXT NOT NULL CHECK (tag_type IN ('medication', 'therapy', 'other')),
  medication_id UUID REFERENCES medications(id),
  time_since_dose_minutes INTEGER,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Baselines (per child, per task)
CREATE TABLE baselines (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID NOT NULL REFERENCES children(id) ON DELETE CASCADE,
  task_type TEXT NOT NULL,
  mean_rt_ms NUMERIC,
  rt_std_dev NUMERIC,
  accuracy NUMERIC,
  session_count INTEGER DEFAULT 0,
  condition_label TEXT, -- 'pre-medication', 'stable dose 10mg', etc.
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(child_id, task_type, condition_label)
);

-- Indexes
CREATE INDEX idx_children_parent ON children(parent_id);
CREATE INDEX idx_medications_child ON medications(child_id);
CREATE INDEX idx_sessions_child ON sessions(child_id);
CREATE INDEX idx_baselines_child ON baselines(child_id);

-- Row Level Security (RLS)
ALTER TABLE children ENABLE ROW LEVEL SECURITY;
ALTER TABLE medications ENABLE ROW LEVEL SECURITY;
ALTER TABLE medication_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE session_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE trials ENABLE ROW LEVEL SECURITY;
ALTER TABLE session_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE baselines ENABLE ROW LEVEL SECURITY;

-- RLS Policies: Parents can only see their own children's data
CREATE POLICY "Parents see own children" ON children
  FOR ALL USING (auth.uid() = parent_id);

CREATE POLICY "Parents see own children medications" ON medications
  FOR ALL USING (child_id IN (SELECT id FROM children WHERE parent_id = auth.uid()));

CREATE POLICY "Parents see own children medication logs" ON medication_logs
  FOR ALL USING (medication_id IN (
    SELECT m.id FROM medications m 
    JOIN children c ON m.child_id = c.id 
    WHERE c.parent_id = auth.uid()
  ));

CREATE POLICY "Parents see own children sessions" ON sessions
  FOR ALL USING (child_id IN (SELECT id FROM children WHERE parent_id = auth.uid()));

CREATE POLICY "Parents see own children trials" ON trials
  FOR ALL USING (session_id IN (
    SELECT s.id FROM sessions s 
    JOIN children c ON s.child_id = c.id 
    WHERE c.parent_id = auth.uid()
  ));

CREATE POLICY "Parents see own children metrics" ON session_metrics
  FOR ALL USING (session_id IN (
    SELECT s.id FROM sessions s 
    JOIN children c ON s.child_id = c.id 
    WHERE c.parent_id = auth.uid()
  ));

CREATE POLICY "Parents see own children baselines" ON baselines
  FOR ALL USING (child_id IN (SELECT id FROM children WHERE parent_id = auth.uid()));

CREATE POLICY "Parents see own children session tags" ON session_tags
  FOR ALL USING (session_id IN (
    SELECT s.id FROM sessions s 
    JOIN children c ON s.child_id = c.id 
    WHERE c.parent_id = auth.uid()
  ));
