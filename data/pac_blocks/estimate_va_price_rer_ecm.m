%% estimate_va_price_rer_ecm.m — P-F: VA-price <-> real-exchange-rate cointegration (FR-BDF closure)
%
% ⚠⚠ SUPERSEDED 2026-08-11 (W1, register §1.-37). DO NOT RE-DERIVE theta_rer FROM THIS FILE.
%   This script produced the shipped theta_rer = 0.0067 and is retained ONLY as the provenance
%   record for that value. Three defects, all of them visible in its own printed output:
%
%   (1) THE VERDICT IGNORED ITS OWN TEST. It computes an Engle-Granger ADF on the Step-1 residual,
%       prints it against its own stated threshold of -3.4, measures -1.496 -- i.e. COINTEGRATION
%       REJECTED -- and then took a verdict branch that tested only (theta_rer>0 && t>1.6) and
%       never read the ADF. The reported t = 5.04 on theta_rer is a SPURIOUS-REGRESSION t.
%       FIXED BELOW: the verdict now consults t_eg and refuses to bless a non-cointegrated pair.
%   (2) STEP 1 AND STEP 2 CONTRADICT EACH OTHER. Step 1 estimates the long-run coefficient at
%       a = 2.3444; Step 2's error-correction term imposes a UNIT coefficient (pcm - lpQ). Both
%       cannot be right. Now reported side by side instead of silently.
%   (3) THE FOREIGN PRICE IS NOT A FOREIGN PRICE. pcm_aud is proxied by -log(TWI) alone, on the
%       written assumption that competitors' prices are ~constant, over a 1970-2025 sample. That
%       is a trend-on-trend artefact -- the same pathology register §1.-32 had to strip out of the
%       import equation with the alpha_2^mtr trend. NOT FIXED HERE: it needs a real trade-weighted
%       partner price series (workflow step W2). Until then this script cannot identify theta_rer.
%
%   The live measurement of the RER anchor is research/blocks/trade_fx/rer_anchor_2026-08-11/R1_rer_reversion.py,
%   which decomposes the correction between the price side (this object) and the FX side and finds
%   the FX side does 89% of it -- the evidence behind lambda_ppp and register §1.-37.
%
% FR-BDF closure: "the level of the real exchange rate determines the level of the domestic
% value-added price in the long run" (wp736). We test whether the AU GDP/VA deflator level
% cointegrates with the foreign-price-in-AUD (fallback: -log TWI, since the foreign competitors'
% price ~ const) and recover the error-correction speed theta_rer for the pQ_level_nm ECM term
%   diff(pQ_level_nm) += theta_rer*(pcm_aud_level(-1) - pQ_level_nm(-1)).
%
%   Step 1: log p_Q = c + a*pcm_aud + resid,   pcm_aud (fallback) = -log TWI
%       => long-run FX pass-through into the VA price = a (expect small; VA is domestic).
%   Step 2: Delta log p_Q = theta_rer*(pcm_aud(-1) - log p_Q(-1)) + AR + Delta pcm_aud
%       => theta_rer is the speed at which the VA price closes the real-RER gap.
%
% Data: data/trade_price_data.mat (p_Q_lvl on ipd_dates; twi_lvl on q_twi_dates).
% Output: data/pac_blocks/results_va_price_rer_ecm.txt

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj = auspac_paths('root');
addpath(fullfile(proj,'data','pac_helpers'));
D = load(fullfile(proj,'data','trade_price_data.mat'));

qkey = @(d) year(d)*4 + floor((month(d)-1)/3);
ipd_d = D.ipd_dates(:); twi_d = D.q_twi_dates(:);
[cd, ia, ib] = intersect(qkey(ipd_d), qkey(twi_d));
dates = ipd_d(ia);
lpQ   = log(D.p_Q_lvl(ia));
pcm   = -log(D.twi_lvl(ib));      % foreign-price-in-AUD fallback (TWI up = appreciation => pcm down)
ok = isfinite(lpQ) & isfinite(pcm);
dates=dates(ok); lpQ=lpQ(ok); pcm=pcm(ok); T=numel(lpQ);
fprintf('VA-price/RER sample: %s .. %s (T=%d)\n', datestr(dates(1)), datestr(dates(end)), T);

%% Step 1: cointegrating regression
X1=[ones(T,1), pcm]; b1=X1\lpQ; resid=lpQ-X1*b1; a_rer=b1(2);
L=floor(4*(T/100)^(2/9)); u=resid; XtX=X1'*X1; S=(X1.*u)'*(X1.*u);
for l=1:L, w=1-l/(L+1); G=(X1(1+l:end,:).*u(1+l:end))'*(X1(1:end-l,:).*u(1:end-l)); S=S+w*(G+G'); end
Vb=(XtX\S)/XtX; se1=sqrt(diag(Vb));

%% Engle-Granger ADF on residual
dres=diff(resid); rlag=resid(1:end-1); p=4; Z=rlag;
for k=1:p, Z=[Z,[nan(k,1);dres(1:end-k)]]; end
yy=dres; g=all(isfinite([yy,Z]),2); ba=Z(g,:)\yy(g); ea=yy(g)-Z(g,:)*ba;
s2=(ea'*ea)/(sum(g)-size(Z,2)); Va=s2*inv(Z(g,:)'*Z(g,:)); t_eg=ba(1)/sqrt(Va(1,1));

%% Step 2: error-correction toward the real-RER gap (pcm - log p_Q)
dlpQ=diff(lpQ); dpcm=diff(pcm);
ec = pcm(1:end-1) - lpQ(1:end-1);          % real-RER gap (pcm - domestic VA price)
X2=[ones(T-1,1), ec, [nan;dlpQ(1:end-1)], dpcm]; y2=dlpQ;
g2=all(isfinite([y2,X2]),2); b2=X2(g2,:)\y2(g2); e2=y2(g2)-X2(g2,:)*b2;
s2b=(e2'*e2)/(sum(g2)-size(X2,2)); V2=s2b*inv(X2(g2,:)'*X2(g2,:)); se2=sqrt(diag(V2));
theta_rer=b2(2); t_theta=theta_rer/se2(2); R2=1-var(e2)/var(y2(g2));

%% report
Lr={};
Lr{end+1}='============ VA-price <-> real-RER cointegration (P-F, FR-BDF closure) ============';
Lr{end+1}=sprintf('Sample %s..%s  T=%d  HAC lag=%d', datestr(dates(1)), datestr(dates(end)), T, L);
Lr{end+1}='--- Step 1: log p_Q = c + a*pcm_aud (pcm_aud = -log TWI) ---';
Lr{end+1}=sprintf('  a (LR FX pass-through into VA price) = %.4f (t=%.2f) [expect small; VA is domestic]', a_rer, a_rer/se1(2));
Lr{end+1}=sprintf('  Engle-Granger ADF t on resid(-1)     = %.3f [cointegrated if < ~-3.4]', t_eg);
Lr{end+1}='--- Step 2: Dlog p_Q = theta_rer*(pcm_aud(-1)-log p_Q(-1)) + AR + Dpcm_aud ---';
Lr{end+1}=sprintf('  theta_rer (VA-price RER ECM speed)   = %.4f (t=%.2f) [must be >0; for au_pac.mod]', theta_rer, t_theta);
Lr{end+1}=sprintf('  R^2(SR) = %.4f', R2);
Lr{end+1}='----------------------------------------------------------------------------------';

% ---- VERDICT (repaired 2026-08-11, W1) -------------------------------------------
% The Step-2 t-statistic is only interpretable if Step 1 established cointegration. Engle-Granger
% is the gate; theta_rer's own significance is NOT, because under a non-cointegrated pair the
% Step-2 regression is a spurious regression and its t is not asymptotically normal. The old
% branch tested (theta_rer>0 && t_theta>1.6) alone and therefore blessed exactly the case this
% script's own ADF had already rejected.
EG_CRIT_5PC = -3.34;   % Engle-Granger 5%, 1 regressor + constant (MacKinnon). NOT the ADF -2.86.
coint_ok = (t_eg < EG_CRIT_5PC);
sign_ok  = (theta_rer > 0);

Lr{end+1}=sprintf('  cointegration gate: EG-ADF t = %.3f vs 5%% critical %.2f  -> %s', ...
                  t_eg, EG_CRIT_5PC, ternary(coint_ok,'COINTEGRATED','NOT COINTEGRATED'));
Lr{end+1}=sprintf('  long-run consistency: Step 1 a = %.4f vs the unit coefficient Step 2 IMPOSES -> %s', ...
                  a_rer, ternary(abs(a_rer-1)<0.25,'consistent','INCONSISTENT'));
if ~coint_ok
  Lr{end+1}='VERDICT: **NOT IDENTIFIED**. The Engle-Granger null of NO cointegration is not rejected,';
  Lr{end+1}=sprintf('  so the Step-2 estimate theta_rer=%.4f (t=%.2f) is a SPURIOUS-REGRESSION statistic', theta_rer, t_theta);
  Lr{end+1}='  and must NOT be transcribed into au_pac.mod. This is the defect that shipped 0.0067.';
  Lr{end+1}='  Root cause is the foreign-price proxy (-log TWI, competitors ~ const, 1970-2025):';
  Lr{end+1}='  a trend-on-trend artefact. Fix the DATA (workflow W2), then re-run.';
  Lr{end+1}='  Live measurement meanwhile: research/blocks/trade_fx/rer_anchor_2026-08-11/R1_rer_reversion.py';
elseif ~sign_ok
  Lr{end+1}=sprintf('VERDICT: cointegrated but WRONG-SIGNED (theta_rer=%.4f < 0). Do not use.', theta_rer);
else
  Lr{end+1}=sprintf('VERDICT: cointegrated AND correctly signed (theta_rer=%.4f, t=%.2f).', theta_rer, t_theta);
  Lr{end+1}='  Still cross-check against the FX-side leg (lambda_ppp) before adopting: the two error-correct';
  Lr{end+1}='  the SAME gap from opposite sides and are jointly estimated -- adopting both in full double-counts.';
end
txt=strjoin(Lr,'\n'); fprintf('\n%s\n',txt);
fid=fopen(fullfile(proj,'data','pac_blocks','results_va_price_rer_ecm.txt'),'w');
fprintf(fid,'%s\n',txt); fclose(fid);

function s = ternary(cond, a, b)
% Local helper for the verdict block (W1 2026-08-11).
if cond, s = a; else, s = b; end
end
