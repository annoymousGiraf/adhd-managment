-- ADHD Monitoring App - Initial Schema
-- Based on technical-spec.md

-- Sessions table
CREATE TABLE sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mode TEXT NOT NULL CHECK (mode IN ('home', 'clinic')),
  started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ,
  device_info JSONB,
  intervention_tags JSONB,
  status TEXT DEFAULT 'in_progress' CHECK (status IN ('in_progress', 'completed', 'abandoned'))
);

-- Trials table (stores individual trial data)
CREATE TABLE trials (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sessions(id) ON DELETE CASCADE,
  task_type TEXT NOT NULL,
  trial_index INTEGER NOT NULL,
  stimulus_type TEXT,
  expected_response TEXT,
  actual_response TEXT,
  reaction_time_ms INTEGER,
  is_correct BOOLEAN,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Session metrics table (computed after task completion)
CREATE TABLE session_metrics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sessions(id) ON DELETE CASCADE,
  task_type TEXT NOT NULL,
  mean_rt_ms NUMERIC,
  rt_std_dev NUMERIC,
  cv NUMERIC,
  commission_errors INTEGER,
  omission_errors INTEGER,
  total_trials INTEGER,
  accuracy NUMERIC,
  computed_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_trials_session ON trials(session_id);
CREATE INDEX idx_metrics_session ON session_metrics(session_id);
CREATE INDEX idx_sessions_status ON sessions(status);
