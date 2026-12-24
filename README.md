

## Session 134 — A-to-B recorder phase mapping correction (2026-12-24)

The four cognitive/game steps do not require four persisted recorder phases. Existing schema-v3 design uses `unprompted_exploration -> forecast_trial -> holdout_transfer`; the participant's model commitment should be an immutable typed event within `unprompted_exploration`, and the transition to `forecast_trial` must be gated on it. This corrects the persisted-state interpretation in Session 133's v1 contract while preserving the decision history. See [A-to-B recorder phase mapping v1.1](experiments/exp-001/a-to-b-recorder-phase-mapping-v1-1.md) and [Session 134 devlog](devlog/2026-12-24-session-134.md).

Run #316 was re-inspected: exact tested SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`, Godot 4.4.1, all 8 summarized steps successful, decoded log 65,297 chars, **487 passed / 0 failed**. Current main HEAD `cde3646b8d59fbbde13de1a59282839e0350ad45` and this documentation update are not covered by that run. Repository-wide latest-run enumeration is not exposed by the connected GitHub action surface in this session.


## Session 135 — Schema-v4 implementation gate

Source inspection confirms schema v3 cannot accept or replay a `model_committed` event because its event allowlist is closed. The A-to-B pilot therefore requires an explicit schema-v4 protocol profile, typed immutable commitment event, replay checks and transition gate, while preserving v1-v3 compatibility. Run #316 was re-inspected: Godot 4.4.1, 8/8 steps successful, decoded log 65,297 chars, 487 passed / 0 failed for SHA `b8042ae`; this does not verify current HEAD `3055eb2`. No runtime changes or tests were made in Session 135.


## Session 136 — Schema-v4 contract refinement (2026-12-25)

The v4 design now explicitly separates schema version from experiment protocol profile. V4 must persist a required profile in session_started; the v3 allowlist remains closed and unchanged. A-to-B-only commitment validation and transition gating must not change generic sessions. Replay must enforce one immutable commitment, while the coordinator separately blocks B mutation/strike until the visible-target forecast is complete. Run #316 verifies exact code SHA b8042ae162ec4a2faf32698c42a8c5e34c43a7db: 8/8 summarized steps, decoded 65,297-character log, 487 passed / 0 failed. Current docs HEAD 4a7f038 is not covered. No runtime/tests changed. See [Session 136](devlog/2026-12-25-session-136.md) and [technical design](experiments/exp-001/technical-design.md).
