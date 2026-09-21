% sector_layer_probe -- the MULTI-INDUSTRY LAYER's own instrument (research/multi_industry_layer_2026-09-21; register 1.-510). R0, seconds.
% (A) NO-SHOCK PATH: each sector's share of GDP and its growth, and the wedge's share -- does the layer ADD UP on the projection, or drift?
% (B) PERMANENT +1 % productivity: every sector's long-run deviation (the walls say GDP +1; does each INDUSTRY scale?).
% (C) objects of later stages (nominal VA, shares, sector employment) are printed WHEN THEY EXIST in the compiled model.
% CWD = dd_twin/model, called by name. ENV: SLP_T (default 200).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'sector_layer_probe: CWD must be dd_twin/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('SLP_T')), T = str2double(getenv('SLP_T')); end
rep = fullfile(root,'probes','sector_layer_report.txt'); fid = fopen(rep,'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = twin_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = simul_backward_model(initB, T, innov0B);
has = @(v) ismember(v, sim0.name); G = @(s,v) s{v}(rs).data;
SEC = {'AU_Q_M','mining'; 'AU_Q_NM','market'; 'AU_Q_NMK','non-market'; 'AU_Q_DW','dwellings'; 'AU_Q_AG','agriculture'};
DQ = [1 20 100 T]; yer = G(sim0,'AU_YER');
mdS = java.security.MessageDigest.getInstance('MD5'); fS = fopen(fullfile(pwd,'consumption_joint.mod'),'r'); mdS.update(fread(fS, Inf, '*uint8')); fclose(fS);
fprintf(fid,'sector_layer_probe | %s | T=%d | model_md5=%s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, sprintf('%02x', typecast(mdS.digest(), 'uint8')));
fprintf(fid,'\n=== (A) NO-SHOCK PATH: share of GDP (%%) at Q1 / Q20 / Q100 / Q%d, and mean growth %%/q over the last 40 q (GDP: %.4f) ===\n', T, 100*(log(yer(T))-log(yer(T-40)))/40);
tot = zeros(T,1);
for k = 1:size(SEC,1)
    if ~has(SEC{k,1}), fprintf(fid,'%-12s ABSENT\n', SEC{k,2}); continue, end
    q = G(sim0,SEC{k,1}); tot = tot + q;
    fprintf(fid,'%-12s %8.3f %8.3f %8.3f %8.3f   growth %+8.4f\n', SEC{k,2}, 100*q(DQ)./yer(DQ), 100*(log(q(T))-log(q(T-40)))/40);
end
if has('AU_Q_WEDGE')
    w = G(sim0,'AU_Q_WEDGE');
    fprintf(fid,'%-12s %8.3f %8.3f %8.3f %8.3f   (GDP - five sectors: taxes less subsidies + discrepancy)\n', 'wedge', 100*w(DQ)./yer(DQ));
    fprintf(fid,'ADDING-UP (S1): max |AU_YER - sum(sectors) - AU_Q_WEDGE| = %.3e $bn\n', max(abs(yer - tot - w)));
    fprintf(fid,'WEDGE DRIFT   : share moves %+.3f pp of GDP from Q1 to Q%d (0 = the five capacities and gaps add up to expenditure GDP on the projection)\n', 100*(w(T)/yer(T) - w(1)/yer(1)), T);
end
% ---- (B) permanent +1 % labour-augmenting productivity
X1 = innov0B.data; ii = find(strcmp(exonB,'AU_EFF_L'),1); X1(:,ii) = X1(:,ii) + 0.01;
sim1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
fprintf(fid,'\n=== (B) PERMANENT +1 %% PRODUCTIVITY: deviation from the no-shock path, %%, at Q20 / Q100 / Q%d ===\n', T);
L = [SEC(:,1)', {'AU_YER'}]; nm = [SEC(:,2)', {'GDP'}];
for k = 1:numel(L)
    if ~has(L{k}), continue, end
    d = 100*(log(G(sim1,L{k})) - log(G(sim0,L{k}))); fprintf(fid,'%-12s %+9.4f %+9.4f %+9.4f\n', nm{k}, d([20 100 T]));
end
if has('AU_Q_WEDGE'), d = 100*(G(sim1,'AU_Q_WEDGE')./G(sim1,'AU_YER') - G(sim0,'AU_Q_WEDGE')./G(sim0,'AU_YER')); fprintf(fid,'%-12s %+9.4f %+9.4f %+9.4f   (pp of GDP)\n','wedge share', d([20 100 T])); end
% ---- (B2) PERMANENT terms-of-trade rise: a one-quarter +0.10 on res_AU_PCOM_BAR, which the trend then CARRIES FOR EVER (the class table's eps_tot_perm)
jt = find(strcmp(exonB,'res_AU_PCOM_BAR'),1); sim2 = [];
if ~isempty(jt), X2 = innov0B.data; X2(1,jt) = X2(1,jt) + 0.10; sim2 = simul_backward_model(initB, T, dseries(X2, lastB+1, exonB)); end
% ---- (S2)/(S3) THE NOMINAL LAYER'S WALLS, when it exists
SH = {'AU_SH_M','AU_SH_NM','AU_SH_NMK','AU_SH_DW','AU_SH_AG'}; SHE = {'AU_SHE_C','AU_SHE_IB','AU_SHE_IH','AU_SHE_G','AU_SHE_IG','AU_SHE_X','AU_SHE_M','AU_SHE_REST'};
if all(cellfun(@(v) has(v), SH))
    fprintf(fid,'\n=== (S2) SHARES SUM TO ONE, on all three paths: max |sum - 1| ===\n');
    sims = {sim0, sim1, sim2}; lab = {'no-shock','productivity','terms of trade'};
    for q = 1:3
        if isempty(sims{q}), continue, end
        sv = zeros(T,1); for k = 1:5, sv = sv + G(sims{q},SH{k}); end
        se = zeros(T,1); sg = [1 1 1 1 1 1 -1 1]; for k = 1:8, se = se + sg(k)*G(sims{q},SHE{k}); end
        fprintf(fid,'%-16s VA shares %.3e   expenditure shares (imports negative) %.3e\n', lab{q}, max(abs(sv-1)), max(abs(se-1)));
    end
    fprintf(fid,'\n=== (S3) NOMINAL VA SHARES, %% of nominal GVA: no-shock at Q1 / Q%d | deviation (pp) at Q%d after +1 %% productivity | after a PERMANENT +10 %% terms of trade at Q20 / Q%d ===\n', T, T, T);
    nm5 = {'mining','market','non-market','dwellings','agriculture'};
    for k = 1:5
        x0 = G(sim0,SH{k}); x1 = G(sim1,SH{k}); fprintf(fid,'%-12s %8.3f %8.3f | %+8.4f |', nm5{k}, 100*x0([1 T]), 100*(x1(T)-x0(T)));
        if ~isempty(sim2), x2 = G(sim2,SH{k}); fprintf(fid,' %+8.4f %+8.4f', 100*(x2(20)-x0(20)), 100*(x2(T)-x0(T))); end
        fprintf(fid,'\n');
    end
    for v = {'AU_PGDP','AU_PGVA','AU_YEN'}
        x0 = G(sim0,v{1}); x1 = G(sim1,v{1}); fprintf(fid,'%-12s no-shock growth %%/q last 40 q %+7.4f | productivity dev %% at Q%d %+8.4f |', v{1}, 100*(log(x0(T))-log(x0(T-40)))/40, T, 100*(log(x1(T))-log(x0(T))));
        if ~isempty(sim2), x2 = G(sim2,v{1}); fprintf(fid,' ToT dev %% at Q20 / Q%d %+8.4f %+8.4f', T, 100*(log(x2(20))-log(x0(20))), 100*(log(x2(T))-log(x0(T)))); end
        fprintf(fid,'\n');
    end
end
% ---- (C) later stages, when present
LATE = {'AU_N_M','AU_N_NMK','AU_N_AG','AU_N_MKT','AU_N','AU_NLEAF_M','AU_NLEAF_NMK','AU_NLEAF_AG','AU_N_LEVEL','AU_N_LEVEL_AGG'};
pr = LATE(cellfun(@(v) has(v), LATE));
if ~isempty(pr)
    fprintf(fid,'\n=== (C) LATER-STAGE OBJECTS: no-shock value at Q1 / Q100 / Q%d | productivity-arm deviation at Q%d (%% for levels, pp for shares) ===\n', T, T);
    for k = 1:numel(pr)
        x0 = G(sim0,pr{k}); x1 = G(sim1,pr{k});
        if startsWith(pr{k},'AU_SH_'), dv = 100*(x1(T)-x0(T)); elseif all(x0>0), dv = 100*(log(x1(T))-log(x0(T))); else, dv = x1(T)-x0(T); end
        fprintf(fid,'%-12s %12.5f %12.5f %12.5f | %+9.4f\n', pr{k}, x0([1 100 T]), dv);
    end
end
fprintf(fid,'\nSECTOR LAYER PROBE: DONE\n'); fprintf('sector_layer_probe -> %s\n', rep);
