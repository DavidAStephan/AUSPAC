# Wage Phillips curve

## Purpose and role in the model

The wage Phillips curve sets quarterly aggregate wage inflation `pi_w`. It is the
nominal-block pivot of the labour market: wages are near-fully indexed to consumer-price
inflation, decelerate when unemployment runs above the NAIRU (slack), and grow with trend
productivity. `pi_w` then feeds:

- `dln_ulc = pi_w - dln_prod` (unit labour cost) -> the non-mining VA-price Phillips (cost
  pass-through), the public-wage follower `pi_w_nmk` / govt deflator `pi_g`, the rent /
  dwelling-services deflator (`phi_w_pdw` leg), and the mining-wage satellite `pi_w_m`;
- `rw_gap = pi_w - piQ - dln_prod` (real-wage-growth gap) -> the wage-norm error-correction
  back into this same equation and (when `lambda_hyst != 0`) into trend employment;
- `pi_w_gap = pi_w - pibar_au` -> the belief-VAR / `piQ_hat` auxiliary loadings.

Because Australian wages are dominantly CPI-indexed (`gamma_w ~= 0.86`), this block is the
main route by which a slack-driven CPI move propagates into and out of nominal wages. The
slope `kappa_w` is the single coefficient that governs how strongly the monetary policy
transmission reaches wages and, via ULC, the VA deflator.

## Variables (name | meaning | units class)

| Variable | Meaning | Units class |
|---|---|---|
| `pi_w` | Aggregate wage inflation (WPI growth), quarterly | percent x1 (%/q) |
| `pi_c` | Consumer-price (CPI) inflation, quarterly | percent x1 |
| `pibar_au` | AU inflation anchor (slow-moving) | percent x1 |
| `dln_prod` | Trend labour-productivity growth (= `dln_lambdaN`, Harrod-neutral) | percent x1 |
| `pv_u_gap` | Present value of the unemployment gap (discounted expected sum) | fraction x100 |
| `u_gap` | Unemployment gap (= `-ln_n_level + phi_lfp*lfp_gap`) | fraction x100 |
| `rw_gap` | Real-wage-growth gap (= `pi_w - piQ - dln_prod`) | percent x1 (predetermined) |
| `dln_ulc` | Unit-labour-cost growth (= `pi_w - dln_prod`) | percent x1 |
| `pi_w_gap` | Wage-inflation gap (= `pi_w - pibar_au`) | percent x1 |
| `dln_ib_m`, `dln_k_m` | Mining business-investment / capital growth (build-phase spillover regressor) | percent x1 |
| `share_n_m` | Mining share of employment | fraction (0.02) |
| `u_star_gap` | Trend-NAIRU deviation (exogenous AR(1), SS=0) — NO LONGER in `pi_w` | pp (percent x1) |

## Equations (live transcription -> LaTeX -> plain-English)

### Wage Phillips curve (au_pac.mod:2467)

Live:
```
pi_w =  lambda_w * pi_w(-1) + gamma_w * pi_c - kappa_w * pv_u_gap
        + (1 - lambda_w - gamma_w) * pibar_au + (1 - lambda_w) * dln_prod
        + kappa_spill * share_n_m * (100 * (dln_ib_m - dln_k_m))
        - lambda_rw * rw_gap(-1) + eps_w;
```

LaTeX:
$$
\pi^w_t = \lambda_w\,\pi^w_{t-1} + \gamma_w\,\pi^c_t - \kappa_w\,pv_{u,gap,t}
+ (1-\lambda_w-\gamma_w)\,\bar\pi^{au}_t + (1-\lambda_w)\,\Delta\ln Prod_t
+ \kappa_{spill}\,s^{n}_m\,\big[100\,(\Delta\ln ib^m_t - \Delta\ln k^m_t)\big]
- \lambda_{rw}\,rw\_gap_{t-1} + \varepsilon^w_t
$$

Plain English: wage inflation is a CPI-indexed hybrid Phillips curve. It is a weighted
combination of its own lag, contemporaneous CPI inflation, and the inflation anchor (the three
weights `lambda_w + gamma_w + (1-lambda_w-gamma_w)` sum to 1 by construction, so the equation is
SS-consistent: at steady state `pi_w = pibar_au = pi_ss_au` once slack and the residual are
zero). It decelerates wages by `kappa_w` per unit of the discounted unemployment gap (slack ->
lower wages, the correct Phillips sign given the leading minus), adds full pass-through of trend
productivity at weight `(1-lambda_w)`, an essentially-zero mining build-phase spillover, and a
backward real-wage-norm error-correction that disinflates when last quarter's real wage outran
productivity.

NOTE (the removed NAIRU leg): until 2026-06-24 the equation also carried `+ kappa_w*(u_star_gap/100)`,
which re-expressed slack as `u - u*` (cyclical gap net of NAIRU deviation). That leg was REMOVED
because the NAIRU now lives in effective labour supply (`ln_N_star`), so `u_gap = -ln_n_level` is
ALREADY the NAIRU-relative gap and the separate leg was redundant double-counting. The redundant
leg had injected a permanent inflation wedge (`pi_au_gap` approx. -0.0069) that fed the real WACC
`uc_k -> rKB_hat` and over-deepened capital. Bit-identical for all non-`eps_ustar` shocks
(`u_star_gap == 0`).

### Unemployment-gap PV (au_pac.mod:2458-2463)

Forward / model-consistent branch (`PVMODE_ugap != 0`):
```
pv_u_gap = (1 - beta_w) * u_gap + beta_w * pv_u_gap(+1);
```
$$
pv_{u,gap,t} = (1-\beta_w)\,u_{gap,t} + \beta_w\,pv_{u,gap,t+1}
\;\Longleftrightarrow\; pv_{u,gap,t} = (1-\beta_w)\sum_{j\ge0}\beta_w^{j}\,\mathbb E_t[u_{gap,t+j}]
$$

VAR / production branch (`PVMODE_ugap == 0`, au_pac.mod:2460): a frozen closed-form linear
combination of the eleven belief-companion states (`b_yhat_nm`, `b_q_m_gap`, `b_yhat_nmk_gap`,
`b_yhat_dw_gap`, `b_i_gap`, `b_pi_au_gap`, `b_u_gap`, `b_yhat_us`, deviation-form `piQ`/`pi_m`,
`dln_pcom`). The dominant loading is `+0.119603...*b_u_gap(-1)` — i.e. the discounted-mean
unemployment gap is roughly a quarter of the contemporaneous gap, which is the empirical basis
for the slope-on-PV rescale of `kappa_w` (see Parameters).

Plain English: `pv_u_gap` is the expected discounted sum of current and future unemployment
gaps (the FR-BDF object the wage slope is supposed to load on). In production it is read off the
estimated belief VAR; under full MCE it is a genuine forward jumper. The contemporaneous
`u_gap` itself is `-ln_n_level` plus a small participation leg (au_pac.mod:2456).

### Supporting identities

- `dln_prod = dln_lambdaN` (au_pac.mod:2426) — productivity grows 1:1 with the labour-augmenting
  technology (Harrod-neutral), NOT `dln_lambdaN/(1-alpha_k)`.
- `rw_gap = pi_w - piQ - dln_prod` (au_pac.mod:2918).
- `dln_ulc = pi_w - dln_prod` (au_pac.mod:2429).
- `pi_w_gap = pi_w - pibar_au` (au_pac.mod:1925).
- Steady state: `pi_w = pi_ss_au` (au_pac.mod:3213).

## Parameters

| Name | Value | Role | Status | Source |
|---|---|---|---|---|
| `lambda_w` | 0.0872 | own-lag persistence of `pi_w` | ESTIMATED (constrained OLS, binding `lambda_w+gamma_w<=0.95`); unconstrained `lambda=0.208`, R2 0.43 | au_pac.mod:1136; results_wage_phillips_constrained.txt (lambda=0.0837) |
| `gamma_w` | 0.8628 | CPI-indexation weight | ESTIMATED (constrained OLS, binding constraint); unconstrained `gamma=1.459` | au_pac.mod:1137; results_wage_phillips_constrained.txt (gamma=0.8663) |
| `kappa_w` | **24.5** | wage-slack slope on `pv_u_gap` | CALIBRATED via slope-on-PV rescale of an ESTIMATED OLS slope (see note below) | au_pac.mod:1138 |
| `lambda_rw` | 0.03 | wage-norm EC speed (real-wage-gap dampener) | CALIBRATED (FR-BDF wage-norm; small) | au_pac.mod:1148 |
| `beta_w` | 0.98 | PV discount factor for `pv_u_gap` | CALIBRATED (FR-BDF-style) | au_pac.mod:1158 |
| `kappa_spill` | 0.3908 | mining build-phase aggregate wage spillover | ESTIMATED (insig at `share_n_m=0.02`, so the leg is ~0) | au_pac.mod:1424; results_wage_spillover.txt |
| `share_n_m` | 0.02 | mining employment share (scales the spillover leg) | CALIBRATED | au_pac.mod:1365 |
| inflation-anchor weight | `1-lambda_w-gamma_w = 0.050` | weight on `pibar_au` | IMPLIED (binding) | au_pac.mod:2467 |
| `(1-lambda_w)` | 0.9128 | trend-productivity pass-through weight | IMPLIED | au_pac.mod:2467 |

**`kappa_w` provenance (verified — the value changed three times).** The underlying empirical
object is the OLS slack slope `0.3387` per pp unemployment (t = -2.96, SIGNIFICANT, N=121, R2=0.77;
results_wage_phillips.txt:9,16; `estimate_wage_phillips_constrained.txt` reports the constrained
slope `kappa=0.5414`). The live coefficient is applied to the **fraction-class** `pv_u_gap`, not
to the percentage-point contemporaneous gap, so a units/scale rescale is needed:

1. `kappa_w = 34.32` (commit before c1a90fe; old paper Table 4.4.1): the OLS slope `0.3432` x100
   "fraction-class units fix" (1 fraction = 100 pp, Okun ~1:1).
2. `kappa_w = 125.0` (commit c1a90fe, 2026-06-23, "slope-on-PV"): the 34.32 still MUTED the slope
   ~3.6x because OLS was fit on the *contemporaneous* `u_gap` but the live equation applies it to
   `pv_u_gap`, a discounted mean ~0.275x the contemporaneous gap. FR-BDF (wp736:2611-2615)
   estimates the slope ON the PV, so the consistent value = `0.343/pp / 0.275 = 1.25/pp = 125`.
3. `kappa_w = 24.5` (commit 7bd99ab, 2026-06-23, Fix-C recalibration — **LIVE**): when the
   belief-rate regime moved from the `lambda_i_belief=0.1` detune to a peer-consistent backward
   belief at `rho=0.85`, the belief `pv_u_gap` became ~5.1x larger, so `kappa_w` was rescaled
   `125 -> 24.5` to keep the realised wage-Phillips transmission unchanged.

So `kappa_w=24.5` is best classified as a CALIBRATED rescale of the SIGNIFICANT estimated slope
`0.3387/pp (t=-2.96)`, chosen jointly with the live belief regime to reproduce the AU OLS
transmission. With it, production CPI runs ~ -0.30 %/q p.a. under monetary tightening (peer-mid,
ECB-(RE)BASE/MARTIN), not the earlier flat ~ -0.10.

## Shocks

| Name | Perturbs | std | Source |
|---|---|---|---|
| `eps_w` | wage Phillips curve (`pi_w`) | 0.1397 (percent class) | au_pac.mod:3810 |

(Related satellite shocks documented elsewhere: `eps_wm` 0.09 mining-wage, `eps_wnmk` 0.1766
public-wage follower; au_pac.mod:3854-3855. They do not enter aggregate `pi_w`.)

## Reference-model counterpart

- **FR-BDF (wp736).** AU-PAC follows the FR-BDF hybrid wage Phillips (the old paper labels it
  "eq 52"; wp736:2611-2615 documents the slope as an elasticity w.r.t. the *expected discounted
  sum* of future unemployment gaps — the slope-on-PV motivation for the kappa_w rescale). AU
  differs in: (i) near-full CPI indexation `gamma_w~=0.86` (Fair Work Commission annual wage
  review) where FR-BDF blends CPI and the anchor more evenly; (ii) the unemployment gap is built
  from labour-market accounting (`u_gap = -ln_n_level`) per FR-BDF section 4.5.1, with the NAIRU
  carried in effective labour supply rather than as a separate Phillips leg.
- **ECB-BASE / ECB-(RE)BASE.** Comparable slope magnitude after the slope-on-PV fix (peer-mid
  CPI response). ref TBD on exact ECB wage spec.
- **PEER-A.** Uses a U-NAIRU wage Phillips (wage inflation on the unemployment-NAIRU gap). AU-PAC
  reaches the same `u - u*` measure but via `u_gap` already being NAIRU-relative (NAIRU in
  `ln_N_star`), so it does NOT add a separate NAIRU term to the wage equation.
- **MARTIN.** ref TBD; CPI response now aligns with the MARTIN peer-central per the
  monetary-IRF comparison.

## Staleness vs old paper (section 4.4.1, Table 4.4.1)

The old section 4.4.1 (AUSPAC_WORKING_PAPER.md:769-834) is materially WRONG on three counts and
missing the regime context:

1. **`kappa_w = 34.32` is STALE.** The live value is `351.7` (au_pac.mod:1164; corrected 2026-07-26 --
   this file previously said "the live value is 24.5", which was itself stale: `24.5` was the
   Fix-C 2026-06-23 value, superseded 2026-07-04 by the F2 employment-weighted belief-Okun
   re-derivation; see W1_wage_anchor_provenance.md for the full lineage and current provenance).
   The whole "slack-slope
   units fix" narrative (paper lines 806-815, 821, 828-830) describes only the x100 units fix and
   stops at 34.32. It omits BOTH later moves: the slope-on-PV rescale `34.32 -> 125` (c1a90fe,
   correcting a ~3.6x muting because OLS was on the contemporaneous gap but applied to `pv_u_gap`)
   AND the Fix-C belief-regime rescale `125 -> 24.5` (7bd99ab). The "earlier draft imposed a
   near-flat Phillips" anecdote is now itself the artifact story for 34.32, not 0.34.

2. **The trend-NAIRU leg `+kappa_w*(u_star_gap/100)` is REMOVED but the paper still has it.** Paper
   eq (line 780) and Table rows "Trend-NAIRU leg | +kappa_w u*/100 | 34.32" (line 792) and the W3
   prose (lines 774-777) all show a leg that no longer exists. It was deleted 2026-06-24
   (NAIRU-in-labour-supply); slack is now `-kappa_w*pv_u_gap` only, with the NAIRU carried in
   `ln_N_star` (au_pac.mod:2467 comment).

3. **The monetary-IRF / "flat Phillips" claim is STALE.** Paper line 832 says `pi_w` troughs at
   -0.0501 %/q and lines 810-813 lean on the "near-flat Phillips" framing. After the slope-on-PV
   fix the wage channel is NO LONGER muted: production CPI ~ -0.30 %/q p.a. (peer-mid), wage
   trough materially deeper. The "flattest CPI of all peers, deliberate" story was an ARTIFACT
   (the slope-PV muting), not a property — the IRF numbers and the framing both need replacing.

Minor: the paper's Table reports `kappa_w` constrained-OLS slope as `0.3432` / R2 0.32; the
checked-in results files give the contemporaneous OLS slope `0.3387` (t=-2.96, R2=0.77, N=121,
results_wage_phillips.txt) and the constrained slope `0.5414` (results_wage_phillips_constrained.txt) —
**RECONCILED 2026-07-26 (W1 wage-anchor-provenance investigation;
research/sessions_archive/session_2026-07-26/W1_wage_anchor_provenance.md).** `0.3432` is the correct anchor and
the ONLY one still live in `au_pac.mod` (`kappa_w = 351.7 = 100*0.3432/lambda_companion`); it is
the constrained QP slope from `estimate_wage_phillips_constrained.m`, commit `3829d8b`,
2026-05-30, on the THEN-current synthetic-ULC `pi_w` regressand (retired as spurious 2026-06-30,
`061fcb7`) — not the ESAT-BVAR, which was previously (and falsely) credited in `au_pac.mod`,
`kappa_w_lambda_cache.txt` and `irf_uncertainty_bands.m` (created 2026-07-03, 34 days later, has
no wage equation; corrected in-tree 2026-07-26). `0.3387`/`0.5414` are earlier/different-vintage
estimator outputs and are not the live number; do not reconcile toward them. At the CURRENT
data vintage (post 2026-07-24 `dln_prod` fix, AENA regressand), no contemporaneous specification
reproduces 0.3432: the span is `0.0595-0.2591` and none is significant at 5% (every 95% CI
contains both 0.3432 and 0). W1's verdict is DOCUMENT, not repin: 0.3432/351.7 is reclassified
from ESTIMATED to CALIBRATED-DISCLOSED, pinned to the RBA first-year year-ended-CPI comparator
band (requires the contemporaneous slope X >= 0.208); every current AENA candidate fails or
barely scrapes that band. See the W1 doc for the full decision rule and consequence analysis.

## Reusable framing (old-paper prose worth keeping)

- The opening framing: "In the long run the labour supply curve is vertical; in the short run,
  wage inflation is a hybrid Phillips curve indexed to consumer-price inflation" (line 771-772).
- The institutional story for `gamma_w`: Australia's Fair Work Commission annual wage review
  anchors a substantial fraction of award-rate and enterprise-agreement floor wages to the CPI,
  with flow-on to non-award bargaining (lines 817-820). Strong, keep.
- The BK rationale for the constraint: unconstrained `lambda+gamma=1.67>1` is an over-indexed
  wage-price spiral that fails Blanchard-Kahn; the binding `lambda_w+gamma_w<=0.95` constraint
  costs ~0.10 in R2 (lines 800-804). Keep, but re-verify the R2 figures.
- The references for the Australian wage-dynamics literature consistent with a significant,
  positive structural Phillips slope: Cassidy and Doyle 2018; Bishop and Cassidy 2017 (lines
  823-825). Keep.
- The lesson "never impose a stylised flat-Phillips fact against a significant estimate" (lines
  814-815) — keep, but note it now applies to the kappa_w=34.32 muting too, not just kappa_w=0.34.
- The labour-market-accounting derivation of `u_gap = -ln_n_level` (lines 836-842). Keep.
