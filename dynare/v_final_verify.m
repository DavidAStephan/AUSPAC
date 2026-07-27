% v_final_verify.m -- FINAL VERIFIER independent spot-checks (2026-07-28 session).
% Written by the adjudicator, NOT by the implementer. Re-derives everything from (T,R) directly,
% using run_forecast.m's own T,R construction (lines 30-35) so there is no signature drift.
%   V1  u_meas_rep is a leaf: max|T(:,u_meas_rep)| == 0
%   V2  R(u_meas_rep, eps_u_meas) == 1 EXACTLY (pp class) and eps_u_meas loads on nothing else
%   V3  eps_u_meas is declared LAST (index 93) and exo_nbr = 93
%   V4  replay A/B on the SAME compiled (T,R): 11-obs map controlled by eps_n_nm (BEFORE emulation)
%       vs by eps_u_meas (AFTER, production) -> sd/max of eps_n_nm in each
%   V5  block-triangularity claim: production jump-off state == legacy10 jump-off state
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "v_final_verify"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph nolog
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

rUM=row('u_meas_rep'); cUM=col('eps_u_meas'); cNN=col('eps_n_nm');
fprintf('\n########## V_FINAL_VERIFY ##########\n');
fprintf('=== V1 leaf ===\nmax|T(:,u_meas_rep)| = %.3e\n', max(abs(T(:,rUM))));
fprintf('=== V2 loading ===\nR(u_meas_rep,eps_u_meas) = %.17g   |dev from 1| = %.3e\n', R(rUM,cUM), abs(R(rUM,cUM)-1));
oth=[1:rUM-1 rUM+1:n];
fprintf('max|R(other rows, eps_u_meas)| = %.3e\n', max(abs(R(oth,cUM))));
fprintf('=== V3 index ===\nexo_nbr = %d ; eps_u_meas index = %d ; declared LAST = %d\n', ne, cUM, cUM==ne);
fprintf('declared stderr: eps_u_meas = %.6f ; eps_n_nm = %.6f\n', sqrt(M_.Sigma_e(cUM,cUM)), sqrt(M_.Sigma_e(cNN,cNN)));

% --- V4/V5 replay A/B on the SAME (T,R) ---
D=load('estimation_data.mat'); Tn=numel(D.yhat_au);
mapA=forecast_obsmap('production');           % AFTER (u_meas_rep <- eps_u_meas)
mapB=mapA; mapB{end,2}='eps_n_nm';            % BEFORE emulation (u_meas_rep <- eps_n_nm)
map10=forecast_obsmap('legacy10');
[UVa,ya]=vfv_replay(mapA,T,R,D,n,ne,Tn,row,col);
[UVb,yb]=vfv_replay(mapB,T,R,D,n,ne,Tn,row,col);
[~,  y10]=vfv_replay(map10,T,R,D,n,ne,Tn,row,col);

sB=sqrt(M_.Sigma_e(cNN,cNN)); sU=sqrt(M_.Sigma_e(cUM,cUM));
fprintf('\n=== V4 eps_n_nm replay magnitude (identical compiled T,R; only the map differs) ===\n');
fprintf('BEFORE (u_meas_rep <- eps_n_nm) : sd = %.6f = %.2fx declared ; max|.| = %.6f = %.2fx declared\n', ...
    std(UVb(cNN,:)), std(UVb(cNN,:))/sB, max(abs(UVb(cNN,:))), max(abs(UVb(cNN,:)))/sB);
fprintf('AFTER  (u_meas_rep <- eps_u_meas): sd = %.12f = %.4fx declared ; max|.| = %.12f = %.4fx declared\n', ...
    std(UVa(cNN,:)), std(UVa(cNN,:))/sB, max(abs(UVa(cNN,:))), max(abs(UVa(cNN,:)))/sB);
ar1=@(v) (v(1:end-1)*v(2:end)')/(v(1:end-1)*v(1:end-1)');
fprintf('AFTER  eps_u_meas: level sd = %.4f pp (%.2fx decl) ; AR1 = %.4f ; innov sd@rho=0.90 = %.4f ; sd(diff) = %.4f ; mean = %.4f ; max|.| = %.4f\n', ...
    std(UVa(cUM,:)), std(UVa(cUM,:))/sU, ar1(UVa(cUM,:)), ...
    std(UVa(cUM,2:end)-0.90*UVa(cUM,1:end-1)), std(diff(UVa(cUM,:))), mean(UVa(cUM,:)), max(abs(UVa(cUM,:))));

fprintf('\n=== V5 jump-off state: production vs legacy10 ===\n');
fprintf('max|y0_production  - y0_legacy10| = %.3e   (AFTER fix -- 0 => block-triangular claim holds)\n', max(abs(ya-y10)));
fprintf('max|y0_beforeEmuln - y0_legacy10| = %.3e   (BEFORE emulation)\n', max(abs(yb-y10)));
fprintf('max|y0|: production = %.4f ; legacy10 = %.4f ; beforeEmulation = %.4f\n', max(abs(ya)), max(abs(y10)), max(abs(yb)));

fprintf('\n=== V5b difference localisation ===\n');
d = ya - y10; [mx,imx] = max(abs(d));
fprintf('argmax|y0_prod - y0_legacy10| = %s  (|d| = %.4f)\n', M_.endo_names{imx}, mx);
oth2 = [1:rUM-1 rUM+1:n];
fprintf('max|y0_prod - y0_legacy10| EXCLUDING the u_meas_rep row = %.3e\n', max(abs(d(oth2))));
fprintf('nnz(|d| > 1e-12) = %d of %d rows\n', sum(abs(d)>1e-12), n);

fprintf('########## END V_FINAL_VERIFY ##########\n');

function [UV,y0]=vfv_replay(mp,T,R,D,n,ne,Tn,row,col)
  no=size(mp,1); oi=cellfun(@(v)row(v),mp(:,1)); ci=cellfun(@(s)col(s),mp(:,2));
  B=R(oi,ci); D2=zeros(no,Tn);
  for k=1:no, x=D.(mp{k,1})(:).'; if mp{k,3}, x=x/100; end; D2(k,:)=x; end
  yp=zeros(n,1); UV=zeros(ne,Tn);
  for t=1:Tn
     u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u; yp=T*yp+R*uv; UV(:,t)=uv;
  end
  y0=yp;
end

% --- V5b (appended by the verifier): is the production-vs-legacy10 jump-off difference
% confined to the u_meas_rep ROW itself? That is what block-triangularity actually implies. ---
