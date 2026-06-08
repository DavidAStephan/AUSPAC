% sweep_sgap.m -- s_gap re-spec sweep (2026-06-09, branch sgap-respec).
% Compile au_pac ONCE, then sweep (alpha_s_uip, alpha_s_pi) by overriding M_.params and
% recomputing the backward transition T=-J0\Jm1, R=-J0\Jexo (EXACT, same machinery as
% check_bk_var.m -- the s_gap eq is linear in these params but s_gap feeds back through
% import prices/Taylor rule, so T changes; we recompute it, not post-scale).
% Reports the gate-relevant peaks per combo so we can pick alpha_s_pi off the table.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ss = zeros(n,1);
i_uip = find(strcmp(M_.param_names,'alpha_s_uip'),1);
i_pi  = find(strcmp(M_.param_names,'alpha_s_pi'),1);
gvrow = @(v) find(strcmp(M_.endo_names,v),1);
 row_yhat = gvrow('yhat_au'); row_s = gvrow('s_gap');

% economic impulses (match check_bk_var.m S2.0)
shocks = {'eps_i',0.25; 'eps_g',1.0; 'eps_pcom',10.0; 'eps_q',0.01; 'eps_q_us',0.01; 'eps_wdr',1.0};
% monetary uses R*0.25 (the gate's 100bp convention); non-mon use R*tgt.
H = 400;

function [yp,yq,sp,sq] = irf_peaks(T,R,j,tgt,n,H,row_yhat,row_s)
  Y = zeros(n,H); Y(:,1) = R(:,j)*tgt; for t=2:H, Y(:,t)=T*Y(:,t-1); end
  y = Y(row_yhat,:)*100; s = Y(row_s,:)*100;
  [~,yq]=max(abs(y)); yp=y(yq); [~,sq]=max(abs(s)); sp=s(sq);
end

uip_grid = [0.10 0.15 0.20];
pi_grid  = [0.00 0.02 0.05 0.08 0.12 0.15];

fprintf('\n================ s_gap (alpha_s_uip, alpha_s_pi) SWEEP ================\n');
fprintf('Targets: monetary s_gap ~ -0.39%% ; eps_pcom s_gap NEGATIVE (appreciation) & |.|<6%% ; all |yhat|<2%% |s_gap|<6%%\n');
fprintf('%-6s %-6s | %-18s | %-18s | %-12s | %-12s | %-12s | %-12s\n', ...
  'a_uip','a_pi','MON(eps_i*.25)','PCOM(10%)','Q_US s_gap','WDR yhat','WDR s_gap','G yhat');
fprintf('%s\n', repmat('-',1,118));

for au = uip_grid
 for ap = pi_grid
   M_.params(i_uip) = au; M_.params(i_pi) = ap;
   g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
   Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
   T=-(J0\Jm1); R=-(J0\Jexo); me=max(abs(eig(T)));
   jget=@(s) find(strcmp(M_.exo_names,s),1);
   [my,myq,ms,msq] = irf_peaks(T,R,jget('eps_i'),0.25,n,H,row_yhat,row_s);
   [py,pyq,ps,psq] = irf_peaks(T,R,jget('eps_pcom'),10.0,n,H,row_yhat,row_s);
   [~,~,qs,~]      = irf_peaks(T,R,jget('eps_q_us'),0.01,n,H,row_yhat,row_s);
   [wy,~,ws,~]     = irf_peaks(T,R,jget('eps_wdr'),1.0,n,H,row_yhat,row_s);
   [gy,~,~,~]      = irf_peaks(T,R,jget('eps_g'),1.0,n,H,row_yhat,row_s);
   fprintf('%-6.2f %-6.2f | y%+6.3f s%+7.3f | y%+6.3f s%+7.3f | %+10.4f | %+10.4f | %+10.4f | %+9.4f  [eig %.4f]\n', ...
     au, ap, my, ms, py, ps, qs, wy, ws, gy, me);
 end
 fprintf('%s\n', repmat('-',1,118));
end
fprintf('Legend: y=yhat_au peak%%, s=s_gap peak%%.  Pick (a_uip,a_pi): monetary s near -0.39, PCOM s NEGATIVE & |<6|.\n');
