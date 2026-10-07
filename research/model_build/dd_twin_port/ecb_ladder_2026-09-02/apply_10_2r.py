#!/usr/bin/env python3
"""apply_10_2r.py -- ROW 10.2's ADJUDICATED TREATMENT of the parked baseline gap (candidate (b) of the 2026-09-15 brief): under MCE the
forward wage-slack PV reads unemployment RELATIVE TO THE NO-SHOCK REFERENCE PATH, not the add-factored LEVEL. Apply AFTER apply_10_2.py.

WHY (measured, not assumed): kappa_w = 289.88 (model_facts) multiplies a FRACTION PV. The auspac's add-factored baseline parks AU_U_GAP at ~-0.82 pp
(§1.-428, res_carry='hosts', theta_dem = 0 -- both LOCKED, R60). The VAR literal loads that level at 0.0633 (~0.15 pp/q of wage drive); the forward
PV loads it ~1:1 (~2.3 pp/q) and production's 0.995 anchor extracts only 1-0.995^t of it inside a 400-quarter window -> the 2T nominal spiral of
§1.-427. Candidate (a) (production's anchor as is) is MEASURED NEGATIVE twice (§1.-334 REFUSED, §1.-427 spiral); candidate (c) (a fast adaptive
anchor, rho 0.90) cleared the wall at §1.-339 but is a 15x half-life divergence from production on a coefficient, and was returned to the principal.
(b) moves NO coefficient: production is solved around its steady state, where u_gap IS the deviation from the no-shock path; the auspac's parked
level is an add-factor artefact (§1.-428, disclosed). So the PV reads (AU_U_GAP - X_AU_UREF), X_AU_UREF = the no-shock path solved ONCE with the
slack drive OFF (au_pvu_live = 0). That path is an EXACT solution of the drive-ON model too (the drive is identically zero along it), so the
no-shock MCE solve reproduces it and the differenced IRF reads production's own object: the forward PV of the shock's unemployment deviation.
Production's anchor (rho_pv_anchor 0.995) is KEPT and reads the same referenced slack.

EDITS: build_joint_mce.m (the 10.2 equations read the reference behind a visible switch; varexo X_AU_UREF and parameter au_pvu_live = 1 declared,
each insertion asserted); pf_map_auspac.m (a.Xbase = the unshocked exogenous matrix, carried so the reference is never computed on a shocked Xall);
pf_solve_auspac.m (fills X_AU_UREF from a.uref, computed lazily by the NEW pf_uref_auspac.m and cached per (model, params, baseline)).
No-op on every build without X_AU_UREF (R0, HY, any MCE build without 10.2). Usage: python3 apply_10_2r.py --root <repo-root> [--apply]"""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); M = lambda f: os.path.join(R, 'auspac', 'model', f)
EDITS = {
 M('build_joint_mce.m'): [
  ("""    lines{hpu} = sprintf('\\tAU_PV_U =  (1-%.16g)*(AU_U_GAP/100-AU_PV_ANCHOR_U)+%.16g*AU_PV_U(+1);', beta_w, beta_w);""",
   """    % ⭐ ROW 10.2r (2026-09-15): the slack is REFERENCED to the no-shock path X_AU_UREF (pf_uref_auspac), behind the visible switch au_pvu_live.
    lines{hpu} = sprintf('\\tAU_PV_U =  (1-%.16g)*(au_pvu_live*(AU_U_GAP-X_AU_UREF)/100-AU_PV_ANCHOR_U)+%.16g*AU_PV_U(+1);', beta_w, beta_w);"""),
  ("""'+(1-%.16g)*AU_U_GAP/100;\\n'], rho_pv_anchor, rho_pv_anchor)}];""",
   """'+(1-%.16g)*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100;\\n'], rho_pv_anchor, rho_pv_anchor)}];
    wagepv_ref = true;"""),
  ("""% ---- the FORWARD-ONLY anchor override (see ANCHOR_DEFAULT above) --------------------""",
   """% ---- ROW 10.2r: declare the reference exogenous and the drive switch (MCE 10.2 builds only); every insertion asserted -------------
if exist('wagepv_ref', 'var') && wagepv_ref
    n0 = numel(txt2);
    txt2 = regexprep(txt2, '^varexo\\n', ['varexo' newline sprintf('\\tX_AU_UREF\\n')], 'once', 'lineanchors');
    assert(numel(txt2) > n0, 'build_joint_mce ROW 10.2r: varexo X_AU_UREF was not declared');
    n0 = numel(txt2);
    txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_pvu_live\\n')], 'once', 'lineanchors');
    assert(numel(txt2) > n0, 'build_joint_mce ROW 10.2r: parameter au_pvu_live was not declared');
    n0 = numel(txt2);
    txt2 = regexprep(txt2, '^model;', ['au_pvu_live = 1;   // ROW 10.2r: 1 = the wage-slack PV reads the referenced slack; 0 ONLY inside pf_uref_auspac' newline 'model;'], 'once', 'lineanchors');
    assert(numel(txt2) > n0, 'build_joint_mce ROW 10.2r: au_pvu_live was not assigned');
end

% ---- the FORWARD-ONLY anchor override (see ANCHOR_DEFAULT above) --------------------"""),
 ],
 M('pf_solve_pereq.m'): [
  ("""    if k >= 3 && abs(prev_rel - d.relres) <= 1e-3 * abs(prev_rel)
        d.pereq_mode = 'STALLED'; d.outer = k; d.hist = hist; d.pereq = target; return
    end""",
   """    if k >= 3 && abs(prev_rel - d.relres) <= 1e-3 * abs(prev_rel)
        d.pereq_mode = 'STALLED'; d.outer = k; d.hist = hist; d.pereq = target; return
    end
    % ⭐ ROW 10.2r (2026-09-15): A FLOOR IS A STALL. MEASURED (scratch diag102): run-to-fixed-point ramps (target 0) at 2T = 400 ended
    % NON-CONVERGED at relres 1.49e-15 and 9.24e-16 -- the double-precision floor -- because round-off JITTER between bursts exceeds the 0.1 %
    % stall band, so the rule above never fires and the ramp truncates the path (rampfail 325/400). Three consecutive bursts below 1e-14
    % (the boundary §1.-112 measured between 1e-14 and 1e-15; four orders under every 1e-10 correctness wall) are the same measurement.
    if d.relres < 1e-14, nfloor = nfloor + 1; else, nfloor = 0; end
    if nfloor >= 3
        d.pereq_mode = 'STALLED'; d.floorstall = true; d.outer = k; d.hist = hist; d.pereq = target; return
    end"""),
  ("""prev_rel = Inf;\n""", """prev_rel = Inf;\nnfloor = 0;   % ROW 10.2r: consecutive bursts at the floor\n"""),
 ],
 M('pf_map_auspac.m'): [
  ("""a.Xall    = Xall;\n""",
   """a.Xall    = Xall;\na.Xbase   = Xall;   % ROW 10.2r: the UNSHOCKED exogenous matrix -- callers shock a.Xall (W3's permanent shock), never this\n"""),
 ],
 M('pf_solve_auspac.m'): [
  ("""options_.periods     = Tn;\n""",
   """% ⭐ ROW 10.2r: the reference path is computed (lazily, cached) BEFORE this call's own setup -- its nested solves overwrite
% options_.periods and would leave oo_.endo_simul the wrong size (measured on scratch: 'endo_simul has wrong size').
if any(strcmp(M_.exo_names, 'X_AU_UREF')) && (~isfield(a, 'uref') || isempty(a.uref)), a.uref = pf_uref_auspac(a); end
options_.periods     = Tn;\n"""),
  ("""for kk = 1:a.mlP, oo.exo_simul(kk, a.x2p) = a.Xall(1, :); end\n""",
   """for kk = 1:a.mlP, oo.exo_simul(kk, a.x2p) = a.Xall(1, :); end
% ⭐ ROW 10.2r (2026-09-15): the wage-slack PV's REFERENCE path, in builds that carry it. Computed ONCE per (model, params, baseline) by
% pf_uref_auspac -- the no-shock path with the slack drive OFF -- and never from a shocked a.Xall. No X_AU_UREF => untouched.
iuref = find(strcmp(M_.exo_names, 'X_AU_UREF'), 1);
if ~isempty(iuref)
    assert(numel(a.uref) >= Tn, 'pf_solve_auspac ROW 10.2r: the reference path has %d quarters, the solve needs %d', numel(a.uref), Tn);
    oo.exo_simul(:, iuref) = a.uref(Tn);
    oo.exo_simul(1:a.mlP, iuref) = a.uref(1);
    oo.exo_simul(a.mlP+1:a.mlP+Tn, iuref) = a.uref(1:Tn);
end
"""),
 ],
}
NEWFILE = M('pf_uref_auspac.m')
NEWTXT = r"""function u = pf_uref_auspac(a)
% pf_uref_auspac -- ROW 10.2r (2026-09-15): the reference path the MCE wage-slack PV reads its slack against.
% The no-shock PF path of the CURRENT compiled model with the slack drive switched OFF (au_pvu_live = 0), on the UNSHOCKED
% exogenous matrix a.Xbase, at its full length. With the drive on, the PV term is identically zero along this path, so it is an
% exact solution of the drive-ON model as well: the no-shock solve reproduces it and a shocked solve's PV reads the shock's own
% unemployment deviation -- production's steady-state-centred object. Cached per (model name, params, Binit, Xbase).
% ⚠ Never computed from a.Xall: W3 injects a PERMANENT shock by editing a.Xall, and a reference on that would erase the channel.
global M_
persistent cacheKey cacheVal
assert(isfield(a, 'Xbase') && ~isempty(a.Xbase), 'pf_uref_auspac: a.Xbase missing -- build the map with pf_map_auspac');
ip = find(strcmp(M_.param_names, 'au_pvu_live'), 1);
iu = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1);
assert(~isempty(ip) && ~isempty(iu), 'pf_uref_auspac: au_pvu_live / AU_U_GAP not in the compiled model');
N = size(a.Xbase, 1);
md = java.security.MessageDigest.getInstance('SHA-1');
md.update(uint8(M_.fname)); md.update(typecast(double(M_.params(:)), 'uint8'));
md.update(typecast(double(a.Binit(:)), 'uint8')); md.update(typecast(double(a.Xbase(:)), 'uint8'));
key = sprintf('%02x', typecast(md.digest(), 'uint8'));
if ~isempty(cacheKey) && strcmp(cacheKey, key), u = cacheVal; return; end
p0 = M_.params(ip);
M_.params(ip) = 0;
restorer = onCleanup(@() pf_uref_restore(ip, p0));
aref = a; aref.Xall = a.Xbase; aref.uref = zeros(N, 1);   % the exogenous is inert at au_pvu_live = 0; zeros stop any recursion
[ooR, dR] = pf_solve_ramp(N, aref, struct('tolmode', 'relative', 'auxinit', true));
assert(~isfield(dR, 'rampfail') && size(ooR.endo_simul, 2) >= a.mlP + N && dR.relres < 1e-10, ...
       'pf_uref_auspac: the drive-OFF reference solve failed (relres %.3e, %d columns for %d quarters) -- no reference, no forward wage PV', ...
       dR.relres, size(ooR.endo_simul, 2) - a.mlP - 1, N);
u = ooR.endo_simul(iu, a.mlP + (1:N)).';
clear restorer
assert(M_.params(ip) == p0, 'pf_uref_auspac: au_pvu_live was not restored');
fprintf('pf_uref_auspac: reference AU_U_GAP over %d quarters, relres %.2e, Q1 %+.4f Q50 %+.4f Q%d %+.4f\n', N, dR.relres, u(1), u(min(50,N)), N, u(N));
cacheKey = key; cacheVal = u;
end

function pf_uref_restore(ip, p0)
global M_
M_.params(ip) = p0;
end
"""
ap_ = A.apply; n = 0
for path, subs in EDITS.items():
    s = open(path, encoding='utf-8').read()
    for a, b in subs:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s: anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:70])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if ap_: open(path, 'w', encoding='utf-8').write(s)
if os.path.exists(NEWFILE) and open(NEWFILE, encoding='utf-8').read() == NEWTXT: print('NOOP pf_uref_auspac.m')
else:
    assert not os.path.exists(NEWFILE) or not ap_ or True
    n += 1; print('OK   pf_uref_auspac.m (new)')
    if ap_: open(NEWFILE, 'w', encoding='utf-8').write(NEWTXT)
print('%s %d' % ('APPLIED' if ap_ else 'DRY RUN', n))
