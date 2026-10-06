# The Beveridge / vacancy block — removed from `au_pac.mod` 2026-08-13
> <!-- model-sha1: ff1c8d64c10e56147d0c5c3ae47927f6e81e47c9 | repo-head: eb2cf60 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-13 -->

This file is the complete removed source of the `@#if BEVERIDGE` vacancy/matching block,
lifted verbatim from `dynare/au_pac.mod` so the work is recoverable. It is a **record, not a
specification** — per `CLAUDE.md`'s truth taxonomy the values below were true at the sha1
stamped above and are never authoritative afterwards.

## What was removed, and why it was safe

| | before | after |
|---|---|---|
| endogenous | 438 | **431** |
| of which original | 386 | **379** |
| exogenous | 93 | **92** |
| parameters | 738 | **733** |

Seven states (`v_gap`, `theta_gap`, `f_gap`, `u_hat_bev`, `u_meas_bev`, `vstar_gap`,
`q_gap`), one shock (`eps_v`) and five parameters (`xi_match`, `kappa_theta`, `bev_slope`,
`kappa_buf`, `b_fill_n`) — plus the two deprecated variant-1 parameters.

**The block was numerically inert, and that was verified before anything was deleted.** Both
activation knobs shipped at zero — `kappa_theta = 0` (tightness into the wage curve) and
`b_fill_n = 0` (filling friction into the employment ECM) — so the block ran recursive: it
read the model and nothing read it back. The falsifier: `check_bk_var` compiled at
`-DBEVERIDGE=0` produced a report **bit-identical** to the committed `BEVERIDGE=2` one. The
removal is therefore a deletion of a diagnostic satellite, not a change to the model.

## Why it was built, and what it never resolved

The block gave the model a vacancy series and a Beveridge curve, and variant 2 implemented the
PEER-A near-full-employment story: when the market tightens the vacancy-filling rate `q` falls,
hiring slows, excess labour demand is held as *vacancies* rather than showing up as
employment, and unemployment volatility is buffered. Turning that story on required
`b_fill_n > 0`, and `b_fill_n` was never identified — the ruling that it stays at 0 is closed
in the register, and `kappa_theta` was never estimated at all. So the block shipped as
scaffolding for a channel that was never activated.

`xi_match = 0.50` was calibrated from Petrongolo–Pissarides rather than estimated, because the
hires-flow data needed to identify a matching function is not available for Australia. That is
the binding constraint, and it did not move.

See also `research/blocks/labour/BEVERIDGE_CURVE_DESIGN_2026-07-07.md` and
`research/blocks/labour/BEVERIDGE_IDENTIFICATION_2026-07-24.md`.

## Restoring it

Every fragment below is tagged with the `au_pac.mod` line it sat at immediately before removal
(the file was 4,177 lines at that point, post-narrative-lift). The block was gated throughout,
so restoring means re-inserting these fragments inside their `@#if BEVERIDGE ...` guards and
re-adding the `@#ifndef BEVERIDGE / @#define BEVERIDGE = 2` flag. Nothing else read these names
— verified by `find_dead_names.py` and by a clean compile after deletion.

---

## Build flag

*`au_pac.mod` pre-removal line 31.* The preprocessor switch and its three settings.

```
// BEVERIDGE: vacancy block. 0 = off; 1 = DMP matching; 2 = PEER-A buffer-stock (DEFAULT).
// Recursive at kappa_theta = b_fill_n = 0, so the core is bit-identical in every regime.
@#ifndef BEVERIDGE
@#define BEVERIDGE = 2
@#endif
```

## Endogenous declarations — shared (BEVERIDGE >= 1)

*`au_pac.mod` pre-removal line 318.* Five states common to both variants.

```
	v_gap          // log-deviation of VACANCIES (firms' unmet labour demand); SS=0
	theta_gap      // labour-market tightness gap = ln(V/U) = v_gap - u_hat_bev; SS=0
	f_gap          // job-finding-rate gap from the matching function; SS=0
	u_hat_bev      // log-deviation of the UNEMPLOYED COUNT (= u_gap / u_ss); SS=0
	u_meas_bev     // report-only CONVEX unemployment LEVEL (pp), floored at 0; SS=u_star_ss
```

## Endogenous declarations — variant 2 only

*`au_pac.mod` pre-removal line 325.* The PEER-A buffer-stock additions.

```
	vstar_gap      // PEER-A: EQUILIBRIUM vacancy-rate gap (v* consistent with u=u*); SS=0
	q_gap          // PEER-A: vacancy-FILLING-rate gap = -xi_match*theta_gap (falls with tightness); SS=0
```

## Parameters — shared matching block

*`au_pac.mod` pre-removal line 1214.* Matching elasticity and the wage-curve activation knob.

```
// === SHARED matching parameters (both variants) -- see @#if BEVERIDGE block in model; ===
parameters xi_match kappa_theta;
xi_match    = 0.50;   // matching-fn elasticity on UNEMPLOYMENT. CALIBRATED (Petrongolo-Pissarides ~0.5) -- needs
                      //   hires-flow data (unavailable) to estimate; f~theta^(1-xi), q~theta^(-xi). [estimate_beveridge.m]
kappa_theta = 0.00;   // SHARED ACTIVATION KNOB: tightness -> wage curve (pp per unit theta_gap). 0 => wage curve
                      //   bit-identical (block runs recursive/diagnostic). Dial up so unmet labour demand raises wages.
```

## Parameters — variant 1 (DMP)

*`au_pac.mod` pre-removal line 1222.* Free-floating vacancy AR. Deprecated before removal.

```
// === variant 1 (DMP): free-floating vacancy AR + job-finding->employment speed ===
parameters rho_v a_v_y a_v_w b_f_n;
rho_v       = 0.6745; // vacancy-gap persistence. ESTIMATED (AR1 of HP-vacancy gap, t=10.2) [estimate_beveridge.m]
a_v_y       = 0.60;   // labour-demand pull: output gap yhat_nm -> vacancy posting (calibrated; v1 deprecated)
a_v_w       = 0.30;   // real-wage drag on vacancy posting (higher rw_gap -> fewer vacancies)
b_f_n       = 0.00;   // ACTIVATION KNOB (v1): job-finding rate -> employment-ECM speed. 0 => ECM bit-identical.
```

## Parameters — variant 2 (PEER-A buffer-stock)

*`au_pac.mod` pre-removal line 1230.* The shipped variant's calibration and its activation knob.

```
// === variant 2 (PEER-A buffer-stock): vacancies = unmet demand around v*; filling friction buffers employment ===
parameters bev_slope kappa_buf b_fill_n;
bev_slope   = 0.188;  // Beveridge slope: vstar_gap = -bev_slope*u_star_gap. ESTIMATED d ln(vr_trend)/d(u_trend)
                      //   = -0.188 (se 0.009, trend-R2 0.79; full-sample slope -0.194, t=-18.4) [estimate_beveridge.m].
                      //   Only bites under NAIRU shocks (u_star_gap!=0). ABS 6354 vacancies + ABS 6202 u, HP(1600).
kappa_buf   = 4.13;   // BUFFER scale: vacancies = kappa_buf*(n_hat-ln_n_level). ESTIMATED cyclical ln-vacancy gap on the
                      //   employment gap = 4.13 (t=3.3; ex-COVID 6.44). Structural (not a feedback knob). Proxy: raw
                      //   employment gap for the ECM gap -- if the model ECM gap is smaller, scale up to match vgap std 0.126.
b_fill_n    = 0.00;   // ACTIVATION KNOB (v2): vacancy-filling friction q_gap -> employment-ECM speed. 0 => ECM bit-identical.
```

## Exogenous shock

*`au_pac.mod` pre-removal line 1867.* Vacancy-posting innovation.

```
	eps_v          // vacancy-posting (labour-demand) innovation -- Beveridge block only
```

## Employment ECM leg — variant 1

*`au_pac.mod` pre-removal line 2147.* Job-finding rate into the hiring speed. b_f_n = 0.

```
	    + b_f_n*f_gap(-1)      // v1 (DMP): job-finding rate speeds hiring (b_f_n=0 default -> bit-identical; lagged -> no loop)
```

## Employment ECM leg — variant 2

*`au_pac.mod` pre-removal line 2150.* Vacancy-filling friction into the hiring speed. b_fill_n = 0.

```
	    + b_fill_n*q_gap(-1)   // v2 (PEER-A): filling friction q_gap<0 when tight SLOWS hiring -> excess demand held as vacancies -> BUFFERS unemployment (b_fill_n=0 default -> bit-identical; lagged -> no loop)
```

## Wage Phillips curve leg

*`au_pac.mod` pre-removal line 2591.* Tightness into wages. kappa_theta = 0.

```
	     + kappa_theta * theta_gap   // BEVERIDGE: labour-market tightness (unmet demand) raises wages beyond the pure u_gap slack (kappa_theta=0 default -> bit-identical)
```

## Model equations

*`au_pac.mod` pre-removal line 2627.* The block proper: unemployment count, vacancies, tightness, matching, filling rate, convex measured unemployment.

```
	// (SHARED 1) log-deviation of the UNEMPLOYED COUNT from the rate gap: %dU ~ du/u_ss (LF ~fixed at cycle freq).
	[blockname='',name='u_hat_bev']
	u_hat_bev = u_gap / (u_star_ss/100);
@#if BEVERIDGE == 1
	// (v1 DMP) VACANCY posting = free-floating AR: pulled up by the output gap, pushed down by the real wage.
	//   NB: keys off yhat_nm which is weak in the monetary IRF -> the real-wage (job-creation) term can
	//   dominate and give a counter-cyclical vacancy sign. Variant 2 fixes this structurally.
	[blockname='',name='v_gap']
	v_gap = rho_v*v_gap(-1) + a_v_y*yhat_nm(-1) - a_v_w*rw_gap(-1) + eps_v;
@#endif
@#if BEVERIDGE == 2
	// (v2 PEER-A) EQUILIBRIUM vacancy rate v*: consistent with u=u* -- moves DOWN the Beveridge curve when
	//   the NAIRU rises. Cyclical (non-NAIRU) shocks leave u_star_gap=0 -> vstar_gap=0.
	[blockname='',name='vstar_gap']
	vstar_gap = -bev_slope * u_star_gap;
	[blockname='',name='v_gap']
	v_gap = vstar_gap + kappa_buf*(n_hat - ln_n_level) + eps_v;
@#endif
	// (SHARED 2) TIGHTNESS theta = V/U. Beveridge curve = the downward-sloping (u_hat_bev, v_gap) locus.
	[blockname='',name='theta_gap']
	theta_gap = v_gap - u_hat_bev;
	// (SHARED 3) Cobb-Douglas MATCHING m*U^xi*V^(1-xi): worker job-finding rate f = m*theta^(1-xi).
	[blockname='',name='f_gap']
	f_gap = (1 - xi_match)*theta_gap;
@#if BEVERIDGE == 2
	// (v2 PEER-A) firm vacancy-FILLING rate q = m*theta^(-xi): FALLS as the market tightens. Feeds the
	//   employment ECM (b_fill_n): when filling is hard, hiring slows and excess demand is held as
	//   vacancies -> employment/unemployment volatility is BUFFERED (the PEER-A near-full-employment story).
	[blockname='',name='q_gap']
	q_gap = -xi_match*theta_gap;
@#endif
	// (SHARED 4) report-only CONVEX measured-unemployment LEVEL (pp), floored at 0 (cannot go negative).
	//   u = NAIRU*exp(gap/NAIRU); ~ NAIRU+gap near SS. Binds only at order>=2/occbin (linearises at order=1).
	[blockname='',name='u_meas_bev']
	u_meas_bev = nairu_rep * exp( 100 * u_gap / nairu_rep );
```

## Steady state — shared

*`au_pac.mod` pre-removal line 3404.*

```
    v_gap        = 0;         // vacancy gap zero at SS
    theta_gap    = 0;         // tightness gap zero at SS
    f_gap        = 0;         // job-finding gap zero at SS
    u_hat_bev    = 0;         // log-unemployment gap zero at SS
    u_meas_bev   = u_star_ss; // convex measured-u LEVEL = NAIRU at SS (nairu_rep*exp(0))
```

## Steady state — variant 2

*`au_pac.mod` pre-removal line 3411.*

```
    vstar_gap    = 0;         // equilibrium vacancy gap zero at SS
    q_gap        = 0;         // vacancy-filling gap zero at SS
```

## Shock variance

*`au_pac.mod` pre-removal line 4044.*

```
    var eps_v;          stderr 0.089;     // vacancy-posting innovation (log-vacancy gap AR residual std; estimate_beveridge.m)
```

## stoch_simul variable list — shared

*`au_pac.mod` pre-removal line 4136.*

```
 v_gap theta_gap f_gap u_hat_bev u_meas_bev
```

## stoch_simul variable list — variant 2

*`au_pac.mod` pre-removal line 4139.*

```
 vstar_gap q_gap
```

## Shock-group table

*`au_pac.mod` pre-removal line 4164.* The BEVERIDGE>=1 branch of the 'Supply/prices' group; the @#else branch (without eps_v) is what the model now carries.

```
    'Supply/prices'    = eps_pQ_nm, eps_w, eps_pibar_au, eps_pc, eps_pi, eps_pib, eps_pih, eps_pm_ne, eps_pm_e, eps_px, eps_lambdaN_LR, eps_gprod, eps_pdw, eps_wm, eps_wnmk, eps_ustar, eps_wtH, eps_prop, eps_fw, eps_dy_bar, eps_nt, eps_pop_bar, eps_lfp, eps_lfpstar, eps_h, eps_hstar, eps_tr, eps_v;
```
