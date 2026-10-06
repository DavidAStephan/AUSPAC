% repin_irf.m -- SINGLE-SOURCE regeneration of archive/CURRENT_IRF_PINS.txt.
%
% 2026-07-25 (NEXT_STEPS 1.5 + 1.2): this script now writes the COMPLETE pins file.
% Previously it emitted only the REGIME=0 real block plus the two forward-regime monetary
% troughs, and the nominal (derive_nominal_pins.m) and supply (derive_supply_pins.m)
% sections had to be hand-re-appended after every run -- which silently dropped them twice.
% Both are now inlined, verbatim in convention and print format, so one run reproduces the
% file end-to-end. derive_nominal_pins.m / derive_supply_pins.m are RETAINED as standalone
% probes (they print the same numbers) but are no longer required for a re-pin.
%
% 2026-07-26 (M6 root-cause fix): per-regime commodity pins. This file previously emitted
% eps_pcom lines for REGIME=0 ONLY, so the commodity->FX response of REGIME=1/2 -- the regimes
% CLAUDE.md designates for IRF/scenario work -- was entirely unpinned. That is how M6 (a
% wrong-SIGNED impact elasticity in those regimes) survived ~7 weeks in the production model
% while every committed gate passed. Added: s_gap Q1/Q2/Q4+peak and yhat_au/ln_Q Q1+peak in the
% forward-regime loop, the same impact lines in the REGIME=0 block for cross-regime comparability,
% and a sign guard (see sgn_guard at the foot of this file for the counter-intuitive convention).
% Pinning IMPACT quarters is the point, not just peaks: M6's defect was confined to Q1-Q2 and the
% Q13 peak was sign-correct, so a peak-only pin misses it even with per-regime coverage.
% Falsification test for the guard: archive/m6_guard_falsify.m (fires on au_pac_m6diag.mod).
%   REMOVED in the 2026-07-27 repo cleanup, along with au_pac_m6diag.mod. The guard itself is
%   unchanged and still live below (sgn_guard); only its one-off falsifier was pruned. To re-run
%   it: git checkout <pre-cleanup-rev> -- archive/m6_guard_falsify.m archive/au_pac_m6diag.mod
%
% Also added the 2026-07-25 vintage (NEXT_STEPS 1.2):
%   * u-gap peaks per regime (u_gap x100 and the report-only convex u_meas_rep), so the
%     Sec 11.1 regime claims stop citing the 2026-07-09 vintage;
%   * the five remaining conditional shocks the paper still cited from "paper section 17"
%     (govt, cost-push, term-premium, TFP, plus the commodity/foreign-demand extras
%     dln_ib and s_gap), at the scalings documented in extract_irf_numbers.m (that script was
%     removed in the 2026-07-27 cleanup; the scalings it recorded are restated in full in the
%     CONVENTIONS block immediately below, which is now the single source).
%
% 2026-08-18 (P9/A8, register 1.-58): three coverage extensions from the ECB/FR-BDF comparison.
%   (a) LEVEL rows (ln_C, ln_IB, cumulated ln_X/ln_M) beside the dln_* rows in the conditional-
%       shock section -- every ECB reference figure plots LEVELS, and comparing dln_* to them is
%       the category error documented in research/comparators/ecb_shock_comparison_2026-08-18/ §0.
%   (b) eps_wdr as the world-demand pin (permanent +1% LEVEL, the ECB-BASE Fig D.8 comparable).
%       eps_q_us stays, labelled as what it is: a transitory US output GAP, not a Fig D.8 peer.
%   (c) the conditional shocks are emitted for REGIME=1/2 as well, so the regime question can be
%       asked of the pins (previously eps_i/eps_pcom only).
%
% CONVENTIONS (unchanged; two-class units doctrine)
%   monetary eps_i and term-premium eps_tp: 100bp annualised = 0.25 per quarter;
%   eps_pcom = 10 (per cent); eps_q_us = 0.01 (=1pp); eps_g = 1.0 (=1pp);
%   eps_pQ_nm = 1.0 (=1pp); eps_lambdaN_LR = 0.01 ABSOLUTE one-off (fraction class -> the
%   permanent +1%% TFP level step; declared stderr is 0.001, so this is 10 s.d., NOT "1 s.d." as
%   this label previously (and wrongly) read -- corrected 2026-07-27, S1 landing; see the fire
%   site at line ~183 ("a one-off 0.01 IS the permanent +1%% level step") and CURRENT_IRF_PINS.txt's
%   header line, which repeats this label and needs the same fix at the next re-pin.
%   FRACTION-class variables are printed x100 (per cent); PERCENT-class variables
%   (pi_*, piQ, i_10y, u_meas_rep) are printed as-is.
%   REGIME=0 is exact from the backward state-space (T,R); HYBRID/MCE use stoch_simul
%   oo_.irfs (proper forward solution).
% Rationale, pin history and superseded notes for this script: research/AU_PAC_MODEL_RATIONALE.md
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/archive');

VINTAGE = getenv('AUSPAC_PIN_VINTAGE');
if isempty(VINTAGE), VINTAGE = datestr(now,'yyyy-mm-dd'); end   %#ok<TNOW1,DATST>

fid=fopen('pins/CURRENT_IRF_PINS.txt','w');
pp=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
pp('CURRENT IRF PINS (%s) -- regenerated end-to-end by archive/repin_irf.m (single source:', VINTAGE);
pp('real + nominal + supply + conditional-shock + per-regime sections all emitted by one run;');
pp('the nominal/supply hand-re-append step is retired). Prior vintages in git history.');
pp('convention: 100bp eps_i / eps_tp = 0.25/q ; eps_pcom=10%% ; eps_q_us=1pp (=0.01) ;');
pp('eps_g=1pp ; eps_pQ_nm=1pp ; eps_wdr=0.01 one-off (ln_wdr is I(1) => PERMANENT +1%% world-demand LEVEL,');
pp('the ECB-BASE Fig D.8 comparable; eps_q_us is a TRANSITORY US output GAP, AR 0.8057 -- not comparable to D.8) ;');
pp('eps_lambdaN_LR=0.01 ABSOLUTE one-off (=10 s.d. of the declared 0.001) ; horizons in quarters.');
pp('fraction-class printed x100 (%%); percent-class (pi_*, piQ, i_10y, u_meas_rep) printed as-is.');

% ---- REGIME=0 production VAR: exact backward state-space ----
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'repin_irf(R0)');   % C5: fatal -- don't re-pin the paper's [GT?] numbers off a broken SS
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
sig=@(s) sqrt(M_.Sigma_e(col(s),col(s)));
H=200;
% unit-shock IRF path (shock size 1.0 at t=1), any var v to shock s
function y=irfpath(T,R,rv,cs,H)
    y=zeros(H,1); x=R(:,cs); y(1)=x(rv);
    for h=2:H, x=T*x; y(h)=x(rv); end
end
path=@(v,s,tgt) tgt*irfpath(T,R,row(v),col(s),H);   % scaled to target shock size
pk =@(y) deal(y(find(abs(y)==max(abs(y)),1)), find(abs(y)==max(abs(y)),1));   % peak(abs), quarter
% window trough (signed extreme) over q in [a,b]
wtr=@(y,a,b) deal(min(y(a:b)), a-1+find(y(a:b)==min(y(a:b)),1));

pp('\n== REGIME=0 (production VAR) ==');
% -- 100bp monetary eps_i --
ti=0.25;
[yv,yq]=pk(path('yhat_au','eps_i',ti));   pp('100bp eps_i: yhat_au peak %+.3f%% @Q%d', 100*yv, yq);
[lv,lq]=pk(path('ln_Q','eps_i',ti));       pp('100bp eps_i: ln_Q  peak %+.3f%% @Q%d', 100*lv, lq);
i10=path('i_10y','eps_i',ti);              [i10p,i10pq]=pk(i10);
pp('100bp eps_i: i_10y peak %+.3f @Q%d ; i_10y @Q15 %+.3f ; @Q40 %+.3f', i10p, i10pq, i10(15), i10(40));
if ~isempty(row('d2y_gap')), d=path('d2y_gap','eps_i',ti); [dp,dq]=pk(d); pp('100bp eps_i: d2y_gap peak %+.3f%% @Q%d', 100*dp, dq); end
sgm = 100*path('s_gap','eps_i',ti);
[sv,sq]=pk(path('s_gap','eps_i',ti)); pp('100bp eps_i: s_gap peak %+.3f%% @Q%d   [%s]', 100*sv, sq, sgn_guard_mon(sgm));
pp('100bp eps_i: s_gap TWO-PHASE: appreciation %+.3f%% @Q%d ; depreciation %+.3f%% @Q%d ; ratio %.4f', ...
   min(sgm), find(sgm==min(sgm),1), max(sgm), find(sgm==max(sgm),1), max(max(sgm),0)/max(abs(min(sgm)),eps));

% -- nominal Q4 pins (was derive_nominal_pins.m; percent-class, %/q, NO x100) --
for nm={'pi_au','pi_w','piQ','pi_c'}
    v=path(nm{1},'eps_i',ti); [~,q]=max(abs(v));
    pp('100bp eps_i: %-6s peak %+.4f %%/q @Q%d   [@Q4 %+.4f]', nm{1}, v(q), q, v(4));
end

% -- u-gap per regime, REGIME=0 leg (NEXT_STEPS 1.2) --
ug0=100*path('u_gap','eps_i',ti); [ug0p,ug0q]=pk(ug0);
pp('100bp eps_i: u_gap peak %+.4f pp @Q%d', ug0p, ug0q);
if ~isempty(row('u_meas_rep'))
    um0=path('u_meas_rep','eps_i',ti); [um0p,um0q]=pk(um0);   % already pp (100* inside the eq)
    pp('100bp eps_i: u_meas_rep peak %+.4f pp @Q%d', um0p, um0q);
end

% -- 10%% commodity eps_pcom --
tc=10.0;
yc=path('yhat_au','eps_pcom',tc); [ycpk,ycpq]=pk(yc); [ycdip,ycdq]=wtr(yc,2,20);
pp('10%% eps_pcom: yhat_au peak %+.3f%% @Q%d ; EARLY dip %+.3f%% @Q%d', 100*ycpk,ycpq, 100*ycdip,ycdq);
[qcv,qcq]=pk(path('ln_Q','eps_pcom',tc)); pp('10%% eps_pcom: ln_Q peak %+.3f%% @Q%d', 100*qcv,qcq);
for v={'prop_H_real_gap','ph_gap','wealth_gap','s_gap','dln_ib'}   % fraction-class: x100 -> %
    if ~isempty(row(v{1})), [vv,vq]=pk(path(v{1},'eps_pcom',tc)); pp('10%% eps_pcom: %-16s peak %+.3f%% @Q%d', v{1}, 100*vv, vq); end
end
for v={'pi_au','piQ'}
    if ~isempty(row(v{1})), [vv,vq]=pk(path(v{1},'eps_pcom',tc)); pp('10%% eps_pcom: %-16s peak %+.3f %%/q @Q%d', v{1}, vv, vq); end
end
sg0=100*path('s_gap','eps_pcom',tc);
pp('10%% eps_pcom: s_gap Q1 %+.4f pp ; Q2 %+.4f pp ; Q4 %+.4f pp', sg0(1), sg0(2), sg0(4));
pp('10%% eps_pcom: s_gap IMPACT elasticity %+.6f pp/pp  (s_gap<0 = appreciation)   [%s]', sg0(1)/tc, sgn_guard(sg0(1)));
% -- 1pp foreign demand eps_q_us --
tf=0.01;
[fv,fq]=pk(path('ln_Q','eps_q_us',tf)); pp('1pp eps_q_us: ln_Q peak %+.3f%% @Q%d', 100*fv, fq);
[fyv,fyq]=pk(path('yhat_au','eps_q_us',tf)); pp('1pp eps_q_us: yhat_au peak %+.3f%% @Q%d', 100*fyv, fyq);
[fsv,fsq]=pk(path('s_gap','eps_q_us',tf)); pp('1pp eps_q_us: s_gap peak %+.3f%% @Q%d', 100*fsv, fsq);
pic=path('pi_au','eps_q_us',tf); [picv,picq]=pk(pic); pp('1pp eps_q_us: pi_au peak %+.4f %%/q @Q%d', picv, picq);

pp('\n== REGIME=0 other conditional shocks ==   [%s vintage; supersedes the paper-section-17 cites]', VINTAGE);
frac={'yhat_au','ln_Q','s_gap','dln_ib','dln_c','dln_x','dln_m','ln_N'};   % x100
% P9/A8 (2026-08-18, register 1.-58): LEVEL rows alongside the dln_* growth rows -- every ECB
% reference figure plots LEVEL deviations, so the dln_* rows cannot be compared to any of them
% (the category error is documented in research/comparators/ecb_shock_comparison_2026-08-18/ §0). ln_X/ln_M
% are cumulated from dln_x/dln_m (first-order exact); ln_C/ln_IB are direct states.
lvls={'ln_C','ln_IB'};                                                     % x100, direct
pcte={'pi_au','pi_c','piQ','i_10y','i_au'};                                % as-is
% eps_g is FRACTION-class ("govt-CONSUMPTION growth shock -> fraction", stderr 0.003), so
% 1pp = 0.01 -- same treatment as eps_q_us. eps_pQ_nm is PERCENT-class (%/q), so 1pp = 1.0.
% eps_tp is the annualised-rate class shared with eps_i, so 100bp = 0.25/q.
% eps_wdr = 0.01 one-off: ln_wdr is I(1), so this IS the permanent +1% world-demand LEVEL --
% the ECB-BASE Fig D.8 comparable (P9/A8: eps_q_us is a transitory US GAP and is NOT).
shocks = { ...
  'eps_g',           0.01,  '1pp govt eps_g       '; ...
  'eps_pQ_nm',       1.00,  '1pp cost-push eps_pQ_nm'; ...
  'eps_tp',          0.25,  '100bp term-prem eps_tp'; ...
  'eps_wdr',         0.01,  'PERM +1% world demand eps_wdr'};
for k=1:size(shocks,1)
    s=shocks{k,1}; tg=shocks{k,2}; lb=shocks{k,3};
    if isempty(col(s)), pp('%s: SHOCK ABSENT from this build -- skipped', lb); continue; end
    pp('  -- %s (scale %.3f = target/sigma) --', lb, tg/sig(s));
    for v=frac
        if isempty(row(v{1})), continue; end
        y=path(v{1},s,tg); [vv,vq]=pk(y);
        pp('%s: %-10s peak %+.3f%% @Q%d ; Q1 %+.3f%%', lb, v{1}, 100*vv, vq, 100*y(1));
    end
    for v=lvls
        if isempty(row(v{1})), continue; end
        y=path(v{1},s,tg); [vv,vq]=pk(y);
        pp('%s: %-10s peak %+.3f%% @Q%d ; Q1 %+.3f%%', lb, v{1}, 100*vv, vq, 100*y(1));
    end
    yx=cumsum(path('dln_x',s,tg)); [xv,xq]=pk(yx);
    ym=cumsum(path('dln_m',s,tg)); [mv,mq]=pk(ym);
    pp('%s: %-10s peak %+.3f%% @Q%d   [cumulated dln_x]', lb, 'ln_X', 100*xv, xq);
    pp('%s: %-10s peak %+.3f%% @Q%d   [cumulated dln_m]', lb, 'ln_M', 100*mv, mq);
    for v=pcte
        if isempty(row(v{1})), continue; end
        y=path(v{1},s,tg); [vv,vq]=pk(y);
        pp('%s: %-10s peak %+.4f %%/q @Q%d ; Q1 %+.4f', lb, v{1}, vv, vq, y(1));
    end
    if strcmp(s,'eps_wdr')   % permanent-shock destinations, the Fig D.8 comparison points
        yq60=path('ln_Q',s,tg); [gv,gq]=pk(path('yhat_au',s,tg));
        pp('%s: ln_Q @Q40 %+.3f%% ; @Q60 %+.3f%% ; yhat_au peak %+.4f%% @Q%d (gap absorption:', lb, 100*yq60(40), 100*yq60(60), 100*gv, gq);
        pp('%s:   kappa_xq routes world demand into market potential -- register 1.-58 A6 / theta-zero closure)', lb);
    end
end

% ---- supply-side multipliers (was derive_supply_pins.m) ----
function [T,R] = buildTR(M_, ys, n, ne)
    yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    J0 = g1(:, n+1:2*n); Jm1 = g1(:, 1:n); Jexo = g1(:, 3*n+1:3*n+ne);
    T = -(J0 \ Jm1); R = -(J0 \ Jexo);
end
pp('\n== supply-side multipliers (REGIME=0, permanent shocks) ==');
iQ=row('ln_Q'); ipi=row('pi_au');
% Exp 1: +1% permanent population level. dln_pop_bar is AR(1) in rho_pop, so a one-off
% eps_pop_bar = 0.01*(1-rho_pop) cumulates to +1% in the level.
rho_pop_val = M_.params(strcmp(M_.param_names,'rho_pop'));
jp = col('eps_pop_bar'); shp = 0.01*(1-rho_pop_val);
Y = zeros(n,H); Y(:,1) = R(:,jp)*shp; for t=2:H, Y(:,t)=T*Y(:,t-1); end
qp = Y(iQ,:)*100;
pp('+1%% pop (eps_pop_bar one-off = 0.01*(1-rho_pop) = %.6f): ln_Q @Q40 %+.3f%% ; @Q200 %+.3f%% ; LR ratio->%.3f', shp, qp(40), qp(200), qp(200)/1.0);
% Exp 2: +1% permanent trend hours -- rho_hstar overridden to 1 (permanent step).
ihp = find(strcmp(M_.param_names,'rho_hstar'),1); oldh = M_.params(ihp); M_.params(ihp) = 1.0;
[T2,R2] = buildTR(M_, ss, n, ne);
jh = col('eps_hstar');
Y = zeros(n,H); Y(:,1) = R2(:,jh)*0.01; for t=2:H, Y(:,t)=T2*Y(:,t-1); end
qh = Y(iQ,:)*100;
pp('+1%% trend hours (eps_hstar 0.01, rho_hstar:=1 permanent-step override): ln_Q @Q40 %+.3f%% ; @Q200 %+.3f%% ; LR ratio->%.3f', qh(40), qh(200), qh(200)/1.0);
M_.params(ihp) = oldh;
% Exp 3: +1% permanent labour-augmenting TFP. ln_lambdaN_LR is a random walk in
% eps_lambdaN_LR (fraction class), so a one-off 0.01 IS the permanent +1% level step.
tfp_shock='eps_lambdaN_LR';
if ~isempty(col(tfp_shock))
    qt=100*path('ln_Q',tfp_shock,0.01); nt=100*path('ln_N',tfp_shock,0.01);
    pp('+1%% perm TFP (eps_lambdaN_LR one-off 0.01, random-walk level): ln_Q @Q40 %+.3f%% ; @Q200 %+.3f%% ; LR ratio->%.3f ; ln_N @Q200 %+.3f%%', qt(40), qt(200), qt(200)/1.0, nt(200));
else
    pp('+1%% perm TFP: shock %s ABSENT from this build -- skipped', tfp_shock);
end
% year-ended CPI, 100bp eps_i (4q rolling sum of pi_au)
piv = path('pi_au','eps_i',ti)';                      % percent-class %/q, no x100
ye  = piv(4:end) + piv(3:end-1) + piv(2:end-2) + piv(1:end-3);
[ym,yq2] = min(ye);
pp('100bp eps_i: year-ended CPI %+.3f pp @Q4 (first-year) ; rolling year-ended trough %+.3f pp @Q%d', ye(1), ym, yq2+3);
pp('  (RBA comparator band -0.10..-0.25 pp)');

% ---- HYBRID / full-MCE forward regimes (oo_.irfs) ----
trough=struct('yhat',[NaN NaN NaN],'lnQ',[NaN NaN NaN], ...
              'C',[NaN NaN NaN],'IB',[NaN NaN NaN],'IH',[NaN NaN NaN],'i10y',[NaN NaN NaN]);
trough.yhat(1)=100*yv; trough.lnQ(1)=100*lv;   % REGIME=0 leg from above
% §11.1 RE-ADJUDICATION 2026-08-18 (register 1.-56): the RULED property is the component-sign
% and long-rate-evidence invariant, not the depth ranking -- so collect the components too.
for cv = {'ln_C','C'; 'ln_IB','IB'; 'ln_IH','IH'}'
    if ~isempty(row(cv{1})), trough.(cv{2})(1) = 100*min(path(cv{1},'eps_i',ti)); end
end
if ~isempty(row('i_10y')), trough.i10y(1) = max(path('i_10y','eps_i',ti)); end   % percent class %/q
for reg=[2 1]
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', reg));
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('repin_irf(R%d)', reg));   % C5: fatal
    s=0.25/sqrt(M_.Sigma_e(find(strcmp(M_.exo_names,'eps_i')),find(strcmp(M_.exo_names,'eps_i'))));
    lqv=s*oo_.irfs.ln_Q_eps_i(:); yh=s*oo_.irfs.yhat_au_eps_i(:);
    [lqm,lqi]=min(lqv); [yhm,yhi]=min(yh);
    trough.yhat(reg+1)=100*yhm; trough.lnQ(reg+1)=100*lqm;
    for cv = {'ln_C','C'; 'ln_IB','IB'; 'ln_IH','IH'}'
        fn = [cv{1} '_eps_i'];
        if isfield(oo_.irfs, fn), trough.(cv{2})(reg+1) = 100*min(s*oo_.irfs.(fn)(:)); end
    end
    if isfield(oo_.irfs,'i_10y_eps_i'), trough.i10y(reg+1) = max(s*oo_.irfs.i_10y_eps_i(:)); end
    nm={'','full-MCE (REGIME=1)','HYBRID (REGIME=2)'};
    pp('\n== %s monetary ==', nm{reg+1});
    pp('100bp eps_i: ln_Q deep trough %+.4f%% @Q%d ; yhat_au trough %+.4f%% @Q%d', 100*lqm,lqi, 100*yhm,yhi);
    if isfield(oo_.irfs,'u_gap_eps_i')
        ugr=100*s*oo_.irfs.u_gap_eps_i(:); [ugv,ugq]=max(abs(ugr));
        pp('100bp eps_i: u_gap peak %+.4f pp @Q%d', ugr(ugq), ugq);
    end
    if isfield(oo_.irfs,'u_meas_rep_eps_i')
        umr=s*oo_.irfs.u_meas_rep_eps_i(:); [~,umq]=max(abs(umr));
        pp('100bp eps_i: u_meas_rep peak %+.4f pp @Q%d', umr(umq), umq);
    end
    if isfield(oo_.irfs,'s_gap_eps_i')
        sgr=100*s*oo_.irfs.s_gap_eps_i(:); [~,sgq]=max(abs(sgr));
        pp('100bp eps_i: s_gap peak %+.3f%% @Q%d   [%s]', sgr(sgq), sgq, sgn_guard_mon(sgr));
        pp('100bp eps_i: s_gap TWO-PHASE: appreciation %+.3f%% @Q%d ; depreciation %+.3f%% @Q%d ; ratio %.4f', ...
           min(sgr), find(sgr==min(sgr),1), max(sgr), find(sgr==max(sgr),1), max(max(sgr),0)/max(abs(min(sgr)),eps));
    end
    if isfield(oo_.irfs,'s_gap_eps_pcom')
        sc=10.0/sig_e(M_,'eps_pcom');
        sgc=100*sc*oo_.irfs.s_gap_eps_pcom(:); [~,sgcq]=max(abs(sgc));
        pp('10%% eps_pcom: s_gap Q1 %+.4f pp ; Q2 %+.4f pp ; Q4 %+.4f pp ; peak %+.3f pp @Q%d', ...
           sgc(1), sgc(2), sgc(4), sgc(sgcq), sgcq);
        pp('10%% eps_pcom: s_gap IMPACT elasticity %+.6f pp/pp  (s_gap<0 = appreciation)   [%s]', sgc(1)/10.0, sgn_guard(sgc(1)));
    else
        pp('10%% eps_pcom: s_gap  -- NOT EMITTED (no s_gap_eps_pcom irf; check the shock list)');
    end
    for v={'yhat_au','ln_Q'}
        f=sprintf('%s_eps_pcom', v{1});
        if isfield(oo_.irfs, f)
            sc=10.0/sig_e(M_,'eps_pcom');
            yy=100*sc*oo_.irfs.(f)(:); [~,yq3]=max(abs(yy));
            pp('10%% eps_pcom: %-8s Q1 %+.4f%% ; peak %+.3f%% @Q%d', v{1}, yy(1), yy(yq3), yq3);
        end
    end
    % -- P9/A8 (2026-08-18, register 1.-58): conditional shocks PER REGIME. The regime question
    % (how does the expectation regime reshape each transmission channel?) could not previously
    % be asked of the pins: the conditional shocks were REGIME=0-only. Levels, ECB-comparable.
    csh = { ...
      'eps_g',    0.01, '1pp govt eps_g'; ...
      'eps_pQ_nm',1.00, '1pp cost-push eps_pQ_nm'; ...
      'eps_tp',   0.25, '100bp term-prem eps_tp'; ...
      'eps_wdr',  0.01, 'PERM +1% world demand eps_wdr'; ...
      'eps_q_us', 0.01, '1pp US-gap eps_q_us'};
    for k2=1:size(csh,1)
        s2=csh{k2,1}; tg2=csh{k2,2}; lb2=csh{k2,3};
        j2=find(strcmp(M_.exo_names,s2),1);
        if isempty(j2) || ~isfield(oo_.irfs,['yhat_au_' s2])
            pp('%s: ABSENT in this regime build -- skipped', lb2); continue;
        end
        sc2=tg2/sqrt(M_.Sigma_e(j2,j2));
        pp('  -- %s (per-regime) --', lb2);
        for v={'yhat_au','ln_Q','ln_C','ln_IB','ln_N','s_gap'}
            fn=[v{1} '_' s2]; if ~isfield(oo_.irfs,fn), continue; end
            y=100*sc2*oo_.irfs.(fn)(:); [~,q2]=max(abs(y));
            pp('%s: %-10s peak %+.3f%% @Q%d ; Q1 %+.3f%%', lb2, v{1}, y(q2), q2, y(1));
        end
        if isfield(oo_.irfs,['dln_x_' s2])
            y=100*sc2*cumsum(oo_.irfs.(['dln_x_' s2])(:)); [~,q2]=max(abs(y));
            pp('%s: %-10s peak %+.3f%% @Q%d   [cumulated dln_x]', lb2, 'ln_X', y(q2), q2);
        end
        if isfield(oo_.irfs,['dln_m_' s2])
            y=100*sc2*cumsum(oo_.irfs.(['dln_m_' s2])(:)); [~,q2]=max(abs(y));
            pp('%s: %-10s peak %+.3f%% @Q%d   [cumulated dln_m]', lb2, 'ln_M', y(q2), q2);
        end
        for v={'pi_au','piQ','i_au','i_10y'}
            fn=[v{1} '_' s2]; if ~isfield(oo_.irfs,fn), continue; end
            y=sc2*oo_.irfs.(fn)(:); [~,q2]=max(abs(y));
            pp('%s: %-10s peak %+.4f %%/q @Q%d ; Q1 %+.4f', lb2, v{1}, y(q2), q2, y(1));
        end
    end
end

pp('\n== regime ordering (%s vintage) ==', VINTAGE);
pp('yhat_au troughs: VAR %+.4f | MCE %+.4f | HYBRID %+.4f', trough.yhat(1), trough.yhat(2), trough.yhat(3));
pp('ln_Q  troughs: VAR %+.4f | MCE %+.4f | HYBRID %+.4f', trough.lnQ(1), trough.lnQ(2), trough.lnQ(3));
[~, shallowest] = max(trough.yhat);          % least negative = shallowest
[~, deepest]    = min(trough.yhat);
regnames = {'VAR','MCE','HYBRID'};
% ---------------------------------------------------------------------------------------------
% §11.1 RE-ADJUDICATED 2026-08-18 (register 1.-56). WHAT IS RULED IS NO LONGER THE DEPTH RANKING.
%
% The ranking was ruled twice and broke twice. It has now taken FOUR different values across five
% vintages (Hybrid-deepest <=2026-07-28; MCE-deepest 08-02..08-07; MCE-shallowest 08-08..08-14
% under the theta-zero closure; MCE-deepest at §1.-48; MCE-shallowest again once §1.-50(b) cut
% chi_i10y_pv 4.00 -> 1.00 later the SAME DAY, which shrank the very premium that had delivered
% MCE-deepest). The three troughs sit within ~0.02pp of one another, so the ranking is knife-edge
% and cannot carry a ruling: any ordinary re-calibration reshuffles it, and the guard then fires
% on a non-event. (The spread is no longer knife-edge after the 2026-08-18 term-structure repair
% -- 0.165pp -- but the ranking stays informational; see below.)
% ⚠ CORRECTED 2026-08-18: §1.-48's warrant was cited as "FR-BDF gets MCE-SHALLOWEST legitimately
% (wp736 Fig 6.2.2/A.2)". THAT READ OF FR-BDF IS WRONG. In wp736 Fig 6.2.2 the peak output
% responses are VAR-based 0.148 < MCE 0.19 < Hybrid 0.28, i.e. VAR-based is the SHALLOWEST and
% MCE is DEEPER than it; MCE is shallower only than HYBRID. FR-BDF's own text is explicit --
% "the GDP response in the Hybrid case is larger than in the VAR-based case ... forward-looking
% financial variables create an AMPLIFICATION effect" (§6.2, Main results). So the two reference
% models DISAGREE on the sign of the VAR->Hybrid step (ECB-(RE)BASE -24%, FR-BDF +89%), and
% AUSPAC now sits on ECB's side (-22%). The demotion of the depth ranking to informational is
% UNAFFECTED -- if anything the disagreement strengthens it -- but the FR-BDF citation must not
% be used to license any particular ordering. Evidence: research/model_build/dd_twin_port/ecb_alignment_2026-08-18/.
%
% THE RULED PROPERTY IS NOW THE INVARIANT THAT ACTUALLY CARRIES THE MECHANISM, and it is what
% §1.-48 was really defending. In EVERY regime:
%   (1) every expenditure component FALLS on a tightening (C, IB, IH, Q) -- the §1.-48 defect was
%       MCE business investment RISING +1.05%; and
%   (2) the 10-year rate RISES, i.e. no artificial financial easing -- the §1.-48 defect was the
%       MCE 10y RALLYING -0.58pp annualised, far outside the AU event-study band of +20..40bp per
%       +100bp; plus
%   (3) the premium's expectation content is regime-invariant BY CONSTRUCTION (resolution C:
%       the premium reads the BELIEF pv_u_gap literal in all three regimes).
% The depth ordering is REPORTED as informational. Do not re-promote it to a ruling.
% ---------------------------------------------------------------------------------------------
pp('ordering (INFORMATIONAL, not ruled -- spread %.4f pp): %s shallowest ... %s deepest.', ...
   max(trough.yhat)-min(trough.yhat), regnames{shallowest}, regnames{deepest});
pp('  components (100bp eps_i):  %-7s %-9s %-9s %-9s %s', 'regime','ln_C','ln_IB','ln_IH','i_10y(pp ann.)');
sign_ok = true; rate_ok = true;
for k = 1:3
    pp('    %-22s %+8.4f %+9.4f %+9.4f %+9.4f', regnames{k}, ...
       trough.C(k), trough.IB(k), trough.IH(k), 4*trough.i10y(k));
    if any([trough.C(k) trough.IB(k) trough.IH(k) trough.lnQ(k)] > 0), sign_ok = false; end
    if ~(trough.i10y(k) > 0), rate_ok = false; end
end
if sign_ok && rate_ok
    pp('§11.1 RULED PROPERTY HOLDS: every component falls and the 10y rises in ALL THREE regimes');
    pp('  (register 1.-56; the depth ranking above is informational and is NOT the ruling).');
else
    pp('*** §11.1 RULED PROPERTY BROKEN -- component sign_ok=%d, 10y rate_ok=%d.', sign_ok, rate_ok);
    pp('*** This is the §1.-48 failure mode (wrong-signed component / long rate outside evidence),');
    pp('*** NOT a depth reshuffle. Re-read register 1.-48 and 1.-56 before citing §11.1. ***');
end

fclose(fid);
fprintf('\nwrote CURRENT_IRF_PINS.txt\n');

function t = sgn_guard_mon(sg)
    w = sg(1:min(12,numel(sg)));
    if min(w) < 0 && mean(w) < 0
        t = 'SIGN OK: AUD appreciates over Q1-12 on a tightening';
    else
        t = '*** WRONG SIGN: no appreciation phase in Q1-12 on a 100bp TIGHTENING -- see register 1.-33/1.-34 before citing ***';
    end
end

function t = sgn_guard(x)
    if x < 0
        t = 'SIGN OK: s_gap<0 = AUD appreciates on impact';
    else
        t = '*** WRONG SIGN: s_gap>0 = AUD DEPRECIATES on a commodity boom -- see M6 (research/blocks/trade_fx/m6_2026-07-26/) before citing ***';
    end
end

% s.d. of an exogenous shock, by name. oo_.irfs from stoch_simul are 1-s.d. responses, so a
% target shock size of X requires scaling by X/sigma -- the same normalisation the eps_i legs use.
function s = sig_e(M_, nm)
    j = find(strcmp(M_.exo_names, nm), 1);
    assert(~isempty(j), 'sig_e: shock %s not found in M_.exo_names', nm);
    s = sqrt(M_.Sigma_e(j,j));
    assert(s > 0, 'sig_e: shock %s has zero variance', nm);
end
