<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
<!-- twin BEFORE (battery of record L38D): endo 373 (aux 66) | exo 122 | param 738 | mod_sha1 737d70bf9331 | R8 block EMPTY (§1.-323) | Phase 3 PARKED (§1.-324) | fx_phase ratchet in force (4a-B8, §1.-326) -->

# PREREG — ladder row 4c-H5: R19 OPTION (b′) IMPLEMENTED. Tag `L41A`.

**A LIVE INSTRUMENT STAGE.** It changes one tracked parity script (`dd_twin/parity/hyb_monetary_irf.m`) and one pin header (`dd_twin/aux/fx_phase_pin.txt`), and it **writes the `HY` pin row** that §1.-333 deferred. **No `.mod` equation changes; no model file is touched; `dynare/` is untouched.** Predictions are written before the battery.

## §0 THE LICENCE, AND ITS LIMIT
R19 was **ADOPTED at option (b′)** by the principal's *"implement your recommendations to achieve a production ready twin dd-form model"* (§1.-338, on the §1.-254 reading). (b′) is: **amend the §0 terminal rule AND report the two components separately**, then write the `HY` row under the amended classification. ⚠ Options (a) and (c) are not adopted; nothing here re-opens R17, the R18 number collision, or the pin's OBJECT.

## §1 THE EDITS (4 sites, 2 files)
1. `hyb_monetary_irf.m` — `classify_terminal_rule` gains **`TERMINAL-1′`** (`hq >= T-2` **OR** `ratio < tol`, per run) and **`PHASE-2′`** (`|rC−rB| < 0.01` **AND** `min(rB,rC) >= tol`); returns `cond` so every inequality prints as evaluated. `TERMINAL-2` and `PHASE-1` unchanged. The floor `tol` is a **mandatory argument** — the function asserts it — and is READ by the caller from `fx_phase_pin.txt`.
2. `hyb_monetary_irf.m` — new local `split_hump`, and a printed table giving, for **every** run of the sweep, the **last-column excursion** (max over `T-2..T`) and the **interior feature** (max over `1..T-3`) with their quarters and ratios, plus which one wins and the full-path triple. **REPORTING ONLY.**
3. `hyb_monetary_irf.m` — `FX_PHASE_TOL` at the ratchet/pin-writing path is now `RULE_TOL`, the value READ once from the pin, so the rule and the ratchet cannot drift apart; **new control C-H12** asserts the read value against the live `R0` row's own `tol` field and against production's ported 0.02. `C-H5` gains **synthetic 3** — an interior stable hump BELOW the floor, which the old rule called `PHASE-PROPERTY` and the amended rule must call `UNDECIDED`.
4. `fx_phase_pin.txt` — header gains the R19(b′) disclosure that the `HY` row **guards the published peak sign at this exhibit's own T = 200 and only there**, with the two-object measurement (§1.-337) written down.

## §2 PREDICTIONS (bands before the run; every number from §1.-337's three reproductions)
| # | prediction | band | what else would produce it |
|---|---|---|---|
| **P1** ⭐ | the amended rule classifies **`TERMINAL-ARTEFACT`**: `TERMINAL-1′` **true** (A and B via `hq≥T-2`, C via `r=0.007421 < 0.02`), `TERMINAL-2` **true**, `PHASE-1` false, `PHASE-2′` **false** (`min(rB,rC)=0.007421 < 0.02`) | exact booleans | a different verdict means the port of the amended rule into the parity leg is not the function 4c-H4 tested and its verifier checked term-for-term ⇒ STOP |
| **P2** ⭐ | the `HY` row is **WRITTEN and GATES**: ratio **0.261725 ± 1e-5**, tol **2.000e-02**, field 4 `9.294770e-01`; `fx_phase_hy_ok = true` (a first write is trivially inside its own tolerance) | as stated | a BREACH at the write run means the instrument is wrong, not the model |
| **P3** | the two-object table prints for all four runs; the winner is **LAST-COLUMN at T=200 and T=300**, **INTERIOR at T=400**; the interior feature reads **+0.000789 % @Q135, r = 0.007421** at T=400 | interior ratio 0.0074 ± 1e-4 | if the interior feature is absent at T=200 the split is mis-cut, not the path |
| **P4** | `C-H5` PASSES with **three** synthetics, synthetic 3 returning `UNDECIDED` | exact | a `PHASE-PROPERTY` on synthetic 3 means `PHASE-2′`'s floor is not wired |
| **P5** | `C-H12` PASSES: the pin header's `FX_PHASE_TOL` and the live `R0` row's `tol` field agree to 1e-12 and both are 0.02 | exact | — |
| **P6** | the **eight sign legs are unchanged** vs L38C/L38D and all hold against certified R1 **and** R2; `fx_ok` TRUE at the hybrid site | signs exact; peaks to 1e-6 | any leg moving means this instrument stage touched the model, which it must not |
| **P7** | **0 of 145 legs move**; `equivalence_legs.csv` and `biphasic_legs.csv` byte-identical to the BEFORE copies; Check Z **41** unchanged; TOTALGAP/INSIDE at pin | exact | — |
| **P8** | twin state unchanged: **373 (aux 66) | 122 | 738 | `737d70bf9331`**; PILOT ALL PASS; BGP walls; PF every host **OWN**, no `pf_termpe` refusal; `fx_q1_pos_pin` R0/PF/HY rows byte-identical | exact | — |

**P4b — the fragile pairs, stated before the data.** The five `twin_lobe_ratio ≥ 0.95` pairs in the live `biphasic_legs.csv` are unchanged from §1.-337's reading: `eps_c/cpi_inflation_yy_pp` 0.966318 (`t1b_sign_ok` **0**); `eps_s/policy_rate_ann_pp` and `_qtr_pp` 0.952047 (**1**, `T1:LOBE-ORDER`); `eps_g/unemployment_rate_pp` and `_gap_pp` 0.971905 (**1**). No leg is re-scored by an instrument stage, so no `t1b_sign_ok` can change.

## §3 KILL CLAUSES
1. **PF / gate walls.** Any wall in the standing battery — PILOT, BGP, `fx_ok` in R0 and PF, the `fx_phase` ratchet on the R0/PF rows, BK determinacy, identity residuals, any own-rate REFUSAL on any host — ⇒ **REVERT**.
2. **Check Z growing unadjudicated ⇒ REVERT.** The count is printed at both ends.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too), with these pre-registered qualifications — both sentences VERBATIM from `PREREG_1_9_T20_TARGET_LAG.md:40-41`:**
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - ⛔ **THE R8 BLOCK IS EMPTY (§1.-323) and stands empty per §1.-324** — it exempts no leg here. Clause 3 is predicted **VACUOUS**: an instrument stage re-scores no leg.
4. **Any control fails ⇒ STOP.** ⚠ Special force here: the row's subject is a threshold, so **selecting** `tol` would be the offence. `tol` is READ (C-H12) and the amended verdict was measured INVARIANT over `tol/2 … 2·tol` at §1.-337.
5. **Check H / residual-free identities.** This row owns no Check H row and writes no history.

## §4 ARTEFACTS AND TAG
Tag **`L41A`**. Snapshot `snapshot_pre_4c_H5/` (the two edited files at their HEAD blobs, five pins, `HASHES.txt`) + `equivalence_legs_BEFORE_4c_H5.csv`, `biphasic_legs_BEFORE_4c_H5.csv`, `hyb_monetary_irf_report_BEFORE_4c_H5.txt`. Digest `DIGEST_4C_H5_L41A.md`; adjudication `ADJUDICATION_4C_H5_L41A.md`. **This prereg's §2 is the prereg.**

---

## §5 OUTCOME (L41A): P1 MET (report:54-58, TERMINAL-ARTEFACT, four booleans exact). P2 MET (report:121-125; pin:60; gating at hyb_monetary_irf.m:581) — the write-run "true" is assigned unconditionally at :549 and is uninformative; C-H3 carries the ratchet. P3 MET on the band (report:69-72) AND ITS OWN "WHAT ELSE" FIRED — the interior feature is absent at T=200, i.e. the split is mis-cut; PARTIAL DELIVERY of (b′)'s second half, fix filed as 4c-H6. P4 MET (report:75-79). P5 MET (report:60-64). P6 MET on signs and fx_ok (report:84-96); "unchanged vs L38C/L38D" is INFERRED — the BEFORE report was snapshotted and never diffed. P7 MET (digest §4; scorer proven live by token:31's 06:54 stamp). P8 MET (token:14,15,35; digest §3), "PF every host OWN" INFERRED. P4b MET (biphasic csv byte-identical). Clauses 1–5 all NOT TRIPPED; clause 3 vacuous, R8 EMPTY. CORRECTIONS TO THIS PREREG: §6's "two modified tracked files" undercounts by the WORKFLOW_STATUS.md ledger row (and, on the orchestrator's read, the SYNTHESIS §7 paragraph); §4's "five pins" should read SIX. VERDICT: LAND.
