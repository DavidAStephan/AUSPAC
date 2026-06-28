% forecast_routeB_diag.m -- ROUTE B feasibility diagnostic.
% The forecasting core is estimated equation-by-equation (OLS). Joint (SUR/3SLS) re-estimation only pays
% off if the equations' residuals CO-MOVE (then the cross-equation covariance carries information OLS
% ignores). The historical-replay controlling shocks U (10 x T) ARE those equations' residuals (the
% add-factors that make each observable hit data). So: extract U, compute its cross-correlation, and flag
% the co-moving pairs -> the joint-estimation targets + a go/no-go on Route B.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne); T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
% replay -> controlled-shock (residual) series U (no x Tn)
yp=zeros(n,1); U=zeros(no,Tn);
for t=1:Tn, u=B\(D2(:,t)-T(oi,:)*yp); U(:,t)=u; uv=zeros(ne,1); uv(ci)=u; yp=T*yp+R*uv; end
% drop COVID outliers (2020Q1-Q4 ~ cols 109-112) which dominate any correlation
keep=true(1,Tn); keep(max(1,Tn-15):min(Tn,Tn-12))=false;   % approx 2020 window near end
C=corrcoef(U(:,keep).');
lbl=map(:,1);

fid=fopen('forecast_routeB_diag.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('============ ROUTE B FEASIBILITY: core-equation residual co-movement ============');
p('Cross-correlation of the 10 forecasting-core residuals (replay add-factors), COVID window dropped:');
p('         %s', sprintf('%8s', lbl{:}));
for i=1:no, p('%-9s%s', lbl{i}, sprintf('%8.2f', C(i,:))); end
% flag co-moving pairs
p(''); p('Co-moving pairs (|corr|>0.30 off-diagonal) -- the joint-estimation targets:');
np=0; mx=0;
for i=1:no, for j=i+1:no
    if abs(C(i,j))>0.30, p('   %-12s <-> %-12s  corr = %+.2f', lbl{i}, lbl{j}, C(i,j)); np=np+1; end
    mx=max(mx,abs(C(i,j)));
end; end
if np==0, p('   (none above 0.30)'); end
p('');
% average absolute off-diagonal correlation
od=abs(C-eye(no)); avgC=sum(od(:))/(no*(no-1));
p('SUMMARY: %d co-moving pairs; max |corr| = %.2f; mean |off-diag corr| = %.2f.', np, mx, avgC);
p('VERDICT: joint (SUR) re-estimation is WORTHWHILE if there is meaningful co-movement (mean |corr| > ~0.2');
p('or several pairs > 0.3); LOW co-movement => OLS-per-equation is already near-efficient and Route B buys');
p('little (prefer the data/calibration refinements instead). Demand pairs (yhat_au/dln_c/dln_ib) and the');
p('price-wage pair (pi_au/pi_w) are the ones to watch.');
p('===============================================================================');
fclose(fid);
