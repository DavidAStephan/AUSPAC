% Q2 sigma_q: belief companion in MODEL units, reproduces A1 Table (G).
% States: 1 b_yhat_nm(frac) 2 b_q_m_gap 3 b_yhat_nmk_gap 4 b_yhat_dw_gap
%         5 b_i_gap(pct)   6 b_pi_au_gap(pct) 7 b_u_gap(frac) 8 b_yhat_us 9 b_g_gap
function scratch_q2_companion()
p.lambda_q=0.6769; p.delta=0.0033; p.phi_g_belief=0.0284; p.rho_g_belief=0.8823;
p.rho_qm_belief=0.6301; p.psi_qm_wd_belief=0.0467;
p.rho_nmk=0.2134; p.beta_nmk_xed=0.08; p.beta_nmk_c=0.12; p.rho_dw=0.945;
p.a1_i=0.85; p.alpha_i_belief=0.0441; p.beta_u_belief=0.099;
p.lambda_pi_belief=0.2531; p.kappa_pi_belief=5.1182;
p.rho_u_gap=0.9123; p.okun_coeff=-0.1143; p.lambda_q_us_belief=0.8954;
p.w_qn_m=0.1180; p.w_qn_nm=0.5830; p.w_qn_nmk=0.1849; p.w_qn_dw=0.0928; p.w_qn_ag=0.0213;
p.w_okun_nm=0.885216; p.w_okun_nmk=0.108147; p.w_okun_m=0.006637;

LIVE_TROUGH = -0.3694;   % CURRENT_IRF_PINS.txt L98, VAR regime yhat_au, 100bp eps_i
fprintf('--- sustained-gap inversion check ---\n');
for s = [0.0042]
  LR = 25*s/(1-p.lambda_q);
  fprintf('sigma_q=%.6f -> LR sustained 100bp = %.6f %%\n', s, LR);
end
fprintf('inversion sigma_q = LR*(1-lam)/25 at LR*=0.3250 -> %.8f\n', 0.3250*(1-p.lambda_q)/25);

fprintf('\n--- companion IRF: 100bp = 0.25 impact on b_i_gap ---\n');
cands = [0.000552 0.0042 0.006 0.0065 0.007 0.008 0.0084 0.009];
fprintf('%10s %12s %10s %10s %10s %12s\n','sigma_q','trough%','@h','ratio','LR%','max|eig|');
res=[];
for s = cands
  [tr,h,me] = beliefirf(p,s);
  fprintf('%10.6f %12.6f %10d %10.4f %10.4f %12.6f\n', s, tr, h, tr/LIVE_TROUGH, 25*s/(1-p.lambda_q), me);
  res(end+1,:)=[s tr h tr/LIVE_TROUGH 25*s/(1-p.lambda_q)]; %#ok<AGROW>
end

% solve for exact trough-matching sigma_q (trough is linear in sigma_q? check)
f = @(s) beliefirf(p,s) - LIVE_TROUGH;
lo=0.0042; hi=0.02;
for it=1:200
  mid=(lo+hi)/2; if f(mid) > 0, lo=mid; else hi=mid; end
end
sstar=(lo+hi)/2;
[tr,h]=beliefirf(p,sstar);
fprintf('\nTROUGH-MATCHING sigma_q = %.8f  (trough %.6f%% @h=%d)\n', sstar, tr, h);
fprintf('  ratio vs current 0.0042 = %.5f x\n', sstar/0.0042);
fprintf('  implied sustained-gap LR at that value = %.5f %%\n', 25*sstar/(1-p.lambda_q));
fprintf('  linearity check: trough(0.0042)*sstar/0.0042 = %.6f\n', beliefirf(p,0.0042)*sstar/0.0042);

% trade-off curve
fprintf('\n--- trade-off curve (LR err vs trough err) ---\n');
fprintf('%10s %10s %10s %10s %10s %10s\n','sigma_q','LR%','LRerr%%','trough%','trErr%%','geomMid');
for s = [0.0042 0.0050 0.0055 0.0059 0.0060 0.0065 0.0070 0.0084 0.0085]
  [tr,~]=beliefirf(p,s); LR=25*s/(1-p.lambda_q);
  fprintf('%10.6f %10.4f %10.2f %10.4f %10.2f %10.4f\n', s, LR, 100*(LR/0.3250-1), tr, 100*(tr/LIVE_TROUGH-1), sqrt(abs(LR/0.3250*tr/LIVE_TROUGH)));
end
% value equalising proportional errors: LR/LR* = TROUGH*/trough  -> geometric mean
sgeo = sqrt(0.0042*sstar);
[tr,~]=beliefirf(p,sgeo);
fprintf('\ngeometric-mean candidate sigma_q=%.8f: LR=%.4f%% (%.1f%% of 0.3250), trough=%.4f%% (%.1f%% of live)\n', ...
   sgeo, 25*sgeo/(1-p.lambda_q), 100*(25*sgeo/(1-p.lambda_q))/0.3250, tr, 100*tr/LIVE_TROUGH);

% cumulative-multiplier metric (25q), belief vs live not available -> report belief only
fprintf('\n--- belief cum(ynm)/cum(i) over 25q ---\n');
for s=[0.0042 sgeo sstar]
  [~,~,~,cr]=beliefirf(p,s); fprintf('sigma_q=%.6f cumratio=%.6f\n', s, cr);
end
end

function [tr,h,me,cumratio] = beliefirf(p,s)
n=9; A0=eye(n); A1=zeros(n);
A1(1,1)=p.lambda_q; A1(1,5)=-s; A1(1,6)=s; A1(1,8)=p.delta; A1(1,9)=p.phi_g_belief;
A1(9,9)=p.rho_g_belief;
A1(2,2)=p.rho_qm_belief; A1(2,8)=p.psi_qm_wd_belief;
A1(3,3)=p.rho_nmk; A1(3,8)=p.beta_nmk_xed; A1(3,1)=p.beta_nmk_c;
A1(4,4)=p.rho_dw;
A1(6,6)=p.lambda_pi_belief;
A1(6,[1 2 3 4])=p.kappa_pi_belief*[p.w_qn_nm+p.w_qn_ag, p.w_qn_m, p.w_qn_nmk, p.w_qn_dw];
A0(7,[1 2 3 4])=-p.okun_coeff*[p.w_okun_nm, p.w_okun_m, p.w_okun_nmk, 0];
A1(7,7)=p.rho_u_gap;
A0(5,7)=p.beta_u_belief*100; A1(5,5)=p.a1_i; A1(5,6)=p.alpha_i_belief;
A1(8,8)=p.lambda_q_us_belief;
Phi=A0\A1; me=max(abs(eig(Phi)));
H=100; x=zeros(n,1); x(5)=0.25; path=zeros(H,1); ip=zeros(H,1);
path(1)=x(1); ip(1)=x(5);
for t=2:H, x=Phi*x; path(t)=x(1); ip(t)=x(5); end
ynm_pct = 100*path;   % fraction -> percent
[tr,h]=min(ynm_pct);
cumratio = sum(ynm_pct(1:25))/sum(ip(1:25));
end
