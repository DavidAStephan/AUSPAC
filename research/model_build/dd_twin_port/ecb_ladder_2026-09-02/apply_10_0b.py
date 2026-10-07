#!/usr/bin/env python3
"""apply_10_0b.py -- ROW 10.0b (L82A's adjudicated fix): the UNANCHORED forward PV (AU_PV_YH) gets its OWN fixed point as terminal, solved.
L82A measured: 10.0's 0 pin fails PF wall W3e under a PERMANENT shock -- the auspac's output gap parks (W3d), AU_YH_RATIO(T) ~= 0, and the pin
is a terminal wedge (PE_MCE_AU_HH_COR terminal/peak 0.144 vs 6.5e-4). Fixed point of AU_PV_YH = (1-b)*AU_YH_RATIO + b*AU_PV_YH(+1) under a
constant driver is AU_PV_YH = AU_YH_RATIO, so AU_PV_YH(T+1) = AU_YH_RATIO(T) of the SOLVED path, iterated to 1e-14 inside pf_solve_auspac with
one explicit Newton step after each boundary update (a per-burst copy stalled at 2.9e-10 on the last-period equation, scale ~5e-2).
Anchored PVs (AU_PV_U, AU_PV_I_UIP) keep 10.0's 0 pin. Scratch-measured: 2T seed 6.6e-16, bounded. No-op in builds without a forward AU_PV_YH.
Usage: python3 apply_10_0b.py --root <root> [--apply]"""
import argparse, os, sys
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
P = os.path.join(os.path.abspath(A.root), 'auspac', 'model', 'pf_solve_auspac.m')
E = [
("oo = perfect_foresight_solver(M_, options_, oo);\n\n% ---- ROW 11.15 R1",
 """% ⭐ ROW 10.0b (2026-09-14): the UNANCHORED forward PV's terminal is its OWN fixed point, solved, not guessed. AU_PV_YH = (1-b)*AU_YH_RATIO
% + b*AU_PV_YH(+1) has fixed point AU_PV_YH = AU_YH_RATIO for a constant driver, so AU_PV_YH(T+1) = AU_YH_RATIO(T) of the SOLVED path --
% iterated to 1e-14 inside this call (the PESTAR device). MEASURED NEED (L82A): 10.0's 0 pin fails W3e under a permanent shock (the auspac's
% output gap parks, so AU_YH_RATIO(T) ~= 0 and the pin is a terminal wedge); a per-burst copy stalls at 2.9e-10. Anchored PVs keep the 0 pin.
iyhT = []; iyhD = [];
if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence)
    iyhT = find(strcmp(M_.endo_names(:), 'AU_PV_YH') & M_.lead_lag_incidence(end, :)' > 0);
    if ~isempty(iyhT), iyhD = find(strcmp(M_.endo_names(:), 'AU_YH_RATIO'), 1); end
end
ntermfp = 0;
for kfp = 1:(1 + 20*~isempty(iyhT))
if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end
oo = perfect_foresight_solver(M_, options_, oo);

% ---- ROW 11.15 R1"""),
("""        oo.deterministic_simulation.status = all(isfinite(resp)) && norm(resp, Inf) < options_.dynatol.f;
    end
end
d  = pf_resid_auspac(oo, Tn, a);""",
 """        oo.deterministic_simulation.status = all(isfinite(resp)) && norm(resp, Inf) < options_.dynatol.f;
    end
end
if isempty(iyhT) || ~polish, break; end   % ⛔ NEGATIVE CONTROLS (opt.maxit, no opt.polish) get ONE pass and NO extra step (L83A:
% an unconditional step here defeated the maxit-3 controls in pf_monetary_irf and pf_e2_e3 -- "the wall FIRES : false" -- and voided both)
% the boundary moved, so the LAST-PERIOD PV equation can sit below Dynare's absolute stopping rule yet above the relative wall (its scale
% is ~5e-2): one explicit Newton step on the stacked system after the terminal update, the R1 device, for every non-control solve.
if all(isfinite(oo.endo_simul(:)))
    yyp = oo.endo_simul(:, a.mlP+(1:Tn));
    [resp, Jp] = perfect_foresight_problem(yyp(:), oo.endo_simul(:, a.mlP), oo.endo_simul(:, a.mlP+Tn+1), ...
                     oo.exo_simul, M_.params, oo.steady_state, Tn, M_, options_);
    if all(isfinite(resp))
        oo.endo_simul(:, a.mlP+(1:Tn)) = yyp - reshape(Jp \\ resp, size(yyp));
    end
end
ntermfp = kfp;
if abs(oo.endo_simul(iyhD, end-1) - oo.endo_simul(iyhT, end)) <= 1e-14 * max(1, abs(oo.endo_simul(iyhD, end-1))), break; end
end
d  = pf_resid_auspac(oo, Tn, a);
d.termfp = ntermfp;"""),
]
s = open(P, encoding='utf-8').read(); n = 0
for a, b in E:
    if s.count(b) == 1: print('NOOP'); continue
    assert s.count(a) == 1, 'anchor count %d: %s' % (s.count(a), a[:50]); s = s.replace(a, b); n += 1; print('OK')
if A.apply: open(P, 'w', encoding='utf-8').write(s); print('APPLIED %d' % n)
else: print('DRY RUN %d' % n)
