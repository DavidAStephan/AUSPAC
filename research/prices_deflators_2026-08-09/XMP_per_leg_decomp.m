% XM-P per-leg decomposition. Uses repin_irf.m's own REGIME=0 idiom: build (T,R) from the
% dynamic Jacobian at the steady state, so a set_param_value + Jacobian rebuild gives an
% exact re-solve without recompiling. Purpose: attribute the joint IRF movement per leg
% instead of asserting a decomposition.
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys; H=40;
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

function [T,R]=buildTR(M_, ss, n, ne)
    g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
end
function y=irfpath(T,R,rv,cs,H)
    y=zeros(H,1); x=R(:,cs); y(1)=x(rv);
    for h=2:H, x=T*x; y(h)=x(rv); end
end

VARS={'rp_k','uc_k','dln_ib','pi_ib','pi_ih','p_IH_level','pi_x','dln_ih'};
SHOCK='eps_pQ_nm'; TGT=1.0;   % 1pp domestic VA cost push

% live (XM-P) value, pre-XM-P value
P = { 'alpha_pib', 0.0,    -0.0861 ; ...
      'alpha_pih', 0.6100, -0.0554 ; ...
      'beta_pih_m',0.0237, -0.0194 ; ...
      'b_ECM_pih', 0.07,    0.0080 ; ...
      'alpha_px',  0.3062, -0.0333 };

    function r=snap(M_,ss,n,ne,VARS,SHOCK,TGT,H,row,col)
        [T,R]=buildTR(M_,ss,n,ne); r=struct();
        for k=1:numel(VARS)
            r.(VARS{k}) = TGT*irfpath(T,R,row(VARS{k}),col(SHOCK),H);
        end
    end

fprintf('\n=== XM-P per-leg decomposition: +1pp eps_pQ_nm (domestic VA cost push), REGIME=0 ===\n');
fprintf('rp_k = p_IB_level - pQ_level_nm.  uc_k carries chi_rpk*(uc_k_ss/100)*rp_k,\n');
fprintf('so rp_k DOWN => uc_k DOWN => desired capital UP.\n\n');
fprintf('%-26s %9s %9s %9s %9s %9s %9s\n','case','rp_k Q1','rp_k Q4','uc_k Q1','uc_k Q4','dlnib Q3','pi_ib Q1');
fprintf('%s\n', repmat('-',1,86));

L = snap(M_,ss,n,ne,VARS,SHOCK,TGT,H,row,col);
fprintf('%-26s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n','XM-P (live, all 5)', ...
    L.rp_k(1),L.rp_k(4),L.uc_k(1),L.uc_k(4),100*L.dln_ib(3),L.pi_ib(1));

for j=1:size(P,1)
    set_param_value(P{j,1},P{j,3});
    c = snap(M_,ss,n,ne,VARS,SHOCK,TGT,H,row,col);
    fprintf('%-26s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', ...
        ['  revert ' P{j,1}], c.rp_k(1),c.rp_k(4),c.uc_k(1),c.uc_k(4),100*c.dln_ib(3),c.pi_ib(1));
    set_param_value(P{j,1},P{j,2});
end

for j=1:size(P,1), set_param_value(P{j,1},P{j,3}); end
B = snap(M_,ss,n,ne,VARS,SHOCK,TGT,H,row,col);
fprintf('%-26s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n','PRE-XM-P (all 5 reverted)', ...
    B.rp_k(1),B.rp_k(4),B.uc_k(1),B.uc_k(4),100*B.dln_ib(3),B.pi_ib(1));
for j=1:size(P,1), set_param_value(P{j,1},P{j,2}); end

fprintf('\n-- housing-deflator level convergence (p_IH_level - its own target speed) --\n');
fprintf('%-26s %10s %10s %10s\n','case','p_IH Q4','p_IH Q20','p_IH Q40');
fprintf('%-26s %10.5f %10.5f %10.5f\n','XM-P (live)', L.p_IH_level(4),L.p_IH_level(20),L.p_IH_level(40));
fprintf('%-26s %10.5f %10.5f %10.5f\n','PRE-XM-P', B.p_IH_level(4),B.p_IH_level(20),B.p_IH_level(40));
