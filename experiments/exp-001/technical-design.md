

## Session 134 — Recorder phase mapping correction (2026-12-24)

The Session 133 A-to-B contract's four cognitive/game steps must not be mistaken for four recorder phases. Existing schema-v3 phase-transition design specifies `unprompted_exploration -> forecast_trial -> holdout_transfer`. Map `discovery_a` to `unprompted_exploration`; represent `model_commitment` as a single immutable typed event within that phase; map `forecast_b` to `forecast_trial`; map `transfer_b` to `holdout_transfer`. The transition to `forecast_trial` is invalid until the commitment event validates. If the v3 event allowlist/replay contract cannot safely represent it, introduce schema v4 rather than adding a fourth phase. See [A-to-B recorder phase mapping v1.1](a-to-b-recorder-phase-mapping-v1-1.md).

The exact event allowlist/replay source still requires inspection before implementation. No runtime or tests changed in Session 134. Run #316 verifies only SHA `b8042ae...` with 487 passed / 0 failed, not current main HEAD. No human or novelty result is claimed.


## Session 135 — Verified schema-v4 requirement

The actual schema-v3 source has a closed event allowlist and no `model_committed` type. The loader replays through the same allowlist. Thus the integrated A-to-B protocol cannot safely append or reload a commitment event under v3. Schema v4 is required unless the research protocol is redesigned to use a different existing typed representation. Selected design: explicit protocol profile, one immutable commitment event in `unprompted_exploration`, exact replay validation, transition gate, and unchanged v1-v3 compatibility. No runtime changes or tests were made. Run #316 verifies only SHA `b8042ae`: 487 passed / 0 failed; current HEAD is not covered.