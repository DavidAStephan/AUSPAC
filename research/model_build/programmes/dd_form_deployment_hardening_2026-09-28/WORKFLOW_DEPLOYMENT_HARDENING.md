<!-- model-sha1: 24eb6e0ba45dc3da2206a00c83f3dfb3bfcda803 | repo-head: acc86bda | consumption_joint.mod md5: c8b1c29030c9 | record battery: L163A (NO KILL, guards 25/25) | written: 2026-09-28 -->
# WORKFLOW: dd-form model deployment hardening (phases DH0–DH7)

**What this is.** The implementable workflow for the five items named in the 2026-09-28 readiness assessment of the dd-form model
(register §1.-668 is the record it was read on). It is written to be executed by a session under the standing conventions of
`research/model_build/programmes/dd_form_production_workflow_2026-09-25/WORKFLOW_TO_PRODUCTION_2026-09-25.md` and the linearisation programme
(`research/model_build/programmes/nonlinear_scope_2026-09-26/`): a spec, a pre-registration, an apply script, a mini per row, a battery per phase, hand acts,
a register entry and a ledger row, and the human commits.

**The five items, mapped to phases (the numbering in the assessment is kept as the item label; the phase order is not the item order,
for reasons given in §1.3):**

| item (assessment) | phase | kind | model change? | battery |
|---|---|---|---|---|
| 1. Re-run the rebase calibration on the record and re-check the baseline gaps | **DH1** | closure input + measurement | no equation change; a baseline input changes | phase battery (it moves every leg's baseline) |
| 3. Decide and document the belief-layer convention for conditional scenarios | **DH2** | instrument + ruling | no | none (guards only) |
| 4. Address the Okun over-response (labour hoarding) | **DH3** | structural design | yes | phase battery |
| 2a. Fix or scope out the fiscal price channel (eps_g → CPI sign) | **DH4** | measurement, then a ruling and possibly a calibration | maybe | phase battery if a value moves |
| 2b. Fix or scope out the ToT → consumption sign | **DH5** | structural design | yes | phase battery |
| 5. Wrap the forecast-mode tool as a stable scenario script; add the twin's own uncertainty bands | **DH6** | tooling | no | none (guards + new controls) |
| — | **DH7** | close-out: battery of record, hand acts, Amendment 2 to the declaration, RDP §11 | — | record battery |

**Invocation for a new session:** *"read and implement research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/WORKFLOW_DEPLOYMENT_HARDENING.md,
starting at the first ledger row not LANDED/RULED."*

---

## §0 Ground rules (carried, not new; cite, never re-argue)

0.1 **Model of record.** `dd_twin/` on model `24eb6e0ba45d` (L163A). `dynare/au_pac.mod` is the feature reference only. Every number in
this file was READ from an artefact on 2026-09-28 and is a pointer; re-derive before quoting (`python3 dynare/aux/model_facts.py`,
`dd_twin/probes/class_table_report.txt`, `dd_twin/L163A.done`).

0.2 **R97 (§1.-591, memory `feedback_minimal_batteries_means_minimal`).** A mini per row (`zsh dd_twin/run_mini.sh <label>`, ~10–12 min),
a phase battery per phase (`zsh dd_twin/run_step_fast.sh <TAG>`, ~60 min), plus the guard sweep (`zsh dd_twin/aux/run_guard_sweep.sh`,
MATLAB-free, seconds). A row that changes no compiled number needs no battery. Run long jobs under `caffeinate` (the scripts do it).
**Judge a pilot by its log** (`grep "PILOT: ABORTED"`), never by the tracked gate report; judge every run by its report token, never the exit
code (MATLAB R2026a segfaults at teardown; benign, disclosed at §1.-586).

0.3 **Pre-registration.** Every LIVE row has `PREREG_<row>.md` in this folder before the build, with the sections of
`research/model_build/programmes/nonlinear_scope_2026-09-26/PREREG_NL4E4C.md`: §0 the object, Build, Per-row gates, Predictions vs STOPs (R129: only NAMED STOPs
stop), Kill clauses (cite `dd_twin/aux/STANDING_CLAUSES.md` by sha, never paste), Hand acts, Risks. The verifier read (a) (prereg + diff
before any battery) and read (b) (adjudication + digest before LAND/REVERT) are taken by `ladder-verifier`. A prediction bound is not a STOP
unless the prereg names it as one (the E3r lesson, §1.-658/-663).

0.4 **Pre-register every shock the change can reach** (memory `feedback_pre_register_every_reachable_shock`): the 16 LR arms of the mini
and the 10 class-table arms. A labour or income change reaches all of them.

0.5 **Kill clauses (unchanged): D0** LR1/LR2/LR4 exact at T = 200 in every regime; LR3 under R75/R96/R99/R100 (a NEW failure outside
the slow-mode family, or beyond 3× tol inside it, kills). **D1** every arm solves in every regime. **D2′** no implausible magnitude (R58).
**D3** no class-consensus sign NEWLY lost (clause 3′). **D4** anticipation. **D5** PILOT, PF W2/W3a–e (W3E-R, R109), E2/E3, TIER 1 ×3,
BGP coherence, identities. **D2** is a disclosure ratchet, never an exit. **Comparator bands are warnings** (CLAUDE.md, 2026-08-18): a
landing outside a band obliges a re-verification and a disclosure, never a tune.

0.6 **Coefficient policy.** Impose theory targets, estimate speeds, calibrate only what is unidentified and say so. **Never impose against
a significant estimate.** A parameter that estimates insignificant may be calibrated to a sourced class value, disclosed as calibrated.

0.7 **Results are never re-judged.** A bar, family rule or verdict changed after the number is known is the principal's own act
(memory `feedback_delegation_cannot_rejudge_results`). Where this file says "ruling", it means an `AskUserQuestion` (or a register entry by
the principal) taken BEFORE the measurement it governs.

0.8 **Apply scripts** (`apply_<ROW>.py --root <dd_twin dir>`): every anchor asserted once, a sentinel refusing a second run, an E0 refusal
block computed MATLAB-free before any write, dry-run on a scratch rsync (`--root`), evidence patch saved under `evidence_<ROW>/`. Apply
scripts go stale as later rows move anchors: dry-run and diff against the saved patch before re-landing.

0.9 **Revert** = save the patch and evidence, `git checkout -- dd_twin`, re-run the pilot (it regenerates gitignored data), check out the
stamp-only report diffs, run the guard sweep.

0.10 **Ledger and register.** A new phase block "DH" is appended to `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` (Check O
S1/S2 rules: a LANDED/REVERTED row cites a `dd_twin/<TAG>.done` that exists and a register §1.-N that exists; never delete a row). Each
row's outcome is a register entry in `research/open project issues.md` §1 (format `### 1.-N <emoji> <date>: [dd-form production] ...`),
with a one-line `[stated]`/`[inferred]` discipline on every claim.

0.11 **Never commit, push, branch or stash.** Leave the tree dirty and report; the human commits, together with the `--repin` and the `.done`
token (Check PP, memory: "commit a --repin together with its battery's .done token").

0.12 **Hand acts at a landing** (the L163A set, §1.-668; every one disclosed per commit): `python3 dd_twin/aux/check_lr_neutrality.py --repin`,
`python3 dd_twin/aux/check_three_regime.py --repin`, `check_minted_loadings.py --repin` if a mint moved, Check U/W re-freeze
(`dd_twin/aux/freeze_parity_record.py`, citing the register entry), `python3 dd_twin/aux/make_twin_regime_table.py` (Check TT),
README §6.2 numbers, `zsh dd_twin/run_sector_probe.sh` (Check SEC), Check B/X/T adjudications with their grounds. Then the sweep must read
25/25 PASS.

---

## §1 Phase map, dependencies and order

1.1 **Order:** DH0 → DH1 → DH2 → DH3 → DH4 → DH5 → DH6 → DH7.

1.2 **Dependency graph.**
- DH1 (calibration) first because DH3 changes the employment target and the forward regimes' referenced employment target needs the
  legs-OFF calibration pair (`YUP_REF`/`NADD_REF`, Check RC S4) re-solved on the new model. That pair cannot be re-solved while the R102
  hold (`dd_twin/parity/rebase_calibration_HOLD.txt`) stands. Lifting the hold is a ruling (R102's own text).
- DH2 (belief convention) before DH3–DH5 because the scenario instrument is what DH4/DH5's Tier-0 measurements and DH6 are built on, and
  the convention changes the measured numbers (§4.1 below).
- DH3 (Okun) before DH4 (fiscal CPI) because F2/F3 (`rows/ROW_P1P3_REMEASURE.md`) measured that the wrong-signed CPI argmax is a LATE lobe
  driven by the policy-rate path, and the rate path is "~all the u-gap input" (rate +0.38 vs band +0.22..+0.28). Shrinking the unemployment
  response shrinks the rate path and the late lobe. Measuring DH4 before DH3 would attribute to prices what belongs to labour.
- DH5 (ToT consumption) after DH3 because a permanent ToT gain leaves a −0.07 pp u-gap (LD1, §1.-636/-639) whose size depends on the
  labour design.
- DH6 after DH2 (its default convention) and after DH3–DH5 (its disclosure block lists what is still open).

1.3 **Why the assessment's item order is not the phase order.** Item 2 (the two sign defects) is the most consequential for a user, but both
defects sit downstream of items 1, 3 and 4 in the model's own causal graph, so they are measured last and cleanly.

1.4 **Time budget (machine, measured precedents):** pilot 101 s; `run_unconditional.sh 200` 248 s; mini 10–12 min; `run_step_fast.sh`
~60 min; class-table probe ~16 min inside the battery; the fc1 instrument 73 s. Wall-clock for the whole programme with rulings taken
promptly: DH0–DH2 one session; DH3 one to two sessions; DH4 half a session; DH5 one to two sessions; DH6 one session; DH7 half a session.

---

## §2 Phase DH0 — setup, the deployment baseline read, and the rulings taken up front

### DH0.1 Folder and ledger
- Create `research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/{specs,evidence,rows,tools}`; this file at the root.
- Append to `WORKFLOW_STATUS.md` the block **"Phase DH — deployment hardening (2026-09-28)"** with rows DH0.1–DH7.3 as listed in §10,
  status OPEN, note naming this file.
- Register entry `§1.-669`: the assessment and this workflow opened; cite the assessment's evidence (`dd_twin/L163A.done`, the scratch fc1
  run on the record: `GDP growth +2.14 %/y, Y-gap −0.139 %, u-gap +0.103 pp at Q40; u-gap hump +0.598 pp at Q8`).

### DH0.2 The deployment baseline read (no model change; evidence only)
Run, from the repo root, and copy the outputs to `evidence/dh0/`:
```
zsh dd_twin/aux/run_guard_sweep.sh                                                  # must read 25/25 PASS
python3 dd_twin/aux/check_three_regime.py                                           # NO KILL; D2 16/20/16
python3 dd_twin/aux/check_rebase_calibration.py                                     # S2 HELD (R102), model 8db7b8b8dc4f
matlab -batch "addpath('research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools'); fc1_forecast_mode"   # ALL WALLS PASS on 24eb6e0ba45d
```
The fc1 run overwrites the tracked `evidence/fc1_forecast_mode.txt` in the 09-25 folder with the record model's numbers; that is the
intended refresh (its header carries the model hash), disclosed in the commit.

### DH0.3 Rulings to take before any build (one `AskUserQuestion` block, recommended option first)

| # | question | options | recommended, and why |
|---|---|---|---|
| R-DH1 | Lift the R102 calibration hold now that the linearisation queue is finished (§1.-668)? | (a) lift: delete the HOLD file, re-calibrate on the record; (b) keep held, disclose the drifted gaps | **(a)**. R102's stated scope was "while the linearisation programme runs". A forecast deployment needs Check RC FRESH. |
| R-DH2 | Default belief convention for conditional scenarios | (a) `partnered`: the conditioning innovations on a live residual with a `belief_partner` are mirrored 1:1 into the partner every quarter (matches the certified IRF arms); (b) `naive`: live residual only (today's fc1); (c) both printed, no default | **(a)** with (b) always available as a sensitivity. The class-table arms (the model's published IRFs) fire the partner; a scenario that does not is a different, unpublished object. |
| R-DH3 | Labour-hoarding design (DH3) | (a) an hours-per-head margin θ_h in the employment target, θ_h ESTIMATED on ABS hours and adopted iff significant; (b) a slower employment ECM speed imposed (rejected in advance: `au_ecm_pac_n` is R89-estimated, t 1.85 kept at production's 0.5034; L1 showed the speeds are not the lever); (c) leave, publish a correction factor | **(a)**. It is the ECB-MC/FR-BDF design (intensive margin first), it is estimable on AU data, and L1b measured that no existing parameter carries the over-response. |
| R-DH4 | Taylor-rule unemployment weight `au_taylor_u_r` (F3: unidentified, t −1.02; no sourced class value) | (a) keep production's −0.0273 (%/q per pp u-gap, long-run ≈ 2.6 annualised) and disclose; (b) re-estimate conditional on the π-weight after DH3 and adopt iff significant; (c) calibrate to a sourced value found in `references/` | **(b) then (a)**: try the estimate once the labour response is redesigned (the u-gap regressor changes); if still unidentified, keep production's and disclose. (c) only with a printed source. |
| R-DH5 | Household income object for the ToT channel (DH5) | (a) add the ABS trading gain (real gross domestic income − GDP, the ToT income effect) to the household income base as a THEORY target, elasticity = the household share of the gain, imposed and disclosed; (b) re-estimate the property-income tilt `beta_cp` only (IG7e found nothing significant — rejected in advance); (c) scope out: publish ToT scenarios with the consumption sign disclosed | **(a)**. MARTIN both carry real household disposable income with the ToT effect; the twin's base (`AU_HH_YPOT`, potential income) cannot see it by construction. |
| R-DH6 | Status of the uncertainty bands | (a) DIAGNOSTIC token, never a wall, both a residual-bootstrap fan and a parameter fan; (b) parameter fan only (the C18 precedent) | **(a)**. The residual bootstrap is the cheap, model-consistent one for a forecast user; the parameter fan reuses the C18 design. Neither is gate evidence. |

Record the answers in `DECISIONS_DH_2026-09-28.md` (the `DECISIONS_2026-09-27.md` table format) and in the register.

---

## §3 Phase DH1 — item 1: the rebase calibration on the record, and the launch hump

### DH1.1 Object
`twin_baseline` (`res_carry = 'rebase'`, the default since R74) reads `YUP`, `NADD`, `MUP` and the legs-OFF pair `YUP_REF`, `NADD_REF`, `MUP_REF`
from `dd_twin/parity/rebase_calibration.txt`. They were solved on model `8db7b8b8dc4f` (2026-09-26) and held by R102 through eleven landings.
On the record the closed baseline no longer closes exactly: Y-gap −0.139 %, u-gap +0.103 pp at Q40 (fc1 on 24eb6e0ba45d), against
−0.070 / +0.064 on the declaration model. Check RC reads S2 HELD.

### DH1.2 Measure first (the §1.-622 protocol: held vs re-calibrated, both printed)
1. **Held (already measured, DH0.2).** Keep `evidence/dh0/fc1_forecast_mode_held.txt`.
2. **Snapshot the no-shock path under the held calibration** at T = 200 in all three regimes: `zsh dd_twin/run_unconditional.sh 200` with the
   HOLD file still present runs step 1's calibration into `probes/unconditional_close_report.txt` **without** writing the pin? — no: `unconditional_close.m`
   WRITES `rebase_calibration.txt`. So first copy `rebase_calibration.txt` and `rebase_calibration_HOLD.txt` to `evidence/dh1/pre/`, then
   proceed; the pre-copy is the held record.
3. **Lift the hold (R-DH1 (a)):** `rm dd_twin/parity/rebase_calibration_HOLD.txt` (the principal's act, or the agent's under the delegation,
   disclosed).
4. **Re-calibrate:** `zsh dd_twin/run_unconditional.sh 200` (248 s). Read `dd_twin/probes/unconditional_close_report.txt`: the `CALIBRATED:`
   line, `passes`, terminal gaps; then `python3 dd_twin/aux/check_rebase_calibration.py` must read PASS with S2 FRESH (md5 `c8b1c29030c9`).
5. **Re-run the projection:** the fc1 instrument; save as `evidence/dh1/fc1_forecast_mode_recal.txt`.
6. **Diff the two:** a `tools/dh1_diff.py` that prints, side by side, `YUP`, `NADD`, `MUP`, the REF pair, and the baseline's GDP growth, Y-gap,
   u-gap, policy rate and CPI at Q1/Q4/Q8/Q20/Q40, plus every LRBASE row of the unconditional report (R0/MCE/HY at T/2 and T).

### DH1.3 Predictions and STOPs (pre-registered in `PREREG_DH1.md`)
- **P1 (prediction):** |ΔYUP|, |ΔNADD| ≤ 0.002 and |ΔMUP| ≤ 0.002 (a 0.2 % shift of the real demand targets). Ground: the FC2 rehearsal moved
  YUP by 0.00026 for one added quarter; eleven linearisation landings each changed the closure by less than the A2 pathology (0.010).
- **P2 (prediction):** terminal Y-gap and u-gap within ±0.01 (the Check RC S3 bar) at T = 200 in R0; the REF pair converged (S4).
- **STOP-1 (named):** a sign change between held and re-calibrated in the no-shock GDP level revision at Q200 (the §1.-622 A2 pathology: a supply
  loss re-closed as a demand boost). If it fires, the recalibration is reverted to the pre-copy and the cause goes to a row before any further
  step.
- **STOP-2 (named):** Check RC FAIL after step 4.
- **Disclosure, not a STOP:** the u-gap hump at Q8 (DH1.4) and the Q40 residual gaps.

### DH1.4 The launch hump (measurement row DH1b; no fix without a ruling)
The no-shock baseline shows u-gap −0.31 (Q1) → +0.36 (Q4) → +0.60 pp (Q8) → +0.14 (Q20) → +0.10 (Q40) with Y-gap ≈ 0 throughout. The
rebase carries add-factors on the real demand targets and NOTHING on employment, wages and prices (`run_unconditional.sh` header), so the
hump is the pure model closing the launch labour disequilibrium.
1. Run `research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools/l3_launch_decomp.m` on the record (it exists; re-point its output to
   `evidence/dh1/l3_launch_decomp_L164.txt`). It decomposes the launch distance of each host. Read the employment host's launch distance
   (`AU_N_TARGET − log(AU_N_MKT)` at launch) and the participation gap.
2. Decompose the hump by identity: `AU_U_GAP = 100(1 − UBAR_EFF/100)(1 − exp(AU_N_LEVEL − φ_lfp·AU_LFP_GAP))` into the N_LEVEL leg and
   the LFP leg at Q1/Q4/Q8/Q20 (the L1b tool `l1b_ugap_decomp.m` already does this for shocks; run it on the no-shock path).
3. **Ruling R-DH1b (after the measurement, before any build):** (a) leave: the hump is the model's own launch correction, disclosed in
   every projection chart; (b) carry the employment host's residual at its launch-window trailing mean with `res_decay < 1` (the `'hosts'`
   pattern, restricted to `res_AU_N_MKT`); (c) extend the BL1b `pqshift` launch-state pattern to the employment target. Recommend **(a) now,
   (c) as a DH3 sub-item**, because DH3 rewrites the employment target and any launch-state carry would have to be redone.
4. Disclose the hump in `FORECASTING_MODE.md` ("Known baseline property", replacing the superseded `'hosts'` paragraph).

### DH1.5 Battery and hand acts
- The calibration scalars enter every battery leg's baseline, so DH1 is a phase battery: `zsh dd_twin/run_step_fast.sh L164A`. Read every
  D-row (memory `feedback_read_every_d_row`). Expected: D0 the same 32 standing rows ± R75 movers (the calibration changes the no-shock path
  the LR probe differences against, so small moves on LR3 rows are expected and disclosed; a NEW failure outside the family kills); D1–D5 PASS;
  D2 unchanged (differenced arms do not see the closure).
- Hand acts: `--repin` (lr, three-regime), Check W re-freeze citing `§1.-670`, Check TT regen, README §6.2, sector probe. Sweep 25/25.
- Ledger: DH1 LANDED L164A; DH1b RULED (cite the ruling entry).

---

## §4 Phase DH2 — item 3: the belief-layer convention for conditional scenarios

### 4.1 The fact to settle
`dd_twin/belief_partner.m` (ROW B1b, §1.-391) is the one copy of the pairing: `res_AU_I_GAP ↔ res_bs_i_gap`, `res_AU_S_GAP ↔ res_bs_s_gap`,
1:1 (same unit class both sides). The class-table arms `eps_i` and `eps_s` fire both (`shock_defs.m:40, :64`). `res_AU_G` has no partner
(`AU_G_GAP` is a frozen state, `frozen_states_pin.txt`); `eps_g`, `eps_tot_perm` and `eps_wdr` fire no belief residual, and the belief VAR
is insulated (its laws read only `AU_BS_*` states, e.g. `AU_BS_I_GAP = 0.93·AU_BS_I_GAP(−1) + 0.0294·AU_BS_PI_GAP(−1) − 0.048·AU_BS_U_GAP + res_bs_i_gap`,
`consumption_joint.mod:2220`). The fc1 conditional path B1 moves `res_AU_I_GAP` only. Measured on the record: B1 (100 bp held 4 q) GDP
−0.38 % at Q8; the certified one-quarter arm (live + partner) −0.54 % at Q8. **[inferred]** the gap is the un-fired partner; DH2.2 measures it.

### 4.2 Row DH2a — measure the conventions (instrument only; no model change)
Build `tools/dh2_belief_conventions.m` (lift fc1's loop; same walls S1–S4):
- Paths: (i) 100 bp for 1 q on `AU_I_GAP` (the arm's own shape), (ii) 100 bp held 4 q, (iii) a 10 % appreciation for 1 q on `AU_S_GAP`,
  (iv) commodity price +10 % for 8 q, (v) world demand +1 % for 8 q.
- Conventions: **N** naive (today); **P** partnered — after each quarter's inversion of the live residual, write the same innovation into
  the partner column (`belief_partner(instr)`), then re-solve so the path is still hit (the partner changes the path, so the inversion loop
  must include it: invert the live residual with the partner tied 1:1 inside the loop, not after it).
- **Control C-EQ (the wall that ties scenarios to the exhibits):** under P, path (i) with `d = 0.25` must reproduce the class table's
  `eps_i` R0 column to 1e-6 on every leg (GDP −0.5427 @Q8, consumption −0.6247 @Q13, u +0.3035 @Q11, CPI y/y −0.0578 @Q7, RER −0.5261 @Q6,
  10y +0.2062 @Q2 — read from the live `class_table_report.txt` at run time, never typed). If C-EQ fails, the instrument is wrong, not the
  model: fix before reading anything else.
- Print, per path and convention, GDP/CPI/rate/u-gap at Q1/4/8/20/40 and the peak with its quarter; and the belief states `AU_BS_I_GAP`,
  `AU_BS_PI_GAP`, `AU_BS_U_GAP` at the same quarters (so the reader sees what beliefs did).
- **Predictions:** P(i) ≡ arm (C-EQ). P(ii) GDP trough larger than N(ii) in magnitude by 20–50 % [inferred from (i)]. Paths (iv), (v):
  N ≡ P by construction (no partner) — printed to show it.
- Evidence `evidence/dh2/belief_conventions.txt`; row file `rows/ROW_DH2a.md`.

### 4.3 Row DH2b — the ruling and the documentation (R-DH2)
- Write the convention into `dd_twin/FORECASTING_MODE.md` §Conditional projections: the default (`beliefs = 'partnered'`), the sensitivity
  (`'naive'`), the table of which instruments have partners (the `belief_partner` table, cited not copied), and the statement that scenarios
  on unpartnered drivers leave beliefs to the insulated VAR (a disclosed limit; changing it is a ruling about production's frozen states, not a
  twin row).
- **Check U** reads declared defaults in prose: add the new default to its section-2 table so a later drift is caught
  (`dd_twin/aux/check_twin_irf.py`; re-pin `twin_irf_pin.txt` by hand with the ground). **Check T** phrase-scans new text.
- Ledger: DH2a LANDED (no battery; cite the guard sweep and the evidence), DH2b RULED.

### 4.4 What DH2 does not do
It does not partner `res_AU_G` (frozen `AU_G_GAP`, a production ruling), and it does not build forward-regime conditioning (HY/MCE have no
conditional-path machinery; they remain differenced exhibits, R9-P).

---

## §5 Phase DH3 — item 4: the Okun over-response (labour hoarding)

### 5.1 The measured object (L1b, §1.-594; all `[stated]` from `rows/ROW_P1P3_REMEASURE.md`)
- eps_g @Q2: u −0.634 pp = employment −0.677 + participation +0.043; employment +0.68 % = market +0.47 (own +0.72 %) + non-market +0.21.
  Hours per head ALSO move (+1.04 % @Q4). Labour input (heads × hours) moves 1.5–2× GDP. eps_i @Q12: u +0.313 = employment +0.407 +
  participation −0.094.
- Rejected levers: the market-gap re-read; the participation slope (unidentified). The host's speeds estimate FASTER (L1: `au_n_pac_L1` 0.554,
  `au_n_dy` 0.599 after E3r; both significant → cannot be overridden). AU history: gap-form Okun −0.49 (circular), raw ΔU on ΔGDP y/y −0.31
  (−0.24 ex-2020/21); the IRF ratio ≈ −0.55 is ~2× the raw slope.
- The host law (`consumption_joint.mod:2523`):
  `Δlog N_MKT = ecm_n·(N_TARGET(−1) − log N_MKT(−1)) + lags + pe_n_o + GN-correction + au_n_hat_w·pe_n_hat + au_n_ygap_sr·YHAT_NM_DEM + au_n_dy·Δlog YER + res`.
  The O-target is an exact affine map of log GDP (README of the block: "desired employment scales with TREND EMPLOYMENT"), i.e. the
  cyclical elasticity of desired heads to output is 1.
- `AU_H_GAP` (hours gap, `:3099`, `au_rho_h`, `au_alpha_h_y`, `au_lambda_h`) is **READ BY NOTHING** (grep 2026-09-28: declaration, residual and
  tag only). The intensive margin exists as a reporting variable and carries no labour input.

### 5.2 Design (R-DH3 (a)): hours absorb a share θ_h of the cyclical labour requirement before heads
**Theory target (imposed):** labour input in hours, L = N·H, is what output needs: log L_desired = O-target(GDP) − trend productivity per hour.
Desired heads then satisfy log N_desired = log L_desired − log H, and H = H* · exp(H_GAP) with the hours gap absorbing a share θ_h of the
cyclical requirement: `H_GAP = θ_h · (log L_desired − log L_trend)`, decaying toward zero as heads catch up.
Concretely, in dd-form terms (one row, three edits):
1. **Employment target:** `AU_N_TARGET = <current O-target> − au_theta_h · AU_LREQ_GAP(−1)`, where `AU_LREQ_GAP` is the cyclical labour
   requirement (the non-mining demand gap `AU_YHAT_NM_DEM` is the twin's existing cyclical object read by this host; use it, with the same
   `/100` bridge the host's `au_n_ygap_sr` leg uses). No new data.
2. **Hours gap wired live:** `AU_H_GAP = au_rho_h·AU_H_GAP(−1) + au_theta_h·AU_LREQ_GAP − au_lambda_h·(…)` replacing the dormant
   `au_alpha_h_y·AU_Y_GAP(−1)` leg, so hours per head carry exactly what heads do not. `AU_H_STAR_GAP` unchanged.
3. **Where hours must be read:** the inventory step (5.3.1) decides whether the production function, unit labour costs (`AU_PIW_GAP` in the
   price law reads wage inflation, not hours) and the wage host read hours. **Minimum wiring:** hours enter nothing else (the ECB-MC
   simplification: hours are an employment-smoothing device), so the only live consequence is fewer heads per unit of output in the short
   run. **Full wiring** (hours in ULC) is a second row, DH3c, only if the minimum lands.
4. **LR exactness:** θ_h multiplies a GAP, so LR1/LR2/LR4 are untouched by construction; the row asserts it (mini).

**Estimation (R89):** θ_h on ABS data — hours per employee (6202.0, trend/SA) cycle on the output gap or on GDP growth; the L1 recipe:
`dyn_ols`/NLS on the block's own history with the other speeds held at their record values; adopt iff |t| ≥ 1.96, else calibrate to the
class (FR-BDF wp736 §5 labour block; ECB-MC employment/hours; PEER-A hours equation) with the source page cited, and disclose. Expected
θ_h ∈ [0.3, 0.6] [inferred from the L1b hours-per-head response already in the data].

### 5.3 Rows
- **DH3.0 inventory (MATLAB-free):** every reader of `AU_N_MKT`, `AU_N`, `AU_H_GAP`, `AU_H_STAR_GAP`, `AU_PROD_TR`, ULC objects and
  `AU_LFP_GAP` in `consumption_joint.mod` and the four regime variants; the employment belief companion (`n_nm`, Check B) and its frozen
  `h_pac_n_*` literals; the estimator `blocks/employment.m`; the Design II mint `employment_design2.m`. Output `rows/ROW_DH3_0_INVENTORY.md`.
  Read `PORT_SPEC_n_nm.md` (the block README cites it) before touching the target: it records the three derivations of the target's own
  trend.
- **DH3.1 Tier 0 (R0, 22 s, no build):** a channel-switch probe (`n22k_channel_switches.m` pattern) that imposes θ_h ∈ {0.3, 0.5} on the
  record by a temporary parameter override with the hours gap wired, and prints eps_g and eps_i u, employment, hours, GDP, rate, CPI at the
  class-table quarters. This calibrates the bars (memory `feedback_calibrate_a_bar_on_its_control`): the row's predictions are set from the
  Tier-0 numbers, not from one equation.
- **DH3.2 estimate θ_h** (`tools/dh3_theta_h_fit.m`): the data build (ABS hours per employee into `data/build_dbase.m` as `AU_HPE`, read-only
  bridge), the regression, the t-stat, the R89 decision line. Evidence `evidence/dh3/theta_h_fit.txt`.
- **DH3.3 spec + prereg + apply** (`specs/SPEC_DH3.md`, `PREREG_DH3.md`, `apply_DH3.py`): E0 refusals (a) hours history reconstruction
  reproduces the ABS series to 1e-12 where both finite; (b) `AU_H_GAP` history == law to 1e-12 (Check H's owned-row rule); (c) launch seam of
  the new target `|N_TARGET_new − N_TARGET_old|` at launch printed and refused if ≥ 1e-3 log (a first-order launch jump would need a rebase
  rule — DH1b(c)); (d) Check T phrase scan of every new line. A1 employment.mod target; A2 the hours law; A3 build_dbase history; A4 employment.m
  estimator + CONTROL C-DH3 (arm L: the θ_h leg's own contribution ≥ half its history max; NEG fires when θ_h = 0); A5 a superseding comment
  on the dormant hours law.
- **DH3.4 per-row gates:** pilot by log; Check H on owned rows; C-PV strict (only the employment block's parameter values may move: `au_theta_h`,
  the re-estimated `au_n_pac_L1`/`au_n_dy` conditional on the new target, the host's own h_pac re-mint — every other literal byte-identical);
  Check B re-based for `n_nm` with its ground (the L1 precedent, §1.-593); HY-S and C-HY (`LR_REGIMES=HY LR_ARMS=eps_pop_bar_B`, `LR_REGIMES=MCE,HY LR_ARMS=eps_c`);
  C-Q1 (`nl_baseline_snap`): Q1 |ΔYER| ≤ 0.005 % is the named STOP; the 16-arm mini: 0 new kill-class rows, LR1/LR2 exact; pf_phase2 PASS;
  gates-only ALL WALLS, W3E-R every host (HH_COR ±4e-4 of its record ρ1 — pre-register it: DH3 touches income through employment).
- **DH3.5 predictions (from Tier 0; disclosures unless named):** eps_g u impact magnitude falls by ≥ 30 % (toward −0.44); eps_i u peak falls
  toward +0.22; eps_g policy rate peak falls toward +0.28; eps_g CPI late lobe shrinks (|argmax| < 0.04) or the argmax moves to the early
  positive lobe (D3 regained — a DH4 outcome measured here first); eps_g GDP stays inside +0.855..+1.24; hours per head take ≥ θ_h of the
  labour response at Q2–Q4. **STOPs:** LR1/LR2 walls (mini); a NEW D3 loss on any arm; C-Q1; W3E-R.
- **DH3.6 phase battery** `L165A`, every D-row read; adjudication by `ladder-analyst`, verifier read (b); LAND or REVERT.
- **DH3.7 hand acts + register + ledger** (§0.12). If θ_h was calibrated, the disclosure names the source and the estimate that failed.

### 5.4 If DH3 reverts
Record the finding; take R-DH3 (c): a correction factor `k_okun = (class mid −0.315)/(twin impact)` published with every unemployment path in
DH6's disclosure block. No further labour row in this programme.

---

## §6 Phase DH4 — item 2a: the fiscal price channel (eps_g → CPI sign)

### 6.1 The measured object (F2/F3, §1.-594; `p06_epsg_decomp.m`)
- eps_g CPI y/y: early lobe +0.046 @Q6 (the class sign), argmax −0.062 @Q19 (R0), −0.025 (MCE), −0.043 (HY); band +0.147..+0.445, AGREE+.
  D3 disagreement ratcheted in all three regimes.
- The price host (`:2553`): ECM to `AU_PQ_TARGET` (speed 0.2577, NLS t 0.45), own lag (0.304 live; NLS 0.491 t 3.20), `pe_pq_o`, the GN
  correction, `au_pq_hat_tw·pe_pq_hat`, `AU_PIW_GAP·au_pq_ulc_sr/100` (0.3488, NLS t −1.03), `au_pq_rer·AU_RER_PQ_GAP(−1)`, `au_pq_ygap_sr·AU_YHAT_NM_DEM`
  (−0.0013, production's "wrong-signed and insignificant"), `au_pq_uck_sr·ΔAU_RKB_GAP`.
- The late negative lobe is the rate path (rate +0.38 vs +0.22..+0.28), which is "~all the u-gap input" — DH3's object.

### 6.2 Rows
- **DH4.1 re-measure on the DH3 record (no build):** the class table from L165A gives the new eps_g CPI path; `tools/dh4_cpi_decomp.m`
  (R0, 22 s) prints each price-law term's cumulated contribution to CPI y/y at Q1–Q40 (the `p06_epsg_decomp` §2b pattern applied to the
  price host), plus the same for the CPI aggregator's components (`AU_PI_AU = food + energy + rent(PIBAR + PI_Q_DW) + core`). Evidence
  `evidence/dh4/cpi_decomp.txt`.
- **DH4.2 the rule's u-weight (R-DH4):** re-estimate `au_taylor_u_r` conditional on ρ and the π-weight (F3's fit, `blocks/policy.m`) on the
  DH3 model. Adopt iff |t| ≥ 1.96; else keep production's −0.0273 and disclose. If adopted → apply script `apply_DH4_2.py` (one literal,
  C-PV allowed set = the policy block only), mini, and it joins the DH4 phase battery.
- **DH4.3 the demand leg of prices:** if after DH3 + DH4.2 the argmax is still negative: `au_pq_ygap_sr` is production's insignificant,
  wrong-signed b2_pQ. Under §0.6 it may be CALIBRATED to a sourced class value (FR-BDF wp736's price equation output-gap coefficient; ECB-MC's
  markup-gap elasticity — find and cite the page in `references/`; `[unverified]` until read). Tier 0 first (override, R0): the CPI path
  with the class value; the prediction is written from Tier 0. Pre-register every arm: a price-gap leg reaches all 16 LR arms; LR4
  (permanent target shift) must stay exact — the leg is on a GAP, so it should; the mini asserts it. STOPs: LR walls, a NEW D3 loss (eps_i CPI
  must stay negative; eps_s CPI negative; eps_tot_perm CPI positive).
- **DH4.4 ruling if still wrong-signed:** the channel is scoped out for deployment: the DH6 disclosure block prints "fiscal scenarios: CPI
  response not class-signed (twin −x vs class +0.15..+0.45); read CPI from the early lobe only" and the register closes DH4 by measurement
  (the F2 verdict restated on the new record).
- **DH4.5 phase battery** `L166A` only if a compiled value moved in DH4.2/DH4.3; otherwise DH4 closes on L165A's numbers.

---

## §7 Phase DH5 — item 2b: the terms-of-trade → consumption sign

### 7.1 The measured object
- eps_tot_perm (+10 % permanent commodity price): consumption −0.25 (R0, @Q91..Q200), −0.19 (MCE), −0.27 (HY) vs class ≥ +0.24 (RBA-MSM,
  n = 1, lower edge only); D3 disagreement, all regimes. CPI y/y +0.27 @Q3 vs +0.01..+0.10; RER −2.14 vs −1.5..−1.0; GDP +0.52 LR vs
  +0.33..+0.35 (temporary-shock comparators); u-gap +0.12 @Q13, and a permanent −0.07 pp trace (LD1, N4.1 class, R108).
- The household target (`:2184`) reads: PAYG tax gap, `AU_PV_YH`, `AU_HH_OCOR_L` (= const + `au_hh_ypot`·log `AU_HH_YPOT(−1)`), rates, and gap
  legs vs `AU_YH_INC_AGG(−1)`: real wage (`beta_cl`), transfers (`beta_ct`), property income (`beta_cp`, `AU_PROP_H_REAL_GAP = log AU_PROP_HR − trends − launch`),
  wealth (`au_c_w`). `AU_HH_YPOT = exp(Y*)·(1 − φ·(mining cyc…)) − w_nm_g·G` is POTENTIAL private income (P52). Property income on the
  projection is distributable VA × a profit-share elasticity (IG7c2, §1.-575); the tilt estimates were all insignificant (IG7e). Real wages
  and property income are deflated by the consumption price (`AU_P_C_L + AU_P_STAR_L + AU_PADJ_C`).
- **The trading gain is absent by construction.** Real GDP is unchanged in the long run by a pure price gain, and the income base is
  potential output, so the ToT gain reaches households only through property income (small) and the wage bargain, while the CPI rise (commodity
  prices into the food/energy components) lowers real wages. [inferred, DH5.1 measures it.]

### 7.2 Rows
- **DH5.1 Tier 0 decomposition (R0, no build):** `tools/dh5_tot_decomp.m`: the household target's legs' contributions to consumption at
  Q1/4/8/20/40/100/200 under eps_tot_perm (the `x_bi_decomp` pattern), and channel switches: (i) CPI food/energy pass-through of `AU_PCOM`
  off; (ii) `beta_cp` × 2; (iii) the mining-cyc term in `AU_HH_YPOT` off; (iv) the wage-bargain ToT leg off. Prints which switch flips the
  consumption sign. Evidence `evidence/dh5/tot_decomp.txt`. This is what the design's predictions are calibrated on.
- **DH5.2 design (R-DH5 (a)): the trading gain in household income.**
  - **Object:** `AU_TG_L` = the real trading gain, log((X·P_X − M·P_M)/P_dom …) — in the twin's objects: the real value of net exports at
    current relative prices minus at base prices, i.e. `AU_TG = AU_X·(RPX − 1) − AU_M·(RPM − 1)` with RPX/RPM the export/import price
    relatives the model already carries for the mining VA deflator (PM0) and the CPI import leg. ABS builds it as RGDI − GDP (5206.0 Table 1,
    "Real gross domestic income" and "Terms of trade effect"); the history is READ from ABS, not modelled, and the law reproduces it on
    history to 1e-12 (Check H).
  - **Where it enters:** the household income base becomes `AU_HH_YPOT_TG = AU_HH_YPOT + s_hh · AU_TG`, s_hh the household share of the
    gain (imposed theory target: the share of resource-sector income reaching residents after the foreign-ownership leakage and the
    government take — the IG7/PM0 rows' `s_rent_m` and the resource-fiscal shares already in the model; cite the parameters, do not invent).
    The gap legs stay as they are.
  - **LR:** a permanent ToT gain then raises consumption permanently by s_hh × the gain (the theory result: real income up, real output not).
    LR1/LR2/LR4 are untouched (the gain is zero on those arms — the mini asserts it). LR3 (temporary shocks): the gain is transient — no
    trace.
  - **Estimation:** s_hh is a share, imposed and disclosed; the consumption host's speeds are re-estimated conditional on the new base (E1-c
    recipe) and adopted iff significant, else kept.
- **DH5.3 spec + prereg + apply** as DH3.3: E0 (a) the ABS trading-gain history reconstructed to 1e-12; (b) the launch seam of the new income
  base printed and refused if first-order (≥ 1e-4 of income); (c) Check T scan. A1 the identity (`simulation/identities`), A2 the income base,
  A3 `build_dbase.m`, A4 `blocks/consumption.m` control C-DH5 (arm L on the TG leg; NEG fires at s_hh = 0).
- **DH5.4 gates:** as DH3.4; C-PV allowed set = consumption block only; **W3E-R HH_COR is the thin host (margin ~5e-4): pre-register its
  ρ1** (memory: any consumption- or NFA-touching row); Check H owned rows; HY-S/C-HY; C-Q1 named STOP; mini; pf_phase2; gates-only.
- **DH5.5 predictions (from DH5.1):** eps_tot_perm consumption argmax POSITIVE in all regimes (D3 regained: the exit); magnitude vs
  RBA-MSM's +0.24 at 5 y disclosed either side; GDP LR unchanged to 0.02; CPI y/y unchanged to 0.01 (the CPI leg is not touched here — DH5.6);
  eps_i/eps_g/eps_s cells move ≤ 0.02 (the gain is ≈ 0 on those arms); NFA rows: the R96 family may move — disclosed under the family rule,
  a NEW failure beyond 3× tol kills.
- **DH5.6 the CPI over-response (+0.27 vs +0.01..+0.10) — measurement, ruling only:** DH5.1 (i) gives the pass-through share. Compare to
  the AU data (ABS CPI automotive fuel and utilities vs the commodity index) in a two-line regression; if the model's direct pass-through is
  above the data's, that is a calibration finding for a later row, disclosed in DH6; not built here.
- **DH5.7 phase battery** `L167A`; hand acts; register; ledger. If reverted: R-DH5 (c) — ToT scenarios ship with the sign disclosed in the
  DH6 block.

---

## §8 Phase DH6 — item 5: a stable scenario script, and the twin's own uncertainty bands

### 8.1 Row DH6.1 — `dd_twin/scenario/` (the wrapper)
- **Files:** `dd_twin/scenario/run_scenario.sh <spec.json>` → `dd_twin/scenario/scenario_run.m`; `dd_twin/scenario/condition_path.m` (the fc1
  loop with the DH2 convention, one function, used by fc1, the smoke test and the wrapper — ONE copy); `dd_twin/scenario/specs/EXAMPLE_*.json`;
  `dd_twin/scenario/README.md`.
- **Spec (JSON, every field explicit, none defaulted silently):** `launch` (auto = last observed `AU_YER`, or a vintage), `H` (quarters),
  `res_carry` (`rebase`|`hosts`|`none`), `trend` (true|false), `beliefs` (`partnered`|`naive`), `legs`: a list of `{var, instrument, mode:
  'delta'|'level', path: [..], window: [q1, q2]}`, `outputs`: the variable list (default: the class-table legs + nominal GDP, the debt ratio,
  NFA/GDP, the trade balance, hours, participation), `bands`: none|residual|parameter|both, `draws`.
- **Outputs:** `dd_twin/scenario/out/<name>/{baseline.csv, scenario.csv, deviations.csv, report.txt}`; the report token
  `SCENARIO <name>: WALLS PASS|A WALL FAILED`, with the header: model sha1, `consumption_joint.mod` md5, Check RC status (FRESH/HELD/STALE —
  STALE refuses), the class-table stamp, the spec's sha256, the resolved `desc` from `twin_baseline` (never typed), and the **disclosure block**
  (8.3).
- **Walls:** S1–S4 (from fc1) per leg; **C-EQ** (from DH2: a one-quarter 100 bp partnered leg reproduces the class-table eps_i R0 column to 1e-6;
  run on every invocation with `beliefs = partnered`, costs one extra solve); **C-STAMP** refuses if `class_table_report.txt` is older than
  `consumption_joint.mod` (trap 43) or Check RC is STALE; **C-SPEC** every field present.
- **Regime:** R0 only; the script refuses `regime` ≠ R0 with the R9-P sentence.
- **Guards:** a new MATLAB-free `dd_twin/aux/check_scenario_tool.py` (**Check SCN**): the example specs run their walls' last report tokens are
  fresh against the model md5; `condition_path.m` is the only definition of the inversion loop (grep: fc1 and the smoke test call it);
  the README's declared defaults match the code (the Check U doctrine, section 2). Add it to `run_guard_sweep.sh` (the list lives in code,
  not prose).
- **Docs:** `FORECASTING_MODE.md` gains §Scenarios (points at the wrapper; the disclosures; the belief convention); `QUARTERLY_UPDATE_PROCEDURE.md`
  step 5 calls the wrapper's baseline spec; the 09-25 `tools/fc1_forecast_mode.m` is superseded and banner-marked (staleness doctrine: it must
  either be deleted or call `condition_path.m`; choose the call so FC1's evidence still reproduces).

### 8.2 Row DH6.2 — bands (DIAGNOSTIC token; R-DH6 (a))
- **Residual bootstrap (forecast uncertainty):** `twin_baseline` inverts every equation's residual on history (`calibrateresiduals`, the
  `residuals` dseries from 1996Q4 to launch). Draw B block-bootstrap samples (blocks of 4 quarters, wrapped) of the residual matrix, add
  each to `innov0` over the projection, solve R0 (seconds each), and report 16/50/84 percentiles of the output variables for the baseline
  and, for a scenario, of the DEVIATIONS (each draw's scenario minus that draw's baseline, so the band on a deviation is the model's own
  nonlinearity plus solver noise, expected narrow). Exclude the residuals `twin_baseline` deletes or carries by convention (its own list at
  `:92–:101` and the rebase set), and say so in the report. Refuse a draw that does not solve; print the refusal count (a fragility diagnostic
  in its own right — §1.-665's solver stall).
- **Parameter fan (transmission uncertainty; the C18 design):** draw the R89-estimated speeds with their NLS standard errors —
  `au_n_pac_L1`, `au_n_dy` (employment), `au_ih_pac_L1` (dwelling), `au_w_pac_L1` (wages), `au_taylor_rho`, `au_taylor_pi_r` (policy), θ_h
  if DH3 landed — independent normals, truncated to the stable region; re-mint nothing (the h_pac literals stay at the record — a documented
  shortcut, as C18's kappa_c_gn); solve the scenario per draw; 16/50/84 bands on the deviations. State the limit: unidentified parameters
  (prices, imports, business investment, the u-weight) are NOT drawn, so the fan is a lower bound.
- **Cost:** ~200 draws × a few seconds ≈ 10–20 min; run under `caffeinate`; cache by (model md5, spec sha).
- **Token:** `BANDS <name>: DIAGNOSTIC -- NOT GATE EVIDENCE` in the report; Check SCN asserts the token text so no later doc can quote a band as
  a wall.

### 8.3 The disclosure block (printed in every scenario report until the row that closes each line lands)
1. Okun: unemployment paths overstate the class by the factor measured at DH3 (or "corrected by θ_h = …, estimated t = …").
2. Fiscal CPI: sign as measured at DH4 (class +; twin ±x).
3. ToT consumption: sign as measured at DH5.
4. Monetary CPI: trough −0.058 pp y/y per 100 bp at the weak edge of the class (RBA band −0.10..−0.25).
5. Nominal drift: the government deflator runs +0.0946 %/q above target (Baumol, R110); nominal ratios drift over long horizons.
6. Launch hump: the no-shock u-gap peaks ≈ +0.6 pp at Q8 (DH1b).
7. Permanent world-demand and ToT paths leave small permanent gaps (N4.1 class, R108).
8. Beliefs: partnered on the policy rate and the exchange rate only; other drivers leave the belief VAR insulated.
Each line carries the register § that owns it and is removed only by the landing that closes it (Check SCN keeps the list in code).

### 8.4 Ledger
DH6.1 LANDED (no battery; guard sweep + Check SCN + the example specs' tokens); DH6.2 LANDED (same); register entry with the example runs'
numbers as pointers.

---

## §9 Phase DH7 — close-out and Amendment 2

- **DH7.1 record battery:** `zsh dd_twin/run_step.sh L168A` (the RECORD tier, not fast) on the final tree; every D-row read; the T = 400 LR
  re-check on the four family shocks (the R100 evidence pattern: `lr_T400_diag/`) so Amendment 2 can restate "converging".
- **DH7.2 hand acts:** §0.12 in full; `python3 dd_twin/aux/make_twin_regime_table.py` (RDP §11 twin table regenerates byte-identically → Check
  TT); the RDP §11 prose that quotes regime numbers is re-read against the new table (Check U/TT cover the table, not the prose — a hand read,
  listed in the commit); `documentation/rdp/build.sh`.
- **DH7.3 Amendment 2** appended to `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`: "DEPLOYMENT-READY
  FOR R0 SCENARIOS", the checklist of §11 with each line's measured status, what landed, what was scoped out by ruling, the standing
  disclosures (8.3 as it reads at the end), the battery of record, and the sentence that the forward regimes remain IRF exhibits.
- Register entry; ledger rows DH7.1–DH7.3; the human commits.

---

## §10 Ledger rows to append (WORKFLOW_STATUS.md, block "Phase DH")

| id | stage | status | battery | register | note |
|---|---|---|---|---|---|
| DH0.1 | folder, ledger block, register opening entry | OPEN | — | — | this file |
| DH0.2 | deployment baseline read on the record (sweep, scoreboard, RC, fc1) | OPEN | — | — | evidence/dh0 |
| DH0.3 | rulings R-DH1..R-DH6 | OPEN | — | — | DECISIONS_DH_2026-09-28.md |
| DH1 | rebase calibration re-solved on the record (R102 lifted); held-vs-recal diff; STOP-1/2 | OPEN | L164A | — | PREREG_DH1 |
| DH1b | launch hump measured (l3_launch_decomp, u-gap identity); ruling R-DH1b | OPEN | — | — | measurement + ruling |
| DH2a | belief conventions measured; C-EQ control built | OPEN | — | — | tools/dh2_belief_conventions.m |
| DH2b | convention ruled and documented; Check U default added | OPEN | — | — | FORECASTING_MODE §Conditional |
| DH3.0 | labour inventory (readers of N, H, LFP; belief companion; estimator) | OPEN | — | — | rows/ROW_DH3_0_INVENTORY |
| DH3.1 | Tier 0 θ_h override probe (bars calibrated) | OPEN | — | — | evidence/dh3 |
| DH3.2 | θ_h estimated on ABS hours (R89 decision) | OPEN | — | — | evidence/dh3/theta_h_fit |
| DH3.3–3.5 | spec, prereg, apply, per-row gates, mini | OPEN | — | — | PREREG_DH3 |
| DH3.6 | phase battery | OPEN | L165A | — | every D-row read |
| DH3.7 | hand acts, register, ledger | OPEN | — | — | — |
| DH4.1 | eps_g CPI decomposition on the DH3 record | OPEN | — | — | evidence/dh4 |
| DH4.2 | Taylor u-weight re-estimate (R-DH4) | OPEN | — | — | policy block only |
| DH4.3 | price demand leg calibration (only if still wrong-signed; sourced) | OPEN | — | — | [unverified] source to be read |
| DH4.4/4.5 | ruling or phase battery | OPEN | L166A? | — | — |
| DH5.1 | ToT consumption decomposition + channel switches | OPEN | — | — | evidence/dh5 |
| DH5.2–5.4 | trading-gain income base: spec, prereg, apply, gates, mini | OPEN | — | — | PREREG_DH5; HH_COR ρ1 pre-registered |
| DH5.5–5.7 | predictions, CPI pass-through measurement, phase battery | OPEN | L167A | — | — |
| DH6.1 | dd_twin/scenario wrapper + condition_path.m + Check SCN + docs | OPEN | — | — | fc1 superseded |
| DH6.2 | residual-bootstrap and parameter fans (DIAGNOSTIC) | OPEN | — | — | — |
| DH7.1 | record battery + T=400 LR re-check | OPEN | L168A | — | run_step.sh |
| DH7.2 | hand acts, RDP §11 | OPEN | — | — | Check TT |
| DH7.3 | Amendment 2 | OPEN | — | — | PRODUCTION_READY_DECLARATION_v3.md |

---

## §11 The deployment checklist (the exits; each MEASURED, none typed)

| # | exit | instrument | kind |
|---|---|---|---|
| E1 | Check RC reads PASS, S2 FRESH on the record's `consumption_joint.mod` md5; terminal gaps ≤ 0.01 | `check_rebase_calibration.py` | wall |
| E2 | C-EQ PASS: a partnered one-quarter 100 bp scenario equals the class-table eps_i R0 column to 1e-6 | `check_scenario_tool.py` / the wrapper | wall |
| E3 | The belief convention is stated in `FORECASTING_MODE.md` and guarded by Check U section 2 | Check U | wall |
| E4 | eps_g and eps_i unemployment responses re-measured after DH3, with θ_h's estimate and t printed; magnitude vs the class band DISCLOSED | class table + `theta_h_fit.txt` | disclosure (bands are warnings) |
| E5 | eps_g CPI argmax sign POSITIVE in all three regimes (D3 regained), or scoped out by ruling with the disclosure line in every report | scoreboard D3 | wall on "regained OR ruled", never on magnitude |
| E6 | eps_tot_perm consumption argmax sign POSITIVE in all three regimes (D3 regained), or scoped out by ruling | scoreboard D3 | as E5 |
| E7 | LR1/LR2/LR4 exact in all regimes; no NEW LR3 failure outside R96's family; D1, D2′, D4 anticipation, D5 PASS on the record battery | scoreboard | wall |
| E8 | The wrapper runs the three example specs (policy rate, commodity price, world demand) with `WALLS PASS`, bands `DIAGNOSTIC` | report tokens | wall |
| E9 | Guard sweep 25 + Check SCN = 26/26 PASS; Check TT byte-identical; Amendment 2 written; the ledger has 0 OPEN DH rows | sweep, Check O | wall |

**Not exits (stated so nobody promotes them later):** any D2 inside count; any comparator band; the size of the Okun correction; the
width of a fan.

---

## §12 Risks and the lessons they cite

- **R1 A partial-equilibrium prediction is wrong again** (memory `feedback_predict_nothing_from_one_equation`): every prediction here is
  written from a Tier-0 override on the full R0 model, not from the equation.
- **R2 A guard's file set is part of its coverage** (memory `feedback_guard_file_set_and_graph_direction`): DH3.0 and DH6.1 inventory the
  `.inc` files and both graph directions (readers and writers), and Check SCN lists its files in code.
- **R3 The exact-form domain** (memory: check a nonlinear form on every pinned path): DH5's income base with the trading gain must be
  evaluated on the trend-OFF pinned historical seed (`pf_phase2_probe`) before the mini.
- **R4 Two reverts on a floor-marginal family row** (F1/L1, §1.-587/-588): DH3 and DH5 pre-register the R96 family rows they may move, with
  the 3× cap, so a tipped marginal row is a disclosure and a blow-up is a kill.
- **R5 HH_COR's W3E-R margin** (~5e-4): pre-registered on DH3 and DH5; a breach is the W3e wall, not a bar to move.
- **R6 The harness false negative** (§1.-650/-655, `accept_relres`): gates-only runs never execute `pf_phase2_probe`; each row runs pf_phase2
  explicitly before gates-only.
- **R7 The backward solver stall** (§1.-665): if a Tier-0 override or a bootstrap draw fails to solve, read the real message with the shadow
  `simul_nonlinear_model.m` (`evidence_E4b/diag_shadow_simul_nonlinear_model.m`) before calling it a model property; test `solve_algo`
  0/2/3/9/14 from a fresh `dynare()`.
- **R8 Level vs drift** (memory `feedback_level_vs_drift_read_the_change`): every DH1/DH1b reading prints the change since Q1 beside the
  terminal value.
- **R9 The audience**: this file will be executed by a session that has not read the assessment; every number above is a pointer to an
  artefact and is re-derived before it is quoted in a prereg.
