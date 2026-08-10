% repin_irf.m -- SINGLE-SOURCE regeneration of dynare/CURRENT_IRF_PINS.txt.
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
% Falsification test for the guard: dynare/m6_guard_falsify.m (fires on au_pac_m6diag.mod).
%   REMOVED in the 2026-07-27 repo cleanup, along with au_pac_m6diag.mod. The guard itself is
%   unchanged and still live below (sgn_guard); only its one-off falsifier was pruned. To re-run
%   it: git checkout <pre-cleanup-rev> -- dynare/m6_guard_falsify.m dynare/au_pac_m6diag.mod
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
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');

% VINTAGE stamps the pin file's own date. It used to DEFAULT to the literal '2026-07-25', which
% made a plain `repin_irf` run silently REGRESS the header of a newer file: the 2026-08-04 Tier-1a
% re-pin only carried the right date because that session happened to export AUSPAC_PIN_VINTAGE,
% and the next plain run stamped 2026-07-25 over freshly-computed 2026-08-04 numbers. A vintage
% label that can disagree with the run that produced it is exactly the staleness hazard CLAUDE.md
% names as this project's dominant failure mode, so the default is now the RUN date. The env
% override is retained for deliberate back-dating (e.g. reproducing an old vintage).
VINTAGE = getenv('AUSPAC_PIN_VINTAGE');
if isempty(VINTAGE), VINTAGE = datestr(now,'yyyy-mm-dd'); end   %#ok<TNOW1,DATST>

fid=fopen('pins/CURRENT_IRF_PINS.txt','w');
pp=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
pp('CURRENT IRF PINS (%s) -- regenerated end-to-end by dynare/repin_irf.m (single source:', VINTAGE);
pp('real + nominal + supply + conditional-shock + per-regime sections all emitted by one run;');
pp('the nominal/supply hand-re-append step is retired). Prior vintages in git history.');
pp('convention: 100bp eps_i / eps_tp = 0.25/q ; eps_pcom=10%% ; eps_q_us=1pp (=0.01) ;');
pp('eps_g=1pp ; eps_pQ_nm=1pp ; eps_lambdaN_LR=0.01 ABSOLUTE one-off (=10 s.d. of the declared 0.001) ; horizons in quarters.');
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
% TWO-PHASE REPORT (2026-08-11). The monetary s_gap response is two-phase in EVERY regime -- an
% appreciation trough then a depreciation hump -- so a single "peak" line reports WHICH PHASE IS
% BIGGER, not the sign of the response. That ambiguity is exactly what let a wrong-signed
% production pin (+0.745%% @Q20) ship for several re-pin cycles. Both phases and their ratio are
% now published; the ratio is the quantity check_bk_var.m/check_bk.m ratchet as fx_phase_ok.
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
% pi_au is PERCENT-class (%/quarter) -- shock-scale only, NO x100 (two-class units doctrine;
% the pre-2026-07-12 pin printed +11.163% here, a x100 display bug -- true value ~+0.112 %/q).
for v={'pi_au','piQ'}
    if ~isempty(row(v{1})), [vv,vq]=pk(path(v{1},'eps_pcom',tc)); pp('10%% eps_pcom: %-16s peak %+.3f %%/q @Q%d', v{1}, vv, vq); end
end
% -- commodity->FX IMPACT profile + sign guard (M6, 2026-07-26) --
% Peaks alone do NOT pin this channel: M6 was a WRONG-SIGN impact response in the forward regimes
% that self-corrected by Q3, while the Q13 peak stayed positive and unremarkable. A peak-only pin
% misses that entirely, which is half of why M6 survived ~7 weeks (the other half was that this
% file emitted no eps_pcom lines for REGIME=1/2 at all -- now fixed in the forward-regime loop).
% So pin the early quarters explicitly and guard the sign.
sg0=100*path('s_gap','eps_pcom',tc);
pp('10%% eps_pcom: s_gap Q1 %+.4f pp ; Q2 %+.4f pp ; Q4 %+.4f pp', sg0(1), sg0(2), sg0(4));
pp('10%% eps_pcom: s_gap IMPACT elasticity %+.6f pp/pp  (s_gap<0 = appreciation)   [%s]', sg0(1)/tc, sgn_guard(sg0(1)));
% -- 1pp foreign demand eps_q_us --
tf=0.01;
[fv,fq]=pk(path('ln_Q','eps_q_us',tf)); pp('1pp eps_q_us: ln_Q peak %+.3f%% @Q%d', 100*fv, fq);
[fyv,fyq]=pk(path('yhat_au','eps_q_us',tf)); pp('1pp eps_q_us: yhat_au peak %+.3f%% @Q%d', 100*fyv, fyq);
[fsv,fsq]=pk(path('s_gap','eps_q_us',tf)); pp('1pp eps_q_us: s_gap peak %+.3f%% @Q%d', 100*fsv, fsq);
pic=path('pi_au','eps_q_us',tf); [picv,picq]=pk(pic); pp('1pp eps_q_us: pi_au peak %+.4f %%/q @Q%d', picv, picq);

% ---- remaining conditional shocks (NEXT_STEPS 1.2: were cited from "paper section 17") ----
% scalings per the CONVENTIONS block at the head of this file: target size in native shock units.
% (Previously cited extract_irf_numbers.m, removed in the 2026-07-27 cleanup.)
pp('\n== REGIME=0 other conditional shocks ==   [%s vintage; supersedes the paper-section-17 cites]', VINTAGE);
frac={'yhat_au','ln_Q','s_gap','dln_ib','dln_c','dln_x','dln_m','ln_N'};   % x100
pcte={'pi_au','pi_c','piQ','i_10y','i_au'};                                % as-is
% eps_g is FRACTION-class ("govt-CONSUMPTION growth shock -> fraction", stderr 0.003), so
% 1pp = 0.01 -- same treatment as eps_q_us. eps_pQ_nm is PERCENT-class (%/q), so 1pp = 1.0.
% eps_tp is the annualised-rate class shared with eps_i, so 100bp = 0.25/q.
shocks = { ...
  'eps_g',           0.01,  '1pp govt eps_g       '; ...
  'eps_pQ_nm',       1.00,  '1pp cost-push eps_pQ_nm'; ...
  'eps_tp',          0.25,  '100bp term-prem eps_tp'};
for k=1:size(shocks,1)
    s=shocks{k,1}; tg=shocks{k,2}; lb=shocks{k,3};
    if isempty(col(s)), pp('%s: SHOCK ABSENT from this build -- skipped', lb); continue; end
    pp('  -- %s (scale %.3f = target/sigma) --', lb, tg/sig(s));
    for v=frac
        if isempty(row(v{1})), continue; end
        y=path(v{1},s,tg); [vv,vq]=pk(y);
        pp('%s: %-10s peak %+.3f%% @Q%d ; Q1 %+.3f%%', lb, v{1}, 100*vv, vq, 100*y(1));
    end
    for v=pcte
        if isempty(row(v{1})), continue; end
        y=path(v{1},s,tg); [vv,vq]=pk(y);
        pp('%s: %-10s peak %+.4f %%/q @Q%d ; Q1 %+.4f', lb, v{1}, vv, vq, y(1));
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
trough=struct('yhat',[NaN NaN NaN],'lnQ',[NaN NaN NaN]);
trough.yhat(1)=100*yv; trough.lnQ(1)=100*lv;   % REGIME=0 leg from above
for reg=[2 1]
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', reg));
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('repin_irf(R%d)', reg));   % C5: fatal
    s=0.25/sqrt(M_.Sigma_e(find(strcmp(M_.exo_names,'eps_i')),find(strcmp(M_.exo_names,'eps_i'))));
    lqv=s*oo_.irfs.ln_Q_eps_i(:); yh=s*oo_.irfs.yhat_au_eps_i(:);
    [lqm,lqi]=min(lqv); [yhm,yhi]=min(yh);
    trough.yhat(reg+1)=100*yhm; trough.lnQ(reg+1)=100*lqm;
    % nm{reg+1}: index 2 = REGIME=1, index 3 = REGIME=2. The pre-2026-07-12 cell had the two
    % labels SWAPPED (HYBRID numbers printed under the full-MCE header and vice versa) -- caught
    % by cross-checking against the eigenvalue-signed check_bk_report_regime{1,2}.txt (n_exp=11
    % is unambiguously full-MCE). True ordering: HYBRID deeper/slower than full-MCE -- the
    % forward-looking real side sees through the temporary shock, matching FR-BDF wp736 Fig 6.2.2.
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
    % -- 10%% commodity eps_pcom, forward regimes (M6 pin-coverage gap closed 2026-07-26) --
    % Before this, repin_irf emitted eps_pcom lines for REGIME=0 ONLY, so the commodity->FX
    % response of the two regimes designated for IRF/scenario work was entirely unpinned. That
    % is the root cause of M6 (no beta_s_tot term in the PVMODE_iuip==1 s_gap branch => the AUD
    % DEPRECIATED on a commodity boom for two quarters) surviving undetected. Pin the impact
    % quarters and guard the sign, for the reason given in the REGIME=0 block above.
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
end

pp('\n== regime ordering (%s vintage) ==', VINTAGE);
pp('yhat_au troughs: VAR %+.4f | MCE %+.4f | HYBRID %+.4f', trough.yhat(1), trough.yhat(2), trough.yhat(3));
pp('ln_Q  troughs: VAR %+.4f | MCE %+.4f | HYBRID %+.4f', trough.lnQ(1), trough.lnQ(2), trough.lnQ(3));
% XM-F 2026-08-10: this guard had been firing UNCONDITIONALLY and was therefore dead. It
% tested VAR-shallowest < MCE < HYBRID, an ordering the model has not had since the
% 2026-08-08 theta-zero closure made MCE the SHALLOWEST regime (register §11.1, ratified
% with a tested mechanism: chi_i10y_pv prices the expected gap path, which is model-
% consistent at MCE and belief-literal at R0/R2). The banner is present in the committed
% 2026-08-09 pin file, so at least two promotion cycles read "ORDERING CHANGED" and moved
% on -- exactly the superseded-tool-that-still-runs hazard. Restated against what §11.1
% actually ruled: MCE is shallowest; VAR and HYBRID rank below it and may swap (they did,
% between the 2026-08-08 and 2026-08-09 vintages, without a ruling). The guard now asserts
% the RULED part and reports the unruled part instead of collapsing both into one alarm.
[~, shallowest] = max(trough.yhat);          % least negative = shallowest
regnames = {'VAR','MCE','HYBRID'};
if shallowest == 2
    pp('ordering: MCE SHALLOWEST -- §11.1 ruling PRESERVED (deeper = more negative).');
    if trough.yhat(1) > trough.yhat(3)
        pp('  sub-ordering MCE < VAR < HYBRID (VAR/HYBRID rank is NOT ruled; informational).');
    else
        pp('  sub-ordering MCE < HYBRID < VAR (VAR/HYBRID rank is NOT ruled; informational).');
    end
else
    pp('*** ORDERING CHANGED: shallowest regime is %s, not MCE -- §11.1 ruling BROKEN, re-read it before citing. ***', regnames{shallowest});
end

fclose(fid);
fprintf('\nwrote CURRENT_IRF_PINS.txt\n');

% ---- helpers (M6 pin-coverage additions, 2026-07-26) ----
% Sign guard on the commodity->FX impact response. This is a PIN-FILE-VISIBLE assertion, not a
% hard error: repin_irf is the single source for the pin file and must always produce a complete
% file, so a wrong sign is reported loudly in-band rather than aborting the run. Same philosophy
% as the derive_*_pins self-asserts, one level softer because those verify arithmetic against an
% existing artefact whereas this one characterises the model.
% SIGN CONVENTION -- read this before editing the test, it is counter-intuitive and I got it wrong
% once: s_gap UP = DEPRECIATION (au_pac.mod:1436 "model sign s up=DEPRECIATION"), and the
% commodity term enters s_gap with a MINUS precisely because "AUD appreciates with world commodity
% prices" (au_pac.mod:1404). So a commodity boom must drive s_gap NEGATIVE, and the correct
% impact elasticity is NEGATIVE in every regime. The committed REGIME=0 peak of -4.211% and
% beta_s_tot's own ratified sweep target (~-5%) are both negative for the same reason.
% NB the M6 deliverables quote these elasticities with the sign flipped (appreciation-positive),
% so M6's "+0.0188" and this file's "-0.018837" are the SAME response, not a discrepancy.
% MONETARY sign guard (2026-08-11). Owed since the VAR-expectations re-read (register 1.-33 §9):
% the pin file carried a [SIGN OK] assertion for the COMMODITY shock and NONE for the monetary
% one, "which is exactly why this survived" -- a 100bp tightening DEPRECIATING the AUD sat in the
% published pin file across several re-pin cycles. Unlike the commodity guard this one cannot test
% impact (the backward regime has no jump: REGIME=0 s_gap starts at +0.004%% and the appreciation
% builds to Q7), so it tests the TRANSMISSION HORIZON, matching fx_ok in check_bk_var.m/check_bk.m.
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
        t = '*** WRONG SIGN: s_gap>0 = AUD DEPRECIATES on a commodity boom -- see M6 (research/m6_2026-07-26/) before citing ***';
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
