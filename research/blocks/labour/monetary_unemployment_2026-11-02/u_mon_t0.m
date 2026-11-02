% u_mon_t0 -- Tier 0 (R0, no model change, R402): why unemployment moves so little on the monetary shock.
% Arms eps_i, eps_c, eps_s. cf0 as it stands; cfW strips the real-wage leg (res_b_lhat); cfE strips pe_l_o + pe_l_hat (res_AU_L_MKT); cfH holds hours per head on the no-shock path (res_AU_H_GAP);
% cfP holds participation there (res_AU_LFP_GAP); cfX all four. Fixed points around one no-shock path; control: every strip with no shock changes nothing.
% Also dumps the history behind a data Okun slope. CWD = auspac/model, called by name. Writes u_mon_t0.csv and u_mon_hist.csv beside this file.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'u_mon_t0: CWD must be auspac/model');
here = '/Users/davidstephan/Documents/AUSPAC/research/blocks/labour/monetary_unemployment_2026-11-02';
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
par = @(n) M_.params(strcmp(M_.param_names, n));
P.cW = par('au_nlive')*par('au_n_mkt_w')*par('au_n_rw'); P.rh = par('au_rho_h')-par('au_lambda_h'); P.rp = par('au_rho_lfp');
fprintf('UMON PARAMS growth-neutrality %.6f\n', par('pac_l_component1_pac_growth_neutrality_correction'));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
g = @(s,n) s{n}(rs).data; run = @(X) auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
J = @(n) find(strcmp(exonB,n),1);
Jx = struct('B',J('res_b_lhat'),'L',J('res_AU_L_MKT'),'H',J('res_AU_H_GAP'),'P',J('res_AU_LFP_GAP')); assert(all(structfun(@(v) ~isempty(v), Jx)));
X = innov0B.data;
Xi = X; Xi(1,J('res_AU_I_GAP')) = Xi(1,J('res_AU_I_GAP'))+0.25; Xi(1,J('res_bs_i_gap')) = Xi(1,J('res_bs_i_gap'))+0.25;
Xc = X; Xc(1,J('res_AU_HH_COR')) = Xc(1,J('res_AU_HH_COR'))+0.018926841;
Xs = X; Xs(1,J('res_AU_S_GAP')) = Xs(1,J('res_AU_S_GAP'))-9.9057861; Xs(1,J('res_bs_s_gap')) = Xs(1,J('res_bs_s_gap'))-9.9057861;
Arms = {'eps_i',Xi; 'eps_c',Xc; 'eps_s',Xs; 'base',X};
Cases = {'cfW','W'; 'cfE','E'; 'cfH','H'; 'cfP','P'; 'cfX','WEHP'};
V = {'AU_YER','AU_Y_GAP','AU_U_GAP','AU_U','AU_N','AU_N_MKT','AU_N_M','AU_N_NMK','AU_N_AG','AU_N_LEVEL','AU_NSTAR_L','AU_NSTAR_MKT_L','AU_NSUP_L','AU_UBAR_EFF','AU_H_GAP','AU_H_STAR_GAP','AU_HRS_TR_L','AU_HMKT_REL_L','AU_LFP_GAP', ...
     'AU_L_MKT','AU_L_TARGET','AU_L_O','AU_L_HAT','AU_LSTAR_MKT_L','pe_l_o','pe_l_hat','AU_YHAT_NM_DEM','AU_RW_L','AU_DLN_L1','AU_DLN_L2','AU_DPOP_BAR','AU_Q_NM','AU_I_GAP'};
fid = fopen(fullfile(here,'u_mon_t0.csv'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'arm,case,q,%s\n', strjoin(V,','));
for a = 1:size(Arms,1)
    X0 = Arms{a,2}; s0 = run(X0); Cs = {'cf0',s0};
    for k = 1:size(Cases,1)
        [sk, it, chg] = strip_fp(X0, Cases{k,2}, run, g, sim0, Jx, P, T);
        fprintf('UMON %s %s passes %d change %.3e\n', Arms{a,1}, Cases{k,1}, it, chg);
        if strcmp(Arms{a,1},'base'), fprintf('UMON CONTROL %s max|dU| %.3e\n', Cases{k,1}, max(abs(g(sk,'AU_U_GAP')-g(sim0,'AU_U_GAP')))); end
        Cs(end+1,:) = {Cases{k,1}, sk}; %#ok<SAGROW>
    end
    for k = 1:size(Cs,1)
        D = zeros(T, numel(V));
        for i = 1:numel(V), D(:,i) = g(Cs{k,2}, V{i}); end
        for t = 1:T, fprintf(fid,'%s,%s,%d,%s\n', Arms{a,1}, Cs{k,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
    end
end
fprintf(fid,'# UMON: DONE\n');
Hv = {'AU_U','AU_U_GAP','AU_Y_GAP','AU_YER','AU_N','AU_N_MKT','AU_H_GAP','AU_L_MKT','AU_LFP_GAP'};
Hv = Hv(ismember(Hv, initB.name));
Dh = zeros(initB.nobs, numel(Hv)); for i = 1:numel(Hv), Dh(:,i) = initB{Hv{i}}.data; end
dd = strings(initB.nobs,1); for t = 1:initB.nobs, dd(t) = string(char(initB.dates(t))); end
fh = fopen(fullfile(here,'u_mon_hist.csv'),'w'); fprintf(fh,'date,%s\n', strjoin(Hv,','));
for t = 1:initB.nobs, fprintf(fh,'%s,%s\n', dd(t), strjoin(arrayfun(@(v) sprintf('%.17g',v), Dh(t,:), 'UniformOutput', false), ',')); end
fclose(fh);
fprintf('UMON: DONE\n');

function [s, it, chg] = strip_fp(X0, modes, run, g, sim0, Jx, P, T)
dv = @(s,n) g(s,n) - g(sim0,n); pe0 = g(sim0,'pe_l_o') + g(sim0,'pe_l_hat');
aB = zeros(T,1); aL = aB; aH = aB; aP = aB; Xk = X0; prev = zeros(4*T,1);
for it = 1:30
    s = run(Xk);
    if any(modes=='W'), d = dv(s,'AU_RW_L'); aB = -P.cW*[0; d(1:T-1)]; end
    if any(modes=='E'), aL = -(g(s,'pe_l_o') + g(s,'pe_l_hat') - pe0); end
    if any(modes=='H'), e = dv(s,'AU_H_GAP'); aH = aH - (e - P.rh*[0; e(1:T-1)]); end
    if any(modes=='P'), e = dv(s,'AU_LFP_GAP'); aP = aP - (e - P.rp*[0; e(1:T-1)]); end
    cur = [aB; aL; aH; aP]; chg = max(abs(cur-prev)); prev = cur;
    Xk = X0; Xk(1:T,Jx.B) = Xk(1:T,Jx.B)+aB; Xk(1:T,Jx.L) = Xk(1:T,Jx.L)+aL; Xk(1:T,Jx.H) = Xk(1:T,Jx.H)+aH; Xk(1:T,Jx.P) = Xk(1:T,Jx.P)+aP;
    if chg < 1e-9, break; end
end
s = run(Xk);
end
