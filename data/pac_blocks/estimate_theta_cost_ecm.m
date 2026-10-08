%% estimate_theta_cost_ecm.m — A1 intermediate-cost pass-through EC speed (I-O linkages scoping 2026-07-23)
%
% Estimates theta_cost for the pQ_level_nm ECM leg added in commit aae969d:
%   diff(pQ_level_nm) += theta_cost*(pcost_nm_rel(-1)),
%   pcost_nm_rel = 0.8725*(import price) + 0.1275*(commodity A$ price) - own VA price
% (weights = normalized ABS 5209 external-intermediate GO shares; see au_pac.mod param block).
%
% DESIGN (mirrors estimate_va_price_rer_ecm.m, the template that estimated theta_rer=0.0067 as a
% marginal level-EC leg in the SAME equation; b0_pQ/b1_pQ PAC structure is NOT re-estimated — per the
% 2026-07-23 scoping adjudication, re-estimating b0_pQ would trigger the aux_pQ_nm companion re-pin):
%   Step 1: cointegrating regression log p_Q = c + a*pcost_emp, Engle-Granger ADF on the residual.
%   Step 2 (HEADLINE): Dlog p_Q = c + theta_cost*(pcost_emp(-1)-lpQ(-1))
%                                 + theta_rer_ctrl*(pcm_twi(-1)-lpQ(-1))   [existing-leg control,
%                                   pcm_twi = -log TWI, theta_rer's own regressor]
%                                 + b1*Dlog p_Q(-1) + g*Dpcost_emp + eps,  HAC SEs.
%   Robustness: (b) drop the RER control; (c) imports-only cost gap; (d) EST sample 1993Q2+.
%
% PRE-REGISTERED PROMOTION RULE (recommendation, research/blocks/industry/IO_LINKAGES_SCOPING_2026-07-23.md addendum):
%   PROMOTE theta_cost = point estimate iff theta_cost > 0 with HAC t >= 1.96 in the headline spec
%   AND the sign+significance survive (b), (c) and (d). Otherwise theta_cost stays 0 (channel
%   structurally present, empirically dormant) — no pin churn.
%
% Data: data/trade_price_data.mat — p_M_lvl (import IPD), p_Q_lvl (VA IPD) on ipd_dates;
%       pcom_lvl (RBA I02 commodity index, A$) on q_pcom_dates; twi_lvl on q_twi_dates.
% Output: data/pac_blocks/results_theta_cost_ecm.txt

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj = auspac_paths('root');
D = load(fullfile(proj,'data','trade_price_data.mat'));
W_IMP = 0.8725; W_QM = 0.1275;   % au_pac.mod beta_cost_imp / beta_cost_qm

qkey = @(d) year(d)*4 + floor((month(d)-1)/3);
ipd_d = D.ipd_dates(:); pcom_d = D.q_pcom_dates(:); twi_d = D.q_twi_dates(:);
[~, ia, ib] = intersect(qkey(ipd_d), qkey(pcom_d));
d1 = ipd_d(ia); lpQ1 = log(D.p_Q_lvl(ia)); lpM1 = log(D.p_M_lvl(ia)); lpc1 = log(D.pcom_lvl(ib));
[~, ja, jb] = intersect(qkey(d1), qkey(twi_d));
dates = d1(ja); lpQ = lpQ1(ja); lpM = lpM1(ja); lpc = lpc1(ja); ltwi = log(D.twi_lvl(jb));
ok = isfinite(lpQ) & isfinite(lpM) & isfinite(lpc) & isfinite(ltwi);
dates=dates(ok); lpQ=lpQ(ok); lpM=lpM(ok); lpc=lpc(ok); ltwi=ltwi(ok); T=numel(lpQ);
fprintf('theta_cost sample: %s .. %s (T=%d)\n', datestr(dates(1)), datestr(dates(end)), T);

pcost = W_IMP*lpM + W_QM*lpc;    % empirical external-intermediate cost index (A$, logs)
pcm_twi = -ltwi;                  % theta_rer's own regressor (foreign-price-in-AUD fallback)

Lr = {};
Lr{end+1} = '============ A1 theta_cost: intermediate-cost EC leg in the VA-price ECM ============';
Lr{end+1} = sprintf('Sample %s..%s  T=%d   pcost = %.4f*log(p_M) + %.4f*log(pcom_A$)', ...
    datestr(dates(1)), datestr(dates(end)), T, W_IMP, W_QM);

%% Step 1: cointegration of the VA price with the cost index
X1=[ones(T,1), pcost]; b1=X1\lpQ; resid=lpQ-X1*b1;
Lh=floor(4*(T/100)^(2/9)); u=resid; XtX=X1'*X1; S=(X1.*u)'*(X1.*u);
for l=1:Lh, w=1-l/(Lh+1); G=(X1(1+l:end,:).*u(1+l:end))'*(X1(1:end-l,:).*u(1:end-l)); S=S+w*(G+G'); end
Vb=(XtX\S)/XtX; se1=sqrt(diag(Vb));
dres=diff(resid); rlag=resid(1:end-1); p=4; Z=rlag;
for k=1:p, Z=[Z,[nan(k,1);dres(1:end-k)]]; end
yy=dres; g=all(isfinite([yy,Z]),2); ba=Z(g,:)\yy(g); ea=yy(g)-Z(g,:)*ba;
s2=(ea'*ea)/(sum(g)-size(Z,2)); Va=s2*inv(Z(g,:)'*Z(g,:)); t_eg=ba(1)/sqrt(Va(1,1));
Lr{end+1} = '--- Step 1: log p_Q = c + a*pcost_emp ---';
Lr{end+1} = sprintf('  a (LR cost pass-through into VA price) = %.4f (HAC t=%.2f)', b1(2), b1(2)/se1(2));
Lr{end+1} = sprintf('  Engle-Granger ADF t on resid(-1)       = %.3f [cointegrated if < ~-3.4]', t_eg);

%% Step 2 specs
dlpQ = diff(lpQ); dpcost = diff(pcost);
ec_cost = pcost(1:end-1) - lpQ(1:end-1);
ec_rer  = pcm_twi(1:end-1) - lpQ(1:end-1);
ec_imp  = lpM(1:end-1) - lpQ(1:end-1);
dlag = [nan; dlpQ(1:end-1)];
est_mask = dates(2:end) >= datetime(1993,4,1);

spec = struct( ...
  'name', {'(a) HEADLINE: +RER control, full', '(b) no RER control, full', '(c) imports-only gap, full', '(d) HEADLINE, EST 1993Q2+'}, ...
  'X', {[ones(T-1,1), ec_cost, ec_rer, dlag, dpcost], ...
        [ones(T-1,1), ec_cost, dlag, dpcost], ...
        [ones(T-1,1), ec_imp, ec_rer, dlag, dpcost], ...
        [ones(T-1,1), ec_cost, ec_rer, dlag, dpcost]}, ...
  'mask', {true(T-1,1), true(T-1,1), true(T-1,1), est_mask});

Lr{end+1} = '--- Step 2: Dlog p_Q = c + theta_cost*EC_cost(-1) [+controls], HAC(auto) ---';
theta = nan(1,4); tstat = nan(1,4);
for s = 1:4
    X = spec(s).X; y = dlpQ; m = spec(s).mask & all(isfinite([y, X]), 2);
    Xm = X(m,:); ym = y(m); nOb = sum(m); k = size(Xm,2);
    bb = Xm\ym; e = ym - Xm*bb;
    Ls = floor(4*(nOb/100)^(2/9)); Sh = (Xm.*e)'*(Xm.*e);
    for l = 1:Ls
        w = 1-l/(Ls+1); G = (Xm(1+l:end,:).*e(1+l:end))'*(Xm(1:end-l,:).*e(1:end-l)); Sh = Sh + w*(G+G');
    end
    XX = Xm'*Xm; V = (XX\Sh)/XX; se = sqrt(diag(V))*sqrt(nOb/(nOb-k));
    theta(s) = bb(2); tstat(s) = bb(2)/se(2);
    R2 = 1 - var(e)/var(ym);
    Lr{end+1} = sprintf('  %-32s theta=%+.4f (HAC t=%+.2f)  N=%d  R2=%.3f', spec(s).name, bb(2), tstat(s), nOb, R2);
end

%% pre-registered verdict
headline_sig = theta(1) > 0 && tstat(1) >= 1.96;
robust = all(theta(2:4) > 0) && all(tstat(2:4) >= 1.96);
Lr{end+1} = '------------------------------------------------------------------------------------';
if headline_sig && robust
    Lr{end+1} = sprintf('VERDICT: PROMOTE theta_cost = %.4f (headline sig at 5%% AND robust across b/c/d).', theta(1));
    Lr{end+1} = '  -> set theta_cost in au_pac.mod, run gate_all_regimes + full artifacts/RDP re-pin batch.';
else
    Lr{end+1} = sprintf('VERDICT: DO NOT PROMOTE (headline sig=%d, robust=%d). theta_cost stays 0.', headline_sig, robust);
    Lr{end+1} = '  Channel is structurally present (wired, default-off), empirically dormant in AU data --';
    Lr{end+1} = '  consistent with theta_rer=0.0067 and the E1 relative-price precedent. No pin churn.';
end
txt = strjoin(Lr, '\n'); fprintf('\n%s\n', txt);
fid = fopen(fullfile(proj,'data','pac_blocks','results_theta_cost_ecm.txt'), 'w');
fprintf(fid, '%s\n', txt); fclose(fid);
