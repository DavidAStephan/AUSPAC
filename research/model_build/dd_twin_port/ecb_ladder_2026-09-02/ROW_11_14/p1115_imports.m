% p1115_imports -- ROW 11.15 M7: WHY does R0 eps_g/imports_pct read +0.3814 on base and -0.3939 on 11.14?
% class_table_probe.m takes the auspac's LARGEST-|x| extremum (tq = argmax|x|) and prints production's quarter, so the
% "sign flip" may be the negative later phase outgrowing the early positive hump. This probe (1) prints the R0 path's
% positive hump and negative trough, (2) decomposes the level response of AU_M into the addends of its own compiled
% equation (consumption_joint.mod, [name='AU_M'] and [name='AU_M_O']), each cumulated to a level contribution in %,
% with a closure check against dl(AU_M), and (3) splits diff(AU_IAD_L) into its weighted components.
% Impulse = the class table's own normalised eps_g impulse for this clone (IMP, passed in; read from its report).
% MEASUREMENT ONLY; scratch clone SCR; writes only its report.
assert(exist('SCR','var') == 1 && exist('LAB','var') == 1 && exist('IMP','var') == 1);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(sprintf('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_14/p1115_imports_report_%s.txt', LAB),'w');
rep = @(varargin) fprintf(fid, varargin{:});
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
sim0 = simul_backward_model(initB, T, innov0B);
rs = (lastB+1):(lastB+T);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_g'), 1));
[s1, ~] = shock_run_arm(sh, IMP, innov0B, exonB, initB, T, lastB);
P = @(nm) M_.params(strcmp(M_.param_names, nm));
% shock-minus-base of a series over rs and its lags (rsL = one quarter earlier, rsL2 = two)
rsL = (lastB):(lastB+T-1); rsL2 = (lastB-1):(lastB+T-2);
dv  = @(v, r) s1{v}(r).data - sim0{v}(r).data;
dlg = @(v, r) log(s1{v}(r).data) - log(sim0{v}(r).data);
rep('p1115_imports LAB=%s eps_g impulse %.9g\n', LAB, IMP);
[~, h] = system(sprintf('shasum %s | cut -c1-40', fullfile(root,'model','consumption_joint.mod'))); rep('consumption_joint.mod sha1 %s', h);

m = 100*dlg('AU_M', rs);
[hp, hq] = max(m(1:160)); [tr, tq] = min(m(1:160)); [~, aq] = max(abs(m));
rep('\n(1) R0 imports_pct path: hump %+.4f @Q%d | trough %+.4f @Q%d | argmax|x| %+.4f @Q%d (what the class table reads)\n', hp, hq, tr, tq, m(aq), aq);
rep('    Q1..Q24: %s\n', mat2str(m(1:24)', 3));

% (2) decomposition of diff(log AU_M), shock minus base, in log-fraction per quarter
ec = P('au_ecm_pac_m'); L1 = P('au_m_pac_L1'); mabs = P('au_m_abs'); gam = P('gamma_m_w'); chi = P('chi_m_cyc_w');
d_dlm   = dlg('AU_M', rs) - dlg('AU_M', rsL);                       % diff(log M) shock-minus-base
c_iad   = dv('AU_IAD_L', rs) - dv('AU_IAD_L', rsL);                  % diff(AU_IAD_L)
c_giad  = -dv('AU_G_IAD', rs);
c_ec_iad = ec*mabs*dv('AU_IAD_L', rsL);
c_ec_s   = ec*gam*dv('AU_S_GAP', rsL);
c_ec_y   = ec*chi*dv('AU_YHAT_NM_DEM', rsL2);
c_ec_mo_res = ec*(dv('AU_M_O', rsL) - mabs*dv('AU_IAD_L', rsL) - gam*dv('AU_S_GAP', rsL) - chi*dv('AU_YHAT_NM_DEM', rsL2));  % should be ~0
c_ec_m   = -ec*dlg('AU_M', rsL);
c_ar     = L1*(dlg('AU_M', rsL) - dlg('AU_M', rsL2));
parts = [c_iad, c_giad, c_ec_iad, c_ec_s, c_ec_y, c_ec_m, c_ar, c_ec_mo_res];
names = {'diff(IAD_L)','-G_IAD','EC*IAD_L','EC*gamma*S_GAP','EC*chi*YHAT_NM_DEM','-EC*logM','AR L1','EC M_O resid'};
closure = max(abs(sum(parts,2) - d_dlm));
rep('\n(2) level contributions to imports_pct (cumulated, %%), closure max|sum - diff(logM)| = %.3e\n', closure);
L = 100*cumsum(parts, 1);
qs = [2 4 6 8 10 12 15 20 30 40];
rep('    %-22s', 'addend'); rep('   Q%-6d', qs); rep('\n');
for j = 1:numel(names), rep('    %-22s', names{j}); rep('%+9.4f', L(qs, j)); rep('\n'); end
rep('    %-22s', 'SUM'); rep('%+9.4f', sum(L(qs,:),2)); rep('\n');
rep('    %-22s', 'dl(AU_M)'); rep('%+9.4f', m(qs)); rep('\n');

% (3) diff(IAD_L) components, levels in % (w * dlog X)
rep('\n(3) AU_IAD_L level components (w*dlog X, %%)\n');
comp = {'w_iad_c','AU_HH_COR'; 'w_iad_ibnm','AU_IB_NM'; 'w_iad_ibm','AU_IB_M'; 'w_iad_ih','AU_IH'; 'w_iad_g','AU_G'; 'w_iad_x','AU_X'; 'w_iad_ig','AU_IG'};
rep('    %-22s', 'component'); rep('   Q%-6d', qs); rep('\n');
for j = 1:size(comp,1)
    x = 100*P(comp{j,1})*dlg(comp{j,2}, rs);
    rep('    %-22s', sprintf('%s (w=%.3f)', comp{j,2}, P(comp{j,1}))); rep('%+9.4f', x(qs)); rep('\n');
end
x = 100*dv('AU_IAD_L', rs); rep('    %-22s', 'AU_IAD_L'); rep('%+9.4f', x(qs)); rep('\n');
x = 100*dv('AU_G_IAD', rs); rep('    %-22s', 'AU_G_IAD (x100)'); rep('%+9.4f', x(qs)); rep('\n');
x = 100*dv('AU_S_GAP', rs); rep('    %-22s', 'AU_S_GAP (x100)'); rep('%+9.4f', x(qs)); rep('\n');
fclose(fid); fprintf('done\n');
