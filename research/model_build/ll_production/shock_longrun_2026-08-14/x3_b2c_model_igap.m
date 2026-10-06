% x3_b2c_model_igap.m -- register 1.-49: re-estimate b2_c on the MODEL's own i_gap state.
%
% Motivation (tightening_backtest_2224 + x2): the 2022-24 overshoot is driven by the
% direct leg, and the mechanism is an OBJECT MISMATCH -- b2_c = -0.71/-0.91 was estimated
% on a two-sided HP(1600) gap of the quarterly cash rate (fast-reverting; 2022-24 peak
% +0.32 %/q), but in the model it multiplies i_gap, a Taylor-rule deviation state with
% rule persistence lambda_i (2022-24 conditional delta averaged ~+0.8 %/q sustained).
% Same coefficient, ~3x the operand integral => ~3-4x MARTIN on the episode.
%
% Remedy-(a) candidate value: estimate the SAME x1 incumbent spec but with the regressor
% replaced by the model's replayed i_gap state -- the filtered state the b2_c leg actually
% multiplies in production (controlled-shock inversion on the 11-observable map, as in
% forecast_conditional.m / tightening_backtest_2224.m). Evidence only; nothing written back.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE = '/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
addpath(fullfile(HERE,'forecast'));
OUTD = '/Users/davidstephan/Documents/AUSPAC/research/model_build/ll_production/shock_longrun_2026-08-14';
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
ig_path=nan(Tn,1); pe_path=nan(Tn,1);
yprev=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u;
    yprev=T*yprev+R*uvec;
    ig_path(t)=yprev(ig_r); pe_path(t)=yprev(pe_r);
end
% estimation panel is 1993Q2..2026Q1 (asserted); build matching dates
assert(Tn==132, 'estimation panel length changed (%d)', Tn);
rep_dates = (datetime(1993,4,1) + calquarters(0:Tn-1))';

% ---- regression on the f6 panel with the model-replay i_gap ------------------
cd('/Users/davidstephan/Documents/AUSPAC');
addpath('research/comparators/cross_model_comparison_2026-08-08/p5/households_f6'); addpath('data');
F = f6_data();
kt = year(F.dates)*4 + quarter(F.dates);
kr = year(rep_dates)*4 + quarter(rep_dates);
ig_m = nan(F.nQ,1); pe_m = nan(F.nQ,1);
for i=1:F.nQ
    j=find(kr==kt(i),1);
    if ~isempty(j), ig_m(i)=ig_path(j); pe_m(i)=100*pe_path(j); end   % pe -> pp/q
end
L = @(x) [NaN; x(1:end-1)];
one=ones(F.nQ,1);
ecm_l=L(F.ecm); dc_l=L(F.dln_c); dyb_l=L(F.dy_bar); wb_l=L(F.wb);
yh_l=L(F.yhat_au); htm_l=L(F.HtM_leg);
ig_hp_l=L(F.i_gap); ig_mod_l=L(ig_m);
dum=[F.d20q1,F.d20q2,F.d20q3,F.d20q4]; dumn={'d_20Q1','d_20Q2','d_20Q3','d_20Q4'};
y=F.dln_c; yr=year(F.dates);
w_full=true(F.nQ,1); w_noC=~(yr==2020|yr==2021);

fprintf('corr(model i_gap, HP i_gap) = %+.3f;  std model %.3f vs HP %.3f;  AR1 model %.3f vs HP %.3f\n', ...
  corr(ig_m(~isnan(ig_m)&~isnan(F.i_gap)), F.i_gap(~isnan(ig_m)&~isnan(F.i_gap))), ...
  std(ig_m,'omitnan'), std(F.i_gap,'omitnan'), ar1(ig_m), ar1(F.i_gap));

base_hp  = {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_hp_l,'b2_c i_gapHP(-1)'; ...
            yh_l,'b3_c yhat(-1)'; htm_l,'b_HtM(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'};
base_mod = base_hp; base_mod{4,1}=ig_mod_l; base_mod{4,2}='b2_c i_gapMODEL(-1)';
with_pe  = [base_mod; {pe_m,'theta_E pac_exp (replay)'}];

R1=runspec('M0  incumbent (HP i_gap) [full]',            y, base_hp,  dum, dumn, w_full);
R2=runspec('M1  MODEL-replay i_gap   [full]',            y, base_mod, dum, dumn, w_full);
R3=runspec('M1  MODEL-replay i_gap   [2020-21 DROPPED]', y, base_mod, dum, dumn, w_noC);
R4=runspec('M2  MODEL i_gap + replay pac_exp (theta free) [full]', y, with_pe, dum, dumn, w_full);
R5=runspec('M2  offset: LHS = dln_c - replay pac_exp (theta==1) [full]', y-pe_m, base_mod, dum, dumn, w_full);

out=fullfile(OUTD,'results_x3_b2c_model_igap.txt');
fid=fopen(out,'w'); pr=@(varargin) fprintf(fid,varargin{:});
pr('x3_b2c_model_igap -- b2_c re-estimated on the MODEL i_gap state (remedy-(a) candidate)\n');
pr('generated %s\n', datestr(now));
pr('replay: controlled-shock inversion, 11-observable production map, REGIME=0, full panel\n');
pr('regressor swap: f6 HP(1600) cash-rate gap -> model replayed i_gap(-1) (%%/q)\n');
pr('also: theta_E on the REPLAY pac_expectation_pac_c (the model-space expectation, pp/q)\n\n');
pr('corr(model i_gap, HP i_gap) = %+.3f;  std %.3f vs %.3f;  AR1 %.3f vs %.3f\n\n', ...
  corr(ig_m(~isnan(ig_m)&~isnan(F.i_gap)), F.i_gap(~isnan(ig_m)&~isnan(F.i_gap))), ...
  std(ig_m,'omitnan'), std(F.i_gap,'omitnan'), ar1(ig_m), ar1(F.i_gap));
for s={R1,R2,R3,R4,R5}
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
