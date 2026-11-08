<!-- model-sha1: fafc0883ef601f8fca2d50a073c5bbeec4bc4b99 | repo-head: 5b593f1 | flags:  | written: 2026-11-07 -->
# Scope: the market VA price as a markup over trend unit labour cost (EMMA / FR-BDF form), and whether the wage-side real-wage correction can go

Ruling R421 (register §1.-1151; the principal, 2026-11-07): "scope the proposal to move the market VA price to emma/fr-bdf form and explore whether we still need the wage side real-wage correction, maybe we can scope dropping it. productivity in the unit labour cost term should be trend". SCOPE ONLY: nothing is built. Background: `../wage_price_comparison_2026-11-07/COMPARISON.md`.

## 1. The current state [stated: the compiled joint, the block reports, the ISEL6 pilot's anchor tests]
- **Price host** (`AU_PQ_NM`, `consumption_joint.mod:2609`): PAC on the target `AU_PQ_O = log AU_PQ_NM − AU_PQ_NM_CYC/100 + res` (the price's own trend path at the inflation target) + the belief state `AU_PQ_HAT`. Unit labour cost enters only as a short-run term on `AU_PIW_GAP`. All three host coefficients are ported and all three DIFFER from AUSPAC's data:

  | | ported | native (ISEL6 pilot) | t vs ported |
  |---|---|---|---|
  | EC speed `au_ecm_pac_pq` | 0.2577 | 0.0154 (se 0.0048) | −50.7 |
  | own lag `au_pq_pac_L1` | 0.3037 | 0.5835 | +3.2 |
  | short-run ULC `au_pq_ulc_sr` | 0.3488 | 0.0113 (t 0.50 vs 0) | −14.9 |

- **Wage** (`:2780`): growth-homogeneous by construction (0.14 lag + 0.72 target + 0.14 lagged CPI = 1; 0.86 + 0.14 = 1 on trend productivity), plus the slack PV, the mining spillover and the real-wage correction −0.055·`AU_RW_L(−1)` − 0.03·Δ`AU_RW_L(−1)`, `AU_RW_L = log W − log P_Q,NM − AU_PROD_LAB − const`. **0.055 has never been estimated on AUSPAC data**: the wage block holds it as the closed `lambda_rw_lvl` (`wages_block_report.txt:25`).
- `AU_RW_L` has a second reader: the hours target's CES real-wage leg (`AU_L_HAT`, N1.14b). It stays as an identity whatever happens to the wage correction.

## 2. Why September's ULC target failed, and why that points at the wage correction [stated, §1.-418/-419]
Row 11.13 traced the monetary CPI that "does not turn" (peak −0.48 against the RBA band −0.10..−0.25, a comparator) to the price host error-correcting on a NOMINAL ULC LEVEL while the wage target read `log AU_PQ_NM(−1)`: "a nominal wage–price level loop". Row 11.14 cured it by moving the price target to the de-drifted path. The same real-wage relation (w − p − productivity) was being enforced TWICE, once from each side. FR-BDF keeps a ULC level target and has NO wage-level correction (its fn 38: tried, not significant); EMMA likewise. So under this proposal **dropping the wage correction is the enabler, not an option**: with one cointegrating relation enforced once (the price side), the nominal level is I(1) with drift at the inflation target (base drift, as in FR-BDF and EMMA), and the real wage is pinned by the markup.

## 3. The proposed specification
**Target (the labour FOC on AUSPAC's own CES, the supply block's `AU_QN_NM_L`):** with ρ = (σ−1)/σ, the market CES Q = Γ·E·[(1−α) + α·(K/(E·k0))^ρ]^(1/ρ) gives MPL_E = (1−α)Γ^ρ(Q/E)^(1/σ); the FOC W = MPL/μ with Q/E substituted from the technology gives
`AU_PQ_O = c0 + log AU_W(−1) − AU_PROD_LAB(−1) − 1/(σ−1)·log[(1−α) + α·exp(ρ·(log AU_KB_NM(−1) − AU_ELS_L(−1) − au_ces_kl0_nm))] + res_AU_PQ_O`
- σ 0.5366, α 0.35, kl0 −0.8506 READ from the supply block (one technology for potential and prices); the unit elasticity on trend ULC IMPOSED (theory); c0 (= log μ − log(1−α) − γ in theory) estimated, launch-normalised so the launch target equals the record's (no level jump: the M9b / M6(a) lesson).
- Trend productivity `AU_PROD_LAB` (R421), per worker to match `AU_W` (compensation per employee). On a balanced growth path K/E is constant, so the bracket is a constant and the target is a pure markup over trend ULC; off it, capital deepening lowers the price (σ < 1).
- Equivalent to EMMA's eq 6 (written in K/V) and FR-BDF's eq 38 (written in the trend MPK); K/E is chosen because it carries no cyclical output.

**Host:** the PAC form stays (VAR-based expectations in R0/HY, the m=1 recursion in MCE). EC speed, own lag and the short-run ULC term are RE-ESTIMATED on the new target (the coefficient policy); the output-gap term stays FR-BDF's calibrated 0.09/w_qn_nm unless the data reject it. `AU_PQ_HAT` (the belief state) is kept; whether it still earns its place is read, not assumed.

**PAC expectation:** target growth = wage growth − trend productivity growth (− the K/E term's change) = `AU_PIW_GAP` + the inflation target. The price companion already carries `AU_PIW_GAP` (h_pac_pq component 1), so the re-mint needs no new state: the companion's row for Δ`AU_PQ_O` becomes FR-BDF's auxiliary form (target growth on efficient wage growth and the anchor).

**Wage:** drop the level correction (`au_ecm_pac_w` → 0) and, by the same logic, its change term (`au_w_rw_gap`); keep everything else, which is growth-homogeneous already. Re-estimate the lag and indexation (natives 0.067 and 0.20 against the calibrated 0.14 / 0.14), as the coefficient policy asks.

## 4. Rows
| Row | What | Exit |
|---|---|---|
| WP0 | Symbolic check of the target derivation (sympy) on AUSPAC's CES; the K/E term's size and variation on history | the FOC holds to machine precision; the term's sd printed |
| WP1 | **Tier 0 on data** (MATLAB on the record dbase, no model change): (a) stationarity of p_Q,NM − target (ADF, Engle–Granger); (b) the host's EC speed, lag and short-run ULC by the block's own NLS on the new target; (c) **the wage question, by data: the wage equation estimated with the level correction FREE, given everything else, and its t** (FR-BDF's own test); (d) the same with the price-side ECM present | (a) cointegration not rejected, else STOP; (b) EC speed > 0 with |t| > 2, else STOP; (c) and (d) printed: they decide between "drop" and "keep" for the principal |
| WP2 | **Tier D on the joint** (`run_dev.sh`, DEV_PATCH + DEV_SET from WP1; R0 + MCE): V0 null; V1 new target + wage correction kept (expected to reproduce 11.13's loop: the NEGATIVE CONTROL); V2 new target + wage correction dropped (THE PROPOSAL); V3 wage correction dropped on the current target (NEGATIVE CONTROL: the real wage unanchored, the productivity LR row must fail). Read: monetary CPI y/y (does it turn; the RBA band is a comparator), the real product wage after eps_i (§1.-514's 20 quarters), unemployment on the cost-push shock (SP.DY4's wrong sign), the labour share on the LR productivity and population arms | V2 converges and passes the R0 LR mini; V1 and V3 show their predicted failures (else the instrument is blind). Limit disclosed: Tier D does not re-mint the PAC expectation, so `pe_pq_o` stays on the old companion there |
| WP3 | Build: `prices.mod` target + `prices.m` history (c0, the launch normalisation, NLS), the companion row and re-mint; `wages.mod`/`wages.m` the correction removed; the baseline's price-level rebase (`auspac_baseline.m`, RW1c on `res_AU_PQ_O`) re-pointed; the light battery (R418) | converges in R0, MCE, HY; IRFs read |
| WP4 (optional, not in R421) | Labour demand on marginal cost rather than the actual price (N1.14b): EMMA's labour demand reads the actual price too, so this is a separate question | — |

## 5. Rulings this needs, and the risks
- **Dropping the wage correction re-specifies a CLOSED item** (`lambda_rw_lvl = 0.055`, CLAUDE.md). Register line 3040's rule applies ("re-derived under the new specification with the old ruling cited, not re-litigated"): the ruling must cite it. WP1(c) gives the data for it.
- **Base drift.** With the price level no longer anchored to a trend path, a monetary shock leaves the price level permanently lower and CPI need not turn. That is FR-BDF's and EMMA's behaviour, and inflation still returns to target through the wage anchor and the policy rule; the 11.13 CPI magnitude (−0.48 against a −0.10..−0.25 band) is the number to watch, a comparator, not a wall.
- **The FX phase wall** (`fx_ok`, a gate wall): 11.13 tied CPI persistence to a late RER trough. The light battery does not run the PF gates, so WP3 should run `check_bk*`'s FX leg once (or the principal rules it is not needed).
- **W3e** stays the standing miss; 11.14 had cleared it once, so its reading may move.
