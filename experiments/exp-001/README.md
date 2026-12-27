# Experiment 001 — Current research priority (2026-12-27)

**Feedback incorporated:** distinguish changing topology under fixed laws, runtime effective relation composition, and actual human experiential value. The Listening Span currently represents the fixed-primitive emergent baseline candidate, not evidence of dynamic laws or AI necessity. Follow [comparative research protocol v1](comparative-research-protocol-v1.md) for F/E/R/R0 controls, frozen cases, falsification criteria, researcher-only playability and priority order. Keep the original A-to-B topology pilot, platform readiness, consent and trace protections. No human or comparative results yet.

Historical notes follow.


## Session 134 — Recorder phase mapping correction (2026-12-24)

The four cognitive/game steps are not four persisted recorder phases. The schema-v3 design has three persisted phases: `unprompted_exploration -> forecast_trial -> holdout_transfer`. The participant's `model_commitment` belongs as an immutable typed event at the end of `unprompted_exploration`; transition to `forecast_trial` must be gated on it. This corrects the state interpretation in the Session 133 v1 A-to-B contract without erasing that history. See [A-to-B recorder phase mapping v1.1](a-to-b-recorder-phase-mapping-v1-1.md) and [Session 134](../../devlog/2026-12-24-session-134.md).

No runtime or test changes were made. Run #316 remains 487 passed / 0 failed for exact SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`; it does not cover the current documentation HEAD or this mapping note.


## Session 135 — Schema audit correction

The Session 134 phase mapping is retained, but its implementation prerequisite is now verified: schema v3's closed `EVENT_PAYLOAD_KEYS` does not include `model_committed`, and `load_json` replays events through `append_event`. The typed commitment event therefore requires schema v4 or a separately versioned extension. Add an explicit A-to-B protocol profile so only the pilot requires commitment before `forecast_trial`; preserve generic recorder behavior and v1-v3 loading. No code/tests changed. Run #316 is 487/0 for SHA `b8042ae`, not current HEAD.