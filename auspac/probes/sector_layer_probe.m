% sector_layer_probe -- the MULTI-INDUSTRY LAYER's own instrument (research/blocks/industry/multi_industry_layer_2026-09-21; register 1.-510). R0, seconds.
% (A) NO-SHOCK PATH: each sector's share of GDP and its growth, and the wedge's share -- does the layer ADD UP on the projection, or drift?
% (B) PERMANENT +1 % productivity: every sector's long-run deviation (the walls say GDP +1; does each INDUSTRY scale?).
% (C) objects of later stages (nominal VA, shares, sector employment) are printed WHEN THEY EXIST in the compiled model.
% CWD = auspac/model, called by name. ENV: SLP_T (default 200).
% Every simulation goes through auspac_simul_bw (R180, the production backward route: the default solver, then the IR4 fallbacks on a
% spurious trust-region stop). Since 2026-10-23 (SPM8L1, register §1.-968): the non-market leak arm stopped at errorcode 4 in period 118 under
% a bare simul_backward_model call, for a perturbation as small as 1e-6, while the no-shock path solved.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'sector_layer_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('SLP_T')), T = str2double(getenv('SLP_T')); end
rep = fullfile(root,'probes','sector_layer_report.txt'); fid = fopen(rep,'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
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
% ---- (B) permanent +1 % labour-augmenting productivity, HOME-ONLY. Since ROW MF (register R432) a READ: the FEER (R429) moves the real rate on
% it, so the A$ commodity price, and with it mining, rise by more than one (R0 = MCE = HY). The scaling wall reads the GLOBAL arm (B') below.
X1 = innov0B.data; ii = find(strcmp(exonB,'AU_EFF_L'),1); X1(:,ii) = X1(:,ii) + 0.01;
sim1 = auspac_simul_bw(initB, T, dseries(X1, lastB+1, exonB));
fprintf(fid,'\n=== (B) PERMANENT +1 %% PRODUCTIVITY, HOME-ONLY (a READ, R432): deviation from the no-shock path, %%, at Q20 / Q100 / Q%d ===\n', T);
L = [SEC(:,1)', {'AU_YER'}]; nm = [SEC(:,2)', {'GDP'}];
for k = 1:numel(L)
    if ~has(L{k}), continue, end
    d = 100*(log(G(sim1,L{k})) - log(G(sim0,L{k}))); fprintf(fid,'%-12s %+9.4f %+9.4f %+9.4f\n', nm{k}, d([20 100 T]));
end
if has('AU_Q_WEDGE'), d = 100*(G(sim1,'AU_Q_WEDGE')./G(sim1,'AU_YER') - G(sim0,'AU_Q_WEDGE')./G(sim0,'AU_YER')); fprintf(fid,'%-12s %+9.4f %+9.4f %+9.4f   (pp of GDP)\n','wedge share', d([20 100 T])); end
% ---- (B') ROW MF (R432): the same +1 % productivity GLOBAL, i.e. with world demand +1 % (the LR probe's eps_eff_wdr, ROW XC): no relative price
% moves, so every sector must scale (Check SEC S3)
X1g = X1; ig = find(strcmp(exonB,'AU_WDR_L'),1); X1g(:,ig) = X1g(:,ig) + 0.01;
sim1g = auspac_simul_bw(initB, T, dseries(X1g, lastB+1, exonB));
fprintf(fid,'\n=== (B'') PERMANENT +1 %% PRODUCTIVITY, GLOBAL (AU_EFF_L and AU_WDR_L +1 %%; the S3 wall): deviation from the no-shock path, %%, at Q20 / Q100 / Q%d ===\n', T);
for k = 1:numel(L)
    if ~has(L{k}), continue, end
    d = 100*(log(G(sim1g,L{k})) - log(G(sim0,L{k}))); fprintf(fid,'%-12s %+9.4f %+9.4f %+9.4f\n', nm{k}, d([20 100 T]));
end
if has('AU_S_BAR'), d = G(sim1g,'AU_S_BAR') - G(sim0,'AU_S_BAR'); fprintf(fid,'%-12s %+9.4f %+9.4f %+9.4f   (%%, the equilibrium real rate)\n','S_BAR', d([20 100 T])); end
% ---- (B2) PERMANENT terms-of-trade rise: a one-quarter +0.10 on res_AU_PCOM_BAR, which the trend then CARRIES FOR EVER (the class table's eps_tot_perm)
jt = find(strcmp(exonB,'res_AU_PCOM_BAR'),1); sim2 = [];
if ~isempty(jt), X2 = innov0B.data; X2(1,jt) = X2(1,jt) + 0.10; sim2 = auspac_simul_bw(initB, T, dseries(X2, lastB+1, exonB)); end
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
LATE = {'AU_N_M','AU_N_NMK','AU_N_AG','AU_N_MKT','AU_N','AU_NLEAF_M','AU_NLEAF_NMK','AU_NLEAF_AG','AU_N_LEVEL','AU_NSTAR_MKT_L'};
pr = LATE(cellfun(@(v) has(v), LATE));
if ~isempty(pr)
    fprintf(fid,'\n=== (C) LATER-STAGE OBJECTS: no-shock value at Q1 / Q100 / Q%d | productivity-arm deviation at Q%d (%% for levels, pp for shares) ===\n', T, T);
    for k = 1:numel(pr)
        x0 = G(sim0,pr{k}); x1 = G(sim1,pr{k});
        if startsWith(pr{k},'AU_SH_'), dv = 100*(x1(T)-x0(T)); elseif all(x0>0), dv = 100*(log(x1(T))-log(x0(T))); else, dv = x1(T)-x0(T); end
        fprintf(fid,'%-12s %12.5f %12.5f %12.5f | %+9.4f\n', pr{k}, x0([1 100 T]), dv);
    end
end
% ---- (D) ROW IG0 (register 1.-529): THE DISCREPANCY WALL-IN-WAITING AND THE LEAK REPORT
if has('AU_TLS')   % ROW IG2 (register 1.-539): since IG2 the discrepancy is set by the baseline (ABS history, 0 on the projection), so this probe recomputes it as the wedge less taxes -- a future edit that re-opened a leak shows here
    sd0 = G(sim0,'AU_Q_WEDGE') - G(sim0,'AU_TLS'); tl0 = G(sim0,'AU_TLS'); sdmax = max(abs(sd0./yer));
    fprintf(fid,'\n=== (D) ROW IG0: THE STATISTICAL DISCREPANCY AU_SD = GDP(E) - sum GVA - IO-weighted TLS (the principal''s invariant: 0 in any simulation) ===\n');
    fprintf(fid,'no-shock, %% of GDP at Q1 / Q20 / Q100 / Q%d:  TLS %8.3f %8.3f %8.3f %8.3f | SD %8.4f %8.4f %8.4f %8.4f\n', T, 100*tl0(DQ)./yer(DQ), 100*sd0(DQ)./yer(DQ));
    wsd = max(abs(sd0./yer));
    fprintf(fid,'DISCREPANCY no-shock: max |AU_SD|/AU_YER on the no-shock path = %.3e against 1e-12 : %s\n', wsd, ternary(wsd < 1e-12, 'PASS', 'FAIL'));
    fprintf(fid,'DISCREPANCY DRIFT: the SD share moves %+.4f pp of GDP from Q1 to Q%d (the wedge share moves %+.4f; TLS takes the rest)\n', 100*(sd0(T)/yer(T) - sd0(1)/yer(1)), T, 100*(w(T)/yer(T) - w(1)/yer(1)));
    if has('AU_GDPI_N') && has('AU_SD_N')
        gi0 = G(sim0,'AU_GDPI_N'); yn0 = G(sim0,'AU_YEN'); sn0 = G(sim0,'AU_SD_N');
        fprintf(fid,'INCOME ACCOUNT (identity by construction): max |AU_YEN - AU_GDPI_N - AU_SD_N| = %.3e $bn; nominal SD_N at Q1 / Q%d = %.3f / %.3f %% of GDP(E) (REPORT: a price-side object)\n', ...
                max(abs(yn0 - gi0 - sn0)), T, 100*sn0(1)/yn0(1), 100*sn0(T)/yn0(T));
    end
    fprintf(fid,'LEAK REPORT: a +1 %% TEMPORARY sector gap (one-quarter +0.01 on its residual). Per $ of the shocked sector''s GVA change dQ:\n');
    fprintf(fid,'  delivered to GDP dY/dQ | into the discrepancy dSD/dQ | into taxes dTLS/dQ | other sectors dQo/dQ   and the u-gap change (pp)\n');
    ARM = {'res_AU_YHAT_AG_GAP','AU_Q_AG','farm'; 'res_AU_YHAT_DW_GAP','AU_Q_DW','dwellings'; 'res_AU_YHAT_NMK_GAP','AU_Q_NMK','non-market'};
    for k = 1:size(ARM,1)
        j = find(strcmp(exonB, ARM{k,1}), 1);
        if isempty(j), fprintf(fid,'LEAK %-11s ABSENT (%s is not an exogenous)\n', ARM{k,3}, ARM{k,1}); continue, end
        X3 = innov0B.data; X3(1,j) = X3(1,j) + 0.01; s3 = auspac_simul_bw(initB, T, dseries(X3, lastB+1, exonB));
        dq = G(s3,ARM{k,2}) - G(sim0,ARM{k,2}); dy = G(s3,'AU_YER') - yer; dsd = (G(s3,'AU_Q_WEDGE') - G(s3,'AU_TLS')) - sd0; sdmax = max(sdmax, max(abs((G(s3,'AU_Q_WEDGE') - G(s3,'AU_TLS'))./G(s3,'AU_YER')))); dtl = G(s3,'AU_TLS') - tl0;
        dall = zeros(T,1); for kk = 1:size(SEC,1), dall = dall + G(s3,SEC{kk,1}) - G(sim0,SEC{kk,1}); end
        du = G(s3,'AU_U_GAP') - G(sim0,'AU_U_GAP');
        for q = [1 4 20]
            if abs(dq(q)) >= 0.01*max(abs(dq)), r = [dy(q) dsd(q) dtl(q) dall(q)-dq(q)]/dq(q); else, r = NaN(1,4); end   % NaN once the gap has decayed below 1 % of its own peak: a ratio over a vanishing dQ is noise, not a leak
            fprintf(fid,'LEAK %-11s Q%-2d dQ %+9.5f $bn | GDP %+8.4f | SD %+8.4f | TLS %+8.4f | other %+8.4f | u-gap %+8.5f\n', ARM{k,3}, q, dq(q), r, du(q));
        end
        fprintf(fid,'LEAK %-11s max |dSD|/AU_YER over the path = %.3e (inside the ENFORCED wall below)\n', ARM{k,3}, max(abs(dsd./yer)));
    end
    fprintf(fid,'DISCREPANCY WALL (S5, ENFORCED since ROW IG2): max |AU_SD|/AU_YER over the no-shock path and every leak arm = %.3e against 1e-12 : %s\n', sdmax, ternary(sdmax < 1e-12, 'PASS', 'FAIL'));
    fprintf(fid,'  mining is NOT an arm here: the mining gap AU_QM_GAP has no own residual (its drivers are AU_PCOM_L, AU_PCOM_BAR and AU_YHAT_US); row IG3 builds its delivery and its arm\n');
end
fprintf(fid,'\nSECTOR LAYER PROBE: DONE\n'); fprintf('sector_layer_probe -> %s\n', rep);

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
