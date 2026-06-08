% probe_units2.m -- ground-truth internal SCALE of each variable (workplan §4.2).
% Prints RAW (NO x100) IRF peaks under the gate's monetary (eps_i*0.25) and commodity (eps_pcom*10.0)
% impulses, alongside the impulse magnitude on the directly-shocked variable. Lets us read each
% variable's true internal scale directly: e.g. if raw i_gap impact ~0.25 (=percent/q, 100bp) but raw
% yhat_au peak ~0.0036, then yhat_au is built 100x smaller than i_gap (the gate x100 makes them
% commensurate); if raw yhat_au ~0.36 it is ALREADY percent and the gate x100 is a 100x over-statement.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1);R=-(J0\Jexo);
ri=@(v) find(strcmp(M_.endo_names,v),1);
ei=@(e) find(strcmp(M_.exo_names,e),1);

function report(name, j, tgt, T, R, n, vars, ri)
  H=200; Y=zeros(n,H); Y(:,1)=R(:,j)*tgt; for t=2:H,Y(:,t)=T*Y(:,t-1);end
  fprintf('\n=== %s : impulse = R(:,%s)*%.3f ===\n', name, name, tgt);
  fprintf('  %-12s %12s %12s %12s\n','var','RAW impact','RAW peak','@Q');
  for v=vars
    r=ri(v{1}); if isempty(r), continue; end
    s=Y(r,:); [~,q]=max(abs(s));
    fprintf('  %-12s %+12.6f %+12.6f %6d\n', v{1}, s(1), s(q), q);
  end
end

report('eps_i',     ei('eps_i'),     0.25, T,R,n, {'i_gap','i_au','yhat_au','yhat_nm','pi_au_gap','s_gap','dln_c'}, ri);
report('eps_pcom',  ei('eps_pcom'),  10.0, T,R,n, {'dln_pcom','pcom_gap','s_gap','yhat_au','pi_au_gap','q_m_gap'}, ri);
report('eps_g',     ei('eps_g'),      1.0, T,R,n, {'dln_g','yhat_au','yhat_nm','s_gap'}, ri);

% reference SS scale anchors
fprintf('\n  ANCHORS: i_ss=%.4f pi_ss_au=%.4f g_y=%.4f (all %%/q per au_pac.mod:1048)\n', ...
  M_.params(strcmp(M_.param_names,'i_ss')), M_.params(strcmp(M_.param_names,'pi_ss_au')), M_.params(strcmp(M_.param_names,'g_y')));
fprintf('  eps_i std=%.4f  eps_pcom std=%.4f  (1-std shock sizes)\n', ...
  sqrt(M_.Sigma_e(ei('eps_i'),ei('eps_i'))), sqrt(M_.Sigma_e(ei('eps_pcom'),ei('eps_pcom'))));
