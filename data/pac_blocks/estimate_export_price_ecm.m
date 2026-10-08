%% estimate_export_price_ecm.m — P-E: two-step Engle-Granger ECM for the export deflator
%
% FR-BDF export deflator target = weighted VA price + foreign competitors' EXPORT price
% (FX-bearing) + RER. For AU (a commodity price-taker), the dominant "competitors' export
% price in AUD" is the world commodity price in AUD. We test the cointegration of the export
% price level with the VA price level and the A$ commodity level (pcom_lvl already embeds FX),
% then the error-correction speed.
%
%   Step 1: log p_X = c + w_va*log p_Q + w_com*log pcom_aud + resid
%       maps to FR-BDF p*_X = w_va*pQ + (1-w_va)*pcm_x_aud, with pcm_x_aud = commodity-in-AUD
%       (model: p_oil_aud_level = p_oil_usd_level + e_level). Expect w_com>0.
%   Step 2: Delta log p_X = b_ECM*resid(-1) + AR + Delta log pQ + Delta log pcom
%
% Data: data/trade_price_data.mat (p_X_lvl, p_Q_lvl on ipd_dates; pcom_lvl on q_pcom_dates).
% Output: data/pac_blocks/results_export_price_ecm.txt

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj = auspac_paths('root');
addpath(fullfile(proj,'data','pac_helpers'));
D = load(fullfile(proj,'data','trade_price_data.mat'));

qkey = @(d) year(d)*4 + floor((month(d)-1)/3);
ipd_d = D.ipd_dates(:);  com_d = D.q_pcom_dates(:);
[cd, ia, ib] = intersect(qkey(ipd_d), qkey(com_d));
dates = ipd_d(ia);
lpX  = log(D.p_X_lvl(ia));
lpQ  = log(D.p_Q_lvl(ia));
lcom = log(D.pcom_lvl(ib));     % A$ commodity level (embeds FX)
ok = isfinite(lpX) & isfinite(lpQ) & isfinite(lcom);
dates = dates(ok); lpX = lpX(ok); lpQ = lpQ(ok); lcom = lcom(ok);
T = numel(lpX);
fprintf('Export sample: %s .. %s  (T=%d)\n', datestr(dates(1)), datestr(dates(end)), T);

%% Step 1: cointegrating regression
X1 = [ones(T,1), lpQ, lcom];
b1 = X1 \ lpX;
resid = lpX - X1*b1;
w_va = b1(2); w_com = b1(3);
L = floor(4*(T/100)^(2/9));
u = resid; XtX = X1'*X1; S = (X1.*u)'*(X1.*u);
for l=1:L
  w = 1 - l/(L+1);
  G = (X1(1+l:end,:).*u(1+l:end))'*(X1(1:end-l,:).*u(1:end-l));
  S = S + w*(G+G');
end
Vb = (XtX\S)/XtX; se1 = sqrt(diag(Vb));

%% Engle-Granger ADF on residual
dres = diff(resid); rlag = resid(1:end-1);
p = 4; Z = rlag; for k=1:p, Z=[Z,[nan(k,1);dres(1:end-k)]]; end
yy = dres; g = all(isfinite([yy,Z]),2);
ba = Z(g,:)\yy(g); ea = yy(g)-Z(g,:)*ba;
s2 = (ea'*ea)/(sum(g)-size(Z,2)); Va = s2*inv(Z(g,:)'*Z(g,:));
t_eg = ba(1)/sqrt(Va(1,1));

%% Step 2: error-correction
dlpX = diff(lpX); dlpQ = diff(lpQ); dlcom = diff(lcom);
ec = resid(1:end-1);
X2 = [ones(T-1,1), ec, [nan;dlpX(1:end-1)], dlpQ, dlcom];
y2 = dlpX; g2 = all(isfinite([y2,X2]),2);
b2 = X2(g2,:)\y2(g2); e2 = y2(g2)-X2(g2,:)*b2;
s2b = (e2'*e2)/(sum(g2)-size(X2,2)); V2 = s2b*inv(X2(g2,:)'*X2(g2,:)); se2 = sqrt(diag(V2));
b_ECM = b2(2); t_ECM = b_ECM/se2(2);
b_sr_com = b2(5); t_sr_com = b2(5)/se2(5);
R2 = 1 - var(e2)/var(y2(g2));

%% report
Lr={};
Lr{end+1}='================ Export-price two-step Engle-Granger ECM (P-E) ================';
Lr{end+1}=sprintf('Sample %s..%s  T=%d  HAC lag=%d', datestr(dates(1)), datestr(dates(end)), T, L);
Lr{end+1}='--- Step 1: log p_X = c + w_va*log p_Q + w_com*log pcom(A$) ---';
Lr{end+1}=sprintf('  const  = %8.4f', b1(1));
Lr{end+1}=sprintf('  w_va   = %8.4f  (t=%.2f)   [VA-price weight]', w_va, w_va/se1(2));
Lr{end+1}=sprintf('  w_com  = %8.4f  (t=%.2f)   [commodity-in-AUD weight; expect >0]', w_com, w_com/se1(3));
Lr{end+1}=sprintf('  EG-ADF t on resid(-1) = %.3f   [cointegrated if < ~-3.4]', t_eg);
Lr{end+1}='--- Step 2: Dlog p_X = b_ECM*resid(-1) + AR + Dlog pQ + Dlog pcom ---';
Lr{end+1}=sprintf('  b_ECM    = %8.4f  (t=%.2f)   [speed; must be <0]', b_ECM, t_ECM);
Lr{end+1}=sprintf('  SR Dpcom = %8.4f  (t=%.2f)   [short-run commodity pass-through]', b_sr_com, t_sr_com);
Lr{end+1}=sprintf('  R^2(SR)  = %8.4f', R2);
Lr{end+1}='------------------------------------------------------------------------------';
txt=strjoin(Lr,'\n'); fprintf('\n%s\n',txt);
fid=fopen(fullfile(proj,'data','pac_blocks','results_export_price_ecm.txt'),'w');
fprintf(fid,'%s\n',txt); fclose(fid);
