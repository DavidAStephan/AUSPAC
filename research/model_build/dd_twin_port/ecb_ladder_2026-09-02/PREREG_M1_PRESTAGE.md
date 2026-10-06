# PREREG — **M1, THE PRE-STAGE MEASUREMENT FOR LADDER ROWS 3.1+3.2 (JOINT): is the twin's Q1 CPI response NET of the exchange rate, `a`, negative — so that row 1.3's `au_s_pi=1.00` bridge makes the joint stage's `fx_ok` Q1 leg pass BY MECHANISM — or positive, meaning the Q1 defect is in the price block, not in R10's tolerance question?**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- twin CURRENT (post row 2.4c, battery L29B): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | coverage 157/377 | UNADJUDICATED 0 | TOTALGAP 107 / INSIDE 18 -->
<!-- NO SNAPSHOT, NO APPLY SCRIPT. M1 is a MEASUREMENT: it edits no twin model file and moves no pin. The only
     parameter perturbation (`au_s_uip = 0`, backward twin) is a live `set_param_value` override, restored
     before the probe returns (`dd_twin/probes/m1_prestage_probe.m`). "BEFORE"/"AFTER" below therefore both
     name the SAME shipped model; there is nothing to diff a leg-mover script against. -->

## §1 THIS STAGE'S SPEC FILE

This prereg is built FROM `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_1_3_2_JOINT.md` §3/§5(iii) (the
analyst's (Opus) spec, 2026-09-04) and `ADJUDICATION_3_1_L31B.md` THE FINDING (4) + its evening CORRECTION.
§0 below restates M1's own words from the spec; §2 states the branch table; §3 restates the spec's own M1
control C1; §4 pastes clause 3 of the JOINT stage VERBATIM (below the fold, unchanged from the joint stage's
own kill clauses — M1 does not introduce a new kill clause of its own beyond "any control fails ⇒ STOP").

## §0 THE OBJECT — a MEASUREMENT, not a ruling

`STAGE_SPEC_3_1_3_2_JOINT.md` §5 clause (iii): *"A MEASUREMENT, not a ruling — M1: if the twin's Q1 CPI
response NET of the exchange rate, `a`, is < 0, then with row 1.3's bridge (`au_s_pi = 1.00`) the Q1 term is
≈ `a/(1−g) < 0` STRICTLY and `fx_ok` passes by mechanism (R10 moot for this stage); if `a > 0` (a Q1 price
puzzle; the price block has a documented positive-response history, `monetary_irf_report.txt:62-73`), the
bridge multiplies it by 100 and `fx_ok` fails LOUDLY at Q1 — the defect is then in the price block, and that
re-scoping is the principal's. **M1 runs BEFORE the apply script**: run 1 = shipped; run 2 = `au_s_uip = 0`
(forces `s_gap(1) = 0`, so `AU_PI_GAP(1)|run2 = a`); one battery-free clone."*

§3's own M1 control: *"two probe runs (shipped; `au_s_uip = 0`), print `AU_PI_GAP(1)`, `AU_S_GAP(1)`,
`(AU_PCOM_L − AU_PCOM_BAR)(1)`, `AU_PI_US_GAP(1)`, `AU_I10Y_GAP(1)` at `%.6e`; deliver `a` and `g`; fails
visibly if run 2's `AU_S_GAP(1) ≠ 0`."*

**Supplementary measurements** (named by the orchestrator dispatching this build, corroborating M1 rather
than substituting for it — each an EXISTING artefact read or an EXISTING probe called, never a new solver
path): (a) production's own `s_gap(Q1)` on `eps_i`, REGIME=0 — `ADJUDICATION_3_1_L31B.md` finding (4) called
this `[inferred] ≈ 0` from `pv_i_uip`'s single contemporaneous term being foreign-only; `CURRENT_IRF_PINS.txt`'s
REGIME=0 block prints only the peak/two-phase lines for `eps_i`/`s_gap`, not Q1 at `%.3e`, so the probe
COMPUTES it by replicating `dynare/pins/repin_irf.m:73-90`'s own `T,R`/`g1` backward state-space (same
formula, no new solver path); (b) the twin's `irf_s(1)` at R0 (`monetary_irf.m`'s own `irf_s`) and at PF
(`pf_monetary_irf.m`'s own `irf.S`) on the SAME shipped model; (c) the `alpha_s_uip` ×100 bridge arithmetic,
verbatim vs bridged, using the LIVE compiled `au_s_uip` (financial.m:701-706's P64 override, 0.3400358480)
beside (d); (d) Φ and the `pv_i_uip` h-vector recomputed INDEPENDENTLY via the STAGE SPEC's own C5 licensed
route (`dynare/aux/build_pv_var.m` + `dynare/aux/aux_consumption.mod`, copied into a scratch directory under
`dd_twin/probes/` and run there — reads `dynare/`, writes scratch only), correcting row 3.1's text-parse-only
Φ control.

## §2 PREDICTIONS

| # | prediction | source |
|---|---|---|
| **P1** | `a < 0` (a "Q1 CPI falls when the FX channel is switched off" reading is consistent with a demand-side tightening: output and the wage/price loop both soften at Q1 net of any FX pass-through) — if so, `fx_ok`'s Q1 leg passes by mechanism once row 1.3's `au_s_pi=1.00` bridge is in place, and R10 is MOOT for this stage | STAGE_SPEC §5(iii) |
| **P2** | RUN2's `AU_S_GAP(1)` = 0 to at least 1e-9 (the control, not a forecast — every other contemporaneous term of `AU_S_GAP`'s law is lagged or foreign at Q1 on a clean baseline) | STAGE_SPEC §3 M1 |
| **P3** | production's own `s_gap(Q1)` on `eps_i` (REGIME=0) is `[0, 5e-7]` in magnitude — `ADJUDICATION_3_1_L31B.md` finding (4)'s `[inferred] ≈ 0`, now measured rather than inferred | ADJUDICATION_3_1_L31B.md finding (4) |
| **P4** | the twin's shipped `irf_s(1)` (R0) matches `monetary_irf_report.txt`'s own printed Q1 value to print precision (the self-test); PF's shipped `irf.S(1)` is of the same sign and a comparable order of magnitude to R0's (both read the same, un-rewritten `AU_S_GAP` law under the current pre-stage form) | orchestrator, corroborating (b) |
| **P5** | the fresh Φ/h-vector recompute (part d) reproduces the STAGE_SPEC's 16-coefficient `pv_i_uip` literal (§1 A9's table, `au_pac.mod:2864`) to ≤ 1e-10 per term — this is production's OWN generator, so a large `maxdiff` would mean the spec's transcribed literal has drifted from what `build_pv_var.m` currently emits, a STOP-worthy finding in its own right, not a stage prediction to be "graded" | STAGE_SPEC §3 C5 |

## §3 CONTROLS

**C0 (dbase integrity pre-flight, added after run 2's failure).** Trap-63 class: a PARTIAL block
pipeline (e.g. `run_pilot.m` stopped mid-way at `mining`) truncates `dd_twin/data/dbase_updated.mat`
— gitignored, so `git checkout` cannot restore it — and `twin_baseline.m`'s
`equation.evaluate(dbase, pe_eval_names())` then dies deep inside `dseries` with an opaque
`dseries::plus: wrong inputs` rather than a legible message. C0 is DERIVED, not a bare mtime check:
every late-block sentinel series (`AU_IB_NM`, `AU_IH`, `AU_PQ_NM`, `AU_S_GAP` — produced by
`business_inv`/`dwelling`/`prices`/`financial`, all blocks that run strictly AFTER `mining`) must be a
member of the loaded dbase (`ismember(name, dbase.name)`) and non-NaN at the dbase's own last date;
the dbase-vs-last-`.done`-token mtime comparison is printed BESIDE it as informational only (a fresh
dbase can legitimately postdate an old token). Prints `M1 C0 dbase integrity: PASS/FAIL`; on FAIL the
probe closes its report and errors with the token `M1: FAIL — C0 dbase truncated (missing=... nanTail=...)`
instead of letting a raw `dseries` error propagate. Runs immediately before RUN1's `monetary_irf;` call.

**RUN LOG.** Run 1: ABORTED, `Unrecognized function or variable 'eparams_m'` in `mining` — the probe's
original `function`-wrapped form gave the block pipeline an isolated workspace instead of the shared
one `run_pilot.m`'s script-of-scripts chaining depends on; fixed by dropping the block re-run entirely
and converting the probe to `pf_gn_wedge_probe.m`'s SCRIPT idiom (PART (b0) now just recompiles the
on-disk `consumption_joint.mod`, matching `run_shock_battery.m`/`build_joint.m`). Run 2: ABORTED,
`twin_baseline (line 99)` → `equation.evaluate` → `dseries::plus: wrong inputs` — run 1's partial block
pipeline had already rewritten `dbase_updated.mat` (20:42, after the L32B battery of record at 19:29)
and stopped at `mining`, leaving it without the later blocks' series; C0 above is the guard against a
recurrence. Run 3: pending, on a dbase freshly regenerated by a full `run_pilot` with the run-2 probe
code unchanged plus C0.

**C1 (the spec's own M1 control).** RUN2's `AU_S_GAP(1) = 0` to tolerance `1e-9`; RUN1/RUN2 print
`AU_PI_GAP(1)`, `AU_S_GAP(1)`, `(AU_PCOM_L−AU_PCOM_BAR)(1)`, `AU_PI_US_GAP(1)`, `AU_I10Y_GAP(1)` at `%.6e`;
`a`, `g` derived and printed. **C2 (self-test).** RUN1's live `irf_s(1)` reproduces
`parity/monetary_irf_report.txt`'s own printed Q1 value to `5e-7`. **C3 (solver triple).** after every
`monetary_irf;` call, `options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit ==
200` (`twin_baseline.m:70-72`, re-asserted every compile since `dynare()` resets `options_`). **C4 (PF
precondition).** `probes/pf_phase2_report.txt` carries `PF PHASE-2 PROBE: PASS` before `pf_monetary_irf;` is
called. **C5 (Φ independence, STAGE_SPEC's own control).** the fresh `build_pv_var.m` recompute (scratch
copy) vs the spec-text literal, keyed by belief-VAR name, `maxdiff` printed at `%.3e`; missing names ⇒ STOP.
**C6 (no residue).** `au_s_uip` is restored to its pre-override compiled value via `set_param_value`
immediately after RUN2; no twin model file (`.mod`/`.m`) is modified by this probe (`git status` on
`dd_twin/blocks/`, `dd_twin/model/` clean of anything but the new probe pair and the gitignored scratch/report
artefacts).

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY

M1 introduces no kill clause beyond its own controls. It carries no model change to revert and no pin to
mis-set; a control failure STOPS the measurement rather than reverting a build. The JOINT stage's own clause
3 is pasted verbatim below for reference (it governs the STAGE that M1 gates, not M1 itself):

> 3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (on a net-positive count too), with these
> pre-registered qualifications:
>    - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt`
> — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a
> twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT
> a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check
> Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the
> ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds
> one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin
> ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs
> (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
>
> (STAGE_SPEC_3_1_3_2_JOINT.md §4 clause 3, first bullet — quoted for M1's own reference; the JOINT stage's
> full clause 3, including the row-0.7/§1.-299 refinement and "the R8 block empties at this stage", governs
> the BUILD that follows M1, not this measurement.)

**Any of C1–C6 fails ⇒ STOP** and report which control failed and by how much; M1 is re-run once the
failure is understood, never silently re-tolerated.

## §5 OUTCOME (2026-09-05, run 6; register §1.-318) -- MEASURED

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `a < 0` (Q1 CPI falls net of FX) | `a = +4.170741e-03` %/q | **MISS** -- branch `a > 0` |
| P2 | RUN2 `AU_S_GAP(1) = 0` (tol 1e-9) | `+4.170741e-05` = `0.01 x a` exactly | **CONTROL MIS-SPECIFIED** -> re-specified, PASSES |
| P3 | prod `s_gap(1) in [0, 5e-7]` | `+3.735e-05` % | **HIT on sign / MISS on band** (75x the band top; still 5.9e-5 of the -0.63 % trough) |
| P4 | R0 self-test PASS; PF same sign+order | self-test `true`; PF `-4.126e-02` vs R0 `-4.125e-02`, both `fx_ok=true` | **HIT** |
| P5 | Phi maxdiff <= 1e-10 over 16 terms | 14 of 16 reproduce at `0.000e+00` (%.10g); `piQ`, `pi_m` not compared | **PARTIAL** |

**M1 BRANCH DECIDED: `a > 0`** -- the twin has a Q1 price puzzle, pre-existing in the shipped twin, not created
by the joint stage. `g = +5.841313e-02` (FX->CPI Q1 pass-through, correctly signed). Consequence for R10:
production's own `s_gap(Q1)` on `eps_i` is measured POSITIVE (`+3.735e-05`, REGIME=0), which **falsifies** the
twin's strict `fx_ok` Q1 leg (`all(irf_s(1:12) <= 0)`) against the reference model it certifies against --
this is the ground ruling R10-P (§1.-319) rules on.

**The two token failures, adjudicated (not silently re-tolerated):**
- **P2 / C1 was MIS-SPECIFIED, not failed.** The spec's own §5(iii) algebra states `s_gap(1) =
  au_s_pi*(AU_PI_GAP(1) - AU_PI_US_GAP(1))` when the UIP leg is off; the control predicate ("RUN2
  `AU_S_GAP(1) == 0`") omitted that surviving price leg -- it was **unsatisfiable by the spec's own algebra**,
  not a stronger test. Corrected control: RUN2 `AU_S_GAP(1)` = `au_s_pi*(AU_PI_GAP(1) - AU_PI_US_GAP(1))` to
  1e-9 -- `AU_PI_US_GAP(1) = 0`, `au_s_pi = 0.01`, predicted `4.170741e-05` against measured `4.170741e-05`,
  equal to every printed digit; **PASSES on the same run, no re-run needed.**
- **P5 / the Phi finding is an unparsed EMISSION FORM, not a missing companion state or a stale literal.**
  `build_pv_var.m:87,94-95` emits exactly two names, `piQ` and `pi_m` (the `devss` map), in DEVIATION form
  (`%+0.12f*(piQ(-1)-pi_ss_au)`) rather than the `%+0.12f*name(-1)` form every other term uses. Decisive: if
  the scratch companion lacked two states, `k` and `(I-beta*Phi)^-1` would change and none of the other 14
  coefficients could reproduce at `0.000e+00` -- 14 do, so Phi and the companion are identical [inferred from
  an exact 14-way identity]. report:62's "16 terms" label sits over 14 printed rows -- the JOINT stage's C5
  must key the deviation form too (`\*\(?(\w+)\(-1\)`) and print all 16; unverified mass today is
  `0.0071 %` of Sigma|coef| -- disclosed, not waved through.

**VERDICT: M1 MEASURED** -- a measurement row, no model change, no pin, no leg moves. C0/C2/C3/C4/C6 PASS as
reported; the record of record is restored byte-for-byte and RUN1's shipped verdict (`PARITY 1 TIER 1
STRUCTURAL PASS`) is `true`. Recorded in row 3.2's note (register §1.-318); ruling R10-P adopted at §1.-319.
Open finding filed, not resolved by any ruling: the Q1 price puzzle in the twin's price block -- needs
production's own `pi_au(Q1)` on `eps_i` measured before it is called a twin defect.
