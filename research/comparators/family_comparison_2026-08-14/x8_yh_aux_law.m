% x8_yh_aux_law.m -- register 1.-51: re-estimate the consumption belief income law
% (yh_ratio_hat AR) on repaired data with the OBJECT built correctly first.
%
% Live law (au_pac.mod + aux_consumption.mod): yh = 0.93*yh(-1) + 0.12*yhat(-1) - 0.07*u(-1).
% Provenance claims "L2/Phase B posterior" but predates the L2 time-scramble repair; the
% repaired layer's stored A7c regression says AR1 0.47 / u -0.85 -- on the LABOUR-income
% PROXY object. Here the object is built properly, two ways:
%   Object A (wp736 eq 60, what pv_yh prices): log real household disposable income minus
%            log TREND output (HP 1e5), demeaned.  GDI = ABS A2302939L / consumption
%            deflator A2303940R; GDP = manual au_gdp_cvm.
%   Object B (the literal ratio gap): log(real GDI) - log(GDP), demeaned.
% Law regression: x = c + rho*x(-1) + b_y*yhat_au(-1) + b_u*u_gap(-1) [+COVID dummies].
% Units: everything pp -- coefficients transfer 1:1 to the fraction-class model law.
% Report the PV factor (1-beta_c)/(1-beta_c*rho) at beta_c=0.95 for each rho.
% Evidence only.

clear; clc;
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(here)));
addpath(fullfile(root,'data'));
addpath(fullfile(root,'research','comparators/cross_model_comparison_2026-08-08','p5','households_f6'));
D = f6_data();                       % dates, yhat_au (HP1600 GDP gap, pp)
kt = year(D.dates)*4 + quarter(D.dates);
al = @(kk,vv) local_align(kk,vv,kt);

[dGD, GD] = get_series('A2302939L');          % gross disposable income, nominal SA
[dPC, PC] = get_series('A2303940R');          % consumption deflator
GDq = al(year(dGD)*4+quarter(dGD), GD(:));
PCq = al(year(dPC)*4+quarter(dPC), PC(:));
M = readtable(fullfile(root,'data','manual_data_quarterly.csv'));
GDPq = al(year(datetime(M.date))*4+quarter(datetime(M.date)), M.au_gdp_cvm);

L2 = load(fullfile(root,'data','l2_data_layer_v2.mat'));
addpath(fullfile(root,'data','pac_helpers')); l2_time_integrity(L2);
u_pp = al(year(L2.dates)*4+quarter(L2.dates), L2.u_hat(:));   % pp (repaired, guarded)

lyh  = log(GDq./PCq);                 % log real disposable income
lgdp = log(GDPq);
trend5 = hp_tr(lgdp, 1e5);
A = 100*(lyh - trend5); A = A - mean(A,'omitnan');    % object A: yh - ybar (pp)
B = 100*(lyh - lgdp);   B = B - mean(B,'omitnan');    % object B: ratio gap (pp)
% A carries the secular income/output drift too -- de-drift with its own very smooth trend
A2 = 100*(lyh - trend5); A2 = A2 - hp_tr(A2/100,1e5)*100;      % de-drifted variant
B2 = B - hp_tr(B/100,1e5)*100;                                  % de-drifted ratio

L = @(x)[NaN;x(1:end-1)];
yr = year(D.dates); one = ones(D.nQ,1);
dum  = [D.d20q1, D.d20q2, D.d20q3, D.d20q4, double(yr==2021)];
dumn = {'d20q1','d20q2','d20q3','d20q4','d2021'};
w_full = true(D.nQ,1); w_noC = ~(yr==2020|yr==2021); w_pre20 = D.dates<=datetime(2019,10,1);

specs = {'A  yh - ybar (HP1e5 trend)',A; 'A2 de-drifted', A2; 'B  ratio gap', B; 'B2 ratio de-drifted', B2};
Rr={};
for i=1:size(specs,1)
    x=specs{i,2};
    Rr{end+1}=runspec(sprintf('%s [full]',specs{i,1}), x, ...
      {one,'(c)'; L(x),'rho_yh_aux x(-1)'; L(D.yhat_au),'a_yh_y yhat(-1)'; L(u_pp),'a_yh_u u(-1)'}, dum, dumn, w_full); %#ok<AGROW>
end
x=specs{2,2};
Rr{end+1}=runspec('A2 [2020-21 DROPPED]', x, {one,'(c)'; L(x),'rho_yh_aux x(-1)'; L(D.yhat_au),'a_yh_y yhat(-1)'; L(u_pp),'a_yh_u u(-1)'}, dum, dumn, w_noC);
Rr{end+1}=runspec('A2 [pre-2020]',        x, {one,'(c)'; L(x),'rho_yh_aux x(-1)'; L(D.yhat_au),'a_yh_y yhat(-1)'; L(u_pp),'a_yh_u u(-1)'}, dum, dumn, w_pre20);
x=specs{4,2};
Rr{end+1}=runspec('B2 [2020-21 DROPPED]', x, {one,'(c)'; L(x),'rho_yh_aux x(-1)'; L(D.yhat_au),'a_yh_y yhat(-1)'; L(u_pp),'a_yh_u u(-1)'}, dum, dumn, w_noC);
Rr{end+1}=runspec('B2 [pre-2020]',        x, {one,'(c)'; L(x),'rho_yh_aux x(-1)'; L(D.yhat_au),'a_yh_y yhat(-1)'; L(u_pp),'a_yh_u u(-1)'}, dum, dumn, w_pre20);

out=fullfile(here,'results_x8_yh_aux_law.txt');
fid=fopen(out,'w'); pr=@(varargin) fprintf(fid,varargin{:});
pr('x8_yh_aux_law -- register 1.-51: the consumption belief income law, object-first\n');
pr('generated %s\n', datestr(now));
pr('LIVE: rho_yh_aux=0.93 a_yh_y=0.12 a_yh_u=-0.07 ; PV factor (1-b)/(1-b*rho) at beta_c=0.95:\n');
pv=@(r) 0.05/(1-0.95*r);
pr('  rho 0.93 -> PV %.3f ; rho 0.47 -> PV %.3f (L2 A7c proxy-object reference)\n\n', pv(0.93), pv(0.47));
for i=1:numel(Rr)
    s=Rr{i};
    pr('=== %s ===\n  N=%d  R2=%.4f\n', s.title, s.n, s.R2);
    pr('  %-28s %9s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)');
    for j2=1:numel(s.names)
        pr('  %-28s %9.4f %10.4f %8.2f %10.4f %8.2f\n', s.names{j2}, s.b(j2), s.se_ols(j2), s.t_ols(j2), s.se_hac(j2), s.t_hac(j2));
    end
    ir=find(strncmp(s.names,'rho',3),1);
    if ~isempty(ir), pr('  -> PV factor at this rho: %.3f (live 0.93 -> %.3f)\n', pv(s.b(ir)), pv(0.93)); end
    pr('\n');
end
fclose(fid);
fprintf('WROTE %s\n', out); type(out);

function vq=local_align(ks,vs,kt)
vq=nan(numel(kt),1);
for i=1:numel(kt), j=find(ks==kt(i),1); if ~isempty(j), vq(i)=vs(j); end, end
end
function trend=hp_tr(y,lambda)
y=y(:); nq=numel(y); trend=nan(nq,1);
valid=find(~isnan(y)); if numel(valid)<4, return; end
lo=valid(1); hi=valid(end); span=lo:hi; ys=y(span);
nm=isnan(ys); if any(nm), idx=find(~nm); ys=interp1(idx,ys(idx),1:numel(ys),'linear')'; end
ns2=numel(ys); e=ones(ns2,1);
D2m=spdiags([e -2*e e],0:2,ns2-2,ns2);
Am=speye(ns2)+lambda*(D2m'*D2m); trend(span)=Am\ys;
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
