<!-- model-sha1: bd5a45a58922 (the record, L149A) | written 2026-09-26 | register §1.-621 onward -->
# NL rows: pre-registrations and results (SCOPE.md §3; ruling R101)

## NL0 — the wedge probe (no model change) — DONE
`nl0_wedge_probe.m` → `nl0_wedge_probe.txt`. R0, T = 200. The exact object is computed ex post from the same simulated inputs:
- **A1, dwelling capital:** the dynamic wedge is negligible, at most ~3 % of the response. What matters is structural: the linear chain
  and the exact `AU_KH` are two live, disagreeing objects, 0.31 log pts apart over history. **Convert.**
- **A2, mining capital:** on eps_tot_perm the linear stock over-accumulates ~11 % at Q40 (+0.433 vs +0.391); the two converge by Q200.
  **Convert.**
- **B1, the unemployment gap:** the linear form overstates every response by ~4 % (eps_g Q1 −0.570 vs −0.549), and by 0.03 pp at most on
  the no-shock path. **Convert** (R101(c)).

## NL1-A1 — dwelling capital: the level object reads the exact stock — pre-registration (before the build)
- **Change** (`apply_NL1A1.py`):
  - `supply.mod`: `AU_KDW_L = AU_KDW_L(-1) + AU_K_DW_G + au_g_y/100` becomes `AU_KDW_L = log(AU_KH)`. The exact PIM stock, same δ_h, is
    already live and read by potential and `AU_HD_GAP`.
  - `supply.m`: its history becomes `log(AU_KH)` (built by `build_dbase`, above supply in the pilot).
  - `build_sector_layer.m` then re-inverts `AU_QADJ_DW` on that history, so dwelling VA at launch is unchanged (R101(e)).
  - **Left alone deliberately:** `AU_K_DW_G`, the growth-gap state the demand accumulators read. Row A3 owns it, and it is where the
    baseline's non-closure once lived (N1.6).
  - F2 prose: the stale "ALL FIVE ARE UNWIRED" comment and message (AU_Q_DW reads AU_KDW_L).
- **Reach:** `AU_Q_DW` → the market-GVA residual `AU_Q_NM` → the market demand gap and every reader of it. Every shock that moves dwelling
  investment reaches it.
- **Bars:** pilot ALL PASS by its log; Check H (identity histories) on the new history; mini on the default four LR arms plus eps_i (any
  new LR FAIL reverts); the NL1 phase battery (a new D0 failure, a lost D3 sign, any D5 wall or an implausible cell reverts).
  **Prediction: none.** The probe says the dynamic wedge is small; the row removes a duplicate object and is judged on the walls.

### NL1-A1 RESULT — ✅ LANDED, CONFIRMED AT BATTERY L150A (NO KILL: D0 33 standing, none new; D1–D5 PASS; class table 0 cells moved; register §1.-621, §1.-624)
Build **620a886c6708**.
- Pilot ALL PASS (by its log). **Check H PASS** on the new history. Calibration fresh (YUP −0.007275 → −0.007189).
- **Mini: 0 new failures.** The 4 rows it flagged are exactly the record's pinned eps_i rows (MCE/HY NFA/GDP, AU_X), equal to ~1e-5.
- The chain's stop rule was fixed to count only rows the pin does not already carry (`mini_newfails.py`).
- NL1 has one row, so its battery is merged with NL2's (R97: one battery per phase; attribution by bisection if it kills).

## NL2-A2 — the exact mining capital stock — pre-registration (before the build)
- **Change** (`apply_NL2A2.py`):
  - `mining.mod`: a new `AU_KM = (1−δ_m)AU_KM(−1) + AU_IB_M` ($bn); `AU_DLN_KM = dlog(AU_KM) − g_km/100`; `AU_KM_L = log(AU_KM)`.
  - `build_dbase`: the history is the exact PIM anchored on ABS k_mining at June 1993.
  - `mining.m`: the seam and control C5 assert the exact law; AU_KM is cherrypicked.
  - The 16 time-to-build lags, `AU_QNM_CYC`, `AU_NLEAF_M` and the wage spill read the new objects unchanged. Adjusters re-invert and the
    export target constant re-estimates on the new history.
- **Tier 0** (`nl2_a2_t0.txt`): the exact PIM reproduces ABS 2005/2012/2020/2025 within 0.6–2.7 %. The launch I/K is 0.0171 against the
  balanced-growth 0.0209, so the exact stock falls at −0.36 %/q against the linear chain's −0.17 %/q. Ex post (the base IB_M path held
  fixed): mining capacity −1.6 % at Q20, −2.8 % at Q40, −5.3 % by Q200; mining is 10.7 % of GDP. **This is an upper bound:** in the model,
  a lower stock raises the investment incentive and offsets part of it.
- **The no-shock forecast WILL move.** It is measured exactly against the pre-row snapshot (`nl_snap_A2_vs_A1.txt`) and disclosed; not
  pre-judged.
- **Reach:** mining capacity and output, the market-GVA residual, mining employment (`AU_NLEAF_M`) and through it the u-gap, wages (the
  spill), resource exports, household income (the φ_fo slice).
- **Bars:** pilot ALL PASS by its log; Check H; mini on the default four LR arms plus eps_wdr_perm and eps_ustar (0 new unpinned failures);
  the NL1+NL2 battery. **LR1/LR2 must stay exact:** the permanent supply shocks move the mining stock through the capacity target, and an
  exact PIM scales one for one.

### NL2-A2 RESULT — ⛔ REVERTED: correct in itself, blocked on a closure interaction; for the principal (register §1.-622)
Build 852aadcdd775.
- **Pilot:** ALL PASS, after two lockstep checks in `wages.m` were upgraded to the exact object. The spill bracket becomes exactly
  dlog(I_M/K_M): the C5 constant is shared, and C3 asserts the exact identity. **Check H PASS.**
- **Mini:** 288/0/0, all walls pass.
- **Not landed, because of what it does to the NO-SHOCK FORECAST.** Measured exactly against the pre-row snapshot, R0, Q1/Q20/Q40/Q200:
  - **The exact stock alone**, with the A1 calibration held (`nl_snap_A2oldcal_vs_A1.txt`): mining output −0.11/−1.85/−3.15/−6.08 %; GDP
    −0.01/−0.18/−0.23/−0.22 %; u-gap +0.01/+0.12/+0.14/+0.22 pp; mining investment unchanged. This is the sensible supply-side revision
    (the post-boom capital overhang).
  - **The calibration's reaction** (the recalibrated baseline, `nl_snap_A2_vs_A1.txt`): the u-gap no longer closes by Q200 (mining jobs are
    lost and the market sector does not re-absorb them within 200 q). `unconditional_close` therefore re-closes it by moving YUP from
    −0.0072 to +0.0028, i.e. **every real demand target rises ~1 %**, and MUP moves from 0.0115 to 0.0174. Result: GDP
    +0.10/+0.31/+0.23/+0.26 %, consumption +1.1 to +1.7 %, and the policy rate ~30 bp higher at Q20. A supply loss is turned into a demand
    boost by the closure.
- **Why reverted, not landed:** landing would either let the calibration fabricate that demand boost, or require holding the calibration
  fixed, which changes Check RC's regime. Both are the principal's call ("do not break what works").
- **Options:**
  - (i) land with recalibration, disclosed;
  - (ii) land with the calibration held at its pre-row values (a ruling on Check RC);
  - (iii) defer until the long-run labour reallocation after a sectoral capacity change converges within 200 q (it is the same slow mode
    as the D0 family).
  - *Recommend (iii)*, with (ii) as the interim.
- Patch and evidence: `evidence_A2_reverted/`. The record stays NL1-A1 (620a886c6708).
- **Lesson carried into every later row:** measure the no-shock forecast twice, recalibrated and with the calibration held. A row whose
  recalibration moves YUP/NADD/MUP materially is flagged before landing.

## NL2-A3 — the non-market output accumulator — SCOPED, NOT BUILT (a respecification, not an exactness swap)
- **The target:** `AU_Q_NMK_DEM_L = w·log(Σ n_j·X_j)`. The level of the IO-content sum reproduces the accumulator's increments exactly at
  production's shares, and the downstream `AU_YHAT_NMK_DEM`, `AU_Q_NMK_L`, the NMKS shock and the employment leaf would be unchanged.
  The constant re-normalises in `fiscal.m` [D2], and the adjuster re-inverts.
- **Why it was not built:** the consumption and dwelling legs are growth-form mechanics of the dwelling-supply rent channel (IGDW):
  - `AU_DLN_C = dlog C + χ·s_crent·Δ YHAT_DW_GAP`;
  - `AU_K_DW_USE = AU_K_DW_G + χ·Δ YHAT_DW_GAP`;
  - their levels counterpart is `AU_C_RDEV = Q_DW(1 − e^{−DWS})/od_rent`.
  A levels sum needs a rent-consumption LEVEL consistent with those three. That redesigns how a dwelling-supply shock reaches consumption
  (a working channel), so it needs its own specification pass. The export legs (resource and farm growth proxies `AU_X_RES_USE`,
  `AU_X_AG_USE`) likewise have levels (`AU_X_RES`) only partly matching.
- **Status:** OPEN, with the specification pass (rent-consumption level; export split) first. The calibration hold (R102) applies when it is
  built.

## NL3-B1 — the exact unemployment gap (spec: `specs/SPEC_NL3-B1.md`, verifier read (a) PASS with six amendments)
### NL3-B1 RESULT — ✅ LANDED ON L151A (NO KILL; register §1.-626)
- **Build:** `apply_NL3B1.py` (13 anchors). Model daf44439d95e.
- **Pilot:** ALL PASS by its log.
- **Controls, as predicted:**
  - build_dbase: the exact vs retired history differs by max 0.2854 pp, sd ratio 0.936.
  - C1 arm A 0 (exact law), arm L 0.2854 pp (> 0.1). U4 and C-IB pass.
- **Mini** (9 arms plus a supplementary eps_ustar_B; the first list named `eps_ustar`, which is not an arm id): 0 new unpinned failures. The
  9 FAIL/MOVING rows are the pinned eps_i/eps_g NFA/X/RER rows.
- **C-H:**
  - LIVE blocks (consumption, prices, business_inv, mining) byte-identical.
  - Policy ρ 0.9516 → 0.9532, π 0.0360 → 0.0368 (< 2e-3). Native u_r t −1.01 (no adoption).
  - Wages au_w_pac_L1 0.5174 → 0.5192. No R89 flip (π t 2.64 → 2.71; pq held at t 0.81).
  - ⚠ **MISSED:** employment h within 1e-3 relative — max 3.0 % on a −5.6e-5 loading. The block is dormant, so K5 does not fire; disclosed.
- **C-LIVE:** eps_g R0 u-gap Q1 −0.5495 (= NL0's ex-post exact).
- **C-TAYLOR:** the eps_g R0 policy-rate peak +0.3893 → +0.3806 (lower, as u_r·Δu implies).
- **C-Q1:** YER and N at Q1 ≤ 2e-4 %.
- **No-shock B1 vs A1** (`nl_snap_B1_vs_A1.txt`): u-gap Q1 +0.0124 pp (predicted +0.0131 ± 0.003); max |Δ| 0.022; Q200 0.0006; GDP
  ≤ 0.005 %; Y-gap 0.
- **L151A:** NO KILL.
  - D0: 33 standing, none new.
  - D1, D2′, D3 PASS (17 standing, 0 lost); D4 anticipation PASS; D5 PASS.
  - D2 INSIDE R0 18 / MCE 21 / HY 19 (0 verdict changes); 2×-edge 10 pinned, 0 new.
- **Class table:** 101 of 208 cells moved by more than 0.005, as the u-gap scale implies. u-gap legs are ~4 % smaller (eps_g R0 −0.635 →
  −0.613, eps_s R0 +0.491 → +0.470).
  - ⚠ **MISSED:** "GDP peaks move < 0.5 % relative". The eps_i GDP trough deepens 2.1 % (MCE −0.4250 → −0.4339) and 1.6 % (HY), inside the
    band. [inferred] The Taylor rule's u-gap leg now offsets less. The prediction was partial-equilibrium.
  - **Two extremum sign flips in UNBANDED cells:**
    - R0 eps_g dwelling investment: +0.3015 @Q2 against −0.3014 @Q15, so the argmax swapped between equal lobes (measured in
      `nl3_b1_controls.txt`).
    - MCE eps_c business investment: +0.7038 @Q3 → −0.7044 @Q10, the same signature [inferred].
- **Hand acts:** README §6.2 business inv −1.6934 → −1.7415, GDP −0.425 → −0.4339, parity-1 100.12 → 100.71 %; regime table and R89
  estimates table regenerated; parity record re-frozen; sector probe (SEC PASS).
- **Coverage:** u_gap is relabelled PORT-EXACT by the principal's `apply_R105.py` (R105).
- **Disclosed, not edited:** the hand-run probes `p38_twin_ugap_probe.m` (T-L1) and `n22j_supply_split.m` (IDENT-U) still test the linear
  form.

## NL2-A3 — the non-market output accumulator (spec `specs/SPEC_NL2-A3.md`)
### NL2-A3 RESULT — ⛔ REVERTED under its own kill clause 2 (register §1.-628); no scoreboard kill; re-landing is the principal's call
- **Build:** four pilot aborts, all construction defects: a finiteness premise; a deleted helper; a closure capturing dbase by value; a patch
  that failed to apply.
- **Fifth pilot:** passed. Every control is clean and Check H passes. Mini: 0 new unpinned failures.
- **L152A:** NO KILL.
  - D0: 33 standing, none new.
  - D1–D5: PASS.
  - Class table: 27 moved, 0 verdict changes.
- **The kill:** P5 said "LR1/LR2 on AU_Q_NMK_L within 1e-4 of the record" and measured +0.9875 against +1.0021.
  - The record's value was the artefact: the retired main legs weighed 1.133w, offset by under-cumulating proxy legs.
  - The exact level lands at its components' weighted mix.
- **Other misses:**
  - P4: Q_NMK Q200 +0.27 % against a predicted −0.2 %.
  - P2: launch Q1 −0.028 % against a predicted < 0.02 %.
- **Evidence:** `evidence_A3_reverted/`.
- **Re-landed under R106 (register §1.-629/-630):** byte-identical to L152A's scored model (42ac14c30712); mini 0 new unpinned. P5's bar is
  restated as the LR1/LR2 walls.

## NL5-D2v — fiscal spending in volumes (R104; spec `specs/SPEC_NL5-D.md`)
### NL5-D2v RESULT — ✅ LANDED PROVISIONAL (register §1.-630); scored at the NL5 phase battery
- **Leg:** `−au_she_gx0·((G+IG)/YER/au_rs0 − 1)`.
- **C-SHE lockstep:** 5.6e-17.
- **15-arm mini:** 0 new; no W_G_GAP failure.
- **C6 (sign):** −0.111.
- **No-shock, D2v alone:** GDP −0.05 %, u-gap +0.045 pp, consumption −0.23 % permanently (the real-share drift under a debt rule with no
  integral action).

## NL5-D1 — exact debt dilution plus the pre-fiscal layer pass
### NL5-D1 RESULT — ✅ LANDED PROVISIONAL (register §1.-631); scored at the NL5 phase battery
- **Model:** 44f73e5cd9bf.
- **Controls:**
  - C3: layer lockstep and hashes pass.
  - C7: 0.141.
  - C8: 0.9053, with NC-a 1.0016 and NC-b 1.0883.
  - C-SEED, Check H and Check X: pass.
- **Mini:** 0 new unpinned.
- **No-shock:** GDP ≤ −0.022 %; u-gap ≤ +0.009 pp.
- **First pilot:** aborted on the helper's path, fixed.

## NL5-D3 — exact resource revenue (R107)
### NL5-D3 RESULT — ✅ LANDED PROVISIONAL (register §1.-632); scored at the NL5 phase battery
- **Model:** 76a0d45c6116.
- **Controls:**
  - C4: exact.
  - C12: eps_s moves REV_RES by 0.022 pp.
  - C5: restated under R107 (the netting is exact; the registered bar sat below the backward solver's numerical floor; traced in
    `nl5_d3_controls.txt`).
- **Mini:** 0 new unpinned.

## NL5 PHASE RESULT (register §1.-633)
- **Lands on L155A:** NL2-A3 + NL5-D2v. NO KILL; every guard PASS.
- **⛔ NL5-D1 REVERTED:** PF wall W3e. The AU_IB_NM reversion ratio is 5.012e-2 with D1 against 4.948e-2 without; the wall is 5e-2.
  - Isolated with L154A and a pilot plus PF-leg run on A3 + D2v.
- **⛔ NL5-D3 REVERTED:** it sits on D1, and is not itself the cause (identical W3e with and without it).
- **Evidence:** `evidence_D1D3_reverted/`, `evidence_L153A_D5kill/`.

## NL6-C1b — the exact trade balance
### NL6-C1b RESULT — ⛔ REVERTED (register §1.-634): PF wall W3e 5.025e-2 against 5e-2 on L156A
- **Correct in construction.** The no-shock NFA miss (0.67 pp) is attributed to the exact form's curvature at the −4.1 % launch import gap,
  plus the drift in the live nominal shares.
- **NL6-C1c:** blocked by its Tier 0 STOP (the AU_YEN launch step of 0.96 %/q exceeds 0.5).
- **Evidence:** `evidence_C1b_reverted/`.

## LD1 — the permanent-ToT u-gap (spec `specs/SPEC_LD1.md`)
- **Tier 0 + C1 (§1.-636):** u ≈ −0.07 pp permanent in all regimes (CONV-L); the carrier is the employment target's live legs; INHERITED.
- **R108 (§1.-637):** disclosed as N4.1's class.

## PROGRAMME STATE AT SESSION CLOSE (register §1.-637)
- **Landed:** NL1-A1, NL3-B1, NL2-A3, NL5-D2v (record L155A).
- **Reverted:** A2, D1, D3, C1b.
- **Blocked:** C1c.
- **Not started:** NL4, NL7.
- **Open:** the W3e redesign (§1.-635(b)).

## SESSION 2 (2026-09-26 evening; register §1.-638..-644)
- **Workstream 2, the no-shock nominal drift (§1.-638):** Baumol. AU_PI_G runs +0.0946 %/q above target forever (au_prod_pub = 0, no level ECM); ε grows 0.013 → 0.032 by Q361–400. **R110:** keep it and disclose.
- **Workstream 4, LD1 (§1.-639):** the permanent-ToT output gap is 46 % mining in potential and 54 % non-mining capital crowd-out. By the pre-set line it is N4.1's class, and R108 stands.
- **Workstream 7:** Check X S2's two blind spots are fixed (§1.-640; 0 → 38 of 1,882, the principal's run).
- **Workstream 1, W3e (§1.-641/-642/-643/-644):** W3E-R certifies neutrality (δg decay roots at T\* 320, witness 380). **R109:** ρ̄ = twice the slower control's half-life, capped at 0.995, giving 0.99288. The probe reads VALID | record PASS (run 1 STOPPED on a mis-transcribed K-G metric, disclosed). The principal applied it. **L157A NO KILL.**
- **Rulings:** R109 (bar), R110 (Baumol kept), R111 (C1c STOP restated on E(t)), R112 (A2 under the R102 hold), R113 provisional (NL4-E1: option A shares; DIS_REP in the same row; after W3E-R).
- **Specs:** `specs/SPEC_W3E_R.md` (+ Amendment 1), `specs/SPEC_NL4-E1.md`.

## SESSION 2, continued (2026-09-27; register §1.-645..-649)
- **NL5-D1 + D3 re-landed** under W3E-R: **L158A**, NO KILL. R105 relabel (COVERAGE 157 → 154) and the D2 re-pin were run by the principal. P8 (the Baumol dilution sign) MISSED and was disclosed.
- **NL6-C1b re-landed on its own battery: L159A, NO KILL. THE RECORD: L159A, ebd983ad09be.**
- **NL6-C1c** (R111 statistic, Ŝ +0.019): walled controls and W3E-R PASS, but **L160A D3 KILL** (R0 eps_eff_bar/RER lost its class sign) → REVERTED. Separately, under R110 the no-shock NFA drifts without bound.
- **NL4-E1** (Tier 0 BUILD): pilot and controls PASS, but the **HY no-shock reference does not converge** → REVERTED (undiagnosed).
- **NL2-A2 (R112):** the supply effect reproduces and W3E-R PASSES, but the **LR2/eps_ustar_A/HY/AU_KB_NM wall** (a near-edge record row) → REVERTED.
