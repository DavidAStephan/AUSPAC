function u = pf_uref_auspac(a)
% pf_uref_auspac -- ROW 10.2r (2026-09-15): the reference path the MCE wage-slack PV reads its slack against.
% The no-shock PF path of the CURRENT compiled model with the slack drive switched OFF (au_pvu_live = 0), on the UNSHOCKED
% exogenous matrix a.Xbase, at its full length. With the drive on, the PV term is identically zero along this path, so it is an
% exact solution of the drive-ON model as well: the no-shock solve reproduces it and a shocked solve's PV reads the shock's own
% unemployment deviation -- production's steady-state-centred object. Cached per (model name, params, Binit, Xbase).
% ⚠ CORRECTED 2026-09-21 (owed since §1.-479/§1.-480, paid with N2.2g's adoption, register §1.-496): "an exact solution of the drive-ON model
% as well" is FALSE AS MEASURED -- the two paths agree to 1.7e-07 pp early and diverge to -0.24 pp at the terminal, because this reference
% pins a DIFFERENT model (both drives off) at the SAME terminal quarter. It is a good reference in the interior and a poor one near T.
% ⚠ Since N2.2g is the DEFAULT, the wage-slack PV no longer reads column 1 (AU_U_GAP): AU_PV_U is a current lagged gap with no reference.
% Columns 2-3 (the employment target's output-gap and real-wage references) are still read. AUSPAC_WAGE_SLACK=pv restores column 1's reader.
% ⚖ ROW RV1.4 (2026-10-27, register §1.-1050, R359 provisional): MEASURED (evidence/rv1/rv1_tier0.txt): with au_pvu_live = 0 the ecbmc wage-slack
% term is off on this path too, and the reference differs from the drive-ON MCE no-shock path by up to 1.1e-3 (AU_Y_GAP) and 5.1e-3 (AU_RW_L)
% over Q1-160. It enters the shocked and the no-shock solves IDENTICALLY (an exogenous X_AU_*REF), so every published MCE deviation is
% unaffected by it; only the unpublished no-shock levels carry it. Kept by design (a fixed, drive-off reference), disclosed here.
% ROW 10.2m: three columns -- AU_U_GAP, AU_Y_GAP and AU_RW_L on the drive-OFF path (both drives off).
% ⭐ ROW N4.3 (2026-09-22, register 1.-519): column 2 is AU_Y_GAP. [superseded] AU_YHAT_NM_DEM -- the employment target's object moved to the
% output gap in the BASE at N1.13 and this reference (and build_joint_mce's mceform) were the last two places still on the demand accumulator.
% ⚠ Never computed from a.Xall: W3 injects a PERMANENT shock by editing a.Xall, and a reference on that would erase the channel.
global M_
persistent cacheKey cacheVal
assert(isfield(a, 'Xbase') && ~isempty(a.Xbase), 'pf_uref_auspac: a.Xbase missing -- build the map with pf_map_auspac');
ip = find(strcmp(M_.param_names, 'au_pvu_live'), 1);
iu = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1);
assert(~isempty(ip) && ~isempty(iu), 'pf_uref_auspac: au_pvu_live / AU_U_GAP not in the compiled model');
N = size(a.Xbase, 1);
urefMult0 = getenv('AUSPAC_UREF_MULT'); if isempty(urefMult0), urefMult0 = 1; else, urefMult0 = str2double(urefMult0); end   % ROW N2.2e: needed for the cache key below
md = java.security.MessageDigest.getInstance('SHA-1');
md.update(uint8(M_.fname)); md.update(typecast(double(M_.params(:)), 'uint8'));
md.update(typecast(double(a.Binit(:)), 'uint8')); md.update(typecast(double(a.Xbase(:)), 'uint8'));
md.update(typecast(double(urefMult0), 'uint8'));   % ROW N2.2e: m is part of the key, else m=2 returns a cached m=1 path
key = sprintf('%02x', typecast(md.digest(), 'uint8'));
if ~isempty(cacheKey) && strcmp(cacheKey, key), u = cacheVal; return; end
p0 = M_.params(ip);
M_.params(ip) = 0;
in2 = find(strcmp(M_.param_names, 'au_nlive'), 1); n20 = NaN; if ~isempty(in2), n20 = M_.params(in2); M_.params(in2) = 0; end   % ROW 10.2m: the live employment drive is OFF on the reference path too
% ROW EM (register §1.-1206): the exchange-rate integral and the NFA-wealth term are OFF on this path too. Its gap-form references come from
% the R0 pass, so on a forward path they integrate the regime gap without bound (EML1: this reference reached AU_U_GAP -6.12 pp at Q400).
% With them off it is the EM-off path pf_emref_attach makes exact for the EM-on model.
iem = find(ismember(M_.param_names, {'au_em_on', 'au_nfw_on', 'au_ru_on', 'au_frs_on'})); em0 = M_.params(iem); M_.params(iem) = 0;
restorer = onCleanup(@() pf_uref_restore(ip, p0, in2, n20, iem, em0));
% ⭐⭐⭐ ROW N2.2e (2026-09-19, register §1.-479/§1.-480): DECOUPLE THE REFERENCE'S HORIZON FROM THE SOLVE'S.
% MEASURED DEFECT: this reference is solved at N = size(a.Xbase,1) -- the SAME horizon as the main solve -- with
% au_pvu_live = 0 AND au_nlive = 0, so it pins a DIFFERENT MODEL at the SAME terminal quarter. The two paths then
% agree to 1.7e-07 pp early and diverge to -0.2377 pp at the terminal. The two-horizon test (§1.-480) showed the
% contamination is indexed to the TERMINAL, not the calendar quarter: T=200@Q200 and T=100@Q100 agree to 0.04 %.
% ⛔ AND THE HEADER COMMENT ABOVE ("an exact solution of the drive-ON model as well") IS FALSE AS MEASURED -- its
% "the PV term is identically zero along this path" argument covers au_pvu_live ONLY, not au_nlive.
% AUSPAC_UREF_MULT = m solves the reference on a base extended to m*N and returns its FIRST N quarters, so its
% terminal sits m*N away from the read point. DEFAULT 1 = today's behaviour exactly (byte-identical control).
% ⚠ The extension is LINEAR IN THE FINAL INCREMENT, never flat: a.Xbase is trend-ON by default, so holding the
% last row would kink every trending exogenous. A settled residual has a ~zero final increment and stays settled.
urefMult = getenv('AUSPAC_UREF_MULT');
if isempty(urefMult), urefMult = 1; else, urefMult = str2double(urefMult); end
assert(isscalar(urefMult) && urefMult >= 1 && urefMult == fix(urefMult), ...
       'pf_uref_auspac ROW N2.2e: AUSPAC_UREF_MULT must be an integer >= 1, got %g', urefMult);
Nsolve = urefMult * N;
if urefMult == 1
    Xref = a.Xbase;
else
    dX   = a.Xbase(end, :) - a.Xbase(end-1, :);
    ext  = a.Xbase(end, :) + (1:(Nsolve - N)).' * dX;
    Xref = [a.Xbase; ext];
    fprintf('pf_uref_auspac ROW N2.2e: reference solved at %d quarters (m=%d), first %d returned\n', Nsolve, urefMult, N);
end
aref = a; aref.Xall = Xref; aref.uref = zeros(Nsolve, 3);   % the exogenous is inert at au_pvu_live = 0; zeros stop any recursion
[ooR, dR] = pf_solve_ramp(Nsolve, aref, struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10));   % ROW N1.2b: rungs judged on the correctness wall the assert below applies anyway
% ⭐ ROW 10.2m-b (2026-09-16): a TRUNCATED reference ramp is finished, not refused, when it truncated AT A CORRECT RESIDUAL. MEASURED
% (battery L96A, pf_phase2_probe's trend-off seed): rampfail at rung 62 with relres 1.230e-14 -- a floor-level residual labelled NON-CONVERGED
% only because row 11.24's stall rule reads 1e-14. The floor is NOT raised; instead the row 7.4 fallback: grow the last solved rung to N and
% run pf_solve_pereq to its own fixed point from it, accepted on the unchanged 1e-10 correctness wall (asserted below).
if isfield(dR, 'rampfail') && isfinite(dR.relres) && dR.relres < 1e-10
    ncol = size(ooR.endo_simul, 2) - a.mlP - a.mldP;
    gR = pf_grow_continue(ooR.endo_simul, a.mlP, ncol, N, a.mldP);
    [ooR, dR] = pf_solve_pereq(Nsolve, aref, struct('tolmode', 'relative', 'auxinit', true, 'guess', gR, 'pereq', 0));
    fprintf('pf_uref_auspac: ramp truncated at rung %d on a correct residual; finished by pf_solve_pereq to N = %d (mode %s, relres %.2e)\n', ...
            ncol, N, dR.pereq_mode, dR.relres);
end
assert(~isfield(dR, 'rampfail') && size(ooR.endo_simul, 2) >= a.mlP + Nsolve && dR.relres < 1e-10, ...
       'pf_uref_auspac: the drive-OFF reference solve failed (relres %.3e, %d columns for %d quarters) -- no reference, no forward wage PV', ...
       dR.relres, size(ooR.endo_simul, 2) - a.mlP - 1, N);
u = ooR.endo_simul(iu, a.mlP + (1:N)).';
lrefnm = 'AU_Y_GAP'; ilrm = find(strcmp(M_.param_names, 'au_l_ref_m'), 1); if ~isempty(ilrm) && M_.params(ilrm) == 1, lrefnm = 'AU_YHAT_NM_DEM'; end   % REVIEW ROW 3.1 (register §1.-1169): the hours target's own gap object
idm = find(strcmp(M_.endo_names, lrefnm), 1); irw = find(strcmp(M_.endo_names, 'AU_RW_L'), 1);   % ROW N4.3: column 2 was AU_YHAT_NM_DEM
assert(~isempty(idm) && ~isempty(irw), 'pf_uref_auspac ROW N4.3: AU_Y_GAP / AU_RW_L not in the compiled model');
u = [u, ooR.endo_simul(idm, a.mlP + (1:N)).', ooR.endo_simul(irw, a.mlP + (1:N)).'];
clear restorer
assert(M_.params(ip) == p0, 'pf_uref_auspac: au_pvu_live was not restored');
fprintf('pf_uref_auspac: reference AU_U_GAP over %d quarters, relres %.2e, Q1 %+.4f Q50 %+.4f Q%d %+.4f; ROW N4.3 reference AU_Y_GAP Q1 %+.6f Q%d %+.6f (near zero on a rebased baseline, as intended)\n', ...
        N, dR.relres, u(1,1), u(min(50,N),1), N, u(N,1), u(1,2), N, u(N,2));
cacheKey = key; cacheVal = u;
end

function pf_uref_restore(ip, p0, in2, n20, iem, em0)
global M_
M_.params(ip) = p0;
if nargin >= 6 && ~isempty(iem), M_.params(iem) = em0; end   % ROW EM
if ~isempty(in2), M_.params(in2) = n20; end   % ROW 10.2m: restored on EVERY exit path, success or assert
end
