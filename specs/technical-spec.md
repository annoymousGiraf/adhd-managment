# ADHD Longitudinal Monitoring App — Technical Specification

> **Version**: 1.0 (Draft)  
> **Based on**: [main-spec.md](file:///Users/guypeleg/dev/adhd-managment/specs/main-spec.md)

---

## 1. System Overview

A cross-platform touchscreen application for longitudinal ADHD monitoring in children aged 8–12. The system collects objective cognitive performance data through short, standardized tasks and tracks changes over time relative to individual baselines.

```mermaid
flowchart TD
    subgraph Clients["Client Layer"]
        TA[Tablet App]
        WA[Web Dashboard]
    end
    
    subgraph Backend["Backend Services"]
        API[API Gateway]
        AUTH[Auth Service]
        TASK[Task Engine]
        ANALYTICS[Analytics Service]
    end
    
    subgraph Data["Data Layer"]
        DB[(PostgreSQL)]
        TS[(TimescaleDB)]
        CACHE[(Redis)]
    end
    
    TA --> API
    WA --> API
    API --> AUTH
    API --> TASK
    API --> ANALYTICS
    TASK --> DB
    ANALYTICS --> TS
    AUTH --> CACHE
```

---

## 2. Technology Stack

| Layer | Technology | Rationale |
|-------|------------|-----------|
| **Mobile/Tablet App** | React Native + Expo | Cross-platform, touch-first, good timing APIs |
| **Web Dashboard** | Next.js 14 (App Router) | SSR for clinician dashboards, shared React ecosystem |
| **Backend API** | Node.js + Fastify | Low latency, TypeScript shared with frontend |
| **Database** | PostgreSQL + TimescaleDB | Relational + time-series optimized for longitudinal data |
| **Cache** | Redis | Session management, rate limiting |
| **Auth** | Supabase Auth / Auth0 | HIPAA-ready, role-based access |
| **Hosting** | Vercel (web) + AWS (API/DB) | Scalability, compliance options |

---

## 3. Core Architecture

### 3.1 Module Breakdown

```
┌─────────────────────────────────────────────────────────────────┐
│                        CLIENT LAYER                              │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐   │
│  │  Task Engine │  │  Session UI  │  │  Results Dashboard   │   │
│  │  (per-task   │  │  (start/end  │  │  (charts, trends,    │   │
│  │   renderers) │  │   flows)     │  │   comparisons)       │   │
│  └──────────────┘  └──────────────┘  └──────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        API LAYER                                 │
├─────────────────────────────────────────────────────────────────┤
│  /sessions    /tasks    /baselines    /analytics    /users      │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        SERVICE LAYER                             │
├─────────────────────────────────────────────────────────────────┤
│  SessionService  │  TaskProcessor  │  BaselineEngine  │  Trends │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        DATA LAYER                                │
├─────────────────────────────────────────────────────────────────┤
│  PostgreSQL (users, sessions, baselines, interventions)         │
│  TimescaleDB (trial-level events, metrics time-series)          │
└─────────────────────────────────────────────────────────────────┘
```

### 3.2 Data Flow

```mermaid
sequenceDiagram
    participant Child as Child (Tablet)
    participant App as Task Engine
    participant API as Backend API
    participant DB as Database
    participant Analytics as Analytics Service
    
    Child->>App: Start Session
    App->>API: POST /sessions (mode, tags)
    API->>DB: Create session record
    
    loop Each Task
        App->>Child: Render stimuli
        Child->>App: Touch response
        App->>App: Record trial (RT, accuracy)
    end
    
    App->>API: POST /sessions/:id/results
    API->>DB: Store raw trials
    API->>Analytics: Trigger processing
    Analytics->>DB: Compute & store metrics
    Analytics->>DB: Update rolling baselines
```

---

## 4. Data Models

### 4.1 Core Entities

```typescript
// User & Child Management
interface User {
  id: string;
  email: string;
  role: 'parent' | 'clinician' | 'admin';
  createdAt: Date;
}

interface Child {
  id: string;
  parentId: string;
  clinicianId?: string;
  name: string;
  dateOfBirth: Date;
  diagnosisDate: Date;
  createdAt: Date;
}

// Session & Task Data
interface Session {
  id: string;
  childId: string;
  mode: 'home' | 'clinic';
  startedAt: Date;
  completedAt?: Date;
  deviceInfo: DeviceInfo;
  interventionTags: InterventionTag;
  status: 'in_progress' | 'completed' | 'abandoned';
}

interface InterventionTag {
  medicationName?: string;
  doseMg?: number;
  timeSinceLastDoseMinutes?: number;
  therapyPhase?: string;
  notes?: string;
}

interface Trial {
  id: string;
  sessionId: string;
  taskType: TaskType;
  trialIndex: number;
  stimulusType: string;
  expectedResponse: 'go' | 'no-go' | 'target' | 'neutral';
  actualResponse?: 'tap' | 'none';
  reactionTimeMs?: number;
  isCorrect: boolean;
  timestamp: Date;
}

type TaskType = 
  | 'go_no_go'
  | 'sustained_attention'
  | 'simple_reaction_time'
  | 'cognitive_interference';
```

### 4.2 Metrics & Baselines

```typescript
interface SessionMetrics {
  sessionId: string;
  taskType: TaskType;
  
  // Core metrics
  meanReactionTimeMs: number;
  reactionTimeStdDev: number;
  coefficientOfVariation: number;
  
  // Error metrics
  commissionErrors: number;      // False positives (Go/No-Go)
  omissionErrors: number;        // Misses
  totalTrials: number;
  
  // Derived metrics
  attentionDecaySlope?: number;  // RT drift over task duration
  slowResponseTailPct?: number;  // % responses > 2 SD
  conflictCost?: number;         // Interference task only
  
  computedAt: Date;
}

interface Baseline {
  id: string;
  childId: string;
  taskType: TaskType;
  version: number;              // Incremented on intervention change
  
  // Baseline statistics
  meanRT: number;
  stdDevRT: number;
  meanCommissionRate: number;
  meanOmissionRate: number;
  
  // Distribution shape for tail analysis
  rtPercentiles: {
    p50: number;
    p75: number;
    p90: number;
    p95: number;
  };
  
  // Metadata
  sessionCount: number;
  windowStart: Date;
  windowEnd: Date;
  interventionContext: string;  // e.g., "pre-medication" or "10mg Ritalin"
  createdAt: Date;
}
```

### 4.3 Database Schema (PostgreSQL)

```sql
-- Core tables
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('parent', 'clinician', 'admin')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE children (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parent_id UUID REFERENCES users(id),
  clinician_id UUID REFERENCES users(id),
  name TEXT NOT NULL,
  date_of_birth DATE NOT NULL,
  diagnosis_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID REFERENCES children(id) NOT NULL,
  mode TEXT NOT NULL CHECK (mode IN ('home', 'clinic')),
  started_at TIMESTAMPTZ NOT NULL,
  completed_at TIMESTAMPTZ,
  device_info JSONB,
  intervention_tags JSONB,
  status TEXT DEFAULT 'in_progress'
);

-- TimescaleDB hypertable for high-volume trial data
CREATE TABLE trials (
  id UUID DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sessions(id),
  task_type TEXT NOT NULL,
  trial_index INTEGER NOT NULL,
  stimulus_type TEXT,
  expected_response TEXT,
  actual_response TEXT,
  reaction_time_ms INTEGER,
  is_correct BOOLEAN,
  timestamp TIMESTAMPTZ NOT NULL,
  PRIMARY KEY (id, timestamp)
);

SELECT create_hypertable('trials', 'timestamp');

CREATE TABLE session_metrics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sessions(id),
  task_type TEXT NOT NULL,
  mean_rt_ms NUMERIC,
  rt_std_dev NUMERIC,
  cv NUMERIC,
  commission_errors INTEGER,
  omission_errors INTEGER,
  total_trials INTEGER,
  attention_decay_slope NUMERIC,
  slow_response_tail_pct NUMERIC,
  conflict_cost NUMERIC,
  computed_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE baselines (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  child_id UUID REFERENCES children(id),
  task_type TEXT NOT NULL,
  version INTEGER DEFAULT 1,
  mean_rt NUMERIC NOT NULL,
  std_dev_rt NUMERIC NOT NULL,
  mean_commission_rate NUMERIC,
  mean_omission_rate NUMERIC,
  rt_percentiles JSONB,
  session_count INTEGER,
  window_start TIMESTAMPTZ,
  window_end TIMESTAMPTZ,
  intervention_context TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(child_id, task_type, version)
);

-- Indexes
CREATE INDEX idx_sessions_child ON sessions(child_id);
CREATE INDEX idx_trials_session ON trials(session_id);
CREATE INDEX idx_metrics_session ON session_metrics(session_id);
CREATE INDEX idx_baselines_child_task ON baselines(child_id, task_type);
```

---

## 5. Task Engine Specification

### 5.1 Task Configuration

```typescript
interface TaskConfig {
  type: TaskType;
  name: string;
  durationSeconds: number;
  trialCount: number;
  
  // Timing constraints
  stimulusDurationMs: number;
  interStimulusIntervalMs: [number, number]; // [min, max] jitter
  responseWindowMs: number;
  
  // Task-specific params
  goRatio?: number;              // Go/No-Go: proportion of go trials
  targetFrequency?: number;      // Sustained attention: target probability
  conflictRatio?: number;        // Interference: congruent vs incongruent
}

const TASK_CONFIGS: Record<TaskType, TaskConfig> = {
  go_no_go: {
    type: 'go_no_go',
    name: 'Go / No-Go',
    durationSeconds: 120,
    trialCount: 60,
    stimulusDurationMs: 500,
    interStimulusIntervalMs: [800, 1200],
    responseWindowMs: 1000,
    goRatio: 0.75,  // 75% go, 25% no-go
  },
  sustained_attention: {
    type: 'sustained_attention',
    name: 'Sustained Attention',
    durationSeconds: 180,
    trialCount: 90,
    stimulusDurationMs: 250,
    interStimulusIntervalMs: [1000, 1500],
    responseWindowMs: 800,
    targetFrequency: 0.2,
  },
  simple_reaction_time: {
    type: 'simple_reaction_time',
    name: 'Simple Reaction Time',
    durationSeconds: 60,
    trialCount: 30,
    stimulusDurationMs: 0,  // Instant
    interStimulusIntervalMs: [1500, 3000],
    responseWindowMs: 2000,
  },
  cognitive_interference: {
    type: 'cognitive_interference',
    name: 'Cognitive Interference',
    durationSeconds: 180,
    trialCount: 80,
    stimulusDurationMs: 0,  // Until response
    interStimulusIntervalMs: [500, 800],
    responseWindowMs: 3000,
    conflictRatio: 0.5,
  },
};
```

### 5.2 React Native Task Renderer

```typescript
// Pseudocode for task execution loop
interface TaskState {
  currentTrial: number;
  trials: Trial[];
  phase: 'instruction' | 'countdown' | 'running' | 'complete';
}

function useTaskEngine(config: TaskConfig) {
  const [state, setState] = useState<TaskState>(initialState);
  const stimulusRef = useRef<number>(0);
  
  // High-precision timing using performance.now()
  const recordResponse = useCallback((responseType: string) => {
    const reactionTime = performance.now() - stimulusRef.current;
    // Store trial result...
  }, []);
  
  // Stimulus presentation with jittered ISI
  useEffect(() => {
    if (state.phase !== 'running') return;
    
    const isi = randomInRange(...config.interStimulusIntervalMs);
    const timer = setTimeout(() => {
      stimulusRef.current = performance.now();
      // Present stimulus...
    }, isi);
    
    return () => clearTimeout(timer);
  }, [state.currentTrial]);
  
  return { state, recordResponse };
}
```

### 5.3 Timing Precision Requirements

| Requirement | Target | Implementation |
|-------------|--------|----------------|
| RT measurement precision | ±10ms | `performance.now()` on UI thread |
| Stimulus onset consistency | ±16ms (1 frame) | Pre-load assets, avoid GC during task |
| Response detection latency | <5ms | Direct touch handler, no debounce |
| Device variance tracking | Log per-device | Store `deviceInfo` with each session |

---

## 6. Analytics Engine

### 6.1 Metric Computation Pipeline

```mermaid
flowchart LR
    RAW[Raw Trials] --> FILTER[Filter Invalid]
    FILTER --> COMPUTE[Compute Metrics]
    COMPUTE --> STORE[Store Metrics]
    STORE --> BASELINE[Update Baseline]
    BASELINE --> TREND[Compute Trends]
```

### 6.2 Metric Calculations

```typescript
interface MetricCalculator {
  computeSessionMetrics(trials: Trial[], taskType: TaskType): SessionMetrics;
  computeBaseline(sessions: SessionMetrics[], childId: string): Baseline;
  computeTrend(current: SessionMetrics, baseline: Baseline): TrendResult;
}

// Example: Attention Decay Slope
function computeAttentionDecaySlope(trials: Trial[]): number {
  // Linear regression of RT over trial index
  const validTrials = trials.filter(t => t.isCorrect && t.reactionTimeMs);
  const x = validTrials.map((_, i) => i);
  const y = validTrials.map(t => t.reactionTimeMs!);
  
  // Returns slope in ms per trial (positive = slowing)
  return linearRegression(x, y).slope;
}

// Example: Trend computation
function computeTrend(
  current: SessionMetrics, 
  baseline: Baseline
): TrendResult {
  const rtChange = (current.meanReactionTimeMs - baseline.meanRT) / baseline.meanRT;
  const variabilityChange = (current.coefficientOfVariation - 
    (baseline.stdDevRT / baseline.meanRT));
  
  return {
    reactionTimeChange: {
      percentChange: rtChange * 100,
      direction: rtChange < -0.05 ? 'improved' : 
                 rtChange > 0.05 ? 'declined' : 'stable',
      significance: Math.abs(rtChange) > 0.1 ? 'meaningful' : 'minor',
    },
    variabilityChange: {
      /* similar structure */
    },
    summary: generateNeutralSummary(rtChange, variabilityChange),
  };
}
```

### 6.3 Trend Interpretation Rules

> [!IMPORTANT]
> All language must be **descriptive, not prescriptive**. No diagnostic or treatment language.

| Metric Change | Interpretation Language |
|---------------|------------------------|
| RT decreased >10% | "Reaction time has improved relative to baseline" |
| RT increased >10% | "Reaction time has increased relative to baseline" |
| CV decreased | "Response consistency has improved" |
| CV increased | "Increased variability in response times observed" |
| Commission errors down | "Fewer impulsive responses compared to baseline" |
| No significant change | "Performance is stable relative to baseline" |

---

## 7. API Specification

### 7.1 Endpoints

```yaml
# Sessions
POST   /api/sessions              # Start new session
GET    /api/sessions/:id          # Get session details
PATCH  /api/sessions/:id          # Update tags, complete session
POST   /api/sessions/:id/results  # Submit trial data

# Children
GET    /api/children              # List children (for parent/clinician)
GET    /api/children/:id          # Get child profile
GET    /api/children/:id/trends   # Get longitudinal trends

# Baselines
GET    /api/children/:id/baselines         # Get current baselines
POST   /api/children/:id/baselines/reset   # Create new baseline version

# Analytics
GET    /api/children/:id/analytics/summary     # High-level summary
GET    /api/children/:id/analytics/comparison  # Cross-intervention comparison
```

### 7.2 Request/Response Examples

```typescript
// POST /api/sessions
// Request
{
  "childId": "uuid",
  "mode": "home",
  "interventionTags": {
    "medicationName": "Ritalin",
    "doseMg": 10,
    "timeSinceLastDoseMinutes": 45
  }
}

// Response
{
  "id": "session-uuid",
  "childId": "child-uuid",
  "mode": "home",
  "tasks": ["go_no_go", "sustained_attention", "simple_reaction_time"],
  "startedAt": "2026-02-08T02:07:38Z"
}

// GET /api/children/:id/trends
// Response
{
  "childId": "uuid",
  "baselineVersion": 2,
  "lastSessionDate": "2026-02-08",
  "trends": {
    "go_no_go": {
      "reactionTime": {
        "baseline": 425,
        "current": 398,
        "percentChange": -6.4,
        "direction": "improved"
      },
      "commissionErrors": {
        "baseline": 4.2,
        "current": 2.8,
        "percentChange": -33.3,
        "direction": "improved"
      }
    }
  },
  "rollingWindow": {
    "sessions": 4,
    "periodDays": 28
  }
}
```

---

## 8. Security & Compliance

### 8.1 Data Protection

| Requirement | Implementation |
|-------------|----------------|
| Encryption at rest | AES-256 via AWS RDS encryption |
| Encryption in transit | TLS 1.3 enforced |
| PII minimization | Child names stored separately, IDs used in analytics |
| Audit logging | All data access logged with user context |
| Data retention | Configurable per jurisdiction (default: 7 years) |

### 8.2 Authentication & Authorization

```typescript
// Role-based access control
const PERMISSIONS = {
  parent: {
    children: ['read:own', 'create'],
    sessions: ['read:own', 'create'],
    baselines: ['read:own'],
    trends: ['read:own'],
  },
  clinician: {
    children: ['read:assigned', 'update:assigned'],
    sessions: ['read:assigned', 'create'],
    baselines: ['read:assigned', 'create'],
    trends: ['read:assigned'],
  },
  admin: {
    '*': ['*'],
  },
};
```

### 8.3 Compliance Considerations

> [!WARNING]
> Before production launch, ensure compliance review for:
> - **HIPAA** (US) — BAA with hosting providers
> - **GDPR** (EU) — Data subject rights, consent management
> - **COPPA** (US) — Parental consent for children under 13
> - **Regional health data regulations** — Varies by deployment region

---

## 9. User Interface Specifications

### 9.1 Child Task UI

- **Full-screen, distraction-free** — No navigation, timers, or scores visible
- **Large touch targets** — Minimum 80x80pt for primary response areas
- **Neutral feedback** — No "correct/incorrect" animations
- **Consistent visuals** — Simple shapes, high contrast, no character animations

### 9.2 Parent Dashboard

```
┌─────────────────────────────────────────────────────────────────┐
│  [Logo]    My Child's Progress              [Settings] [Logout] │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  SUMMARY CARD                                              │ │
│  │  "Attention consistency has improved 12% over 4 weeks"     │ │
│  │  Last session: Feb 7, 2026                                 │ │
│  └────────────────────────────────────────────────────────────┘ │
│                                                                  │
│  ┌─────────────────────┐ ┌─────────────────────┐                │
│  │  Trend Chart        │ │  Session Log        │                │
│  │  [📈 Line graph]    │ │  • Feb 7 — Home     │                │
│  │                     │ │  • Feb 1 — Clinic   │                │
│  └─────────────────────┘ └─────────────────────┘                │
│                                                                  │
│  [ + Start New Session ]                                        │
└─────────────────────────────────────────────────────────────────┘
```

### 9.3 Clinician Dashboard

Extended features:
- Multi-child overview
- Intervention comparison charts
- Raw data export (CSV/JSON)
- Baseline management controls
- Session annotation tools

---

## 10. Development Phases

### Phase 1: Foundation (Weeks 1–4)
- [ ] Project scaffolding (React Native + Next.js + Fastify)
- [ ] Database schema implementation
- [ ] Auth flow (parent/clinician roles)
- [ ] Basic child profile CRUD

### Phase 2: Task Engine (Weeks 5–8)
- [ ] Go/No-Go task implementation
- [ ] Sustained Attention task
- [ ] Simple Reaction Time task
- [ ] Session flow (start → tasks → submit)
- [ ] Timing precision validation

### Phase 3: Analytics (Weeks 9–11)
- [ ] Metric computation pipeline
- [ ] Baseline engine
- [ ] Trend calculations
- [ ] Parent dashboard with visualizations

### Phase 4: Clinic Mode (Weeks 12–14)
- [ ] Cognitive Interference task
- [ ] Clinician dashboard
- [ ] Extended session configurations
- [ ] Intervention comparison views

### Phase 5: Polish & Compliance (Weeks 15–16)
- [ ] Security audit
- [ ] Performance optimization
- [ ] Accessibility review
- [ ] Documentation

---

## 11. Testing Strategy

| Test Type | Coverage Target | Tools |
|-----------|-----------------|-------|
| Unit tests | Services, metric calculations | Jest |
| Integration tests | API endpoints | Supertest |
| E2E tests | Critical user flows | Detox (mobile), Playwright (web) |
| Performance tests | Task timing precision | Custom benchmarks |
| Usability testing | Child interaction patterns | In-person observation |

---

## 12. Open Questions

> [!NOTE]
> Items requiring stakeholder input before implementation:

1. **Offline support** — Should Home Mode work fully offline with sync?
2. **Multi-device** — Can a child use different tablets across sessions?
3. **Clinician linking** — How are clinicians associated with children (invite flow)?
4. **Export formats** — What clinical report formats are needed?
5. **Notification system** — Should parents receive reminders for weekly sessions?

---

## 13. Appendix

### A. Glossary

| Term | Definition |
|------|------------|
| **Baseline** | Individual child's reference performance under a defined condition |
| **Commission error** | Responding when no response was required (impulsivity indicator) |
| **Omission error** | Missing a response when one was required (inattention indicator) |
| **CV** | Coefficient of variation (SD/mean) — measures response consistency |
| **Rolling window** | Recent sessions used for trend calculation (typically 4–6 sessions) |

### B. References

- [Main Product Spec](file:///Users/guypeleg/dev/adhd-managment/specs/main-spec.md)
- ADHD Clinical Practice Guidelines (AAP)
- CPT (Continuous Performance Test) literature
