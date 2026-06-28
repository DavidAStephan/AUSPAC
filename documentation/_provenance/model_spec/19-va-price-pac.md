# Non-mining value-added price (the GDP-deflator PAC core)

*Provenance spec for the ground-up paper rewrite. Every number is transcribed from `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt` with a `file:line` citation. Live file read 2026-06-28. This is the 5th named PAC block (alongside consumption `pac_c`, employment `pac_n_nm`, business investment `pac_ib_nm`, and the mining-investment `pac_ib_m` clone).*

## Purpose and role

`pQ_level_nm` is the **GDP-deflator keystone**: the non-mining-market value-added price level. It is the nominal anchor that every other deflator error-corrects toward. The consumption deflator (P-A, `p_C_star_level = (1-omega_pc)·pQ_level_nm + omega_pc·p_M_ne_level`, `au_pac.mod:1967`), business-investment (`p_IB_star_level`, `au_pac.mod:1974`), and housing-investment (`p_IH_star_level`, `au_pac.mod:1981`) cointegrating targets are all built on `pQ_level_nm`; core CPI `pi_c` reads its first difference directly (`au_pac.mod:2795`). So this block is the channel through which expectations (the belief VAR target `piQ_hat`), factor costs (ULC and user cost of capital, the CES factor-price frontier), and the real exchange rate propagate into economy-wide price setting.

The block is a **PAC clone** of the retired single-sector aggregate VA-price PAC: at the P3.6 industry split the economy-wide VA-price PAC was replaced by a non-mining-market clone (this block) plus a thin no-PAC mining export-price leg, recomposed into the aggregate `pQ_level`. Three structural augmentations distinguish it from a plain PAC: (i) the FR-BDF CES **factor-price frontier** cost-push terms (ULC + user cost); (ii) the FR-BDF **P-F real-RER backward error-correction** leg (`theta_rer`); (iii) a de-drifted companion `pQ_level_nm_cyc` that keeps every self-referencing term stationary while the keystone itself trends at `pi_ss_au`.

## Variables (name | meaning | units class)

| Name | Meaning | Units class |
|------|---------|-------------|
| `pQ_level_nm` | Non-mining-market VA-price LEVEL (the keystone); **trends at pi_ss_au** | LT_P deflator (percent-x1, accumulated %/q) |
| `pQ_level_nm_cyc` | De-drifted (SS=0) companion of `pQ_level_nm`; read by every self-EC / momentum / RER term to stay stationary | percent-x1 (de-drifted) |
| `pQ_level` | Composite/aggregate VA-price level = Divisia-recomposed sector slices (the GDP deflator level) | LT_P |
| `piQ` | Aggregate VA-price (GDP-deflator) inflation, %/q; current-nominal-share-weighted (Divisia) | percent-x1 |
| `piQ_dom` | Domestic (ex-mining) VA-price inflation; feeds food/trimmed-mean/`pi_c` | percent-x1 |
| `piQ_hat` | Cointegrating belief TARGET (the factor-price-frontier proxy / E-SAT aux state) | percent-x1 (target) |
| `pac_expectation_pac_pQ_nm` | Closed-form discounted-sum projection of future `piQ_hat` (the PAC belief term) | percent-x1 |
| `dln_ulc` | Unit-labour-cost inflation = `pi_w − dln_prod` (`au_pac.mod:2429`) | percent-x1 |
| `dln_uc_k` | User-cost-of-capital inflation = `uc_k − uc_k(-1)` (`au_pac.mod:2564`) | percent-x1 |
| `pcm_aud_level` | Commodity price LEVEL in AUD (`= pcm_f_level + e_level`); the RER anchor the keystone EC's toward | LT_RW |
| `pibar_au` | Endogenous inflation anchor (the SS-neutral baseline subtracted in the ULC cost-push leg) | percent-x1 |
| `pi_ss_au` | Steady-state quarterly inflation = 0.625 %/q (the deterministic drift) | constant |

Sign convention: `pcm_aud_level`/`e_level` UP = AUD depreciation.

## Equations (live transcription → LaTeX → plain-English)

### 1. The VA-price keystone `pQ_level_nm` (`au_pac.mod:1886`)

```
pQ_level_nm = pQ_level_nm(-1) + b0_pQ*(piQ_hat(-1)-pQ_level_nm_cyc(-1))
            + b1_pQ*(pQ_level_nm_cyc(-1)-pQ_level_nm_cyc(-2)) + pac_expectation_pac_pQ_nm
            + yhat_nm*b2_pQ + gamma_ulc_nm*(dln_ulc-pibar_au) + gamma_uck_nm*dln_uc_k
            + theta_rer*(pcm_aud_level(-1)-pQ_level_nm_cyc(-1)) + eps_pQ_nm + pi_ss_au;
```

$$\Delta pQ^{lvl}_{nm,t} = b^{pQ}_0\big(\widehat{\pi Q}_{t-1}-pQ^{cyc}_{nm,t-1}\big) + b^{pQ}_1\,\Delta pQ^{cyc}_{nm,t-1} + \mathrm{pac\_exp}_{t} + b^{pQ}_2\,\hat y_{nm,t} + \gamma_{ULC}\big(\Delta\ln ULC_t-\bar\pi^{au}_t\big) + \gamma_{UCK}\,\Delta\ln UC^K_t + \theta_{rer}\big(pcm^{aud}_{t-1}-pQ^{cyc}_{nm,t-1}\big) + \varepsilon^{pQ}_{nm,t} + \pi^{ss}_{au}$$

Plain English: VA-price inflation = an ECM that pulls the price level toward the belief target `piQ_hat` (speed `b0_pQ`) + intrinsic persistence (`b1_pQ` on lagged de-drifted inflation) + the discounted-sum belief projection of future targets + a (wrong-signed, insignificant) contemporaneous output-gap term + the **CES factor-price frontier** cost-push (ULC entered in gap form so SS-neutral, plus user-cost of capital) + the **backward P-F real-RER closure** (slow pull toward the FX-bearing commodity-import level) + a cost-push shock + the deterministic drift `pi_ss_au`. Every self-referencing term reads the de-drifted companion `pQ_level_nm_cyc` so the dynamics are stationary while the level trends.

### 2. De-drifted companion `pQ_level_nm_cyc` (`au_pac.mod:1889`)

```
pQ_level_nm_cyc = pQ_level_nm_cyc(-1) + (pQ_level_nm - pQ_level_nm(-1) - pi_ss_au);
```
Strips the `pi_ss_au` drift each period → SS=0; equals the production-mode `pQ_level_nm` so detrended dynamics are bit-identical. Self-EC, momentum, and the RER leg all read this, not the trending level.

### 3. Short-run PAC belief term `pac_expectation_pac_pQ_nm`

Forward MCE-PAC recursion (`au_pac.mod:1876`):
```
pac_expectation_pac_pQ_nm = (1 - b0_pQ)*beta_pac*pac_expectation_pac_pQ_nm(+1) + b0_pQ*(piQ_hat - piQ_hat(-1));
```
Backward belief-VAR projection (`au_pac.mod:1878`) — the frozen `h_pac_pQ_nm_*` discounted-sum h-vector loading lagged gaps + the target lag. Live h-vector coefficients (`results_va_price.txt` heritage; values `au_pac.mod:992-1011`):

| h-vector loading | Value | au_pac.mod |
|---|---|---|
| `h_pac_pQ_nm_constant` | −0.0000308489 | :992 |
| `..._var_piQ_hat_lag_1` (target lag) | 0.0333198756 | :997 |
| `..._var_pi_w_gap_lag_1` (wage gap) | 0.0535005700 | :1002 |
| `..._var_pi_au_gap_lag_1` | 0.0198569046 | :999 |
| `..._var_tau_GST_gap_lag_1` | 0.0144950238 | :1005 |
| `..._var_yhat_nm_lag_1` | 0.0094153115 | :1007 |
| `..._var_i_gap_lag_1` | −0.0066113000 | :994 |
| `..._var_u_gap_lag_1` | −0.0043786517 | :1006 |
| `..._var_yhat_us_lag_1` | 0.0028104966 | :1011 |
| `..._var_dln_pcom_lag_1` | 0.0005309668 | :993 |

(remaining legs `piQ_lag`, `pi_m`, `pibar_au`, `q_m_gap`, `yhat_nmk_gap`, `yhat_dw_gap` are O(1e-4) or smaller; `i_gap_lag_lag_1`, `ibar`, `pi_us_gap`, `pibar_us` are exactly 0, `au_pac.mod:995-1004`).

### 4. Cointegrating TARGET `piQ_hat` — the factor-price frontier / E-SAT aux (`au_pac.mod:1786`)

```
piQ_hat = rho_pQ_aux*piQ_hat(-1) + yhat_nm(-1)*a_pQ_y + i_gap(-1)*a_pQ_i + pi_au_gap(-1)*a_pQ_pi
        + u_gap(-1)*a_pQ_u + pi_w_gap(-1)*a_pQ_w + tau_GST_gap(-1)*a_pQ_GST + eps_var_pQ;
```
$$\widehat{\pi Q}_t = \rho_{pQ,aux}\widehat{\pi Q}_{t-1} + a_{pQ,y}\hat y_{nm,t-1} + a_{pQ,i}\tilde i_{t-1} + a_{pQ,\pi}\tilde\pi^{au}_{t-1} + a_{pQ,u}\tilde u_{t-1} + a_{pQ,w}\tilde\pi^w_{t-1} + a_{pQ,GST}\tilde\tau^{GST}_{t-1} + \varepsilon^{aux,pQ}_t$$
The pure-VAR E-SAT proxy for the CES dual cost function (FR-BDF eq 38). After the P3.7 audit it loads the **non-mining** gap `yhat_nm` (not aggregate `yhat_au`) so it matches the frozen clone h-vectors. The analytical CES frontier `πQ* ≈ ρ·πQ*(-1) + γ_ULC·Δln ULC + γ_UCK·Δln UC^K + (1−ρ−γ_ULC)·πbar` is not coded separately; the structural cost-push appears directly in `pQ_level_nm` (terms `gamma_ulc_nm`, `gamma_uck_nm`).

### 5. Composite VA price `pQ_level` (the aggregate GDP deflator) (`au_pac.mod:1780`)

```
pQ_level = w_pq_nm*pQ_level_nm + w_pq_m*(p_Qm_level + (pQ_level_nm - pQ_level_nm_cyc))
         + w_pq_nmk*p_Qg_level + w_pq_dw*(p_Qdw_level + (pQ_level_nm - pQ_level_nm_cyc));
```
Fixed-weight (I-O VA-bridge) blend of the non-mining keystone, the mining export-price leg `p_Qm_level`, the non-market-public `p_Qg_level`, and the dwellings `p_Qdw_level`. The driftless mining/dwelling slices are lifted by `(pQ_level_nm − pQ_level_nm_cyc)` (the trend) so the composite trends coherently. Reported aggregate inflation `piQ` (`au_pac.mod:2006`) is a **Divisia** index: the fixed-weight first difference plus a 2nd-order current-nominal-share reweighting correction (identically 0 at order=1 → production bit-identical, live at order≥2).

## Parameters (name | value | role | status | source)

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `b0_pQ` | 0.2580 | ECM speed on `piQ_hat − pQ` | **estimated** t=4.55, N=108 | `au_pac.mod:3586`; `results_va_price.txt:9` |
| `b1_pQ` | 0.3039 | `piQ` lag (intrinsic persistence) | **estimated** t=3.30 | `au_pac.mod:3587`; `results_va_price.txt:10` |
| `b2_pQ` | −0.0760 | contemp `yhat_nm` (wrong-signed, insig) | **estimated** t=−0.71 | `au_pac.mod:3588`; `results_va_price.txt:11` |
| `gamma_ulc_nm` | 0.3543 | ULC pass-through = (1−α_nm)·σ_nm | **estimated** (CES σ_nm=0.545, t=12.9) | `au_pac.mod:1072`; `results_ces_nm_deflator_retest.txt` |
| `gamma_uck_nm` | 0.1908 | user-cost pass-through = α_nm·σ_nm | **estimated** (same CES) | `au_pac.mod:1073` |
| `theta_rer` | 0.0067 | VA-price→real-RER backward EC speed | **estimated** t=5.04, R²_SR=0.359, T=223 | `au_pac.mod:1275`; `results_va_price_rer_ecm.txt:7` |
| `rho_pQ_aux` | 0.334 | `piQ_hat` target persistence | **estimated** 90% CI [0.191,0.476] | `au_pac.mod:3626` |
| `a_pQ_y` | 0.043 | `piQ_hat` on non-mining gap | **estimated** | `au_pac.mod:3627` |
| `a_pQ_i` | −0.021 | `piQ_hat` on rate gap | estimated/imposed | `au_pac.mod:3628` |
| `a_pQ_pi` | 0.007 | `piQ_hat` on inflation gap | estimated | `au_pac.mod:3629` |
| `a_pQ_u` | −0.021 | `piQ_hat` on unemployment gap | estimated | `au_pac.mod:3630` |
| `a_pQ_w` | 0.4367 | `piQ_hat` on wage-inflation gap | **estimated** (Phase-U) | `au_pac.mod:3612` |
| `a_pQ_GST` | 0.05 | `piQ_hat` on GST gap | calibrated | `au_pac.mod:933` |
| `w_pq_nm` | 0.6022 | non-mining weight in composite | imposed (I-O VA bridge) | `au_pac.mod:1361` |
| `w_pq_m` | 0.1166 | mining weight in composite | imposed (I-O) | `au_pac.mod:1362` |
| `w_pq_nmk` | 0.1849 | non-market weight | imposed (I-O) | `au_pac.mod:1425` |
| `w_pq_dw` | 0.0928 | dwellings weight | imposed (I-O) | `au_pac.mod:1423` |
| `beta_pac` | 0.98 | PAC discount factor | calibrated (shared) | `au_pac.mod:1511` |
| `pi_ss_au` | 0.625 | SS quarterly inflation / drift | calibrated | `au_pac.mod:1109` |

Note `lambda_pi` (=0.2588, `au_pac.mod:3611`) and `kappa_pi` (=−0.0336, insig+wrong-signed, `au_pac.mod:3610`) are the **headline-CPI** Phillips persistence/slope (and their belief twins `lambda_pi_belief`/`kappa_pi_belief`, `au_pac.mod:1088-1089`). They live in the CPI/Phillips block, NOT in this VA-price keystone — the VA-price slope to slack runs through `b2_pQ` (≈0) and the CES cost-push (γ_ULC+γ_UCK=0.545), not a Phillips slope. The genuine VA-price "slope on activity" is therefore the **cost-push** channel; the direct activity term is empirically zero.

## Shocks

| Shock | Where | What it perturbs | Std |
|---|---|---|---|
| `eps_pQ_nm` | `pQ_level_nm` (`au_pac.mod:1886`) | non-mining VA-price cost-push: +1pp → `piQ` +0.69%/q on impact, `pi_au` +0.078%/q, mildly contractionary (`yhat_au` −0.09%@Q13), `s_gap` +1.00%@Q5 | **stderr 0.6975** (`au_pac.mod:3815`; = OLS residual, `results_va_price.txt:23`) |
| `eps_var_pQ` | `piQ_hat` belief target (`au_pac.mod:1786`) | the belief-VAR innovation to the cointegrating target; declared varexo (`au_pac.mod:1584`) but **no stderr in the shocks block** → not perturbed in production IRFs (drives the E-SAT companion only) | none declared (0) |

## Reference-model counterpart (FR-BDF eq 16/38/44; ECB-MC VA price)

- **FR-BDF wp1044/wp736**: the VA-price PAC is FR-BDF eq 16 (short-run PAC), the factor-price frontier is eq 38 (VA price = CES dual of ULC and user cost), eq 44 the closure. wp1044 Table 3.3.3 reports b0=0.05, b1=0.20, b2=0.09, ω=0.62, R²=0.61 (`results_va_price.txt:25`).
- **AU differences**: (i) `b0_pQ=0.258` is ~5× the FR 0.05 — the AU ECM regressor is the structural price-level gap `piQ_hat − pQ` (the var_model state), not the FR output-gap-lag proxy; this larger speed is the AU-vs-FR ECM-speed gap catalogued for every PAC block. (ii) `b2_pQ` is wrong-signed and insignificant (−0.076, t=−0.71) — written back verbatim under the OLS-over-calibration rule; the activity→VA-price channel runs through the CES cost-push (σ_nm=0.545) not the ad-hoc term. (iii) R²=0.41 vs 0.61: FR's aux VAR carries explicit wage-Phillips/Okun auxiliaries; AU enters that channel through the single `a_pQ_w=0.4367` wage loading. (iv) The CES dual is re-estimated on the **non-mining sector alone with a domestic (DFD/GNE) deflator** (σ_nm=0.545, R²=0.61) rather than aggregate GDP-IPD which injected mining export prices and gave a spurious low elasticity (`results_ces_nm_deflator_retest.txt`: domestic-deflator gate passes, baseline GDP-IPD does not). (v) The P-F **real-RER backward EC** (`theta_rer=0.0067`) is the FR-BDF pricing-port deliverable, with a borderline EG-ADF (−1.496) on the LR FX-passthrough `a=2.3444` (t=7.78) — the ~55yr foreign-price trend means AU data can't sharply separate the LR weight, so `a` is FR-BDF-shaped while the **speed** `theta_rer` is the load-bearing, strongly-significant AU estimate.

## Staleness vs old paper

Old paper §4.3 (`AUSPAC_WORKING_PAPER.md:644-730`) is broadly faithful but the line citations are STALE and several details drifted:

1. **Line refs all wrong**: paper cites `au_pac.mod:1347` (composite), `:1427` (keystone), `:1357` (target), `:1583` (piQ), `:1626/:1679` (mining leg). Live lines are `:1780`, `:1886`, `:1786`, `:2006`. The mod has grown ~440 lines since.
2. **Composite formula understated**: paper writes `pQ_level = w_pq_nm·pQ_level_nm + w_pq_m·p_Qm_level` (two slices, `:652`) and says non-market+dwellings "carry zero deviation." Live `pQ_level` (`:1780`) is a **four-slice** blend explicitly including `w_pq_nmk·p_Qg_level` and `w_pq_dw·(p_Qdw_level + trend)`, with the mining/dwelling slices lifted by the trend `(pQ_level_nm − pQ_level_nm_cyc)`. Weights `w_pq_nmk=0.1849`, `w_pq_dw=0.0928` are now live (paper said combined ≈0.281 inert).
3. **`piQ` is now Divisia, not a plain first difference**: paper §4.3.1 (`:656`) gives `πQ = ΔpQ_level + pi_ss_au`. Live `piQ` (`:2006`) adds a 2nd-order current-nominal-share reweighting term (zero at order=1, live at order≥2). `piQ_dom` (ex-mining, `:2015`) is a newer concept the old §4.3 doesn't mention.
4. **De-drifted companion `pQ_level_nm_cyc` undocumented**: the old paper writes the keystone without the trend/cyc split; the live equation routes every self-referencing term through `pQ_level_nm_cyc` and adds `+pi_ss_au` so the level trends. This is the single biggest spec change the paper misses.
5. **Belief keying**: paper §4.3.3 (`:683`) says the belief is "keyed off `yhat_nm + q_m_gap`." Live `piQ_hat` (`:1786`) loads `yhat_nm` only (no `q_m_gap` in the target); the `q_m_gap` h-vector leg exists but is O(1e-5) (`:1008`).
6. **`a_pQ_y` value**: paper §4.3.3a (`:718`) says `a_pQ_y=0.043` — still correct. `rho_pQ_aux=0.334` — still correct.
7. **Cost-push IRF numbers** (`:724`: +0.69%/q `piQ`, +0.078%/q `pi_au`, `yhat_au −0.09%@Q13`, `s_gap +1.00%@Q5`) and **permanent-FX VA pass-through 0.025** (`:726`) should be re-verified against the current model — they predate the term-structure Fix-C, the kappa_w slope-on-PV change, and the s_bar Dutch-disease RER trend, all of which touch the FX/price block.

## Reusable framing

The VA-price keystone is the model's **nominal anchor**: it is the one deflator that is itself driven by a forward PAC + the CES factor-price frontier, and every downstream deflator (consumption, both investment, the implicit import/export blends) error-corrects *toward it*. When framing the GDP-deflator story for the paper, lead with the three-way decomposition of what moves `pQ_level_nm`: (1) **expectations** via the belief PAC on the E-SAT target `piQ_hat`; (2) **factor costs** via the CES cost-push (ULC γ=0.354 + user-cost γ=0.191, jointly σ_nm=0.545, the empirically load-bearing activity channel — NOT a Phillips slope, which is ≈0 here); (3) **the real exchange rate** via the slow backward P-F EC (`theta_rer=0.0067`), which is why permanent FX pass-through to *domestic VA* is near-zero (≈0.025) even though *border* pass-through is fast — the documented Australian asymmetry. The de-drift trick (`pQ_level_nm` trends, `pQ_level_nm_cyc` is its SS=0 shadow that all self-referencing terms read) is the reusable device for keeping a trending price level inside a gap/deviation model with bit-identical detrended dynamics.
