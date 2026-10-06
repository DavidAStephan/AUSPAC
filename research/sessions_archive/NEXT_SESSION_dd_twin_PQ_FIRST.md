# ⛔⛔ RUN-TO-COMPLETION DRIVER — REPLICATING PRODUCTION'S IRFs IN THE dd/PF TWIN, **pQ ALONE FIRST**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: read twin_model_object.json's stamp and VERIFY `git hash-object dd_twin/model/consumption_joint.mod` matches it BEFORE anything | repo-head: read `git log -1` at session start (d1e7a1f3 at writing) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**How to invoke, every session, unchanged:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_PQ_FIRST.md"*

> ⛔ **SUPERSEDED by REORDER_RULE_R3** (register §1.-146, 2026-08-24;
> `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/REORDER_RULE_R3.md`). R3 replaced this
> driver's per-step K3 kill and R2 order with cumulative chain+PF-gated steps; P57–P63
> are landed under it (§1.-147..-153). Kept as the record of the R2 order and its traps.

**Supersedes `NEXT_SESSION_dd_twin_NOMINAL_FIRST.md`** (which superseded `…IRF_REPLICATION.md`,
which superseded `…PORT_ORDER.md`). Same goal, same walls, same non-negotiables. The order is
re-derived once more — by **RE-ORDER RULE R2**, from P55's ladder — and three new traps are on the
board.

⛔⛔ **STATUS 2026-08-24 (after P56): ROW 1 AS WRITTEN BELOW WAS RUN AND KILLED AT K3 — read register
§1.-145 and `FINDINGS_P56.md` FIRST.** pQ alone kept every chain and PF wall (PF PHASE-2 2.766e-11,
inflation 96 % of certified) and Check Z went DEFECT 14 → 17. The ladder (`PROBE_P56A.md`) isolates
two mechanisms, both other rows' objects: the `pibar` NETTING needs row 4's wage anchor (N1), the EC
SPEED needs row 3's consumption income object (N3). **The next run is NOT row 1 again** — it needs a
ruling from the principal on FINDINGS_P56 §3 (veto R2 / RE-ORDER R3 / refused speeds-only). If the
principal rules (b) R3, the successor rule is **P57 = consumption income object** (`p52_p53_code.patch`
with `AU_WB_L` re-centred), then **P58 = pQ + wages + the anchor as ONE row** (`p56_code.patch` +
`p55_code.patch`'s wage half + a demeaned `(1−lambda_w)·AU_PIBAR/100` host term, MEASURED against the
GN correction). Write R3 as a rule first. ⚠ `pgrep -x MATLAB` never matches on this machine — the
process is **`MATLAB_maca64`** (§3).

⭑⭑ **RULED 2026-08-24 (the principal: "design the remaining workflow and keep working until you can
replicate production's IRFs"): RE-ORDER RULE R3 IS LIVE** — `REORDER_RULE_R3.md`, register §1.-146.
Steps are cumulative, gated by K1/K2/K4/K6; Check Z is recorded per step and enforced at the END; the
pin and the sealed record do not move until `DEFECT 0`. Step runner: `dd_twin/run_step.sh P5n`
(chain → PF → RB3A → SB → PA → export → equivalence; tokens in `dd_twin/P5n.done`). Order P57 → P58 →
P59 → …, R3 §3.

**Read first: register §1.-146, §1.-145, §1.-144 and §1.-143**, then
`research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/REORDER_RULE_R2.md` and `FINDINGS_P55.md` §2–§5.
Then §1.-142 + `FINDINGS_P54.md` §2–§5 and `REORDER_RULE_R1.md` (⚠ R1's *re-order* stands; its
*mechanism* is refuted by P55's rung L1), and §1.-141 + `FINDINGS_P52.md` §2 (cancelling errors)
and `FINDINGS_P53.md` §2 (cold init).

Standing rulings, unchanged: **§1.-136 FULL FIDELITY FIRST** · **§1.-140(1)** (a difference is
permanent only if it CANNOT be ported; only PD-1/4/5 are permanent) · **no sign is ever licensed** ·
**Check Z is the acceptance wall of every port**.

---

## §0 THE GOAL, IN THE PRINCIPAL'S WORDS, AND THE ONE WALL THAT MEASURES IT

*"a twin model version that replicates the production AUSPAC IRFs (at least for VAR-regime
shocks)"* — and:

```
matlab -batch "run('dd_twin/parity/run_equivalence_battery.m')"   # ~8 min
python3 dd_twin/aux/check_equivalence.py                          # CHECK Z
```

**DONE = `DEFECT 0` on the certificate band B-STRICT** → write
`research/dd_twin_irf_equiv_<date>/EQUIVALENCE_COMPLETE.md` and stop with the certificate-mode token
and the per-block distance-to-certificate list. That certificate is the **re-estimation phase's
admission ticket** — §1.-136's second half.

The pinned state, unchanged since §1.-140 and **not moved by P55** (the tree was restored to HEAD
and Check Z re-verified at exactly this token):

```
EQUIVALENCE (DIAGNOSTIC): INSIDE 4; NEAR 9; ATTRIBUTED-UNPORTED 93 [employment 15, policy 13,
exports 11, imports 10, fiscal 10, ib_nm 9, financial 8, housing 5, wages 5, pQ 4,
consumption-remainder 2, mining 1]; NULL 18; DEFECT 14
```

**Check Z reads FAIL and will keep reading FAIL until the ports land.** That is the honest state,
not a broken guard.

## §0b THE DECISION THIS DRIVER CARRIES, AND WHY — so no session mistakes it for a preference

Three rows have now been attempted and all three were killed: **P52/P53** (consumption income
object, S-4), **P54** (policy, killed by its INPUT block → R1), **P55** (pQ + wages, killed by ONE
coefficient). Each kill was diagnosed rather than merely reported, and the three diagnoses now
converge on a single reading:

> **The twin's forward (m=1 MCE) nominal loop has no anchor in it, and production's coefficients are
> only safe inside equations that carry one.** P54 died porting the policy rule's *sub-unit*
> long-run inflation response into a twin whose price block error-corrected 5× too slowly. P55 died
> porting production's wage-inflation *persistence* without the `pibar_au` anchor term it is the
> complement of. Both crossed the **same wall** — PF PHASE-2's terminal-condition fixed point — and
> the sequence is monotone: sealed 2.633e-11 → P54 1.384e-10 → `lambda_w` at 0.25 1.649e-09 →
> `lambda_w` at 0.4979, seed gone.

**The decision (RE-ORDER RULE R2): land the one thing that is measured to work, and stop bundling
it with the one thing that is measured not to.** P55's ladder rung **L4** — the *complete* price
host — returns the terminal fixed point at **4.425e-16**, five orders inside the wall, on a chain
whose every other wall was green. That is the largest measured, wall-clean step toward the goal that
this project currently owns, and it has now been restored away twice inside a bundle that failed for
an unrelated reason.

So: **row 1 is SPLIT. pQ lands alone (P56). Wages moves to row 4 and gains the anchor term.** The
full derivation, the four measurements it rests on, and the veto instructions are in
`REORDER_RULE_R2.md`. ⚖ **A split is more than a re-order and the principal can veto it** — R2 §4
says exactly what the veto costs.

⭑ **Why this is expected to move the IRFs, stated so it can be falsified.** The four `pQ`-attributed
legs are all `cpi_inflation_qtr_pp` and every one misses on **both** phase and magnitude in the same
direction: the twin's inflation peak arrives 23–38 quarters late and 1.8×–10× too small. P55
measured the mechanism on PARITY 1 even though the equivalence battery was never reached — the
monetary inflation peak moved **−0.042693 %/q @Q28 → −0.097796 %/q @Q18** against certified
−0.0748 @Q5, i.e. **57.1 % → 130.7 %** of certified with the phase 23 quarters earlier. Both misses
moved the predicted way at once, from this port and nothing else.

## §1 THE ORDER — R2's, one seal cycle per row, Check Z the wall

| # | port | why this position (the measurement) | what it must move |
|---|---|---|---|
| **1** ⛔ **RUN AS P56, KILLED AT K3 (§1.-145)** — every wall green, Check Z 14 → 17; needs rows 3 AND 4 to land with it | **pQ ALONE** — host speeds `b0_pQ` 0.2577 / `b1_pQ` 0.3037 / `b2_pQ` −0.076, the cost legs `gamma_ulc_nm` 0.3488 (on a `pibar`-netted regressor) and `gamma_uck_nm` 0.1878 on `diff(AU_RKB_GAP)`. The COMPANION half was already paid at §1.-97/-98. ⚠ **`theta_rer`, `rho_pQ_aux`, `a_pQ_GST` stay S-3** — sized in `DECISION_RULE_P55.md` §4 | R2 §1(1): measured at ladder rung **L4**, terminal fixed point **4.425e-16**, every chain wall green. The only wall-clean configuration this project has measured all session | `pQ` 4 → **0–2** (P55-A, carried forward unscored) — **and it must make row 2 admissible** |
| **2** | **policy** (speeds; `p54_code.patch` re-creates it verbatim) | R2 §1(3): R1's admissibility reason names the **price block only** — the rule reads `AU_PI_GAP`, which is the price host's output, and not the wage block. ⛔ C-3 is FALSE (§1.-142(4)) | `policy` 13 → lower; the 2 `eps_pibar_au` rate DEFECTs. ⚠ predict 13 → 13 ± 2 — most of `eps_s`'s gap is **employment's** |
| **3** | **consumption INCOME OBJECT re-applied** = `p52_p53_code.patch` with `AU_WB_L` RE-CENTRED to its launch value (a constant, no economics — kills the §1.-88 cold-init kick that fired P53's K1) | R1: *"its reason is about rows 1–2 as a PAIR"*, and that pair is now pQ + policy. P52 delivered the phase closure (Q10 = Q10) and the `eps_g` retirement | `eps_g`/C stays retired; `consumption-remainder` 2 → ≤ 1; no unported pin rises |
| **4** | **wages + THE ANCHOR** — `lambda_rw_lvl` → `au_ecm_pac_w`, `lambda_w` → `au_w_pac_L1`, `(1−lambda_w)` → `au_w_prod_sr`, the `kappa_w`-derived `au_w_slack`, **and the new `(1 − lambda_w)·AU_PIBAR/100` host term** | ⬇ moved down by R2 §1(2)/(4): every `wages` ratchet leg is `consumption_pct` and reaches Check Z *through* row 3, and this is the only remaining port with a known kill and an **untested** fix. See §1a | `wages` 5 → 5 ± 2 (P55-B, honest) — the real deliverable is that `lambda_w` = 0.4979 SHIPS |
| 5 | **mining** (companion + speeds + pcom bar/gap split + the mining-capacity state that also pays P52's φ_fo slice) | S-size; owes the income base its mining slice | `mining` 1 → 0; `eps_tot_perm` IB leg |
| 6 | **housing** (companion + speeds + `a_ih_ph`/`a_ih_pnew`) | 4 of the original 14 DEFECTs are dwelling sign flips | `housing` 5 → lower; 4 DEFECTs |
| 7 | **ib_nm** (companion + speeds + `tau_CIT`) | `eps_g`/IB DEFECT | `ib_nm` 9 → lower |
| 8 | **exports + imports** (speeds 7.9×; `w_x_res`/`w_x_ag`; import basis EXCLUDING government consumption) | 5 DEFECTs ride on trade | `exports` 11, `imports` 10 |
| 9 | **employment** (companion + speeds; participation leg) ⚠ predict WALL 6 from ρ (§1.-99 ceiling) | largest ratchet — and P54-B measured it is what makes the policy rate 3.8× too big on `eps_s` | `employment` 15 |
| 10 | **financial/FX** (real `s_gap` with ToT/world-rate/NFA legs; `ibar_us`; production's 10y form) | `eps_wdr`/RER DEFECT; retires the `eps_ibar_us` NULL PORT | `financial` 8 |
| 11 | **fiscal** (C-2 `phi_g = 0` target respec; speeds) | the G share rule leaks into every level object that nets G | `fiscal` 10 |
| — | **belief architecture** (`b_*` copies / insulated VAR) | after the companions exist | tier-3 residue |

**The order may be re-derived again FROM A MEASUREMENT, never from convenience; a re-order is a
RULE** (pre-registered, named in the register, driver table updated in place). R1 and R2 are the
worked examples.

### §1a ROW 1's preconditions — the code already exists, and what must NOT be assumed

- ⭑ **The whole row is written and committed.** `git apply
  research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/p55_code.patch` re-creates P55 verbatim; it is verified
  to apply forward onto HEAD. **Row 1 is that patch MINUS the wage port.** Concretely, after
  applying it: revert the four `set_param_value` targets in `blocks/wages.m`'s `port_w_blk` (leave
  the block estimating natively), and re-word `blocks/wages.mod`'s and `wages.m`'s headers so the
  derivation is stated as **DERIVED AND DEFERRED TO ROW 4**, not as done. ⚠ Check T reads those
  comments as falsifiable claims — a header saying the port landed when it did not is a hard fail.
  The `WAGES BLOCK:` token goes back to `ESTIMATED`.
- ⚠⚠⚠ **L4 IS EVIDENCE, NOT THE ANSWER** (R2 §3). L4 was measured with the **wage mint at PORTED
  wage speeds** (GN 0.0547), because the ladder edited parameters and never re-minted. Row 1's
  configuration has the wage block **fully native, mint included** (GN 0.2202) — a *different*
  model, closer to internally consistent but not the one L4 measured. **Predict PF PHASE-2 PASSES;
  predict no number.** 4.425e-16 specifically is NOT the prediction.
- ⭑⭑ **KEEP THE RE-MINT, IT IS A CORRECTNESS FIX** (§1.-143(5)). `pac.update.expectation` must be
  called **after** `set_param_value`, because h and the growth-neutrality correction are functions of
  the host's own EC and lag coefficients. Without it the block ships an expectation derived from
  coefficients its equation no longer has, and **no wall catches it**. This travels with every
  remaining row, not just this one.
- ⚠ **The `gamma_ulc_nm` leg is a REGRESSOR correction, not only a coefficient.** Production nets
  `pibar_au`; without the netting, 0.3488 injects ≈ +0.2 %/q of permanent inflation — a
  growth-neutrality break, not a port. It is written as **two additive regressors sharing one
  parameter**, never one bracketed regressor (the §1.-73 hard abort, met four times).
- ⚠ **Predict WALL 6 from perceived persistence before running** (§1.-99). P55 measured the verdict
  IDENTICAL and every number moved — the pQ contributions rose ≈ 5–22× and §1.-98's marginal
  `a_pQ_u` row went 1.268e-03 → **2.093e-03**, further *above* the 1e-3 wall. The reason is the
  re-mint: **h scales with the host's EC speed**, which is exactly what P55's rule got wrong while
  getting the verdict right.
- ⚠ **PARITY 2's T7 is the wall most likely to move** — the port cuts the price block's steady-state
  EC gap 5.26×, a LEVEL shift in the baseline `AU_PQ` path. P55 measured T7 −0.00386 → −0.00447,
  inside. Re-measure; do not assume.
- **The three queued hygiene items are inside `p55_code.patch` and are RE-QUEUED for the third
  time**: `parity/monetary_irf.m:460`'s stale `b2_c = −0.0137` bullet (live **0**, CLOSED NEG
  2026-08-18, `au_pac.mod:3925`), the Taylor *"free estimates land on production's"* bullet below
  it, and `blocks/consumption.m`'s self-erasing native archive. Land all three in row 1's seal cycle
  and name the tokens in the register.

### §1b ROW 4's preconditions — read these before writing that rule, not on the day

- ⛔⛔ **THE MEASUREMENT ROW 4 EXISTS TO ANSWER.** `au_w_pac_L1` = `lambda_w` = 0.4979 alone, on the
  complete price port, diverges the PF PHASE-2 **seed**. The ceiling is measured and monotone and
  degrades **through the terminal condition first**: native 4.425e-16 PASS · **0.10 → 4.403e-16
  PASS · 0.25 → 1.649e-09 FAIL (16× over) · 0.4979 → seed gone**. Ceiling in **(0.10, 0.25]**.
- ⭑ **THE HYPOTHESIS TO TEST FIRST** [inferred, NOT yet measured]. Production's curve is a **convex
  combination** — `pi_w = 0.4979*pi_w(-1) + 0.5021*pibar_au + …`, `gamma_w` = 0 — so the lag and the
  anchor are **two halves of one object** and P55 ported only the first. **Port
  `(1 − lambda_w)·AU_PIBAR/100` WITH `lambda_w`, in one pass, and pre-register a ladder that can
  tell the two apart.**
- ⚠ **P55's rule called the anchor "an encoding difference, not a missing leg"** on the grounds that
  the dd form carries it through the target's drift and the minted GN correction, so a host term
  would double-count. **That argument must be MEASURED, not repeated**: §1.-143(5) established the
  GN correction moves with the host's own coefficients (it moved 0.2202 → 0.0547 under this very
  port), so "the GN already supplies it" is a claim about a quantity that changes when you change
  the thing you are testing.
- ⛔ **The passing configurations are REFUSED IN ADVANCE.** `au_w_pac_L1` at 0.10 or 0.25 clears (or
  nearly clears) the wall and is **not shippable**: neither production's 0.4979 nor the twin's
  native −0.0005, but a third number chosen to pass a solver tolerance. R1 §3 verbatim.
- ⭑ **`kappa_w` IS portable — the MAP, not the raw number.** `pv_u_gap` is a linear belief-VAR
  literal (`au_pac.mod:2691`), so `au_w_slack = −kappa_w · pv_coef(b_u_gap) · 1e-4` = −0.001834057,
  which lands at **0.826×** the free NLS estimate. `wages.mod`'s ten-session claim that *"289.8781
  is not a number the twin may borrow"* was right about the number and **wrong about the map**.
- **Still S-3 at row 4, sized:** `lambda_rw` 0.03 (the *derivative* of the EC the twin already
  carries; two encodings, both object changes — see `DECISION_RULE_P55.md` §4(e)) and
  `kappa_spill·share_n_m` 0.007816 (no mining capital stock in the twin).

## §2 THE TEMPLATE PER ROW — P52's, plus what P53, P54 and P55 added

1. **Baseline, verified before anything:** eleven sealed tokens + Check W + guards T/U/V/W/X/Y +
   Check Z at its pinned state + `git hash-object dd_twin/model/consumption_joint.mod` =
   `twin_model_object.json`'s `stamp.mod_sha1` (§1.-139 F-1: it did not match, once).
2. **Pre-register `DECISION_RULE_P5n.md`** (numbering tracks RUNS in order — P52, P53, P54, P55 →
   **the next is P56**) in `research/dd_twin_irf_replication_<date>/`: the block's ratchet number
   AFTER the port, which DEFECT lines it retires, WALL 6's verdict predicted from perceived
   persistence, **a diagnostic ladder that makes a kill isolable in one pass**, and the kill clauses.
   **Never edited after the run.**
   **K3, as P52 wrote it, with P54's accounting definition:** the port is killed if (i) the run
   creates **any DEFECT not on `equivalence_pin.txt`**, or (ii) any block's unported count exceeds
   `pin(block) + (that block's pinned DEFECT lines this run retires)`. ⚠ For rows 1 and 4 the second
   term is **ZERO** — none of the fourteen pinned DEFECTs is attributed to `pQ` or `wages` — so
   clause (ii) reduces to *no block's count may rise above its pin*. State that before the run.
   **No leg may newly become unported, and the PIN MOVES DOWNWARD ONLY.**
3. Read every value from `model_object.json` (`model_facts.py`); tag for Check V; archive natives
   **by re-running them under a `comparator` header, not by reading a regenerated artefact** (§3);
   visible bridges; Zimic-rename live laws; **never a belief-form combo in the LIVE target**.
4. **Re-run the CHAIN** (`matlab -batch "run('dd_twin/run_pilot.m')"`), never a block driver. Then,
   as SEPARATE background jobs: `run_pf_battery` → `run_rb3a_probe` → `run_shock_battery` →
   `run_phase_attribution` → `export_twin_model_object` → `freeze_parity_record.py` → `--seal` →
   Check W → T/V/X/Y → `run_equivalence_battery` → pin DOWNWARD only → Check Z → S02 dims (Check U)
   → register entry naming every changed token.
   ⚠ Each MATLAB run is 6–10 min, they cannot overlap, and a foreground background-task cap is
   10 min — launch each with `nohup … &` and wait with **`until ! pgrep -x MATLAB; do sleep 15; done`**.
   ⚠⚠ **NOT `pgrep -f <runner>`** — see §3.
5. **Kill = stop + diagnose + preserve.** Copy the killed pass's reports to `research/…/p5n_killed/`,
   save the code as a patch (`git diff -- dd_twin documentation`), verify it (⚠ `git apply --check`
   fails against a tree that already has it — use **`git apply --check -R`**, and re-verify forward
   after the restore), restore `dd_twin/` and `documentation/` to HEAD, write `FINDINGS_P5n.md`.
   **Never pin, lower or license off a killed run.** ⭑ **A kill is not a failure — diagnose it with
   a pre-registered probe.** P54's kill re-ordered the plan; **P55's isolated the whole thing to one
   coefficient and measured its ceiling.** A kill you only report is worth a fraction of a kill you
   isolate. The SAME row failing twice **on its own object** → S-4, a ruling; a kill caused by an
   input block that has since been ported is a DIFFERENT run.

## §3 STANDING TRAPS — cumulative; the ⭑⭑NEW ones are P55's and P56's, all live at HEAD

- ⭑⭑⭑ **NEW (P56) — `pgrep -x MATLAB` NEVER MATCHES.** The MATLAB process is named
  **`MATLAB_maca64`**; every wait-loop written as `until ! pgrep -x MATLAB` (this file's §2 step 4 and
  the P55 trap below) exits before the run has started. Use `until ! pgrep -x MATLAB_maca64`.
- ⭑⭑ **NEW (P56) — A PROBE THAT RE-RUNS A BATTERY OVERWRITES EVERY FILE THAT BATTERY WRITES**, not only
  the report you preserved. `equivalence_battery` also writes `equivalence_legs.csv`; a CSV diffed
  after rung N1 was N1's, not the kill's. Preserve every output of a battery before probing on it,
  and parse the preserved REPORT.
- ⭑⭑⭑ **NEW (P56) — A COEFFICIENT CAN BE ONE HALF OF A CROSS-BLOCK OBJECT.** The price host's
  `−gamma_ulc·pibar` netting and the wage host's `(1−lambda_w)·pibar` indexation are one object in
  production; porting the netting into a twin whose wage block has no anchor term flips the sign of
  the inflation response to a target step. Before landing any leg that reads an anchor, a trend or a
  belief state, ask which OTHER block's leg it is the complement of (P54: rule↔price block; P55:
  lag↔anchor; P56: netting↔indexation).

- ⭑⭑⭑ **NEW (P55) — PORTING A PAC HOST'S SPEEDS WITHOUT RE-MINTING SHIPS A WRONG EXPECTATION TERM,
  AND NO WALL CATCHES IT.** In Dynare's PAC, h and the growth-neutrality correction are functions of
  the HOST's own EC and lag coefficients — that is *why* the host is fitted by NLS — so
  `pac.estimate.nls` re-mints h at every draw and the h's on disk afterwards belong to the NATIVE
  fit. Call `pac.update.expectation` **after** the port. Measured on P55's discarded first pass:
  wage GN **0.2202 vs 0.0547 (4×)**, every pQ h ≈ 21 % out. `blocks/consumption.m` always had the
  right order — it has no NLS stage, so the ordering was invisible.
  ⭑ Corollary, useful: **PHASE-2 never reads an h-vector** (the MCE transform replaces the whole
  expectation with `PE = (1−ec)·beta·PE(+1) + ec·ΔTARGET`), so a mint error can only surface in
  PHASE-0 and the backward battery.
- ⭑⭑ **NEW (P55) — A REPORT READ IMMEDIATELY AFTER A RUN CAN BE A COMPLETE-LOOKING *PARTIAL* COPY.**
  The other half of the stale-copy trap below. P55's L3 report read 62 lines with the verdict token
  absent — indistinguishable from an abort — and settled at 222 lines reading PASS. Met again at L4.
  **Check the line count has SETTLED, not only that the file exists and MATLAB has exited.**
- ⭑⭑ **NEW (P55) — `pgrep -f <script>` DEADLOCKS when more than one wait-loop is alive**, because
  each loop's own shell carries the pattern in its own command line, so the loops match each other
  and none ever exits. Two ladder rungs were lost to it. **Use `pgrep -x MATLAB`.**
- ⭑ **NEW (P55) — a probe that hand-writes into a GENERATED file inherits that file's FORMATTING
  contract.** P55's ladder wrote `au_w_prod_sr = 0.2193280550` (a `%.10f` report field) where
  `build_joint_pf` writes `0.219328055`; PF PHASE-0's LEG 1 is a **textual** file-identity check and
  failed on the trailing zero. Numerically identical, textually not.
- ⭑ **NEW (P55) — `blocks/wages.m:48` reads `au_ecm_pac_pq` by PARSING `prices_block_report.txt`**
  (`pval_block`, first `name = [-+]number` match). The `financial.m:41` trap's **second instance**:
  re-laying out a block report silently re-points a live coefficient in a *different* block. Check
  `pval_block` callers before editing any report's layout.
- ⭑⭑⭑ **A probe that edits `simulation/estimation/*/parameter-values.inc` is a SILENT NO-OP for
  every MCE / phase-2 object** (P54). `pf_phase0_probe:64` → `build_joint_pf` aggregates that
  folder; **`pf_phase2_probe:87` → `build_joint_mce()`, which TRANSFORMS
  `dd_twin/model/consumption_joint.mod`** and never reads it. **Edit BOTH sources**, and treat a
  4-significant-figure-identical result as a broken probe, never as a finding.
- ⭑⭑ **The P48 "ARCHIVED NATIVE" template SELF-ERASES and will FAIL Check V** — it reads the
  superseded value out of `dd_twin/aux/twin_model_object.json`, which the seal cycle **re-exports at
  the end of every cycle**. Fix: re-run the native estimate every cycle and print it under a header
  containing the word **`comparator`** (`HEADER_RULES` classifies it to nothing). ⚠ And keep value
  lines ADJACENT to their header: any prose line carrying a trigger word moves the mode.
- ⭑ **A report read immediately after a run can be a COMPLETE, STALE pre-run copy** (P54). **Cross-check
  every headline number against the run log**, not only the report.
- ⚠⚠⚠ **Two wrong things can cancel into the right sign** (P52). Before porting an object that
  REPLACES a channel, measure what that channel was masking.
- ⚠⚠ **Two `diff(log())` terms combined in ONE PAC-host regressor crash the preprocessor** (§1.-73,
  met FOUR times) — write two additive regressors, or a declared **mean-zero / re-centred** variable
  (a level auxiliary at −5.7 with a zero cold-init kicks the host; P53's K1, the §1.-88 class).
- ⚠⚠ **The stage-1 harness's consumption-input list** (`equivalence_battery.m`,
  `case 'consumption_pct'`) is a CONSUMER of the block's inputs. Once row 3 makes G an input of the
  consumption target, that list is stale by construction — amend it in a pre-registered rule BEFORE
  the run, never after a verdict.
- ⚠ **A stale producer silences every consumer that reads it** (§1.-139 F-2).
- ⚠ **Porting a comparison drops its exceptions** — when restating a rule, diff its exception list.
- ⚠ Twin dims move with preprocessor auxiliaries: predict the endo count from the **ENCODING**, not
  the economics. P55 predicted 132 → 133 from one unlagged `diff()` and measured 133.
- ⚠ `eps_pibar_au`'s certified policy-rate path crosses zero three times; its peak-sign verdict is
  fragile. Recorded; do **NOT** soften the wall for it.
- ⚠ Business investment is ONE certified column over TWO twin blocks: ratchet key `ib_nm`, except
  `mining` on `eps_tot_perm`.
- ⚠ MATLAB exit 137 / "fatal error" at teardown is the known segfault (§1.-66) — judge by report
  tokens only. Never `run()` twin scripts from the wrong CWD; the chain is the unit of re-run.

## §4 NON-NEGOTIABLES

1. **No wall widened, no band moved, no sign licensed** to make a block pass. Gate walls BLOCK;
   comparator bands are WARNINGS that oblige re-verification and disclosure, never tuning
   (ruled 2026-08-18).
2. **Production is not edited and not re-run for IRFs**; the CSVs are its output (anchor `81152876…`).
3. **Pre-register every rule before its run**; a kill clause kills on the symptom.
4. **The sealed record moves only under the seal protocol** — unseal with the REASON written into
   `MANIFEST.txt`, re-export the twin object, re-freeze, re-seal, Check W PASS.
5. **Halts:** unregistered token move (S-1); needing to edit production (S-2); a stage needing new
   economics (S-3 — size it, record it, move on); the same stage failing twice on its own object
   (S-4 — a ruling).
6. **Nothing is committed unless the principal asks.** Report the dirty tree.

## §5 OPEN ASKS FOR THE PRINCIPAL — carry these forward until answered

- ⚖⚖ **P56 REVERSES R2's SPLIT BY MEASUREMENT (§1.-145(4), `FINDINGS_P56.md` §3).** pQ alone cannot land:
  N1 says its netting needs the wage anchor (row 4), N3 says its EC speed needs the consumption income
  object (row 3). Rule on (a) veto R2 / **(b) RE-ORDER R3: income object → pQ+wages+anchor → policy**
  (recommended) / (c) refused. Not enacted without you — it is the second ruling on the same split.

- ⚖ **R2 SPLITS a row, which no rule has done before.** `REORDER_RULE_R2.md` §4 states the veto and
  its cost: keeping row 1 whole means a kill on the *untested* anchor term also loses the measured
  pQ half for a third time; splitting costs one extra seal cycle. **Taken, and flagged.**
- ⛔ **The ruled ledger's C-3 rests on a premise that is FALSE against the compiled model**
  (§1.-142(4), `FINDINGS_P54.md` §4). It asserts *"production's **exogenous** `pibar_au`"*;
  `pibar_au` is **ENDOGENOUS** (`au_pac.mod:2335`) and the twin's `AU_PIBAR` is that law term for
  term at the same three constants. `UP-policy-pibar` licenses tiers 2,3 on **every** `eps_pibar_au`
  leg on that basis. The exact edit is written out in `FINDINGS_P54.md` §4; withdrawing the licence
  makes Check Z *stricter*, which is the safe direction. **The ledger is RULED and has NOT been
  touched. Do not make the edit without the principal.**
- ⚠ Three hygiene items are inside `p55_code.patch` and have now been re-queued three times
  (`monetary_irf.m:460`'s `b2_c` bullet, the Taylor bullet, `consumption.m`'s self-erasing archive).
  They land in row 1's seal cycle **if it survives**.

## §6 LOOP PROTOCOL

Verify baseline → pre-register → **ONE row** → chain → seal cycle → equivalence + Check Z → record
(register entry naming every changed token, **this file's §1 table in place**, memory) → re-invoke.
On `DEFECT 0`: write `EQUIVALENCE_COMPLETE.md` and stop with the certificate-mode token and the
per-block distance-to-certificate list.
