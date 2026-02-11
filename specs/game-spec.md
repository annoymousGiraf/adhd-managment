Gamified CPT Engine – Game Module Specification

1. Module Purpose

This document defines the standalone specification for the Gamified CPT Engine, a video-game–style cognitive task system designed to objectively measure ADHD-related performance parameters in children aged 8–12.

This module focuses exclusively on:
	•	Game mechanics
	•	Measurement integrity
	•	Distraction modeling
	•	Anti-learning safeguards
	•	Data output schema

It does NOT define longitudinal analytics, baselines, or clinical dashboards.

⸻

2. Design Objectives
	1.	Preserve CPT scientific validity
	2.	Deliver video-game–like engagement
	3.	Prevent performance training effects
	4.	Maintain strict stimulus timing control
	5.	Enable optional distraction layers
	6.	Remain hardware-independent (touchscreen only)

⸻

3. Core Engine Architecture

The engine consists of:
	•	Stimulus Scheduler
	•	Input Capture Layer
	•	Distraction Controller
	•	Task State Machine
	•	Metrics Processor

All game visuals sit above the Stimulus Scheduler and must not alter timing logic.

⸻

4. Timing & Precision Requirements
	•	Stimulus duration must be deterministic
	•	Inter-stimulus interval (ISI) must include jitter within predefined bounds
	•	Reaction time measured from stimulus render timestamp to touch-down event
	•	Minimum timing resolution target: ≤10 ms
	•	Device latency calibration step required at first install

All timestamps stored in milliseconds.

⸻

5. Game World Layer (Skin System)

The game theme must be modular and replaceable without affecting measurement.

Example Theme: “Signal Control Academy”

Narrative framing:
	•	Player monitors important signals
	•	Must respond to valid signals
	•	Must ignore interference

All animations must complete within stimulus window constraints.

No scoring system tied to performance speed or accuracy is visible to the child.

⸻

6. Task Modules

6.1 Task A: Dynamic Go / No-Go

Stimulus Ratio:
	•	65–75% Go
	•	25–35% No-Go

Configurable Parameters:
	•	Stimulus duration
	•	ISI range
	•	Total trials

Captured Per Trial:
	•	stimulus_type (go/nogo)
	•	response (tap/no tap)
	•	reaction_time_ms
	•	correct_flag
	•	distractor_active_flag

Derived Metrics:
	•	Commission error rate
	•	Omission error rate
	•	Mean reaction time (correct Go trials)
	•	Reaction time standard deviation
	•	Coefficient of variation

⸻

6.2 Task B: Sustained Vigilance Stream

Structure:
	•	Continuous neutral stimuli
	•	Rare target (5–15%)

Session divided into equal time bins.

Derived Metrics:
	•	Omission rate per bin
	•	Reaction time per bin
	•	Vigilance slope (linear regression of RT or error across bins)

⸻

6.3 Task C: Reaction Stability Probe

Structure:
	•	Single stimulus appears unpredictably
	•	Variable ISI

Derived Metrics:
	•	Mean RT
	•	RT variability
	•	90th percentile RT
	•	Lapse frequency (RT > threshold)

⸻

6.4 Task D: Conflict Challenge (Optional Advanced Mode)

Structure:
	•	Stimulus with conflicting attributes
	•	Rule presented before block

Derived Metrics:
	•	Conflict error rate
	•	RT conflict cost (conflict minus neutral)

⸻

7. Auditory Distraction Engine

7.1 Purpose

Simulate classroom-like interference conditions without hardware.

7.2 Distraction Types
	•	Continuous low-level background murmur
	•	Intermittent sudden sounds
	•	Environmental cues (bell, footsteps, door)

7.3 Activation Modes
	•	Off
	•	Low intensity
	•	High intensity

7.4 Measurement Logic

For each trial:
	•	distractor_active_flag recorded

Derived:
	•	Performance delta (distractor vs non-distractor trials)
	•	RT shift under distraction
	•	Error increase under distraction

Distractors must never overlap stimulus onset timestamps.

⸻

8. Anti-Training Safeguards

To prevent skill-based improvement:
	•	Randomized stimulus visuals
	•	ISI jitter
	•	Variable block ordering
	•	No cumulative scoring
	•	No levels unlocked by performance
	•	No feedback indicating speed quality

Child receives neutral completion message only.

⸻

9. Fatigue Control Rules
	•	Maximum total duration (configurable, default 6 minutes)
	•	Mandatory micro-breaks between tasks
	•	Early termination detection if excessive errors or random tapping detected

⸻

10. Session State Machine

States:
	1.	Idle
	2.	Instructions
	3.	Practice Trials
	4.	Active Block
	5.	Micro Break
	6.	Completion

Practice trials are excluded from metrics.

⸻

11. Data Output Schema

Session
	•	session_id
	•	timestamp
	•	mode
	•	total_duration_ms

Trial
	•	session_id
	•	task_id
	•	trial_index
	•	stimulus_type
	•	response
	•	reaction_time_ms
	•	correct_flag
	•	distractor_active_flag
	•	timestamp

TaskSummary
	•	session_id
	•	task_id
	•	mean_rt
	•	rt_sd
	•	omission_rate
	•	commission_rate
	•	vigilance_slope
	•	conflict_cost
	•	distractor_delta

All raw trial data must be stored for reprocessing.

⸻

12. Safety & Compliance Constraints
	•	No diagnostic claims in UI
	•	No performance ranking
	•	No peer comparison
	•	Clear explanation that this is a monitoring task

⸻

13. Extensibility Hooks
	•	Theme skin replacement
	•	Additional distractor categories
	•	Adaptive timing engine (must preserve measurement validity)
	•	External analytics integration

⸻

14. Summary

The Gamified CPT Engine transforms classical CPT logic into an engaging, distraction-aware, scientifically controlled game module. It preserves measurement fidelity while improving ecological realism and child engagement.

The engine is timing-first, game-second.
Measurement integrity is never subordinate to animation or narrative.