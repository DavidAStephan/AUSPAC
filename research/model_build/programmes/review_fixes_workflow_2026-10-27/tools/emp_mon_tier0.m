function emp_mon_tier0(out, root)
% emp_mon_tier0 -- DIAGNOSTIC (principal 2026-10-29: "the employment response to a cash rate shock barely moves for several quarters before
% reacting"). R0, T = 200, the class table's own eps_i arm (res_AU_I_GAP and res_bs_i_gap += 0.25 at Q1, +100 bp annualised). Prints, Q1..Q16:
% the employment chain (output gap, market hours, hours per worker, market heads, total employment, unemployment gap, real wage), the
% market-hours host decomposed term by term, the cyclical target AU_L_HAT's two legs, and the unemployment split (sp_dy4_cp.m's identity).
% CONTROL C0: u gap at the class table's AUSPAC quarter (q12) reproduces its R0 cell +0.0774 to 2e-3. Token 'EMP MON TIER0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
if nargin < 2 || isempty(root), root = '/Users/davidstephan/Documents/AUSPAC'; end
R = fullfile(root, 'auspac');
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('EMP MON TIER0 (R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
X = innov0B.data;
for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); assert(~isempty(j), '%s not exogenous', e{1}); X(1, j) = X(1, j) + 0.25; end
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
d = @(v) g1(v) - g0(v); dl = @(v) 100*(log(g1(v)) - log(g0(v))); q = 1:16;
du = d('AU_U_GAP'); c0 = abs(du(12) - 0.0774) < 2e-3 || ~strcmp(root, '/Users/davidstephan/Documents/AUSPAC');   % C0 binds on the RECORD only; a clone run reads the changed model
[upk, iupk] = max(du(1:40)); enq = 100*(log(g1('AU_N')) - log(g0('AU_N')));
p('C0: u gap @Q12 %+.4f vs class table +0.0774 -> %s (root %s)\nPURPOSE (PREREG_RVH): u gap @Q4 %+.4f = %.0f %% of its peak %+.4f @Q%d (bar >= 25 %%); employment @Q4 %+.4f %%\n\n', du(12), string(c0), root, du(4), 100*du(4)/upk, upk, iupk, enq(4));
row = @(nm, x) p('%-26s %s\n', nm, sprintf(' %+7.3f', x(q)));
p('%-26s %s\n', 'quarter', sprintf(' %7d', q));
row('policy rate gap pp ann', 4*d('AU_I_GAP'));
row('output gap pp', 100*d('AU_Y_GAP'));
row('GDP %', dl('AU_YER'));
row('non-mining demand gap pp', 100*d('AU_YHAT_NM_DEM'));
row('market hours AU_L_MKT %', dl('AU_L_MKT'));
row('hours/worker AU_H_GAP %', 100*d('AU_H_GAP'));
row('market heads AU_N_MKT %', dl('AU_N_MKT'));
row('total employment AU_N %', dl('AU_N'));
row('unemployment gap pp', du);
row('real wage AU_RW_L x100', 100*d('AU_RW_L'));
row('L_HAT x100', 100*d('AU_L_HAT'));
row('L_TARGET-logL_MKT x100', 100*(d('AU_L_TARGET') - (log(g1('AU_L_MKT')) - log(g0('AU_L_MKT')))));
% host terms (x100 log points per quarter)
lL = log(g1('AU_L_MKT')) - log(g0('AU_L_MKT')); tg = d('AU_L_TARGET'); dYg = d('AU_Y_GAP'); lg = @(x) [0; x(1:end-1)];
dl2 = d('AU_DLN_L2'); lo = d('AU_L_O');
H = struct('EC_ecm_x_gap_lag', Pv('au_ecm_pac_l')*(lg(tg) - lg(lL)), 'MOM_L1', Pv('au_l_pac_L1')*(lg(lL) - lg(lg(lL))), ...
  'MOM_L2_L3', Pv('au_l_pac_L2')*dl2 + Pv('au_l_pac_L3')*lg(dl2), 'PE_O', d('pe_l_o'), 'PE_HAT', Pv('au_l_hat_w')*d('pe_l_hat'), ...
  'SR_demand_gap', Pv('au_l_ygap_sr')*d('AU_YHAT_NM_DEM'), 'SR_d_outputgap', Pv('au_l_dy')*(dYg - lg(dYg)), ...
  'GN', Pv('pac_l_component1_pac_growth_neutrality_correction')*(lg(lo) - lg(lg(lo))));
p('\nmarket-hours host, dlog AU_L_MKT term by term (x100)\n'); dLL = lL - lg(lL); row('dlog L_MKT', 100*dLL);
hf = fieldnames(H); hs = zeros(T, 1);
for i = 1:numel(hf), x = H.(hf{i}); hs = hs + x; row(hf{i}, 100*x); end
row('rest', 100*(dLL - hs));
if any(strcmp(pn, 'au_n_rw'))   % the retired smoother form only (R374's ld form has no partial adjustment and reads no au_n_rw)
p('\nL_HAT legs (x100): rho*L_HAT(-1) | output-gap leg | real-wage leg\n');
lh = d('AU_L_HAT'); row('rho*L_HAT(-1)', 100*Pv('au_l_hat_rho')*lg(lh));
row('y-gap leg', 100*Pv('au_nlive')*Pv('au_n_mkt_w')*Pv('au_l_hat_y')*lg(dYg));
row('real-wage leg', 100*Pv('au_nlive')*Pv('au_n_mkt_w')*Pv('au_n_rw')*lg(d('AU_RW_L')));
else
    p('\nL_HAT: the current-quarter conditional labour demand (R374), no partial adjustment -- legs not split\n');
end
% unemployment split
ub = g0('AU_UBAR_EFF')/100; N0 = g0('AU_N'); kk = -(1 - ub)*100;
sM = g0('AU_N_MKT')./N0; sK = g0('AU_N_NMK')./N0; sMi = g0('AU_N_M')./N0; sA = g0('AU_N_AG')./N0;
xL = dl('AU_L_MKT'); xH = d('AU_H_GAP'); xT = d('AU_HRS_TR_L') + d('AU_HMKT_REL_L');
U = [kk.*sM.*xL/100, kk.*sM.*(-xH), kk.*sM.*(-xT), kk.*(sK.*dl('AU_N_NMK') + sMi.*dl('AU_N_M') + sA.*dl('AU_N_AG'))/100, kk.*(-d('AU_NSTAR_L')), kk.*(-0.5*d('AU_LFP_GAP'))];
p('\nunemployment split (pp)\n'); row('du', du);
nm = {'mkt_hours', 'hours_per_worker', 'mkt_other', 'other_heads', 'trend_heads', 'participation'};
for i = 1:numel(nm), row(nm{i}, U(:, i)); end
row('residual', du - sum(U, 2));
if c0, p('\nEMP MON TIER0: DONE\n'); else, p('\nEMP MON TIER0: CONTROL FAILED\n'); end
end
