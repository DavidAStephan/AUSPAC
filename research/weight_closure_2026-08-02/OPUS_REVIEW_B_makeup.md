# Make-up adversarial review of check_trend_consistency.m (Opus, 2026-08-03)

The original workstream-B math review died on an API server error mid-response; this
review was run standalone after the gate was implemented, before its first run. Verdict:
**REVISE — but no wrong numbers; the first run's output is valid and trustworthy.**
The first run subsequently PASSED (mechanical) with unit-root delta exactly +5 and zero
explosive roots.

## Issues (for the gate v2 edit — none invalidate the first run)

1. **[HIGH RISK, false-FAIL]** The THETA0 explosive assert uses `sum(ev > 1+1e-6)==0`; a
   defective λ=1 Jordan cluster of size m≥3 perturbs eigenvalues by ~δ^(1/m) (~1.2e-5 at
   m=3) and could FAIL spuriously. Traced chains suggest m≤2 (tilts are semisimple; all
   yhat_nm_dem level-readers sit behind ECs), and the first run did pass. Fix for v2:
   banded report (1e-6/1e-4/1e-2) + H=200 path-divergence test as the hard bar. If a
   future run FAILs here, check max|eig| at full precision + the paths BEFORE escalating.
2. **[BLOCKING for PATCH_C]** The cumulative statistic Σ_{t=0..200} yhat_nm_dem (BASE
   config, permanent eps_wdr) that PATCH_C gating conditions 0/2 require is NOT emitted —
   only THETA0 settled-levels. ~4-line fix: `cum = sum(Y(iv(1),:))*100` emitted on both
   configs. The THETA0 asymptote is a different, non-degenerate statistic — but it cannot
   satisfy the PATCH_C arbiter as defined.
3. **[MINOR]** nmk KX decomposition rows (ln_Q_nmk_dem / ln_QN_nmk) missing — the −0.0135
   nmk wedge goes undecomposed. Add a parallel KXN block.
4. **[MINOR]** KX rows are THETA0-only; SPEC §7 wants the BASE pair too (drop the c==2
   guard, tag config).
5. **[MINOR]** Stale line citation in report: theta_dem_nmk is at au_pac.mod:1797 (not
   :1785). Drop embedded line literals.
6. **[MINOR]** Three free self-checks available: (i) theta_dem appears only on lagged
   terms ⇒ R matrices bit-identical across configs, assert(isequal(R0,R1)); (ii)
   IRF(eps_gprod) ≡ IRF(eps_lambdaN_LR)+IRF(eps_wdr) at first order; (iii) wedge ≡
   yhat_nm_dem identically when kappa_mqc=0 off-shock.
7. **[MINOR, substantive coverage]** eps_y_nmk (permanent non-market potential, the most
   direct probe of the nmk closure wedge) and eps_y_ag are genuinely permanent but absent
   from the shock set AND from SPEC §3's exclusion table. Add to v2.
8. **[MINOR]** Report format: GATE line omits solved=/backward= fields; a non-backward run
   error()s before any report is written (evidence should survive a FAIL); idem/ipot
   lookups unguarded; `for v = 1:4` hardcoded; absent-shock rows skip the TREND line.

## Verified clean (do not re-review)

Override/restore discipline (try/catch correct, better than the spec's unworkable
onCleanup+global); all six shocks correctly classified permanent (laws of motion checked);
IRF math (T,R construction, indexing, unit-impulse convention) correct; asymptote/drift
statistics sound for one-time permanent shocks (caveat: interior roots >0.995 could read
SETTLED-WEDGE with bias > TOLA); eigenvalue delta correctly REPORTED not asserted, and the
expected +5 (2 severed cointegrations + 3 tilts) is right; all variable/param names live;
units doctrine respected (fraction-class ×100, labelled); SS-invariance holds; report
written before the assert.

Full review text: session transcript 2026-08-03 (agent a58e0d8, ~150k tokens of
verification). This file is the durable record.
