% x10_ph_ecm_extended.m -- dwelling-spec investigation, 2026-08-18.
%
% FINDING UNDER TEST: the live house-price ECM coefficients (rho_ph 0.5114,
% alpha_ph_r -0.8253, lambda_ph 0.1840, alpha_ph_hd 0.8547) come from the T1.3 joint
% re-estimate in estimate_housing_demand_pressure.m, whose L3 block reads
% data/house_price_spliced.csv -- a file that ENDS 2021Q4. The sample therefore stops
% immediately BEFORE the 2022-24 tightening (+425bp), the single largest rate movement in
% the sample and the episode that identifies a rate->house-price loading. The sister
% estimator estimate_houseprice_usercost.m was already migrated to the extended file
% (house_price_spliced_ext.csv, to 2026Q1); the LIVE one was not. Its own closing note
% names this: "sample ending 2021Q4 pre-rate-hike are the prime suspects ... NEXT: extend
% RPPI to 2024+ (the rate-hike identifies user-cost sensitivity)".
%
% This matters because the 2026-08-18 investment family check found dwelling investment is
% the out-of-family half (IH/GDP 1.34 vs family ~3.5) and attributed the missing rate->house
% -price channel to the CLOSED beta_phuc=0 ruling. It is not closed: the live channel is
% alpha_ph_r, an estimated coefficient in dln_ph, and its sample excludes the identifying
% episode. Re-estimating it touches no closed ruling.
%
% DESIGN -- the spec is the LIVE writeback form R3b of estimate_housing_demand_pressure.m
% (alpha_ph_y excluded: it is set 0 in-model, the documented BK exception / M9 lesson):
%     dph(t) = c + rho_ph*dph(t-1) + alpha_ph_r*rrgap(t-1) - lambda_ph*ph_gap(t-1)
%              + alpha_ph_hd*hd(t-1)
%
%   A0   incumbent replicate: incumbent price file, incumbent window   [VALIDATION GATE --
%        must reproduce -0.8253 / 0.5114 / 0.1840 / 0.8547 or the port is wrong]
%   A0b  incumbent WINDOW, ph_gap built on the EXTENDED sample   [CONTROL: HP(1600) is
%        TWO-SIDED, so extending the sample revises the historical gap. A0->A0b isolates the
%        filter-revision effect; A0b->A1 isolates the genuinely new data.]
%   A1   extended sample, full window
%   A2   extended sample, 2020-21 dropped (COVID/HomeBuilder)
%   B1   extended, MORTGAGE real-rate object (i_lh - pi) instead of the POLICY rrgap --
%        the family object: MARTIN eq.(27) is on the real mortgage rate RMR, FR-BDF/ECB-BASE
%        on i_LH / the NFC rate. AUSPAC is the only one keying house prices to the POLICY
%        rate. This is the b2_c/1.-49 object-mismatch test.
%   B2   extended, BOTH objects jointly (which one does the data want?)
%
% DECISION RULE, pre-stated (coefficient policy: estimate SR dynamics; never impose a
% stylised fact against a significant estimate; the object must match first):
%   - adopt a re-sized alpha_ph_r only if it is HAC-significant on the extended sample AND
%     the A0b control shows the move is NEW DATA rather than filter revision;
%   - if B1/B2 show the data prefer the mortgage object, that is an object finding to report
%     to the principal, NOT a unilateral re-key (it changes the transmission chain).
% Evidence only -- nothing is written back to au_pac.mod by this script.

clear; clc;
root = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(root,'data','pac_blocks','matlab_io'));
addpath(fullfile(root,'data','pac_helpers'));
addpath(fullfile(root,'data'));
cd(root);
OUTD = fullfile(root,'research','blocks/households/dwelling_spec_2026-08-18');

% ================= hd_gap: verbatim from estimate_housing_demand_pressure.m =============
T0 = readtable(fullfile(root,'data','dwelling_data_quarterly.csv'),'VariableNamingRule','preserve');
yr=double(T0.('year')); qt=double(T0.('quarter'));
I=double(T0.('I_dw_cvm_sa')); Kj=double(T0.('K_dw_cvm_annual_june'));
yq_d=yr*4+qt;
years=unique(yr(qt==2 & ~isnan(Kj)));
Kann=[];Iann=[];yrs=[];
for ii=1:numel(years)
    y_=years(ii); i2=find(yr==y_&qt==2,1);
    if isempty(i2)||isnan(Kj(i2)), continue; end
    q3=I(yr==y_-1&qt==3); q4=I(yr==y_-1&qt==4); q1=I(yr==y_&qt==1); q2=I(yr==y_&qt==2);
    if isempty(q3)||isempty(q4)||isempty(q1)||isempty(q2)|| ...
       isnan(q3(1))||isnan(q4(1))||isnan(q1(1))||isnan(q2(1)), continue; end
    Kann(end+1)=Kj(i2); Iann(end+1)=q3(1)+q4(1)+q1(1)+q2(1); yrs(end+1)=y_; %#ok<AGROW>
end
sel=yrs>=1990; Ks=Kann(sel); Is=Iann(sel);
Kt=Ks(2:end); Kt1=Ks(1:end-1); It=Is(2:end);
s=(Kt1*(Kt-It)')/(Kt1*Kt1'); delta_h_q=1-s^0.25;
Kq=nan(numel(I),1); s0=find(qt==2&~isnan(Kj)&~isnan(I),1); Kq(s0)=Kj(s0);
for t_=s0+1:numel(I)
    if isnan(I(t_)), break; end
    Kq(t_)=(1-delta_h_q)*Kq(t_-1)+I(t_);
end
for ii=1:numel(years)
    y_=years(ii); j=find(yr==y_&qt==2,1);
    if ~isempty(j)&&~isnan(Kj(j))&&~isnan(Kq(j)), Kq(yr==y_)=Kq(yr==y_)*(Kj(j)/Kq(j)); end
end
[pdate,pop]=get_series('abs_3101_erp');
yq_p=year(pdate)*4+quarter(pdate); pok=~isnan(pop);
[yq_p,ord]=sort(yq_p(pok)); pop=pop(pok); pop=pop(ord);
[tf,loc]=ismember(yq_d,yq_p); lnpop=nan(size(yq_d)); lnpop(tf)=log(pop(loc(tf)));
mh=~isnan(Kq)&~isnan(lnpop)&yr>=1990; ih=find(mh);
[~,gh]=hp_filter(log(Kq(ih))-lnpop(ih),1600);
hd_pct=-100*gh; yq_h=yq_d(ih);

% ================= price / macro series ================================================
dsf=fullfile(root,'dataset.csv');
[yq_yg,ygv]=load_macro_csv(dsf,'au_ygap');  [yq_pi,piv]=load_macro_csv(dsf,'au_pi');
[yq_ir,irv]=load_macro_csv(dsf,'au_irate'); [yq_ib,ibv]=load_macro_csv(dsf,'au_irate_bar');
[yq_pb,pbv]=load_macro_csv(dsf,'pi_bar_au');
[yq_mo,mov]=load_macro_csv(fullfile(root,'data','au_mortgage_rate_q.csv'),'mortgage_rate_ann_pct');

% build(pricefile) -> aligned panel with ph_gap from that file's OWN sample
function P = build(pf, root, yq_yg,ygv,yq_pi,piv,yq_ir,irv,yq_ib,ibv,yq_pb,pbv, yq_h,hd_pct, yq_mo,mov)
    [yq_ph,phv]=load_macro_csv(fullfile(root,'data',pf),'ph_spliced');
    [keys,phn,ygap,pi,irate,ibar,pibar]=align_quarters( ...
        yq_ph,phv, yq_yg,ygv, yq_pi,piv, yq_ir,irv, yq_ib,ibv, yq_pb,pbv);
    cpi=cumprod(1+pi/100); ph_real=phn./cpi;
    [~,g3]=hp_filter(log(ph_real),1600);
    P.keys=keys(:); P.ph_gap=100*g3;
    P.rrgap=(irate-pi)-(ibar-pibar);              % POLICY real-rate gap, %/q (incumbent object)
    [tfk,lock]=ismember(P.keys,yq_h); P.hk=nan(numel(P.keys),1); P.hk(tfk)=hd_pct(lock(tfk));
    % MORTGAGE real-rate gap, same %/q class: (mortgage_ann/4 - pi) demeaned on the window
    [tfm,locm]=ismember(P.keys,yq_mo); mo=nan(numel(P.keys),1); mo(tfm)=mov(locm(tfm));
    rm=mo/4-pi; P.rmgap=rm-mean(rm,'omitnan');
    P.pi=pi;
end
Pinc=build('house_price_spliced.csv',    root, yq_yg,ygv,yq_pi,piv,yq_ir,irv,yq_ib,ibv,yq_pb,pbv, yq_h,hd_pct, yq_mo,mov);
Pext=build('house_price_spliced_ext.csv',root, yq_yg,ygv,yq_pi,piv,yq_ir,irv,yq_ib,ibv,yq_pb,pbv, yq_h,hd_pct, yq_mo,mov);

k2s=@(k) sprintf('%dQ%d', floor((k-1)/4), mod(k-1,4)+1);
END_INC = Pinc.keys(end);

% spec builder: y=dph(t), X=[c, dph(t-1), <rate object(s)>(t-1), ph_gap(t-1), hd(t-1)]
function [y,X,nm,kk] = spec(P, rateobjs, ratenames)
    dph=diff(P.ph_gap); T=numel(dph);
    y=dph(2:end); X=[ones(T-1,1), dph(1:end-1)]; nm={'(const)','rho_ph  dph(-1)'};
    for j=1:numel(rateobjs)
        r=P.(rateobjs{j}); X=[X, r(2:T)]; nm{end+1}=ratenames{j}; %#ok<AGROW>
    end
    X=[X, P.ph_gap(2:T), P.hk(2:T)];
    nm{end+1}='-lambda_ph ph_gap(-1)'; nm{end+1}='alpha_ph_hd hd(-1)';
    kk=P.keys(3:end);   % key of the dependent observation
end

RES={};   % NB: build with explicit indexing -- an anonymous "add" closure would capture
          % RES by VALUE at creation and silently keep only the last spec.

[y,X,nm,kk]=spec(Pinc,{'rrgap'},{'alpha_ph_r  rrgap(-1) POLICY'});
m=kk<=END_INC; RES{end+1}=struct('title','A0   INCUMBENT replicate  [incumbent file, window<=2021Q4]  *validation gate*','r',reg(y,X,nm,m,kk,k2s));
% A0c: the committed artefact reports N=113; this port gets N=114 on the same window, i.e. one
% extra early observation (dataset.csv's start has moved back since the artefact was written).
% Drop the first usable observation to match N=113 and see whether the residual difference vs
% the live -0.8253 is the sample edge or genuine ABS data revision.
m=kk<=END_INC; f=find(m,1); m(f)=false;
RES{end+1}=struct('title','A0c  N-matched to the committed artefact (N=113, first obs dropped)','r',reg(y,X,nm,m,kk,k2s));
[y,X,nm,kk]=spec(Pext,{'rrgap'},{'alpha_ph_r  rrgap(-1) POLICY'});
m=kk<=END_INC; RES{end+1}=struct('title','A0b  CONTROL: incumbent WINDOW, ph_gap from the EXTENDED sample  [HP revision only]','r',reg(y,X,nm,m,kk,k2s));
m=true(size(kk)); RES{end+1}=struct('title','A1   EXTENDED sample, full window','r',reg(y,X,nm,m,kk,k2s));
m=~ismember(floor((kk-1)/4),[2020 2021]); RES{end+1}=struct('title','A2   EXTENDED, 2020-21 dropped (COVID / HomeBuilder)','r',reg(y,X,nm,m,kk,k2s));
[y,X,nm,kk]=spec(Pext,{'rmgap'},{'alpha_ph_r  rmgap(-1) MORTGAGE'});
m=true(size(kk)); RES{end+1}=struct('title','B1   EXTENDED, MORTGAGE real-rate object (family: MARTIN RMR / FR-BDF i_LH)','r',reg(y,X,nm,m,kk,k2s));
[y,X,nm,kk]=spec(Pext,{'rrgap','rmgap'},{'  policy rrgap(-1)','  mortgage rmgap(-1)'});
m=true(size(kk)); RES{end+1}=struct('title','B2   EXTENDED, BOTH objects jointly','r',reg(y,X,nm,m,kk,k2s));

% ================= report ==============================================================
out=fullfile(OUTD,'results_x10_ph_ecm_extended.txt');
fid=fopen(out,'w'); pr=@(varargin) fprintf(fid,varargin{:});
pr('x10_ph_ecm_extended -- house-price ECM re-estimated on the sample that CONTAINS the\n');
pr('2022-24 tightening. Spec = the LIVE writeback form (R3b) of estimate_housing_demand_pressure.m.\n');
pr('LIVE values for reference: rho_ph 0.5114 | alpha_ph_r -0.8253 | lambda_ph 0.1840 | alpha_ph_hd 0.8547\n');
pr('incumbent price file ends %s ; extended file ends %s (dataset.csv binds the join)\n', k2s(END_INC), k2s(Pext.keys(end)));
pr('units: dph and ph_gap in pp; rrgap/rmgap in %%/q (au_irate 1.0875 = 4.35%%ann/4 -- class-checked)\n');
pr('HAC: Newey-West, 4 lags. Decision uses HAC per project doctrine.\n\n');
for i=1:numel(RES)
    s=RES{i}.r; pr('=== %s ===\n  N=%d  sample %s..%s  R2=%.4f\n', RES{i}.title, s.n, s.d0, s.d1, s.R2);
    pr('  %-34s %10s %9s %10s %9s\n','coefficient','estimate','t(OLS)','se(HAC)','t(HAC)');
    for j=1:numel(s.names)
        pr('  %-34s %10.4f %9.2f %10.4f %9.2f\n', s.names{j}, s.b(j), s.t_ols(j), s.se_hac(j), s.t_hac(j));
    end
    lam=-s.b(strcmp(s.names,'-lambda_ph ph_gap(-1)'));
    ri=find(contains(s.names,'rrgap')|contains(s.names,'rmgap'));
    for j=ri(:)'
        pr('  -> implied LR ph semi-elasticity per SUSTAINED 100bp (=0.25 %%/q): %+.2f %% [b*0.25/lambda]\n', ...
           s.b(j)*0.25/lam*1);
    end
    pr('\n');
end
fclose(fid);
fprintf('WROTE %s\n',out); type(out);

% ---------------------------------------------------------------- regression w/ HAC
function s=reg(y,X,names,mask,kk,k2s)
v=mask(:)&~any(isnan([X y]),2);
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
kv=kk(v);
s=struct('names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols,'se_hac',se_hac, ...
         't_hac',b./se_hac,'R2',1-(e'*e)/sum((yv-mean(yv)).^2),'n',n, ...
         'd0',k2s(kv(1)),'d1',k2s(kv(end)));
end
