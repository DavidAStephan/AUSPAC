function fu_p1_probe()
% fu_p1_probe -- FOLLOW-UPS PART 1 (programme RW, 2026-12-08). READ-ONLY on the model; runs in the Tier D workspace (FU_WS, default
% ~/AUSPAC_devws) with its joint asserted byte-identical to the live record (FU_LIVE_JOINT). The class table's eps_i arm (100 bp, a one-quarter
% innovation of 0.25 %/q on res_AU_I_GAP + res_bs_i_gap, class_table_report.txt:25), R0 at T = 200 and MCE at T = 100 (dev_panel's MCE settings).
%  (a) the household interest-flow channel. consumption_joint.mod:2513 carries the debt-service-ratio and deposit-income terms with
%      au_c_dsr = au_c_dep = 0, so they contribute exactly nothing; interest flows reach consumption ONLY through the household account:
%      :3422 AU_HH_RL (effective rate on liabilities, speed au_hh_kl toward the mortgage rate AU_I_LH), :3425 AU_HH_RD (deposits), :3428
%      AU_HH_NLF (net lending: +4*au_hh_dd*RD/100 - 4*au_hh_dl*RL/100), :3431 AU_HH_NLA (net liquid assets), :2528 the consumption target
%      (au_hh3_on*au_hh_gn*AU_HH_NLA(-1)). Counterfactual (diagnostic, R0): au_hh_kl = 0 freezes the rate paid on the debt stock at its launch
%      value in BOTH the no-shock and the shocked run, so the interest-paid flow has no response; au_hh_kd = 0 does the same for interest
%      received. Set IN MEMORY on the compiled record (M_.params), so the joint, the launch calibration and the baseline are the record's.
%  (b) business investment split into mining (AU_IB_M), non-mining (AU_IB_NM) and farm (AU_IB_AG*exp(AU_GSC)), :3218, as level-weighted
%      contributions 100*(X_j^s - X_j^0)/IB^0 that sum to 100*(IB^s/IB^0 - 1); the class leg is 100*dlog IB.
% Writes FU_OUT (report) and FU_OUT_CSV (paths). Token: FU P1: DONE.
global M_ options_ oo_ %#ok<GVMIS,NUSED>
ws = getenv('FU_WS'); if isempty(ws), ws = fullfile(getenv('HOME'), 'AUSPAC_devws'); end
root = fullfile(ws, 'auspac');
out = getenv('FU_OUT'); outc = getenv('FU_OUT_CSV'); live = getenv('FU_LIVE_JOINT');
assert(~isempty(out) && ~isempty(outc) && isfile(live), 'FU_OUT / FU_OUT_CSV / FU_LIVE_JOINT not set');
assert(strcmp(fileread(live), fileread(fullfile(root, 'model', 'consumption_joint.mod'))), 'the workspace joint is NOT the live record: re-sync (null run) first');
fp = fopen(out, 'w'); c0 = onCleanup(@() fclose(fp));
say = @(varargin) fprintf_both(fp, varargin{:});
try
    addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
    addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
    cd(fullfile(root, 'model'));
    say('# FU P1 probe: workspace %s, joint byte-identical to %s\n', ws, live);
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    T = 200; IMP = 0.25; EXO = {'res_AU_I_GAP', 'res_bs_i_gap'};
    [init, innov0, exon, last] = auspac_baseline(T);
    rs = (last+1):(last+T);
    ix = find(ismember(exon, EXO)); assert(numel(ix) == 2, 'eps_i exogenous columns not found');
    innS = innov0.data; innS(1, ix) = innS(1, ix) + IMP; innS = dseries(innS, last+1, exon);
    P = @(n) M_.params(strcmp(M_.param_names, n));
    pix = @(n) find(strcmp(M_.param_names, n));
    say('parameters: au_c_dsr %g, au_c_dep %g (consumption_joint.mod:2513); au_hh_kl %g, au_hh_kd %g, au_hh_dl %g, au_hh_dd %g, au_hh_gn %g, au_hh3_on %g, au_hh_g %g\n', ...
        P('au_c_dsr'), P('au_c_dep'), P('au_hh_kl'), P('au_hh_kd'), P('au_hh_dl'), P('au_hh_dd'), P('au_hh_gn'), P('au_hh3_on'), P('au_hh_g'));
    p0 = M_.params;
    VARS = {'AU_HH_COR','AU_HH_TARGET','AU_HH_NLA','AU_HH_NLF','AU_HH_RL','AU_HH_RD','AU_I_LH','AU_I_GAP','AU_DSR_GAP','AU_DEP_INC_GAP', ...
            'AU_IB','AU_IB_M','AU_IB_NM','AU_IB_AG','AU_GSC','AU_YER','AU_HH_YNP','AU_PV_YH','AU_WEALTH_GAP'};
    CF = {'null (the record)', {}; ...
          'interest PAID frozen (au_hh_kl = 0)', {'au_hh_kl', 0}; ...
          'interest RECEIVED frozen (au_hh_kd = 0)', {'au_hh_kd', 0}; ...
          'both interest flows frozen (kl = kd = 0)', {'au_hh_kl', 0, 'au_hh_kd', 0}};
    S0 = cell(size(CF,1),1); S1 = S0;
    for k = 1:size(CF,1)
        M_.params = p0; e = CF{k,2};
        for j = 1:2:numel(e), M_.params(pix(e{j})) = e{j+1}; end
        S0{k} = auspac_simul_bw(init, T, innov0, [2 9 0]);
        S1{k} = auspac_simul_bw(init, T, innS, [2 9 0]);
    end
    M_.params = p0;
    dl = @(a, b, n) 100*(log(a.(n)(rs).data) - log(b.(n)(rs).data));
    dd = @(a, b, n) a.(n)(rs).data - b.(n)(rs).data;
    % ---- (a)
    say('\n## (a) Consumption (100*dlog AU_HH_COR, the class leg) after the 100 bp eps_i shock, R0 T = %d\n', T);
    cn = dl(S1{1}, S0{1}, 'AU_HH_COR'); [~, tq] = min(cn(1:160));
    say('null trough %+.4f @Q%d (class table R0: -0.2985 @Q13)\n', cn(tq), tq);
    G = [1 2 4 8 12 13 16 20 24 32 40 60 80];
    GL = arrayfun(@(g) sprintf('Q%d', g), G, 'uni', 0);
    say('%-44s %9s %5s', 'variant', 'trough', 'q'); say(' %8s', 'at null', 'share'); say(' %8s', GL{:}); say('\n');
    for k = 1:size(CF,1)
        c = dl(S1{k}, S0{k}, 'AU_HH_COR'); [~, q] = min(c(1:160));
        sh = (cn(tq) - c(tq)) / cn(tq);
        say('%-44s %+9.4f %5d %+8.4f %8.1f%%', CF{k,1}, c(q), q, c(tq), 100*sh); say(' %+8.4f', c(G)); say('\n');
    end
    say('\ncontribution of the channel (null minus counterfactual) to the consumption path, %% points:\n');
    for k = 2:size(CF,1)
        c = dl(S1{k}, S0{k}, 'AU_HH_COR'); say('%-44s', CF{k,1}); say(' Q%d %+.4f', [G; (cn(G) - c(G))']); say('\n');
    end
    say('\nthe household account under the null (shocked minus no-shock):\n');
    say('%-40s', 'quarter'); say(' %8s', GL{:}); say('\n');
    rows = {'policy rate AU_I_GAP (pp, %/q x4)', @(a,b) 4*dd(a,b,'AU_I_GAP'); 'mortgage rate AU_I_LH (pp ann.)', @(a,b) dd(a,b,'AU_I_LH'); ...
            'rate on debt AU_HH_RL (pp ann.)', @(a,b) dd(a,b,'AU_HH_RL'); 'rate on deposits AU_HH_RD (pp ann.)', @(a,b) dd(a,b,'AU_HH_RD'); ...
            'interest paid -4*dl*RL/100 (NLF units)', @(a,b) -4*P('au_hh_dl')*dd(a,b,'AU_HH_RL')/100; 'interest recd +4*dd*RD/100', @(a,b) 4*P('au_hh_dd')*dd(a,b,'AU_HH_RD')/100; ...
            'net lending AU_HH_NLF', @(a,b) dd(a,b,'AU_HH_NLF'); 'net liquid assets AU_HH_NLA', @(a,b) dd(a,b,'AU_HH_NLA'); ...
            'target term hh3*gn*NLA(-1) (log pts x100)', @(a,b) 100*P('au_hh3_on')*P('au_hh_gn')*[0; dd(a,b,'AU_HH_NLA')]; ...
            'consumption target AU_HH_TARGET (x100)', @(a,b) 100*dd(a,b,'AU_HH_TARGET'); 'DSR gap AU_DSR_GAP (weight 0)', @(a,b) dd(a,b,'AU_DSR_GAP'); ...
            'deposit income gap (weight 0)', @(a,b) dd(a,b,'AU_DEP_INC_GAP')};
    for r = 1:size(rows,1)
        x = rows{r,2}(S1{1}, S0{1}); x = x(:); say('%-40s', rows{r,1}); say(' %+8.4f', x(G)); say('\n');
    end
    % ---- (b) R0
    say('\n## (b) Business investment after eps_i, R0: level-weighted contributions 100*(X_j^s - X_j^0)/IB^0, pp of business investment\n');
    [legR, cR] = ib_split(S1{1}, S0{1}, rs);
    write_split(say, legR, cR, 'R0');
    % ---- paths file
    fc = fopen(outc, 'w');
    fprintf(fc, 'regime,variant,series'); fprintf(fc, ',q%d', 1:80); fprintf(fc, '\n');
    for k = 1:size(CF,1)
        c = dl(S1{k}, S0{k}, 'AU_HH_COR'); fprintf(fc, 'R0,%s,consumption_pct', strrep(CF{k,1}, ',', ';')); fprintf(fc, ',%.8g', c(1:80)); fprintf(fc, '\n');
    end
    nmz = {'ib_leg_dlog','IB_M','IB_NM','IB_AG','sum_pct'};
    MR = [legR(1:80) cR(1:80,:) sum(cR(1:80,:),2)];
    for j = 1:5, fprintf(fc, 'R0,null,%s', nmz{j}); fprintf(fc, ',%.8g', MR(:,j)); fprintf(fc, '\n'); end
    % ---- (b) MCE: dev_panel's own MCE route (pf_exhibit_setup, pf_solve_auspac), eps_i only, MT = 100
    if ~strcmp(getenv('FU_SKIP_MCE'), '1')
        MT = 100; setenv('PF_SETUP_CACHE', '1');
        SS = pf_exhibit_setup(MT); mlP = SS.mlP; D0 = dates('1900Q1'); rsF = D0:(D0+(MT-1));
        mk = @(oo) dseries(oo.endo_simul(:, mlP+(1:MT))', D0, M_.endo_names);
        b0 = SS.fullb; b0.guess = SS.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(MT, SS.a, b0);
        assert(d0.ok && d0.relres < 1e-10, 'MCE no-shock path did not converge (relres %.2e)', d0.relres);
        a = SS.a; a.ishk = find(ismember(SS.xnames, EXO)); assert(numel(a.ishk) == 2 && all(SS.a.x2p(a.ishk) > 0), 'eps_i not mapped in MCE');
        a.shock = IMP; a.shape = [1; zeros(MT-1, 1)];
        b1 = SS.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(MT, a, b1);
        assert(d1.ok && d1.relres < 1e-10, 'MCE shocked path did not converge (relres %.2e)', d1.relres);
        p0m = mk(oo0); p1m = mk(oo1);
        cM = 100*(log(p1m.AU_HH_COR(rsF).data) - log(p0m.AU_HH_COR(rsF).data)); [~, qm] = min(cM(1:80));
        say('\nMCE (T = %d, relres %.1e / %.1e): consumption trough %+.4f @Q%d (dev panel record: -0.3226 @Q10)\n', MT, d0.relres, d1.relres, cM(qm), qm);
        say('\n## (b) Business investment after eps_i, MCE (T = %d, the dev panel''s settings)\n', MT);
        [legM, cMM] = ib_split(p1m, p0m, rsF);
        write_split(say, legM, cMM, 'MCE');
        MM = [legM(1:80) cMM(1:80,:) sum(cMM(1:80,:),2)];
        for j = 1:5, fprintf(fc, 'MCE,null,%s', nmz{j}); fprintf(fc, ',%.8g', MM(:,j)); fprintf(fc, '\n'); end
        fprintf(fc, 'MCE,null,consumption_pct'); fprintf(fc, ',%.8g', cM(1:80)); fprintf(fc, '\n');
    end
    fclose(fc);
    say('\nFU P1: DONE -- the live joint (asserted byte-identical; its hash is in the run log / register), launch %s\n', char(last));
catch e
    say('FU P1: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack), say('  at %s:%d\n', e.stack(k).name, e.stack(k).line); end
end
end

function [leg, C] = ib_split(s1, s0, rs)
ib0 = s0.AU_IB(rs).data; leg = 100*(log(s1.AU_IB(rs).data) - log(ib0));
if all(ismember({'AU_GSC', 'AU_IB_AG'}, s0.name))   % R0: AU_GSC (exogenous) is in the simulated dseries; check the identity :3218 and take farm = IB_AG*exp(GSC)
    fa1 = s1.AU_IB_AG(rs).data .* exp(s1.AU_GSC(rs).data); fa0 = s0.AU_IB_AG(rs).data .* exp(s0.AU_GSC(rs).data);
    chk = max(abs(s0.AU_IB(rs).data - (s0.AU_IB_M(rs).data + s0.AU_IB_NM(rs).data + fa0)));
    assert(chk < 1e-6, 'ib_split: AU_IB is not IB_M + IB_NM + IB_AG*exp(GSC) on the path (max %.3e)', chk);
else                                 % MCE: the PF dseries holds the endogenous only; farm = IB - IB_M - IB_NM, exact by :3218
    fa1 = s1.AU_IB(rs).data - s1.AU_IB_M(rs).data - s1.AU_IB_NM(rs).data; fa0 = s0.AU_IB(rs).data - s0.AU_IB_M(rs).data - s0.AU_IB_NM(rs).data;
end
C = 100*[s1.AU_IB_M(rs).data - s0.AU_IB_M(rs).data, s1.AU_IB_NM(rs).data - s0.AU_IB_NM(rs).data, fa1 - fa0] ./ ib0;
end

function write_split(say, leg, C, reg)
[~, tq] = min(leg(1:min(160, numel(leg))));
Q = unique([4 8 12 tq 20]);
say('%-6s %-10s %10s %10s %10s %10s %10s | %8s %8s %8s\n', reg, 'quarter', 'leg dlog', 'sum pct', 'mining', 'non-mining', 'farm', 'sh min', 'sh nonm', 'sh farm');
for q = Q
    tot = sum(C(q,:));
    tag = sprintf('Q%d', q); if q == tq, tag = [tag ' trough']; end
    say('%-6s %-10s %+10.4f %+10.4f %+10.4f %+10.4f %+10.4f | %7.1f%% %7.1f%% %7.1f%%\n', reg, tag, leg(q), tot, C(q,1), C(q,2), C(q,3), 100*C(q,1)/tot, 100*C(q,2)/tot, 100*C(q,3)/tot);
end
end

function fprintf_both(fp, varargin)
fprintf(varargin{:}); fprintf(fp, varargin{:});
end
