# The coupling-rescale decision · 2026-06-11

**What this is.** The deep audit (352b0d3) resolved the two-class units doctrine by moving ~20 percent-estimated shock stds /100 into fraction slots, and left one item as a user call: the *cross-class couplings* — places where a percent-class variable multiplies into a fraction-class equation (or vice versa) at coefficients estimated in one class and consumed in the other. Tier 2 made the call binding: at the honest eps_pcom (6.49, T2.4) the moments read yhat 2.7× / dln_ib 14× / pi_w 1.8× data. This memo records the forensic diagnosis, the implemented fix, and the two verdicts that were **not** bugs.

## 1. Diagnosis (probe-verified, not comment-archaeology)

A 10% commodity boom probed in raw model units showed the mining real block running at **percent scale internally** (`dln_ib_m` +1.59, `ln_ib_m_level` +5.5, driven by the pp-scale `pcom_gap` through the pp-estimated M9 ECM) while its consumers are fraction-class. Three structural facts:

1. **The paired carve-outs cancel the ×100 inside the demand gaps.** `yhat_dom` carries mining capex at ×100 via the `dln_ib` composite, and `yhat_nm`'s `−w_ib·w_ib_m·dln_ib_m` carve-out removes it at the same ×100; same for the `dln_k_nm` stock carve-out (P3.7 #4 algebra). Mining investment *demand* nets to zero in every gap regardless of scale — by architecture.
2. **Three one-sided legs leaked the ×100 raw:**
   - `ln_x_eq += w_x_res·ln_QN_m` — the percent-scale mining-capacity level entering the natural-log export target. **This was the dominant commodity-IRF coupling**: a +0.36% capacity rise pulled exports +2.4%/q ⇒ most of the +0.88% @Q16 GDP lobe.
   - `iad += omega_m_imp·w_ib_m·dln_ib_m` — capex import content at ×100 (imports +4.5%/q on impact ⇒ much of the −1.0% early GDP dip).
   - `ln_N_m ← n_q_m·dln_Q_m` (+ the ×100-marked wage-pressure legs) — mining employment/wage pressure at ×100 into `ln_n_level`/`pi_w`/`pi_w_m`.
3. **The block's own shock was de-facto dead**: the audit /100'd `eps_ib_m` to fraction (0.077) but the block stayed percent-internal — a 0.077pp innovation on a ±1.6-percent-scale variable. All mining-investment variance was commodity-driven by accident.

So the "validated" commodity IRF (−1.04% @Q3 / +0.88% @Q16 post-Tier-2) was substantially a units artifact: an honest-scale capacity cycle (the gap architecture deliberately HP-detrends the mega-boom *trend* out of the M9 ECM, leaving theta≈1 in gap space) amplified ×100 at the export boundary, and an artifactual import-surge dip. Two wrongs producing one plausible-looking picture.

## 2. The fix (implemented; branch `coupling-rescale`)

The mining real block is now **fraction-internal**: `/100` at its two percent inputs (`ib_m_hat` reads `cf_ibm_gap/100`, the ECM reads `dln_pcom/100`), `×100` at the capacity ratchet (`dln_y_star_m` — its dynamics preserved EXACTLY), `×100` in `ln_Q_m = ln_QN_m + 100·q_m_gap` (the gap had been entering the mining VA level at 1/100 weight), `/100` at the employment (`n_q_m·dln_Q_m/100`) and export (`w_x_res·ln_QN_m/100`, `eta_xm·dln_Q_m/100`) boundaries. The paired carve-outs, the NEMIN accelerator, the import-content leg, and `eps_ib_m` needed **no edit** — they become honest automatically (their coefficients were always fraction-class estimates). No belief state is touched — **no h_pac/pv regen**.

## 3. Outcomes (all gates PASS: VAR+NONMON / O2 / REGIME=2)

| object | before (T2) | after | comment |
|---|---|---|---|
| monetary yhat | −0.0810% @Q4 | −0.0810% @Q4 | unchanged (mining ≈ rate-insensitive) |
| 10% boom yhat | −1.04% @Q3 / +0.88% @Q16 | ~flat early (+0.16 @Q4, −0.05 @Q8) / **+0.27% @Q21** | the artifactual import-dip is gone; the lobe is the honest capacity→export cycle, slower and smaller |
| moments yhat | 2.69 | **1.41** | |
| moments dln_ib | 14.32 | **1.20** | the headline seam |
| moments pi_w | 1.81 | **0.62** | the ×100-marked pressure legs now honest |
| moments pi_au | 1.93 | 1.66 | NOT a seam — see verdict B |
| moments s_gap | 3.94 | 4.23 | NOT a seam — see verdict A |

## 4. The two NOT-a-bug verdicts (the rest of the original user call)

**A. FX couplings (`alpha_s_uip=0.15`, `alpha_s_pi=0.05`, `beta_s_tot=0.0012`) — KEEP.** These multiply percent-class nominal objects into the fraction `s_gap`, but they were **deliberately calibrated to the ratified UIP/monetary s_gap IRF** (the sgap-respec work): there is no hidden estimation-class error to unwind — rescaling the variable and ×100ing the coefficient is an exact no-op. The s_gap ~4× moment is a *variance property of the ratified FX spec* (percent-class nominal shocks at IRF-calibrated couplings), not a units bug. Changing it would mean re-litigating the ratified FX block.

**B. pi_au ~1.7 — a SPECIFICATION question, not a seam.** The nominal commodity chain (pcom→`pi_Q_m`(α=1.22 estimated)→piQ→CPI legs) is class-consistent throughout. The elevated pi_au reflects (i) the honest eps_pcom, and (ii) the CPI food/energy legs riding `piQ` — the aggregate VA deflator that *includes mining export prices* (the same issue audit fix #10 solved for sigma_nm with a domestic deflator). Whether household CPI should see export prices through piQ is a specification choice for a future item, flagged here, not silently rescaled.

## 5. What ratification means

Accepting this replaces the commodity-boom headline: **a 10% ToT boom now raises GDP ~+0.27% peaking ~5 years out, with no early contraction** — smaller and slower than the seam-era +0.88%, and arguably more credible (the old −1% impact *contraction* from a positive ToT shock was an import-leak artifact). The gap architecture's honest answer is that ToT *cycles* have modest real effects; the famous 2003–13 boom effects were trend/level phenomena (the HP-detrended capex run-up) which a stationary-gap model deliberately does not carry — consistent with the industry-split audit's original "honest commodity IRF ~+0.18% fading" finding before the seams re-inflated it. If a bigger commodity IRF is wanted, it must come from estimated structural channels at honest units (e.g. a capacity→export *volume ramp*, trend carve-ins), not from the ×100 accident.
