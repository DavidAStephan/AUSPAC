% oil_strip -- Tier 0 (R0, no model change): how much of the fuel shock's small consumption response is the target not reading the level of real
% income? Replays the comparator's dumped arms (every exogenous path, the rule-off parameters) and adds a target leg w*AU_YH_INC_AGG outside the PAC
% expectation, as R383 built it. A target leg w*X_t reaches the host as ec*w*X_{t-1}, so the leg goes in through res_AU_HH_COR on a fixed point.
% Cases w = 0 (control C0: must reproduce the dump), 0.266 (R383's estimate ex-2020-21), 0.5, 1.
% CWD = auspac/model, called by name. Writes oil_strip.csv in evidence/.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'oil_strip: CWD must be auspac/model');
here = '/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/oil_real_income_2026-11-02';
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, exon, last] = auspac_baseline(T);
ec = M_.params(strcmp(M_.param_names,'au_ecm_pac_consumption')); jR = find(strcmp(exon,'res_AU_HH_COR'),1); assert(~isempty(jR));
rs = (last+1):(last+T);
Arms = {'oil_10pct_8q_ruleoff_neerw', {'au_taylor_rho','au_taylor_pi_r','au_taylor_u_r'}; 'oil_10pct_sustained_fxfix_neerw', {}};
V = {'AU_HH_COR','AU_YER','AU_U_GAP','AU_M','AU_IB','AU_IH','AU_YH_INC_AGG','AU_PI_AU','AU_Y_GAP','AU_E_L'};
fid = fopen(fullfile(here,'evidence','oil_strip.csv'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'arm,w,q,%s\n', strjoin(V,','));
P0 = M_.params;
for a = 1:size(Arms,1)
    id = Arms{a,1}; M_.params = P0;
    for k = 1:numel(Arms{a,2}), M_.params(strcmp(M_.param_names,Arms{a,2}{k})) = 0; end
    D1 = readmatrix(fullfile(here,'evidence','dump',[id '_R0_s1.csv'])); H1 = strsplit(fgetl_first(fullfile(here,'evidence','dump',[id '_R0_s1.csv'])),',');
    D0 = readmatrix(fullfile(here,'evidence','dump',[id '_R0_s0.csv']));
    i0 = find(D1(:,1)==0,1);
    Xs = innov0.data; Xb = innov0.data;
    for j = 1:numel(exon)
        m = find(strcmp(H1,exon{j}),1); assert(~isempty(m), 'oil_strip: %s not in the dump', exon{j});
        Xs(1:T,j) = D1(i0:i0+T-1,m); Xb(1:T,j) = D0(i0:i0+T-1,m);
    end
    s0 = simul_backward_model(init,T,dseries(Xb,last+1,exon)); g = @(s,n) s.(n)(rs).data;
    y0 = g(s0,'AU_YH_INC_AGG');
    for w = [0 0.266 0.5 1]
        add = zeros(T,1); prev = add;
        for it = 1:12
            Xk = Xs; Xk(1:T,jR) = Xk(1:T,jR) + add;
            s = simul_backward_model(init,T,dseries(Xk,last+1,exon));
            dy = g(s,'AU_YH_INC_AGG') - y0; add = ec*w*[0; dy(1:T-1)];
            chg = max(abs(add-prev)); prev = add;
            if chg < 1e-10, break; end
        end
        if w == 0
            mc = find(strcmp(H1,'AU_HH_COR'),1); e = max(abs(g(s,'AU_HH_COR') - D1(i0:i0+T-1,mc)));
            my = find(strcmp(H1,'AU_YER'),1); e2 = max(abs(g(s,'AU_YER') - D1(i0:i0+T-1,my)));
            fprintf('OIL CONTROL C0 %s: max|dC| %.2e max|dGDP| %.2e against the dump\n', id, e, e2);
        end
        fprintf('OIL %s w %.3f passes %d change %.2e\n', id, w, it, chg);
        Z = zeros(T,numel(V)); for i = 1:numel(V), Z(:,i) = g(s,V{i}) - g(s0,V{i}); end
        for t = 1:120, fprintf(fid,'%s,%.3f,%d,%s\n', id, w, t, strjoin(arrayfun(@(v) sprintf('%.12g',v), Z(t,:), 'UniformOutput', false), ',')); end
    end
end
fprintf(fid,'# OIL STRIP: DONE\n'); fprintf('OIL STRIP: DONE\n');

function l = fgetl_first(f)
h = fopen(f); l = fgetl(h); fclose(h);
end
