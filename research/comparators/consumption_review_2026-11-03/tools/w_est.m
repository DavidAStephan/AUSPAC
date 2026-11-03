function w_est(out)
% w_est -- wealth leg of the consumption target on Australian data, Tier 0 in the host's own frame, on the CT clone. Weight estimated on a grid of the smoother rho, EC 0.12 and L1 and every other leg held at the record.
% Controls: the rebuilt W at the record rho equals the history AU_WEALTH_GAP; the host at the record reproduces the history residual. Token 'WEALTH EST: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = getenv('W_CLONE'); cd(fullfile(R, 'auspac', 'model')); addpath(fullfile(R,'auspac')); addpath(fullfile(R,'auspac','parity')); addpath(fullfile(R,'auspac','probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
f = fopen(out, 'w'); p = @(varargin) fprintf(f, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n));
evalc('[init, ~, ~, last] = auspac_baseline(40);');
q = init.dates.strings; q = q(:); n = numel(q); L = @(x,k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
ec = pv('au_ecm_pac_consumption'); l1 = pv('au_hh_cor_pac_L1'); aw = pv('au_c_w'); rw = pv('au_rho_wlth');
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)];
d = equation.evaluate(init, {'pe_ocor','pe_i_gap','pe_pi_gap','pe_yh','pe_c_tau'});
pe = d.pe_ocor.data + pv('au_c_tw_i')*d.pe_i_gap.data + pv('au_c_tw_pi')*d.pe_pi_gap.data + pv('au_c_tw_yh')*d.pe_yh.data + pv('au_c_tw_tau')*d.pe_c_tau.data;
oc = g('AU_HH_OCOR_L'); gn = pv('pac_consumption_component1_pac_growth_neutrality_correction')*(L(oc,1)-L(oc,2));
ctw = @(x) x - L(x,1);
X = pv('b3_c')*g('AU_Y_GAP') + pv('alpha_c_wb')*L(ctw(g('AU_WT_H_REAL_GAP')),1) + pv('au_c_dsr')*ctw(g('AU_DSR_GAP')) + pv('au_c_dep')*ctw(g('AU_DEP_INC_GAP')) + pv('au_c_trwb')*L(ctw(g('AU_TR_H_REAL_GAP')),1);
T = g('AU_HH_TARGET'); W0 = g('AU_WEALTH_GAP');
host = ec*(L(T,1)-L(lc,1)) + l1*L(dlc,1) + X + pe + gn;
e0 = dlc - host; okh = isfinite(e0);
rs = NaN(n,1); if isprop(init,'name') && any(strcmp(init.name,'res_AU_HH_COR')), rs = g('res_AU_HH_COR'); end; c1 = max(abs(e0(okh))); 
p('WEALTH EST on the clone | EC %.3f L1 %.3f a_w %.4f rho %.2f | implied host residual on history: max abs %.3e, sd ex-COVID below\n', ec, l1, aw, rw, c1);
Zh = pv('au_kappa_ph')*L(g('AU_PH_GAP'),1) + pv('au_kappa_ihq')*(L(log(g('AU_IH')),1)-L(g('AU_IH_O'),1)) - pv('au_kappa_debt')*L(g('AU_D2Y_GAP'),1);
Zf = pv('au_kappa_fw')*L(g('AU_FWSTOCK_GAP'),1);
try, rW = g('res_AU_WEALTH'); catch, rW = zeros(n,1); end; rW(~isfinite(rW)) = 0;
sm = @(Z,rho) filt_w(Z, rho, n);
W9 = rw*L(W0,1) + (1-rw)*(Zh+Zf); ok = isfinite(W9) & isfinite(W0); i1 = find(ok,1);
rimp = W0 - W9; rimp(~isfinite(rimp)) = 0;
p('one-step law at the record rho vs history AU_WEALTH_GAP from %s: implied residual minus res_AU_WEALTH max|diff| %.3e; implied residual sd %.5f max %.4f; sd W %.4f\n', q{i1}, max(abs(rimp(i1:end)-rW(i1:end))), std(rimp(i1:end)), max(abs(rimp)), std(W0(ok)));
tt = (1:n)'; cv = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}; D = cell2mat(cellfun(@(s) double(strcmp(q,s)), cv, 'UniformOutput', false));
yb = dlc - host + ec*aw*L(W0,2);      % the host net of the record's wealth term
Tx = T - aw*L(W0,1);                  % the target without wealth (long-run form)
rhos = [0 0.25 0.5 0.7 0.8 0.9 0.95];
p('\nHOST FORM, y = EC*a*W(-2) + EC*const + COVID dummies (2020Q1-2021Q4) + e; a against the record %.4f\n', aw);
p('%-5s %-9s %-7s %-8s %-9s %-7s %-9s %-9s %-7s %-9s %-7s %-10s\n','rho','a','t','t vs rec','a_h','t','a_f','t','','R2-gain','N','SSR');
for r = rhos
    Wr = sm(Zh+Zf, r); Wh = sm(Zh, r); Wf = sm(Zf, r); rg = ec*[L(Wr,2) ones(n,1)]; Dz = D; k = all(isfinite([yb rg]),2);
    [b,se,e] = ols2(yb(k), [rg(k,:) Dz(k,:)]);
    rg2 = ec*[L(Wh,2) L(Wf,2) ones(n,1)]; [b2,se2] = ols2(yb(k), [rg2(k,:) Dz(k,:)]);
    [~,~,e0x] = ols2(yb(k), [ec*ones(sum(k),1) Dz(k,:)]);
    p('%-5.2f %+9.4f %+7.2f %+8.2f %+9.4f %+7.2f %+9.4f %+7.2f %-7s %-9.4f %-7d %.5e\n', r, b(1), b(1)/se(1), (b(1)-aw)/se(1), b2(1), b2(1)/se2(1), b2(2), b2(2)/se2(2), '', 1-(e'*e)/(e0x'*e0x), sum(k), e'*e);
end
p('\nHOUSING ONLY, smoother on the housing composite, target step 2008Q4 and trend sensitivities, a against the record\n');
i08 = find(strcmp(q,'2008Q4')); stp = L(double(tt>=i08),1); trd = L(tt-i08,1);
for r = rhos
    Wh = sm(Zh,r); Wa = sm(Zh+Zf,r); k = all(isfinite([yb L(Wh,2)]),2);
    AA=[ec*L(Wh,2) ec*ones(n,1) D]; [b,se] = ols2(yb(k), AA(k,:)); AA=[ec*L(Wh,2) ec*ones(n,1) ec*stp D]; [b1,se1] = ols2(yb(k), AA(k,:)); AA=[ec*L(Wh,2) ec*ones(n,1) ec*stp ec*trd D]; [b2,se2] = ols2(yb(k), AA(k,:)); AA=[ec*L(Wa,2) ec*ones(n,1) ec*stp ec*trd D]; [b3,se3] = ols2(yb(k), AA(k,:));
    p('rho %.2f: housing a %+.4f t %+.2f (vs rec %+.2f) | +step %+.4f t %+.2f | +step+trend %+.4f t %+.2f | composite +step+trend %+.4f t %+.2f\n', r, b(1), b(1)/se(1), (b(1)-aw)/se(1), b1(1), b1(1)/se1(1), b2(1), b2(1)/se2(1), b3(1), b3(1)/se3(1));
end
p('\nLONG-RUN FORM, c - target_ex_wealth = const + a*W(-1) + 2 leads and lags of dW + e, ex 2020Q1-2021Q4, Newey-West 4\n');
dropc = any(D,2);
for r = rhos
    Wr = sm(Zh+Zf, r); y = lc - Tx; x = L(Wr,1); dx = x - L(x,1); Zd = [L(dx,2) L(dx,1) dx [dx(2:end);nan] [dx(3:end);nan;nan]];
    k = all(isfinite([y x Zd]),2) & ~dropc; A = [x(k) ones(sum(k),1) Zd(k,:)]; [b,~,e] = ols2(y(k), A); s = nw(A, e, 4);
    p('rho %.2f: a %+8.4f, t %+6.2f, t vs rec %+6.2f | resid AR1 %.3f | N %d\n', r, b(1), b(1)/s(1), (b(1)-aw)/s(1), e(1:end-1)\e(2:end), sum(k));
end
p('\nANCHOR: y = EC*(-k)*Kdev(-2) + EC*a*W + EC*const + dummies; Kdev = YSTAR-ELS, demeaned; k 0 = potential (record), k 1 = trend\n');
Kd = g('AU_YSTAR_L')-g('AU_ELS_L'); Kd = Kd - mean(Kd(isfinite(Kd))); Kr = nan(n,1); ii = isfinite(Kd); bb = [ones(n,1) tt]; Kr(ii) = Kd(ii) - bb(ii,:)*(bb(ii,:)\Kd(ii));
for r = [0 0.9]
  Wh = sm(Zh,r); Wa = sm(Zh+Zf,r);
  for sp = 1:4
    switch sp
      case 1, Z = [ec*L(Kd,2) ec*L(Wa,2) ec*ones(n,1) D]; nm = 'composite W, no det';
      case 2, Z = [ec*L(Kd,2) ec*L(Wa,2) ec*ones(n,1) ec*stp D]; nm = 'composite W, step';
      case 3, Z = [ec*L(Kd,2) ec*L(Wa,2) ec*ones(n,1) ec*stp ec*trd D]; nm = 'composite W, step+trend';
      case 4, Z = [ec*L(Kd,2) ec*L(Wh,2) ec*ones(n,1) ec*stp ec*trd D]; nm = 'housing W, step+trend';
    end
    k = all(isfinite([yb Z]),2); [b,se] = ols2(yb(k), Z(k,:));
    p('rho %.1f %-26s k %+7.3f (se %.3f) t vs 0 %+5.2f, t vs 1 %+5.2f | wealth %+.4f t %+.2f\n', r, nm, -b(1), se(1), -b(1)/se(1), (-b(1)-1)/se(1), b(2), b(2)/se(2));
  end
end
p('sd Kdev %.4f, sd detrended %.4f\n', std(Kd(ii)), std(Kr(ii)));
p('\nWEALTH EST: DONE\n'); fclose(f);
end
function W = filt_w(Z, r, n)
W = nan(n,1); i = find(isfinite(Z),1); W(i) = Z(i);
for t = i+1:n, if isfinite(Z(t)), W(t) = r*W(t-1) + (1-r)*Z(t); end, end
end
function [b,se,e] = ols2(y,X), b = X\y; e = y-X*b; s2 = e'*e/(numel(y)-size(X,2)); se = sqrt(diag(s2*inv(X'*X))); end
function s = nw(X,e,m)
k = X.*e; S = k'*k; for j=1:m, G = k(j+1:end,:)'*k(1:end-j,:); S = S + (1-j/(m+1))*(G+G'); end
B = inv(X'*X); s = sqrt(diag(B*S*B));
end
