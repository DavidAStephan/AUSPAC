% s11_detail_probe.m -- refresh rows for RDP Table "monetary_peaks" (S11) at the 1.-61 vintage.
% Growth-rate rows (dln_*) + ln_YEN, R0 exact state-space, 100bp eps_i.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
outdir = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_residuals_2026-08-18';
fid = fopen(fullfile(outdir,'s11_detail_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 's11_detail_probe');
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
H=80; X=zeros(n,H); X(:,1)=R(:,col('eps_i'))*0.25; for t=2:H, X(:,t)=T*X(:,t-1); end
P=@(v) X(row(v),:)';

pp('S11 detail rows, R0, 100bp eps_i, 1.-61 vintage (fraction x100 = %%; %%/q as-is):');
for v={'dln_c','dln_ib','dln_ih','dln_n'}
    y=100*P(v{1}); [~,q]=max(abs(y)); pp('  %-8s trough %+8.3f%% @Q%d', v{1}, y(q), q);
end
yen=100*P('ln_YEN'); [~,qy]=max(abs(yen));
lq=100*P('ln_Q'); pql=P('pQ_level');   % percent-class level, /100 bridge in the identity
pp('  ln_YEN   trough %+8.3f%% @Q%d ; decomposition at Q%d: real %+8.3f%% + deflator %+8.3f%%  (identity resid %.2e)', ...
   yen(qy), qy, qy, lq(qy), pql(qy), yen(qy)-(lq(qy)+pql(qy)));
fclose(fid);
fprintf('\nwrote s11_detail_probe.txt\n');
