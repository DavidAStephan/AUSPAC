<!-- model-sha1: 491d626c3d1793957fd89de87336d2afd63d48fe | written 2026-09-27 by ladder-analyst (read-only), ruling R124 | register 1.-660 -->
## D-KB: read-only diagnosis design for the HY AU_KB_NM overshoot on LR2/eps_ustar_A

**Short answer.** The measurement that follows is designed to test one main explanation, and the existing records already support it strongly. Under the permanent NAIRU shock, a small u-gap stays parked in every regime. The Taylor rule turns it into a parked policy-rate gap of about −0.0034 to −0.0039 pp annualised. Only in HY does that gap reach business investment: HY's forward 10y rate inherits it, and it flows through the user cost into the target and the Tobin-q leg. The result is that non-mining capital sits above its labour scaling. If this is confirmed, the overshoot is the correct CES response to a permanently lower real rate. The defect would then be the parked gap, not the business-investment block.

### ⚠ First: the headline number has moved
- R124 and register §1.-649 cite **+1.0810** as the record, measured at L159A. [stated]
- The tracked `/Users/davidstephan/Documents/AUSPAC/dd_twin/probes/lr_neutrality_report.txt` (run 2026-09-27 17:33, model 491d626c3d17) reads HY AU_KB_NM at **+1.0643 / +1.0750 / +1.0734** for Q100 / Q160 / Q200. That is 0.0347 over the required value, about 69 % of the tolerance, against 84 % at L159A. [stated, report:478]
- D-KB must be measured on the current tree and cite that stamp.

### (1) The algebra

**Where 1.0387 comes from.** `lr_probe.m:600` sets the required value to 100·[log(1−(u−1)/100) − log(1−u/100)], with u the baseline AU_UBAR_EFF at T. [stated]
- This is exactly the change in effective labour: `AU_ELS_L = log(1−AU_UBAR_EFF/100) + AU_EFF_L + AU_LSUP_L` (joint:2984). [stated]
- It equals 1/(100−u) %, which implies a baseline NAIRU of about 4.23 %. [inferred]
- The same value is applied to every quantity in the Q list (:604).

**Business-investment host, long-run fixed point** (joint:2333/2336/2339/2345/3005). Write x for the deviation of log AU_IB_NM, Δ for shocked minus no-shock, and assume KB_NM follows IB_NM in the long run (the accumulation at :3005 is exact, so Δlog KB → x):

x − ΔELS = [ ecm·(scale−1)·ΔELS + (ecm·σ_w − kacc·θ_kq/uc)·ΔRKB + Δpe_ibnm_o + hat_w·Δpe_ibhat − kacc·(Δlog KB − x) ] / (ecm + kacc)

- The growth-neutrality correction and the accelerator enter only as diff() terms, so they drop out in the long run.
- **Neutrality holds** only if scale = 1, ΔRKB(T) = 0 and Δpe(T) = 0.
- Values at the A2 pilot vintage (re-read them with `model_facts.py`): ecm 0.096, kacc 0.05, σ_w −0.2169, θ_kq 0.8255, uc_k_ss 2.4739, au_rkb_i10y 0.625, au_rkb_ar_L1 0.317, scale 1, δ 0.0134. [stated, NL2A2r_pilot.log:2314-2359, 5322]

**The user-cost law** (joint:2369): AU_RKB_GAP = au_rkb_i10y·AU_I10Y_GAP + ar·RKB(−1) + Fisher, RP_K, CG_K and CIT legs. Each leg's terminal is amplified by 1/(1−ar). [stated]

**How the three regimes differ on this arm:**
- **R0:** AU_I10Y_GAP = AU_PV_I + TP (joint:2360), the belief PV. It reads **+0.000000 at every horizon** (report:419). [stated]
- **HY:** `build_joint_mce` hybrid mode sets pac_on=0 (:109, :180-183). PAC hosts keep the same backward h-vectors as R0. Two things are forward: the 10y becomes the 40-quarter EH average of AU_I_GAP (Form A, :249-255), and AU_PV_I_UIP is forward (:261-265). [stated] HY's 10y reads −0.0045 / −0.0037 / −0.0034 and equals the short rate at T. [stated]
- **MCE:** the short rate decays toward zero near T (−0.0017 / −0.0013 / −0.0005). [stated]
- **The Taylor rule** (joint:2219) reads only PI_GAP(−1), U_GAP(−1) and its own lag. So a parked policy gap means a parked u-gap: HY U_GAP is +0.0018 / +0.0016 / +0.0013 pp, R0 is +0.0015 → +0.0017. [stated values; causation inferred]

**Rough size, for choosing what to measure only.** At T: ΔRKB ≈ 0.625·(−0.00086 %/q)/0.683 ≈ −0.00079. The two long-run legs then give about **+0.020 %**. Measured HY−R0 is +0.027 at T and +0.033 at Q160. [inferred]

**Existing records already show proportionality.** HY−R0 AU_KB_NM at Q160 divided by the HY 10y at Q160:
- today: 0.0332 / 0.00368 ≈ 9.0 % per pp annualised;
- A2 mini report: 0.0525 / 0.00595 ≈ 8.8.
- A2 lowered the parked policy rate in R0 as well (−0.0065 vs −0.0039), but R0's KB_NM moved only +0.005 while HY's moved +0.021. That is consistent with R0 being insulated through the 10y. [stated values, inferred reading]

**Converging or parked?** HY KB_NM peaks between Q100 and Q160, then falls only 0.0016 over the last 40 quarters. At that rate the 0.035 excess would take roughly 870 quarters to close, so it is **parked** on R70 terms. R0 is still rising (+0.0042 over 40 quarters) from below and has already passed the required value. [inferred]

### (2) Hypotheses, ranked, each with a deciding measurement

The instrument is a new read-only script `dd_twin/probes/dkb_probe.m`, run with CWD `dd_twin/model` and called by name:
`caffeinate -i matlab -batch "addpath('../probes'); dkb_probe"`
- **Env knobs:** DKB_T (default 200), DKB_CUT (a parameter name or empty), DKB_REGIMES (default R0,HY).
- **Output:** `research/model_build/programmes/nonlinear_scope_2026-09-26/evidence_DKB/dkb_T<T>_<cut>.txt` only.
- **Construction:** copy `lr_probe.m`'s R0 section (:150, :201-235) and HY section (:298-361) verbatim for the eps_ustar_A arm alone, plus its local functions `shape_of`, `paths_ds`, `paths_oo` (:492-516).
- **DKB_CUT** sets that parameter to 0 in M_.params after each compile: after :150 for R0, after :328 for HY. The no-shock reference is re-solved under the cut.
- **Output content**, at Q100/Q160/Q200 (plus Q360/Q400 when T=400):
  - Δ of each additive term of joint:2333, times its coefficient;
  - ΔRKB split into its six legs;
  - Δpe_ibnm_o and Δpe_ibhat, split by state by parsing the h·state terms of joint:2327/2330;
  - the Taylor-implied long-run gap (φπΔPI + φuΔU)/(1−ρ);
  - 100·Δlog KB_NM, 100·Δlog IB_NM, 100·ΔELS and the required value;
  - the wedges W_RKB, W_PE, W_stock, W_dyn and W_scale.
- **Why not re-run lr_probe:** it overwrites the tracked report, and LR_DUMP writes lr_transition_dump.txt. If lr_probe is used anyway (for example LR_T=400 LR_ARMS=eps_ustar_A LR_REGIMES=R0,HY, where Q200 is then dev@T/2), copy the report aside and restore it. Run nothing concurrently, because the HY build regenerates consumption_joint_hyb.mod.

| # | Hypothesis | Deciding reading | What it predicts | What it predicts if false |
|---|---|---|---|---|
| **H1** | HY's forward 10y inherits the parked policy gap and passes it through RKB into the target and q-gap | W_RKB at T in HY and R0; the i10y share of ΔRKB; the cut run DKB_CUT=au_rkb_i10y; M0 | HY W_RKB about +0.012 to +0.030 and at least 60 % of HY−R0; i10y leg at least 80 % of ΔRKB; R0 W_RKB < 0.003; under the cut, HY KB_NM@T within ±0.01 of R0's (HY−R0 shrinks by at least 60 %); M0 vintages lie on a ray through the origin with slope about 9 | W_RKB < ⅓ of HY−R0, or HY−R0 still > 0.018 after the cut |
| **H3** | Parked companion states feed the PAC expectation terms (h·Δz; same h in R0 and HY) | W_PE and its top five states, both regimes | W_PE is at least 50 % of HY's excess over required and is mostly non-RKB states (U_GAP, YHAT_NM, I_GAP, S_GAP); it also explains R0's own +0.007 | W_PE < 0.25 of the excess |
| **H4** | A non-gap user-cost leg has a permanent terminal (a real non-neutrality) | Fisher, RP_K, CG_K and CIT legs of ΔRKB at T, both regimes | Those legs are at least 50 % of ΔRKB and nonzero in R0 too | Those legs < 5 % of ΔRKB |
| **H7** | Stock memory: HY's earlier investment burst, while the 10y was lower, has not yet unwound | W_stock = −kacc·(Δlog KB − x)/(ecm+kacc) at Q160 vs Q200; IB_NM excess compared with KB excess | KB excess > IB_NM excess and W_stock falling; the long run converges | KB excess ≈ IB_NM excess, i.e. parked |
| **H2** | HY's forward terms are cut off at T=200 | DKB_T=400: KB_NM and i10y at the **same calendar quarters** Q160 and Q200 | \|ΔKB@Q200\| between the T=200 and T=400 solves > 0.005 | \|ΔKB@Q200\| < 0.002; then Q400 separates parked (still > 1.06 with 10y < −0.002) from slow convergence |
| **H6** | The reference is wrong (scale ≠ 1, or the permanent shift in AU_UBAR_EFF is not exactly −1) | Control C2 | Fails | Passes |
| **H5** | HY solver acceptance | Arm relres | — | Already 6.25e-14 CONVERGED on the record, so ruled out [stated] |

**M0 (MATLAB-free, read-only, do first).** For each committed version of `lr_neutrality_report.txt` (`git log`, then `git show <sha>:dd_twin/probes/lr_neutrality_report.txt`), extract HY−R0 KB_NM at Q160 against the HY I10Y at Q160. This also recovers the L159A 10y value that went with +1.081.

**Controls.** Each can fail; any failure stops the run and is **not** a measurement.
- **C0, reproduction:** the uncut T=200 run reproduces R0 +1.046077 and HY +1.073409 to 1e-5.
- **C1, identities:** the host deviation identity at joint:2333, the RKB law at :2369, and the per-state pe sums close to 1e-9 across **every quarter 1..T**, not just the reported ones.
- **C2, reference:** 100·ΔELS(T) equals the required value to 1e-6 in each regime, ΔAU_UBAR_EFF(T) = −1, and au_binv_scale = 1.
- **C3, the cut takes effect:** after the override M_.params reads 0, and the HY no-shock RKB path changes (max diff > 1e-6). The HY no-shock solve must still converge (relres < 1e-10); otherwise the result is INCOMPLETE.
- **C4, R0 insensitivity:** under the au_rkb_i10y cut, R0 KB_NM at T moves by < 0.002 (its Δ10y is identically 0). A larger move is non-linear contamination through the baseline, to be subtracted and disclosed.
- **C5, placebo:** DKB_CUT=au_rkb_cit must move HY KB_NM at T by < 0.003. If it moves it by about 0.027, the cut design is uninformative.

### (3) Stop rule
- **STRUCTURAL, fixable in a row (A2 may then return under R124).** At least 50 % of HY's excess over required at T is a term that stays nonzero when every gap and rate is zero: H4's legs, a pe constant or level term, or scale ≠ 1. The row is named in the block that owns that law.
  - If C2 fails, the wall reference itself is in question. That concerns walls set under R67/R70 and **needs a principal ruling**; stop there.
- **H1 confirmed (parked-gap transmission).** The cause is located, but **no business-investment row follows**. The transmission is correct economics, and every lever on it is closed or ruled:
  - Form A under R-B3(a), §1.-89;
  - the insulated belief VAR (closed);
  - au_rkb_i10y, which is estimated at t = 4.41;
  - uc_k_ss and σ_nm, which are ported.
  - The root is the parked u-gap, which is the D0 labour-re-absorption slow mode that §1.-649's option (iii) already owns. D-KB then reports which term of the Taylor rule carries the gap. A2 stays reverted until that slow mode is fixed. Any proposal to net parked-gap transmission out of LR2 **needs a principal ruling** (R124 forbids extending R96 to it).
- **TRUNCATION (H2 confirmed, at least 50 % of the excess).** Disclose only. Under R70, no longer horizon is a remedy and no T=200 verdict is re-judged.
- **UNATTRIBUTABLE.** If W_dyn plus the unexplained remainder is more than 30 % of the excess at T, stop and report. No row.

**Files:**
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/probes/lr_probe.m` (:57, :115-123, :150-361, :595-612)
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/probes/lr_neutrality_report.txt` (:395-512)
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/model/consumption_joint.mod` (:2219, :2326-2345, :2360, :2369, :2440-2444, :2984, :3005)
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/business_inv.mod` (:238, :263, :288, :378-461)
- `/Users/davidstephan/Documents/AUSPAC/dd_twin/model/build_joint_mce.m` (:109, :180-183, :243-265)
- `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/evidence_A2_R112_reverted/lr_neutrality_report_A2mini.txt` and `NL2A2r_pilot.log`
- `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/DECISIONS_2026-09-27.md` (R124)
- `"/Users/davidstephan/Documents/AUSPAC/research/open project issues.md"` (§1.-649, line 487)