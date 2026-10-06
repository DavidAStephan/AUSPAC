% x6_ih_usercost.m -- register 1.-50 candidate (a): estimate the dwelling user-cost
% semi-elasticity on AU data with the REGRESSOR OBJECT fixed first (the 1.-49 lesson).
%
% The live channel: ih_hat carries a_ih_uc = -0.3132 on uc_h_gap(-1) (fraction class,
% rho_ih_aux = 0.699 => LR semi-elasticity A_UC = a_ih_uc/(1-rho) = -1.04 per unit uc,
% i.e. -0.26% of IH per 1pp-annual sustained real mortgage rise). XM-H1 adopted that as the
% re-routed LEGACY magnitude and recorded the family 7-9x higher. Prior AU attempts on the
% RAW composite level were "not AU-identified" -- plausibly the same object problem b2_c had.
%
% Design (three specs, all vs data dln_ih / detrended ln IH from dwelling_data_quarterly):
%   A  LR level: HP(1e5)-detrended log real dwelling inv on the REPLAYED uc_h_gap(-1)
%      (the model-filtered stationary object) + replayed ph_gap + rel-price legs. OLS+HAC.
%      Coefficient = A_UC candidate directly (per unit uc, fraction class).
%   B  Model-consistent SR: data dln_ih on REPLAYED (ih_hat - ln_ih)(-1) [free speed],
%      dln_ih lags, replayed pac_exp_ih, D(yhat), dln_ph(-1) -- PLUS uc_replay(-1) directly.
%      If the live target carried enough user cost, uc_replay gets ~0 here (its content
%      arrives through the EC term). A significant negative coefficient c_uc measures the
%      UNDER-CARRY; the implied LR top-up is c_uc/b0. Decision object.
%   C  Same as A but on the DATA-BUILT composite (mortgage/4, pi gap, c_eg_h*dln_ph),
%      demeaned -- the object the old "not identified" claim was made on; reported for
%      the record, expected weak/trending.
% Windows: full, 2020-21 dropped (HomeBuilder), pre-2015. Nothing written to the model.

clear; clc;
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
addpath(fullfile(HERE,'forecast'));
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
keep={'uc_h_gap','ih_hat','ln_ih_level','pac_expectation_pac_ih','yhat_au','dln_ph','ph_gap','p_IH_level','p_C_level'};
KP=nan(numel(keep),Tn); yprev=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u;
    yprev=T*yprev+R*uvec;
    for k2=1:numel(keep), KP(k2,t)=yprev(row(keep{k2})); end
end
rep_dates=(datetime(1993,4,1)+calquarters(0:Tn-1))';
rk=@(nm) KP(strcmp(keep,nm),:)';

% ---- data panel --------------------------------------------------------------
cd('/Users/davidstephan/Documents/AUSPAC');
DW=readtable('data/dwelling_data_quarterly.csv');
dw_dates=datetime(DW.year,3*DW.quarter-2,1);
key=@(d) year(d)*4+quarter(d); kt=key(rep_dates);
al=@(kk,vv) local_align(kk,vv,kt);
IH  = al(key(dw_dates), DW.I_dw_cvm_sa);
M2=readtable('data/au_mortgage_rate_q.csv');
mq=cellfun(@(s) sscanf(s,'%dQ%d')', M2.date, 'UniformOutput', false); mq=vertcat(mq{:});
MR = al(mq(:,1)*4+mq(:,2), M2.mortgage_rate_ann_pct);
BD=readtable('dataset.csv'); kB=key(BD.date);
pi_gap = al(kB, BD.au_pi-BD.au_pi_bar);
[yq_ph, phv]=load_macro_csv_local('data/house_price_spliced.csv','ph_spliced');
PH = al(yq_ph, phv);

lnih = log(IH);
tr5  = hp_tr(lnih,1e5);
ih_gap_data = 100*(lnih - tr5);                    % pp, decade cycles retained
dlnih = 100*[NaN; diff(lnih)];                     % pp/q
dlnph_data = [NaN; diff(log(PH))];                 % fraction/q (model dln_ph class)
ceg_h = 0.5481;
uc_data = (MR/4)/100 - pi_gap/100 - ceg_h*[NaN; dlnph_data(1:end-1)];
uc_data = uc_data - mean(uc_data,'omitnan');       % demeaned composite (spec C object)

% replayed objects on the same grid
ucr=rk('uc_h_gap'); ecr=rk('ih_hat')-rk('ln_ih_level'); per=100*rk('pac_expectation_pac_ih');
yh=rk('yhat_au'); dph=rk('dln_ph'); phg=rk('ph_gap'); relp=(rk('p_IH_level')-rk('p_C_level'))/100;

L=@(x)[NaN;x(1:end-1)];
yr=year(rep_dates); one=ones(Tn,1);
dum=[double(yr==2020&quarter(rep_dates)==1),double(yr==2020&quarter(rep_dates)==2), ...
     double(yr==2020&quarter(rep_dates)==3),double(yr==2020&quarter(rep_dates)==4), ...
     double(yr==2021)];
dumn={'d20q1','d20q2','d20q3','d20q4','d2021'};
w_full=true(Tn,1); w_noC=~(yr==2020|yr==2021); w_pre15=rep_dates<=datetime(2014,10,1);

Rr={};
% --- A: LR level on replayed uc
Rr{end+1}=runspec('A  LR: IH gap(1e5) on REPLAYED uc(-1) + ph legs [full]', ih_gap_data, ...
  {one,'(c)'; L(ucr)*100,'A_UC uc_replay(-1) [/100: per unit]'; L(phg)*100,'ph_gap(-1) (pp)'; L(relp)*100,'relprice(-1) (pp)'}, dum, dumn, w_full);
Rr{end+1}=runspec('A  [2020-21 DROPPED]', ih_gap_data, ...
  {one,'(c)'; L(ucr)*100,'A_UC uc_replay(-1)'; L(phg)*100,'ph_gap(-1)'; L(relp)*100,'relprice(-1)'}, dum, dumn, w_noC);
Rr{end+1}=runspec('A  [pre-2015]', ih_gap_data, ...
  {one,'(c)'; L(ucr)*100,'A_UC uc_replay(-1)'; L(phg)*100,'ph_gap(-1)'; L(relp)*100,'relprice(-1)'}, dum, dumn, w_pre15);
% --- B: model-consistent SR with direct uc leg
dl=L(dlnih);
Rr{end+1}=runspec('B  SR: dln_ih on replay EC + lags + pac + Dyhat + dln_ph + UC direct [full]', dlnih, ...
  {one,'(c)'; L(ecr)*100,'b0 (ihhat-lnih)(-1) (pp)'; dl,'b1 dln_ih(-1)'; per,'pac_exp (replay)'; ...
   (yh-L(yh))*100,'b3 D(yhat) (pp)'; L(dph)*100,'c_eg dln_ph(-1) (pp)'; L(ucr)*100,'c_uc uc_replay(-1) (pp)'}, dum, dumn, w_full);
Rr{end+1}=runspec('B  [2020-21 DROPPED]', dlnih, ...
  {one,'(c)'; L(ecr)*100,'b0 EC(-1)'; dl,'b1 dln_ih(-1)'; per,'pac_exp'; ...
   (yh-L(yh))*100,'b3 D(yhat)'; L(dph)*100,'c_eg dln_ph(-1)'; L(ucr)*100,'c_uc uc_replay(-1)'}, dum, dumn, w_noC);
Rr{end+1}=runspec('B  [pre-2015]', dlnih, ...
  {one,'(c)'; L(ecr)*100,'b0 EC(-1)'; dl,'b1 dln_ih(-1)'; per,'pac_exp'; ...
   (yh-L(yh))*100,'b3 D(yhat)'; L(dph)*100,'c_eg dln_ph(-1)'; L(ucr)*100,'c_uc uc_replay(-1)'}, dum, dumn, w_pre15);
% --- C: the old object (data composite level), for the record
Rr{end+1}=runspec('C  LR: IH gap on DATA-BUILT uc composite (-1) [full] (the "not identified" object)', ih_gap_data, ...
  {one,'(c)'; L(uc_data)*100,'A_UC uc_data(-1)'; L(phg)*100,'ph_gap(-1)'}, dum, dumn, w_full);
Rr{end+1}=runspec('C  [2020-21 DROPPED]', ih_gap_data, ...
  {one,'(c)'; L(uc_data)*100,'A_UC uc_data(-1)'; L(phg)*100,'ph_gap(-1)'}, dum, dumn, w_noC);

out=fullfile(OUTD,'results_x6_ih_usercost.txt');
fid=fopen(out,'w'); pr=@(varargin) fprintf(fid,varargin{:});
pr('x6_ih_usercost -- register 1.-50(a): dwelling user-cost semi-elasticity, object-identity-first\n');
pr('generated %s\n', datestr(now));
pr('LHS: ABS dwelling inv CVM (dwelling_data_quarterly.csv). Replay: 11-obs production map.\n');
pr('units: uc legs scaled x100 => coefficients are per PERCENT of uc (multiply by 100 for per-unit A_UC).\n');
pr('live: a_ih_uc=-0.3132, rho_ih_aux=0.699 => A_UC=-1.04 per unit = -0.0104 per percent-of-uc.\n');
pr('decision: spec B c_uc significant-negative => target under-carries; LR top-up = c_uc/b0.\n\n');
for i=1:numel(Rr)
    s=Rr{i};
    pr('=== %s ===\n  N=%d  R2=%.4f\n', s.title, s.n, s.R2);
    pr('  %-38s %9s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)');
    for j2=1:numel(s.names)
        pr('  %-38s %9.4f %10.4f %8.2f %10.4f %8.2f\n', s.names{j2}, s.b(j2), s.se_ols(j2), s.t_ols(j2), s.se_hac(j2), s.t_hac(j2));
    end
    pr('\n');
end
fclose(fid);
fprintf('WROTE %s\n', out); type(out);

function vq=local_align(ks,vs,kt)
vq=nan(numel(kt),1);
for i=1:numel(kt), j=find(ks==kt(i),1); if ~isempty(j), vq(i)=vs(j); end, end
end
function [yq,v]=load_macro_csv_local(f,colname)
Tt=readtable(f); yq=year(Tt.date)*4+quarter(Tt.date); v=Tt.(colname);
end
function trend=hp_tr(y,lambda)
y=y(:); nq=numel(y); trend=nan(nq,1);
valid=find(~isnan(y)); if numel(valid)<4, return; end
lo=valid(1); hi=valid(end); span=lo:hi; ys=y(span);
nm=isnan(ys); if any(nm), idx=find(~nm); ys=interp1(idx,ys(idx),1:numel(ys),'linear')'; end
ns2=numel(ys); e=ones(ns2,1);
D2m=spdiags([e -2*e e],0:2,ns2-2,ns2);
A=speye(ns2)+lambda*(D2m'*D2m); trend(span)=A\ys;
end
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
