function nw_est(out)
% nw_est -- row NW Tier 0 in the consumption host's own frame (the w_est.m frame, consumption_review_2026-11-03/tools): the ABS household wealth gap
% (ECB-BASE HHW = GHW + FA - L over disposable income, HP gap; build_household_nw_q.py) against the record's RBA E2 gap, and the share-weighted law on
% the model's own component histories. Env: W_CLONE (clone root), NW_CSV (the builder's csv), NW_S ("s_g s_f s_l"). Token 'NW EST: DONE'.
% Controls: the host at the record reproduces the history residual (printed); the record's wealth term is netted out exactly as w_est.m does.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = getenv('W_CLONE'); cd(fullfile(R, 'auspac', 'model')); addpath(fullfile(R,'auspac')); addpath(fullfile(R,'auspac','parity')); addpath(fullfile(R,'auspac','probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
f = fopen(out, 'w'); p = @(varargin) fprintf(f, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x,k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
ec = pv('au_ecm_pac_consumption'); l1 = pv('au_hh_cor_pac_L1'); aw = pv('au_c_w');
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)];
d = equation.evaluate(init, {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'});
pe = d.pe_ocor.data + pv('au_c_tw_i')*d.pe_i_gap.data + pv('au_c_tw_pi')*d.pe_pi_gap.data + pv('au_c_tw_yh')*d.pe_yh.data + pv('au_c_tw_tau')*d.pe_c_tau.data;
oc = g('AU_HH_OCOR_L'); gn = pv('pac_consumption_component1_pac_growth_neutrality_correction')*(L(oc,1)-L(oc,2));
ctw = @(x) x - L(x,1);
X = pv('b3_c')*g('AU_Y_GAP') + pv('alpha_c_wb')*L(ctw(g('AU_WT_H_REAL_GAP')),1) + pv('au_c_dsr')*ctw(g('AU_DSR_GAP')) + pv('au_c_dep')*ctw(g('AU_DEP_INC_GAP')) + pv('au_c_trwb')*L(ctw(g('AU_TR_H_REAL_GAP')),1);
T = g('AU_HH_TARGET'); W0 = g('AU_WEALTH_GAP');
host = ec*(L(T,1)-L(lc,1)) + l1*L(dlc,1) + X + pe + gn;
e0 = dlc - host; okh = isfinite(e0);
p('NW EST on %s | EC %.3f L1 %.3f record a_w %.4f | host residual on history: max abs %.3e\n', R, ec, l1, aw, max(abs(e0(okh))));
% the ABS series on the model's quarters, carried flat beyond its end (the SP.M1a convention)
Tn = readtable(getenv('NW_CSV'), 'TextType', 'string'); Wn = nan(n,1); Gh = nan(n,1);
for i = 1:n, j = find(Tn.date == string(q{i}), 1); if ~isempty(j), Wn(i) = Tn.nw_gap(j); Gh(i) = Tn.ghw_gap(j); end, end
jl = find(isfinite(Wn), 1, 'last'); il = find(strcmp(q, char(last))); if isempty(il), il = n; end
Wn(jl+1:il) = Wn(jl); Gh(jl+1:il) = Gh(jl);
ok = isfinite(Wn) & isfinite(W0);
p('ABS nw_gap vs the record history AU_WEALTH_GAP (RBA E2): corr %.4f, sd %.4f / %.4f, %s..%s\n', corr(Wn(ok), W0(ok)), std(Wn(ok)), std(W0(ok)), q{find(ok,1)}, q{find(ok,1,'last')});
% the share-weighted law on the model's component histories, one lag as the record law
s = str2num(getenv('NW_S')); sg = s(1); sf = s(2); sl = s(3); %#ok<ST2NM>
PH = g('AU_PH_GAP'); YH = g('AU_YH_DIS_REP'); FW = g('AU_FWSTOCK_GAP'); DY = g('AU_D2Y_GAP');
hpg = @(x) x - hp1600(x);
Z = sg*(L(PH,1) - L(YH,1)) + sf*L(FW,1) - sl*L(DY,1);
Zhp = sg*(L(PH,1) - L(hpg(YH),1)) + sf*L(FW,1) - sl*L(DY,1);
Zold = pv('au_kappa_ph')*L(PH,1) + pv('au_kappa_ihq')*(L(log(g('AU_IH')),1)-L(g('AU_IH_O'),1)) - pv('au_kappa_debt')*L(DY,1) + pv('au_kappa_fw')*L(FW,1);
Wold = pv('au_rho_wlth')*L(W0,1) + (1-pv('au_rho_wlth'))*Zold;
k = isfinite(Wn) & isfinite(Z) & isfinite(Zhp) & isfinite(Wold);
p('\nLAW vs DATA, one-step, %s..%s (%d q)\n', q{find(k,1)}, q{find(k,1,'last')}, sum(k));
p('  record law (rho 0.9, the four calibrated legs) vs record history: residual sd %.5f (sd of history %.5f)\n', std(W0(k)-Wold(k)), std(W0(k)));
p('  share law, income raw DIS_REP: residual sd %.5f, corr(law, ABS) %.4f\n', std(Wn(k)-Z(k)), corr(Wn(k), Z(k)));
p('  share law, income HP-gapped:   residual sd %.5f, corr(law, ABS) %.4f\n', std(Wn(k)-Zhp(k)), corr(Wn(k), Zhp(k)));
kk = isfinite(Gh) & isfinite(PH) & isfinite(YH);
p('  housing leg: ABS ghw_gap vs PH_GAP - DIS_REP corr %.4f; vs PH_GAP - HP(DIS_REP) corr %.4f; vs PH_GAP alone corr %.4f; sd DIS_REP %.4f, HP-gapped %.4f\n', ...
  corr(Gh(kk), PH(kk)-YH(kk)), corr(Gh(kk), PH(kk)-hpg_k(YH,kk)), corr(Gh(kk), PH(kk)), std(YH(kk)), std(hpg_k(YH,kk)));
% the weight, host frame: y = EC*a*W(-2) + EC*const + COVID dummies (+ 2008Q4 step, + trend)
tt = (1:n)'; cv = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}; D = cell2mat(cellfun(@(x) double(strcmp(q,x)), cv, 'UniformOutput', false));
i08 = find(strcmp(q,'2008Q4')); stp = L(double(tt>=i08),1); trd = L(tt-i08,1);
yb = dlc - host + ec*aw*L(W0,2);
p('\nWEIGHT, host frame y = EC*a*W(-2) + EC*const + COVID dummies; t against 0 and against the record %.4f and ECB-BASE 0.078\n', aw);
for wv = {'ABS nw_gap (row NW)', Wn; 'record E2 wealth_gap', W0}'
  Wx = wv{2};
  for sp = 1:3
    switch sp, case 1, A = [ec*L(Wx,2) ec*ones(n,1) D]; nm = 'no det'; case 2, A = [ec*L(Wx,2) ec*ones(n,1) ec*stp D]; nm = '+step'; case 3, A = [ec*L(Wx,2) ec*ones(n,1) ec*stp ec*trd D]; nm = '+step+trend'; end
    kz = all(isfinite([yb A]),2); [b,se] = ols2(yb(kz), A(kz,:));
    p('  %-22s %-12s a %+.4f se %.4f t %+.2f | t vs rec %+.2f | t vs 0.078 %+.2f | N %d\n', wv{1}, nm, b(1), se(1), b(1)/se(1), (b(1)-aw)/se(1), (b(1)-0.078)/se(1), sum(kz));
  end
end
dropc = any(D,2); Tx = T - aw*L(W0,1);
p('\nLONG-RUN FORM, c - target_ex_wealth = const + a*W(-1) + 2 leads/lags of dW, ex COVID, Newey-West 4\n');
for wv = {'ABS nw_gap (row NW)', Wn; 'record E2 wealth_gap', W0}'
  y = lc - Tx; x = L(wv{2},1); dx = x - L(x,1); Zd = [L(dx,2) L(dx,1) dx [dx(2:end);nan] [dx(3:end);nan;nan]];
  kz = all(isfinite([y x Zd]),2) & ~dropc; A = [x(kz) ones(sum(kz),1) Zd(kz,:)]; [b,~,e] = ols2(y(kz), A); s2 = nw(A, e, 4);
  p('  %-22s a %+.4f t %+.2f t vs rec %+.2f | resid AR1 %.3f | N %d\n', wv{1}, b(1), b(1)/s2(1), (b(1)-aw)/s2(1), e(1:end-1)\e(2:end), sum(kz));
end
p('\nNW EST: DONE\n'); fclose(f);
end
function y = hpg_k(x, k), y = nan(size(x)); y(k) = x(k) - hp1600(x(k)); end
function tau = hp1600(x)
tau = nan(size(x)); k = isfinite(x); y = x(k); m = numel(y); if m < 5, return, end
Dm = spdiags(repmat([1 -2 1], m-2, 1), 0:2, m-2, m); tau(k) = (speye(m) + 1600*(Dm'*Dm)) \ y;
end
function [b,se,e] = ols2(y,X), b = X\y; e = y-X*b; s2 = e'*e/(numel(y)-size(X,2)); se = sqrt(diag(s2*inv(X'*X))); end
function s = nw(X,e,m)
k = X.*e; S = k'*k; for j=1:m, G = k(j+1:end,:)'*k(1:end-j,:); S = S + (1-j/(m+1))*(G+G'); end
B = inv(X'*X); s = sqrt(diag(B*S*B));
end
