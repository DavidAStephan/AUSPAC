# AUSPAC paper — CURRENT GROUND TRUTH (2026-07-09)

**Authoritative for the 2026-07-09 alignment rewrite.** SUPERSEDES the numeric pins in
`paper_GROUND_TRUTH_2026-06-28.md` and `STYLE_GUIDE.md §1` where they conflict — those predate the AENA
wage switch (06-30), the ECB-MC alignment workflow (07-04), optimal-control mode 3 (07-07), and the
Beveridge/vacancy block (07-08/09). **The single source of truth for the model spec is the live
`dynare/au_pac.mod`** (grep the parameter by NAME); for estimation coefficients, `data/pac_blocks/
results_*.txt`; for IRFs, `dynare/check_bk_report.txt` + the check_bk / check_bk_var gate output.

Rules unchanged from STYLE_GUIDE: **never invent a number** (flag `[GT?]` if unsourced), no
`au_pac.mod:line` citations (refer by variable/parameter NAME), keep the honesty register.

---

## 1. Dimensions (RE-PINNED — replace 389/90/632 everywhere)

**405 endogenous / 92 exogenous shocks / 668 parameters** (Dynare 7.0-arm64 / MATLAB R2026a).

## 2. Blanchard–Kahn (all three regimes PASS)
- VAR (REGIME=0, production): purely backward, $\max|\mathrm{eig}(T)|=1.0$ (trend unit roots only).
- HYBRID (REGIME=2, default): $n_{\exp}=3$, $\max|\mathrm{eig}|=1.0875$.
- full-MCE (REGIME=1): $n_{\exp}=11$, $\max|\mathrm{eig}|=2.058$.

## 3. Current key parameter values (LIVE — cross-check, several changed since 06-28)
- Wage Phillips (AENA per-employee switch): $\lambda_w=0.356$, $\gamma_w=0$, **$\kappa_w=351.7$** on the
  PV unemployment-gap scale (units-rescaled to fraction class; effective ≈0.644 %/q per 1pp u-gap;
  `results_wage_phillips`). The 06-28 "$\kappa_w=24.5$" and any $\gamma_w>0$ / own-lag are STALE.
- Taylor on unemployment gap: $\beta_u=64.4$ (fraction-class rescale of the 0.644 %/q intent; belief
  $\beta_u^{belief}=9.90$). Belief-rate AR $a_{1,i}=0.85$.
- FX: $\alpha_{s,uip}=0.0185$. Supply: $\sigma_{nm}=0.545$, $\sigma_{ces}=0.5366$, $\alpha_{nm}=0.35$,
  $g_y=g_{prod}+g_{pop}$ ($g_{prod}=g_{\lambda N}$). Consumption $a_{c,yh}=0.419$. Commodity
  $\lambda_{pcom}=0.10$. Labour-share level anchor $\lambda_{rw,lvl}=0.055$; $a_{n,rw}=-0.0159$.

## 4. NEW — Labour-market vacancy / Beveridge block (merged to main 2026-07-08, `BEVERIDGE=2` default)

AUSPAC previously had **no** vacancies/matching — unemployment was a pure linear accounting identity
$u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$ with no floor. A gated `@#if BEVERIDGE` block now adds one;
motivated by the PEER-A author's advice (unmet labour demand → proper adjustment + stop $u$ going negative).

- **Two variants**, gate value selects: `1` = DMP search-and-matching (free-floating vacancies);
  **`2` = PEER-A buffer-stock (the DEFAULT, recommended)**.
- **Recursive at the activation knobs' default 0** ($\kappa_\theta=b_{fill,n}=0$) ⇒ the block feeds nothing
  back ⇒ the **core is BIT-IDENTICAL** to the pre-block model in every regime (verified: check_bk 0/1/2
  PASS, monetary IRF unchanged, estimation vintage REPRODUCED EXACT). It adds only the vacancy/tightness/
  convex-$u$ **diagnostic objects** until a knob is turned on.
- **Variant 2 (buffer-stock) equations** (all mean-zero gaps, SS=0; NAME each on first use):
  - $v^*$ gap: $vstar^{gap}=-b_{ev,slope}\cdot u^{*gap}$ (equilibrium vacancy rate, moves with the NAIRU).
  - vacancies = **unmet labour demand** = desired minus filled employment:
    $v^{gap}=vstar^{gap}+\kappa_{buf}\,(\hat n - \widehat{\ln n})+\varepsilon_v$.
  - tightness $\theta^{gap}=v^{gap}-\hat u$ (with $\hat u=u^{gap}/(u^*_{ss}/100)$, log-unemployment).
  - Cobb-Douglas matching: job-finding $f^{gap}=(1-\xi_{match})\theta^{gap}$; filling
    $q^{gap}=-\xi_{match}\theta^{gap}$.
  - convex measured-$u$ level (report-only, floored at 0): $u_{meas}^{bev}=nairu_{rep}\,\exp(100\,u^{gap}/nairu_{rep})$.
  - feedback (default OFF): tightness→wage $+\kappa_\theta\theta^{gap}$ in $\pi_w$; filling→employment
    $+b_{fill,n}\,q^{gap}_{-1}$ in the employment ECM.
- **Estimated vs ABS 6354 Job Vacancies** (via OECD/FRED `LMJVTTUVAUQ647S`; ABS SDMX API was unreachable),
  ABS 6202 u/employment, HP(1600), 1993Q1–2023Q4 (survey suspension 2008Q3–09Q3 dropped, COVID dummied;
  `estimate_beveridge.m`, `results_beveridge.txt`):
  - $b_{ev,slope}=0.188$ (se 0.009, trend-$R^2$ 0.79; full-sample slope −0.194, t −18.4).
  - $\kappa_{buf}=4.13$ (t 3.3; ex-COVID 6.44).
  - $\rho_v=0.674$ (variant-1 AR); $\varepsilon_v$ std $=0.089$.
  - $\xi_{match}=0.50$ CALIBRATED (Petrongolo–Pissarides; hires-flow data unavailable).
  - $b_{fill,n}=0$ CALIBRATED: the reduced-form $\Delta\ln E$-on-$q^{gap}_{-1}$ coefficient (−1.51) is
    **procyclicality, not the structural filling friction** (slack coincides with downturns) → not
    identified without matching-flow data; **do not** plug in −1.51. A small positive value activates the
    buffer (e.g. $b_{fill,n}=0.10$ halves the +100bp monetary $u$ response at order 1, smoothly).
- New variables: `v_gap, theta_gap, f_gap, u_hat_bev, u_meas_bev` (+ `vstar_gap, q_gap` for variant 2).
  New shock: `eps_v` (std 0.089). New params: `xi_match, kappa_theta, rho_v, a_v_y, a_v_w, b_f_n` (v1) /
  `bev_slope, kappa_buf, b_fill_n` (v2).
- **PEER-A comparison:** PEER-A has an equilibrium vacancy rate $v^*$ (logistic trend at $u=u^*$) and defines
  labour demand $=$ employment $+$ net vacancies; **no explicit matching function** (job-finding is
  implicit via LTU exit rates). AUSPAC ports the buffer-stock structure; the colleague's "$v^*$ +
  vacancy-in-labour-demand" description is right (labour demand via an identity, not a regressor).

## 5. NEW — Optimal-control forecast mode 3 + unemployment floor (`dynare/forecast_optcontrol.m`)

- **Mode 3 (optimal control)** (2026-07-07, NOT in the current paper): finite-horizon linear-quadratic
  optimal control — the FRB/US / RBA loss-minimising cash-rate path from the jump-off state. Loss
  $L=\sum\beta^{h-1}[w_\pi\pi^{gap2}+w_y\,act^{gap2}+w_{\Delta i}\Delta i^2+w_i\,i^{gap2}]$ (annualised pp;
  FRB/US baseline weights 1,1,1,0 on inflation, the **unemployment** gap, and the rate change). Each target
  is affine in the control $e$ (deviation of $\varepsilon_i$ from the estimated rule): $target=base+A\,e$.
  Closed-form interior optimum $e^*=-Q^{-1}c$; the ELB via a bound-constrained QP. **3-regime toggle**
  (`CFG.regime` 0 VAR / 1 MCE / 2 HYBRID-default): backward = causal Toeplitz IRF multipliers; forward =
  dense anticipated-shock (Fair–Taylor/LBJ stacked-time) multipliers = forward guidance / commitment.
- **Unemployment floor merged with the ELB as a second inequality in the SAME quadprog** (2026-07-08):
  both are linear in the policy path $e$ — ELB $A_I e\ge (elb-4i_{ss})-i^{L}_0$ (a bound on the
  **instrument**, always feasible); u-floor $A_U e\ge (u_{floor}-u_{ss})-g^U_0$ (a bound on an **outcome**
  policy moves only with a lag → enforced over a **medium-term window**, `u_floor_start=4`, with a graceful
  infeasible-fallback). It is the **mirror of the ELB** (binds in booms; the ELB binds in busts). Default
  OFF ⇒ bit-identical.
- **State-dependence** (the order-1 solve can't show it; an OccBin prototype does, `prototype_bev_occbin.m`):
  the same shock gives different $u$ responses by distance from $u^*$ — near full employment the floor binds
  and the excess demand is absorbed into vacancies; from a slack start it is linear. This is how the PAC
  family delivers convexity (like the ZLB): occasionally-binding / piecewise, not smooth in the expectations.

## 6. IRF magnitudes
The Beveridge block is recursive/bit-identical, so it does NOT change any core IRF. But other post-06-28
changes may have. For any IRF magnitude: prefer `dynare/check_bk_report.txt` and the check_bk / check_bk_var
gate output; verified current values include HYBRID 100bp $\hat y^{au}$ trough **−0.3873%** and the
non-monetary reversion battery in check_bk_var. If a specific IRF number in the old text cannot be verified
against an available artifact, KEEP it but mark `[GT?]` — a full numeric IRF re-pin is a separate follow-up.
