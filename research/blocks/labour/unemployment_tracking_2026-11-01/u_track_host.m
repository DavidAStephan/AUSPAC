% u_track_host -- Tier 0 (R0, no model change): the hours host term by term, and the belief arm's chain.
% Arms eps_i, eps_c, eps_gS (log G held +dG on every quarter, res_AU_G iterated, rule on), eps_pibar. cf0 as it stands; cfE strips the deviations of pe_l_o + pe_l_hat through res_AU_L_MKT.
% eps_pibar only: cfA strips the wage's anchor leg au_w_anchor*AU_PIBAR/100 through res_AU_W; cfR holds the policy rate on its no-shock path through res_AU_I_GAP. All fixed points around the same no-shock path.
% CWD = auspac/model, called by name. Writes u_track_host.csv beside this file.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'u_track_host: CWD must be auspac/model');
here = '/Users/davidstephan/Documents/AUSPAC/research/blocks/labour/unemployment_tracking_2026-11-01';
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80; dG = 0.0438;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
par = @(n) M_.params(strcmp(M_.param_names, n));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
g = @(s,n) s{n}(rs).data; run = @(X) auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
J = @(n) find(strcmp(exonB,n),1);
jG = J('res_AU_G'); jL = J('res_AU_L_MKT'); jW = J('res_AU_W'); jI = J('res_AU_I_GAP'); assert(all(~cellfun(@isempty,{jG,jL,jW,jI})));
X = innov0B.data;
Xi = X; Xi(1,jI) = Xi(1,jI)+0.25; Xi(1,J('res_bs_i_gap')) = Xi(1,J('res_bs_i_gap'))+0.25;
Xc = X; Xc(1,J('res_AU_HH_COR')) = Xc(1,J('res_AU_HH_COR'))+0.018926841;
Xp = X; Xp(1,J('res_AU_PIBAR')) = Xp(1,J('res_AU_PIBAR'))+0.25;
Xg = X; add = zeros(T,1); lg0 = log(g(sim0,'AU_G'));
for it = 1:14
    s = run(Xg); e = dG - (log(g(s,'AU_G'))-lg0); add = add + e - [0; e(1:T-1)]; Xg = X; Xg(1:T,jG) = Xg(1:T,jG)+add;
end
fprintf('UHOST eps_gS G pin max err %.3e\n', max(abs(e)));
Arms = {'eps_i',Xi; 'eps_c',Xc; 'eps_gS',Xg; 'eps_pibar',Xp};
V = {'AU_YER','AU_Y_GAP','AU_U_GAP','AU_RW_L','AU_W','AU_PQ_NM','AU_L_HAT','AU_L_TARGET','AU_L_O','AU_L_MKT','pe_l_o','pe_l_hat','AU_YHAT_NM_DEM','AU_N','AU_N_MKT','AU_N_M','AU_N_NMK','AU_N_AG','AU_H_GAP','AU_LFP_GAP','AU_UBAR_EFF','AU_PIBAR','AU_PI_GAP','AU_PI_AU','AU_I_GAP','AU_HH_COR','AU_G','AU_IB_NM','AU_M'};
fid = fopen(fullfile(here,'u_track_host.csv'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'arm,case,q,%s\n', strjoin(V,','));
wr = @(arm,cs,s) cellfun(@(~) 0, {1});
pe0 = g(sim0,'pe_l_o')+g(sim0,'pe_l_hat');
for a = 1:size(Arms,1)
    X0 = Arms{a,2}; s0 = run(X0); C = {'cf0',s0};
    XE = X0; add = zeros(T,1);
    for it = 1:14
        s = run(XE); new = -(g(s,'pe_l_o')+g(s,'pe_l_hat')-pe0); chg = max(abs(new-add)); add = new; XE = X0; XE(1:T,jL) = XE(1:T,jL)+add; if chg<1e-9, break; end
    end
    fprintf('UHOST %s cfE passes %d change %.3e\n', Arms{a,1}, it, chg); C(end+1,:) = {'cfE',run(XE)};
    if strcmp(Arms{a,1},'eps_pibar')
        XA = X0; add = zeros(T,1); pb0 = g(sim0,'AU_PIBAR'); ca = par('au_w_anchor');
        for it = 1:10
            s = run(XA); new = -ca*(g(s,'AU_PIBAR')-pb0)/100; chg = max(abs(new-add)); add = new; XA = X0; XA(1:T,jW) = XA(1:T,jW)+add; if chg<1e-10, break; end
        end
        fprintf('UHOST cfA passes %d change %.3e\n', it, chg); C(end+1,:) = {'cfA',run(XA)};
        XR = X0; add = zeros(T,1); i0 = g(sim0,'AU_I_GAP'); r = par('au_taylor_rho');
        for it = 1:25
            s = run(XR); e = g(s,'AU_I_GAP')-i0; add = add - (e - r*[0; e(1:T-1)]); XR = X0; XR(1:T,jI) = XR(1:T,jI)+add; if max(abs(e))<1e-8, break; end
        end
        fprintf('UHOST cfR passes %d max rate dev %.3e\n', it, max(abs(e))); C(end+1,:) = {'cfR',run(XR)};
    end
    for k = 1:size(C,1)
        D = zeros(T, numel(V));
        for i = 1:numel(V), D(:,i) = g(C{k,2}, V{i}); end
        for t = 1:T, fprintf(fid,'%s,%s,%d,%s\n', Arms{a,1}, C{k,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
    end
end
D = zeros(T, numel(V)); for i = 1:numel(V), D(:,i) = g(sim0, V{i}); end
for t = 1:T, fprintf(fid,'base,cf0,%d,%s\n', t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
fprintf(fid,'# UHOST: DONE\n');
