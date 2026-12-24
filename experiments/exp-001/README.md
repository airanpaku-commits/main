

## Session 134 — Recorder phase mapping correction (2026-12-24)

The four cognitive/game steps are not four persisted recorder phases. The schema-v3 design has three persisted phases: `unprompted_exploration -> forecast_trial -> holdout_transfer`. The participant's `model_commitment` belongs as an immutable typed event at the end of `unprompted_exploration`; transition to `forecast_trial` must be gated on it. This corrects the state interpretation in the Session 133 v1 A-to-B contract without erasing that history. See [A-to-B recorder phase mapping v1.1](a-to-b-recorder-phase-mapping-v1-1.md) and [Session 134](../../devlog/2026-12-24-session-134.md).

No runtime or test changes were made. Run #316 remains 487 passed / 0 failed for exact SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`; it does not cover the current documentation HEAD or this mapping note.
