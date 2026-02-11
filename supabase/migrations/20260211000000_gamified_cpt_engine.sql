-- Gamified CPT Engine - Enhanced schema
-- Adds practice trials, distraction tracking, time bins, and enhanced metrics

-- Add new columns to trials table
ALTER TABLE trials 
ADD COLUMN IF NOT EXISTS is_practice BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS distractor_active_flag BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS time_bin INTEGER;

-- Add enhanced metrics columns to session_metrics table
ALTER TABLE session_metrics
ADD COLUMN IF NOT EXISTS vigilance_slope NUMERIC,
ADD COLUMN IF NOT EXISTS distractor_delta NUMERIC,
ADD COLUMN IF NOT EXISTS conflict_cost NUMERIC,
ADD COLUMN IF NOT EXISTS phase1_commission_errors INTEGER,
ADD COLUMN IF NOT EXISTS phase2_commission_errors INTEGER,
ADD COLUMN IF NOT EXISTS phase1_mean_rt_ms NUMERIC,
ADD COLUMN IF NOT EXISTS phase2_mean_rt_ms NUMERIC;

-- Add index for practice trials filtering
CREATE INDEX IF NOT EXISTS idx_trials_practice ON trials(session_id, is_practice);

-- Add index for distractor analysis
CREATE INDEX IF NOT EXISTS idx_trials_distractor ON trials(session_id, distractor_active_flag);
