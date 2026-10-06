# ROW IG7c — household PROPERTY income from distributed GOS (the principal's ruling §1.-557(3); IG7 phase, WORKFLOW §IG7)
<!-- written 2026-09-24 BEFORE the build, under the principal's instruction "ok implement the remaining items ... feel free to skip review
     and run long batteries". Model of record f5622a16afb9 (IG7a landed on L129A, commit 8ba1fa43). -->

**Written for:** the session that builds it and the principal reading the result in the morning.

## Why
`AU_PROP_H_REAL_GAP` (household property income, the `beta_cp` tilt and the saving and aggregate-income gaps) is a ported proxy:
- an AR(0.644) on lagged output, house-price, rate and commodity gaps (`au_rho_prop_h`, `au_alpha_prop_y/ph/i/com`, `fiscal.mod` [H11]);
- in the income account, household property income is the distributed part of operating surplus.

The phase's goal: every dollar of GOS has a recipient.

## The change
- **Identities (`simulation/identities/model.inc`):**
  - `AU_GOS_DIST = AU_GOS_NM + AU_GOS_AG + (1 − au_phi_fo)·AU_GOS_M` — the operating surplus that can be distributed to resident
    households:
    - market non-mining, farm, and the domestically owned share of mining (`au_phi_fo` = production's `phi_fo` 0.7, READ; the multi-block
      pattern, the identities block's TP with an equality assert against the financial block);
    - non-market GOS goes to government, and dwellings GOS is imputed rent, already a separate household line.
  - `AU_PROPN = exp(AU_PROPADJ)·AU_GOS_DIST` — household property income receivable, nominal.
  - `AU_PROP_HR = AU_PROPN / exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100)` — the same at consumption prices (IG7a's deflator).
- **Data (`build_dbase.m`):**
  - `AU_PROPN` = ABS 5206 household total property income receivable (A2302916W, SA, $m → $bn);
  - `AU_PROP_HR` = `AU_PROPN/(IPD/100)`.
- **`build_sector_layer.m`:** the `AU_GOS_DIST` history by its identity. `AU_PROPADJ` = log(`AU_PROPN`/`AU_GOS_DIST`) is TIME-VARYING on history
  (carried backward and forward) and held at launch on the projection, so the identity holds exactly on history (the IG7a-D pattern).
- **`fiscal.mod` [H11]:** `AU_PROP_H_REAL_GAP = log(AU_PROP_HR) − (AU_NSTAR_L + AU_EFF_L + AU_LSUP_L − AU_NSUP_L) − au_prop_launch + res_AU_PROP_H`.
  - The trend is NSTAR + PROD_LAB, as for labour income. `au_prop_launch` re-centres the gap to 0 at the launch quarter (P57 idiom, set by
    fiscal.m).
  - `au_rho_prop_h`, `au_alpha_prop_y`, `au_alpha_prop_ph`, `au_alpha_prop_i` and `au_alpha_prop_com` RETIRE.
  - **Disclosed:** the proxy's house-price and interest legs go. Imputed rent is `AU_VN_DW` (already household income), and interest on
    deposits is the host's own `AU_DEP_INC_GAP` leg.
  - The coverage row `prop_H_real_gap` goes PORT → DDFORM (ratchet re-based 157 → 156).

## Bars (pre-registered)
- **P1:** pilot ALL PASS; WALL 1 checks the new identities and the flow equal their histories.
- **P2:** the calibration closes; no-shock inflation Q4–Q8 within 2.5 ± 0.5 %.
- **P3:** no-shock property-income gap: |PROP(Q200) − PROP(Q100)| < 0.1 % (no drift); the level is reported.
- **P4:** |ΔPROP at Q200| < 0.05 % on LR1, LR2 and LR4.
- **P5:** the mini holds its walls. The landing battery shows no new D0 failure, no lost D3 sign, D4/D5 PASS and D2′ 0 implausible — every
  D-row is read.
- **Reported:**
  - the monetary and commodity consumption cells;
  - history corr(flow, proxy) and sd;
  - the mean growth of real property income net of trend.

## Kill clauses
P1–P5; a guard failing for a reason not named here. Revert from the archived patch.

## ⛔ IG7c as built: KILLED at Tier 0 on P3 and REVERTED (`evidence/ig7c_built_t0.txt`, `ig7c_launch_seam*.txt`; patch `evidence/ig7c_reverted_T0/`)
- **Pilot:** ALL PASS. Property income / distributable GOS = 0.432 at launch (history 0.248 → 0.439, rising).
- **Bars:**
  - P2 PASS.
  - P4 PASS: LR1 −0.019, LR2 −0.020, LR4 −0.004.
  - **P3 FAIL:** the no-shock property gap reads +4.28 % at Q1 (launch 0), +8.57 @Q20, +6.85 @Q100, +6.38 @Q200.
- **Reported:** a permanent +10 % commodity price raises property income +2.2 % (the mining-GOS channel, as designed); monetary consumption
  −0.653 % @Q13.

**Cause, measured:** a LAUNCH SEAM IN THE SECTOR LAYER, not the income flow. The flow `log PROP_HR − trend` is flat after Q1.
- **No-shock GDP jumps +1.3 % at Q1:**
  - dwelling investment +11 %;
  - business investment +3.2 %;
  - the IG2 discrepancy move 0.83 $bn.
- Market GVA (the demand residual) jumps +2.25 %, and market GOS +5.8 % (GOS is VA less COE, so leveraged).
- The demand jumps are the demand targets' LAUNCH STATE: row BL1b (§1.-570) fixes it.
- **IG7c is re-measured on the same bars once BL1b lands.**

## ⛔ IG7c re-measured AFTER BL1b (L130B model): still KILLED on P3 (`evidence/ig7c_reverted_T0/ig7c_built_t0_after_BL1b.txt`), REVERTED again
- **The no-shock property gap:** Q1 +4.28 → **+3.24 %**, but +6.80 @Q4, **+8.28 @Q20**, +7.87 @Q40, +6.85 @Q100, +6.38 @Q200. The
  Q100 → Q200 drift is −0.47 against the 0.1 bar.
- **Everything else holds:** P2, P4 (LR1/LR2/LR4 −0.019/−0.019/−0.004) and P5; the commodity channel +2.2 %.
- **So the launch jump was only part of it.** `[inferred]` Distributable GOS inherits the no-shock path of MARKET PROFITS. Market GVA is the
  demand residual and COE is wages × employment, so the profit share moves for decades and GOS (VA − COE) leverages it about 2.5×.
- **For the principal (IG7c needs a design ruling, not a tolerance):**
  - **(a)** a smoothed dividend payout (property income a Lintner-type partial adjustment toward the distributed share of GOS);
  - **(b)** first make the market profit share's no-shock path stationary (a sector-layer row);
  - **(c)** accept a level that converges slowly, with P3 re-set by you (P3 is a pre-registered bar, never widened here).

  Patch archived; the design is otherwise sound (neutral, commodity channel live).

## ⚖ R86 (the principal, 2026-09-25: "implement your recommended decisions") — option (c): P3 RE-SET, IG7c re-lands
- **P3 was the session's own Tier-0 bar, not a gate wall.** The no-shock property-income level is a property of the baseline (the market
  profit share's slow path).
- **P3 is re-set by the principal** from "no drift (|Δ Q100 → Q200| < 0.1 %)" to "**no divergence**": the no-shock gap is returning toward its
  launch value, |PROP(Q200)| < |PROP(Q100)|.
- The level (+8.3 % @Q20, +6.4 % @Q200 after BL1b) is DISCLOSED.
- P1, P2, P4 and P5 are unchanged; every landing-battery wall still decides.
- Re-land: the archived patch, then pilot → Tier 0 → calibration → mini → landing battery.

## ⛔ IG7c under R86: Tier 0 and mini PASS, KILLED on L132A D1, REVERTED a third time (`evidence/ig7c_reverted_T0/L132A*`)
- **Tier 0 under the re-set P3:** P2, P3 (6.38 < 6.85), P4 and P5 all PASS. Calibration YUP −0.00812. Mini 288/0/0.
- **L132A:**
  - D0 21 standing, none new, and one more pinned cell HEALED (`LR3/eps_pibar_au/MCE/AU_IG`).
  - D3 REGAINED R0 `eps_tot_perm/consumption_pct`.
  - D2′, D4 and D5 PASS.
  - **D1 KILL:** `pf_phase2` crashed.
- **The crash:** the HY regime's 400-quarter drive-OFF reference solve (`pf_uref_twin`) failed, relres Inf with 262 of 400 columns solved.
  The mini's 200-quarter runs passed.
- **`[inferred]`** Property income is `log` of distributable GOS. Market GOS (VA − COE) is a leveraged residual, and on the drive-off
  reference path at long horizons it can reach zero, where the log is undefined.
- **Check V** also flagged `au_prop_launch` untagged: a hand act, moot after the revert.
- **For the principal:** property income needs a base that cannot reach zero. Options:
  - a share of market VALUE ADDED with a profit-share elasticity;
  - a Lintner-smoothed payout on a strictly positive base.

  Both are specification choices beyond R86.

## ROW IG7e — the consumption income tilts estimated (Tier 0, diagnosis only; `ig7e_tilt_estimation.m`, `evidence/ig7e_tilt_estimation.txt`)
- **Method:** the model of record's history host residual regressed on b0·(x_i(t−2) − YH(t−2)), 1997Q3–2025Q4 (T = 114), OLS with Newey-West(4)
  standard errors. The three income gaps less their `w_sav`-weighted mean are exactly collinear, so the transfers tilt is dropped and only
  two income net tilts plus wealth are identified.
- **Results:** Δβ labour (the IG7a ABS flow) +0.82 (t 0.49); Δβ property +1.06 (t **2.57**); Δβ wealth −1.44 (t −1.59). R² 0.11.
- **Verdict: nothing changes.**
  - Labour is not significant, so the imposed family propensity `beta_cl` 0.5135 stands (doctrine: calibrate where unidentified, disclosed).
  - Wealth is not significant.
  - Property is significant, but it is estimated on the PROXY (IG7c is not landed). It would put `beta_cp` near 1.15, above the labour
    propensity, which is implausible. It is not an estimate on ABS property income, so it is not applied.
  - The saving weights `w_sav_L/T/P` are already ABS GDI shares (production's SA re-pin, 2026-07-10), so there is nothing to re-estimate
    there.
- **Re-run** once IG7c's property flow lands.

## ⚖ ROW IG7c2 (the principal: "implement your decisions", 2026-09-25; register §1.-575) — PRE-REGISTERED BEFORE THE BUILD
- **The base cannot reach zero.** Identities:
  - `AU_VA_DIST = AU_VN_NM + AU_VN_AG + (1 − au_phi_fo)·AU_VN_M` — distributable nominal value added, strictly positive;
  - `AU_SH_DIST = AU_GOS_DIST/AU_VA_DIST` — its profit share;
  - `AU_PROPN = exp(AU_PROPADJ + (AU_SH_DIST − au_sh_dist0)/au_sh_dist0)·AU_VA_DIST`.
- **To first order** this is IG7c's `PROPADJ·GOS_DIST`, since log(sh) ≈ log(sh0) + (sh − sh0)/sh0. It is strictly positive on any path, so
  `log AU_PROP_HR` is always defined.
- `au_sh_dist0` = the profit share at launch (READ, the identities TP). `AU_PROPADJ` is time-varying on history so `AU_PROPN` is the ABS series
  there.
- The rest is IG7c as built (the flow in `fiscal.mod`, the proxy's five parameters retired, R86's P3).
- **Bars:** P1–P5 with R86's P3, and additionally **P6** — the landing battery's PF phase-2 (the HY 400-quarter drive-off reference) solves:
  L132A's kill, read explicitly.

### IG7c2 + PM0: Tier 0 PASS (`evidence/ig7c2_built_t0.txt`, model 12468d04)
- **Pilot:** ALL PASS; the identities TP files now carry `au_sh_dist0` (the first build's appended `parameters` line was ignored by the aggregator, "Unknown symbol", fixed by rewriting the TP files whole).
- **P2** PASS: calibration YUP −0.007318, NADD −0.002058, MUP +0.014111; inflation Q4–Q8 2.33–2.47; u-gap peak 0.874 @Q3.
- **P3′** PASS: the no-shock property gap is +3.27 @Q1, +8.50 @Q20, +7.01 @Q100, **+6.53 @Q200** (6.53 < 7.01). The level is disclosed (IG7c's as-built +6.38 @Q200).
- **P4** PASS: ΔPROP at Q200 is LR1 −0.019, LR2 −0.020, LR4 +0.041 (bar 0.05).
- **P5** PASS (Tier-0 legs).
- **Reported:**
  - commodity +10 % permanent: property income +2.27 % long run;
  - monetary 100 bp: property gap −1.25 @Q8, consumption −0.653 % @Q13 (IG7c as built: the same).
- **Check V:** `au_prop_launch` is tagged DERIVED in fiscal's report. This was L132A's flag, now carried in `apply_IG7C2.py`.
- **Next:** calibration → mini → landing battery **L135A**; P5 and P6 are read there.

### ✅ IG7c2 + PM0 LANDED on L135A (register §1.-575; model of record 12468d041339)
- **Mini:** 288/0/0. Calibration YUP −0.00814, NADD −0.00183.
- **L135A: NO KILL.**
  - D0: 21 standing, none new; `LR3/eps_pibar_au/MCE/AU_IG` HEALED.
  - **D1 PASS, and with it P6:** `pf_phase2` solves, terminal fixed point relres 1.5e-15.
  - D2′: 0 implausible.
  - D3: 0 lost; REGAINED R0 `eps_tot_perm/consumption_pct`.
  - D4, D5: PASS.
- **Guards:** Z 48 (was 49) and Q 31 are standing. U, W, TT and SEC pass after the hand acts, and V after the `au_prop_launch` DERIVED tag.

### ROW IG7e re-run on the ABS property flow (register §1.-576)
- Δβ labour +2.40 (t 1.51); Δβ property +0.32 (t 1.87); Δβ wealth +0.03 (t 0.19); R² 0.06; T = 114.
- **Nothing is significant, so nothing is applied.** The proxy-era property t 2.57 did not survive the switch to the ABS flow.
- The host residual's history mean +0.0069 (t 2.62) is disclosed; it is history-only, because the projection is rebased at launch.
