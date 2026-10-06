# DIAGNOSIS SPEC: PF wall W3e on AU_IB_NM, and the AU_YEN launch seam (ladder-analyst, 2026-09-26; no model change)

The record is L155A (model 4a329d5e18f9). Principal's ruling (2026-09-26): diagnose W3e first. Walls are never widened.
Marks: [S] read in code or an artefact, [I] inferred, [A] assumed-absent.

## §1 W3e
### (a) What W3e measures [S]
**Shock** (pf_gates_twin.m:123-131): `pshk = log(1.10)` is added to `res_AU_PCOM_BAR` at Q1 only. AU_PCOM_BAR is a driftless random walk
(joint:2250), so this is a PERMANENT +10 % commodity-price trend level. AU_PCOM_L closes 0.1 of its gap per quarter.
- W3a–c certify that the trend parks: 1.7e-16, 0 and 0.0953.
- Two stale report labels, no number affected: :145 prints "res_AU_PCOM" (the shock is on `res_AU_PCOM_BAR` since P63), and :32-33 print
  "Trend-OFF baseline" (trend-ON since §1.-88).

**Solves:**
- MCE, T = 200, on twin_baseline(400) with TWIN_REBASE_SET=ref (pf_exhibit_setup.m:84-85).
- The control `ooC` and the permanent run `ooP` both use termPE = PESTAR, the no-shock fixed point at 2T = 400, held fixed in both runs
  (pf_exhibit_setup.m:44-48, 189-193; pf_solve_twin.m:197-198).

**Measured quantity** (:630-649):
- `dev_t = PE_MCE_AU_IB_NM(perm) − (control)`, t = 1..200.
- `peak = max|dev|`.
- `ratio = mean(|dev|, t = 186..190) / peak`.
- Wall: ratio ≤ 5e-2 for hosts with compiled ec ≥ 0.05 (au_ecm_pac_binv = 0.096). Slower hosts are reported only; a peak below 1e-8 counts
  as dust.

**PE law** (build_joint_mce.m:200-202): `PE_t = (1−ec)β·PE_{t+1} + ec·(TGT_t − TGT_{t−1})`, β = 0.98. For IB_NM, d = 0.8859 (half-life
5.7 q).
- **Target:** `AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w·AU_RKB_GAP(−1)`, with `AU_IB_NM_O = const + AU_ELS_L(−1)`.
- `sigma_nm_w = −0.2169` (business_inv.m:40).

**Origin:** DECISION_RULE_65.md:49-54 (§1.-86) pre-registered the wall, with no derivation of 5e-2 (it is 5× W2's 1e-2 [I]).
- The ec cut comes from §1.-84(6).
- §1.-128 disclosed a miss.
- §1.-441 M6: production R1 reads 1.56e-2.
- Kills: §1.-574 (5.328e-2), §1.-633 (D1, 5.012e-2), §1.-634 (C1b, 5.025e-2).

**A pass certifies [I]:** 186–190 q after the shock, the host's target-growth deviation is below 5 % of the PE's peak. That covers
neutrality and transition speed together; W3d2 (reported) separates them. For IB_NM, Q190/Q50 = 0.081 and falling, which points to speed,
not non-neutrality.

### (b) Why IB_NM sits at the wall
dev(201) = 0 (terminal PESTAR in both runs), so exactly: dev_t = ec·Σ_{j=0}^{200−t} d^j·δg_{t+j}, with
δg_t = Δ dTGT_t = sigma_nm_w·Δ dRKB_GAP_{t−1} (dELS_L's term is exactly 0 [S]).
1. **Not "a slow host".** ec cancels as a scale; the ratio depends on it only through d, and PE memory is 1/(1−d) ≈ 8.8 q ≪ 190. So
   ratio ≈ τ·(late δg / near-peak δg), the persistence of the USER-COST GAP's change. A higher ec lowers d, which reduces truncation and
   RAISES the ratio.
2. **What the wall tolerates.** With δg decaying at one root ρ from peak quarter t*, ratio ≈ τ·ρ^{188−t*}, τ ≈ 0.79–0.88. So 5e-2 admits
   ρ ≤ 0.981–0.985 (half-life ≤ ~37–47 q).
   - Loaded modes sit at that edge: NFA ρ0 0.9817; capital 1−δ_k 0.9866; the D3 nominal near-unit root (half-life 66–74 q).
   - AU_RKB_GAP reads them through: I10Y (policy, U_GAP; dU_GAP −1.0e-2 at Q50, −6.3e-2 at Q190); PIBAR/PITAR_EFF;
     AU_RP_K = P_IB_L + P_STAR_L − P_QNM_L (P_IB import weight 0.322); AU_CG_K; AU_TAU_CIT_GAP (via Y_GAP).
3. **Size check:** δg −1.07e-4 at Q50 and −8.68e-6 at Q190; ec/(1−d) = 0.841; the implied late mean is ≈ 6e-6 against 4.90e-6 measured.
4. **Truncation:** the true dev(201) ≈ ec·δg(201)/(1−dρ), not 0. Pinning it removes 12–21 % of the late numerator, pushing the ratio
   DOWN, against margins of ~1 %. The window sits 11–15 q from a pinned boundary (d^11 = 0.26).
5. **The denominator is a small net number:** IB_NM's W3e peak has ranged 2.6e-6 to 2.9e-4 across versions (ratio 1e-3 to 5.3e-2); under
   W2's transitory shock its peak is 1.18e-3, 12× larger.

**Answer to (b):** late user-cost drift / a small net peak × τ ≈ 0.8. Anything touching the early user-cost drivers or the slow modes moves
it at the 1 % level, which is the margin.

### (c) Why D1 and C1b push it up [S arithmetic]
| model | peak | late mean | ratio |
|---|---|---|---|
| L155A | 9.901e-5 | 4.899e-6 | 4.948e-2 |
| D1 | 9.800e-5 (−1.02 %) | 4.912e-6 (+0.27 %) | 5.012e-2 |
| C1b | 9.727e-5 (−1.76 %) | 4.888e-6 (−0.22 %) | 5.025e-2 |

- The denominator carries 79 % (D1) and 114 % (C1b) of the rise. **Neither row slowed the late reversion (C1b sped it); both shrank the
  EARLY peak.** §1.-633's "why dilution slows reversion" is mis-posed.
- **D1 [I]:** the permanent ToT rise in nominal GDP dilutes the debt ratio → the debt rule loosens → Y_GAP/U_GAP → TAU_CIT_GAP and the
  policy rate/I10Y → an early offset to the appreciation-driven user-cost fall.
- **C1b [I]:** the exact pcom leg is ~5 % larger than linear at a 9.5 % gap; the curvature and share legs move NFA → S_GAP → P_M → P_IB
  (0.322) → RP_K/CG_K → the user cost early.

### (d) Candidate resolutions that are not a wall change
| # | Candidate | Class | Decided by |
|---|---|---|---|
| G1 | Terminal truncation: fixed no-shock PESTAR pins dev(201) = 0, 11–15 q from the window | **Guard defect, if measured** | P-W2 |
| M1 | A slow nominal/RER/NFA mode leaking into the real target via RP_K/CG_K | Model (relative-price neutrality) | P-W1 |
| M2 | The labour-block permanent-shock drift (§1.-441/-442) via I10Y | Model; §1.-442's open principal question | P-W1 |
| E1 | The capital transition or NFA root | Economics, nothing to fix | P-W1 roots 0.982–0.987; δg → 0 at T = 260 |
| X1 | Re-estimate/un-port au_ecm_pac_binv (native 0.0247 vs 0.096) | **Not a resolution** (an exemption = a widening in disguise) | — |
| X2 | Threshold, window, cut, host set or normaliser | Wall redesign | Principal only |

**Guard bug vs widening.** A guard fix:
1. removes a dependence on an arbitrary numerical setting (T, the terminal pin, the guess);
2. is demonstrated on the UNCHANGED record model at two settings, with control hosts that do not move;
3. states its direction beforehand (here: UP, stricter);
4. leaves the threshold, window, cut, host set and normaliser unchanged;
5. re-scores the record first.

Anything else, or adopting it after a variant failed so that the variant passes, is a widening.
**Corollary [I]:** if G1 is real, L155A itself probably FAILS a corrected W3e; the fix cannot land D1 or C1b.

### (e) Measurement plan
**Common rules:** a clean tree at L155A, CWD dd_twin/model, caffeinate, one MATLAB at a time, never beside a battery. Judge each run by its
report token. Variants run only in scratch clones.

**P-W1 `w3e_anatomy_probe.m`** (construction byte-identical to pf_gates_twin.m:36-51, :123-131; PF_SETUP_CACHE=1 allowed)
- **Controls:**
  - K1: reproduce the gate's six W3e ratios to 1e-6.
  - K2: dev rebuilt from δg equals the solved dev to 1e-12 (negative control: β = 0.99 must break it by more than 1e-8).
  - K3: the δg identity to 1e-12.
  - K4: the RKB_GAP term identity to 1e-12 (negative control: dropping the rpk term must break it).
- **Outputs:** the dev path, t* and its sign, the late mean; exact per-driver contributions c_k at t* and over 186–190 (invert
  RKB's AR at au_rkb_ar_L1 first); each driver's decay root over Q100–150 and Q150–190.
- **Arms:** A0 = L155A; A1 = `evidence_D1D3_reverted/nl5_d1_d3.patch`; A2 = `evidence_C1b_reverted/nl6_c1b.patch`. Each variant's pilot runs
  first. Report A1−A0 and A2−A0 per driver.
- **Readings:**
  - RP_K/CG_K carry at least half the late numerator at root ≈ 0.99 → M1 (separate it from RER-at-the-NFA-root via the fitted root and
    P_IB − P_QNM against S_GAP).
  - I10Y carries it, with dU_GAP → M2.
  - Roots 0.982–0.987 and decaying → E1.
  - The variants' Δpeak concentrated in one driver → (c) attributed.

**P-W2 `w3e_horizon_probe.m`** (same construction; only the horizon changes; window Q186–190)
- **Arms:**
  - H-a: T = 200 (K1).
  - H-b: T = 260 with the same PESTAR (if pf_solve_twin.m:136's uref assert fires, rebuild; never pad).
  - H-c: T = 260 with PESTAR via pf_exhibit_setup(260) (2T = 520; VOID if the fixed point fails).
  - H-d: report only — the terminal at the shocked fixed point.
- **Outputs:** six ratios per arm; δg at Q190 and Q250; relres below 1e-10.
- **Bar:** s = |r(H-b) − r(H-a)|/r(H-a) for IB_NM. **Control:** AU_N_MKT and AU_IH must show s < 0.5 %, else IB_NM's s is UNATTRIBUTABLE.
- **Readings:**
  - s > 2 % with clean controls → G1 measured (report its sign).
  - s < 0.5 % → G1 rejected.
  - δg(Q250)/δg(Q190) ≪ 1 → neutral; ≈ 1 → a permanent growth change (a model defect).

**P-W3:** not run (no δ_k counterfactual — that would move a parameter toward a wall).

## §2 The AU_YEN launch seam (blocks NL6-C1c)
**Object [S]:**
- AU_YEN = model.inc:98 `(ΣEN_i − EN_M)·YER/(ΣV_i − M)`, with the same formula on history.
- PADJ_* are constant except PADJ_C (varying on history, held forward). AU_PTREND_L is not in YEN.
- Price laws give Δ(P_i_L + P_STAR_L) = PI_i exactly, so the RW1c anchors act only through Q1 inflation, not as a level step.

**Measured:**
- 100Δlog YEN(Q1) = 2.141 against n = 1.178; ε = 0.026.
- SHE_X 0.2485 → 0.2513 at Q1; AU_X_GAP +0.018 → −0.0018.
- [I] About 3.26 %/q nominal export growth at Q1: exports ≈ +0.5 of the 0.96 excess, imports ≈ −0.2, and the rest in the domestic legs and
  the YER/R ratio.

**Candidates [I]:**
- **Y-a:** sector-price ECMs zeroed at launch — PI_X 0.0347 toward P_X_STAR_L, PI_IB 0.07, PI_IH, PI_C 0.03 with au_pc_lvl0. 'Rebase'
  carries nothing on the nominal hosts, so an ECM pull offset on history by res_AU_PI_* fires un-offset at Q1. This is exactly RW1b's
  measured PQ case, fixed for PQ only.
- **Y-b:** the real-demand targets are rebased at the 12-q window mean, not at the launch quarter.
- **Y-c:** commodity-price convergence (export-deflator weight 0.68) — dynamics, not a jump.
- **Y-d:** a true seam — ΔPADJ ≠ 0, a residual zeroed at Q1, or an exogenous base that differs from its launch history.

**P-Y1 `yen_seam_probe.m`** (R0, no model change, ~2 min per arm; the nl6_t0.m:31-60 pattern)
- **Decomposition:** 100Δlog YEN = 100Δlog YER + 100Δlog N − 100Δlog R.
- **Table,** Q−8..Q12 plus the Q161–200 mean, with legs:
  - the YER identity components;
  - price legs w^N_i·PI_i;
  - PADJ legs;
  - composition legs (w^N_i − w^R_i)·100Δlog V_i;
  - the second-order residual.
- **Q1 drill-down** for any leg above 0.1 pp: its law's terms and its residual's Q0 value.
- **Cumulative excess** E(t) = Σ(100Δlog YEN − n) for t = 1..40 and 200.
- **Controls:**
  - CY0: reproduce 2.141178 and 0.026130 to 1e-6.
  - CY1: the legs sum to within 0.01 pp; negative control: flipping the imports' sign must break it.
- **Arms:** the default; TWIN_REBASE_WINDOW=1; TWIN_REBASE_TGTSHIFT=0; TWIN_REBASE_YGAP=0; res_carry='none' (reference only).
- **Readings:**
  - Nonzero ΔPADJ, Δres or base leg → Y-d.
  - A Q1 ECM term cancelled at Q0 by its residual → Y-a.
  - The step vanishes under WINDOW=1 → Y-b.
  - A smooth Q1–Q8 excess on the PCOM/X legs → Y-c.

**Fixes:**
- **Y-d:** a construction fix at the data stage (no ruling).
- **Y-a:** extend the RW1b/RW1c launch-quarter rebase to the named sector price hosts (ruling).
- **Y-b:** the rebase-window doctrine and R102 (ruling).
- **Y-c:** restate C1c's STOP line on E(t) (a bar change → ruling).

[I] The same Q1 step hits D1's dilution, so fix the seam before re-attempting D1.

## §3 Ordered plan
1. P-Y1, all arms (~10 min).
2. P-W1 on A0 (~20 min).
3. P-W2 on A0: H-a and H-b (~35 min), then H-c (~40 min), then H-d (~20 min).
4. P-W1 on A1 and A2 in scratch clones.
5. P-W2 H-b on A1 and A2, only if A0 shows s > 2 %.

Then STOP and bring the readings to the principal. Propose nothing to W3e in the same session; D1 and C1b stay reverted.
**STOP rules:** any K or CY control fails; a variant pilot ABORTED (VOID arm); any change under dd_twin/{model,blocks,simulation,data} on the
real tree.

## §4 Decisions the principal would face
1. **G1 measured:** a horizon-invariant W3e (T = 260, same window, bar, cut) is a guard fix — a ruling, and it probably makes L155A FAIL.
   Rule on it on the record first.
2. **E1:** as designed, W3e caps the half-life of any mode loaded into the IB_NM user cost at ~40 q, on a model with modes at 38–74 q by
   design. Either keep the wall (D1 and C1b stay blocked) or redesign it to certify neutrality (δg → 0) rather than speed (a ruling). Never
   widened in-session.
3. **M1:** a model row on the investment deflator's relative-price neutrality before D1 or C1b.
4. **M2:** routes to §1.-442's standing question.
5. **YEN seam:** rulings only for Y-a, Y-b or Y-c; Y-d is a construction fix.
6. **Recorded so nobody proposes it:** re-porting or re-estimating au_ecm_pac_binv is NOT a W3e resolution (X1).

**Limits:** t*, the decay roots and the YEN legs are unmeasured [A]; every mechanism in (c) and Y-a..Y-d is [I] until P-W1 and P-Y1 run.
