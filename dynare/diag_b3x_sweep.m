% diag_b3x_sweep.m -- D2c investigation: sweep b3_x (SR export-vs-FX response) in REGIME=0,
% reporting the monetary IRF depth, the export-to-FX sign signature, and reversion, WITHOUT
% recompiling (b3_x enters the Jacobian -> re-eval dynamic_g1 at the modified param). Production
% regime is REGIME=0, so this is the decision-relevant sweep; REGIME=2 spot-checked separately.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog
n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
jb = find(strcmp(M_.param_names,'b3_x'),1);
yy0 = repmat(ys,3,1); x0 = zeros(1,ne); stdv = sqrt(diag(M_.Sigma_e));
gidx = @(v) find(strcmp(M_.endo_names,v),1);
ji = find(strcmp(M_.exo_names,'eps_i'),1);  js = find(strcmp(M_.exo_names,'eps_s'),1);
jp = find(strcmp(M_.exo_names,'eps_pcm_f'),1);
H = 200;
fprintf('\n b3_x | mon yhat_au peak@Q (end) | eps_s: dln_x@Q1 ln_x_lvl-peak | eps_pcm: yhat_au-peak | max|eig|\n');
for b3 = [-0.3610, -0.10, 0.0, 0.05, 0.092, 0.10]
  p = M_.params; p(jb) = b3;
  g1 = full(au_pac.dynamic_g1(yy0, x0, p, ys, M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
  Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
  T=-(J0\Jm1); R=-(J0\Jexo); me=max(abs(eig(T)));
  irf=@(js_,sc)irf_path(T,R,js_,stdv,sc,n,H);
  % monetary 100bp
  Yi=irf(ji,0.25/stdv(ji)); yh=Yi(gidx('yhat_au'),:)*100; [~,q]=max(abs(yh));
  % FX shock (1 std eps_s): export growth sign + export-level peak
  Ys=irf(js,1); dx=Ys(gidx('dln_x'),:)*100; lx=Ys(gidx('ln_x_level'),:)*100; [~,qx]=max(abs(lx));
  sgs=Ys(gidx('s_gap'),1)*100;
  % commodity (1 std eps_pcm_f)
  Yp=irf(jp,1); yhp=Yp(gidx('yhat_au'),:)*100; [~,qp]=max(abs(yhp));
  fprintf(' %+5.3f | %+7.4f%% @Q%-2d (%+.4f) | dln_x %+6.4f (s_gap@1 %+.3f), lvl %+6.4f@Q%-2d | %+7.4f%%@Q%-2d | %.6f\n', ...
    b3, yh(q), q, yh(end), dx(1), sgs, lx(qx), qx, yhp(qp), qp, me);
end

function Y = irf_path(T,R,j,stdv,sc,n,H)
  Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
