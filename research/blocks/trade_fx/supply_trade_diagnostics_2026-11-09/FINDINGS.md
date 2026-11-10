<!-- model-sha1: f2326f90ee33b31b30f46bddc53f5b23173b3ff5 | repo-head: 21e4d4510 | flags:  | written: 2026-11-09 -->
# Supply and trade diagnostics on XCL1 (register §1.-1162)

The four follow-ups from row XC (§1.-1161), measured on the record f2326f90ee33. **No model change.**

**Instrument.** `tools/run_dump.sh` runs a workspace copy of the comparator probe with `COMPARM_DUMP`, which writes the level of every
endogenous variable. `tools/add_arms.py` adds two DIAG arms to that copy only: `prod_perm_endo` and `prod_perm_fiscfix`, with labour
efficiency +1 % permanent from Q1 and the exchange rate endogenous. Neither arm is applied to the live probe.

**Readers.** `tools/rd.py` gives shocked minus no-shock (`L:` = log difference in %). `tools/gdp_contrib.py` gives share-weighted GDP
contributions, which sum to %GDP within 0.003.

Dumps went to the session scratchpad. The decompositions are kept in `evidence/`.

## 1. Net foreign assets −2.6 % of GDP after a home-only productivity rise

**Cause [stated]: the NFA anchor `AU_NFA_BAR`, not the trade balance.**
- `AU_NFA_GDP` tracks `AU_NFA_BAR`: −2.597 against −2.587 at Q199.
- `AU_TB_GAP` is 0.0000 from Q20 on, because exports and imports reach their targets.

**How the anchor moves.** Its commodity leg is `−φ_fo·w_qn_m·100·(AU_PCOM_AUD_BAR − norm)`, with φ_fo 0.7 and w_qn_m 0.118.
- Under R279 (principal, §1.-916) it prices commodities in A$ at the REAL exchange rate.
- So the 0.5895 % FEER depreciation reads as a permanent rise in foreign owners' A$ mining income: 0.0487 % of GDP a quarter, which is
  `AU_INC_OUT_GAP` +0.066 including the interest term.
- The steady state is −0.0487 / (θ − χ(i+tp)/100) = −0.0487 / 0.01826 = **−2.67**, against −2.60 at Q199, still converging.
- MCE gives −2.63 at Q199.

**What the anchor leaves out [inferred].** It counts the outflow side of the valuation effect, foreign owners' larger A$ profits. It does
not count the matching inflow: the larger A$ value of the resource exports that generate those profits. `AU_TB_GAP` is target-relative
by construction (row NL6-C1b) and reads only the US$ commodity cycle.

**Size of the omitted inflow [inferred].**
- Resource export receipts rise about w_x_res·SHE_X·0.59 ≈ 0.075 % of GDP a quarter, against 0.049 out.
- On these numbers the net current-account effect of the depreciation's valuation would be about +0.03 % of GDP a quarter, not −0.05.
- This is arithmetic on the model's own shares. It does NOT account for the A$ value of non-resource exports and imports.

**Before XC.** The term was dormant on home supply shocks, because S_BAR did not move. It still acts on world-demand and commodity
shocks, which move S_BAR.

**Options, all for the principal (R279 is theirs):**
- (a) Leave it, and disclose that a real depreciation lowers equilibrium NFA through foreign mining ownership alone.
- (b) Add the receipts leg so the anchor reads the NET resident share, (1 − φ_fo).
- (c) Have the anchor read the US$ price at the launch real rate.

## 2. GDP slower than FR-BDF on productivity (Q39: +0.67 against +0.81); investment short on home-only shocks

**GDP at Q39** (`prod_1pct_phased_ruleoff_neerw`, R0) is potential +0.78 plus the output gap −0.11. FR-BDF has potential +0.815 and a gap of −0.011.

**Two thirds of the shortfall is demand lagging supply [stated, decomposition]:**
- Government consumption is +0.53 % against a target of +0.72. Its EC speed is `au_ecm_pac_g` 0.05 (half-life ~14 q), and it
  contributes +0.11 pp.
- Consumption is +0.64 against a target of +0.74 (FR-BDF +0.72).

**One third is slower potential:** the capital stock is +0.38 % at Q39.

**Business investment is LARGER than FR-BDF:** +1.04 against +0.59.

**Comparator instrument [stated].** The arm phases efficiency in as 1−0.86^t, which its definition calls "FR-BDF's trend law". FR-BDF's own
panel reads 0.637 / 0.868 / 0.952 at Q4 / Q8 / Q12, which is 1−0.776^t. So the arm feeds the shock in slower than the paper:
- our efficiency path is 0.45 / 0.70 / 0.84 at the same quarters;
- this explains part of the early-horizon GDP gap (Q8 +0.25 against +0.41);
- by Q39 both paths are at 1.0.

**Investment on home-only shocks (R430 accepted these as composition). The cause is now measured:**
- **R0 total business investment 0.953 at Q199.** This is farm investment (`AU_IB_AG`, 3.0 % of the total), which is EXOGENOUS (M2(a),
  §1.-1147, disclosed) and does not move, while farm output rises +1.0. Non-mining investment is 0.977 and mining 1.000.
  Check: 0.207·1.000 + 0.763·0.977 + 0.030·0 = 0.953.
- **MCE non-mining investment 0.936, capital 0.935.** This is the user-cost channel:
  - the relative price of capital `AU_RP_K` rises +0.104 % (the depreciation makes investment goods dearer);
  - `AU_RKB_GAP` rises +0.0031;
  - `AU_IB_NM_HAT` = σ·RKB = −0.217·0.0031 = −0.0007;
  - so the target is +0.93 % instead of +1.00.
  This was the guess in §1.-1161, now confirmed for this component.
- **Side finding: R0 mining investment does not respond to a permanent shift in the equilibrium exchange rate [stated].**
  - Home-only productivity: the target `AU_IB_M_O` is +1.59 %, yet R0 mining investment stays at +1.00 at Q199. MCE reaches +1.57.
  - World demand: the target is −0.59, and R0 mining investment is −0.0001.
  - Cause: R369's own-target slot of the mining PAC expectation reads (S_GAP + S_BAR) with h = −ecm (−0.1269). That cancels the EC on the
    S_BAR part, and no S_BAR state restores it.
  - This is the failure the BGP1 comment in `auspac/blocks/mining.m` warns about: "zero the long-run effect of every target driver the
    companion does not carry".
  - ~~A commodity-price level shift is partly restored by the PCOM_BAR state (0.0992 of 0.1262).~~ [superseded 2026-11-10: FULLY restored.
    The target loads PCOM_BAR at θ·(1 − θ_rc) = 0.9949·0.786, so the slot cancels 0.1269·0.9949·0.786 = 0.0992, exactly h_PCOM_BAR. Only
    AU_S_BAR's FEER part, −100·θ_feer·AU_FEER_L, is uncarried. See "Mining follow-up" at the end.]
  - R0 and MCE therefore disagree on mining investment after any permanent FEER move: world demand and home-only supply. ~~, the commodity
    equilibrium~~ [superseded 2026-11-10: the commodity equilibrium moves S_BAR through θ_rc, which the companion carries].
  - R369 is the principal's ruling, so changing it needs one.

## 3. World demand barely moves GDP (+0.02–0.07 against the class band +0.105..+0.21)

**Endogenous exchange rate** (`wdr_1pct_permanent`, R0): GDP peaks at +0.055 at Q4 and is ~0 from Q12.
- The FEER appreciates the real rate 0.59 % over about 5 years (ρ 0.9 at Q4: −0.24, Q12: −0.44).
- So non-resource exports fall back from +0.75 at Q4 to +0.52 in the long run: 1 − γ·0.59, with γ 0.81.
- Imports rise +0.37 on the cheaper relative import price.
- The long-run GDP effect is ≈ 0 by the FEER's construction: the equilibrium rate moves to hold the external balance.

**Nominal rate pinned** (`wdr_1pct_16q_ruleoff_neer`, the ECB-MC convention):
- non-resource exports reach their full +1.0;
- GDP is +0.07 to +0.10 over Q4–Q16, at the band's lower edge.

**Why even the pinned effect is small [stated]:**
1. Non-resource exports are only 11.0 % of GDP, so +1 % is +0.11 pp of GDP ex ante.
2. About half leaks into imports: +0.28 % = 0.06 pp of GDP. Of the import-target change, about 0.11 comes from absorption (w_iad_xnr
   0.082), 0.05 from the cycle term, and about 0.13 from a real appreciation of 0.17 %, because domestic prices rise with E held.

**The comparator's other world-demand arm.** The `_fxfix` FR-BDF-convention arm does not hold the nominal rate: it moves −0.15 to −0.20
through S_BAR. The overlay already reads the `_neer`/`_neerw` clones (twin_arm_map.csv), so the published comparison is unaffected.

## 4. Imports twice FR-BDF on productivity (Q39: +0.48 against +0.22)

**What drives our imports [stated].** The import target moves +0.0047, which is:
- import-weighted absorption +0.0068;
- the relative import price −0.79 × 0.0020 = −0.0016;
- the cycle term −0.0004.

So imports follow absorption almost one for one. The price brake is small because the real depreciation is small: with the nominal rate
pinned, the real rate equals −`AU_PQ_NM_CYC`, which is 0.27 % at Q39 against FR-BDF's 0.49.

**With FR-BDF's depreciation [inferred].** The model's own elasticity would give 0.48 − 0.79 × 0.29 ≈ +0.25 at the target, against
FR-BDF's +0.22. The import gap is therefore almost entirely the smaller fall in domestic prices.

**Why our prices fall less [stated for AUSPAC; FR-BDF from its panel]:**
- Nominal wages take 85 % of the productivity gain by Q20 and hold it: +0.85 at Q20, +0.84 at Q39.
- So the VA price target (trend ULC) falls only 0.16 %.
- The VA price itself falls 0.32 at Q8 and recovers to 0.27 at Q39 (EC 0.05, R425).
- FR-BDF's wage growth turns negative after Q12 and its deflator keeps falling (−0.03 to −0.04 pp a year through Q40): its wages and
  prices drift down together under persistent slack.
- This is a property of the wage–price block (WP3, R421–R425), not of the import equation.

## Follow-up: NFA variants tested at Tier D (R0, T = 200; `tools/nfa/`, `evidence/nfa/SUMMARY_R0_LR.txt`)

**First design was VOID (`nfa_patch.py`, `usd`/`net`).** It edited the anchor alone. But the stock `AU_NFA_GDP` accumulates
`AU_INC_OUT_GAP` and `AU_TB_GAP`, which the anchor mirrors, so a permanent NFA gap opened. That gap fed `AU_S_GAP` through `au_s_nfa`:
- the real rate went to 0.75 instead of 0.59;
- the home-only real wage went to 0.87–0.90, failing its wall.

**Second design (`nfa_patch2.py`) edits the flow and the anchor identically.** Each variant is an assumption about who spends a change in
the A$ value of commodity exports. All variants measure the S_BAR / PCOM_AUD_BAR terms against their Q40+ no-shock values, so deviations
are exact.

**Long-run NFA, % of GDP at Q200, R0:**

| arm | record | usd2 / paid_fx | rcpt_fx | rcpt_all | **paid_all** |
|---|---|---|---|---|---|
| home-only supply (`eps_eff_bar`, `eps_pop_bar_B`) | −2.60 | −0.01 | +1.44 | +1.44 | **−0.01** |
| global twin (`eps_eff_wdr`) | −0.01 | −0.01 | −0.01 | −0.01 | **−0.01** |
| world demand (`eps_wdr_perm`) | +2.59 | −0.00 | −1.45 | −1.45 | **−0.00** |
| commodity trend +10 % (`eps_tot_perm`) | **−33.1** | −42.1 | −47.1 | +18.5 | **−0.04** |

**What each column assumes:**
- **record:** residents spend ALL the extra receipts, the foreign owners' share included, and the foreign owners are paid on top. This
  is why a 10 % commodity rise loses a third of GDP in NFA.
- **rcpt:** residents save their whole share.
- **paid:** the foreign owners are paid out of the receipts and residents spend their own share, so the current account is unchanged.
  - `paid_fx` / `usd2` apply this to the real-rate part only.
  - `paid_all` applies it to the whole A$ equilibrium commodity price.

**Every other variable is unchanged in every mirrored variant.** GDP, consumption, investment, trade, the real exchange rate and the real
wage all move by at most 0.002, the same in every variant. Consumption does not read NFA or GNI.

**Other checks:**
- Short-run panel: 0 sign changes, 2 moves (the commodity shock's policy rate, +0.002 pp).
- LR: 71 PASS, 1 FAIL, which is the accepted home-only investment row (R430).

**Not seen by Tier D (deviations only):** the landing form's effect on the NO-SHOCK path.
- On the record the projection holds `AU_PCOM_AUD_BAR` 0.38 log points above `au_pcom_aud_norm`.
- So the anchor drifts down by φ_fo·w_qn_m·100·0.383 ≈ 3.2 pp of quarterly GDP a quarter: NFA_BAR goes from +112 at launch to −166 at
  Q199 (no-shock dump).
- A `paid_all` landing form (receipts at φ_fo·w_qn_m on the same normalised price) cancels that leg exactly, flow and anchor alike. The
  baseline NFA would then decay from its launch level instead of falling [inferred, arithmetic].
- This is a forecast-path change and needs its own read at the screen.

## Mining follow-up (2026-11-10): Tier D of the own-target slot

**Variant `feer_out`** (`tools/mining/feer_slot_patch.py`). The slot reads AU_S_BAR net of its FEER part, `+au_theta_feer*AU_FEER_L(-1)`
inside the bracket. That is the companion's own A$ conversion, so FEER_L reaches mining through the EC in full, as AU_ELS_L and AU_XUSD_W
already do. FEER_L is exactly 0 on the data-launched no-shock path (NFL1 dump), so the baseline is unchanged [stated].

**Tier D** (`evidence/mining/tierD_feer_out.out`, `lr_report_feer_out.txt`; R0 + MCE panel, R0 LR on five arms):
- MCE: 0 changes, as predicted (MCE does not use the slot). HY keeps belief expectations and was not run.
- R0 panel: 5 sign, 11 move, all on `eps_wdr` and the home-only arms' exports. `eps_wdr` business investment +0.046 → −0.091; MCE is −0.069,
  so R0 now has MCE's sign.
- R0 long-run, home-only productivity (`eps_eff_bar`): mining investment +1.00 → +1.59 (MCE +1.57); business investment 0.953 → 1.034;
  GDP 0.954 → 0.999; exports 0.78 → 0.96.
- R0 long-run, world demand (`eps_wdr_perm`): GDP +0.023 → −0.021; exports +0.21 → +0.04; business investment +0.036 → −0.045.
- Commodity (`eps_tot_perm`): unchanged within 0.01.

**NEW: R0 settles in a small permanent labour and inflation gap on the home-only arms.** Three LR rows fail: real_wage 0.907, AU_RW_L −0.093
and AU_KB_NM 0.920 (record 0.964 / −0.036 / 0.966). Dumps are in the scratchpad (`mine_rec`, `mine_var`), arm `prod_perm_endo`, R0.
- U gap at Q80 / Q140 / Q199: −0.0177 / −0.0172 / −0.0172 pp, flat. The record's −0.0070 / −0.0043 / −0.0034 is closing slowly.
- Inflation +0.0013 %/q and policy rate +0.0072 at Q199; every price level drifts (AU_PQ_NM +0.26 % at Q199 and rising).
- Mining jobs are not the main driver. AU_N_M rises +0.073 % (NLEAF_M reads log Q_M − ELS_L), but that is 0.0011 % of total employment,
  and AU_NSTAR_MKT_L already nets it out.
- **The driver is market hours.** AU_L_HAT is +0.0006, set by `n_rw·RW_L(-1)` with RW_L at −0.0009, the real product wage below productivity.
- The wage equation has no real-wage EC (au_ecm_pac_w = 0, R423) and is anchored to the target at 0.72. So a permanent inflation gap is
  matched only by the PV_U term, which needs a permanent U gap: a loop between the U gap, inflation, RW_L and hours.
- MCE carries the same mining expansion (N_M +0.078 %) with a U gap of −0.0056 that is closing and a real wage of 0.961 (PASS).
- This is §1.-516's class: a permanent composition shift leaves permanent gaps in R0 and HY. The mining fix gives that loop a new permanent
  seed [inferred: the seed is identified, the loop's gain is not measured].

## Row MF landing read (2026-11-10): light battery MFL1, joint 8c2aa1b5d1dc

The chain is `tools/mf_land/mf_land.sh`; its log is `evidence/mf_land/chain.log` and the full LR is `evidence/mf_land/lr_neutrality_full_MFL1.txt`.
- **Light verdict: CONVERGES in R0, MCE and HY** (L1 pilot PASS; L3 Check RC PASS; L4 PF/HY no-shock references converged, D1 PASS).
  The new slot text is in the joint, hyb and mce `.mod` (one count each).
- **Baseline unchanged.** All 791 parameters are identical to the NFL1 dump. The no-shock path differs by at most 1e-8 relative (solver
  tolerance), and AU_FEER_L is 0 on it [stated, `mine_rec` vs `mf_dump` s0].
- **Class table vs NFL1 (DIFF3):** 9 sign and 10 move. Every one is on `eps_wdr` or on the home-only arms' exports, R0 and HY only.
  - `eps_wdr`, R0: GDP +0.023 → −0.021, business investment +0.046 → −0.091, U +0.023 pp.
  - Home-only exports, R0/HY: +0.78 → +0.94–0.99.
- **Long run, Q199, home-only productivity (`prod_perm_endo`):** mining output R0 / MCE / HY +1.282 / +1.277 / +1.274, mining investment
  +1.587 / +1.574 / +1.571. The three regimes now agree; NFL1's R0 mining output was +0.991.
- **Long run, world demand +1 %:** mining output −0.29 / −0.28 / −0.28. GDP −0.020 / +0.009 / −0.010. U gap +0.022 / +0.011 / +0.016 pp.
- **Full LR probe: 18 → 40 FAIL rows** (still 0 ABSENT). MCE's rows are identical to NFL1's.
  - New in R0 and HY: real_wage / AU_RW_L on the five home-only arms, a −0.07 to −0.10 gap; record −0.035 to −0.05 PASS.
  - AU_KB_NM in R0 and HY: 0.92 (record 0.96).
  - The AU_IB rows R0/HY (R430) now PASS.
  - HY carries the same R0 wage–price–hours gap at about 0.75 × R0's size, because HY keeps backward wage/price expectations.
- **Check SEC: FAIL, 1 finding.** S3: mining output +1.2823 at Q200 for a +1 % productivity shock, against the wall 0.85..1.15. At NFL1 it read
  +0.9907. `sector_layer_probe.m` runs R0 only, and its productivity shock is home-only, so under R429 it moves the real rate: S_BAR
  +0.59, and the A$ commodity price rises with it. MCE already gave mining +1.28 at NFL1, because MF does not touch MCE. **S3 passed at
  NFL1 only because R0 mining was blind to S_BAR**, which is the defect MF repairs. The wall's premise, that every sector scales by one on a
  productivity shock, is the premise R429(c) withdrew for the home-only LR arms. Re-specifying it is a change to a wall after a result,
  so it needs the principal's ruling and is not taken here.
- **Check SCN:** the same 10 S8 findings as at NFL1 (the PHASE_* reports' disclosure counts; regenerated at a phase close). All eight
  EXAMPLE_* specs: WALLS PASS.
