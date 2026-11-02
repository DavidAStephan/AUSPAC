% cp_t0 -- Tier 0 (R0, no model change, R402 step 2): do the consumer-price laws' belief reads carry the market margin on the belief arm? See PREREG.md.
% cf0 as it stands; cfC the consumption deflator's two gap terms on the target (res_AU_PI_C, offset in res_AU_PI_AU_CORE); cfR rent on the target (res_AU_PI_AU_RENT); cfA both.
% CWD = auspac/model, called by name. Writes cp_t0.csv in evidence/ beside this file.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'cp_t0: CWD must be auspac/model');
here = '/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/consumer_target_test_2026-11-02';
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
par = @(n) M_.params(strcmp(M_.param_names, n));
P.w = par('au_pc_en') + par('au_pc_food'); P.rho = par('au_pc_rho');
fprintf('CP PARAMS pc_en %.5f pc_food %.5f rho %.5f rent %.5f\n', par('au_pc_en'), par('au_pc_food'), P.rho, par('au_cpi_w_rent'));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
g = @(s,n) s{n}(rs).data; run = @(X) auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
J = @(n) find(strcmp(exonB,n),1);
Jx = struct('C',J('res_AU_PI_C'),'K',J('res_AU_PI_AU_CORE'),'R',J('res_AU_PI_AU_RENT'),'D',J('AU_PADJ_DW')); assert(all(structfun(@(v) ~isempty(v), Jx)));
X = innov0B.data;
sh = @(names,vals) addshock(X, cellfun(J,names,'UniformOutput',false), vals);
jT = J('AU_PITAR_DEV'); assert(~isempty(jT)); P.jT = jT;
Arms = {'eps_pibar',sh({'res_AU_PIBAR'},0.25); 'eps_i',sh({'res_AU_I_GAP','res_bs_i_gap'},[0.25 0.25]); 'eps_c',sh({'res_AU_HH_COR'},0.018926841); 'eps_s',sh({'res_AU_S_GAP','res_bs_s_gap'},[-9.9057861 -9.9057861]); 'eps_tot',sh({'res_AU_PCOM_BAR'},0.1); 'eps_pQ',sh({'res_AU_PQ_NM'},0.01); 'base',X};
Xp = X; Xp(1:T,jT) = Xp(1:T,jT) + 0.25; Arms(end+1,:) = {'eps_pibar_perm',Xp}; P.tar0 = X(1:T,jT);
Cases = {'cfC','C'; 'cfR','R'; 'cfA','CR'; 'cfD','D'; 'cfDR','DR'; 'cfDA','DCR'};
V = {'AU_VN_DW','AU_Q_DW','AU_VN_NMK','AU_VN_M','AU_VN_AG','AU_HH_DIR','AU_YER','AU_Y_GAP','AU_U_GAP','AU_MARGIN_NM','AU_VN_NM','AU_VN_NM_H','AU_YEN','AU_PIBAR','AU_P_STAR_L','AU_PI_AU','AU_PI_AU_CORE','AU_PI_AU_RENT','AU_PI_AU_EN','AU_PI_AU_FOOD','AU_PI_C','AU_PQ_NM','AU_P_QNM_L','AU_P_C_L','AU_P_IB_L','AU_P_IH_L','AU_P_X_L','AU_P_M_L','AU_P_QG_L','AU_PADJ_C','AU_PADJ_NM','AU_EN_C','AU_EN_IB','AU_EN_IH','AU_EN_G','AU_EN_IG','AU_EN_X','AU_EN_M','AU_HH_COR','AU_I_GAP','AU_W','AU_RW_L','AU_PI_GAP'};
fid = fopen(fullfile(here,'evidence','cp_t0.csv'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'arm,case,q,%s\n', strjoin(V,','));
for a = 1:size(Arms,1)
    X0 = Arms{a,2}; Cs = {'cf0',run(X0)};
    for k = 1:size(Cases,1)
        [sk, it, chg] = strip_fp(X0, Cases{k,2}, run, g, sim0, Jx, P, T);
        fprintf('CP %s %s passes %d change %.3e\n', Arms{a,1}, Cases{k,1}, it, chg);
        if strcmp(Arms{a,1},'base'), fprintf('CP CONTROL C0 %s max|dGDP| %.3e\n', Cases{k,1}, max(abs(g(sk,'AU_YER')-g(sim0,'AU_YER')))); end
        Cs(end+1,:) = {Cases{k,1}, sk}; %#ok<SAGROW>
    end
    for k = 1:size(Cs,1)
        D = zeros(T, numel(V));
        for i = 1:numel(V), D(:,i) = g(Cs{k,2}, V{i}); end
        for t = 1:T, fprintf(fid,'%s,%s,%d,%s\n', Arms{a,1}, Cs{k,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
    end
end
fprintf(fid,'# CP: DONE\n'); fprintf('CP: DONE\n');

function Y = addshock(X, js, vals)
Y = X; for i = 1:numel(js), assert(~isempty(js{i}),'cp_t0: a shock is not exogenous'); Y(1,js{i}) = Y(1,js{i}) + vals(i); end
end
function [s, it, chg] = strip_fp(X0, modes, run, g, sim0, Jx, P, T)
B0 = g(sim0,'AU_PIBAR') - P.tar0; tar = X0(1:T,P.jT);
aC = zeros(T,1); aK = aC; aR = aC; aD = aC; Xk = X0; prev = zeros(4*T,1); st0 = g(sim0,'AU_P_STAR_L');
for it = 1:20
    s = run(Xk); B = (g(s,'AU_PIBAR') - tar) - B0;
    if any(modes=='C'), term = P.w*(B - P.rho*[0; B(1:T-1)]); aC = term; aK = -term; end
    if any(modes=='R'), aR = -B; end
    if any(modes=='D'), aD = -(g(s,'AU_P_STAR_L') - st0); end
    cur = [aC; aK; aR; aD]; chg = max(abs(cur-prev)); prev = cur;
    Xk = X0; Xk(1:T,Jx.C) = Xk(1:T,Jx.C)+aC; Xk(1:T,Jx.K) = Xk(1:T,Jx.K)+aK; Xk(1:T,Jx.R) = Xk(1:T,Jx.R)+aR; Xk(1:T,Jx.D) = Xk(1:T,Jx.D)+aD;
    if chg < 1e-9, break; end
end
s = run(Xk);
end
