<!-- model-sha1: cae916264bbe1a00308588a9669b8ea6403afde9 | repo-head: 39a2efe | flags:  | written: 2026-12-01 -->
# Scope: six investigations from the cross-model comparison of 2026-12-01

Asked by the principal on 2026-12-01 ("can you scope investigations for the cross-model comparison issues you found"). The comparison is
AUSPAC's backward regime (R0), refreshed on joint 216f8258abee, against the published responses of ECB-BASE and FR-BDF (2019, 2026):
`research/comparators/comparator_overlays_2026-09-29/glance_irfs.json`, 259 lines. Three read-only agents wrote the scopes; nothing was run.
Every test below is Tier D (`auspac/BATTERY_TIERS.md`), read against a NULL patch, with `DEV_MCE=1 DEV_PATHS=<file>` so paths are read, not peaks.
Comparator bands are warnings. No estimated, significant coefficient is a candidate for change.

## Order of work

| # | Issue | First step | Minutes | Likely outcome |
|---|---|---|---|---|
| E | The user-cost gap does not close on the no-shock path | one R0 dump of the user-cost equation's terms | 2 | a real relative-price level; a missing reference on the companion |
| A | Exchange-rate pass-through | rescale the comparison (free), then one switch | 15 | mostly a scaling error in the comparison; a calibrated activity term |
| 1 | Consumption's slow tail | split the consumption target into its legs | 10 | three causes, one per shock |
| C | Dwellings rise after a cost push | one switch | 5 | the companion reads realised inflation |
| D | Business investment and the long rate | two switches | 8 | the calibrated capital-gap loading doubles the user-cost loading |
| B | Foreign demand | read the export split (free) | 15 | export structure; an incomplete comparison shock |

## 1. Consumption's slow tail

- **Pattern** [stated, the JSON and `evidence/F17a_paths.txt` of the ecbmc programme]. Half-life after the trough: +100 bp 23 quarters (ECB-BASE 8,
  FR-BDF 14 to 15); price markup none inside 39 quarters (ECB-BASE 9, FR-BDF 21); government spending none (trough at Q37). After its OWN shock
  consumption halves in about 7 quarters, so the host is not slow: the tail is in the target or its inputs.
- **By regime.** +100 bp: MCE is as slow (−0.109 at Q40; GDP equally slow; the policy rate has a second hump at Q32 to Q40). Markup: R0 only
  (MCE −0.016 at Q32). Government spending: R0 −0.66 at Q40, MCE −0.31.
- **Slow states in the target** (CJ:2521): the three household stocks (roots 0.985 to 0.987, propensity 0.0095 each), the net foreign debt leg
  (root 0.988), permanent income `AU_YHP` (0.95, calibrated).
- **Closed:** `b3_c` 0.08 (R380), the propensities (R458, R460), R457, R469. **Open in the register:** the cause of the consumption host's slower
  W3e tail (§1.-1202 item iv). **Measured before:** net foreign wealth off does not remove it (XT7); row HH3 deepened the government response.
- **Tests.** Stage 0: an accounting split of the target at Q20 and Q40 for eps_i, eps_g, eps_pQ_nm (tool
  `research/model_build/programmes/close_out_2026-11-13/tools/a3/hh_target_decomp.py`; its propensities are stale, set 0.0095). Stage 1:
  stocks off `DEV_SET="au_hh_gn=0,au_hh_gi=0,au_hh_gh=0"` (NOT `au_hh3_on=0`, which restores the old wealth leg); `au_cei_on=0` for the markup [superseded] (trial settings for the tests, not the model's values)
  tail; `au_yp_rho=0.5`; `au_nfw_on=0`; the rate legs off. [superseded] (trial settings for the tests, not the model's values)
- **Decision.** Income or GDP persistence: not a consumption item, hand to the GDP and policy-rule tail. Stocks at the ruled values: a property of
  R458, disclose. A defect only if a leg is double-counted, a reference does not net, or the R0 expectation mis-forecasts a leg (likeliest in the markup case).

## A. Exchange-rate pass-through

- **The comparison was not like for like** [stated, the JSON]. FR-BDF 2026 Fig 4.3.1 is a 10 % euro appreciation, +5.67 % on France's NEER; the
  AUSPAC arm imposes 10.0 %. Per 1 % of NEER: CPI peak 1.54× FR-BDF (not 2.7×), wages 2.4× (not 4.2×), impact 0.8×, cumulated over ten years 0.73×.
  The excess is a faster second round over Q4 to Q12, then an overshoot.
- **To check:** the class band edge −0.386 (`auspac/parity/class_bands.txt`) looks like the same unscaled figure.
- **Chain.** Import prices: short run 0.638 (t 15.5), error correction 0.157 (t 3.66), both estimated, not candidates. Of −1.05 at Q8 by hand: import
  content −0.35, direct real-rate leg −0.1 at most, activity and wages about −0.6.
- **Tests.** `au_pq_ygap_sr=0` (CALIBRATED to FR-BDF; the Australian estimate is wrong-signed, disclosure 3): read eps_s CPI at Q4 to Q8 and the MCE
  policy rate (the standing D2′ cell). `au_w_kappa=458` (the wage slope). `au_pmne_ecm=0.0182` as a read only. [superseded] (trial settings for the tests, not the model's values)
- **Decision.** If scaling leaves 1.5× or less and no single calibrated leg carries half of it, disclose and stop. No exchange-rate law change.

## B. Foreign demand

- **Verified:** exports +0.17 to +0.34 against +0.83 to +0.97, GDP +0.04 to +0.06 against +0.14 to +0.26; every arm holds the nominal rate.
- **Why** [stated chain, inferred arithmetic]: the shock moves non-resource exports only (about 38 % of exports, 11 % of GDP, half leaking to imports);
  resource exports are capacity-set; commodity prices read the US and China gaps, which the arm does not move.
- **Ruled:** R428 (the principal: world demand is a pure demand shock), disclosure 12, R491.
- **Steps.** Read the export split in `glance_r0/auspac_ddform_glance_r0.csv`. Build a composite comparator arm (world demand plus the US and China
  gaps) in the comparator probe: about an hour, no model change. `au_x_do=1` and `au_theta_feer=0` as reads only. [superseded] (trial settings for the tests, not the model's values)
- **Decision.** Disclose and add the composite arm. Do not load world demand on resource volumes without data.

## C. Dwelling investment after a cost push

- **Verified:** +0.17 % at Q5 against FR-BDF −0.76 %; +0.08 % after oil; with the rule on the class table still has an R0 lead of +0.108 % at Q3.
  Productivity is 3.5× FR-BDF at the same quarter (not 2.5×).
- **Mechanism** [stated equations, inferred size]: the companion `AU_IH_HAT` (CJ:2887) loads REALISED inflation `AU_PI_GAP(-1)` at +0.0156, while the
  house-price laws read the belief expectation. Not row DW2's defect (that was MCE). The early R0 rise was never read at §1.-1188.
- **Tests.** `DEV_SET="au_ih_hat_pi=0,h_pac_ih_component2_var_AU_PI_GAP_lag_1=0"` on eps_pQ_nm: the Q3 lead should go. `au_ih_ceg=0`: no change [superseded] (trial settings for the tests, not the model's values)
  expected. `au_ihk_on=0` on eps_eff_bar: dwellings near +1 %. [superseded] (trial settings for the tests, not the model's values)
- **Decision.** If the first holds, the candidate row is the companion reading expected inflation, as row DW1 did for house prices. Kill if the
  +100 bp dwelling cell moves beyond rounding or W3e fails. The productivity response is row IHK's stock-flow term (R445): disclose.

## D. Business investment and the long rate

- **Verified:** −1.22 % and −2.07 % against FR-BDF −0.47 % and −0.86 %, and later.
- **Why** [stated]: the target loads the user cost twice, through the companion (the CES elasticity 0.5366) and through row IQ's capital-gap term
  (`au_binv_k` 0.75): −0.2169 − 0.2503 = −0.467, 2.15× the CES leg. FR-BDF's elasticity is 0.53.
- **Ruled:** `au_binv_k` 0.75 is CALIBRATED (data point 0.36, s.e. 0.46; R448, R452 to R454). R363 and R338 (no long-rate leg in the exchange rate
  or mortgages) stand: Australian institutions.
- **Tests.** `au_inv_k_on=0` (expect about −0.8 % on eps_tp), `au_binv_k=0.36` (about −1.2 %), `au_rkb_wcash=0.5`. [superseded] (trial settings for the tests, not the model's values)
- **Decision.** The principal's choice between two unidentified values. Kill if W3e or row IQ's long-run capital rows move.

## E. The user-cost gap on the no-shock path

- **Found today** (`research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence/ME_host_terms_read.txt`): `AU_RKB_GAP` +0.0861 at Q400,
  holding the investment companion at −1.87 % and business investment 0.81 % over its target.
- **Likely cause** [inferred]: the relative price of capital goods, 32 % import price, rising as the launch exchange rate returns to its equilibrium.
  The register has no entry on it.
- **Test.** One R0 dump at T = 400 (`close_out_2026-11-13/tools/a3/rest_dump_probe.m`, then `eq_terms.py`) of every term of the user-cost equation.
- **Decision.** If it is the relative price, the level is real. The defect is that the companion's expectation assumes the gap returns to zero. The
  candidate is a reference on the companion's user-cost read (the `X_AU_QREF` form). Kill if any class cell or long-run arm moves.
