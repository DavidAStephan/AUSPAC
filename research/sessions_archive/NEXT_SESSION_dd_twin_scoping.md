# NEXT SESSION — scope the DD TWIN: native-ECB-stack parallel model (register §1.-68 ruling)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: cf7116fb | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

> **EXECUTED 2026-08-20 (same day).** Both Phase-0 probes ran — kill criteria NOT tripped.
> Deliverable: `research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` (+ `evidence/`);
> register entry §1.-69. Next step: the consumption pilot (§4 of the scoping doc), gated on
> nothing; belief-layer design is a standing principal checkpoint (§5 there).

**This is a SCOPING session with two embedded probes. It produces a migration plan, a
kill-criteria verdict, and a register entry — it does NOT start the block-by-block build,
and it does NOT touch `au_pac.mod` at all.** Read first, in full: register §1.-68 (the
ruling and its boundary), §1.-64..67, `research/model_build/numerics_bgp/pf_mode_scoping_2026-08-20/SCOPING_pf_mode.md`,
and clone `https://gitlab.com/srecko/SemiStructDynareBasics` (the canonical native-stack
workflow: trend_component_model → pac_model → dyn_ols/sur/pac.estimate → cherrypick/aggregate
→ simul_backward/PF; read every file, it is small).

## The ruling being executed (§1.-68, principal, 2026-08-20)

Genuine-`dd` form on the native Dynare ECB toolchain, built as a **parallel twin**; goal is
code/discussion comparability with the ECB team. **Boundary: the production ll model, its
gates, pins, and RDP stay authoritative and untouched until a principal-adjudicated cutover
on parity evidence.** R0-backward stochastic machinery (OPS, estimation, bands) is retained;
R1/R2-analogue MCE in the twin is deterministic (PF/PFWEE) — the family configuration. The
uniqueness-certificate loss at cutover is accepted; do not re-litigate it, and do not quietly
re-import it either.

## Phase 0 probes (run THIS session; kill criteria live here)

1. **Path-B re-probe at growing scale (the reopened closure's test).** The native-PAC route
   was closed on a preprocessor bug at monolith scale (2026-06-09, pre-restructure). Re-test
   on Dynare 7.0-arm64: (a) the Zimic toy compiles/runs as-is; (b) a two-PAC-block variant;
   (c) a variant at AUSPAC-like declaration counts (hundreds of params, several
   trend_component targets). Document the exact failure if any — the §1.-66 lesson: the
   blocker is rarely the expected suspect; bisect before believing an error message.
   **KILL: a reproducible preprocessor/solver failure at scale with no workaround → report
   upstream, checkpoint to the principal (hand-rolled-dd fallback is a principal decision).**
2. **h-vector cross-validation (ties the new stack to the validated old one).** Build ONE
   block — consumption — natively: `trend_component_model` for the target,
   `pac_model` + `pac.initialize` + `pac.update.expectation` on the SAME estimation data
   (dseries bridge from the manual panel; see the bridge sketch in
   `research/sessions_archive/NEXT_SESSION_inversion_forecasting.md`). Compare the h-vector the native
   machinery emits against the frozen `h_pac_c_*` literals (Tier-2 vintage). They will NOT
   be identical (trending target vs stationary-gap target — different companion state) —
   the deliverable is the RECONCILIATION: which differences are the dd-form extension doing
   its job, and which would be red flags. §1.-67's pf_pv_validation is the pattern: two
   independent encodings closed against each other.

## Scoping deliverables (the plan the next sessions execute)

- **Twin architecture:** folder (suggest `dd_twin/` at repo root or `dynare/dd/` — decide
  against the cherrypick/aggregate workflow's own conventions: per-block estimation .mod
  files + identities .inc + aggregate()d simulation model, per the Zimic layout); data layer
  (the dseries bridge is shared infrastructure with the inversion-forecasting memo — scope
  once, use twice); naming (ECB-style variable names AID the shareability goal — the
  O-target rename was rejected for the ll model at §1.-53-era, but the twin is allowed its
  own convention; adjudicate explicitly, do not inherit either default silently).
- **Block migration order** with per-block parity exercises. Suggested: consumption first
  (Phase-0 probe extends), then mining (ALREADY dl — nearest to native form), then the
  remaining PACs, trade, financial/FX, fiscal, and the belief layer LAST (it is the known
  hard part — the old dl-migration's R0 failure leg was the belief companion on trending
  states; the native answer is trend_component_model, but the insulated-belief-VAR design
  (§1.-48 resolution C) has no exact native analogue — this is the scoping question with
  the most design content).
- **Parity doctrine (the cutover wall, G1-pattern):** define the exercise set the twin must
  reproduce against the CERTIFIED ll model before cutover — at minimum the standard-shock
  battery, the monetary IRF per regime-analogue, E2/E3, and the §11.1 ruled property. Define
  tolerances from the §1.-66 G1 measurements (curvature-sized, not zero). The twin's gates
  after cutover: parity record + PF gates (zero-path, horizon, parking) + family checks —
  write the list now so the certificate loss is a documented trade, not an erosion.
- **Estimation plan:** which of the 16 estimators' jobs move to dyn_ols/sur/pac.estimate.nls
  on the twin, and what "same estimates" means across the form change (coefficient policy
  unchanged: impose targets, estimate speeds, disclose calibrations).
- **Register + docs:** the twin gets its own evidence trail under the main register;
  RDP implications noted, not executed.

## Hard rules

- **`au_pac.mod` UNTOUCHED. Production gates/pins/RDP untouched.** The twin lives entirely
  in its own tree until cutover. NEVER commit/push/branch/stash — leave dirty, report.
- Production closed items stay closed FOR THE PRODUCTION MODEL; the twin's freedom to differ
  is not a license to relitigate them there.
- Probes are MATLAB-serial, background+poll, judge PF-family runs by report tokens not exit
  codes (teardown segfault, §1.-66). `git add -f` for new evidence .txt when the human commits.
- Mark claims [stated]/[inferred]; family workflow claims cite the Zimic repo file or deck
  slide; Dynare API claims cite the shipped .m headers (7.0), not the manual from memory.

## Checkpoints (pause for the principal)

Phase-0 kill trip (preprocessor failure at scale); any belief-layer design where no native
construct fits and the choice shapes the whole twin (insulated-VAR analogue); the naming
convention decision if scoping surfaces a real conflict with shareability; anything that
would touch the production model.
