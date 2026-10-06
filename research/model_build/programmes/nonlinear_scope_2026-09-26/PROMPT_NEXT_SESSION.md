# PROMPT — next session: W3e, the nominal drift, and the remaining exactness rows

Start from repo /Users/davidstephan/Documents/AUSPAC, branch `dd-twin/three-regime-declared-2026-09-15`, model of record **L155A**
(joint model md5 3a78de4de227, mod_sha1 4a329d5e18f9). The last commit of the previous session is 44339b73. Run through the workstreams
below **in order**, and make the recommended decision at each fork yourself (the principal delegated this: "implementing your decisions as we
go").

## Read first (in this order)
1. `CLAUDE.md`.
2. The register `research/open project issues.md` (quote the path in the shell), entries **§1.-620 to §1.-637**. The rulings that bind you
   are R101–R108.
3. `research/model_build/programmes/nonlinear_scope_2026-09-26/ROWS.md` (programme state), `SCOPE.md`, and `specs/`: `BRIEF_COMMON.md`, `SPEC_W3E_DIAG.md`,
   `SPEC_LD1.md`, `SPEC_NL5-D.md`, `SPEC_NL6-C.md`.
4. The memory entry `project_nl_linearisation_programme_2026_09_26.md` and its "How to apply" traps.

## Standing protocol (every model row)
Analyst spec (`ladder-analyst`) → verifier read (a) (`ladder-verifier`) → apply script with every anchor asserted exactly once and a
sentinel → pilot, judged by its **log** (`PILOT: ABORTED`) → verifier read of the built diff → mini (`MINI_ARMS` with exact arm ids) plus
the row's own controls plus a no-shock snapshot (`nl_baseline_snap.m`, calibration HELD under R102) → a phase battery (`run_step_fast.sh`)
per phase → **read every D-row AND every guard line** → hand acts → register entry → commit and push with the attribution line.

**Hard rules:**
- Never widen a wall; a pre-registered bar is relaxed only by the principal.
- A missed prediction is disclosed, never tuned away.
- Revert on a kill clause.
- Only one MATLAB process at a time, always under `caffeinate -i`.
- Never edit a `.mod` while a battery runs.

**Traps from last session (each one cost a run):**
- **Invocation:**
  - Run research scripts as `matlab -batch "addpath('<dynare>/matlab'); addpath('<dir>'); name"` from `dd_twin/model`, never `run()`.
  - Helpers must live on the pilot path (the `dd_twin/` root, not `dd_twin/data/`).
- **MATLAB and Dynare:**
  - `isfield` on a dseries is always false; use `ismember(nm, s.name)`.
  - No chained indexing `f(x){:}`.
  - Closures such as `g = @(nm) dbase.(nm).data` capture by value.
  - `dbase_updated` is rebuilt cold each pilot, so check `run_pilot.m`'s order before reading a series.
  - The backward solver's numerical floor is about 1e-8 relative, so never set a bar below it without a control.
  - Joint `.mod` files are Dynare re-serialised, so count strings on block files. The PF joint file regenerates only inside the battery.
- **Chains and adjudication:**
  - A patch step must stop the chain if it fails.
  - Comment lines can trip Check T (claim phrases) and Check I (context windows).
  - Verify a "standing question" in the register before routing work to it.

**Delegation limits (the permission check enforces them):**
- A change to a guard, wall, pin ratchet or bar, and any re-judging of a result after it is measured, is the **principal's act**. For
  those, write an apply script and hand the principal the exact terminal command, or ask with AskUserQuestion.
- Model and specification choices are yours to make under this delegation. Record each one as a provisional ruling in the register.

## Workstreams, in order

### 1. W3e: decide what it certifies, then re-score the record (gates everything else)
- **Facts** (§1.-635, `SPEC_W3E_DIAG.md`):
  - W3e = mean|dev PE_IB_NM| over Q186–190 / peak, wall 5e-2, under a permanent +10 % shock to `res_AU_PCOM_BAR`.
  - The record reads 4.948e-2 at T = 200 but **0.110 at T = 260**. Every host's ratio moves with T, so the horizon-attribution control
    failed.
  - The target's growth effect does decay (δg(Q250)/δg(Q190) = 0.30): neutral but slow.
  - D1 and C1b each shrank the early peak (the denominator); neither slowed the late reversion.
- **Decision (mine, to implement):** W3e should certify **neutrality** (the shock's effect on the target's growth dies out), not speed, and
  its result must not depend on the solve horizon.
- **Steps:**
  - Have an analyst spec a redesigned W3e with these properties:
    - a horizon-invariant statistic (e.g. δg or the PE deviation at a fixed calendar window, evaluated on a horizon long enough that
      T and T + 60 agree to < 1 % on every host);
    - an explicit neutrality bar;
    - the old speed ratio kept as a REPORTED line.
  - Pre-register the record's expected result.
  - Build a measurement on the **unchanged record first**. The redesign is valid only if the fast hosts (N_MKT, IH) are horizon-invariant
    under it, so calibrate the bar on those controls.
  - This is a guard change. Package it as `apply_W3E_REDESIGN.py` (it touches `dd_twin/gates/pf_gates_twin.m` and anything that scores
    W3e, e.g. `check_three_regime.py`'s D5 list) and **give the principal the command to run**.
  - After they run it, re-score the record with a full battery.
- **Outcomes:**
  - If the record passes the redesigned wall, D1 and C1b become re-landable (workstreams 3 and 5).
  - If the record fails it, the model has a real neutrality defect. Stop and bring it to the principal before any row.

### 2. The no-shock nominal-GDP drift (ε = 0.026 %/q, ≈ 0.1 %/yr above trend; §1.-635(4))
- Extend `research/model_build/programmes/nonlinear_scope_2026-09-26/yen_seam_probe.m` (it already decomposes 100Δlog YEN exactly, with CY0/CY1 controls) to
  decompose the **Q161–200 tail**: real-growth legs against price legs against the composition leg.
- Find the component that drifts:
  - a price level whose inflation does not converge to `au_pi_ss`;
  - a real share that trends;
  - a PADJ or base leg.
- Then spec the fix as a model row through the full protocol.
- **Decision rule:** a construction or data-stage cause is fixed directly. A cause in a ruled object (the price anchors RW1c, the
  calibration hold R102, a closed item in CLAUDE.md) needs the principal: ask.
- **Predict** the fix's effect on the nominal ratios (debt, NFA) before building.

### 3. Re-land NL5-D1 (exact debt dilution), only once W3e's status allows it
- The patch is saved at `evidence_D1D3_reverted/nl5_d1_d3.patch`, and the apply script `apply_NL5D1.py` already exists (with the
  `run_isolated.m` fix).
- Re-verify its anchors against the current tree, then run the pilot, the mini (all 15 arms) and D1's controls (C3, C7, C8, C-SEED).
- Pre-register the W3e reading under whichever W3e is live.
- Then **NL5-D3** on top (`apply_NL5D3.py`; C5 is restated under R107).
- Then the NL5 battery and the owed hand acts: R105's PARTIAL relabel of rev_res_gap, tau_G_res and w_G_res, with the COVERAGE ratchet
  re-pinned down by exactly those rows. That is a pin change carrying the battery token, so it is the principal's command.

### 4. Attribute LD1's permanently open output gap (decomposition (e) failed)
- Repair `ld1_t0_probe.m`'s (e1)/(e2) decompositions:
  - use arithmetic share weights instead of the signed log-mean (NaN when components change sign);
  - make the K-leg sub-split exact with a real negative control.
- Also fix the MATLAB fatal error that killed the MCE/HY arms; run them separately if needed.
- **Question to answer:** is the ≈ +0.14 pp permanent output gap demand above potential at a fixed neutral rate, or mining capital sitting
  inside aggregate potential (`AU_KB` includes IB_M; the open MI7 question)?
- **Decision rule:**
  - demand → R108's disclosure stands, nothing more;
  - mining capital in potential → spec candidate C5 (mining capital out of aggregate YSTAR, or at mining's own elasticity) as a model row.
    It touches MI7, so bring the spec to the principal before building.

### 5. Re-land NL6-C1b (exact trade balance), then C1c
- **C1b:** re-apply `apply_NL6C1b.py` under the W3e outcome, and pre-register W3e. Its no-shock NFA move is already attributed
  (`nl6_c1b_attrib.txt`: curvature at the −4.1 % launch import gap plus the drift in the live shares).
- **C1c:** its Tier 0 STOP line compares Q1 to the long-run trend and so reads history's momentum as a jump. There is no seam (P-Y1). My
  decision: restate the STOP line on the cumulative excess E(t) against the trend-adjusted launch momentum. That is a bar restatement, so
  **ask the principal** before building C1c.

### 6. NL4: E1 first, then E2–E4
- **E1:** the household-income aggregate `AU_YH_INC_AGG` as the log of a levels sum. It needs a transfers level.
- Then E2 (the saving ratio, financial wealth, TR_H_FISC, the HH_YPOT mining slice, the DLN_C rent share), E3 (the domestic-demand proxy;
  SCOPE §5 item 4 recommends launch shares, as accounting), then E4.
- **Every row feeds demand, so each spec must pre-register the W3e reading** and the D0 slow-mode rows.

### 7. Guard and environment hygiene (cheap; guard edits are the principal's)
- **Check X S2 blind spot:** `check_twin_structure.py` counts a placeholder assignment line as a use (this let a dead `au_w_m` pass).
  Package the fix for the principal.
- **W3e's two stale report labels** (`pf_gates_twin.m:145` prints res_AU_PCOM; :32-33 print "Trend-OFF").
- **The MATLAB exit segfault** (`_pthread_tsd_cleanup`) after long runs. Check whether it can truncate an artefact; judge every run by its
  report token.
- **The stale label** `employment_block_report.txt:28` "on AU_Y_GAP" (the equation reads AU_YHAT_NM_DEM). Fix it at the next employment
  touch.

### 8. Last: NL7 cleanup and A2
- **F1:** retire the reporting objects nothing reads (after workstreams 3, 5 and 6 settle which become readers).
- **F2:** the stale "UNWIRED" prose.
- **NL2-A2** (the mining capital stock): its revert was the rebase calibration's closure interaction (§1.-622/-623). Bring the principal
  the choice between keeping R102's hold (A2 then shows its true supply effect) and re-examining the closure. Do not rebuild A2 without that
  ruling.

## Stop and ask the principal when
- a wall or guard would change;
- a result's bar would be restated;
- a closed item (CLAUDE.md's list) or a ruled object would be touched;
- the record fails the redesigned W3e;
- any MI7 or C5 build is proposed.

Otherwise proceed without pausing, and report progress between workstreams.
