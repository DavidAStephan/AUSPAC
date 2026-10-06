<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- numbers only, per report:line. No verdict. Prereg: none written -- STAGE_SPEC_4C_H4_TERMINAL_RULE.md §2 stands as the prereg (the M6 / 3.8 precedent). -->

## (1) Token, scope, Check Z

Run of record: `h4_terminal_rule_report_H4A.txt` (**run 3**, after the verifier read (b) added C-R4's fourth synthetic and corrected C-R7's printed scope; run 2 archived as `_run2.txt`, run 1 as `_run1_CR1wall.txt`). ⚠ **Line numbers in this digest are run 2's**; run 3 inserts ~5 lines at C-R4 and ~5 at C-R7, so cite run 3 by section rather than by line. Stamp `:3` `2026-09-06 21:41:31`, log `h4_terminal_rule_H4A.log`. Token `:105` — `H4: MEASURED -- CURRENT rule UNDECIDED, AMENDED rule TERMINAL-ARTEFACT (floor FX_PHASE_TOL = 0.02 READ from the pin); all controls PASS`.

Run 1 archived as `h4_terminal_rule_report_H4A_run1_CR1wall.txt` (log `_run1.log`), token `H4: FAIL -- C-R1;` — an instrument defect in this probe's own wall, not a reproduction failure (§4 below).

- C-R8 START `:5-8`: `hash-object consumption_joint.mod = 737d70bf9331ce2db74b1ced8e85d0b3292debca`; reachable-path status lines **0**; `dd_twin/4c_H4.done` ABSENT `1`.
- C-R8 END `:92-103`: hash `737d70bf9331…` (`== START: 1`); reachable set-equal `1`; `consumption_joint_mce.mod` restored to entry bytes `1`, `consumption_joint_hyb.mod` `1`; `.done` ABSENT `1`; `C-R8 : 1 | pins/legs unchanged : 1`.
- C-R9 `:11` START and `:97` END: `CHECK Z: FAIL (41 finding(s))` — unchanged. Five sha1s `:12-16` == `:98-102`, each `(== START: 1)`: `equivalence_pin.txt 84cc20e6…`, `equivalence_legs.csv f4b33bfd…`, `biphasic_legs.csv 451e21c9…`, `fx_phase_pin.txt 9223c95d…`, `fx_q1_pos_pin.txt 825d6fe9…`.

## (2) Controls

| id | deciding line | PASS |
|---|---|---|
| C-R3 (floor is READ) | `:18-21` `FX_PHASE_TOL = 0.02 from the pin header; the live R0 row's own tol field = 0.02 (must agree) ; == 0.02 to 1e-12 : 1` | 1 |
| C-R7 (C-H8's negative arm) | `:23-27` POSITIVE `1` (no-args build byte-identical); NEGATIVE `1` (same comparison against a perturbed copy in a temp dir returns DIFFERENT; tracked file untouched) | 1 |
| C-R6 (solve + cold control) | `:51-53` all six runs' shocked and no-shock relres < 1e-10; COLD control (guess-free base options, maxit 3) FIRED | 1 |
| C-R1 (reproduction of L38C) | `:56-60`, wall `1.0e-06 ABS (2 x the half-ulp of the report's %.6f)`: RUN A \|d\| hump 1.76e-08 / trough 2.62e-07 / ratio 4.39e-07; B 1.05e-07 / 2.62e-07 / 4.07e-07; C 3.00e-07 / 2.62e-07 / 2.10e-08; D 1.50e-07 / 2.62e-07 / 1.73e-07; all four quarters exact | 1 |
| C-R2 (both rules, one set of numbers) | `:62-75`, both condition blocks printed as evaluated | 1 |
| C-R4 (three verdicts) | `:78-81` synthetic (a) → `TERMINAL-ARTEFACT`, (b) → `PHASE-PROPERTY`, (c) → `UNDECIDED`, each as expected | 1 |
| C-R5 (floor sensitivity) | `:84-86` tol 0.01 → TERMINAL-ARTEFACT; 0.02 → TERMINAL-ARTEFACT; 0.04 → TERMINAL-ARTEFACT | printed |

## (3) The sweep — six runs (`:38-49`)

| run | T | terminal | hump | hump q | trough | trough q | ratio | ok |
|---|---|---|---|---|---|---|---|---|
| A | 200 | flat | +0.027816 % | 200 | −0.106280 % | 8 | 0.261725 | 1 |
| B | 300 | flat | +0.001470 % | 300 | −0.106280 % | 8 | 0.013832 | 1 |
| C | 400 | flat | +0.000789 % | 135 | −0.106280 % | 8 | 0.007421 | 1 |
| D | 200 | ar (ρ 0.957600) | +0.003152 % | 200 | −0.106280 % | 8 | 0.029656 | 1 |
| **E** | **600** | flat | **+0.000789 %** | **135** | −0.106280 % | 8 | **0.007421** | 1 |
| **F** | **250** | flat | **+0.000789 %** | **135** | −0.106280 % | 8 | **0.007421** | 1 |

relres: A 7.813e-16 / 1.149e-12; B 1.164e-15 / 1.230e-15; C 1.191e-15 / 1.639e-15; D 7.602e-16 / 1.869e-12; E 1.210e-15 / 4.575e-15; F 7.821e-16 / 7.842e-16 (wall 1e-10). Trough identical across all six.

## (4) The two rules on those numbers (`:62-75`)

**CURRENT** (as shipped at §1.-333): `TERMINAL-1` **false** `[200>=198 300>=298 135>=398]`; `TERMINAL-2` **true** `[rD=0.029656 0.5*rA=0.130862 | dtr=1.172e-12 vs 5.314e-03]`; `PHASE-1` **false** `[hq 200 300 135, spread 165]`; `PHASE-2` **true** `[|r(400)-r(300)|=0.006411 | min ratio 0.007421 vs tol 0.02]` ⇒ **UNDECIDED** (`:68`).

**AMENDED**: `TERMINAL-1` **true** (same quarters, plus `r(C)=0.007421 < tol 0.02`); `TERMINAL-2` **true** (unchanged); `PHASE-1` **false** (unchanged); `PHASE-2` **false** (`min ratio 0.007421 < tol 0.02`) ⇒ **TERMINAL-ARTEFACT** (`:75`).

## (5) The new rungs (`:89-90`)

- P4: `hump(E,T=600) +7.886997e-04` vs `hump(C,T=400) +7.886997e-04`; the strict comparisons print `1`, i.e. E is smaller, but the two agree **to seven significant figures** and both ratios print `0.007421`.
- P5: run F (T=250) `hump_q 135` (`>= 248 : 0`); `ratio 0.007421` (`>= tol 0.02 : 0`).

## (6) Predictions P1–P6 (measured; MET/MISSED left blank)

| # | predicted | measured (report:line) |
|---|---|---|
| P1 | A–D reproduce L38C | `:56-59` all four within the derived 1.0e-06 absolute wall, quarters exact; `C-R1 : 1` (`:60`) |
| P2 | CURRENT rule reproduces UNDECIDED, T1 false / T2 true / P1 false / P2 true, `PHASE-2` margin 0.006411 | `:63-68` exactly those four booleans; margin `0.006411` |
| P3 | AMENDED rule returns TERMINAL-ARTEFACT | `:70-75` `TERMINAL-ARTEFACT`, T1′ true via `r(C) < tol`, P2′ false via `min ratio < tol` |
| P4 | `hump(E) < hump(C)` and `r(E) < r(C) = 0.007421`, monotone across A,B,C,E; band for `r(E)` 0–0.007 | `:89` both flags `1`; values `+7.886997e-04` vs `+7.886997e-04`, ratios `0.007421` vs `0.007421` |
| P5 | `hq(F) >= 248` and `r(F) >= 0.02`, band 0.02–0.26 | `:90` `hump_q 135` (flag 0); `ratio 0.007421` (flag 0) |
| P6 | nothing moves | `:92-103` hash, reachable set, both generated `.mod` restored, `.done` absent, Check Z 41 unchanged, five sha1s equal |

## (7) Tree

`git status --short dd_twin/ research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`: untracked only — the two new probe files, the two reports (run 1 archived, run 2 of record), the two logs, the spec, this digest; plus the five aborted battery tokens (`L35A/L37A/L37B/L38A/L38B.done`) and two earlier probe reports that predate this row. No tracked file modified. `dd_twin/4c_H4.done`: absent.

## (8) RUN 3 — the C-R4 upgrade (`:83-92` of run 3)

Four synthetics, each classified under BOTH rules: (a) last-column humps + collapsing D → `TERMINAL-ARTEFACT` / `TERMINAL-ARTEFACT`; (b) interior stable hump ABOVE the floor → `PHASE-PROPERTY` / `PHASE-PROPERTY`; (c) interior humps, unstable ratios → `UNDECIDED` / `UNDECIDED`; (d) **interior stable hump BELOW the floor → `PHASE-PROPERTY` / `UNDECIDED`**. `C-R4 : 1`. Token `:117` `H4: MEASURED -- CURRENT rule UNDECIDED, AMENDED rule TERMINAL-ARTEFACT (floor FX_PHASE_TOL = 0.02 READ from the pin); all controls PASS`. The six runs, both rule evaluations, and every other control are unchanged from run 2.
