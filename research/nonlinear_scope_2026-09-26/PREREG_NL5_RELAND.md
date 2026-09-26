<!-- model-sha1: 4a329d5e18f9 (the record) | written 2026-09-26, BEFORE any build | register §1.-644 onward -->
# Pre-registration: the NL5-D1 → NL5-D3 re-land under W3E-R (workstream 3)

Written before any build, pilot or mini. Nothing here is amended after a result; a missed prediction is disclosed.

## Why a re-land and not a new row
- D1 and D3 were built, controlled and mini-checked (§1.-631/-632), then reverted at L153A/L154A only on PF wall W3e's legacy speed ratio (5.012e-2 against 5e-2, §1.-633).
- W3e is now W3E-R (R109, §1.-641..-644). The record passed it at L157A.
- The spec, the verifier reads and the controls are unchanged (`specs/SPEC_NL5-D.md` + R104/R107).

## Build
1. **D1:** `apply_NL5D1.py` (refreshed at §1.-644).
   - Two lines were brought to the landed text: the C-SHE comment anchor, reworded at §1.-633, and the dlnIG comment, reworded for Check T at §1.-631.
   - In a clone it rebuilds the saved landed patch byte-identically.
2. Pilot, judged by its LOG (`PILOT: ABORTED` absent).
3. **Blob check:** the compiled `consumption_joint.mod` must equal L154A's scored model, **44f73e5cd9bf**.
   - Identical → the L154A evidence applies to every non-W3e line (R97: an identical model owes no new battery for what it already measured).
   - Different → STOP and diff before anything else.
4. **Mini:** `MINI_ARMS=eps_c,eps_eff_bar,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_s,eps_tp,eps_ustar_B,eps_ustar_A,eps_wdr_perm,eps_tot_perm`. This is the 15 arms of §1.-631 plus the LD1 REPORT arm.
5. **D3:** `apply_NL5D3.py` → pilot → blob **76a0d45c6116** (L153A's scored model) → mini (same arms).
6. **The NL5 phase battery** on D1 + D3: `run_step_fast.sh L158A`.

## Predictions (bars from §1.-631/-632/-633; identical models make most of them reproductions)
| # | object | prediction | source |
|---|---|---|---|
| P1 | D1 pilot controls | C3 layer lockstep + both identities hashes PASS; C7 new-vs-old W history 0.141; C8 modulus 0.9053, NC-a 1.0016, NC-b 1.0883; C-SEED; C-SHE 5.6e-17 on the final pass | §1.-631 |
| P2 | D1 mini | 0 new unpinned FAIL/MOVING on the 15 walled arms. eps_tot_perm is REPORT-only: its rows print and nothing is scored | §1.-631 |
| P3 | D3 pilot and controls | C4 REV_new(e7t1) = REV_old(e7t1), diff 0. C12 (eps_s peak \|ΔREV_RES\|) 0.0224 pp. C5 under R107 | §1.-632 |
| P4 | D3 mini | 0 new unpinned | §1.-632 |
| P5 | L158A D0–D4 | as L153A: D0 no new failure; D1 PASS; D2′ PASS; D3 17 standing; D4 anticipation PASS | §1.-633 |
| **P6** | **L158A W3E-R** | **every host PASS under ρ̄ 0.99288**. HH_COR max(ρ1,ρ2) = 0.99184 ± 5e-4 [I]. IB_NM, IH, N_MKT, PQ_NM each within ±2e-4 of L157A [I]. IB_M DUST. Witness INVARIANT. Controls fire | SPEC_W3E_R §2 (the statistic reads no early window; D1/C1b moved the legacy late mean ≤ 0.3 %) |
| P7 | no-shock, calibration HELD (R102), D1+D3 against L155A (`nl_baseline_snap`) | as measured at §1.-631: GDP ≤ −0.022 %, u-gap ≤ +0.009 pp, terminal Y-gap 0 | §1.-631 |
| P8 | **Baumol dilution (R110), disclosed** | D1 dilutes the debt ratio at ACTUAL nominal GDP, which carries the permanent Baumol excess ε (0.026 %/q at Q161–200, rising to 0.032). The budget carries G in volumes (R104). So the no-shock debt ratio `AU_W_G_GAP` sits BELOW the record's at Q200 and keeps falling relative to it. Sign predicted; magnitude **measured and disclosed, not barred** | §1.-638 |

## Kill clauses (unchanged from SPEC_NL5-D)
- A pilot ABORT, a blob mismatch unexplained by the diff, or a failing control → STOP.
- A mini with a new unpinned FAIL/MOVING → REVERT that row.
- **L158A:** a new D0 outside R96/R99, a lost D3 sign, a D2′ implausible cell, **any D5 wall** (including W3E-R: any host FAIL, or VOID), or LR1/LR2 not exact → REVERT D1 + D3. A HH_COR FAIL is a kill, never a re-read of the margin.

## Hand acts owed (after L158A)
- **R105's PARTIAL relabel** of `rev_res_gap`, `tau_G_res` and `w_G_res`, with the COVERAGE ratchet re-pinned down by exactly those rows. This is a pin change, so it is the principal's command; an apply script is written after L158A.
- Checks U, W, TT and SEC as they fire. The three-regime pin, if D2 moves.
