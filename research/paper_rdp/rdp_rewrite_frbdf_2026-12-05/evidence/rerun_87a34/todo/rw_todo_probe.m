% ⭐ RERUN_87A34 COPY (2026-12-14; evidence/rerun_87a34/todo/): tools/rw_todo_probe.m with ONE change, marked RERUN_87A34: the report is
% written to getenv('RW_TODO_OUT') (required), not over evidence/rw_todo_probe_report.txt. Run by run_rw_todo_probe_87a34.m.
% One ADDITION, also marked RERUN_87A34: arm (E) prints the mean R0 AU_U_GAP deviation over Q361-Q400 after the shipped commodity arm
% (W06b_other.tex:234 quotes it from register line 981; the probe already solves that path to T = 400).
% rw_todo_probe.m -- programme RW, the Stage 5 TODOs of the rewritten paper (register §1.-1244). R0 only. It switches parameters after
% compile only (M_.params): the compiled model is untouched. It MEASURES and writes no model file.
%   (A) standing gaps on the R0 no-shock path at Q100/Q200/Q400: AU_RKB_GAP; 100*(log AU_IB_NM - AU_IB_NM_TARGET);
%       100*(AU_IB_M_O - log AU_IB_M) (the two error-correction terms, consumption_joint.mod:2708 and :2609)
%   (B) the fall of the mining and dwelling shares of real GDP on the no-shock path: each output law's terms
%       (AU_Q_M .mod:3692, AU_Q_DW .mod:3704) at Q1, Q100, Q200, against log AU_YER
%   (C) the resource share of exports at the launch, real and nominal
%   (D) the cumulated history residual of the nominal exchange-rate identity AU_E_L (.mod:3089)
%   (E) the permanent commodity arm (lr_probe.m's eps_tot_perm) with the fuel leg off (au_beta_fp = 0): impact CPI; the external-balance
%       gap AU_NFA_GDP after the shipped arm
%   (F) the five home supply arms (lr_probe.m LR1/LR2) with the user cost's relative-price leg off (au_rkb_rpk = 0): AU_KB_NM
%   (G) the +100 bp arm (calibrated_leg_sensitivity.m's eps_i) under four policy-rule settings read from policy_block_report.txt
% Each arm prints a CONTROL against the record (class_table_paths.csv) before it measures anything new.
% Runner: run_rw_todo_probe.m (CWD auspac/model). Token: RW TODO PROBE: DONE.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'rw_todo_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
here = fileparts(mfilename('fullpath'));
global M_ options_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); sha = strtrim(sha);
P0 = M_.params; pix = @(n) find(strcmp(M_.param_names, n), 1);
T = 400;
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
q = (last+1):(last+T);                      % Q1..QT
outf = getenv('RW_TODO_OUT'); assert(~isempty(outf), 'rw_todo_probe (RERUN_87A34): RW_TODO_OUT is not set');   % RERUN_87A34
fid = fopen(outf, 'w'); assert(fid > 0, 'rw_todo_probe: cannot open %s', outf); p = @(varargin) fprintf(fid, varargin{:});
p('RW TODO PROBE | model %s | R0, T = %d, launch after %s | run %s\n', sha(1:12), T, char(last), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
p('Post-compile parameter switches only; the compiled model is untouched. Q k = the k-th projection quarter.\n\n');
sim = @(X) auspac_simul_bw(init, T, dseries(X, last+1, exon), [2 9 0]);
s0 = sim(innov0.data);
V = @(s, n) s.(n)(q).data;
X = @(n) innov0.(n)(q).data;               % exogenous paths on the projection
QQ = [1 20 100 200 400];

%% (A) standing gaps
p('(A) STANDING GAPS ON THE R0 NO-SHOCK PATH\n%-52s%s\n', 'object', sprintf(' %10s', sprintf('Q%d ', QQ)));
A = {'AU_RKB_GAP (level, its own unit)', V(s0, 'AU_RKB_GAP'); ...
     '100*(log AU_IB_NM - AU_IB_NM_TARGET) (+ = over target)', 100*(log(V(s0, 'AU_IB_NM')) - V(s0, 'AU_IB_NM_TARGET')); ...
     '100*(AU_IB_M_O - log AU_IB_M) (+ = under target)', 100*(V(s0, 'AU_IB_M_O') - log(V(s0, 'AU_IB_M')))};
for k = 1:size(A, 1), p('%-52s', A{k, 1}); p(' %+10.4f', A{k, 2}(QQ)); p('\n'); end

%% (B) the mining and dwelling shares
xq = P0(pix('au_x_qm_leff')); kq = P0(pix('au_kappa_qh'));
ly = log(V(s0, 'AU_YER'));
kdw = s0.AU_KDW_L((last):(last+T-1)).data;   % AU_KDW_L(-1) on Q1..QT
TM = {'AU_QNM_CYC', V(s0, 'AU_QNM_CYC'); sprintf('(1-x)*AU_QM_TREND, x=%.4f', xq), (1-xq)*X('AU_QM_TREND'); 'x*AU_ELS_L', xq*V(s0, 'AU_ELS_L'); ...
      'AU_QM_GAP', V(s0, 'AU_QM_GAP'); 'AU_QADJ_M', X('AU_QADJ_M')};
TD = {sprintf('k*AU_KDW_L(-1), k=%.4f', kq), kq*kdw; '(1-k)*AU_ELS_L', (1-kq)*V(s0, 'AU_ELS_L'); 'AU_YHAT_DW_GAP', V(s0, 'AU_YHAT_DW_GAP'); 'AU_QADJ_DW', X('AU_QADJ_DW')};
for blk = {{'MINING  log AU_Q_M', 'AU_Q_M', TM}, {'DWELLING  log AU_Q_DW', 'AU_Q_DW', TD}}
    b = blk{1}; lq = log(V(s0, b{2})); tm = b{3}; sm = zeros(T, 1);
    p('\n(B) %s: each term less log AU_YER''s share of it is not separable, so terms are printed in log levels, x100; the share is 100*Q/YER\n', b{1});
    p('%-40s %10s %10s %10s %12s %12s\n', 'term', 'Q1', 'Q100', 'Q200', 'chg Q1-100', 'chg Q100-200');
    for k = 1:size(tm, 1), x = 100*tm{k, 2}; sm = sm + tm{k, 2}; p('%-40s %+10.3f %+10.3f %+10.3f %+12.3f %+12.3f\n', tm{k, 1}, x([1 100 200]), x(100)-x(1), x(200)-x(100)); end
    p('%-40s %10s %10s %10s %+12.3f %+12.3f\n', 'log AU_YER (x100)', '', '', '', 100*(ly(100)-ly(1)), 100*(ly(200)-ly(100)));
    p('%-40s %+10.3f %+10.3f %+10.3f\n', 'share 100*Q/YER', 100*exp(lq([1 100 200]) - ly([1 100 200])));
    p('identity check max |log Q - sum of terms| = %.2e\n', max(abs(lq - sm)));
    p('mean growth %%/q, Q161-200: Q %+.4f, YER %+.4f\n', 100*(lq(200)-lq(160))/40, 100*(ly(200)-ly(160))/40);
end
qmt = X('AU_QM_TREND'); els = V(s0, 'AU_ELS_L');
p('mean growth %%/q of AU_QM_TREND and AU_ELS_L, Q1-100 / Q101-200: %+.4f %+.4f / %+.4f %+.4f\n', 100*(qmt(100)-qmt(1))/99, ...
  100*(els(100)-els(1))/99, 100*(qmt(200)-qmt(100))/100, 100*(els(200)-els(100))/100);
ih = V(s0, 'AU_IH'); kh = V(s0, 'AU_KH');
p('dwelling stock: mean growth %%/q of AU_KDW_L Q161-200 %+.4f; AU_IH/AU_KH at Q1, Q100, Q200: %.5f %.5f %.5f (au_delta_h %.5f)\n', 100*(kdw(200)-kdw(160))/40, ...
  ih([1 100 200]) ./ kh([1 100 200]), P0(pix('au_delta_h')));

%% (C) resource share of exports
r = [last, last+1, last+40];
nx = s0.AU_EN_X_RES(r).data + s0.AU_EN_X_AG(r).data + s0.AU_EN_X_NR(r).data;
p('\n(C) RESOURCE SHARE OF EXPORTS at %s (last history) / Q1 / Q40\n', char(last));
p('real     AU_X_RES/AU_X                 %8.4f %8.4f %8.4f   (sum of the three parts / AU_X: %.6f)\n', s0.AU_X_RES(r).data ./ s0.AU_X(r).data, ...
  (s0.AU_X_RES(last).data + s0.AU_X_AG(last).data + s0.AU_X_NR(last).data) / s0.AU_X(last).data);
p('nominal  AU_EN_X_RES/(RES+AG+NR)       %8.4f %8.4f %8.4f\n', s0.AU_EN_X_RES(r).data ./ nx);

%% (D) cumulated history residual of AU_E_L
H = s0.dates(1):last; e = s0.AU_E_L(H).data; sg = s0.AU_S_GAP(H).data + s0.AU_S_BAR(H).data; pq = s0.AU_PQ_NM_CYC(H).data; pf = s0.AU_PCM_F_L(H).data;
res = [NaN; diff(e) - diff(sg) - diff(pq) + diff(pf)];
ok = find(isfinite(res)); i1 = ok(1); i2 = ok(end);
p('\n(D) HISTORY RESIDUAL OF AU_E_L (per cent; res = dE - d(S_GAP+S_BAR) - dPQ_NM_CYC + dPCM_F_L)\n');
p('finite from %s to %s (%d quarters, %d gaps): cumulated %+.3f; mean |res| %.3f; max |res| %.3f\n', char(H(i1)), char(H(i2)), numel(ok), i2-i1+1-numel(ok), ...
  sum(res(ok)), mean(abs(res(ok))), max(abs(res(ok))));
i93 = find(H >= dates('1993Q1'), 1); c93 = res(i93:end); c93 = c93(isfinite(c93));
p('from 1993Q1: cumulated %+.3f over %d quarters\n', sum(c93), numel(c93));

%% (E) commodity arm, fuel leg
CT = readtable(fullfile(root, 'probes', 'class_table_paths.csv'), 'HeaderLines', 1, 'TextType', 'string');
ctv = @(arm, leg) table2array(CT(CT.arm == arm & CT.leg == leg & CT.regime == "R0", 4:end));
ecom = {'res_AU_PCOM_BAR', 'res_AU_PCOM_STEP'}; scom = log(1.10);
shockX = @(Xb, ex, sz, shp) addshock(Xb, exon, ex, sz, shp);
p('\n(E) PERMANENT COMMODITY PRICE +10 %% (lr_probe.m eps_tot_perm: res_AU_PCOM_BAR + res_AU_PCOM_STEP, log(1.10) at Q1)\n');
for fp = [1 0]
    M_.params = P0; if fp == 0, M_.params(pix('au_beta_fp')) = 0; end
    b0 = sim(innov0.data); b1 = sim(shockX(innov0.data, ecom, scom, 'res'));
    dpi = V(b1, 'AU_PI_AU') - V(b0, 'AU_PI_AU'); yy = filter(ones(4, 1), 1, dpi); g = 100*(log(V(b1, 'AU_YER')) - log(V(b0, 'AU_YER')));
    [~, ig] = max(abs(g(1:200)));
    p('au_beta_fp = %.4f: CPI qtr dev Q1 %+.4f Q2 %+.4f pp; CPI y/y Q4 %+.4f; min y/y Q1..Q40 %+.4f; GDP extremum Q1..Q200 %+.4f @Q%d\n', M_.params(pix('au_beta_fp')), dpi(1), dpi(2), yy(4), min(yy(4:40)), g(ig), ig);
    if fp == 1
        c = ctv("eps_tot_perm", "cpi_inflation_qtr_pp"); cg = ctv("eps_tot_perm", "gdp_pct");
        p('  CONTROL vs class_table_paths.csv R0: CPI qtr Q1 %+.4f (CT %+.4f), GDP Q20 %+.4f (CT %+.4f), Q80 %+.4f (CT %+.4f)\n', dpi(1), c(1), g(20), cg(20), g(80), cg(80));
        nf = V(b1, 'AU_NFA_GDP') - V(b0, 'AU_NFA_GDP');
        p('  AU_NFA_GDP deviation (its own unit):'); p(' Q%d %+.3f', [QQ; nf(QQ)']); p(' | Q4 %+.3f Q40 %+.3f Q80 %+.3f | min %+.3f @Q%d\n', nf(4), nf(40), nf(80), min(nf), find(nf == min(nf), 1));
        ug = V(b1, 'AU_U_GAP') - V(b0, 'AU_U_GAP');   % RERUN_87A34 addition (W06b_other.tex:234): the R0 unemployment-gap deviation, mean over Q361-Q400
        p('  AU_U_GAP deviation (pp): mean Q361-Q400 %+.6f | Q160 %+.6f Q200 %+.6f Q360 %+.6f Q400 %+.6f\n', mean(ug(361:400)), ug(160), ug(200), ug(360), ug(400));
    end
end
M_.params = P0;

%% (F) supply arms, user-cost relative-price leg
SUP = {'eps_pop_bar_B', {'AU_POP_L', 'AU_NSUP_L', 'AU_LSUP_L'}, 0.01; 'eps_part_bar', {'AU_NSUP_L', 'AU_LSUP_L'}, 0.01; 'eps_hours_bar', {'AU_LSUP_L'}, 0.01; ...
       'eps_ustar_A', {'AU_UBAR'}, -1; 'eps_eff_bar', {'AU_EFF_L'}, 0.01};   % lr_probe.m:98-102
p('\n(F) HOME SUPPLY ARMS (permanent level shifts, lr_probe.m:98-102): AU_KB_NM deviation %%, shipped and with au_rkb_rpk = 0 (shipped %.4f)\n', P0(pix('au_rkb_rpk')));
p('%-15s | %9s %9s %9s %9s | %9s %9s %9s %9s\n', 'arm', 'Q100', 'Q160', 'Q200', 'Q400', 'rpk0 Q100', 'Q160', 'Q200', 'Q400');
for k = 1:size(SUP, 1)
    out = [];
    for rp = [1 0]
        M_.params = P0; if rp == 0, M_.params(pix('au_rkb_rpk')) = 0; end
        b0 = sim(innov0.data); b1 = sim(shockX(innov0.data, SUP{k, 2}, SUP{k, 3}, 'level'));
        d = 100*(log(V(b1, 'AU_KB_NM')) - log(V(b0, 'AU_KB_NM'))); out = [out, d([100 160 200 400])']; %#ok<AGROW>
    end
    p('%-15s | %+9.4f %+9.4f %+9.4f %+9.4f | %+9.4f %+9.4f %+9.4f %+9.4f\n', SUP{k, 1}, out);
end
M_.params = P0;

%% (G) policy-rule settings
pb = fileread(fullfile(root, 'blocks', 'policy_block_report.txt'));
t1 = regexp(pb, 'CONDITIONAL OLS \(ROW E1-pol\)[^:]*:\s*rho \+([0-9.]+)[^,]*, pi_r \+([0-9.]+)', 'tokens', 'once');
t2 = regexp(pb, 'without the floor quarters [^ ]+ is ([0-9.]+)', 'tokens', 'once');
assert(~isempty(t1) && ~isempty(t2), 'rw_todo_probe: policy_block_report.txt estimates not found');
rhoE = str2double(t1{1}); piE = str2double(t1{2}); rhoX = str2double(t2{1});
ir = pix('au_taylor_rho'); ip = pix('au_taylor_pi_r'); iu = pix('au_taylor_u_r');
lrp = P0(ip)/(1-P0(ir)); lru = P0(iu)/(1-P0(ir));
SET = {'calibrated (shipped)', P0(ir), P0(ip), P0(iu); 'excl. lower bound, rescaled', rhoX, lrp*(1-rhoX), lru*(1-rhoX); ...
       'full sample, rescaled', rhoE, lrp*(1-rhoE), lru*(1-rhoE); 'full sample, as estimated', rhoE, piE, P0(iu)};
ARMI = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')];
p('\n(G) +100 BP FOR ONE QUARTER (res_AU_I_GAP + its belief partner, 0.25 at Q1), R0, four settings of the live rule; the belief core''s rate law is unchanged\n');
p('long-run responses of the shipped rule: inflation %+.4f, unemployment %+.4f\n', lrp, lru);
p('%-28s %7s %8s %8s | %8s %4s %8s %8s %9s %8s | %7s %7s %7s\n', 'setting', 'rho', 'phi_pi', 'phi_u', 'GDP min', '@Q', 'C min', 'IB min', 'CPIyy min', 'u max', 'i Q8', 'i Q16', 'i Q32');
for k = 1:size(SET, 1)
    M_.params = P0; M_.params([ir ip iu]) = [SET{k, 2:4}];
    b0 = sim(innov0.data); b1 = sim(shockX(innov0.data, ARMI, 0.25, 'res'));
    dl = @(n) 100*(log(V(b1, n)) - log(V(b0, n)));
    g = dl('AU_YER'); c = dl('AU_HH_COR'); ib = dl('AU_IB'); u = V(b1, 'AU_U') - V(b0, 'AU_U');
    yy = filter(ones(4, 1), 1, V(b1, 'AU_PI_AU') - V(b0, 'AU_PI_AU')); ia = 4*(V(b1, 'AU_I_AU') - V(b0, 'AU_I_AU'));
    W = 1:40; [gm, gq] = min(g(W));
    p('%-28s %7.4f %8.5f %8.5f | %+8.4f %4d %+8.4f %+8.4f %+9.4f %+8.4f | %+7.4f %+7.4f %+7.4f\n', SET{k, 1}, SET{k, 2:4}, gm, gq, min(c(W)), min(ib(W)), min(yy(4:40)), max(u(W)), ia([8 16 32]));
    if k == 1
        cg = ctv("eps_i", "gdp_pct"); cu = ctv("eps_i", "unemployment_rate_pp");
        p('  CONTROL vs class_table_paths.csv R0: GDP min Q1..Q40 %+.4f (CT %+.4f), u max %+.4f (CT %+.4f)\n', gm, min(cg(W)), max(u(W)), max(cu(W)));
    end
end
M_.params = P0;
p('\nRW TODO PROBE: DONE\n'); fclose(fid);
fprintf('RW TODO PROBE: DONE -- model %s\n', sha(1:12));

function Xo = addshock(Xb, exon, ex, sz, shp)
Xo = Xb; n = size(Xb, 1);
switch shp, case 'res', s = [1; zeros(n-1, 1)]; case 'level', s = ones(n, 1); end
for e = ex
    ie = find(strcmp(exon, e{1}), 1); assert(~isempty(ie), 'rw_todo_probe: %s is not an exogenous of the backward model', e{1});
    Xo(:, ie) = Xo(:, ie) + sz*s;
end
end
