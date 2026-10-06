% x9_b2c_frbdf_form.m -- principal-directed follow-up to the 2026-08-18 family check:
% re-key the consumption direct rate leg to the FR-BDF object menu, estimated on the
% MODEL-CONSISTENT states (replayed, x3 machinery -- never a two-sided-filter proxy).
%
% Menu (all in the M2-offset convention adopted in register 1.-49: theta==1, the imposed
% weight-1 expectation stack subtracted from the LHS; theta-free variants included as
% robustness, not decision objects):
%   S0  incumbent replicate: model i_gap(-1) LEVEL            (expect -0.181, HAC t -0.53)
%   S1  model r_LH real-gap(-1) LEVEL   = (i_lh - pi_c) dev   (FR-BDF alpha1 relocated)
%   S2  D(model r_LH real-gap)(-1)      difference form       (FR-BDF beta3 transcription)
%   S3  NO rate leg                                            (b2_c closed-negative candidate)
%   S4  S1 + S2 jointly
% Decision rule (doctrine: estimate SR dynamics; never impose a stylised fact against a
% significant estimate; object must match first -- M7/beta_uip/1.-49 seam):
%   adopt the FR-BDF-form leg only if HAC-significant on the model-consistent object;
%   otherwise b2_c -> 0 (closed negative) with the DSR/dep legs carrying the cash-flow
%   channel and the PAC stack carrying the intertemporal channel, as in the parents.
% Evidence only; nothing written back to au_pac.mod by this script.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE = '/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
addpath(fullfile(HERE,'forecast'));
OUTD = '/Users/davidstephan/Documents/AUSPAC/research/comparators/consumption_family_check_2026-08-18';
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

ig_r=row('i_gap'); pe_r=row('pac_expectation_pac_c');
ilh_r=row('i_lh'); pic_r=row('pi_c');
ig_path=nan(Tn,1); pe_path=nan(Tn,1); rlh_path=nan(Tn,1);
yprev=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u;
    yprev=T*yprev+R*uvec;
    ig_path(t)=yprev(ig_r); pe_path(t)=yprev(pe_r);
    rlh_path(t)=yprev(ilh_r)-yprev(pic_r);   % real lending-rate gap state, deviation space, %/q class
end
assert(Tn==132, 'estimation panel length changed (%d)', Tn);
rep_dates = (datetime(1993,4,1) + calquarters(0:Tn-1))';

cd('/Users/davidstephan/Documents/AUSPAC');
addpath('research/comparators/cross_model_comparison_2026-08-08/p5/households_f6'); addpath('data');
F = f6_data();
kt = year(F.dates)*4 + quarter(F.dates);
kr = year(rep_dates)*4 + quarter(rep_dates);
ig_m = nan(F.nQ,1); pe_m = nan(F.nQ,1); rlh_m = nan(F.nQ,1);
for i=1:F.nQ
    j=find(kr==kt(i),1);
    if ~isempty(j), ig_m(i)=ig_path(j); pe_m(i)=100*pe_path(j); rlh_m(i)=rlh_path(j); end
end
L = @(x) [NaN; x(1:end-1)];
one=ones(F.nQ,1);
ecm_l=L(F.ecm); dc_l=L(F.dln_c); dyb_l=L(F.dy_bar); wb_l=L(F.wb);
yh_l=L(F.yhat_au); htm_l=L(F.HtM_leg);
ig_mod_l=L(ig_m); rlh_l=L(rlh_m); drlh=[NaN;diff(rlh_m)]; drlh_l=L(drlh);
dum=[F.d20q1,F.d20q2,F.d20q3,F.d20q4]; dumn={'d_20Q1','d_20Q2','d_20Q3','d_20Q4'};
y=F.dln_c; yr=year(F.dates);
w_full=true(F.nQ,1); w_noC=~(yr==2020|yr==2021);

fprintf('diag: corr(rlh_gap, i_gap)=%+.3f  std rlh %.3f vs i_gap %.3f  AR1 rlh %.3f vs i_gap %.3f\n', ...
  corr(rlh_m(~isnan(rlh_m)&~isnan(ig_m)), ig_m(~isnan(rlh_m)&~isnan(ig_m))), ...
  std(rlh_m,'omitnan'), std(ig_m,'omitnan'), ar1(rlh_m), ar1(ig_m));

base = {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ...
        yh_l,'b3_c yhat(-1)'; htm_l,'b_HtM(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'};
addrow=@(C,x,nm) [C; {x,nm}];

S0 = addrow(base, ig_mod_l, 'b2_c model i_gap(-1) LEVEL');
S1 = addrow(base, rlh_l,    'b2_c model rLH_gap(-1) LEVEL');
S2 = addrow(base, drlh_l,   'b2_c D(rLH_gap)(-1) DIFF');
S3 = base;
S4 = addrow(addrow(base, rlh_l,'rLH_gap(-1) LEVEL'), drlh_l,'D(rLH_gap)(-1) DIFF');

yoff = y - pe_m;   % theta == 1 offset (imposed weight-1 stack)
R0=runspec('S0 offset: model i_gap LEVEL   [full]', yoff, S0, dum, dumn, w_full);
R1=runspec('S1 offset: rLH_gap LEVEL       [full]', yoff, S1, dum, dumn, w_full);
R2=runspec('S2 offset: D(rLH_gap) DIFF     [full]', yoff, S2, dum, dumn, w_full);
R3=runspec('S3 offset: NO rate leg         [full]', yoff, S3, dum, dumn, w_full);
R4=runspec('S4 offset: LEVEL + DIFF        [full]', yoff, S4, dum, dumn, w_full);
R5=runspec('S1 offset: rLH_gap LEVEL       [2020-21 dropped]', yoff, S1, dum, dumn, w_noC);
R6=runspec('S2 offset: D(rLH_gap) DIFF     [2020-21 dropped]', yoff, S2, dum, dumn, w_noC);
R7=runspec('S2 theta-free: DIFF + pac_exp free', y, addrow(S2, pe_m,'theta_E pac_exp (replay)'), dum, dumn, w_full);

out=fullfile(OUTD,'results_x9_b2c_frbdf_form.txt');
fid=fopen(out,'w'); pr=@(varargin) fprintf(fid,varargin{:});
pr('x9_b2c_frbdf_form -- FR-BDF-object menu for the consumption direct rate leg\n');
pr('replay: controlled-shock inversion, 11-observable production map, REGIME=0, full panel\n');
pr('rlh_gap state = i_lh - pi_c deviations (the object a re-keyed leg would multiply)\n');
pr('offset convention: LHS = dln_c - replay pac_exp (theta==1, the 1.-49 M2 design)\n\n');
pr('diag: corr(rlh_gap, i_gap)=%+.3f  std rlh %.3f vs i_gap %.3f  AR1 rlh %.3f vs i_gap %.3f\n\n', ...
  corr(rlh_m(~isnan(rlh_m)&~isnan(ig_m)), ig_m(~isnan(rlh_m)&~isnan(ig_m))), ...
  std(rlh_m,'omitnan'), std(ig_m,'omitnan'), ar1(rlh_m), ar1(ig_m));
for s={R0,R1,R2,R3,R4,R5,R6,R7}
    s=s{1};
    pr('=== %s ===\n  N=%d  R2=%.4f\n', s.title, s.n, s.R2);
    pr('  %-34s %9s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)');
    for j=1:numel(s.names)
        pr('  %-34s %9.4f %10.4f %8.2f %10.4f %8.2f\n', s.names{j}, s.b(j), s.se_ols(j), s.t_ols(j), s.se_hac(j), s.t_hac(j));
    end
    pr('\n');
end
fclose(fid);
fprintf('\nWROTE %s\n', out); type(out);

function r=ar1(x)
v=~isnan(x)&~isnan([NaN;x(1:end-1)]);
xl=[NaN;x(1:end-1)]; r=corr(x(v),xl(v));
end

function s = runspec(title, y, cols, dum, dumn, mask)
X=[]; names={};
for i=1:size(cols,1), X=[X, cols{i,1}]; names{end+1}=cols{i,2}; end %#ok<AGROW>
X=[X,dum]; names=[names,dumn];
y=y(:); v=mask(:)&~any(isnan([X y]),2);
keep=true(1,size(X,2));
for j=1:size(X,2), if all(X(v,j)==0), keep(j)=false; end; end
X=X(:,keep); names=names(keep);
Xv=X(v,:); yv=y(v); n=numel(yv); k=size(Xv,2);
b=(Xv'*Xv)\(Xv'*yv); e=yv-Xv*b;
s2=(e'*e)/(n-k); XtXi=inv(Xv'*Xv); se_ols=sqrt(diag(s2*XtXi));
Lg=4; S=(Xv.*e)'*(Xv.*e);
for l=1:Lg
    w=1-l/(Lg+1);
    G=(Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l));
    S=S+w*(G+G');
end
V=XtXi*S*XtXi*n/(n-k); se_hac=sqrt(diag(V));
R2=1-(e'*e)/sum((yv-mean(yv)).^2);
s=struct('title',title,'names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols, ...
         'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'n',n);
end
