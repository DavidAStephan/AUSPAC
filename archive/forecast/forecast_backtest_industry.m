% forecast_backtest_industry.m -- C6 (AUDIT_FINDINGS.md verdict-changer #2, 2026-07-11): industry-level
% pseudo-out-of-sample backtest. Extends forecast_backtest_mh.m's methodology (same residual-replay/
% add-factor-decay design, same RW/AR(1) benchmarks re-fit each origin, same REGIME=0 production mode,
% same 10-observable shock-inversion set -- varobs UNCHANGED) in two ways:
%
%   (1) EVALUATED-SET EXTENSION: adds mining VA growth (model var dln_Q_m) and non-mining-market VA
%       growth (first difference of the model's de-trended level dln(ln_q_nm_real)) to the scored set,
%       alongside the same 4 headline aggregates forecast_backtest_mh.m already reports (pi_au,
%       yhat_au, i_au, dln_c). Neither industry series is in the shock-inversion map -- they are pure,
%       un-fitted implications of the model's industry block given only the 10 aggregate shocks, i.e.
%       a genuine test of whether the disaggregation earns its keep.
%   (2) WINDOW EXTENSION: adds a 2003Q1-2012Q4 window (mining boom + GFC) alongside the existing
%       2015Q1-2023Q4 window (unchanged; forecast_backtest_mh.m/results_forecast_eval_mh.txt are not
%       touched by this script -- this is a new, additive file).
%
% Also runs the 2003-2012 window a SECOND time with the C4 mining-capex domestic-content spillover
% (phi_mcapex_dom) switched OFF, via an in-memory Jacobian override: M_.params is copied and zeroed
% for that one parameter, then dynamic_g1 is re-evaluated at the SAME steady state (phi_mcapex_dom
% does not enter the analytic SS block -- au_pac.mod:3171 comment: "phi_mcapex_dom=0 reproduces the
% pre-C4 equation bit-identically"). No au_pac.mod edit is made or needed; the working tree is
% untouched by this comparison.
%
% INDUSTRY ACTUAL DATA: data/market_sector_gva_splits.csv (columns q_mining, q_nonmining_market;
% ABS 5206 industry GVA, Seasonally Adjusted, $M chain-volume levels, quarterly 1974Q3-2025Q4 --
% DATA_DICTIONARY.md row 97; built by data/build_market_sector_capital.m, the SAME source
% prepare_supply_data_sector.m uses for the model's own mining/non-mining-market supply-side split).
% Log-differenced to quarterly growth (%), then demeaned by ITS OWN full-sample mean over the
% estimation window (1993Q2-2024Q4, t=1..Tn) -- this exactly mirrors how the 10 aggregate observables
% in estimation_data.mat were prepared (empirical-mean demeaning, NOT a structural-parameter detrend;
% verified empirically: the model's own steady-state value for a "fraction-class" growth variable like
% dln_c is never referenced anywhere in the T/R shock-inversion recursion, only the empirically
% demeaned data is). See research/blocks/industry/INDUSTRY_BACKTEST_C6_NOTE.md for the caveat this convention implies
% for the mining-boom decade (a persistent trend shift gets partly absorbed into "the mean").
%
% DATE ALIGNMENT: estimation_data.mat's date grid uses quarter-START-month labels (Jan/Apr/Jul/Oct;
% verified t=1 <-> 1993-04-01, t=127 <-> 2024-10-01, matching estimation_meta.mat's sample_start/
% sample_end under regular quarterly spacing). market_sector_gva_splits.csv uses ABS's quarter-END-
% month labels (Mar/Jun/Sep/Dec). The two are reconciled with a +2-month shift (same quarter, i.e.
% 1993-04-01 [estimation Q2 start] <-> 1993-06-01 [ABS Q2 end label]); verified against a known pair
% (2003-01-01 estimation-label <-> 2003-03-01 CSV-label, both = Jan-Mar 2003).
%
% Wiring note (C5 pattern, reviewer flag for C6): assert_ss_resid is called non-fatally and folded
% into the printed gate below (this driver evaluates a counterfactual off-pin parameter set too, so a
% fatal assert on the baseline compile would be the wrong failure mode for the phi=0 comparison).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
ss_maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'C6 industry backtest', 'assert', false);

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

map={'yhat_au','eps_q',1;'pi_au','eps_pi',0;'i_au','eps_i',0;'yhat_us','eps_q_us',1;'pi_us','eps_pi_us',0; ...
     'pi_w','eps_w',0;'dln_c','eps_c',1;'dln_ib','eps_ib_nm',1;'i_10y','eps_10y',0;'dy_bar_gap','eps_dy_bar',1};
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2));

% --- baseline (spillover ON, pinned) and counterfactual (spillover OFF) Jacobians, same ss ---
[T0,R0]=build_TR(M_,ss);
idx_phi = find(strcmp(M_.param_names,'phi_mcapex_dom'));
assert(~isempty(idx_phi), 'C6: phi_mcapex_dom parameter not found -- has it been renamed since C4?');
fprintf('phi_mcapex_dom (pinned, spillover ON) = %.6f\n', M_.params(idx_phi));
Moff = M_; Moff.params(idx_phi) = 0;
[T1,R1]=build_TR(Moff,ss);
B0=R0(oi,ci); B1=R1(oi,ci);

% --- aggregate observable data (unchanged from forecast_backtest_mh.m) ---
D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
ME=load('estimation_meta.mat'); d0=ME.meta.sample_start;
qidx=@(y,q) (y-year(d0))*4 + (q-quarter(d0)) + 1;
qlab=@(t) sprintf('%dQ%d', year(d0+calquarters(t-1)), quarter(d0+calquarters(t-1)));

% --- industry actual data: ABS 5206 mining / non-mining-market VA (see header note for date shift) ---
Gcsv = readtable(fullfile(HERE,'..','data','market_sector_gva_splits.csv'), 'TextType','string');
gdates = datetime(Gcsv.date); qm_lvl = Gcsv.q_mining; qnm_lvl = Gcsv.q_nonmining_market;
csvdate = @(t) d0 + calquarters(t-1) + calmonths(2);
getlvl  = @(col,t) col(gdates==csvdate(t));
Gm_pct=nan(1,Tn); Gqnm_pct=nan(1,Tn);
for t=1:Tn
    lm1=getlvl(qm_lvl,t-1); lm0=getlvl(qm_lvl,t);
    if numel(lm1)~=1 || numel(lm0)~=1, error('C6: missing mining VA level for t=%d (%s)', t, qlab(t)); end
    Gm_pct(t)=100*(log(lm0)-log(lm1));
    ln1=getlvl(qnm_lvl,t-1); ln0=getlvl(qnm_lvl,t);
    if numel(ln1)~=1 || numel(ln0)~=1, error('C6: missing non-mining-market VA level for t=%d (%s)', t, qlab(t)); end
    Gqnm_pct(t)=100*(log(ln0)-log(ln1));
end
fprintf('mining VA growth: mean %.3f%%, std %.3f%% (q/q, %s-%s, pre-demean)\n', mean(Gm_pct), std(Gm_pct), qlab(1), qlab(Tn));
fprintf('non-mining-mkt VA growth: mean %.3f%%, std %.3f%% (q/q, %s-%s, pre-demean)\n', mean(Gqnm_pct), std(Gqnm_pct), qlab(1), qlab(Tn));
Gm_dev   = (Gm_pct   - mean(Gm_pct))  /100;   % fraction, own-sample-mean demeaned (matches D2 convention)
Gqnm_dev = (Gqnm_pct - mean(Gqnm_pct))/100;

% --- evaluated-variable table: 4 aggregates (agg, matched via map) + 2 industry (direct / diff) ---
evnames={'pi_au','yhat_au','i_au','dln_c','dln_Q_m','dln_qnm_mkt'};
evkind ={'agg','agg','agg','agg','direct','diff'};
evrow  =[row('pi_au') row('yhat_au') row('i_au') row('dln_c') row('dln_Q_m') row('ln_q_nm_real')];
evdsc  =[1 100 4 100 100 100];
evunit ={'% q/q','pp','ann. pp','% q/q','% q/q','% q/q'};
nv=numel(evnames);
kv_agg=cellfun(@(v)find(strcmp(map(:,1),v),1),evnames(1:4));
ACT=zeros(nv,Tn); ACT(1:4,:)=D2(kv_agg,:); ACT(5,:)=Gm_dev; ACT(6,:)=Gqnm_dev;

CFGF=forecast_cfg(); rho_af=CFGF.rho_af; Hset=CFGF.Hset_oos; Hmax=max(Hset);   % single-sourced (D fix)

% --- full historical replays (single pass each), baseline and phi=0 counterfactual ---
[YP0,UV0]=replay(T0,R0,B0,oi,ci,D2,n,ne,Tn);
[YP1,UV1]=replay(T1,R1,B1,oi,ci,D2,n,ne,Tn);

% --- three scored runs ---
t0_2015 = qidx(2015,1):qidx(2023,4);
t0_2003 = qidx(2003,1):qidx(2012,4);
assert(t0_2015(end)+1<=Tn, 'C6: 2015-2023 window has no room for even h=1');
assert(t0_2003(end)+1<=Tn, 'C6: 2003-2012 window has no room for even h=1');
% NOTE: mirrors forecast_backtest_mh.m's convention -- longer horizons (h=8) near the end of the
% 2015-2023 window naturally have fewer realised observations (score_window breaks per-origin when
% o+h exceeds the sample); N columns in the report reflect this directly, nothing is silently padded.

[RM_A,RR_A,RA_A,CNT_A]=score_window(T0,R0,YP0,UV0,ACT,evrow,evkind,t0_2015,Hset,rho_af);
[RM_B,RR_B,RA_B,CNT_B]=score_window(T0,R0,YP0,UV0,ACT,evrow,evkind,t0_2003,Hset,rho_af);
[RM_C,RR_C,RA_C,CNT_C]=score_window(T1,R1,YP1,UV1,ACT,evrow,evkind,t0_2003,Hset,rho_af);

% ===================== REPORT =====================
fid=fopen('forecast/backtest_industry_report.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('========== AU-PAC INDUSTRY-LEVEL PSEUDO-OUT-OF-SAMPLE BACKTEST (C6) ==========');
p('Audit verdict-changer #2 (AUDIT_FINDINGS.md): mining VA (dln_Q_m) + non-mining-market VA');
p('(d/dt ln_q_nm_real) added to the evaluated set; window extended to 2003Q1-2012Q4 (mining boom+GFC),');
p('2015Q1-2023Q4 kept for comparability. Same residual-replay/add-factor-decay design, same RW/AR(1)');
p('benchmarks (AR(1) re-fit at each origin), same REGIME=0 production mode as forecast_backtest_mh.m.');
p('varobs (10-observable shock-inversion set) UNCHANGED -- industry series are pure model implications.');
p('SS residual check: max|resid|=%.3e (tol 1e-6) -- %s.', ss_maxres, tern(ss_maxres<1e-6,'PASS','FAIL'));
p('');

report_block(fid, p, '(A) 2015Q1-2023Q4, spillover ON (pinned phi_mcapex_dom, baseline)', ...
    evnames, evunit, evdsc, Hset, RM_A, RR_A, RA_A, CNT_A);
report_block(fid, p, '(B) 2003Q1-2012Q4 (mining boom + GFC), spillover ON (pinned phi_mcapex_dom)', ...
    evnames, evunit, evdsc, Hset, RM_B, RR_B, RA_B, CNT_B);
report_block(fid, p, '(C) 2003Q1-2012Q4 (mining boom + GFC), spillover OFF (phi_mcapex_dom=0, C4 off-switch)', ...
    evnames, evunit, evdsc, Hset, RM_C, RR_C, RA_C, CNT_C);

p('===== SPILLOVER ON vs OFF, 2003-2012 window: m/RW ratio deltas (ON minus OFF; negative = ON helps) =====');
p('%-12s | %6s %6s %6s %6s', 'variable','h=1','h=2','h=4','h=8');
for j=1:nv
    d=zeros(1,4);
    for hh=1:4, h=Hset(hh); d(hh)=(RM_B(j,h)/max(RR_B(j,h),1e-12)) - (RM_C(j,h)/max(RR_C(j,h),1e-12)); end
    p('%-12s | %6.3f %6.3f %6.3f %6.3f', evnames{j}, d(1),d(2),d(3),d(4));
end
p('');
p('SUMMARY headline (4 aggregates + 2 industry vars, h=1,2,4,8):');
for lbl={'(A) 2015-2023 ON',RM_A,RR_A,RA_A,CNT_A; '(B) 2003-2012 ON',RM_B,RR_B,RA_B,CNT_B; '(C) 2003-2012 OFF',RM_C,RR_C,RA_C,CNT_C}'
    nm=lbl{1}; RMx=lbl{2}; RRx=lbl{3}; RAx=lbl{4};
    nb=0; nbA=0; nt=0;
    for j=1:nv, for h=Hset, nt=nt+1; nb=nb+(RMx(j,h)<RRx(j,h)); nbA=nbA+(RMx(j,h)<RAx(j,h)); end; end
    p('  %-20s model beats RW in %2d/%2d cells, AR(1) in %2d/%2d cells.', nm, nb, nt, nbA, nt);
end
p('================================================================================');
fclose(fid);

% ===================== local functions (must follow all script code) =====================
function [T,R]=build_TR(Mstruct,ss)
n=Mstruct.endo_nbr; ne=Mstruct.exo_nbr;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), Mstruct.params, ss, ...
        Mstruct.dynamic_g1_sparse_rowval, Mstruct.dynamic_g1_sparse_colval, Mstruct.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
end

function [YP,UV]=replay(T,R,B,oi,ci,D2,n,ne,Tn)
YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u;
    yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
end
end

function [RM,RR,RA,CNT]=score_window(T,R,YP,UV,ACT,evrow,evkind,t0set,Hset,rho_af)
nv=numel(evrow); Hmax=max(Hset);
SEm=zeros(nv,Hmax); SEr=zeros(nv,Hmax); SEa=zeros(nv,Hmax); CNT=zeros(nv,Hmax);
for o=t0set
    aAR=zeros(nv,1); bAR=zeros(nv,1);
    for j=1:nv
        y=ACT(j,1:o).'; X=[ones(o-1,1) y(1:end-1)]; bb=X\y(2:end); aAR(j)=bb(1); bAR(j)=bb(2);
    end
    yf=YP(:,o); uvT=UV(:,o); far=ACT(:,o);
    prevlevel=zeros(nv,1);
    for j=1:nv, if strcmp(evkind{j},'diff'), prevlevel(j)=yf(evrow(j)); end; end
    for h=1:Hmax
        if o+h>numel(ACT(1,:)), break; end
        yf=T*yf + R*(rho_af^h)*uvT;
        far=aAR + bAR.*far;
        for j=1:nv
            switch evkind{j}
                case 'diff'
                    fm=yf(evrow(j))-prevlevel(j); prevlevel(j)=yf(evrow(j));
                otherwise
                    fm=yf(evrow(j));
            end
            act=ACT(j,o+h); fr=ACT(j,o); fa=far(j);
            SEm(j,h)=SEm(j,h)+(fm-act)^2; SEr(j,h)=SEr(j,h)+(fr-act)^2; SEa(j,h)=SEa(j,h)+(fa-act)^2;
            CNT(j,h)=CNT(j,h)+1;
        end
    end
end
RM=sqrt(SEm./max(CNT,1)); RR=sqrt(SEr./max(CNT,1)); RA=sqrt(SEa./max(CNT,1));
end

function report_block(fid, p, title, evnames, evunit, evdsc, Hset, RM, RR, RA, CNT)
p('===== %s =====', title);
p('variable     | h | N  | RMSE model | m/RW  | m/AR1 | unit');
p('-------------|---|----|------------|-------|-------|----------');
for j=1:numel(evnames)
    for h=Hset
        p('%-12s | %d | %2d | %7.4f    | %5.2f | %5.2f | %s', evnames{j}, h, CNT(j,h), ...
          RM(j,h)*evdsc(j), RM(j,h)/max(RR(j,h),1e-12), RM(j,h)/max(RA(j,h),1e-12), evunit{j});
    end
    p('-------------|---|----|------------|-------|-------|----------');
end
p('');
end

function s=tern(c,a,b)
if c, s=a; else, s=b; end
end
