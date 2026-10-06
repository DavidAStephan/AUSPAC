% x11_ih_sr_legs.m -- dwelling-spec investigation, 2026-08-18.
% The three remaining "actionable now" items from the 2026-08-18 investment family check
% section 5(a), all inside the IH PAC equation, all estimated on MODEL-CONSISTENT replayed
% states (the x3/x6/x9 machinery -- never a two-sided-filter proxy for a model object):
%
%   (1) a short-run DELTA-4 MORTGAGE-RATE leg in the IH PAC equation. This is the AU-cohort
%       object three of four comparators carry and AUSPAC does not: MARTIN alpha1 -2.65 on
%       (1/4)*D4(NMR)/100 (eq.26), PEER-B's D4(rcash-ri10) slope leg, PEER-A a4dw mortgage-
%       servicing affordability change. The PARENTS (FR-BDF, ECB-BASE) do NOT carry one.
%       DISTINCTNESS CONFIRMED MECHANICALLY before estimating: the XM-H1-retired a_ih_i is a
%       LEVEL leg multiplying i_gap(-1)/100 inside the TARGET ih_hat (au_pac.mod:2118); the
%       candidate here is a DIFFERENCE leg in the PAC growth equation (au_pac.mod:2112),
%       which carries no rate term of any kind. Different equation, different object.
%
%   (2) re-estimate b3_ih (live 0.2179; FR-BDF beta2 0.34->0.50, ECB theta1 1.05, MARTIN 0).
%
%   (3) the SS1.-51 object-artifact sweep for the dwelling block: rho_ih_aux (0.699) and
%       b0_ih (0.5397). rho_yh_aux turned out to be an artifact of a mis-built regressor --
%       raw drift gave 0.93, an HP(1600) proxy gave 0.47, and the correct de-drifted object
%       gave 0.78. Run the same raw / HP(1e5) / HP(1600) triple on dwelling investment and
%       report which object each candidate persistence corresponds to.
%
% DECISION RULE, pre-stated: adopt a new leg only if HAC-significant on the model-consistent
% object with the sign the family predicts (negative on D4 rate). Otherwise report closed
% negative. Evidence only -- nothing written back to au_pac.mod.

clear; clc;
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
addpath(fullfile(HERE,'forecast'));
OUTD='/Users/davidstephan/Documents/AUSPAC/research/blocks/households/dwelling_spec_2026-08-18';
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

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
assert(Tn==132,'estimation panel length changed (%d)',Tn);

keep={'ih_hat','ln_ih_level','pac_expectation_pac_ih','yhat_au','dln_ph','uc_h_gap','i_lh','dln_pop_bar','pi_c'};
KP=nan(numel(keep),Tn); yprev=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yprev); uvec=zeros(ne,1); uvec(ci)=u;
    yprev=T*yprev+R*uvec;
    for k2=1:numel(keep), KP(k2,t)=yprev(row(keep{k2})); end
end
rep_dates=(datetime(1993,4,1)+calquarters(0:Tn-1))';
rk=@(nm) KP(strcmp(keep,nm),:)';

% ---------------- data panel: ABS dwelling investment ----------------------------------
cd('/Users/davidstephan/Documents/AUSPAC');
DW=readtable('data/dwelling_data_quarterly.csv');
dw_dates=datetime(DW.year,3*DW.quarter-2,1);
key=@(d) year(d)*4+quarter(d); kt=key(rep_dates);
al=@(kk,vv) local_align(kk,vv,kt);
IH=al(key(dw_dates), DW.I_dw_cvm_sa);
M2=readtable('data/au_mortgage_rate_q.csv');
mq=cellfun(@(s) sscanf(s,'%dQ%d')', M2.date,'UniformOutput',false); mq=vertcat(mq{:});
MR=al(mq(:,1)*4+mq(:,2), M2.mortgage_rate_ann_pct);      % NOMINAL mortgage rate, annual %

lnih=log(IH); dlnih=100*[NaN;diff(lnih)];                % pp/q  (LHS, matches x6)

% DATA-built REAL house-price growth, for the c_eg control. The replayed dln_ph is driven only
% by the 11 observables in the map -- eps_ph is NOT among them -- so the replayed path carries
% only the fraction of house-price growth those observables explain and is a badly attenuated
% object for c_eg. c_eg is the LARGEST negative leg of the model's dwelling monetary response
% (-0.68 @Q8, ph_ih_monetary_probe), so it must not be judged on the attenuated object alone.
PHt=readtable('data/house_price_spliced_ext.csv');
PHv=al(year(PHt.date)*4+quarter(PHt.date), PHt.ph_spliced);
DSt=readtable('dataset.csv');
PIv=al(year(DSt.date)*4+quarter(DSt.date), DSt.au_pi);
cpi_i=cumprod(1+fillmissing(PIv,'constant',0)/100);
dph_dat=100*[NaN;diff(log(PHv./cpi_i))];                 % pp/q real house-price growth

% ---------------- the candidate D4 rate objects ----------------------------------------
% MARTIN eq.(26) object: (1/4)*D4(NMR)/100. Built BOTH ways:
%   (a) MODEL-CONSISTENT: D4 of the replayed i_lh state (the object the model would multiply)
%   (b) DATA: D4 of the observed nominal mortgage rate (robustness)
ilh=rk('i_lh');                                          % replayed state, %/q deviation class
d4_mod=[nan(4,1); ilh(5:end)-ilh(1:end-4)];              % %/q change over 4q
d4_dat=[nan(4,1); (MR(5:end)-MR(1:end-4))/4];            % ann% -> %/q, same class as i_lh

% ---------------- replayed model objects on the same grid -------------------------------
ecr=rk('ih_hat')-rk('ln_ih_level'); per=100*rk('pac_expectation_pac_ih');
yh=rk('yhat_au'); dph=rk('dln_ph'); ucr=rk('uc_h_gap'); dpop=rk('dln_pop_bar');

L=@(x)[NaN;x(1:end-1)];
yr=year(rep_dates); one=ones(Tn,1);
dum=[double(yr==2020&quarter(rep_dates)==1),double(yr==2020&quarter(rep_dates)==2), ...
     double(yr==2020&quarter(rep_dates)==3),double(yr==2020&quarter(rep_dates)==4),double(yr==2021)];
dumn={'d20q1','d20q2','d20q3','d20q4','d2021'};
w_full=true(Tn,1); w_noC=~(yr==2020|yr==2021); w_post08=rep_dates>=datetime(2008,1,1);

% live-form base block (x6 spec B, the model-consistent SR equation)
% NB kappa_ih_pop is DELIBERATELY absent: dln_pop_bar is exogenous and is not spanned by the
% 11-observable replay map, so its replayed path is identically 0 to machine precision. It is
% not estimable here and is imposed at 1.0 in-model anyway (unit desired-stock pass-through).
% Leaving it in produced a ~1e-16 regressor with a ~1e15 coefficient that absorbed real variance.
assert(max(abs(dpop)) < 1e-10, 'dln_pop_bar replay is non-trivial (%g) -- revisit', max(abs(dpop)));
base={one,'(c)'; L(ecr)*100,'b0_ih EC(-1) (pp)'; L(dlnih),'b1_ih dln_ih(-1)'; per,'pac_exp (replay)'; ...
      (yh-L(yh))*100,'b3_ih D(yhat) (pp)'; L(dph)*100,'c_eg dln_ph(-1) (pp)'};
ar=@(C,x,nm) [C; {x,nm}];

RES={};
RES{end+1}=struct('t','S0  LIVE FORM replicate (no rate leg)                       [full]', ...
                  'r',reg(dlnih, base, dum,dumn,w_full));
RES{end+1}=struct('t','S1  + D4 MORTGAGE leg, MODEL-CONSISTENT replayed i_lh       [full]', ...
                  'r',reg(dlnih, ar(base,L(d4_mod)*100,'a_ih_d4r D4(i_lh)(-1) (pp)'), dum,dumn,w_full));
RES{end+1}=struct('t','S1b + D4 MORTGAGE leg, model-consistent   [2020-21 dropped]', ...
                  'r',reg(dlnih, ar(base,L(d4_mod)*100,'a_ih_d4r D4(i_lh)(-1) (pp)'), dum,dumn,w_noC));
RES{end+1}=struct('t','S1c + D4 MORTGAGE leg, model-consistent   [2008+ variable-rate era]', ...
                  'r',reg(dlnih, ar(base,L(d4_mod)*100,'a_ih_d4r D4(i_lh)(-1) (pp)'), dum,dumn,w_post08));
RES{end+1}=struct('t','S2  + D4 MORTGAGE leg, DATA-built nominal mortgage rate     [full]', ...
                  'r',reg(dlnih, ar(base,L(d4_dat)*100,'a_ih_d4r D4(MR)/4(-1) (pp)'), dum,dumn,w_full));
RES{end+1}=struct('t','S3  + D4 leg AND direct uc leg (does the D4 add over the target?) [full]', ...
                  'r',reg(dlnih, ar(ar(base,L(d4_mod)*100,'a_ih_d4r D4(i_lh)(-1)'),L(ucr)*100,'c_uc uc_replay(-1)'), dum,dumn,w_full));
% c_eg CONTROL: replace the attenuated replayed dln_ph with the DATA-built real house-price
% growth (both rate objects data-built too, so the whole spec is on observed series).
base_d={one,'(c)'; L(ecr)*100,'b0_ih EC(-1) (pp)'; L(dlnih),'b1_ih dln_ih(-1)'; per,'pac_exp (replay)'; ...
        (yh-L(yh))*100,'b3_ih D(yhat) (pp)'; L(dph_dat),'c_eg dln_ph_DATA(-1) (pp)'};
RES{end+1}=struct('t','S4  c_eg CONTROL: DATA-built real dln_ph (not the attenuated replay)  [full]', ...
                  'r',reg(dlnih, base_d, dum,dumn,w_full));
RES{end+1}=struct('t','S5  c_eg CONTROL + D4 data leg                                   [full]', ...
                  'r',reg(dlnih, ar(base_d,L(d4_dat)*100,'a_ih_d4r D4(MR)/4(-1) (pp)'), dum,dumn,w_full));
RES{end+1}=struct('t','S5b c_eg CONTROL + D4 data leg                        [2020-21 dropped]', ...
                  'r',reg(dlnih, ar(base_d,L(d4_dat)*100,'a_ih_d4r D4(MR)/4(-1) (pp)'), dum,dumn,w_noC));

% ---------------- (3) object-artifact sweep: rho_ih_aux / b0_ih -------------------------
lnih_v=lnih; g=isfinite(lnih_v);
tr5=hp_tr(lnih_v,1e5); tr16=hp_tr(lnih_v,1600);
cyc5=lnih_v-tr5; cyc16=lnih_v-tr16;
ar1=@(x) local_ar1(x);
% the model object: ih_hat is the TARGET, whose replayed path we have
ihh=rk('ih_hat');

out=fullfile(OUTD,'results_x11_ih_sr_legs.txt');
fid=fopen(out,'w'); pr=@(varargin) fprintf(fid,varargin{:});
pr('x11_ih_sr_legs -- IH PAC-equation short-run legs on model-consistent replayed states\n');
pr('LHS: 100*dln(ABS dwelling investment CVM). Replay: 11-observable production map, REGIME=0.\n');
pr('LIVE: b0_ih 0.5397 | b1_ih 0.291 | b3_ih 0.2179 | c_eg 0.5481 | kappa_ih_pop 1.0 | (no rate leg)\n');
pr('D4 objects are in %%/q class (i_lh deviation; data MR/4), scaled x100 -> coefficients per pp.\n');
pr('HAC: Newey-West, 4 lags. Decision uses HAC.\n\n');
pr('DISTINCTNESS CHECK (pre-estimation, mechanical): au_pac.mod:2112 (the PAC growth equation)\n');
pr('  contains NO rate term; the retired a_ih_i/a_ih_pi are LEVEL legs at au_pac.mod:2118 inside\n');
pr('  the TARGET ih_hat. The candidate is therefore a genuinely distinct object. CONFIRMED.\n\n');
for i=1:numel(RES)
    s=RES{i}.r;
    pr('=== %s ===\n  N=%d  R2=%.4f\n', RES{i}.t, s.n, s.R2);
    pr('  %-36s %10s %9s %10s %9s\n','coefficient','estimate','t(OLS)','se(HAC)','t(HAC)');
    for j=1:numel(s.names)
        pr('  %-36s %10.4f %9.2f %10.4f %9.2f\n', s.names{j}, s.b(j), s.t_ols(j), s.se_hac(j), s.t_hac(j));
    end
    pr('\n');
end
pr('=== (3) OBJECT-ARTIFACT SWEEP (the SS1.-51 test) for the dwelling block ===\n');
pr('  Which object does a candidate persistence correspond to? AR(1) of:\n');
pr('    %-44s %8.4f\n','raw ln(IH)                       [drift]', ar1(lnih_v));
pr('    %-44s %8.4f\n','ln(IH) - HP(1e5) trend           [cycle]', ar1(cyc5));
pr('    %-44s %8.4f\n','ln(IH) - HP(1600) trend          [HP proxy]', ar1(cyc16));
pr('    %-44s %8.4f\n','dln(IH)                          [growth]', ar1(dlnih));
pr('    %-44s %8.4f\n','REPLAYED ih_hat (the model object)', ar1(ihh));
pr('  LIVE rho_ih_aux = %.4f.  (SS1.-51: rho_yh_aux 0.93 was the RAW-drift AR, 0.47 the HP(1600)\n', prm('rho_ih_aux'));
pr('  proxy, and 0.78 the correct de-drifted object. Read the table the same way.)\n');
pr('  LIVE b0_ih = %.4f -- free-speed estimate is the "b0_ih EC(-1)" row in S0 above.\n', prm('b0_ih'));
fclose(fid);
fprintf('WROTE %s\n',out); type(out);

% ------------------------------------------------------------------ helpers
function vq=local_align(ks,vs,kt)
vq=nan(numel(kt),1);
for i=1:numel(kt), j=find(ks==kt(i),1); if ~isempty(j), vq(i)=vs(j); end, end
end
function r=local_ar1(x)
x=x(:); xl=[NaN;x(1:end-1)]; v=isfinite(x)&isfinite(xl); r=corr(x(v),xl(v));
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
function s=reg(y,cols,dum,dumn,mask)
X=[]; names={};
for i=1:size(cols,1), X=[X,cols{i,1}]; names{end+1}=cols{i,2}; end %#ok<AGROW>
X=[X,dum]; names=[names,dumn];
y=y(:); v=mask(:)&~any(isnan([X y]),2);
kp=true(1,size(X,2));   % drop degenerate columns by TOLERANCE, not exact equality: an
                        % unspanned replay state is ~1e-16, not 0, and survives an ==0 test
for j=1:size(X,2)
    cj=X(v,j);
    if all(cj==0) || (std(cj)<1e-10 && ~all(cj==cj(1))) || max(abs(cj))<1e-10, kp(j)=false; end
end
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
s=struct('names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols,'se_hac',se_hac, ...
         't_hac',b./se_hac,'R2',1-(e'*e)/sum((yv-mean(yv)).^2),'n',nn);
end
