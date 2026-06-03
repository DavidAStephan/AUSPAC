%% estimate_va_price_rer_ecm.m — P-F: VA-price <-> real-exchange-rate cointegration (FR-BDF closure)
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
proj = '/Users/davidstephan/Documents/AUSPAC';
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
if theta_rer>0 && t_theta>1.6
  Lr{end+1}=sprintf('VERDICT: VA price closes the real-RER gap (theta_rer=%.4f, sig) -> use it.', theta_rer);
else
  Lr{end+1}=sprintf('VERDICT: weak/insig -> IMPOSE theta_rer=0.02 (FR-BDF-consistent small VA-price RER response).');
end
txt=strjoin(Lr,'\n'); fprintf('\n%s\n',txt);
fid=fopen(fullfile(proj,'data','pac_blocks','results_va_price_rer_ecm.txt'),'w');
fprintf(fid,'%s\n',txt); fclose(fid);
