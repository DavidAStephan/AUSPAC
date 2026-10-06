# ⛔⛔ SUPERSEDED — RUN-TO-COMPLETION DRIVER, nominal block FIRST (the order that was tried at P55)

> ⛔ **THIS DRIVER IS SUPERSEDED by `research/sessions_archive/NEXT_SESSION_dd_twin_PQ_FIRST.md`** (2026-08-24,
> register §1.-144, **RE-ORDER RULE R2**). It is kept as the record of the order that was tried and
> why it moved: its row 1 ran as **P55**, kept every chain wall, and was killed at K1 — and the
> pre-registered ladder isolated the whole kill to ONE coefficient, `au_w_pac_L1` = production's
> `lambda_w` = 0.4979, while the **entire price half passed at 4.425e-16**. R2 therefore SPLITS this
> row: pQ lands alone, wages moves behind policy and consumption and gains the anchor term. ⚠ R1's
> *re-order* stands; R1's *mechanism* — which named `au_ecm_pac_pq` as the suspect — is refuted by
> P55's rung L1. **Do not invoke this file.**


<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: read twin_model_object.json's stamp and VERIFY `git hash-object dd_twin/model/consumption_joint.mod` matches it BEFORE anything | repo-head: read `git log -1` at session start (ff961077 at writing) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**How to invoke, every session, unchanged:**

> *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_NOMINAL_FIRST.md"*

**Supersedes `NEXT_SESSION_dd_twin_IRF_REPLICATION.md`** (which superseded
`NEXT_SESSION_dd_twin_PORT_ORDER.md`). Same goal, same walls, same non-negotiables — the ORDER is
re-derived and the trap list keeps growing. **Read first: register §1.-143**, then
`research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/FINDINGS_P55.md` §2–§4 and `PROBE_P55A.md`'s two
amendments — P55 ran row 1, kept every chain wall, was killed at K1, and its ladder isolates the
whole kill to ONE coefficient. Then §1.-142 + `FINDINGS_P54.md` §2–§5 and `REORDER_RULE_R1.md`
(⚠ R1's *mechanism* is refuted by P55's rung L1; its re-order is not), and §1.-141 +
`FINDINGS_P52.md` §2 (cancelling errors) and `FINDINGS_P53.md` §2 (cold init).

Standing rulings, unchanged: **§1.-136 FULL FIDELITY FIRST** (port companions AND speeds;
re-estimate LATER, against the recreated baseline) · **§1.-140(1)** (a difference is permanent only
if it CANNOT be ported; only PD-1/4/5 are permanent) · **no sign is ever licensed** · **Check Z is
the acceptance wall of every port**.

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

Today's pinned state (unchanged since §1.-140; repo-head `2013b0c3`, and **P55 did not move it** —
the tree was restored to HEAD and Check Z re-verified at exactly this token):

```
EQUIVALENCE (DIAGNOSTIC): INSIDE 4; NEAR 9; ATTRIBUTED-UNPORTED 93 [employment 15, policy 13,
exports 11, imports 10, fiscal 10, ib_nm 9, financial 8, housing 5, wages 5, pQ 4,
consumption-remainder 2, mining 1]; NULL 18; DEFECT 14
```

**Check Z reads FAIL and will keep reading FAIL until the ports land.** That is the honest state,
not a broken guard.

## §0b WHERE THE PLAN CAME FROM — so no session mistakes it for a preference

The principal delegated *"continue the journey to recreate the production IRFs in the twin"*
(§1.-141(5), recommendation (A)). Its first row — **policy** — ran as **P54**, landed exactly, kept
every chain wall, and was **killed at K1 by one number**. The kill was diagnosed by a pre-registered
probe and produced **RE-ORDER RULE R1**, which is what §1 below executes. The measurement:

| configuration | PF PHASE-2 terminal fixed point, `relres` | verdict (wall 1e-10) |
|---|---|---|
| all three Taylor speeds NATIVE (sealed baseline) | 2.633e-11 | PASS |
| `rho` + `beta_u` PORTED, `alpha` NATIVE (probe A2) | 5.424e-11 | PASS |
| all three PORTED (P54) | **1.384e-10** | ⛔ FAIL |

The rule cannot carry production's **sub-unit** long-run inflation response (`alpha_i_live` 0.3001)
while the price block it READS is native and error-corrects 5× slower (`au_ecm_pac_pq` 0.0490883085
vs `b0_pQ` 0.2577). **The rule and the block it reads are ONE object.** So the nominal block goes
first. The policy port itself is correct, written, and re-creatable:
`git apply research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/p54_code.patch`.

## §1 THE ORDER — R1's, one seal cycle per row, Check Z the wall

| # | port | why this position (the measurement) | what it must move |
|---|---|---|---|
| **1** | **pQ + wages** — ⛔ **RAN AS P55 AND WAS KILLED AT K1** (register §1.-143). ⭑ **The pQ HALF IS DONE**: the whole price host — `b0_pQ` 0.2577 / `b1_pQ` 0.3037 / `b2_pQ` −0.076 / `gamma_ulc_nm` 0.3488 (on a `pibar`-netted regressor) / `gamma_uck_nm` 0.1878 on `diff(AU_RKB_GAP)` — passes at **4.425e-16**, five orders inside the PF wall, with every chain wall green (ladder rung L4). The companion half was already paid at §1.-97/-98. **What is left is WAGES**, and the kill isolates it to ONE coefficient: `lambda_w` 0.4979 → `au_w_pac_L1`, **ported without the `(1 − lambda_w)·pibar_au` anchor it is the complement of** — see §1a | R1's reason stands; ⛔ **R1's MECHANISM IS REFUTED** — it named `au_ecm_pac_pq` 0.0491 → 0.2577 as the suspect and that passes alone at 4.779e-16 | `pQ` 4, `wages` 5 — **and it must make row 2 admissible** |
| **2** | **policy** (speeds; `p54_code.patch` re-creates it verbatim) | ⬇ moved down by R1; killed by its INPUT block, not by its own object. The activity leg was VERIFIED already exactly production's; ⛔ C-3 is FALSE (§1.-142(4)) | `policy` 13 → lower; the 2 `eps_pibar_au` rate DEFECTs. ⚠ predict 13 → 13 ± 2, not 13 → low — most of `eps_s`'s gap is **employment's** |
| **3** | **consumption INCOME OBJECT re-applied** = `p52_p53_code.patch` with `AU_WB_L` RE-CENTRED to its launch value (a constant, no economics — kills the §1.-88 cold-init kick that fired P53's K1) | P52 delivered the phase closure (Q10 = Q10) and the `eps_g` retirement; re-applied once its mask is gone. Pre-register that P52's five DEFECTs do NOT reappear; if any does, that is a NEW measurement about rows 1–2, not a licence | `eps_g`/C stays retired; `consumption-remainder` 2 → ≤ 1; no unported pin rises |
| 4 | **mining** (companion + speeds + pcom bar/gap split + the mining-capacity state that also pays P52's φ_fo slice) | S-size; owes the income base its mining slice | `mining` 1 → 0; `eps_tot_perm` IB leg |
| 5 | **housing** (companion + speeds + `a_ih_ph`/`a_ih_pnew`) | 4 of the original 14 DEFECTs are dwelling sign flips | `housing` 5 → lower; 4 DEFECTs |
| 6 | **ib_nm** (companion + speeds + `tau_CIT`) | `eps_g`/IB DEFECT | `ib_nm` 9 → lower |
| 7 | **exports + imports** (speeds 7.9×; `w_x_res`/`w_x_ag`; import basis EXCLUDING government consumption) | 5 DEFECTs ride on trade | `exports` 11, `imports` 10 |
| 8 | **employment** (companion + speeds; participation leg) ⚠ predict WALL 6 from ρ (§1.-99 ceiling) | largest ratchet — and P54-B measured it is what makes the policy rate 3.8× too big on `eps_s` | `employment` 15 |
| 9 | **financial/FX** (real `s_gap` with ToT/world-rate/NFA legs; `ibar_us`; production's 10y form) | `eps_wdr`/RER DEFECT; retires the `eps_ibar_us` NULL PORT | `financial` 8 |
| 10 | **fiscal** (C-2 `phi_g = 0` target respec; speeds) | the G share rule leaks into every level object that nets G | `fiscal` 10 |
| — | **belief architecture** (`b_*` copies / insulated VAR) | after the companions exist | tier-3 residue |

**The order may be re-derived again FROM A MEASUREMENT, never from convenience; a re-order is a
RULE** (pre-registered, named in the register, driver table updated in place). R1 is the worked
example.

### §1a Row 1's own preconditions — read these before writing the rule

- ⭑ **`AU_PIW_GAP` IS PAID** (§1.-138, P50): its realized law is
  `100·(dlogW − dPROD_TR) − AU_PIBAR`, Check X PASS. **The pQ companion port is UNBLOCKED** — that
  was the one standing blocker (a 17.8 % loading on a driverless state, the §1.-125 failure mode).
- ⛔⛔ **P55's MEASUREMENT, and it is the successor rule's whole agenda.** `lambda_w` = 0.4979 alone,
  on top of the complete price port, diverges the PF PHASE-2 **seed** (`relres Inf`). The ceiling is
  measured and monotone, and it degrades **through the terminal condition first** — the same object
  P54 died on: **native 4.425e-16 PASS · 0.10 → 4.403e-16 PASS · 0.25 → 1.649e-09 FAIL (16× over) ·
  0.4979 → seed gone.** The twin's ceiling on wage-inflation persistence is in **(0.10, 0.25]**.
  ⛔ **Neither 0.10 nor 0.25 is shippable** (R1 §3 verbatim: a third number nobody estimated).
  ⭑ THE HYPOTHESIS TO TEST FIRST [inferred, not yet measured]: production's curve carries a **convex
  combination** — `pi_w = 0.4979*pi_w(-1) + 0.5021*pibar_au + …`, `gamma_w` = 0 — so the lag and the
  anchor are **two halves of one object**, and P55 ported only the first. **Port
  `(1 − lambda_w)·AU_PIBAR/100` WITH `lambda_w`.** ⚠ P55's rule called the anchor "an encoding
  difference, not a missing leg" on the grounds that the minted GN correction supplies it — that
  argument must now be **MEASURED**, because §1.-143(5) established the GN moves with the host's own
  coefficients (it moved 0.2202 → 0.0547 under this very port).
- ⭑⭑ **RE-MINT AFTER PORTING A PAC HOST — this is a CORRECTNESS fix, not hygiene** (§1.-143(5)).
  In Dynare's PAC the h-vector *and* the growth-neutrality correction are functions of the host's own
  EC and lag coefficients, so `pac.estimate.nls` leaves them belonging to the NATIVE fit. Call
  `pac.update.expectation` **after** `set_param_value`, as `blocks/consumption.m` always has. Nothing
  in the battery catches the omission. The fix for `prices.m`/`wages.m` is in `p55_code.patch`.
- ⭑ **`kappa_w` IS PORTABLE — the map, not the raw number** (§1.-143(1)): `pv_u_gap` is a linear
  belief-VAR literal (`au_pac.mod:2691`), so
  `au_w_slack = −kappa_w · pv_coef(b_u_gap) · 1e-4` = −0.001834057, **0.826×** the free estimate.
  `wages.mod`'s "289.8781 is not a number the twin may borrow" was right about the number, wrong
  about the map.
- ⚠⚠ **WAGES IS NOT A SPEEDS COPY — DERIVE THE OBJECT.** Production's wage block is a **Phillips
  curve**, not a PAC block: `pi_w = lambda_w·pi_w(-1) + gamma_w·pi_c − kappa_w·pv_u_gap +
  (1−lambda_w−gamma_w)·pibar_au + (1−lambda_w)·dln_prod + kappa_spill·share_n_m·(…) −
  lambda_rw·rw_gap(-1) − lambda_rw_lvl·ln_rw_level(-1) + eps_w` (`au_pac.mod:2705`; `lambda_w`
  0.4979, `gamma_w` **0**, `kappa_w` 289.8781, `lambda_rw` 0.03, `lambda_rw_lvl` 0.055,
  `kappa_spill` 0.3908). The twin's wage block is a **PAC** block (`au_ecm_pac_w` 0.0662229054,
  `au_w_prod_sr` 0.2193280550, `au_w_slack` −0.0022195593, homogeneity imposed at 1). The ledger's
  *"speeds-only port"* is a **mapping claim, not a parameter list** — derive the map from the
  compiled model and state it, or size it and record it (S-3). `lambda_rw_lvl = 0.055` and
  `kappa_w = 289.8781` are CLOSED items (register §5) — do not re-litigate them, port them.
- ⚠ **`a_pQ_GST` = 0.05 is NOT CONSTRUCTIBLE** — there is no GST or tax-rate series in
  `data/manual_data_quarterly.csv` or `dd_twin/data/build_dbase.m` (both checked at §1.-73). A
  disclosed absence of the `a_ih_ph`/`a_ih_pnew` class; do not invent a proxy.
- ⚠ **Predict WALL 6 from the companion's PERCEIVED persistence BEFORE running** (§1.-99: the
  ceiling for a kind-ll component is ≈0.98; 0.9775 was fine, 0.9863 was not). The pQ composite
  already carries FOUR kind-ll components.
- ⚠ **`au_ecm_pac_pq` 0.0491 → 0.2577 is a 5.2× FASTER error correction on the D3 near-unit-root
  loop.** P54 made `pf_phase2_probe`'s terminal fixed point a known-sensitive instrument for exactly
  this block — that is a gain, not a cost. Expect the PF walls to bind again and read them first.
- **R1's pre-registered prediction, STILL TO BE SCORED** (row 1 has not landed): once it does,
  re-applying `p54_code.patch` returns the terminal fixed point **inside 1e-10**. If it does not,
  that is a NEW measurement about the pQ port — **not** a licence to widen the wall or to ship the
  half-port. ⭑ P55 makes it more likely: the pQ port alone moves the terminal fixed point from the
  sealed 2.633e-11 to **4.425e-16**, five orders of headroom where P54 had 3.8×.
- ⛔ **The half-port that PASSES is refused in advance** (R1 §3): `rho`+`beta_u` ported with `alpha`
  native clears the wall at 5.424e-11 and **must never be shipped**. It is neither model's rule and
  is worse economics than either. A configuration that passes because two errors were left in place
  is P52's cancelling-errors finding restated.

## §2 THE TEMPLATE PER ROW — P52's, plus what P53 and P54 added

1. **Baseline, verified before anything:** eleven sealed tokens + Check W + guards T/U/V/W/X/Y +
   Check Z at its pinned state + `git hash-object dd_twin/model/consumption_joint.mod` =
   `twin_model_object.json`'s `stamp.mod_sha1` (§1.-139 F-1: it did not match, once).
2. **Pre-register `DECISION_RULE_P5n.md`** (numbering tracks RUNS in order — P52, P53, P54, P55 → **the
   next is P56**) in `research/dd_twin_irf_replication_<date>/`: the block's ratchet number AFTER the
   port, which DEFECT lines it retires, WALL 6's verdict predicted from perceived persistence, and
   the kill clauses. **Never edited after the run.**
   **K3, as P52 wrote it, with P54's pre-registered accounting definition** (unused so far — P54
   never reached the battery): the port is killed if (i) the run creates **any DEFECT not on
   `equivalence_pin.txt`**, or (ii) any block's unported count exceeds
   `pin(block) + (that block's pinned DEFECT lines this run retires)`. Clause (ii) is a
   *definition*, not a widening: a DEFECT line and an unported line are the same leg in two states
   and DEFECT is the strictly worse one, so a DEFECT→ATTRIBUTED move within a block is not a "rise".
   **No leg may newly become unported, and the PIN MOVES DOWNWARD ONLY** — a raw count above its pin
   is reported as-is, never written in.
3. Read every value from `model_object.json` (`model_facts.py`); tag for Check V; archive natives
   **by re-running them, not by reading a regenerated artefact** (§3); visible bridges; Zimic-rename
   live laws; **never a belief-form combo in the LIVE target** (§1.-137(2)).
4. **Re-run the CHAIN** (`matlab -batch "run('dd_twin/run_pilot.m')"`), never a block driver — a
   block's consumers run downstream of it (`financial.m` derives the 10y EH weights from
   `au_taylor_rho`; the price block feeds the rule). Then, as SEPARATE background jobs:
   `run_pf_battery` → `run_rb3a_probe` → `run_shock_battery` → `run_phase_attribution` →
   `export_twin_model_object` → `freeze_parity_record.py` → `--seal` → Check W → T/V/X/Y →
   `run_equivalence_battery` → pin DOWNWARD only → Check Z → S02 dims (Check U) → register entry
   naming every changed token.
   ⚠ Each MATLAB run is 6–10 min, they cannot overlap, and a foreground background-task cap is
   10 min — launch each with `nohup … &` and wait on `until ! pgrep -f <runner>; do sleep 20; done`.
5. **Kill = stop + diagnose + preserve.** Copy the killed pass's reports to
   `research/…/p5n_killed/`, save the code as a patch (`git diff -- dd_twin documentation`), verify
   the patch applies (`git apply --check`), restore `dd_twin/` and `documentation/` to HEAD, write
   `FINDINGS_P5n.md`. **Never pin, lower or license off a killed run.** ⭑ **A kill is not a
   failure — diagnose it with a pre-registered probe.** P54's kill produced the measurement that
   re-ordered the whole plan; a kill you only report is worth a fraction of a kill you isolate.
   The SAME row failing twice **on its own object** → S-4, a ruling; a kill caused by an input block
   that has since been ported is a DIFFERENT run (stated so the S-4 count is not argued afterwards).

## §3 STANDING TRAPS — cumulative; the ⭑⭑NEW ones are P55's and P54's, all live at HEAD

- ⭑⭑⭑ **NEW (P55) — PORTING A PAC HOST'S SPEEDS WITHOUT RE-MINTING SHIPS A WRONG EXPECTATION TERM,
  AND NO WALL CATCHES IT.** In Dynare's PAC, h and the growth-neutrality correction are functions of
  the HOST's own EC and lag coefficients — that is why the host is fitted by NLS — so
  `pac.estimate.nls` re-mints h at every draw and the h's on disk afterwards belong to the NATIVE
  fit. Overwrite the speeds without calling `pac.update.expectation` again and the block ships an
  expectation derived from coefficients its equation no longer has. Measured on P55's discarded
  first pass: wage GN **0.2202 vs 0.0547 (4×)**, every pQ h ≈ 21 % out. `blocks/consumption.m` has
  the right order and always did — it has no NLS stage, so the ordering was invisible.
  ⭑ Corollary, useful: **PHASE-2 never reads an h-vector** (the MCE transform replaces the whole
  expectation with `PE = (1−ec)·beta·PE(+1) + ec·ΔTARGET`), so a mint error can only show up in
  PHASE-0 and the backward battery.
- ⭑⭑ **NEW (P55) — A REPORT READ IMMEDIATELY AFTER A RUN CAN BE A COMPLETE-LOOKING *PARTIAL* COPY.**
  The other half of the stale-copy trap below. P55's L3 report read 62 lines with the verdict token
  absent — indistinguishable from an abort — and settled at 222 lines reading PASS. Met again at L4.
  **Check the line count has SETTLED, not only that the file exists and MATLAB has exited.**
- ⭑⭑ **NEW (P55) — `pgrep -f <script>` DEADLOCKS when more than one wait-loop is alive**, because
  each loop's own shell carries the pattern in its own command line, so the loops match each other
  and none ever exits. §2 step 4 below *instructs* `until ! pgrep -f <runner>`; that is only safe
  **one loop at a time**. Use `pgrep -x MATLAB`.
- ⭑ **NEW (P55) — a probe that hand-writes into a GENERATED file inherits that file's FORMATTING
  contract.** P55's ladder wrote `au_w_prod_sr = 0.2193280550` (a `%.10f` report field) where
  `build_joint_pf` writes `0.219328055`; PF PHASE-0's LEG 1 is a **textual** file-identity check and
  failed on the trailing zero. Numerically identical, textually not.
- ⭑ **NEW (P55) — `blocks/wages.m:48` reads `au_ecm_pac_pq` by PARSING `prices_block_report.txt`**
  (`pval_block`, first `name = [-+]number` match). This is the `financial.m:41` trap's **second
  instance**: re-laying out a block report silently re-points a live coefficient in another block.

- ⭑⭑⭑ **NEW — a probe that edits `simulation/estimation/*/parameter-values.inc` is a SILENT NO-OP
  for every MCE / phase-2 object.** `pf_phase0_probe:64` → `build_joint_pf`, which aggregates that
  folder; **`pf_phase2_probe:87` → `build_joint_mce()`, which TRANSFORMS
  `dd_twin/model/consumption_joint.mod`** and never reads it. P54's probe came back **bit-identical
  in every digit** to the thing it was trying to change — *that* is the tell. Edit **both** sources,
  and treat a 4-significant-figure-identical result as a broken probe, never as a finding.
- ⭑⭑ **NEW — the P48 "ARCHIVED NATIVE" template SELF-ERASES and will FAIL Check V.** It reads the
  superseded value out of `dd_twin/aux/twin_model_object.json`, which the seal cycle **re-exports at
  the end of every cycle** — so next run's "archive" is the PORTED value. Already true in
  `blocks/consumption_block_report.txt` (ARCHIVED NATIVE `au_ecm_pac_consumption` +0.2006000000 is
  byte-identical to its PORTED +0.2006000000 — inert only because they coincide). `check_provenance.py`
  compares **every** tagged value line against the live value, so a classified archive line carrying
  a superseded number is a hard FAIL. **Fix: re-run the native estimate every cycle and print it
  under a header containing the word `comparator`** (`HEADER_RULES` classifies it to nothing) — an
  estimate re-derived from data cannot go stale. `blocks/policy.m` in `p54_code.patch` is the worked
  pattern; **consumption is still unfixed** (one-line change, take it in the next seal cycle).
- ⭑⭑ **NEW — a report read immediately after a run can be a COMPLETE, STALE pre-run copy.** PARITY
  1's consumption peak read as the baseline −0.985902 @Q18 moments after the chain returned; the
  chain's own stdout and the preserved report both say **−0.931477 @Q17**. The "judge by tokens
  after it settles" rule covers *truncated* files; this one looks entirely trustworthy. **Cross-check
  every headline number against the run log**, not only the report.
- ⭑ **NEW — `blocks/financial.m:41` reads `au_taylor_rho` by PARSING the policy block report**
  (`pval_block`, first `name\s*=\s*number` match). Re-laying-out a block report silently re-points a
  live coefficient. Check `pval_block` callers before editing any report's layout.
- ⚠⚠⚠ **Two wrong things can cancel into the right sign** (P52). Before porting an object that
  REPLACES a channel, measure what that channel was masking. P54 is the same lesson on the nominal
  side: the twin's oversized inflation response was masking an under-damped price block.
- ⚠⚠ **Two `diff()` terms in a PAC host crash the preprocessor** (§1.-73, met FOUR times); an inline
  `diff(log(X(-1)/exp(Y(-1))))` spawns a unary-op auxiliary the PF seed returns `Inf` on. Use a
  DECLARED variable — **and a mean-zero / re-centred one**: a level auxiliary at −5.7 with a zero
  cold-init kicks the host by coefficient × 5.7 (P53's K1, the §1.-88 class).
- ⚠⚠ **The stage-1 harness's consumption-input list** (`equivalence_battery.m`,
  `case 'consumption_pct'`: gdp / u_gap / policy rate / cpi) is a CONSUMER of the block's inputs.
  Once row 3 makes G an input of the consumption target, that list is stale by construction — amend
  it in a pre-registered rule BEFORE the run, never after a verdict.
- ⚠ **A stale producer silences every consumer that reads it** (§1.-139 F-2: the twin object was
  exported on a pre-port compile and Checks I and U both passed on the wrong dims).
- ⚠ **Porting a comparison drops its exceptions** — when restating a rule, diff its exception list.
- ⚠ Twin dims move with preprocessor auxiliaries (a lagged `diff` adds two): predict the endo count
  from the ENCODING, not from the economics; Check U reads S02's numbers.
- ⚠ `eps_pibar_au`'s certified policy-rate path crosses zero three times; its peak-sign verdict is
  fragile. Recorded; do **NOT** soften the wall for it.
- ⚠ Business investment is ONE certified column over TWO twin blocks: ratchet key `ib_nm`, except
  `mining` on `eps_tot_perm`. The GDP decomposition uses launch-quarter TWIN shares on both sides.
- ⚠ MATLAB exit 137 / "fatal error" at teardown is the known segfault (§1.-66) — judge by report
  tokens only. Never `run()` twin scripts from the wrong CWD; the chain is the unit of re-run.

## §4 NON-NEGOTIABLES

1. **No wall widened, no band moved, no sign licensed** to make a block pass. Gate walls BLOCK
   (a script computes a pass/fail flag from them); comparator bands are WARNINGS that oblige
   re-verification and disclosure, never tuning (ruled 2026-08-18).
2. **Production is not edited and not re-run for IRFs**; the CSVs are its output (anchor `81152876…`).
3. **Pre-register every rule before its run**; a kill clause kills on the symptom.
4. **The sealed record moves only under the seal protocol** — unseal with the REASON written into
   `MANIFEST.txt`, re-export the twin object, re-freeze, re-seal, Check W PASS.
5. **Halts:** unregistered token move (S-1); needing to edit production (S-2); a stage needing new
   economics (S-3 — size it, record it, move on); the same stage failing twice on its own object
   (S-4 — a ruling).
6. **Nothing is committed unless the principal asks.** Report the dirty tree.

## §5 OPEN ASKS FOR THE PRINCIPAL — carry these forward until answered

- ⛔ **The ruled ledger's C-3 rests on a premise that is FALSE against the compiled model**
  (§1.-142(4), `FINDINGS_P54.md` §4). It asserts *"production's **exogenous** `pibar_au`"*;
  `pibar_au` is **ENDOGENOUS** (`au_pac.mod:2335`) and the twin's `AU_PIBAR` is that law term for
  term at the same three constants, indexing to the same object. `UP-policy-pibar` licenses tiers
  2,3 on **every** `eps_pibar_au` leg on that basis. **The ledger is RULED and has NOT been touched.**
  The exact edit is written out in `FINDINGS_P54.md` §4; withdrawing the licence makes Check Z
  *stricter*, which is the safe direction. **Do not make it without the principal.**
- ⚠ Queued, needs a seal cycle that survives (it was inside `p54_code.patch` and was restored away):
  `parity/monetary_irf.m:460`'s stale `b2_c = −0.0137` bullet (live **0**, CLOSED NEG 2026-08-18,
  `au_pac.mod:3925`) and the bullet below it claiming the Taylor rule's *"free estimates land on
  production's"*. Land both in row 1's seal cycle and name the token in the register.
- ⚠ `blocks/consumption.m`'s self-erasing native archive (§3) — a one-line fix, no numbers move.
  ⭑ Written at P55 and **re-queued** with the two `monetary_irf.m` bullets, because the tree was
  restored again; all three are in `p55_code.patch`, as is the re-mint correctness fix.
- ⚖ **P55's successor decision, for the principal** (§1.-143(8)): the pQ half of row 1 is measured
  DONE at ladder rung L4 (4.425e-16, every chain wall green). **Splitting row 1 so pQ lands on its
  own, with wages deferred to P56, is a legitimate option** — ⚠ it would ship a PARTIAL row, which
  this driver has not done before, so it is named here rather than taken.

## §6 LOOP PROTOCOL

Verify baseline → pre-register → **ONE row** → chain → seal cycle → equivalence + Check Z → record
(register entry naming every changed token, **this file's §1 table in place**, memory) → re-invoke.
On `DEFECT 0`: write `EQUIVALENCE_COMPLETE.md` and stop with the certificate-mode token and the
per-block distance-to-certificate list.
