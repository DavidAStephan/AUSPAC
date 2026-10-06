# DIGEST — ladder row 4c-H3, battery of record L38C

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 -->
Battery before: L37D. Battery of record: L38C (L38A/L38B ABORTED in the new leg's own code,
archived `hyb_monetary_irf_report_L38A_run1_aborted.txt` / `_L38B_run2_aborted.txt`).

## (1) Token diff, L37D.done vs L38C.done (stamps normalised)

`dd_twin/L37D.done` → `dd_twin/L38C.done`:
- line 25 NEW: `parity/hyb_monetary_irf_report.txt [S] Q200-CLASSIFICATION FOR THE RECORD: UNDECIDED`
- `check_workflow_status` (Check O): `45/76 rows LANDED/RULED, 12 OPEN, 12 BLOCKED` → `46/78 rows LANDED/RULED, 13 OPEN, 12 BLOCKED`
- `check_mce_form` (Check MF) line: unchanged text + appended ` [S4 hybrid: PASS]`
- No other line differs.
No `ABORTED`/`UNREGENERATED` string in any `dd_twin/L38C_*.log`.
Compile triple: `dd_twin/L38C_export.log`: `endo 373 (aux 66) | exo 122 | param 738 | mod_sha1 737d70bf9331` — unchanged from L37D.
`pf_termpe: AU_PQ_NM | AU_IH | AU_IB_NM` (`dd_twin/L38C_pf.log`): all rows `-> OWN`, values match L37D pattern (no REFUSAL).

## (2) `dd_twin/parity/hyb_monetary_irf_report.txt`

PF PHASE-2 PROBE: `PASS asserted`.
C-H8: (i) byte-identical no-arg build `true`; (ii) `isequaln` field match `true`; (iii) sidecar `FORM fin-OFF` `true`, sidecar line `PRODUCER hyb_monetary_irf | FORM fin-OFF | SOURCE mod_sha1 737d70bf9331 | ANCHOR off | built 2026-09-06T16:39:13`. `C-H8 : true`.
Hybrid build: `mode=hybrid pac=0 fin.on=1 fin.H=40`.
C-H11: hyb file last byte newline `true`; mce bytes unchanged `true`; `C-H11 : true`.
`H` read: `info.fin.H = 40 (want 40)`. Run D `leadrho` read from `financial_block_report.txt`'s `au_taylor_rho = 0.957600`.
Compile invariants: `maximum_lead=1`, `orig_maximum_endo_lead=39 (H-1=39)`, `AUX_ENDO_LEAD=38 (H-2=38)`, `maximum_lag=1`, `PE_MCE_* count=0` — `true`.
Baseline: `res_carry='hosts', res_window=12, res_decay=1, trend true, eff_regime rba, rest_g bgp`; shock `+0.2500 %/q` on `res_AU_I_GAP` at Q1. `a.ipe` empty `true`.

Four terminal runs (all `no-shock`/`shocked relres` < 1e-10 wall — pass):
| run | T | terminal | leadrho | no-shock relres | shocked relres | hump | hump_q | trough | trough_q | ratio |
|---|---|---|---|---|---|---|---|---|---|---|
| A | 200 | flat | n/a | 7.813e-16 | 1.149e-12 | +0.027816% | Q200 | −0.106280% | Q8 | 0.261725 |
| B | 300 | flat | n/a | 1.164e-15 | 1.230e-15 | +0.001470% | Q300 | −0.106280% | Q8 | 0.013832 |
| C | 400 | flat | n/a | 1.191e-15 | 1.639e-15 | +0.000789% | Q135 | −0.106280% | Q8 | 0.007421 |
| D | 200 | ar | 0.957600 | 7.602e-16 | 1.869e-12 | +0.003152% | Q200 | −0.106280% | Q8 | 0.029656 |

C-H6: relres wall met on all 8 solves; COLD maxit-3 control relres `2.061e-03` — FIRES (seen to fail) — `true`.
Rule evaluated in code: TERMINAL-1 `false [200>=198 300>=298 135>=398]`; TERMINAL-2 `true [rD=0.029656 0.5*rA=0.130862 | dtr=1.172e-12 vs 5.314e-03]`; PHASE-1 `false`; PHASE-2 `true [0.006411]`. **CLASSIFICATION: UNDECIDED**.
C-H5 synthetics: interior/stable → `PHASE-PROPERTY` (want same); hump-at-T → `TERMINAL-ARTEFACT` (want same). `true`.

Eight legs @T=200 run A (hyb-PF peak @quarter | R1 | rel-R1 | sign | R2 | rel-R2 | sign):
| leg | peak | R1 | rel-R1 | sign | R2 | rel-R2 | sign |
|---|---|---|---|---|---|---|---|
| consumption | −1.3565% @Q15 | −0.5267 @Q8 | 1.5754 | true | −0.7450 | 0.8208 | true |
| business inv | −2.6295% @Q8 | −2.3207 @Q10 | 0.1331 | true | −2.4469 | 0.0746 | true |
| dwelling inv | −0.8931% @Q6 | −0.9703 @Q6 | 0.0796 | true | −0.9288 | 0.0385 | true |
| prices (pi) | −0.1278%/q @Q11 | −0.0951 @Q4 | 0.3442 | true | −0.0750 | 0.7034 | true |
| unemployment | +0.1614pp @Q7 | +0.2880 @Q10 | 0.4394 | true | +0.3719 | 0.5659 | true |
| term structure | +0.4063pp ann | +0.2753 | 0.4760 | true | +0.2609 | 0.5574 | true |
| exchange rate | −0.1063% @Q8 | −1.7500 @Q7 | 0.9393 | true | −1.5670 | 0.9322 | true |
| GDP | −0.6799% @Q14 | −0.5991 @Q8 | 0.1348 | true | −0.7006 | 0.0296 | true |
employment (AU_N): peak −0.1898% @Q8, sign leg `employment FALLS : true`.

`fx_ok` (R10-P five-term form): `true`; path Q1/Q2/Q4/Q8/Q12 = `−0.0345/−0.0596/−0.0898/−0.1063/−0.0991`; diagnostic `strict all(fx<=0)` `true`; `fx(1) = −3.453e-02`; pos quarters Q1..Q12 `[]`.
C-H4: negated-leg scratch → `t1_ok(scratch) = false` (real `t1_ok = true`). `true`.
C-H1: recomputed `max(irf.S,0)/|min(irf.S)| = 0.261724560544` vs script `fxp_ratio = 0.261724560544`, `|diff| = 0.000e+00` (wall 1e-12) `true`; `W=1:60` sub-path ratio `0.000000000000`, differs from full-path by `2.617e-01` (>1e-12) `true`. `C-H1 : true`.
C-H3: synthetic `[-1 -0.5 1.05]` ratio `1.050000` BREACHES HY pin's own `>0.261725+0.02` AND `>0.929477+0.02`. `true`.

`FX_Q1_POS_PIN` reader: `23 comment lines skipped, live rows found = 2, live HY rows = 0` (pre-write state). `FX_Q1_POS_PIN: WRITTEN — irf.S(1) = −3.452701e-02, tol = 1.594e-09`.
C-H2 (fx_q1_pos_pin.txt): HY field2 == printed measurement to 1e-12 `true`.
`FX_PHASE_PIN | HY: DEFERRED` — classification UNDECIDED; ratio `0.261725` PRINTED, NOT WRITTEN; `fx_phase_ok(HY) forced true`. hump `+0.027816% @Q200`, trough `−0.106280% @Q8`, ratio (gates if written) `0.261725`.
C-H2 (fx_phase_pin.txt): `true (vacuous under UNDECIDED)`.

C-H9: `consumption_joint.mod` hash entry=exit=`737d70bf9331ce2db74b1ced8e85d0b3292debca` `true`; mce restored byte-identical `true`; new git-status lines beyond generated/gitignored set `(none)`; `consumption_joint_hyb.mod` deliberately left on disk `true`. `C-H9 : true`.
C-H7 (three `check_mce_form.py` invocations): (1) hyb present → exit 0, `[S4 hybrid: PASS]` `true`; (2) hyb moved aside → exit 0, `[S4 hybrid: SKIPPED]` `true`; (3) `PE_MCE_`-contaminated → exit 1, `[S4 hybrid: FAIL]` `true`. `C-H7 : true`.

C-H10 (post-run pins, verbatim — see §3 below): `fx_q1_pos_pin.txt`: `23 comment lines skipped, live rows found = 3`; `fx_phase_pin.txt`: `42 comment lines skipped, live rows found = 2`; `numel(fields)==4` true on both; HY-tag substring test (pairwise non-containing, both ways) `true`; R0/PF rows vs `snapshot_pre_4c_H3/`: `fx_q1_pos_pin.txt R0: PASS | PF: PASS`; `fx_phase_pin.txt R0: PASS | PF: PASS`. `C-H10 : true`.

Token: `HYB PARITY (§6.3 monetary, hybrid-PF vs certified R1/R2): TIER 1 STRUCTURAL WALLS PASS; 8 of 8 TIER-3 COMPARATORS OUTSIDE BAND`.
`Q200-CLASSIFICATION FOR THE RECORD: UNDECIDED`.

## (3) Pin files, full text after the battery (`fx_q1_pos_pin.txt` last 3 live rows / `fx_phase_pin.txt` last 2)

`dd_twin/aux/fx_q1_pos_pin.txt`:
```
R0 | -4.124619347179e-02 | 2.000e-09 | 3.735000e-05
PF | -4.125805429825e-02 | 1.594e-09 | 3.735000e-05
HY | -3.452700764920e-02 | 1.594e-09 | 3.735000e-05
```
`dd_twin/aux/fx_phase_pin.txt`:
```
R0 | 0.000000000000e+00 | 2.000e-02 | 9.294770e-01
PF | 0.000000000000e+00 | 2.000e-02 | 9.294770e-01
```
(no `HY` row — DEFERRED per §0's fallback). R0/PF rows in both files byte-match `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/snapshot_pre_4c_H3/{fx_q1_pos_pin,fx_phase_pin}.txt`'s corresponding rows (confirmed by direct read + the report's in-script PASS/PASS above).

## (4) `diff_legs` vs BEFORE snapshots

`equivalence_legs.csv` vs `snapshot_pre_4c_H3/equivalence_legs_BEFORE_4c_H3.csv`: `145 leg(s) before, 145 after` — `no leg changed — verdict, peak quarter or value. IDENTICAL.` (0 legs moved.)
`biphasic_legs.csv` vs `snapshot_pre_4c_H3/biphasic_legs_BEFORE_4c_H3.csv`: `diff_legs.py` cannot diff this file (hardcoded `AFTER=dd_twin/parity/equivalence_legs.csv`, raises `KeyError: 'twin_q'` on the biphasic schema — a tool limitation, not a finding). Direct `diff`: both files 136 lines, **byte-identical**, exit 0.
`check_equivalence.py` (Check Z): `CHECK Z: FAIL (41 finding(s))` — all printed findings are pre-existing `S3: OPEN DEFECT … ratchet is at ZERO` entries (`eps_i/*`, `eps_g/*`, `eps_tot_perm/*`); no new finding text attributable to this stage (P8: TOTALGAP/INSIDE/coverage/finding-count untouched — count not independently re-verified against L37D's Check Z count in this pass beyond visual match of the 41-line list).

## (5) `git status --short dd_twin/ research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`

Modified (7 functional + reports): `dd_twin/aux/check_mce_form.py` (+10/−2, E5a/E5b), `dd_twin/aux/fx_phase_pin.txt` (+9, E7 header), `dd_twin/aux/fx_q1_pos_pin.txt` (+7, E6 header), `dd_twin/model/build_joint_mce.m` (+4, E1), `dd_twin/probes/run_pf_battery.m` (+4, E3), `dd_twin/run_step.sh` (+2/−1, E4); plus regenerated `*_report.txt`/mint/json artefacts from the battery run and `dd_twin/aux/twin_model_object.json`.
Untracked: `dd_twin/L35A.done, L37A.done, L37B.done, L38A.done, L38B.done, L38C.done`; `dd_twin/parity/hyb_monetary_irf.m`, `hyb_monetary_irf_report.txt`; `dd_twin/probes/hybrid_exhibit_report.txt`, `mce_native_xcheck_report.txt`; the row's prereg/spec/apply/snapshot files under `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`.
`git check-ignore -v`: `dd_twin/model/consumption_joint_hyb.mod` → `.gitignore:324`; `dd_twin/model/consumption_joint_hyb_info.mat` → `.gitignore:309` (`dd_twin/**/*.mat`). Both generated files gitignored, none staged.
