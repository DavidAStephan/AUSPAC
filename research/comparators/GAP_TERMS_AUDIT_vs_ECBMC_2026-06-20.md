# Gap-terms audit — AUSPAC vs ECB-MC

**Question:** are AUSPAC's pervasive `*_gap` terms in line with ECB-MC? (ECB-MC wasn't thought to carry explicit gap terms.)

Date: 2026-06-20 · Method: full enumeration of AUSPAC's gap/deviation variables (`dynare/au_pac.mod`) + ECB-MC's explicitly-computed `_G_` gaps (`.scratch_refs/ecb_mc_equations.txt`).

---

## Headline

**You're right that ECB-MC is a LEVELS model, not gap-pervasive — but it does carry a handful of explicit gaps, and AUSPAC matches ECB-MC on every one of them.** The reason AUSPAC *looks* gap-pervasive (~70 gap variables vs ECB-MC's ~23) is almost entirely **architectural**: AUSPAC is in stationary deviation form (SS=0), so it de-drifts ECB-MC's *levels* into gap companions. Subtract those and the genuine economic gaps line up. The only real extras are AU-structural (FX, commodity, leverage, DSR, taxes) that a euro-area non-commodity model doesn't need.

| | ECB-MC | AUSPAC |
|---|---|---|
| Explicit gap variables | **~23** (concentrated) | **~70** |
| — macro gaps (output/inflation/unemployment/wage) | ~8 | ~24 (Class A) |
| — consumption permanent-income share-gap PV apparatus | ~15 (self-contained) | the income/PV gaps (subset of A/B) |
| — everything else (housing, investment, trade, deflators) | **LEVELS** (gap only as the EC term *inside* the equation) | **de-drifted to SS=0 gaps** (~20, Class B) |
| — AU-structural gaps (FX, commodity, leverage, DSR, tax, premia) | none | **~22 (Class C)** |

---

## What ECB-MC explicitly computes as gaps (and where)

ECB-MC keeps everything in levels and error-corrects to cointegrating targets; the EC term is a **levels difference *inside* the equation** (`log(O*) − log(x)`), not a persisted gap variable. It computes a standalone `_G_` gap **only** where theory genuinely needs a stationary deviation:

| ECB-MC gap | definition | used by |
|---|---|---|
| `DE_G_YER` output gap | `100·(log YER − log T_YER)` (residual identity) | GDP-deflator Phillips (`+0.4286·G_YER`); hours; every PAC forcing VAR |
| `DE_G_A_YED` inflation gap | `A_YED − A_YED_TAR` | wage Phillips |
| `DE_G_R_LUN` unemployment gap | `R_LUN − T_R_LUN` (vs NAIRU) | wage-Phillips slack |
| `DE_G_C_CER` wage gap | `100·(log comp − log target)` | GDP-deflator Phillips; target employment |
| `DE_G_LNN` employment gap | `100·(log LNN − log T_LNN)` | hours equation |
| `DE_G_YER_E10Y` **expected** output gap | PV of the output gap | country premium + **all 6 retail-rate spreads** + term premium |
| `DE_G_VYER`, `DE_G_HH_S_DIR{L,T,P}` + `_VE` twins (~15) | PVs of the output gap & labour/transfer/property income-share deviations | consumption permanent-income build-up (a closed sub-system inside one block) |

So ~8 genuine macro gaps + a self-contained ~15-variable consumption-PV apparatus. **No** per-component `*_gap`, no residual demand gap, no sector-by-sector gap machinery.

---

## AUSPAC's ~70 gaps, classified against ECB-MC

### Class A — genuine macro gaps that MATCH an explicit ECB-MC gap (≈ in line)
| AUSPAC | ECB-MC counterpart | aligned? |
|---|---|---|
| `yhat_au = ln_Q − ln_QN` | `DE_G_YER = 100·(logYER−logT_YER)` | ✅ same construction (actual−potential, residual identity) |
| `pi_au_gap = pi_au − pibar_au` | `DE_G_A_YED = A_YED − tar` | ✅ (AUSPAC anchors on CPI, ECB on the GDP deflator) |
| `u_gap` + `u_star_gap` (trend-NAIRU) | `DE_G_R_LUN = R_LUN − T_R_LUN` | ✅ (AUSPAC splits cyclical + trend-NAIRU; ECB subtracts directly) |
| `rw_gap = pi_w − piQ − dln_prod` | `DE_G_C_CER` real-comp gap | ✅ both the wage-norm EC |
| `pv_yh`, `pv_u_gap`, income gaps `wt_H/tr_H/prop_H_real_gap` | `DE_G_VYER`, `DE_G_HH_S_DIR{L,T,P}` PV apparatus | ✅ same role (reduced-form vs ECB's full PV machinery) |
| sector-util gaps `q_m_gap`, `yhat_nmk_gap`, `yhat_dw_gap`, `yhat_ag_gap` | (none — ECB is single-sector) | AU 4-sector split; same *type* (actual−potential per sector) |

→ **The gaps ECB-MC has, AUSPAC has too, built the same way.** The sector-utilization gaps are the only A-class "extra," and they're the AU industry split, not a different methodology.

### Class B — NOT extra gaps: ECB-MC LEVELS de-drifted to SS=0 (the architectural difference)
`ph_gap` (house price), `x_gap`/`m_ne_gap`/`m_e_gap` (trade ECM gaps), `c_gap`/`ib_gap`/`ih_gap`/`n_gap` (de-drift accumulators), `wealth_gap`/`fwstock_gap`, the `*_cyc` companions (`ln_QN_cyc`, `pQ_level_nm_cyc`, …). ≈20 vars.

In ECB-MC these are **levels** (`DE_S_RPPD`, `DE_XTR`, `DE_HH_COR`, `DE_S_RPPD`…); the gap exists only transiently as the EC term `(target − actual)` inside the Δlog equation. AUSPAC persists that deviation as a standalone SS=0 gap. **Same economics, different representation** — exactly the documented levels-vs-gaps architecture (`research/AUDIT_LEVELS_VS_GAPS`, the ~62% levels / 38% gaps split). Under a full ll→dd conversion these collapse back into trending levels.

### Class C — genuine AU-specific gaps with no ECB-MC counterpart (≈22)
`s_gap` (real FX/RER — **ECB has no FX at all**, it's exogenous), `pcom_gap`/`cf_ibm_gap`/`cn_gap`/`tot_gap` (commodity / terms-of-trade / China — the resource economy), `hd_gap` (housing demand pressure), `lev_nfc_gap` (leverage), `DSR_gap` (debt-service ratio), `iv_gap`/`iv_stock` (inventories), the behavioural tax-rate gaps `tau_{GST,PAYG,CIT,prop}_gap` (ECB taxes are exogenous), `ustp_gap` (US term-premium spillover), `cp_gap` (sovereign premium), the external SFC gaps `tb_gap`/`ca_gap`/`gni_gap`/`inc_out_gap` (mostly report-only), `uc_trend` (the new house-price user-cost trend).

These are forced by AU's small-open-commodity-economy structure + AUSPAC's enrichments (financial accelerator, DSR, behavioural fiscal). A euro-area, non-commodity, currency-union model simply doesn't need most of them.

---

## The one genuine USAGE divergence

ECB-MC drives its **financial spreads and term premium off the EXPECTED OUTPUT GAP** (`DE_G_YER_E10Y` → country premium + all 6 retail-rate spreads). AUSPAC drives them off a **LEVERAGE gap** (`lev_nfc_gap` → corporate spreads) — a deliberate wp1044 §3.5.3 financial-accelerator substitution. So where ECB uses one gap as the risk proxy, AUSPAC uses a different one. (AUSPAC's term premium `tp` *does* load the output gap `yhat_au`, à la ECB.)

---

## Verdict

1. **ECB-MC does have explicit gaps** — but only ~8 macro gaps + a self-contained consumption-PV apparatus, exactly where Phillips/spreads/permanent-income theory needs a stationary deviation. It is **not** gap-pervasive; the rest of the model is levels-cointegration. Your intuition is essentially correct.
2. **AUSPAC matches ECB-MC on every gap ECB-MC has** (output, inflation, unemployment-vs-NAIRU, wage, the consumption income/PV gaps) — built the same way (`yhat_au = ln_Q − ln_QN` *is* `DE_G_YER`).
3. **The ~70-vs-~23 count overstates the divergence.** ~20 of AUSPAC's gaps are ECB-MC *levels* re-expressed as SS=0 deviations (the levels-vs-gaps architecture, not new economics); ~22 are genuine AU-structural gaps (FX, commodity, financial, fiscal) a euro-area model doesn't need.
4. **So: in economic CONTENT the gaps are broadly in line; in STYLE they differ** — AUSPAC is deviation-form (every level de-drifted to a gap), ECB-MC is levels-form (gaps only where theory demands). One real usage divergence: spreads load leverage (AUSPAC) vs the expected output gap (ECB-MC).

**Cross-references:** `research/audits_reviews/AUDIT_LEVELS_VS_GAPS_2026-06-15.md` (the 62%-levels/38%-gaps architecture), `research/comparators/ECBMC_APPENDIX_EF_vs_LIVE_MAIN_2026-06-20.md` (per-domain ECB-MC comparison), `research/comparators/ECBMC_AUSPAC_EQUATION_CROSSCHECK_2026-06-17.md`.
