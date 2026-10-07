#!/usr/bin/env python3
"""ROW N1.6g (2026-09-21, register 1.-493): the R0/HY employment target reads the demand gap AGAINST ITS OWN NO-SHOCK PATH.
No model file changes. auspac_baseline (rebase mode, backward model loaded) runs ONE drive-off (au_nlive = 0) no-shock simulation,
and folds  -coef * DEMref(t-1)  into the EXISTING exogenous res_b_nhat, coef = au_nlive*au_n_mkt_w*au_n_hat_y/au_w_qn_nm READ from
M_.params. The MCE variant carries its OWN reference (X_AU_DEMREF, pf_uref_auspac), so pf_map_auspac UNDOES the offset when the compiled
model declares X_AU_DEMREF. Dry-run by default; --apply writes. Anchors asserted exactly once."""
import sys, os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root)
edits = []

# ---- 1. auspac_baseline: the offset, after innov0/init exist
p1 = os.path.join(R, 'auspac/parity/auspac_baseline.m')
old1 = """% THE RESOLVED DESCRIPTION (§1.-119). Built from the variables the body actually used, at the"""
new1 = """% ⭐ ROW N1.6g (2026-09-21, register §1.-493): THE DEMAND LEG OF THE EMPLOYMENT TARGET IS READ AGAINST ITS OWN NO-SHOCK PATH.
% MEASURED NEED (§1.-492): AU_YHAT_NM_DEM is a FIXED-WEIGHT growth accumulator with no error correction (au_theta_dem = 0, RULED §1.-220).
% On the no-shock path the composition of demand shifts (non-mining investment launches 14.5 % above its target), so the accumulator sits at
% +0.41 % at Q200 and still +0.28 % at Q400 while AU_Y_GAP is ~0 -- an INDEX-NUMBER drift, not a demand gap. Read raw by the N1.12 demand leg
% it holds the u-gap at -0.55 pp (Q20) / -0.15 pp (Q200), forces a constant offset (NADD) that is right only AT the calibration horizon, and
% is WRONG-SIGNED in MCE, whose target is already referenced (X_AU_DEMREF) and never saw the drift. Production needs none of this because its
% no-shock path is identically zero: reading the gap against the baseline IS what a gaps model does. The reference is the no-shock path of
% THIS model with the leg OFF (au_nlive = 0) -- with the offset in place the leg is identically zero along it, so it is an exact solution of
% the leg-ON model too (pf_uref_auspac's argument). It rides on the EXISTING exogenous res_b_nhat: NO model change. A shocked run reads the
% shock's own demand deviation -- byte-for-byte the N1.12 response, the leg being linear. AUSPAC_REBASE_DEMREF=0 switches it off (control).
global AUSPAC_DEMREF_OFFSET
AUSPAC_DEMREF_OFFSET = [];
if strcmp(res_carry, 'rebase') && ~strcmp(getenv('AUSPAC_REBASE_DEMREF'), '0') && M_.maximum_lead == 0
    inl = find(strcmp(M_.param_names, 'au_nlive'), 1); jnh = find(strcmp(exon, 'res_b_nhat'), 1);
    if ~isempty(inl) && M_.params(inl) ~= 0
        assert(~isempty(jnh), 'auspac_baseline ROW N1.6g: res_b_nhat is not an exogenous of the compiled model');
        pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
        dcoef = M_.params(inl)*pv('au_n_mkt_w')*pv('au_n_hat_y')/pv('au_w_qn_nm');   % READ, never typed: the leg's own coefficient
        nl0 = M_.params(inl); M_.params(inl) = 0; rstN = onCleanup(@() auspac_baseline_restore_param(inl, nl0));
        simref = simul_backward_model(init, T, innov0);
        clear rstN
        dref = simref{'AU_YHAT_NM_DEM'}(last:(last+T-1)).data;   % column t carries the reference at t-1 (t = 1: the launch value) -- the leg reads AU_YHAT_NM_DEM(-1)
        assert(numel(dref) == T && all(isfinite(dref)), 'auspac_baseline ROW N1.6g: the drive-off reference path is not finite over T');
        X0(:, jnh) = X0(:, jnh) - dcoef*dref;
        innov0 = dseries(X0, last+1, exon);
        AUSPAC_DEMREF_OFFSET = struct('exo', 'res_b_nhat', 'offset', -dcoef*dref, 'column', X0(:, jnh));
        fprintf('auspac_baseline ROW N1.6g: demand leg REFERENCED to the drive-off no-shock path (coef %.6f; AU_YHAT_NM_DEM ref Q1 %+.5f Q20 %+.5f Q%d %+.5f)\\n', ...
                dcoef, dref(1), dref(min(20,T)), T, dref(T));
    end
end

% THE RESOLVED DESCRIPTION (§1.-119). Built from the variables the body actually used, at the"""
edits.append((p1, old1, new1))
old1b = "    desc.qnm_dedrift_mode = qnmded;\nend\nend\n"
new1b = old1b + "\nfunction auspac_baseline_restore_param(ip, v)\nglobal M_\nM_.params(ip) = v;\nend\n"
edits.append((p1, old1b, new1b))

# ---- 2. pf_map_auspac: a model that carries its OWN demand reference must not get a second one
p2 = os.path.join(R, 'auspac/model/pf_map_auspac.m')
old2 = "a.Xall    = Xall;\n"
new2 = """% ROW N1.6g: auspac_baseline folds the R0/HY demand-leg reference into res_b_nhat. A model that declares X_AU_DEMREF (the MCE variant) reads
% its OWN reference (pf_uref_auspac), so the offset is UNDONE here -- once, at the single place every forward map is built. The stored column
% must equal THIS Xall's column exactly: a map built from any other baseline call is refused rather than silently mis-referenced.
global AUSPAC_DEMREF_OFFSET   % M_ is already global in this function
if ~isempty(AUSPAC_DEMREF_OFFSET) && any(strcmp(M_.exo_names, 'X_AU_DEMREF'))
    jof = find(strcmp(xnames, AUSPAC_DEMREF_OFFSET.exo), 1);
    assert(~isempty(jof) && isequal(size(Xall,1), numel(AUSPAC_DEMREF_OFFSET.column)) && isequal(Xall(:, jof), AUSPAC_DEMREF_OFFSET.column), ...
           'pf_map_auspac ROW N1.6g: this Xall did not come from the most recent auspac_baseline call -- the demand-leg offset cannot be undone safely');
    Xall(:, jof) = Xall(:, jof) - AUSPAC_DEMREF_OFFSET.offset;
    fprintf('pf_map_auspac ROW N1.6g: the model declares X_AU_DEMREF -- auspac_baseline''s demand-leg offset UNDONE (max |offset| %.3e)\\n', max(abs(AUSPAC_DEMREF_OFFSET.offset)));
end
a.Xall    = Xall;
"""
edits.append((p2, old2, new2))

for p, o, n in edits:
    s = open(p).read(); c = s.count(o); assert c == 1, (p, c, o[:60])
    if A.apply: open(p, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(p, R))
