# A2 — kappa_w Regime-Dependence Measurement + Leg D Guard: Implementation Design

**Item:** A2-kappa_w-regime-measurement (the owed follow-on from B13 §2.2.3 / §5)
**Date:** 2026-07-25
**Author:** structural designer (Opus), long-horizon session
**Repo state:** main @ 0943d68, tree clean. Design only — **no repo files were edited by this document's author.**
**Target implementer:** Sonnet coder. Everything below is executable as written.

---

## 0. Read this first — four corrections to B13 that change the job

B13 §2.2.3/§5 defined this follow-on. Four of its premises are wrong or unusable. All four were
checked directly against the repo and against reference runs executed for this design (§1.6).
**Do not implement B13's Leg C as literally specified.**

### C1 — REGIME=2 (HYBRID) does *not* use the forward `pv_u_gap`. REGIME=1 does. [stated]

`dynare/au_pac.mod` L39–58:

```
@#if REGIME == 0
    @#define PVMODE_ugap = 0
@#elseif REGIME == 1
    @#define PVMODE_ugap = 1
@#else
    // REGIME == 2 : HYBRID -- financial markets forward, real side VAR
    @#define PVMODE_ugap = 0
@#endif
```

and the equation body at L2676–2682 selects on `PVMODE_ugap`, not on `REGIME`. Corroborated by
`dynare/check_bk.m` header: *"REGIME=2: FINANCIAL MARKETS forward-looking … the real-side PV
objects (pv_yh, pv_u_gap) and ALL PAC blocks stay VAR."*

**Consequence:** B13's entire "HYBRID carries a forward-looking `pv_u_gap`" premise is
misattributed. Under REGIME=2 the `pv_u_gap` equation is byte-identical to REGIME=0 (the belief-
companion VAR literal). The regime the closed form was actually describing is **REGIME=1
(full-MCE)**. The measurement must cover **all three regimes**, and the deliverable is named for
REGIME=2 only for historical reasons.

### C2 — The measured differentials are +14% and −26%, not +94%. [stated, from the §1.6 reference run]

Like-for-like, same estimator, same shock set, H=800:

| Regime | `pv_u_gap` branch | measured lambda | `kappa_w * lambda` | vs REGIME=0 |
|---|---|---|---|---|
| 0 (VAR, production) | VAR literal | 0.106617 | 37.4973 | — |
| 2 (HYBRID) | VAR literal (same eq) | 0.121606 | 42.7689 | **+14.1%** |
| 1 (full-MCE) | forward recursion | 0.078787 | 27.7092 | **−26.1%** |

B13's closed form predicted `lambda = 0.1888` for the forward branch (+94%). The measurement gives
`0.0788` — wrong by a factor of 2.4 **and wrong in sign of the differential**. The forward regime's
effective wage-Phillips slack slope is *weaker*, not stronger. The closed form failed because
(a) it used the *belief* AR(1) `rho_u_gap = 0.9123` as a stand-in for the model-solved live `u_gap`
process, and (b) a univariate AR(1) PV ratio ignores the cross-covariance structure that the OLS
slope actually measures. **Retire the closed form; do not carry the +94% figure forward.**

### C3 — `diag_pv_u_scale.m`'s Monte-Carlo estimator has ~0.7% relative sampling noise, so B13's 0.1% guard threshold is unusable. [stated]

Reference run, `diag_pv_u_scale.m` recipe at T=30000 across seeds 7–11:
`lambda ∈ {0.098249, 0.098613, 0.097281, 0.098565, 0.097200}`, **relative sd = 0.706%**
(at T=300000: 0.249%). Running the committed script unmodified today prints
`SCALE lambda=0.0982 … kappa_w = 349.3` — versus the 0.0976 pinned in the `kappa_w` comment. That
0.6% gap **is sampling noise, not drift.** A 0.1% threshold on an estimator with 0.7% noise fires
on a clean tree. The fix is in §3.1: replace the Monte-Carlo with the exact stationary-covariance
(Lyapunov) slope, which is deterministic to machine precision.

### C4 — The exact companion lambda is 0.09800361, and `kappa_w * lambda_exact = 34.4679` — 0.431% above the 34.32 target. [stated]

That residual gap is frozen legacy Monte-Carlo noise in the original 2026-07-04 pin
(`kappa_w = 34.32/0.0976 = 351.7`; the exact-lambda equivalent would be `34.32/0.09800361 = 350.19`).
**Per the session hard rules, `kappa_w` stays 351.7. Record the offset in the cache; do not re-pin.**
The guard must be designed so this known 0.43% legacy offset does not make it fire (§3.3).

---

## 1. The regime measurement — `dynare/aux/diag_pv_u_scale_regime.m`

### 1.1 What is actually being measured, and why not a re-run of `diag_pv_u_scale.m`

`diag_pv_u_scale.m` measures a **companion-internal** object: it never touches `au_pac.mod`. It
pulls the `esat_consumption` belief-VAR companion `Phi`, forms the PV row
`h = (1-beta_w) * e_u' * (I - beta_w*Phi)^{-1} * Phi`, simulates the companion, and regresses
`h*x_t` on `e_u'*x_t`. Both regressor and regressand are *belief* objects.

That estimator has no regime. `Phi` is the belief companion; the belief VAR is insulated
(closed item — do not touch), so `Phi` is identical under REGIME 0/1/2. **Running
`diag_pv_u_scale.m` under a REGIME flag would return the same number three times.** This is the
single most important thing to understand before writing code.

What differs across regimes in the live model is a *different pair of objects*:

- `pv_u_gap`, the model endogenous variable — VAR literal under REGIME 0 and 2, forward recursion
  `(1-beta_w)*u_gap + beta_w*pv_u_gap(+1)` under REGIME 1;
- `u_gap`, the *live* model gap `-ln_n_level + phi_lfp*lfp_gap` (au_pac.mod L2673), whose solved
  dynamics change across all three regimes because the financial jumpers (`pv_i`, `pv_i_uip`,
  `pv_r_lh_gap`) are forward under REGIME 1 and 2.

So the regime measurement is a **model-level** estimator: the population OLS slope of the solved
`pv_u_gap` on the solved `u_gap`, under `au_pac.mod`'s own decision rule. This is the closest
possible analog of `diag_pv_u_scale.m` — same regression (`pv_u_gap` on `u_gap`, contemporaneous,
with constant), same target quantity (the scale factor that `kappa_w` divides out) — evaluated on
the solved model rather than the companion.

### 1.2 Estimator: exact MA/IRF covariance, not simulation

Do **not** Monte-Carlo simulate `au_pac.mod`. Use the exact identity. Under a first-order solution
with diagonal `Sigma_e`, letting `y_j(h)` be Dynare's one-standard-deviation IRF of variable `y` to
shock `j` at horizon `h`, the stationary covariance is

```
Cov(pv, u) = sum_j sum_{h=0..inf} pv_j(h) * u_j(h)
Var(u)     = sum_j sum_{h=0..inf} u_j(h)^2
lambda     = Cov(pv, u) / Var(u)
corr       = Cov(pv,u) / sqrt(Var(pv)*Var(u))
```

This is exact (no rng, no burn-in, no seed dependence), reproducible bit-for-bit, and costs 0.4 s.
`M_.Sigma_e` was verified **exactly diagonal** (off-diagonal Frobenius norm = 0.000e+00; there is
no `corr` statement in either `shocks` block of `au_pac.mod`) [stated], so no Cholesky rotation is
needed. The regression constant is irrelevant: IRFs are steady-state deviations, both series are
mean-zero.

Dynare 7 provides the MA sequence directly:
`irf(M_, options_, dr, e1, long, drop, replic, iorder)` in
`<dynare>/matlab/stochastic_solver/irf.m`. At `iorder = 1` it returns
`(M_.endo_nbr x long)` steady-state deviations in **declaration order** (it calls `simult_` with a
one-period shock and subtracts the steady state — verified by reading the source, L54–60).

### 1.3 Shock set: MATCH6 is the headline. The all-shocks slope is ill-defined. [stated]

`u_gap` is **not stationary under every shock** in this model. At H=800 the reference run found 11
shocks (REGIME=0), 14 (REGIME=2), 12 (REGIME=1) whose `u_gap` IRF has not decayed
(`|u(H)| / max|u| > 1e-3`), several at ratio ≈ 1.000 — `eps_nt`, `eps_tot_perm`, `eps_y_nmk`,
`eps_px`, `eps_wm`, `eps_lambdaN_LR`, `eps_gprod`, `eps_y_ag`, `eps_wdr`, `eps_pop_bar`,
`eps_pcm_f`, `eps_e_perm`, `eps_pfuel`, `eps_v`. For those, `Var(u)` diverges linearly in H and the
"unconditional" slope is a function of the truncation, not a model property. This shows up
immediately in the REGIME=0 reference run: ALL-shocks lambda goes 0.013909 → 0.013026 → 0.011545 as
H goes 200 → 400 → 800. **An all-shocks number is not a valid measurement — do not report it as one.**

Use three sets, in this priority:

1. **MATCH6 (headline).** The six live shocks that are the exact analogs of the six own-state
   standard deviations hard-coded in `diag_pv_u_scale.m` L14–15. Matched by std, verified against
   the `shocks` block:

   | `diag_pv_u_scale.m` companion row | std | live shock (au_pac.mod) |
   |---|---|---|
   | `yhat_nm` | 0.005356 | `eps_q` (L4242) |
   | `q_m_gap` | 0.01797 | `eps_q_m` (L4287) |
   | `yhat_dw_gap` | 0.00239 | `eps_q_dw` (L4291) |
   | `yhat_us` | 0.011118 | `eps_q_us` (L4245) |
   | `i_gap` | 0.1105 | `eps_i` (L4243) |
   | `pi_au_gap` | 0.4867 | `eps_pi` (L4244) |

   All six std values match to every printed digit [stated]. MATCH6 is H-stable to 6 significant
   figures in all three regimes (§1.6) — it is the defensible number.

2. **STATIONARY-ALL (sensitivity).** Every shock whose `u_gap` tail ratio ≤ 1e-3. H-stable, but
   dominated by shocks whose `u_gap` variance is nearly orthogonal to the belief-driven
   `pv_u_gap` (corr drops to 0.26–0.45), so lambda collapses to 0.015–0.034. Report it; label it a
   sensitivity, not the calibration-relevant number.

3. **ALL (diagnostic only).** Report with an explicit H-divergence warning. Never use it.

### 1.4 The script

Create `dynare/aux/diag_pv_u_scale_regime.m`. It must run from `dynare/` (it compiles
`au_pac.mod`), unlike `diag_pv_u_scale.m` which runs from `dynare/aux/`.

```matlab
% diag_pv_u_scale_regime.m -- MODEL-LEVEL analog of diag_pv_u_scale.m.
% Measures lambda = population OLS slope of solved pv_u_gap on solved u_gap under the
% au_pac.mod decision rule, per expectation regime. Exact (MA/IRF covariance identity,
% Sigma_e diagonal) -- no simulation, no rng, no seed.
%
% WHY THIS EXISTS: diag_pv_u_scale.m is companion-internal and has NO regime -- the belief
% VAR is insulated, so Phi is identical under REGIME 0/1/2 and re-running it under a REGIME
% flag returns the same number three times. The regime dependence lives in the LIVE model:
% pv_u_gap switches branch at PVMODE_ugap (forward ONLY under REGIME=1; REGIME=2 keeps the
% VAR literal -- au_pac.mod L39-58), and the solved u_gap process differs in all 3 regimes.
%
% Run (per regime, from dynare/):
%   DYN_FLAGS="-DREGIME=0" matlab -sd dynare -batch "diag_pv_u_scale_regime"
%   DYN_FLAGS="-DREGIME=2" matlab -sd dynare -batch "diag_pv_u_scale_regime"
%   DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "diag_pv_u_scale_regime"
% Writes/appends dynare/aux/kappa_w_lambda_regime.txt (one block per regime).
% NOT part of the commit-time Tier-3 gate -- see Leg D (§3), which guards REGIME=0 only.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=0'; end
clear oo_ M_ options_;
t0 = tic;
eval(['dynare au_pac.mod ' flags ' nograph']);   % NB: 'noprint' is a stoch_simul option, NOT a
                                                 % dynare command option -- it aborts preprocessing.
tcomp = toc(t0);

en = M_.endo_names;  if ~iscell(en),  en  = cellstr(en);  end
exn = M_.exo_names;  if ~iscell(exn), exn = cellstr(exn); end
ipv = find(strcmp(en,'pv_u_gap'));  iu = find(strcmp(en,'u_gap'));
assert(~isempty(ipv) && ~isempty(iu), 'pv_u_gap / u_gap not found in M_.endo_names');

S = M_.Sigma_e;
offd = norm(S - diag(diag(S)),'fro');
assert(offd == 0, 'Sigma_e is NOT diagonal (off-diag norm %.3e) -- the MA covariance identity below assumes it', offd);

H    = 800;      % MA truncation
TOL  = 1e-3;     % u_gap tail/peak ratio above which a shock is treated as non-decaying
MATCH6 = {'eps_q','eps_q_m','eps_q_dw','eps_q_us','eps_i','eps_pi'};
KW   = 351.7;    % au_pac.mod literal -- READ-ONLY here, never re-pinned by this script
TGT  = 34.32;    % invariant: 0.3432 OLS slope x100 (u_gap fraction class)

PU = cell(M_.exo_nbr,1); UU = cell(M_.exo_nbr,1); tail = nan(M_.exo_nbr,1);
for j = 1:M_.exo_nbr
    sj = sqrt(S(j,j)); if sj == 0, continue; end
    e1 = zeros(M_.exo_nbr,1); e1(j) = sj;
    y  = irf(M_, options_, oo_.dr, e1, H, 0, 1, 1);   % order 1 -> exact MA seq, declaration order
    PU{j} = y(ipv,:); UU{j} = y(iu,:);
    tail(j) = abs(y(iu,end)) / max(1e-30, max(abs(y(iu,:))));
end

lam = @(sel) deal_slope(PU, UU, sel);
sel6   = cellfun(@(n) any(strcmp(n,MATCH6)), exn(:)') & ~cellfun(@isempty, UU(:)')  ;
selst  = (tail(:)' <= TOL) & ~cellfun(@isempty, UU(:)');
selall = ~cellfun(@isempty, UU(:)');

[l6,c6]     = deal_slope(PU,UU,sel6);
[lst,cst]   = deal_slope(PU,UU,selst);
[lall,call] = deal_slope(PU,UU,selall);

% H-stability: recompute MATCH6 at H=200 and H=400 by truncating the stored MA sequences.
l6_200 = deal_slope_H(PU,UU,sel6,200);
l6_400 = deal_slope_H(PU,UU,sel6,400);

fid = fopen(fullfile('aux','kappa_w_lambda_regime.txt'),'a');
for f = [1 fid]
fprintf(f,'\n===== diag_pv_u_scale_regime  %s  (%s) =====\n', flags, datestr(now,'yyyy-mm-dd HH:MM:SS'));
fprintf(f,'compile+solve %.1f s | endo=%d exo=%d nsfwrd=%d | H=%d | Sigma_e diagonal: yes\n', ...
        tcomp, M_.endo_nbr, M_.exo_nbr, M_.nsfwrd, H);
fprintf(f,'MATCH6          lambda=%.6f  corr=%.4f  kappa_w*lambda=%.4f   (target %.2f)\n', l6, c6, KW*l6, TGT);
fprintf(f,'  H-stability   H=200 %.6f | H=400 %.6f | H=800 %.6f\n', l6_200, l6_400, l6);
fprintf(f,'STATIONARY-ALL  lambda=%.6f  corr=%.4f  kappa_w*lambda=%.4f   [SENSITIVITY]\n', lst, cst, KW*lst);
fprintf(f,'ALL             lambda=%.6f  corr=%.4f  kappa_w*lambda=%.4f   [DIAGNOSTIC ONLY -- H-divergent]\n', lall, call, KW*lall);
bad = find(tail > TOL);
fprintf(f,'NON-DECAYING u_gap IRF (tail/peak > %.0e at H=%d): %d shocks\n', TOL, H, numel(bad));
for b = bad(:)', fprintf(f,'    %-16s tail/peak=%.3e\n', exn{b}, tail(b)); end
end
fclose(fid);

% ---- local helpers ----
function [l,c] = deal_slope(PU,UU,sel)
    C=0; V=0; P=0;
    for j = find(sel), C=C+PU{j}*UU{j}'; V=V+UU{j}*UU{j}'; P=P+PU{j}*PU{j}'; end
    l = C/V; c = C/sqrt(P*V);
end
function l = deal_slope_H(PU,UU,sel,Hs)
    C=0; V=0;
    for j = find(sel), C=C+PU{j}(1:Hs)*UU{j}(1:Hs)'; V=V+UU{j}(1:Hs)*UU{j}(1:Hs)'; end
    l = C/V;
end
```

Implementation notes for the coder:

- Delete the stray `lam = @(sel) ...` line above; it is vestigial (the helpers are called directly).
  Keep the two local functions at the bottom of the file — MATLAB script-local functions require
  them last.
- **`noprint` is not a `dynare` command option.** `dynare au_pac.mod -DREGIME=0 nograph noprint`
  aborts with *"Unknown option: noprint"*. Use `nograph` alone (optionally `nolog`). This was hit in
  the reference run.
- `au_pac.mod` already carries `stoch_simul(order=1, irf=200, …)` with a long `var_list` that does
  **not** include `pv_u_gap` — which is why `oo_.irfs` cannot be used and `irf()` is called directly
  off `oo_.dr`. Do not modify the modfile's `stoch_simul` line.
- The `assert(offd == 0, …)` is load-bearing: if a future `corr` statement is added to a `shocks`
  block, the covariance identity silently becomes wrong. The assert converts that into a hard stop.
- The script is **read-only with respect to `au_pac.mod`.** It writes only
  `dynare/aux/kappa_w_lambda_regime.txt`.

### 1.5 How to report measured vs the 0.1888 first-order approximation

The comparison must be **like-for-like** or it is meaningless. Three distinct lambdas exist and B13
conflated them:

| Symbol | Object | Estimator | Value |
|---|---|---|---|
| `lambda_companion` | belief PV / belief u, companion-internal | `diag_pv_u_scale.m` | 0.09800361 (exact, §3.1) |
| `lambda_model(R)` | solved `pv_u_gap` / solved `u_gap` | this script, MATCH6 | 0.106617 / 0.121606 / 0.078787 |
| `lambda_closedform` | AR(1) shortcut `(1-beta_w)/(1-beta_w*rho_u_gap)` | algebra on the belief rho | 0.1888 |

The report block must state, in this order:

1. **The differential** — `lambda_model(R1)/lambda_model(R0) = 0.739` and
   `lambda_model(R2)/lambda_model(R0) = 1.141`. This is the only regime comparison that is
   apples-to-apples (identical estimator, identical shock set, identical H).
2. **The verdict on the closed form** — measured forward-branch `lambda_model(R1) = 0.078787` vs
   predicted `0.1888`: **refuted, factor 2.4, opposite sign of differential.** State the two
   reasons (§C2). Mark the closed form RETIRED.
3. **The estimator gap** — `lambda_model(R0) = 0.106617` vs `lambda_companion = 0.09800361`, +8.8%.
   This is *not* regime dependence; it is the difference between the belief-internal `u_gap` and the
   live solved `u_gap`. It is a property of how `kappa_w` was calibrated (off the companion), and it
   is [inferred] that the live-model effective slope at REGIME=0 is therefore `37.50` rather than the
   nominal `34.32` target. **Flag for human adjudication. Do not act on it.** Re-pinning `kappa_w`
   is out of scope under the session hard rules.
4. **The effective-slope table** from §C2, with `kappa_w = 351.7` held fixed throughout.

### 1.6 Reference run — the coder must reproduce these numbers

Executed 2026-07-25 on main @ 0943d68, clean tree, MATLAB R2026a + Dynare 7.0, exactly the
estimator specified above. `endo=410, exo=92`. Reproduce to 5+ significant figures; the estimator is
deterministic, so any deviation means the implementation differs.

```
REGIME=0   compile+solve 12.7s   nsfwrd=0
  MATCH6          lambda=0.106617  corr=0.7331  kappa_w*lambda=37.4973
    H-stab: H=200 0.106618 | H=400 0.106617 | H=800 0.106617
  STATIONARY-ALL  lambda=0.015116  corr=0.2643  kappa_w*lambda= 5.3162
  ALL             lambda=0.011545  corr=0.2310  kappa_w*lambda= 4.0604   [H-divergent: .0139/.0130/.0115 at H=200/400/800]
  non-decaying: eps_pfuel eps_y_nmk eps_y_ag eps_wdr eps_lambdaN_LR eps_gprod eps_pop_bar eps_nt eps_pcm_f eps_e_perm eps_tot_perm  (11)

REGIME=2   compile+solve 13.6s
  MATCH6          lambda=0.121606  corr=0.8018  kappa_w*lambda=42.7689
    H-stab: H=200 0.121607 | H=400 0.121606 | H=800 0.121606
  STATIONARY-ALL  lambda=0.023164  corr=0.3401  kappa_w*lambda= 8.1468
  ALL             lambda=0.017376  corr=0.2946  kappa_w*lambda= 6.1111   [diagnostic only]
  non-decaying: + eps_wm eps_px eps_v  (14 total)

REGIME=1   compile+solve 10.3s
  MATCH6          lambda=0.078787  corr=0.7191  kappa_w*lambda=27.7092
    H-stab: H=200 0.078781 | H=400 0.078787 | H=800 0.078787
  STATIONARY-ALL  lambda=0.033874  corr=0.4467  kappa_w*lambda=11.9135
  ALL             lambda=0.125527  corr=0.3941  kappa_w*lambda=44.1480   [diagnostic only; eps_tot_perm tail=1.000]
  non-decaying: eps_wm eps_pfuel eps_y_nmk eps_y_ag eps_px eps_wdr eps_gprod eps_nt eps_pcm_f eps_e_perm eps_tot_perm eps_v  (12)
```

Sanity signature: MATCH6 `corr` is 0.72–0.80 in all three regimes (vs 0.666 companion-internal),
confirming the live pairing is at least as tight as the companion pairing the calibration was built
on. STATIONARY-ALL/ALL `corr` of 0.23–0.45 is the tell that those sets are contaminated.

---

## 2. `dynare/aux/kappa_w_lambda_cache.txt` — exact content to write

B13 §5 drafted this file with the pre-correction numbers, then corrected it to the (now also
refuted) +94% figure. Write it fresh with the measured values. MATLAB-comment syntax, matching the
`kappa_c_gn_regen.txt` house style so `sed -n 's/^name = \(...\);/\1/p'` parsing works.

```
% kappa_w_lambda_cache.txt -- pinned lambda baseline for the kappa_w slope-on-PV normalisation.
% Written by: dynare/aux/diag_pv_u_scale.m (exact/Lyapunov mode, --cache).
% Read by:    dynare/aux/check_tier3_sync.sh Leg D.
% Re-pin with: matlab -sd dynare/aux -batch "diag_pv_u_scale('--cache')"  then commit this file.
%
% INVARIANT GUARDED: kappa_w_literal * lambda_companion == kappa_w_effective_target (34.32),
% where 34.32 = 0.3432 (ESAT-BVAR OLS wage-slack slope, %/q per pp) x 100 (u_gap is FRACTION class).
% kappa_w is a DERIVED literal: kappa_w = 34.32 / lambda_companion. If the belief companion moves
% (rho_u_gap, okun_coeff, w_okun_*, h-pac regen, new belief states), lambda moves and the effective
% wage-Phillips slack response changes with NO change to kappa_w. That is the hazard Leg D guards.

kappa_w_literal        = 351.7;          % au_pac.mod L1157 -- AUTHORITATIVE, not set by this file
kappa_w_effective_tgt  = 34.32;          % 0.3432 OLS slope x100 (fraction-class u_gap)
lambda_companion       = 0.09800361;     % EXACT stationary-covariance slope, esat_consumption companion
lambda_corr            = 0.665915;       % implied correlation at the exact covariance
lambda_estimator       = exact_lyapunov; % 'exact_lyapunov' (deterministic) | 'mc_T30000' (legacy, ~0.7% rel sd)
kappa_w_effective_now  = 34.467870;      % = kappa_w_literal * lambda_companion
kappa_w_calib_offset   = 0.00431;        % relative: (34.46787 - 34.32)/34.32 = +0.431%

% LEGACY-OFFSET NOTE (2026-07-25). kappa_w=351.7 was pinned 2026-07-04 off a Monte-Carlo lambda of
% 0.0976 (diag_pv_u_scale.m, T=30000, rng(7)). That estimator has ~0.706% relative sampling sd
% (measured across seeds 7-11: 0.098249/0.098613/0.097281/0.098565/0.097200), so 0.0976 was within
% ~1 sd of the exact value 0.09800361. The exact-lambda equivalent literal would be
% 34.32/0.09800361 = 350.19. THE LITERAL STAYS 351.7 -- the 0.431% offset is frozen legacy MC noise,
% recorded here so Leg D does not fire on it. Re-pinning kappa_w is a HUMAN decision, not a gate action.

% ================= REGIME NOTE (measured 2026-07-25, diag_pv_u_scale_regime.m) =================
% lambda_companion above is a BELIEF-INTERNAL object (belief PV / belief u). The belief VAR is
% insulated, so it is IDENTICAL under REGIME 0/1/2 -- Leg D is regime-invariant by construction and
% guards the CALIBRATION BASIS, not any regime's realised slope.
%
% The live model's realised slope IS regime-dependent. Model-level measurement (exact MA/IRF
% covariance, MATCH6 shock set = eps_q/eps_q_m/eps_q_dw/eps_q_us/eps_i/eps_pi, H=800):
%
%   REGIME=0 VAR      pv_u_gap = VAR literal      lambda_model = 0.106617   kappa_w*lambda = 37.4973
%   REGIME=2 HYBRID   pv_u_gap = VAR literal      lambda_model = 0.121606   kappa_w*lambda = 42.7689   (+14.1% vs R0)
%   REGIME=1 full-MCE pv_u_gap = forward recursion lambda_model = 0.078787  kappa_w*lambda = 27.7092   (-26.1% vs R0)
%
% STRUCTURAL CORRECTION to B13 2026-07-24: REGIME=2 does NOT switch pv_u_gap forward. au_pac.mod
% L39-58 sets PVMODE_ugap=0 for BOTH REGIME=0 and REGIME=2; only REGIME=1 sets it to 1. The R2
% differential (+14.1%) comes entirely from the changed live u_gap process under the forward
% FINANCIAL jumpers, with a byte-identical pv_u_gap equation.
%
% RETIRED: the closed form lambda_HYBRID = (1-beta_w)/(1-beta_w*rho_u_gap) = 0.1888 ("+94% stronger").
% Measured forward-branch (REGIME=1) lambda is 0.078787 -- the approximation is off by a factor 2.4
% AND has the differential's sign backwards (the forward regime is WEAKER, not stronger). It failed
% because it substituted the BELIEF AR(1) rho_u_gap=0.9123 for the model-solved live u_gap process,
% and because a univariate AR(1) PV ratio is not the OLS slope. Do not re-derive from it.
%
% ESTIMATOR GAP (open, informational): lambda_model(REGIME=0)=0.106617 vs lambda_companion=0.09800361
% is +8.8%. Not regime dependence -- it is belief-u vs live-u. It implies the REGIME=0 realised
% effective slope is ~37.50, not the nominal 34.32 target. FLAGGED FOR HUMAN ADJUDICATION ONLY.
% Leg D deliberately does NOT test this; closing it would require re-pinning kappa_w.
% Evidence: research/model_build/ll_production/long_horizon_2026-07-25/A2_kappa_w_regime2_design.md
% ===============================================================================================
```

**Tracking gotcha [stated]:** `.gitignore` L19 (`*.txt`) ignores this path —
`git check-ignore -v dynare/aux/kappa_w_lambda_cache.txt` returns
`.gitignore:19:*.txt`. The three tracked siblings (`kappa_c_gn_regen.txt`,
`pv_literal_hashes.txt`, `pv_var_hvectors.txt`) are force-tracked. Add a negation line to
`.gitignore` next to the existing `!dynare/aux/pv_literal_hashes.txt` exception:

```
!dynare/aux/kappa_w_lambda_cache.txt
```

and tell the human to `git add -f dynare/aux/kappa_w_lambda_cache.txt` on the commit. If this is
missed, Leg D will fail on every fresh clone with "cache file not found". Also add
`dynare/aux/kappa_w_lambda_regime.txt` to the *ignored* set (it is a run log, appended, not a pin) —
it is already covered by `*.txt`; just do not force-add it.

---

## 3. Leg D of `check_tier3_sync.sh`

Name is **Leg D**. `Leg C` is taken by the PV-literal hash guard
(`check_tier3_sync.sh` L189–214 → `check_pv_literals.sh`).

### 3.1 Prerequisite — upgrade `diag_pv_u_scale.m` to the exact estimator

Leg D cannot be built on the Monte-Carlo estimator (§C3). Add an **exact** code path to
`dynare/aux/diag_pv_u_scale.m`, preserving the existing MC output so nothing that reads the old
`SCALE lambda=…` line breaks.

The exact slope: the companion is `x_t = Phi x_{t-1} + e_t` with `e_t ~ (0, S)`, `S` diagonal
carrying the six own-state stds. The script's pairing (read L21–26 carefully) is
`PV(t) = h*x_{t-1}`, `U(t) = x_t(iu)`, then `Uc = U(200:end)` against `PVc = [PV(201:end); h*x_end]`
— i.e. it regresses `h*x_t` on `e_u'*x_t`, **contemporaneous**. So with `Sx` the stationary
covariance solving `Sx = Phi*Sx*Phi' + S`:

```
lambda_exact = (h * Sx * e_u') / (e_u * Sx * e_u')
corr_exact   = (h * Sx * e_u') / sqrt( (h*Sx*h') * (e_u*Sx*e_u') )
```

Solve `Sx` by doubling — **no Control System Toolbox dependency** (`dlyap` may not be licensed on
this machine; do not introduce the dependency in a commit-time gate):

```matlab
Sx = S; Ak = Phi;
for it = 1:200
    Sx_new = Sx + Ak*Sx*Ak';
    Ak = Ak*Ak;
    if norm(Sx_new-Sx,'fro') <= 1e-18*max(1,norm(Sx,'fro')), Sx = Sx_new; break; end
    Sx = Sx_new;
end
resid = norm(Sx - Phi*Sx*Phi' - S,'fro')/norm(Sx,'fro');
assert(resid < 1e-12, 'Lyapunov doubling did not converge (rel resid %.3e)', resid);
```

Verified in the reference run: `k=23`, `iu=11`, `max|eig(Phi)| = 0.98500000` (stable),
`resid = 1.201e-16`, `lambda_exact = 0.09800361`, `corr_exact = 0.665915`.

Add a `--cache` argument (`function diag_pv_u_scale(mode)`, default `''` = today's behaviour) that
additionally writes `kappa_w_lambda_cache.txt` from the template in §2. Print a machine-parseable
line unconditionally, for Leg D to `sed`:

```
LAMBDA_EXACT = 0.09800361
```

### 3.2 Leg D shell block

Insert after the Leg C block (after L214, before the report-writing section). Match the existing
house style: `log_ok` / `log_fail`, `t0=$(date +%s)`, `RUNTIME_*`, no `set -e` kills (`|| true`
around anything whose exit code is inspected).

```bash
# ============================================================
# LEG D: kappa_w lambda-drift guard (A2, 2026-07-25)
# ============================================================
# Re-derives the belief-companion lambda that kappa_w=351.7 was normalised against, and asserts it
# has not drifted from the committed pin. RED FLAG semantics: a FAIL means "a human must decide
# whether to re-pin kappa_w", NOT "the model is broken".
#
# SCOPE (explicit): Leg D guards the CALIBRATION BASIS ONLY, which is REGIME-INVARIANT -- the belief
# VAR is insulated, so the companion Phi is identical under REGIME 0/1/2. Leg D therefore says
# NOTHING about any regime's realised effective slope. The measured per-regime differentials
# (R2 +14.1%, R1 -26.1% vs R0) are DOCUMENTED in kappa_w_lambda_cache.txt and are NOT gated here;
# re-measuring them costs 3 full au_pac compiles and belongs in diag_pv_u_scale_regime.m, run
# on demand after any belief regen -- not at commit time.
echo ""
echo "---- Leg D: kappa_w lambda-drift guard (diag_pv_u_scale exact) ----"
t0=$(date +%s)
KW_CACHE="$AUXDIR/kappa_w_lambda_cache.txt"

if [ "${AUSPAC_LEGD:-1}" != "1" ]; then
    log_ok "Leg D SKIPPED (AUSPAC_LEGD=0)"
elif [ ! -f "$KW_CACHE" ]; then
    log_fail "Leg D ABORTED: $KW_CACHE not found (is it force-added? .gitignore *.txt ignores it)"
else
    lam_cache="$(sed -n 's/^lambda_companion *= *\([-0-9.eE+]*\);.*/\1/p' "$KW_CACHE" | tail -1 || true)"
    kw_lit="$(grep -E '^kappa_w[[:space:]]+=' "$MOD" | sed 's/.*= *//;s/;.*//' | head -1 || true)"
    echo "  cache lambda_companion:  $lam_cache"
    echo "  au_pac.mod kappa_w:      $kw_lit"

    "$M" -sd "$AUXDIR" -batch "diag_pv_u_scale" > "$AUXDIR/check_tier3_lambda.log" 2>&1 || true
    lam_fresh="$(sed -n 's/^LAMBDA_EXACT *= *\([-0-9.eE+]*\).*/\1/p' "$AUXDIR/check_tier3_lambda.log" | tail -1 || true)"
    echo "  fresh  lambda_exact:     $lam_fresh"

    if [ -z "$lam_fresh" ]; then
        log_fail "Leg D: could not parse LAMBDA_EXACT from check_tier3_lambda.log (diag_pv_u_scale failed?)"
    elif [ -z "$lam_cache" ] || [ -z "$kw_lit" ]; then
        log_fail "Leg D: could not parse lambda_companion from cache or kappa_w from au_pac.mod"
    else
        read -r d1_rel d2_eff d2_rel d1_verdict d2_verdict <<EOF
$(awk -v lf="$lam_fresh" -v lc="$lam_cache" -v kw="$kw_lit" 'BEGIN{
    d1 = (lf-lc)/lc; if (d1<0) d1=-d1;
    eff = kw*lf; d2 = (eff-34.32)/34.32; if (d2<0) d2=-d2;
    printf "%.3e %.6f %.5f %s %s", d1, eff, d2, (d1<1e-6?"OK":"DRIFT"), (d2<0.01?"OK":"OFFTGT");
}')
EOF
        # --- D1: drift tripwire. Estimator is deterministic -> ANY change means the companion moved.
        if [ "$d1_verdict" = "OK" ]; then
            log_ok "Leg D/D1 lambda PINNED: fresh=$lam_fresh == cache=$lam_cache (rel dev $d1_rel < 1e-6)"
        else
            log_fail "Leg D/D1 lambda DRIFT: fresh=$lam_fresh vs cache=$lam_cache (rel dev $d1_rel)"
            log_fail "  RED FLAG -- the belief companion moved (rho_u_gap / okun_coeff / w_okun_* / h-pac regen /"
            log_fail "  new belief state). kappa_w=$kw_lit is now normalised against a stale lambda."
            log_fail "  HUMAN DECISION required, one of:"
            log_fail "   (a) RE-PIN:  set kappa_w = 34.32/$lam_fresh in au_pac.mod, re-run"
            log_fail "                diag_pv_u_scale('--cache'), commit BOTH the literal and the cache,"
            log_fail "                then re-pin IRFs (repin_run.sh) -- the wage-Phillips slope moves."
            log_fail "   (b) ACCEPT:  keep kappa_w, run diag_pv_u_scale('--cache') to re-baseline the cache,"
            log_fail "                and record the new kappa_w_calib_offset + rationale in the cache header."
            log_fail "  Do NOT silently re-baseline the cache without choosing (a) or (b) on the record."
        fi

        # --- D2: calibration-consistency audit (informational; tolerant of the frozen legacy offset).
        if [ "$d2_verdict" = "OK" ]; then
            log_ok "Leg D/D2 invariant OK: kappa_w*lambda = $d2_eff vs target 34.32 (rel gap $d2_rel < 0.01)"
        else
            log_fail "Leg D/D2 invariant OFF TARGET: kappa_w*lambda = $d2_eff vs 34.32 (rel gap $d2_rel >= 0.01)"
            log_fail "  RED FLAG -- effective wage-Phillips slack slope has left its +-1% band. Human adjudication."
        fi
    fi
fi
RUNTIME_LEGD="$(elapsed $t0)s"
echo "  Leg D elapsed: $RUNTIME_LEGD"
```

Also add to the report block (after the Leg C line):

```bash
printf 'Leg D (kappa_w lambda) elapsed: %s\n' "${RUNTIME_LEGD:-n/a}"
```

and to `== Notes ==`:

```bash
printf '  Leg D (kappa_w lambda): D1 is an exact-reproduction tripwire on the belief-companion lambda;\n'
printf '  D2 audits kappa_w*lambda against 34.32 with a 1%% band (current gap +0.43%% is frozen legacy MC\n'
printf '  noise in the 2026-07-04 pin -- documented in kappa_w_lambda_cache.txt, NOT drift).\n'
printf '  Leg D is REGIME-INVARIANT (insulated belief VAR) and guards the calibration basis only.\n'
printf '  Per-regime realised slopes: run diag_pv_u_scale_regime.m on demand (3 compiles, ~60s).\n'
```

### 3.3 Why two thresholds, and why not B13's single 0.1%

B13 specified one test: `|kappa_w * lambda_fresh - 34.32| / 34.32 < 0.001`. That is unusable for two
independent reasons, both measured:

- With the **MC** estimator, its own relative sd is 0.706% — 7x the threshold. It would fire on a
  clean tree at random.
- With the **exact** estimator, `kappa_w * lambda_exact = 34.467870`, a **0.431%** gap. It would fire
  deterministically on a clean tree at HEAD, forever, because of frozen 2026-07-04 MC noise.

The split resolves both. **D1** is the real guard: with a deterministic estimator, the honest
tolerance on "did the companion move" is machine precision, so `1e-6` is not a fudge — it is a true
tripwire, orders of magnitude sharper than anything B13 could have specified. **D2** is the
calibration audit at a 1% band, which passes today at 0.43% and catches a genuine slope excursion.
Only D2 references 34.32; only D1 can fire on drift. Neither ever writes `au_pac.mod`.

### 3.4 RED FLAG semantics — explicit

Leg D FAIL appends to `FAIL_LINES`, which makes `check_tier3_sync.sh` exit 1, which makes
`gate_all_regimes.sh` (with `AUSPAC_TIER3=1`) and the `.githooks/pre-commit` hook (with
`AUSPAC_FULL_SYNC=1 AUSPAC_TIER3=1`) exit nonzero. That is the same severity Legs A/B/C already
carry, and it is intentional: the failure mode being guarded — a belief regen silently halving or
doubling the effective wage-Phillips slope with `kappa_w` untouched — is exactly the class of thing
that must not pass unnoticed. The FAIL message prescribes a **human decision between (a) re-pin and
(b) accept**; it never picks one. Leg D must never edit `au_pac.mod`, never call
`diag_pv_u_scale('--cache')` itself, and never auto-re-baseline the cache — auto-re-baselining would
convert the tripwire into a rubber stamp.

Note Leg D adds no new clean-tree precondition: it only reads `au_pac.mod` and the cache. The
existing `git diff --quiet -- dynare/au_pac.mod` precondition at L50–54 and the EXIT-trap restore at
L58–69 already cover everything Leg D touches. `check_tier3_lambda.log` is `*.log`-ignored.

---

## 4. Runtime budget

Measured on this machine, wall clock including MATLAB startup:

| Step | Measured | Notes |
|---|---|---|
| `diag_pv_u_scale.m` as committed (MC, T=30000) | **6.8 s** | 1 compile of the 28-equation `aux_consumption.mod` |
| Exact/Lyapunov path only | **4.5 s** | doubling converges in <200 iters, `resid=1.2e-16` |
| Leg D total (exact path + parsing) | **~5 s** | |
| Existing Tier-3 gate (Legs A+B+C) | 11 + 5 + 1 = **17 s** | `check_tier3_report.txt`, run 2026-07-25 17:19 |
| **Tier-3 gate with Leg D** | **~22 s** | |

**Leg D is ~5 s against a ~2 min budget — a 4% margin consumption. No mitigation is required, and no
env-gate is needed for performance.** The `AUSPAC_LEGD` env var in §3.2 exists as an *escape hatch*
(unblock a commit when the Dynare install is broken), not as a performance gate, and its default is
**1 = ON**. Document that default in the script header; a guard defaulting to off is not a guard.

Three things keep it cheap, and the coder must not undo them:

1. **The exact estimator replaces the 30000-step MC loop.** The MC loop is the only slow part (it
   does 6 `find(strcmp(...))` lookups per iteration inside a `containers.Map` `keys()` walk). Keep
   the legacy MC path in the file for continuity, but Leg D must call the exact path only.
2. **Leg D compiles `aux_consumption.mod` (28 equations), not `au_pac.mod` (410 endo).** A full
   `au_pac.mod` compile+solve is 10–15 s each; three regimes is ~60 s plus 3 MATLAB startups.
3. **The regime measurement is NOT in the gate.** `diag_pv_u_scale_regime.m` is an on-demand
   diagnostic. Run it after any belief regen, any `pv_u_gap` / `u_gap` / `phi_lfp` change, or any
   `beta_w` change — and record the result in the cache's REGIME NOTE. If it is ever wanted at commit
   time, put it behind `AUSPAC_LEGD_REGIME=1` defaulting to **0**, and budget ~60 s.

Optional further reduction, if the ~5 s ever matters: Leg A already runs 6 Dynare compiles from
`$AUXDIR` via `regen_hpac`. If one of them is `aux_consumption.mod`, the `+aux_consumption/` output
is already on disk and `diag_pv_u_scale` could be refactored to skip its own `dynare` call when the
generated files are newer than the `.mod`. **Not recommended** — it couples Leg D's correctness to
Leg A's side effects and to file mtimes, for a ~4 s saving. Left here only so it is not re-discovered.

---

## 5. Build order and acceptance

1. Upgrade `dynare/aux/diag_pv_u_scale.m`: add exact/Lyapunov path, `LAMBDA_EXACT = …` print, and
   `--cache` mode. Legacy `SCALE lambda=…` line preserved. **Accept:** prints
   `LAMBDA_EXACT = 0.09800361` and `corr 0.665915`; legacy line still prints; runs in ≤7 s.
2. Create `dynare/aux/kappa_w_lambda_cache.txt` from §2 verbatim. Add the `.gitignore` negation.
   **Accept:** `git check-ignore` no longer matches; `sed -n 's/^lambda_companion = \(...\);/\1/p'`
   returns `0.09800361`.
3. Create `dynare/aux/diag_pv_u_scale_regime.m` from §1.4. **Accept:** all nine MATCH6 /
   STATIONARY-ALL / ALL figures in §1.6 reproduce to ≥5 significant figures across the three regimes.
4. Add Leg D to `check_tier3_sync.sh` per §3.2 + report/notes lines. **Accept:** gate PASSes on the
   clean tree with `Leg D/D1 lambda PINNED` and `Leg D/D2 invariant OK` (gap 0.00431); total elapsed
   ≈ 22 s; `au_pac.mod` and `kappa_c_gn_regen.txt` still restored to committed bytes afterwards.
5. **Falsification test** (mandatory — the Tier-3 gate was falsification-tested on 2026-07-23 and
   Leg D must be too): transiently edit `lambda_companion` in the cache to `0.0975`, re-run, confirm
   D1 FAILs with the (a)/(b) message and the gate exits 1; restore the cache. Then transiently set
   it to `0.0900` (→ `kappa_w*lambda = 31.65`, 7.8% gap) and confirm **both** D1 and D2 FAIL.
   Record both in the session log.
6. Update `research/NEXT_STEPS_2026-07-25.md` and B13 §2.2.3/§5 with corrections C1–C4. B13's
   "+94% HYBRID" and the `(1-beta_w)/(1-beta_w*rho_u_gap)` closed form must be struck, not softened —
   they are refuted by measurement, and B13 has already been corrected once in the wrong direction.

## 6. Out of scope — do not do these

- **Do not change `kappa_w`.** It stays 351.7. The 0.43% D2 gap and the 8.8% estimator gap are both
  recorded for human adjudication, not acted on.
- **Do not touch** the insulated belief VAR, the imposed +1 PV restriction, the hand-rolled m=1 MCE
  recursion, or `beta_w = 0.98`.
- **Do not "fix" the non-decaying-`u_gap` shocks.** `eps_nt`, `eps_tot_perm`, `eps_y_nmk`, `eps_px`
  etc. leaving a permanent `u_gap` level is a separate finding surfaced by this measurement
  [stated: tail/peak ratios in §1.6]. Whether it is intended (permanent ToT / trend-employment
  shocks legitimately shifting the level) or a defect is **[assumed-absent]** — nothing in the repo
  addresses it. Log it as a new register item; do not chase it here.
- **Do not** run the regime measurement inside the commit-time gate by default.
- **Do not** implement B13's Leg C name or its single 0.1% threshold.
