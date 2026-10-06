% x7_b0ib_model_object.m -- register 1.-50 candidate (c): re-estimate the business-investment
% EC speed b0_ib on the MODEL-CONSISTENT object (replayed ib_hat - ln_ib_level_nm), the state
% the live equation multiplies. Live b0_ib = 0.096 (2026-07-10 data-gap audit, data-space ECM).
% Two variants: (i) all legs free; (ii) offset form -- non-EC legs imposed at live values,
% so the regression asks only "what EC speed does the data want on this object?".
% Evidence only.
clear; clc;
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
OUTD='/Users/davidstephan/Documents/AUSPAC/research/comparators/family_comparison_2026-08-14';
dynare au_pac.mod -DREGIME=0 nograph noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
assert(Tn==132,'panel length changed');
keep={'ib_hat','ln_ib_level_nm','pac_expectation_pac_ib_nm','yhat_nm_dem','ln_N_eff','ln_lambdaN','rKB_hat','ln_K_nm'};
KP=nan(numel(keep),Tn); yprev=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u;
    yprev=T*yprev+R*uvec;
    for k2=1:numel(keep), KP(k2,t)=yprev(row(keep{k2})); end
end
rk=@(nm) KP(strcmp(keep,nm),:)';
rep_dates=(datetime(1993,4,1)+calquarters(0:Tn-1))';

b1=prm('b1_ib'); b2=prm('b2_ib'); b3=prm('b3_ib'); lam=prm('lambda_kacc');
thq=prm('theta_kq'); wqn=prm('w_qn_nm'); b0live=prm('b0_ib');
L=@(x)[NaN;x(1:end-1)]; LL=@(x)[NaN;NaN;x(1:end-2)];

y  = D.dln_ib(:);                          % pp/q, data
EC = (L(rk('ib_hat'))-L(rk('ln_ib_level_nm')))*100;    % pp
pe = 100*rk('pac_expectation_pac_ib_nm');
acc= (L(rk('yhat_nm_dem'))-LL(rk('yhat_nm_dem')))/wqn*100;
tq = (L(rk('ln_N_eff'))+L(rk('ln_lambdaN'))-thq*L(rk('rKB_hat'))-L(rk('ln_K_nm')))*100;
dl1=L(y); dl2=LL(y);
yr=year(rep_dates); one=ones(Tn,1);
dum=[double(yr==2020&quarter(rep_dates)==1),double(yr==2020&quarter(rep_dates)==2), ...
     double(yr==2020&quarter(rep_dates)==3),double(yr==2020&quarter(rep_dates)==4),double(yr==2021)];
dumn={'d20q1','d20q2','d20q3','d20q4','d2021'};
w_full=true(Tn,1); w_noC=~(yr==2020|yr==2021);

Rr={};
Rr{end+1}=runspec('I   ALL FREE: dln_ib on replay EC + lags + pac + acc + TobinQ [full]', y, ...
 {one,'(c)'; EC,'b0_ib EC(-1)'; dl1,'b1'; dl2,'b2'; pe,'pac_exp'; acc,'b3 acc'; tq,'lambda_kacc TobinQ'}, dum, dumn, w_full);
Rr{end+1}=runspec('I   [2020-21 DROPPED]', y, ...
 {one,'(c)'; EC,'b0_ib EC(-1)'; dl1,'b1'; dl2,'b2'; pe,'pac_exp'; acc,'b3 acc'; tq,'lambda_kacc TobinQ'}, dum, dumn, w_noC);
yoff = y - pe - b3*acc - lam*tq - b1*dl1 - b2*dl2;
Rr{end+1}=runspec('II  OFFSET: non-EC legs at LIVE values; only b0 free [full]', yoff, ...
 {one,'(c)'; EC,'b0_ib EC(-1)'}, dum, dumn, w_full);
Rr{end+1}=runspec('II  [2020-21 DROPPED]', yoff, {one,'(c)'; EC,'b0_ib EC(-1)'}, dum, dumn, w_noC);

out=fullfile(OUTD,'results_x7_b0ib_model_object.txt');
fid=fopen(out,'w'); pr=@(varargin) fprintf(fid,varargin{:});
pr('x7_b0ib_model_object -- b0_ib on the replayed model-consistent EC object (live 0.096)\n');
pr('generated %s\nLHS: estimation_data dln_ib (pp/q). Replay: 11-obs production map, R0.\n\n', datestr(now));
for i=1:numel(Rr)
    s=Rr{i};
    pr('=== %s ===\n  N=%d  R2=%.4f\n', s.title, s.n, s.R2);
    pr('  %-30s %9s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)');
    for j2=1:numel(s.names)
        pr('  %-30s %9.4f %10.4f %8.2f %10.4f %8.2f\n', s.names{j2}, s.b(j2), s.se_ols(j2), s.t_ols(j2), s.se_hac(j2), s.t_hac(j2));
    end
    pr('\n');
end
fclose(fid);
fprintf('WROTE %s\n', out); type(out);

function s=runspec(title,y,cols,dum,dumn,mask)
X=[]; names={};
for i=1:size(cols,1), X=[X,cols{i,1}]; names{end+1}=cols{i,2}; end %#ok<AGROW>
X=[X,dum]; names=[names,dumn];
y=y(:); v=mask(:)&~any(isnan([X y]),2);
kp=true(1,size(X,2));
for j2=1:size(X,2), if all(X(v,j2)==0), kp(j2)=false; end, end
X=X(:,kp); names=names(kp);
Xv=X(v,:); yv=y(v); nn=numel(yv); kk=size(Xv,2);
b=(Xv'*Xv)\(Xv'*yv); e=yv-Xv*b;
s2=(e'*e)/(nn-kk); XtXi=inv(Xv'*Xv); se_ols=sqrt(diag(s2*XtXi));
Lg=4; S=(Xv.*e)'*(Xv.*e);
for l=1:Lg
    w=1-l/(Lg+1);
    G=(Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l));
    S=S+w*(G+G');
end
V=XtXi*S*XtXi*nn/(nn-kk); se_hac=sqrt(diag(V));
R2=1-(e'*e)/sum((yv-mean(yv)).^2);
s=struct('title',title,'names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols, ...
         'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'n',nn);
end
