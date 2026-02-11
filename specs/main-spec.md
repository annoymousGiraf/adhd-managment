ADHD Longitudinal Objective Monitoring App

1. Purpose & Positioning

This application is designed for children aged 8–12 with an existing ADHD diagnosis. It is not diagnostic. Its sole purpose is to support long-term management of ADHD by objectively tracking changes in attention, impulsivity, and related constructs over time, in response to medication and/or therapy.

The product treats ADHD as a chronic condition that benefits from continuous, low-burden monitoring rather than sporadic, high-intensity evaluations.

Key principles:
	•	Objective > subjective
	•	Longitudinal change > single-point assessment
	•	Within-child comparison > population norms
	•	Low fatigue > maximal clinical utility

⸻

2. Target Users & Roles

2.1 Child (Primary Subject)
	•	Performs short, touchscreen-based cognitive tasks
	•	No self-reporting required

2.2 Parent / Caregiver
	•	Configures testing intervals (e.g., weekly at home)
	•	Tags sessions with medication and therapy context
	•	Reviews high-level trends and summaries

2.3 Clinician (Optional)
	•	Runs extended test batteries in clinic (every 2–3 weeks or less frequently)
	•	Enters additional contextual variables
	•	Reviews richer datasets and annotations

⸻

3. Core Conceptual Model

The system collects objective behavioral performance signals via short cognitive tasks. These signals are aggregated into latent constructs and tracked over time relative to a child-specific baseline.

The system does not attempt to measure “ADHD severity”. It measures change.

⸻

4. Measurement Battery

4.1 Home Mode (Low Fatigue, Weekly)

Total duration: ~5–7 minutes

Task A: Go / No-Go Task (Impulse Control)
	•	Measures: impulsivity, inhibitory control
	•	Metrics:
	•	Commission errors
	•	Mean reaction time (Go trials)
	•	Reaction time variability

Task B: Sustained Attention Stream
	•	Measures: vigilance, attention lapses
	•	Metrics:
	•	Omission errors
	•	Reaction time drift over task duration
	•	Attention decay slope

Task C: Simple Reaction Time Consistency
	•	Measures: alertness, processing stability
	•	Metrics:
	•	Mean reaction time
	•	Variability (SD / coefficient of variation)
	•	Slow-response tail frequency

⸻

4.2 Clinic Mode (Richer, Less Frequent)

Total duration: configurable (10–20 minutes)

Includes all Home Mode tasks plus:

Task D: Cognitive Interference Task
	•	Measures: executive control under conflict
	•	Metrics:
	•	Error rate under conflict
	•	Reaction time cost (conflict vs neutral)

Clinicians may repeat tasks or extend duration for higher-resolution data.

⸻

5. Baseline Definition

Baselines are individual and contextual, not universal.

5.1 Baseline Window
	•	Defined per child, per task
	•	Typically first 5–10 valid sessions
	•	Must be under a clearly defined condition (e.g., pre-medication or stable dose)

5.2 Stored Baseline Statistics
	•	Mean
	•	Variability
	•	Distribution shape (for tail behavior)

Baselines are versioned and preserved when interventions change.

⸻

6. Longitudinal Tracking & Analysis

6.1 Rolling Metrics

For each construct:
	•	Rolling average vs baseline
	•	Percent change from baseline
	•	Variability change over time

6.2 Trend Interpretation

Outputs are descriptive and framed as:
	•	“Improvement relative to baseline”
	•	“No meaningful change detected”
	•	“Increased variability observed”

No prescriptive or diagnostic language is used.

⸻

7. Intervention Tagging & Comparison

Each session can be tagged with:
	•	Medication name
	•	Dose
	•	Time since last dose
	•	Therapy phase (optional)

The system supports comparison across:
	•	Pre vs post medication
	•	Dose A vs dose B
	•	Medication alone vs medication + therapy

This enables attribution of which intervention correlates with which changes, over long time horizons.

⸻

8. Fatigue & Engagement Guardrails

To avoid burnout and learning effects:
	•	Home testing defaults to once per week
	•	Tasks are short, simple, and minimally game-like
	•	No scoring, levels, or rewards tied to “performance”
	•	UI messaging emphasizes data collection, not success/failure

The system assumes children do not meaningfully train for these tasks; repeated exposure is treated as noise and modeled accordingly.

⸻

9. Platform & Technical Constraints
	•	Touchscreen-first design
	•	Runs on tablets and touch-enabled computers
	•	Reaction-time precision sufficient for within-child comparisons
	•	Consistent stimulus timing within device class

⸻

10. Ethics, Safety & Claims
	•	Explicitly non-diagnostic
	•	Intended for post-diagnosis management only
	•	No automated treatment recommendations
	•	Trends presented as supportive information, not clinical decisions

The system positions ADHD management similarly to chronic disease monitoring, emphasizing continuity, context, and gradual change.

⸻

11. Non-Goals
	•	Diagnosing ADHD
	•	Replacing clinicians
	•	Producing normative rankings
	•	Gamified cognitive training

⸻

12. Future Extensions (Out of Scope for v1)
	•	Older age groups (13+)
	•	School-day passive signals
	•	Teacher-facing dashboards
	•	Cross-child anonymized research insights

⸻

13. Summary

This product provides a low-friction, objective, longitudinal monitoring system for ADHD management, bridging the gap between infrequent clinical evaluations and daily lived reality—without exhausting families or children.