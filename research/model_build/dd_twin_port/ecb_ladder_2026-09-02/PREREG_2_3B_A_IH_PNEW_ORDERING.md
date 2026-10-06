# PREREG — **LADDER ROW 2.3b: THE `a_ih_pnew` LEG ON THE DWELLING TARGET, AND THE ORDERING DECISION IT OWNS. THE DEFLATOR HISTORY IS HOISTED AHEAD OF PRICES AND THE DWELLING BLOCK RUNS AFTER IT.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 30057416 (row 2.2 landed, §1.-294, tree CLEAN and PUSHED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L22E): endo 362 (aux 66) | exo 121 | param 723 | mod_sha1 fe5aca54d2dd | coverage 149/377 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_2_3B.csv + biphasic_legs_BEFORE_2_3B.csv (copied after L22E, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_2_3B/ (dwelling.m, dwelling.mod, run_pilot.m, prices.m at the L22E state = HEAD 30057416); dwelling_deflator.m is NEW and is deleted on a revert -->

## §0 THE ORDERING DECISION — measured, then chosen
The leg is `− a_ih_pnew·((p_IH_level(−1) − p_C_level(−1))/100)` on production's live dwelling target (`au_pac.mod:2192`;
`a_ih_pnew` 0.1736 READ via `pprod`). Row 2.3a (§1.-291) built `AU_P_IH_L` and `AU_P_C_L` in `prices.mod` [IH]; the dwelling
block runs at PILOT step 7a and prices at 7c, so the leg's history could not be evaluated where the block evaluates its target.
Three facts fix the route, each read from the source (2026-09-03, after L22E):
1. **`prices.m` reads ONE dwelling-produced series: `AU_PI_Q_DW`** (the rent term of `AU_PI_AU`, `prices.m:1527/1574`; `prices.mod:312`
   declares it as a foreign read). A plain swap of 7a and 7c is therefore a CYCLE.
2. **Nothing else that runs before prices reads a dwelling-produced series.** `supply.m` and `belief_core_dbase.m` read `AU_IH`/`AU_KH`
   (step-1 data), not dwelling's estimates; employment, wages, trade and fiscal read none.
3. **The deflator history (`dwelling.m` STEP F, `AU_DLN_IH_L1` / `AU_PI_Q_DW` / `AU_P_QDW_LEVEL`) reads only step-1 data (`AU_IH`,
   `AU_PIW_GAP` from `build_dbase.m:247`) and two PORTED parameters (`rho_pdw`, `phi_w_pdw`).** It needs no compiled model and nothing
   dwelling estimates.
   Also: the Design II mint is DATA-INDEPENDENT (§1.-267), so the target's new leg changes no h-vector — it enters the joint model
   through the ECM term and the target's law, exactly as `au_ih_uc`/`au_ih_ph` did at M6 STAGE 7 STEP B (the precedent); and the
   `[IH]` family launches at the database's second observation (prices report, `i0n = 2`), before dwelling's estimation range
   (1995Q1 / 1995Q2+5), so the leg's history is finite over the whole NLS range.
⇒ **ROUTE: hoist the deflator HISTORY into a new pre-prices step (`blocks/dwelling_deflator.m`, PILOT 7a), keep the deflator EQUATIONS
in `dwelling.mod` (ownership and cherrypick unchanged), and run the dwelling block AFTER prices (PILOT 7d).** The rejected route —
building the target's history in `prices.m` — would transcribe dwelling's target law into a second file (a drift hazard) and still
leave the block's own NLS comparator on a target without the leg. Re-ordering is the row 2.1 recipe ("move the write upstream of every
consumer") applied to the one consumer that exists.

⚠ **THE HISTORY IS THE BELIEF-FORM TARGET BY DESIGN.** `dwelling.mod:402` (`AU_IH_TARGET = AU_IH_O + au_ih_hat_w·AU_IH_HAT`) is what
the mint sees and what `equation.evaluate` writes to the database; the LIVE law is the Zimic-renamed `AU_IH_TARGET_LIVE` (:429).
Check H already carries this as a pinned ZIMIC wedge (`identity_history_pin.txt:42`, ceiling 3.996e-2, live wedge 3.610e-2). The
control the session prompt asks for — *the dwelling target's history satisfies its live law INCLUDING the new leg over the whole
series* — is therefore built as: the live law with the new leg evaluated in `dwelling.m` over the whole series from the database
(finite over the NLS range, asserted), its wedge to the belief form MEASURED and printed, and Check H's ZIMIC ceiling re-adjudicated
from that measurement with the reason. The history itself is not switched to the live form in this stage: that would move the launch
state of every dwelling leg for a reason unrelated to the leg (a separate row if ever).

## §1 WHAT IS BUILT — five files
- **`dd_twin/blocks/dwelling_deflator.m`** (NEW, PILOT 7a): the STEP F history, hoisted verbatim (parameters via `pprod`, no model).
- **`dd_twin/run_pilot.m`**: 7a `dwelling_deflator`, 7b employment, 7c prices, **7d dwelling**, 7e wages, 7f trade, 7g fiscal.
- **`dd_twin/blocks/dwelling.mod`**: `varexo` gains `AU_P_IH_L`, `AU_P_C_L` (foreign reads, trap 35/41); `parameters` gains
  `au_ih_pnew` (placeholder 0.1736, READ in `.m`); the LIVE target line gains the leg with its `/100` VISIBLE (both levels PERCENT →
  the gap is FRACTION, like `AU_UC_H_GAP`); the ordering comment restated `[superseded]`.
- **`dd_twin/blocks/dwelling.m`**: `set_param_value('au_ih_pnew', pprod('a_ih_pnew'))` + assert to 1e-12; STEP F becomes a
  VERIFICATION of the hoisted series (rebuilt locally, asserted identical to 1e-12 — 2.3b-C2); the two levels join the range mask;
  the live-law control (2.3b-C3) and the unit-class guard (2.3b-C4); report lines restated (`a_ih_pnew` PORTED, the "absent for an
  ordering reason" paragraph `[superseded]`).
- **pins on green**: Check H's ZIMIC ceiling for `AU_IH_TARGET` re-adjudicated from the measured wedge; the coverage row `ih_hat`
  (`coverage_map_pin.txt:85`) note restated (stays PARTIAL on T20's contemporaneous gap legs); Check Z rows as the legs move.

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **P1** | `endo 362 (aux 66) \| exo 121 \| param 724` (one parameter, no new endogenous: both levels exist); `mod_sha1` changes | a different triple ⇒ Check S first |
| **P2** | the compiled joint `AU_IH_TARGET` line reads `au_ih_pnew*((AU_P_IH_L(-1)-AU_P_C_L(-1))/100)` (grep, 2.3b-C1) | absent ⇒ STOP |
| **P3** | PILOT ALL PASS with the new order; the hoisted series identical to the in-block rebuild to 1e-12 (C2); `AU_PI_Q_DW` reaches prices unchanged, so **every CPI leg is byte-identical** to L22E | a CPI leg moves ⇒ the hoist changed the deflator ⇒ STOP |
| **P4** | the leg is SMALL: `a_ih_pnew`·std(gap) ≈ 0.17 × O(1e-2) ⇒ **≤ 40 of 145 legs move**, all in the dwelling chain (dwelling_investment across shocks, gdp/consumption in the 3rd–4th decimal) | > 60 legs or a non-dwelling leg moving materially ⇒ the leg is not where it was put; STOP |
| **P5** ⭐ | `eps_tot_perm/dwelling_investment_pct` is READ FIRST: the early positive lobe (+0.2521 at Q4, ratio 0.334 after row 2.2) moves; the DIRECTION is not predicted (a ToT boom raises headline `p_C` at impact and `p_IH` through `pi_ih`'s `AU_PI_M` and VA legs; the sign of `p_IH − p_C` at Q1–4 is the measurement). Recorded either way; `T1:INVERTED` kills, `T1:LOBE-ORDER` with `t1b_sign_ok 1` stays OPEN | — |
| **P6** | PF: every host `-> OWN`; `AU_IH`'s gap-drift < 0.05 of the wall (`(AU_P_IH_L − AU_P_C_L)` is a difference of two accumulators with the same `pi_ss` term, stationary); `AU_PQ_NM` own 1.518e-2 ± 2e-4 (unchanged by a demand-side leg); phase-0/2 PASS, `pf_e2_e3` walls | any own-rate refusal ⇒ clause 1 |
| **P7** | Check H: the ZIMIC wedge for `AU_IH_TARGET` grows by the leg's magnitude (max |leg| ≈ 1e-3…1e-2) and the row fires on its ceiling — re-adjudicated with the measured number; every OTHER identity unchanged | a non-ZIMIC identity breaks ⇒ clause 5 |
| **P8** | coverage 149 → 149 (`ih_hat` stays PARTIAL under T20); TOTALGAP/INSIDE move by at most ±2 and are attributed | Z grows unadjudicated ⇒ clause 2 |

## §3 CONTROLS
2.3b-C1 the compiled joint line carries the leg (grep after build); **2.3b-C2** the hoisted deflator series equal the in-block rebuild to
1e-12 over the whole series (can fail: change a coefficient in one place); **2.3b-C3** the LIVE law with the leg evaluated from the
database is finite over the NLS range and its wedge to the belief-form history is printed (max and at launch); **2.3b-C4** the unit-class
guard — std of `(AU_P_IH_L − AU_P_C_L)/100` is FRACTION-scaled (< std(`AU_I_GAP`)/10, the STEP B idiom) so `au_ih_pnew` is production's RAW
coefficient on a fraction regressor; 2.3b-C5 RULE 15: no new equation, but the two foreign names are `varexo` in `dwelling.mod`; 2.3b-C6
`au_ih_pnew` READ to 1e-12; 2.3b-C7 `diff_legs.py` vs BEFORE_2_3B with `biphasic_legs.csv`, the CPI legs asserted IDENTICAL (P3).

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses or any PF exhibit ABORTS (an own-rate REFUSAL on any host is the
   §1.-290 wall in its row 4b-M5 form) ⇒ **REVERT** (restore the four files from `snapshot_pre_2_3B/`, delete `dwelling_deflator.m`, full
   restore battery). A K0 kill from R-B3(a) is the per-vintage archive, not a kill.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills.
4. Any control fails ⇒ **STOP**.
5. Check **H**: the `AU_IH_TARGET` ZIMIC row may be RE-PINNED from the measured wedge (its history is belief-form by design, §0); any
   OTHER residual-free identity disagreeing ⇒ fix the construction, never the pin.

Battery **`L23C`**; on green: `refresh_before.sh L23C`, pins (H, Z, coverage), closing pass **`L23D`**. Ledger row 2.3 → LANDED at `L23C`
with the register entry in the same commit.
