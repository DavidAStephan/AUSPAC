function mc_host_t0(out)
% mc_host_t0 -- programme MC Tier 0 for rows MC1, MC2, MC3 (register §1.-1126), each in its host's own frame on the record's history (the w_est.m frame:
% compile the live joint, auspac_baseline's history, equation.evaluate for the PAC expectation terms; every other term held at the record).
% Controls: each host at the record reproduces its stored residual where init carries it (printed).
% BARS (fixed before the run; COVID quarters 2020Q1-2021Q4 dummied):
%  MC1 business investment target on ACTUAL output (ECB-MC: K*/Y x Y): the host residual regressed on ec*(log YER(-1) - AU_ELS_L(-1)), demeaned and
%      de-trended: BUILT iff the loading k > 0 with t >= 2 AND k not rejected against 1 (|t vs 1| < 2).
%  MC2 export short run in CHANGES (ECB-MC) not LEVELS: nested regression of the host net of its EC, momentum and farm terms on the level terms
%      (YHAT_US, S_GAP)/100/(1-w_res) and their changes: BUILT iff both level terms |t| < 2 in the nested fit AND the change-only fit's residual s.e. is
%      no larger than the level-only fit's.
%  MC3 the price host's demand-gap slope au_pq_ygap_sr 0.1544 (FR-BDF beta2, calibrated, DH4 §1.-673): CHANGED iff the held-frame estimate is positive
%      with t >= 2 AND rejects 0.1544 (|t vs 0.1544| >= 2); otherwise disclosed. Token 'MC HOST T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC'; cd(fullfile(R, 'auspac', 'model')); addpath(fullfile(R,'auspac')); addpath(fullfile(R,'auspac','parity')); addpath(fullfile(R,'auspac','probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
f = fopen(out, 'w'); p = @(varargin) fprintf(f, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, innov0, exon, last] = auspac_baseline(40);');
cres = 'not run'; try, [ii, info] = checkdatabaseforinversion(init, M_); [cres, ~] = calibrateresiduals(ii(ii.dates(1)+2:last), info, M_); catch err, cres = err.message; end
RS = rescontainer({init, cres, exon}); p('control containers: %s\n', RS.desc);
q = init.dates.strings; q = q(:); n = numel(q); L = @(x,k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
cv = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}; D = cell2mat(cellfun(@(x) double(strcmp(q,x)), cv, 'UniformOutput', false));
tt = (1:n)';
d = equation.evaluate(init, {'pe_ibnm_o','pe_ibhat','pe_pq_o','pe_pq_hat'});
p('MC HOST T0 | live joint, %s | history %s..%s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), q{1}, char(last));
% ---------------- MC1
lib = log(g('AU_IB_NM')); dib = [nan; diff(lib)]; ec = pv('au_ecm_pac_binv');
h1 = ec*(L(g('AU_IB_NM_TARGET'),1) - L(lib,1)) + pv('au_ib_nm_pac_L1')*L(dib,1) + pv('au_ib_nm_pac_L2')*L(g('AU_DLN_IB1'),1) + d.pe_ibnm_o.data ...
     + pv('pac_binv_component1_pac_growth_neutrality_correction')*L([nan; diff(g('AU_IB_NM_O'))],1) + pv('au_binv_hat_w')*d.pe_ibhat.data ...
     + pv('au_binv_df')*g('AU_DF_G') + pv('au_binv_kacc')*L(g('AU_Q_GAP'),1);
r1 = dib - h1; ctl(p, 'MC1 business investment', r1, RS, q, 'res_AU_IB_NM');
yv = log(g('AU_YER')) - g('AU_ELS_L'); k = isfinite(yv) & isfinite(r1); bb = [ones(n,1) tt]; yd = nan(n,1); yd(k) = yv(k) - bb(k,:)*(bb(k,:)\yv(k));
X = [ec*L(yd,1) ones(n,1) D]; kk = all(isfinite([r1 X]),2); [b,se] = ols1(r1(kk), X(kk,:));
p('MC1: residual on ec*(log YER - ELS)(-1), de-meaned and de-trended: k %+.3f (s.e. %.3f, t %+.2f, t vs 1 %+.2f), N %d, sd of the regressor %.4f\n', b(1), se(1), b(1)/se(1), (b(1)-1)/se(1), sum(kk), std(yd(kk)));
X = [ec*L(yd,1) ec*L(g('AU_RKB_GAP'),1) ones(n,1) D]; kk = all(isfinite([r1 X]),2); [b,se] = ols1(r1(kk), X(kk,:));
p('     with the user-cost gap beside it (record loads it at sigma inside the smoothed HAT): k %+.3f (t %+.2f), user cost %+.4f (t %+.2f)\n', b(1), b(1)/se(1), b(2), b(2)/se(2));
% ---------------- MC2
lx = log(g('AU_X_NR')); dx = [nan; diff(lx)]; w = pv('au_w_x_res'); gx = pv('au_g_x')/100;
y2 = dx - (gx + pv('au_ecm_pac_x')*L(g('AU_X_NR_GAP'),1) + pv('au_x_pac_L1')*(L(dx,1) - gx) + pv('au_x_ag_val')*g('AU_X_AG_USE')/(1-w));
r2 = y2 - (pv('au_x_us')*g('AU_YHAT_US')/100 + pv('au_x_fx')*g('AU_S_GAP')/100)/(1-w); ctl(p, 'MC2 non-resource exports', r2, RS, q, 'res_AU_X_NR');
lv = [g('AU_YHAT_US') g('AU_S_GAP')]/100/(1-w); ch = [nan(1,2); diff(lv)];
fits = {'LEVEL only (record form)', [lv ones(n,1) D]; 'CHANGE only (ECB-MC form)', [ch ones(n,1) D]; 'NESTED', [lv ch ones(n,1) D]};
kk = all(isfinite([y2 fits{3,2}]),2);
for j = 1:3
    [b,se,e] = ols1(y2(kk), fits{j,2}(kk,:)); s2 = sqrt(e'*e/(sum(kk)-size(fits{j,2},2)));
    if j == 1, p('MC2 %-27s YHAT_US %+.4f (t %+.2f) [record %.3f], S_GAP %+.4f (t %+.2f) [record %.3f]; residual s.e. %.5f, N %d\n', fits{j,1}, b(1), b(1)/se(1), pv('au_x_us'), b(2), b(2)/se(2), pv('au_x_fx'), s2, sum(kk)); end
    if j == 2, p('MC2 %-27s dYHAT_US %+.4f (t %+.2f), dS_GAP %+.4f (t %+.2f); residual s.e. %.5f\n', fits{j,1}, b(1), b(1)/se(1), b(2), b(2)/se(2), s2); end
    if j == 3, p('MC2 %-27s levels YHAT_US %+.4f (t %+.2f), S_GAP %+.4f (t %+.2f); changes %+.4f (t %+.2f), %+.4f (t %+.2f); residual s.e. %.5f\n', fits{j,1}, b(1), b(1)/se(1), b(2), b(2)/se(2), b(3), b(3)/se(3), b(4), b(4)/se(4), s2); end
end
% ---------------- MC3
lp = log(g('AU_PQ_NM')); dp = [nan; diff(lp)]; ys = pv('au_pq_ygap_sr');
h3 = pv('au_ecm_pac_pq')*(L(g('AU_PQ_TARGET'),1) - L(lp,1)) + pv('au_pq_pac_L1')*L(dp,1) + d.pe_pq_o.data ...
     + pv('pac_pq_component1_pac_growth_neutrality_correction')*L([nan; diff(g('AU_PQ_O'))],1) + pv('au_pq_hat_tw')*d.pe_pq_hat.data ...
     + g('AU_PIW_GAP')*pv('au_pq_ulc_sr')/100 + pv('au_pq_rer')*L(g('AU_RER_PQ_GAP'),1) + ys*g('AU_YHAT_NM_DEM') + pv('au_pq_uck_sr')*[nan; diff(g('AU_RKB_GAP'))];
r3 = dp - h3; ctl(p, 'MC3 non-mining VA price', r3, RS, q, 'res_AU_PQ_NM');
y3 = r3 + ys*g('AU_YHAT_NM_DEM'); X = [g('AU_YHAT_NM_DEM') ones(n,1) D]; kk = all(isfinite([y3 X]),2); [b,se] = ols1(y3(kk), X(kk,:));
p('MC3 HELD frame: demand-gap slope %+.4f (s.e. %.4f, t %+.2f, t vs record %.4f %+.2f), N %d\n', b(1), se(1), b(1)/se(1), ys, (b(1)-ys)/se(1), sum(kk));
y3f = r3 + ys*g('AU_YHAT_NM_DEM') + g('AU_PIW_GAP')*pv('au_pq_ulc_sr')/100 + pv('au_pq_rer')*L(g('AU_RER_PQ_GAP'),1);
X = [g('AU_YHAT_NM_DEM') g('AU_PIW_GAP')/100 L(g('AU_RER_PQ_GAP'),1) ones(n,1) D]; kk = all(isfinite([y3f X]),2); [b,se] = ols1(y3f(kk), X(kk,:));
p('MC3 FREE short run: demand gap %+.4f (t %+.2f), wage gap %+.4f (t %+.2f) [record %.4f], RER %+.5f (t %+.2f) [record %.5f]\n', b(1), b(1)/se(1), b(2), b(2)/se(2), pv('au_pq_ulc_sr'), b(3), b(3)/se(3), pv('au_pq_rer'));
p('MC HOST T0: DONE\n'); fclose(f);
end
function ctl(p, nm, r, RS, q, rn)
% the control: the host rebuilt here against the residual the baseline calibrated for it (calibrateresiduals), matched by quarter
k = isfinite(r); hit = false;
for j = 1:numel(RS.c)
    c = RS.c{j}; if ~isa(c, 'dseries') || ~any(strcmp(c.name, rn)), continue, end
    cq = c.dates.strings; cq = cq(:); [~, ia, ib] = intersect(q, cq, 'stable'); rs = nan(numel(q),1); v = c.(rn).data; rs(ia) = v(ib);
    kk = k & isfinite(rs) & rs ~= 0;
    if any(kk), p('%s CONTROL [%s]: max |host - calibrated %s| %.2e over %d q (sd host %.5f, sd calibrated %.5f)\n', nm, RS.n{j}, rn, max(abs(r(kk) - rs(kk))), sum(kk), std(r(kk)), std(rs(kk))); hit = true; end
end
if ~hit, p('%s CONTROL: NOT REPRODUCED -- no container carries %s over the history; host residual sd %.5f over %d q\n', nm, rn, std(r(k)), sum(k)); end
end
function RS = rescontainer(c)
RS.c = c; RS.n = {'init','calibrateresiduals(init)','exon'}; d = cell(1,3);
for j = 1:3, x = c{j}; if isa(x,'dseries'), d{j} = sprintf('%s dseries %s..%s %d series', RS.n{j}, char(x.dates(1)), char(x.dates(end)), numel(x.name)); else, d{j} = sprintf('%s %s', RS.n{j}, class(x)); end, end
RS.desc = strjoin(d, ' | ');
end
function [b, se, e] = ols1(y, X), b = X\y; e = y - X*b; s2 = e'*e/(numel(y)-size(X,2)); se = sqrt(diag(s2*inv(X'*X))); end
