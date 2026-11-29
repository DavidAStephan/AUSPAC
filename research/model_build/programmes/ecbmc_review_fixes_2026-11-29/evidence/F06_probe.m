% F06_probe -- review 2026-11-29 F06: MCE, on the joint and the generator in THIS tree (CWD = auspac/model of the Tier D workspace).
% A trend-growth arm: labour efficiency AU_EFF_L grows +0.1 %/q faster for R quarters (announced, perfect foresight), then stays at the new level.
% Per PAC host, deviations from the model's own MCE no-shock path: trend growth, target growth, host growth, the forward expectation PE_MCE,
% the host-minus-target gap, and the growth-neutrality forcing F = (1 - sum L)*dTARGET - PE - c*dTREND(-1), the part of target growth that the
% error correction must supply through a standing gap (implied gap = -F/ec). F06_OFF=1 (read by the patched generator) = the record's model.
% Diagnostic, not scoreable. Token 'F06 PROBE: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'F06_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 100; R = 60; g = 0.001; tag = getenv('F06_TAG');
S0 = pf_exhibit_setup(T); mlP = S0.mlP; D0 = dates('1900Q1'); rs = D0:(D0+(T-1));
mk = @(oo) dseries(oo.endo_simul(:, mlP+(1:T))', D0, M_.endo_names);
b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
assert(d0.ok && d0.relres < 1e-10, 'F06_probe: the MCE no-shock path did not converge (relres %.2e)', d0.relres);
a = S0.a; a.ishk = find(strcmp(S0.xnames, 'AU_EFF_L')); assert(isscalar(a.ishk) && S0.a.x2p(a.ishk) > 0, 'F06_probe: AU_EFF_L is not a mapped exogenous');
a.shock = g; a.shape = min((1:T)', R);
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
fprintf('F06 PROBE %s | T=%d ramp %d q at %+.2f %%/q | no-shock relres %.1e | ramp ok=%d relres %.1e\n', tag, T, R, 100*g, d0.relres, d1.ok, d1.relres);
p0 = mk(oo0); p1 = mk(oo1);
pv = @(n) M_.params(strcmp(M_.param_names, n));
H = {'AU_HH_COR', 'au_ecm_pac_consumption', 'AU_HH_TARGET', 'AU_HH_OCOR_L', {'au_hh_cor_pac_L1'}
     'AU_IB_M',   'au_ecm_pac_mining',      'AU_IB_M_O',    'AU_ELS_L',     {'au_ib_m_pac_L1'}
     'AU_IB_NM',  'au_ecm_pac_binv',        'AU_IB_NM_TARGET', 'AU_IB_NM_O', {'au_ib_nm_pac_L1', 'au_ib_nm_pac_L2'}
     'AU_IH',     'au_ecm_pac_ih',          'AU_IH_TARGET', 'AU_IH_O',      {'au_ih_pac_L1'}
     'AU_L_MKT',  'au_ecm_pac_l',           'AU_L_TARGET',  'AU_L_O',       {'au_l_pac_L1', 'au_l_pac_L2', 'au_l_pac_L3'}
     'AU_PQ_NM',  'au_ecm_pac_pq',          'AU_PQ_TARGET', 'AU_PQ_O',      {'au_pq_pac_L1'}};
dv = @(n) p1.(n)(rs).data - p0.(n)(rs).data; dl = @(n) log(p1.(n)(rs).data) - log(p0.(n)(rs).data);
Q = [10 20 30 40 50 55 60 70 80 100]; beta = 0.98;
for k = 1:size(H, 1)
    h = H{k, 1}; ec = pv(H{k, 2}); sL = sum(cellfun(pv, H{k, 5})); gp = ['au_gn_mce_' lower(h(4:end))]; c = 0; if any(strcmp(M_.param_names, gp)), c = pv(gp); end
    cth = 1 - sL - ec/(1 - beta*(1 - ec));
    y = dl(h); tg = dv(H{k, 3}); tr = dv(H{k, 4}); pe = dv(['PE_MCE_' h]);
    dy = [y(1); diff(y)]; dtg = [tg(1); diff(tg)]; dtr = [tr(1); diff(tr)]; dtr1 = [0; dtr(1:end-1)];
    F = (1 - sL)*dtg - pe - c*dtr1;
    fprintf('F06 HOST %s %-10s ec %.4f sumL %.4f | c in the model %+.4f | c theory %+.4f | m=1 pass-through %.4f\n', tag, h, ec, sL, c, cth, ec/(1 - beta*(1 - ec)));
    for q = Q
        fprintf('F06 ROW %s %-10s Q%-3d dTREND %+8.4f dTARGET %+8.4f dHOST %+8.4f PE %+8.4f | gap(host-target) %+8.4f | forcing F %+8.4f implied gap %+8.4f  (all percent)\n', ...
            tag, h, q, 100*dtr(q), 100*dtg(q), 100*dy(q), 100*pe(q), 100*(y(q) - tg(q)), 100*F(q), -100*F(q)/ec);
    end
end
X = {'AU_YER', 'AU_HH_COR', 'AU_IB_NM', 'AU_IH', 'AU_L_MKT'};
for k = 1:numel(X), y = 100*dl(X{k}); fprintf('F06 LEVEL %s %-10s', tag, X{k}); fprintf(' Q%d %+.4f', [Q; y(Q)']); fprintf('\n'); end
U = {'AU_U_GAP', 'AU_PI_GAP', 'AU_I_GAP', 'AU_Y_GAP'};
for k = 1:numel(U), y = dv(U{k}); fprintf('F06 GAPV  %s %-10s', tag, U{k}); fprintf(' Q%d %+.5f', [Q; y(Q)']); fprintf('\n'); end
fprintf('F06 PROBE: DONE (%s)\n', tag);
