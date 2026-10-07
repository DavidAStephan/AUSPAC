function u = pf_uref_auspac(a)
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
in2 = find(strcmp(M_.param_names, 'au_nlive'), 1); if ~isempty(in2), n20 = M_.params(in2); M_.params(in2) = 0; end
restorer = onCleanup(@() pf_uref_restore(ip, p0));
aref = a; aref.Xall = a.Xbase; aref.uref = zeros(N, 3);   % the exogenous is inert at au_pvu_live = 0; zeros stop any recursion
[ooR, dR] = pf_solve_ramp(N, aref, struct('tolmode', 'relative', 'auxinit', true));
assert(~isfield(dR, 'rampfail') && size(ooR.endo_simul, 2) >= a.mlP + N && dR.relres < 1e-10, ...
       'pf_uref_auspac: the drive-OFF reference solve failed (relres %.3e, %d columns for %d quarters) -- no reference, no forward wage PV', ...
       dR.relres, size(ooR.endo_simul, 2) - a.mlP - 1, N);
u = ooR.endo_simul(iu, a.mlP + (1:N)).';
idm = find(strcmp(M_.endo_names, 'AU_YHAT_NM_DEM'), 1); irw = find(strcmp(M_.endo_names, 'AU_RW_L'), 1); u = [u, ooR.endo_simul(idm, a.mlP + (1:N)).', ooR.endo_simul(irw, a.mlP + (1:N)).' + ooR.endo_simul(find(strcmp(M_.endo_names, 'AU_PROD_TR'), 1), a.mlP + (1:N)).'];
if ~isempty(in2), M_.params(in2) = n20; end
clear restorer
assert(M_.params(ip) == p0, 'pf_uref_auspac: au_pvu_live was not restored');
fprintf('pf_uref_auspac: reference AU_U_GAP over %d quarters, relres %.2e, Q1 %+.4f Q50 %+.4f Q%d %+.4f\n', N, dR.relres, u(1,1), u(min(50,N),1), N, u(N,1));
cacheKey = key; cacheVal = u;
end

function pf_uref_restore(ip, p0)
global M_
M_.params(ip) = p0;
end
