<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- twin object of record: dd_twin/model/consumption_joint.mod @ 737d70bf9331ce2db74b1ced8e85d0b3292debca (373 endo / 122 exo / 738 param); battery of record L38D; R8 block EMPTY (§1.-323); Phase 3 PARKED (§1.-324) -->

# STAGE SPEC — LADDER ROW 4c-H4: the §0 TERMINAL RULE's two defects, and C-H8's negative arm

**Tag `H4A`. A MEASUREMENT. Zero edits to any model file, zero edits to any tracked parity script, no battery, no pin, no `.done`.** Written by the orchestrator (Opus 5) — the `ladder-analyst` is unavailable under the session rate limit, disclosed here and in the adjudication.

## §0 THE OBJECT

Row 4c-H3 (§1.-333) shipped the hybrid exhibit with a pre-registered three-way rule that was to classify the hybrid's late FX hump. The rule returned **UNDECIDED**, so the `HY` row of `fx_phase_pin.txt` was **DEFERRED** and the hybrid ships with one wall fewer than R0/PF. R19 asks the principal to choose between (a) ruling the object a decaying terminal artefact, (b) **amending the rule and re-running the sweep**, or (c) leaving HY unpinned. **This row builds the evidence (b) needs, and takes no ruling.**

### 0.1 What the rule measured, and why it could not decide

From `hyb_monetary_irf_report.txt:38-56` [stated], all four runs solved (relres ≤ 1.9e-12 against a 1e-10 wall) and the trough is **identical to 1.2e-12 across all four** at −0.106280 % @Q8:

| run | T | terminal | hump | hump quarter | ratio |
|---|---|---|---|---|---|
| A | 200 | flat | +0.027816 % | Q200 | 0.261725 |
| B | 300 | flat | +0.001470 % | Q300 | 0.013832 |
| C | 400 | flat | +0.000789 % | Q135 | 0.007421 |
| D | 200 | ar (ρ = 0.957600) | +0.003152 % | Q200 | 0.029656 |

The rule's four conditions evaluated: `TERMINAL-1` **false** `[200≥198 300≥298 135≥398]`; `TERMINAL-2` **true**; `PHASE-1` **false**; `PHASE-2` **true** `[0.006411]` — one arm of each branch, hence UNDECIDED.

### 0.2 The two defects, named

**DEFECT 1 — `TERMINAL-1` has no AMPLITUDE arm.** It asks only *where* the hump is (`hq(T) ≥ T−2`). The hump's amplitude **decays by a factor of 35 across A→C** (0.027816 → 0.000789 %). Once it has decayed, its *quarter* stops being meaningful: the argmax of a path whose positive excursion is smaller than the pin's own resolution wanders to wherever the path happens to peak, which at T=400 is Q135. The condition therefore reads a **collapsing** hump as evidence AGAINST the terminal reading — the exact opposite of what the collapse means. [inferred, from the printed amplitudes]

**DEFECT 2 — `PHASE-2` has no HUMP FLOOR.** `|r(400) − r(300)| < 0.01` is a *stability* test, and two near-zero numbers are trivially stable: it passed at 0.006411 on ratios of 0.007421 and 0.013832, both **below the pin's own tolerance of 0.02**. A stability test with no floor certifies "the phase property is stable" precisely when there is no phase property left to be stable. [inferred]

### 0.3 The amendment, and why its floor is NOT tuned

Both defects need the same missing quantity: a floor below which a ratio is not an object at all. **`FX_PHASE_TOL = 0.02`, read from `dd_twin/aux/fx_phase_pin.txt`, is that floor and it is not chosen by this row** — it is a PORT, typed from `check_bk_var.m:176` / `check_bk.m:120`, production's own tolerance, and both live rows (R0, PF) are pinned at exactly `0.000000` with it. A ratio below `tol` is, *by the very pin that consumes this classification*, indistinguishable from zero. The probe **reads it from the pin file by regexp and never types it**.

- **`TERMINAL-1′`**: for each of A/B/C, `hq(T) ≥ T − 2` **OR** `r(T) < tol`. (Either the hump tracks the last column, or it has fallen below what the pin can resolve.)
- **`PHASE-2′`**: `|r(400) − r(300)| < 0.01` **AND** `min(r(400), r(300)) ≥ tol`. (Stability counts only above the floor.)
- `TERMINAL-2`, `PHASE-1` and the three-way structure are **unchanged**.

⚠ **This row does not adopt the amendment.** It measures what both rules say about the same runs and hands the principal the comparison. R19 remains the principal's.

## §1 THE PROBE — `dd_twin/probes/h4_terminal_rule_probe.m` (+ runner), ONE arm, the shipped tree

New files only; **no tracked parity script is edited** — `hyb_monetary_irf.m` keeps its rule until R19 is ruled. The probe transcribes that file's build/solve path (the 4c-H3 compile ORDER: backward compile → `twin_baseline` → `Binit`/`Xall` over the BACKWARD names → hybrid compile → `pf_map_twin`), runs the **same four runs A/B/C/D plus two new rungs** — **E: T = 600, flat** and **F: T = 250, flat** — and evaluates **both** rules on the same numbers. E and F exist to test the amendment's *discriminating power*, not to be walled: E extends the decay one rung further, F fills the A→B gap where the hump is still resolvable. Their legs are printed and never walled (the 4c-H3 doctrine for B/C/D).

## §2 PREDICTIONS (stated before the run; bands from L38C's published numbers)

| # | prediction | band | what else would produce it |
|---|---|---|---|
| **P1** | the four runs A–D **reproduce** `hyb_monetary_irf_report.txt:38-45` | every hump, trough, quarter and ratio to **1e-6 relative**; the trough identical across runs to 1e-9 | a drift here means the probe is not measuring L38C's object and **everything below is void** — this is the licence for the whole row |
| **P2** | the CURRENT rule reproduces **UNDECIDED** with `TERMINAL-1` false, `TERMINAL-2` true, `PHASE-1` false, `PHASE-2` true | exact booleans; `PHASE-2`'s margin 0.006411 ± 1e-5 | if the current rule now decides, L38C's classification was not reproducible and R19's premise changes |
| **P3** ⭐ | the AMENDED rule returns **TERMINAL-ARTEFACT** | `TERMINAL-1′` true via `hq≥T−2` on A and B and via `r < tol` on C (r = 0.007421 < 0.02); `TERMINAL-2` true unchanged; `PHASE-2′` **false** because `min(0.007421, 0.013832) < 0.02` | a `PHASE-PROPERTY` here would mean the floor is doing the opposite of its stated job; an `UNDECIDED` would mean one arm still cannot see the decay |
| **P4** | the hump **keeps decaying** at the new rung: `hump(E, T=600) < hump(C, T=400)` and `r(E) < r(C) = 0.007421` | monotone in T across A, B, C, E; band for `r(E)` **0 to 0.007** | a hump that stops decaying, or grows, at T=600 is evidence FOR a phase property and **against** P3 — this is the prediction that can most cleanly falsify the amendment |
| **P5** | at the intermediate rung F (T = 250) the hump is **still at the last column** and **still above the floor**: `hq(F) ≥ 248` and `r(F) ≥ 0.02` | `r(F)` in **0.02 to 0.26** | if F is already below the floor, the decay is faster than A→B suggests and the floor is doing more work than claimed — disclose, do not re-tune |
| **P6** | **nothing moves.** `consumption_joint.mod` hash identical START/END; `fx_phase_pin.txt` and `fx_q1_pos_pin.txt` byte-identical; `equivalence_legs.csv` / `biphasic_legs.csv` byte-identical; Check Z **printed** unchanged; `dd_twin/4c_H4.done` **not minted**; the two generated `.mod` files restored to their entry bytes | exact | 0 legs move because no battery runs — the sha1s are the evidence |

**P4b — the fragile pairs, stated before the data.** The five `twin_lobe_ratio ≥ 0.95` pairs in the live `biphasic_legs.csv` are unchanged from §1.-334's reading: `eps_c/cpi_inflation_yy_pp` 0.966318 (`t1b_sign_ok` 0); `eps_s/policy_rate_ann_pp` and `_qtr_pp` 0.952047 (1, `T1:LOBE-ORDER`); `eps_g/unemployment_rate_pp` and `_gap_pp` 0.971905 (1). **No leg is re-scored by this row, so no `t1b_sign_ok` can change.**

## §3 CONTROLS (each printed, each able to be SEEN TO FAIL)

- **C-R1 reproduction.** P1's comparison against the four L38C rows, **read by regexp from `hyb_monetary_irf_report.txt`**, never typed. FAIL ⇒ STOP.
- **C-R2 both rules, same numbers.** Both classifications computed in one pass over one `runres` struct, with every condition's inequality **printed as evaluated** (the L38C idiom). A rule that reads different numbers than the other is the defect this control exists to catch.
- **C-R3 the floor is READ.** `FX_PHASE_TOL` recovered by regexp from `dd_twin/aux/fx_phase_pin.txt` and asserted `== 0.02` to 1e-12, with the source line printed. **Seen to fail:** point the regexp at a file without the constant.
- **C-R4 the amended rule can still return all three verdicts.** Three synthetic run-triples, constructed and classified: one that must give TERMINAL-ARTEFACT, one PHASE-PROPERTY (interior stable hump **above** the floor), one UNDECIDED. A rule that always returns one verdict is not a rule. **This is the control that proves the amendment is not a rubber stamp.**
- **C-R5 the floor's own sensitivity, DISCLOSED not tuned.** The amended classification recomputed at `tol/2` and `2·tol` and printed. If the verdict flips within that range, the row must say so plainly and the amendment is weaker than claimed. **The probe never selects a `tol`.**
- **C-R6 solve correctness.** `relres < 1e-10` on every shocked and no-shock solve of all six runs, plus a COLD negative control (guess-free base options, `maxit = 3`) that must FAIL to converge.
- **C-R7 C-H8's negative arm** (the row's second object). `hyb_monetary_irf.m:E1`'s `build_joint_mce()`-is-inert assert is verified positively at every run of the battery; here it is verified **negatively**: a deliberately perturbed copy of the generated file (in a temp dir, never on the tree) must make the byte-comparison FAIL. Currently C-H8 prints `true` with no arm that has ever printed `false`.
- **C-R8 scope.** `git hash-object dd_twin/model/consumption_joint.mod` and `git status --porcelain` set-equality on `dynare/`, `data/`, `documentation/` at START and END; the two generated `.mod` files' hashes at entry and exit; `dd_twin/4c_H4.done` absent at both ends.
- **C-R9 Check Z printed** (not asserted) at START and END, with the four pin/leg sha1s.

## §4 KILL CLAUSES

1. **PF / gate walls — NOT MEASURED.** This row runs no battery and no pilot. If the probe cannot compile the shipped tree or reproduce L38C's four runs, that is a **STOP** (C-R1), not a null result.
2. **Check Z growing unadjudicated ⇒ REVERT.** No battery, no pin; the count is **PRINTED** at both ends as evidence (C-R9).
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered qualifications — both sentences VERBATIM from `PREREG_1_9_T20_TARGET_LAG.md:40-41`:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - ⛔ **THE R8 BLOCK IS EMPTY (§1.-323) and stands empty per §1.-324** — it exempts no leg here, and this row proposes no register entry. Clause 3 **CANNOT TRIP**: no leg is computed.
4. **Any control fails ⇒ STOP.** Widening a floor or a tolerance inside the measurement is the forbidden move. ⚠ **This clause has unusual force here**: the row's whole subject is a threshold, so *selecting* `tol` to reach a verdict would be the same offence. `tol` is READ (C-R3) and its sensitivity DISCLOSED (C-R5).
5. **Check H / residual-free identities.** This row owns no Check H row and writes no history.

## §5 ARTEFACTS AND TAG

Tag **`H4A`**. Probe `dd_twin/probes/h4_terminal_rule_probe.m` + `run_h4_terminal_rule_probe.m`. Report `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/h4_terminal_rule_report_H4A.txt`; log `h4_terminal_rule_H4A.log`. Digest `DIGEST_4C_H4_H4A.md`; adjudication `ADJUDICATION_4C_H4_H4A.md`. **This spec's §2 is the prereg** (the M6/3.8 precedent, disclosed). Ledger battery cell: `L38D` (the shipped state measured). **No `.done` is minted.**

## §6 WHAT THIS ROW DOES NOT DECIDE

It does not rule R19 — it supplies (b)'s evidence and nothing more. It does not edit `hyb_monetary_irf.m`, write the `HY` pin row, or change `FX_PHASE_TOL` anywhere. It does not touch R17, the R18 number collision, or R21. It does not re-open the terminal-condition machinery of `pf_termpe` (CLOSED, and the object of §1.-334's revert), the m=1 recursion, `chi_i10y_pv`, `alpha_c_r`, `theta_dem`, or any item in the closed list.
