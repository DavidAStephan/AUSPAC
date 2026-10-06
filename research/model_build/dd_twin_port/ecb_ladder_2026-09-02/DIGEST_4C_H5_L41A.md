<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
<!-- numbers only, per file:line. No verdict. Prereg: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_4C_H5_TERMINAL_RULE_AMENDED.md. -->

# DIGEST — ladder row 4c-H5, battery of record L41A

## (1) Token diff, `dd_twin/L38D.done` vs `dd_twin/L41A.done` (stamps normalised)

`diff <(sed -E 's/\[[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}\]/[S]/' dd_twin/L38D.done) <(... dd_twin/L41A.done)`:
- `1c1`: title only, `== L38D TOKENS ==` → `== L41A TOKENS ==`.
- `L38D.done:25` → `L41A.done:25`: `parity/hyb_monetary_irf_report.txt [S] Q200-CLASSIFICATION FOR THE RECORD: UNDECIDED` → `... TERMINAL-ARTEFACT`.
- `L38D.done:53` → `L41A.done:53`: `check_workflow_status CHECK O (workflow ledger): PASS -- 47/79 rows LANDED/RULED, 14 OPEN, 11 BLOCKED` → `PASS -- 50/80 rows LANDED/RULED, 10 OPEN, 11 BLOCKED`.
- No other line differs. Compile triple line `L38D.done:35` = `L41A.done:35` = `endo 373 (aux 66) | exo 122 | param 738 | mod_sha1 737d70bf9331` (also `dd_twin/L41A_export.log:21`) — **unchanged**.

Every named guard line, `dd_twin/L41A_guards.log` (identical between L38D and L41A per the diff above):
| letter | log line | text |
|---|---|---|
| C | `:3` | `check_coverage CHECK C: PASS` |
| T | `:6` | `check_twin_claims CHECK T: PASS` |
| Z | `:12` | `check_equivalence CHECK Z: FAIL (41 finding(s))` |
| U | `:13` | `[twin-irf] Check U PASS.` |
| H | `:16` | `check_identity_histories CHECK H: PASS` |
| O | `:17` | `check_workflow_status CHECK O (workflow ledger): PASS -- 50/80 rows LANDED/RULED, 10 OPEN, 11 BLOCKED` |
| BR | `:18` | `check_unit_bridges CHECK BR: FAIL (1 finding(s))` |
| MJ | `:19` | `check_minted_loadings CHECK MJ: PASS (0 unexplained finding(s), 0 new zero, 0 un-zeroed)` |
| MF | `:20` | `check_mce_form CHECK MF (MCE form): PASS — on-disk form (fin-OFF) matches the declared form of record [S4 hybrid: PASS]` |
| Q | `:21` | `check_pin_freshness CHECK Q: PASS (0 hard-stale, 20 drift-only, 0 not-in-leg-set)` |

`grep -h 'ABORTED\|UNREGENERATED' dd_twin/L41A_*.log`: 0 matches (grep exit 1).

## (2) `dd_twin/parity/hyb_monetary_irf_report.txt` in full detail

**Four terminal runs** (`:38-45`):
| run | T | terminal | leadrho | no-shock relres | shocked relres | hump | hump_q | trough | trough_q | ratio |
|---|---|---|---|---|---|---|---|---|---|---|
| A | 200 | flat | n/a | 7.813e-16 | 1.149e-12 | +0.027816% | Q200 | −0.106280% | Q8 | 0.261725 |
| B | 300 | flat | n/a | 1.164e-15 | 1.230e-15 | +0.001470% | Q300 | −0.106280% | Q8 | 0.013832 |
| C | 400 | flat | n/a | 1.191e-15 | 1.639e-15 | +0.000789% | Q135 | −0.106280% | Q8 | 0.007421 |
| D | 200 | ar | 0.957600 | 7.602e-16 | 1.869e-12 | +0.003152% | Q200 | −0.106280% | Q8 | 0.029656 |
(wall on all 8 relres values: 1e-10, `:38-45` each `: true`.)

**THE AMENDED RULE, evaluated in code** (`:52-58`):
- `cond TERMINAL-1' (hq >= T-2 OR ratio < tol, for A/B/C)` : **true** `[200>=198 300>=298 135>=398 | ratios 0.261725 0.013832 0.007421 vs tol 0.02]` (`:54`)
- `cond TERMINAL-2 (r(D) < 0.5*r(200) & |trD-trA| < 5%|trA|)` : **true** `[rD=0.029656 0.5*rA=0.130862 | dtr=1.172e-12 vs 5.314e-03]` (`:55`)
- `cond PHASE-1 (hq stable +/-2, interior hq < T-10)` : **false** `[hq 200 300 135]` (`:56`)
- `cond PHASE-2' (|rC-rB| < 0.01 AND min(rB,rC) >= tol)` : **false** `[|rC-rB|=0.006411 | min(rB,rC)=0.007421 vs tol 0.02]` (`:57`)
- `CLASSIFICATION : TERMINAL-ARTEFACT` (`:58`)

**THE NEW TWO-OBJECT TABLE, all four runs** (`:66-72`, verbatim):
| run | T | last-column excursion | interior feature | which wins | full-path |
|---|---|---|---|---|---|
| A | 200 | +0.027816% @Q200 r=0.261725 | +0.025332% @Q197 r=0.238351 | LAST-COLUMN | +0.027816% @Q200 r=0.261725 |
| B | 300 | +0.001470% @Q300 r=0.013832 | +0.001362% @Q297 r=0.012815 | LAST-COLUMN | +0.001470% @Q300 r=0.013832 |
| C | 400 | +0.000360% @Q400 r=0.003386 | +0.000789% @Q135 r=0.007421 | INTERIOR | +0.000789% @Q135 r=0.007421 |
| D | 200 | +0.003152% @Q200 r=0.029656 | +0.003051% @Q197 r=0.028707 | LAST-COLUMN | +0.003152% @Q200 r=0.029656 |

As printed, `:69,70,72`: at T=200/300/200 (runs A/B/D) the **interior feature** column reads `+0.025332% @Q197` / `+0.001362% @Q297` / `+0.003051% @Q197` — the SHOULDER of the terminal excursion, not the Q135 object. As printed, `:71`: at T=400 (run C) the interior feature column reads `+0.000789% @Q135` — the Q135 object itself.

**C-H12's three numbers** (`:60-64`): `FX_PHASE_TOL` read from the pin header = `0.02`; the live `R0` row's own `tol` field = `2.000e-02`; agreement precision `1e-12` (`:62`, `true`); equals production's ported `0.02` (`:62`, `true`). `C-H12 : true` (`:64`).

**C-H5's three synthetics** (`:74-79`):
- synthetic 1 (interior, stable hq=50 all T, ratios 0.30 >> tol) → `PHASE-PROPERTY` (want `PHASE-PROPERTY`) (`:75`)
- synthetic 2 (hq = T for A/B/C, rD<0.5*rA, trough near-unmoved) → `TERMINAL-ARTEFACT` (want `TERMINAL-ARTEFACT`) (`:76`)
- synthetic 3 (interior stable hump BELOW the floor, r ~ 0.010) → `UNDECIDED` (want `UNDECIDED`; old rule called this `PHASE-PROPERTY`) (`:77-78`)
`C-H5 : true` (`:79`).

**Eight legs @T=200 run A** (`:81-91`, `pf_monetary_irf.m:215-224`'s construction; R1/R2 READ from certified artefacts):
| leg | hyb-PF peak | R1 | rel-R1 | sign | R2 | rel-R2 | sign |
|---|---|---|---|---|---|---|---|
| consumption | −1.3565% @Q15 | −0.5267 @Q8 | 1.5754 | true | −0.7450 | 0.8208 | true |
| business inv | −2.6295% @Q8 | −2.3207 @Q10 | 0.1331 | true | −2.4469 | 0.0746 | true |
| dwelling inv | −0.8931% @Q6 | −0.9703 @Q6 | 0.0796 | true | −0.9288 | 0.0385 | true |
| prices (pi) | −0.1278%/q @Q11 | −0.0951 @Q4 | 0.3442 | true | −0.0750 | 0.7034 | true |
| unemployment | +0.1614pp @Q7 | +0.2880 @Q10 | 0.4394 | true | +0.3719 | 0.5659 | true |
| term structure | +0.4063pp ann | +0.2753 | 0.4760 | true | +0.2609 | 0.5574 | true |
| exchange rate | −0.1063% @Q8 | −1.7500 @Q7 | 0.9393 | true | −1.5670 | 0.9322 | true |
| GDP | −0.6799% @Q14 | −0.5991 @Q8 | 0.1348 | true | −0.7006 | 0.0296 | true |
employment (AU_N, `:93`): peak −0.1898% @Q8, sign leg `employment FALLS : true`.

**Walls — `t1_ok` and components** (`:81` construction ref; `:84-91` 8 sign flags all `true`; `:93` 9th sign flag `true`; `:98-100` C-H4 negative control `t1_ok(scratch) = false`, real `t1_ok = true`).
**`fx_ok`'s five terms** (`:95-96`): `WALL fx_ok (R10-P's five-term form, pf_monetary_irf.m:281-286): true` — path Q1/Q2/Q4/Q8/Q12 = `-0.0345/-0.0596/-0.0898/-0.1063/-0.0991`; diagnostic `strict all(fx<=0)` `true`; `fx(1) = -3.453e-02`; pos quarters Q1..Q12 = `[]`.

**HY pin block**:
- `fx_q1_pos_pin.txt` (`:113-115`): reader `23 comment lines skipped, live rows found = 3, live HY rows = 1`; `FX_Q1_POS_PIN: HOLDS -- irf.S(1) = -3.452701e-02` within pinned `-3.452701e-02 +/- tol 1.594e-09`. `C-H2 : true` (`:117`).
- `fx_phase_pin.txt` (`:119-125`): reader (pre-write) `57 comment lines skipped, live rows found = 2, live HY rows = 0`; `FX_PHASE_PIN: WRITTEN (first HY pin, appended) -- ratio = 0.261725 (full T=200 path, classification TERMINAL-ARTEFACT), tol = 2.000e-02`; `fx_phase hump = +0.027816% @Q200 | trough = -0.106280% @Q8 | ratio (GATES if written) = 0.261725`; `fx_phase_ok (HY) = true` (`:125`). `C-H2 : true` (`:126-127`).
- Post-run reprint (`:232-234`): `fx_q1_pos_pin.txt: 23 comment lines skipped, live rows found = 3`; `fx_phase_pin.txt : 57 comment lines skipped, live rows found = 3` (2→3, the new HY row); `numel(fields)==4` true both; HY-tag substring test `true`.

**C-H1..C-H12, deciding line**:
| id | line | text |
|---|---|---|
| C-H1 | `:102-106` | recomputed `max(irf.S,0)/|min(irf.S)| = 0.261724560544` vs script `0.261724560544`, `|diff|=0.000e+00` (wall 1e-12); W=1:60 sub-path ratio `0.000000000000` differs by `2.617e-01`. `C-H1 : true` |
| C-H2 (fx_q1) | `:117` | `true` |
| C-H2 (fx_phase) | `:126-127` | `true (or vacuous under UNDECIDED)` |
| C-H3 | `:108-111` | synthetic `[-1 -0.5 1.05]` ratio `1.050000` BREACHES `>0.261725+0.02` and `>0.929477+0.02`. `C-H3 : true` |
| C-H4 | `:98-100` | `t1_ok(scratch)=false`, real `t1_ok=true`. `C-H4 : true` |
| C-H5 | `:74-79` | three synthetics, see above. `C-H5 : true` |
| C-H6 | `:47-50` | relres wall on all 4 runs; COLD maxit-3 control relres `2.061e-03` FIRES. `C-H6 : true` |
| C-H7 | `:135-139` | three `check_mce_form.py` invocations: exit 0 `[S4 hybrid: PASS]`; exit 0 `[S4 hybrid: SKIPPED]`; exit 1 `[S4 hybrid: FAIL]`. `C-H7 : true` |
| C-H8 | `:7-15` | no-arg build byte-identical; `isequaln` match; sidecar `FORM fin-OFF`. `C-H8 : true` |
| C-H9 | `:129-133` | hash entry=exit=`737d70bf9331ce2db74b1ced8e85d0b3292debca`; mce restored byte-identical; new git-status lines `(none)`. `C-H9 : true` |
| C-H10 | `:141-241` | pins re-printed verbatim + reader counts + R0/PF PASS/PASS vs `snapshot_pre_4c_H3/`. `C-H10 : true` |
| C-H11 | `:19-20` | hyb file last byte newline; mce bytes unchanged. `C-H11 : true` |
| C-H12 | `:60-64` | see three numbers above. `C-H12 : true` |

Token (`:243-247`): `HYB PARITY (§6.3 monetary, hybrid-PF vs certified R1/R2): TIER 1 STRUCTURAL WALLS PASS; 8 of 8 TIER-3 COMPARATORS OUTSIDE BAND`. `Q200-CLASSIFICATION FOR THE RECORD: TERMINAL-ARTEFACT`.

## (3) Both pin files, full text after the battery, and per-row diff vs `snapshot_pre_4c_H5/`

`dd_twin/aux/fx_q1_pos_pin.txt` (26 lines; `diff` vs `snapshot_pre_4c_H5/fx_q1_pos_pin.txt`: **0 lines differ, byte-identical**):
```
# fx_q1_pos_pin.txt -- R10-P (register §1.-319) ratchet on the twin's Q1 FX positive
# dust. Guards monetary_irf.m's R0 leg and pf_monetary_irf.m's PF leg (fx_ok's Q1-only
# relaxation to production's window form, check_bk_var.m:180 / commit 4d184af1); the
# load-bearing twin_s_peak<0 / irf.S(qs)<0 legs are UNCHANGED (production's 2026-08-10
# predicate, commit 886c6c37).
#
# Ratchet, not a threshold: the pinned value may not GROW past pinned+tol. A SHRINK is
# printed as a RE-PIN candidate and never auto-rewritten -- adjudicate, then re-pin by hand.
# tol = 2*options_.dynatol.f, read from the solver at run time by both scripts, never typed.
#
# Ground (M1 run 6, ADJUDICATION_M1_RUN6_AND_MEMO_R10.md, §(A)): production's own
# s_gap(Q1) on eps_i, REGIME=0 = +3.735e-05 -- POSITIVE, which falsified the twin's old
# strict all(sw<=0) predicate against the very model it certifies against.
#
# Format: regime | twin_q1_value | tol | production_q1_value
# Rows R0 / PF are written by monetary_irf.m / pf_monetary_irf.m on their OWN first run
# after this apply -- never typed here.
# ROW 4c-H3: a third live tag HY -- the HYBRID exhibit (dd_twin/parity/hyb_monetary_irf.m,
# consumption_joint_hyb.mod, T = 200). SUBSTRING CHECK, BOTH WAYS: the live tags R0 / PF / HY
# are pairwise non-containing, which matters because THIS file's PF reader is a SUBSTRING
# regexp ('PF \| ...') over the joined live text, not a per-line match. The HY reader is
# per-line startsWith('HY ') with an assert of at most ONE live HY row.
# The HY row is written by hyb_monetary_irf.m on its own first run -- never typed here.
R0 | -4.124619347179e-02 | 2.000e-09 | 3.735000e-05
PF | -4.125805429825e-02 | 1.594e-09 | 3.735000e-05
HY | -3.452700764920e-02 | 1.594e-09 | 3.735000e-05
```
Row lines: R0 `:24`, PF `:25`, HY `:26` — same line numbers, same bytes, in both the live file and `snapshot_pre_4c_H5/fx_q1_pos_pin.txt`.

`dd_twin/aux/fx_phase_pin.txt` (60 lines; BEFORE `snapshot_pre_4c_H5/fx_phase_pin.txt` was 44 lines):
```
# fx_phase_pin.txt -- ladder row 4a-B8 (register §1.-326) ratchet on the twin's
# |hump|/|trough| FX PHASE ratio, ported from production's fx_phase_ok
# (check_bk_var.m:173-181, check_bk.m:118-137). Guards monetary_irf.m's R0 leg and
# pf_monetary_irf.m's PF leg. A SEPARATE file from fx_q1_pos_pin.txt on purpose: both
# existing readers do `regexp(live_txt,'R0 \| ...','once')`, which takes the FIRST live
# R0 row -- a second R0 row in the same file (a different object, a different tolerance,
# a different ratchet ground) is a live-row ambiguity no assert would catch.
#
# Object: fx_ratio = max(hump,0) / max(|trough|,eps); hump = max and trough = min OVER
# THE WHOLE path (NOT the Q1-12 window -- that window belongs to fx_ok, not this
# ratchet). fx_ratio is dimensionless (a ratio of two `%` numbers) -- no unit-class
# bridge needed, the one instrument in this ladder with no /100 question.
#
# Ratchet, not a threshold: the pinned value may not GROW past pinned+tol. A SHRINK is
# printed as a RE-PIN candidate and never auto-rewritten -- adjudicate, then re-pin by hand.
#
# FX_PHASE_TOL = 0.02 is a PORT, typed from check_bk_var.m:176 / check_bk.m:120 --
# production's own tolerance, not derived and not tuned.
#
# Production's own three ratios, for comparator context ONLY (each is a WALL on its own
# gate_ok, never a target for the twin's pin -- the twin's FEER leg is unported, so its
# pin is EXPECTED to differ):
#   R0 (check_bk_var.m:175, gate_ok at check_bk_var.m:198): 0.929477
#   R2 (check_bk.m:119,     gate_ok at check_bk.m:143):     0.769819
#   R1 (check_bk.m:119,     gate_ok at check_bk.m:143):     0.371863
#
# Format: regime | twin_ratio | tol | production_regime0_ratio (fixed context, not a per-regime map)
# Field 4 carries production's REGIME=0 gate value (0.929477) on BOTH rows as fixed
# context; the twin's PF leg is a perfect-foresight solve, not production's R2/R1
# expectation regime, so no per-regime counterpart is claimed for the PF row -- mapping
# it to R2/R1 would need a ruling [adjudication ADJUDICATION_4A_B8_L36A.md (b), §1.-326].
# Rows R0 / PF are written by monetary_irf.m / pf_monetary_irf.m on their OWN first run
# after this apply -- never typed here.
# ROW 4c-H3: a third live tag HY -- the HYBRID exhibit (dd_twin/parity/hyb_monetary_irf.m,
# consumption_joint_hyb.mod, T = 200). SUBSTRING CHECK, BOTH WAYS: the live tags R0 / PF / HY
# are pairwise non-containing, which matters because THIS file's PF reader is a SUBSTRING
# regexp ('PF \| ...') over the joined live text, not a per-line match. The HY reader is
# per-line startsWith('HY ') with an assert of at most ONE live HY row.
# The HY row is written by hyb_monetary_irf.m on its own first run -- never typed here.
# The HY row carries the FULL-PATH ratio at the exhibit's own T = 200, the same object as
# R0/PF; §0's terminal classification is recorded beside it; a change of T re-poses this pin
# and takes an adjudicated re-pin (the R17 class), never a widened tolerance.
# ⚖ R19 OPTION (b') ADOPTED 2026-09-07 (§1.-338), on row 4c-H4's measurement (§1.-337).
# THE HY ROW GUARDS THE PUBLISHED PEAK SIGN AT THIS EXHIBIT'S OWN T = 200, AND ONLY THERE.
# Row 4c-H4 measured that the hybrid's FX path carries TWO objects whose max is what gets
# reported: a LAST-COLUMN EXCURSION whose amplitude is NON-MONOTONE in T (+0.027816 % @Q200 at
# T=200, below +0.000789 % at T=250, back up to +0.001470 % @Q300 at T=300, below again at
# T=400 and T=600) and a STATIONARY INTERIOR FEATURE at Q135 (+0.000789 %, ratio 0.007421, the
# same at T = 250/400/600). At T = 200 the last-column excursion wins and the full-path ratio
# is 0.261725; at T = 400 the interior feature wins and it is 0.007421. THE TWO ARE DIFFERENT
# OBJECTS AND THIS ROW PINS NEITHER OF THEM SEPARATELY -- it pins the full-path ratio, which is
# what R0 and PF also pin, at the T the exhibit publishes. A change of T therefore re-poses this
# pin in a way a tolerance cannot absorb: re-pin by adjudication (the R17 class).
# The amended rule that classifies this object reads FX_PHASE_TOL from THIS FILE (never a typed
# second copy) and is asserted against the R0 row's own tol field at C-H12; the interior and
# last-column components are printed as two named rows in the exhibit's report, so a
# classification can never again turn on which of them is momentarily larger.
R0 | 0.000000000000e+00 | 2.000e-02 | 9.294770e-01
PF | 0.000000000000e+00 | 2.000e-02 | 9.294770e-01
HY | 2.617245605436e-01 | 2.000e-02 | 9.294770e-01
```
Per-row diff vs `snapshot_pre_4c_H5/fx_phase_pin.txt` (`diff`, 44 lines → 60 lines): `R0` line `:43`→`:58` **byte-identical**; `PF` line `:44`→`:59` **byte-identical**; `HY` line `:60` **NEW** (absent before, `diff` reports `44a60`); header gains 15 comment lines (`42a43,57`, the R19(b') disclosure) — text only, no numeric field on the R0/PF rows touched.

## (4) `diff_legs` on both csvs vs the BEFORE copies

`python3 dd_twin/aux/diff_legs.py research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_4c_H5.csv`: `145 leg(s) before, 145 after` — `no leg changed -- verdict, peak quarter or value. IDENTICAL.` **0 legs moved.**
`diff research/model_build/dd_twin_port/ecb_ladder_2026-09-02/biphasic_legs_BEFORE_4c_H5.csv dd_twin/parity/biphasic_legs.csv`: 0 lines differ — **byte-identical** (diff_legs.py's schema does not cover this file's columns; plain `diff` used instead, exit 0).
`diff research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_4c_H5.csv dd_twin/parity/equivalence_legs.csv`: 0 lines differ — **byte-identical**.
`python3 dd_twin/aux/check_equivalence.py` (live re-run, read-only, no mutation observed in git status before/after): `S4 TOTAL GAP (DEFECT 41 + UNPORTED 62) = 103 against a pin of 103`; `S5 INSIDE ratchet (monotone UPWARD): 22 against a pin of 22`; `CHECK Z: FAIL (41 finding(s))` — same count as `dd_twin/L41A_guards.log:12` and `dd_twin/L38D.done`'s prior Check Z line (unchanged by the token diff in §1).

## (5) `git status --short dd_twin/ research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`

Modified: `dd_twin/aux/fx_phase_pin.txt`, `dd_twin/aux/twin_model_object.json`, and 38 regenerated `*_report.txt` / mint artefacts under `dd_twin/blocks/`, `dd_twin/data/`, `dd_twin/gates/`, `dd_twin/parity/` (incl. `hyb_monetary_irf.m`, `hyb_monetary_irf_report.txt`, `equivalence_report.txt`), `dd_twin/probes/`.
Untracked: `dd_twin/L35A.done`, `L37A.done`, `L37B.done`, `L38A.done`, `L38B.done`, `L41A.done`; `dd_twin/probes/hybrid_exhibit_report.txt`, `mce_native_xcheck_report.txt`; `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_4C_H5_TERMINAL_RULE_AMENDED.md`, `biphasic_legs_BEFORE_4c_H5.csv`, `equivalence_legs_BEFORE_4c_H5.csv`, `hyb_monetary_irf_report_BEFORE_4c_H5.txt`, `snapshot_pre_4c_H5/`.
`dd_twin/aux/fx_q1_pos_pin.txt` and `dd_twin/parity/{equivalence_legs,biphasic_legs}.csv`: **absent from the status list** — unmodified against git HEAD.
