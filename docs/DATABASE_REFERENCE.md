# ADHD Management App – Database Reference

Reference for the project schema and types. Use this for queries, RLS, and app development.

**Source:** `supabase/migrations/` + `app/src/types/index.ts` + `app/src/lib/supabase.ts`

---

## Schema Overview

```
auth.users (Supabase)
    └── children (parent_id → auth.users)
            ├── medications
            │       └── medication_logs
            ├── baselines (per child, per task_type)
            └── sessions (child_id → children)
                    ├── trials
                    ├── session_metrics
                    └── session_tags (→ medications optional)
```

---

## Tables (public schema)

### `sessions`
| Column            | Type        | Notes |
|-------------------|-------------|-------|
| id                | UUID        | PK, default gen_random_uuid() |
| child_id          | UUID        | FK → children(id) ON DELETE CASCADE |
| mode              | TEXT        | CHECK: 'home' \| 'clinic' |
| started_at        | TIMESTAMPTZ | default NOW() |
| completed_at      | TIMESTAMPTZ | nullable |
| device_info       | JSONB       | nullable |
| intervention_tags | JSONB       | nullable |
| status            | TEXT        | default 'in_progress', CHECK: 'in_progress' \| 'completed' \| 'abandoned' |

**Index:** `idx_sessions_child`, `idx_sessions_status`

---

### `trials`
| Column            | Type        | Notes |
|-------------------|-------------|-------|
| id                | UUID        | PK |
| session_id        | UUID        | FK → sessions(id) ON DELETE CASCADE |
| task_type         | TEXT        | e.g. go_no_go, sustained_attention, simple_reaction_time |
| trial_index       | INTEGER     | |
| stimulus_type     | TEXT        | nullable |
| expected_response | TEXT        | nullable |
| actual_response   | TEXT        | nullable |
| reaction_time_ms  | INTEGER     | nullable |
| is_correct        | BOOLEAN     | |
| timestamp         | TIMESTAMPTZ | default NOW() |

**Index:** `idx_trials_session`

---

### `session_metrics`
| Column            | Type        | Notes |
|-------------------|-------------|-------|
| id                | UUID        | PK |
| session_id        | UUID        | FK → sessions(id) ON DELETE CASCADE |
| task_type         | TEXT        | |
| mean_rt_ms        | NUMERIC     | nullable |
| rt_std_dev        | NUMERIC     | nullable |
| cv                | NUMERIC     | coefficient of variation, nullable |
| commission_errors | INTEGER     | nullable |
| omission_errors   | INTEGER     | nullable |
| total_trials      | INTEGER     | nullable |
| accuracy          | NUMERIC     | nullable |
| computed_at       | TIMESTAMPTZ | default NOW() |

**Index:** `idx_metrics_session`

---

### `children`
| Column       | Type        | Notes |
|--------------|-------------|-------|
| id           | UUID        | PK |
| parent_id    | UUID        | FK → auth.users(id) ON DELETE CASCADE |
| name         | TEXT        | NOT NULL |
| date_of_birth| DATE        | nullable |
| avatar_emoji | TEXT        | default '👦' |
| created_at   | TIMESTAMPTZ | default NOW() |
| updated_at   | TIMESTAMPTZ | default NOW() |

**Index:** `idx_children_parent`

---

### `medications`
| Column      | Type        | Notes |
|-------------|-------------|-------|
| id          | UUID        | PK |
| child_id    | UUID        | FK → children(id) ON DELETE CASCADE |
| name        | TEXT        | NOT NULL |
| dose_amount | NUMERIC     | nullable |
| dose_unit   | TEXT        | e.g. 'mg', 'ml' |
| frequency   | TEXT        | e.g. 'morning', 'twice daily' |
| started_at  | DATE        | NOT NULL |
| ended_at    | DATE        | nullable |
| notes       | TEXT        | nullable |
| created_at  | TIMESTAMPTZ | default NOW() |

**Index:** `idx_medications_child`

---

### `medication_logs`
| Column       | Type        | Notes |
|--------------|-------------|-------|
| id           | UUID        | PK |
| medication_id| UUID        | FK → medications(id) ON DELETE CASCADE |
| taken_at     | TIMESTAMPTZ | NOT NULL |
| notes        | TEXT        | nullable |

---

### `session_tags`
| Column                 | Type        | Notes |
|------------------------|-------------|-------|
| id                     | UUID        | PK |
| session_id             | UUID        | FK → sessions(id) ON DELETE CASCADE |
| tag_type               | TEXT        | CHECK: 'medication' \| 'therapy' \| 'other' |
| medication_id          | UUID        | FK → medications(id), nullable |
| time_since_dose_minutes| INTEGER     | nullable |
| notes                  | TEXT        | nullable |
| created_at             | TIMESTAMPTZ | default NOW() |

---

### `baselines`
| Column              | Type        | Notes |
|---------------------|-------------|-------|
| id                  | UUID        | PK |
| child_id            | UUID        | FK → children(id) ON DELETE CASCADE |
| task_type           | TEXT        | NOT NULL |
| mean_rt_ms          | NUMERIC     | nullable |
| rt_std_dev          | NUMERIC     | nullable |
| accuracy            | NUMERIC     | nullable |
| session_count       | INTEGER     | default 0 |
| condition_label     | TEXT        | e.g. 'pre-medication', 'stable dose 10mg' |
| created_at          | TIMESTAMPTZ | default NOW() |
| updated_at          | TIMESTAMPTZ | default NOW() |

**Unique:** (child_id, task_type, condition_label)  
**Index:** `idx_baselines_child`

---

## Row Level Security (RLS)

All app tables have RLS enabled. Policies enforce: **parents see only data for their own children** (via `parent_id = auth.uid()` and joins through `children`).

- `children`: `auth.uid() = parent_id`
- `medications`, `medication_logs`, `sessions`, `trials`, `session_metrics`, `baselines`, `session_tags`: access via `child_id IN (SELECT id FROM children WHERE parent_id = auth.uid())`

---

## App ↔ DB naming

| App (camelCase)     | DB (snake_case)   |
|---------------------|-------------------|
| childId             | child_id          |
| parentId            | parent_id         |
| taskType            | task_type         |
| sessionId           | session_id        |
| meanRtMs            | mean_rt_ms        |
| reactionTimeMs      | reaction_time_ms  |
| startedAt           | started_at        |
| createdAt           | created_at        |
| etc.                | etc.              |

---

## Task types (task_type)

- `go_no_go`
- `sustained_attention`
- `simple_reaction_time`
- `cognitive_interference` (in types; ensure migrations/tasks align)

---

## Local Supabase

- **URL:** `http://127.0.0.1:55321` (from `app/src/lib/supabase.ts`)
- **MCP:** `http://localhost:54321/mcp` (default Supabase CLI port; confirm if your URL uses 55321)

Ensure migrations are applied: `supabase db reset` or `supabase migration up` in this project so the tables above exist in the DB you use for development.
