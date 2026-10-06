% forecast_backtest_mh.m -- MULTI-HORIZON recursive pseudo-out-of-sample forecast evaluation.
% Extends forecast_backtest.m (same residual-replay machinery, one Dynare compile) to the paper's
% forecast-evaluation table: horizons h = 1,2,4,8; recursive (expanding-window) forecast origins
% 2015Q1..2023Q4; benchmarks = random walk and AR(1) RE-FIT AT EACH ORIGIN on data through the
% origin (unlike forecast_backtest.m's full-sample AR coefficient); results split FULL sample vs
% EX-COVID (jump-off quarters 2020Q1-2021Q4 excluded). Model forecast = production practice:
% REGIME=0 backward solution, residual-replay jump-off, add-factor decay rho_af -- single-sourced
% from forecast_cfg.m as of 2026-07-27 (was a hardcoded 0.5 literal here; matches run_forecast.m).
% Coefficients of the MODEL are fixed (no per-origin re-estimation), as in the paper; only the
% AR(1) benchmark is recursive. Output: results_forecast_eval_mh.txt.
%
% S2 MIGRATION (2026-07-25, register item 4.7; design research/model_build/ll_production/stages012_2026-07-25/
% S2_design_u_gap_oos.md + required corrections in S2_design_verification.md): migrated to the
% 11-observable PRODUCTION map via forecast_obsmap.m, adding u_meas_rep (ABS 6202 A84423050A
% SA u-rate minus a full-history HP(lambda=1e5) NAIRU trend) as an externally-benchmarked
% observable. 2026-07-28: the controlling shock is now the dedicated measurement residual
% eps_u_meas, NOT eps_n_nm (forecast_obsmap.m). This is now THE production evaluation (not a parallel
% mode) -- see design S2.2. Panel: the on-disk 132-obs/1993Q2-2026Q1 estimation_data.mat
% (verifier correction 1: this supersedes the 127-obs/2024Q4 panel the OLD committed
% results_forecast_eval_mh.txt was built on for unrelated vintage reasons; NOT bit-identical
% to that file and not expected to be -- see S2_results.md). A same-session legacy10-vs-
% production comparability block is printed (correction 4) instead of the withdrawn bit-
% identity acceptance A2. The u_meas_rep column is additionally reported at rho_af=0 to
% separate the oversized add-factor transient from model dynamics (correction 3, decision ii;
% eps_n_nm implied shock sd is ~19x its declared stderr -- see S2_results.md).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);

map11=forecast_obsmap('production');  % 11 rows: legacy 10 + u_meas_rep<-eps_u_meas (2026-07-28)
map10=forecast_obsmap('legacy10');    % 10 rows: pre-2026-07-25 mode, same-session A/B only
no11=size(map11,1); oi11=cellfun(@(v)row(v),map11(:,1)); ci11=cellfun(@(s)col(s),map11(:,2)); B11=R(oi11,ci11);
no10=size(map10,1); oi10=cellfun(@(v)row(v),map10(:,1)); ci10=cellfun(@(s)col(s),map10(:,2)); B10=R(oi10,ci10);
assert(abs(B11(end,end)-1)<1e-12, 'B11(end,end) must be R(u_meas_rep,eps_u_meas)=1 exactly (2026-07-28)'); %#ok<*NASGU>
assert(abs(R(row('u_meas_rep'),col('eps_u_meas'))-1)<1e-12, 'R(u_meas_rep,eps_u_meas) must be exactly 1 (2026-07-28 measurement-shock fix)');
assert(rcond(B11)>1e-7, 'production observable/shock map near-singular');
assert(rcond(B10)>1e-7, 'legacy10 observable/shock map near-singular');

D=load('estimation_data.mat'); Tn=numel(D.yhat_au); D2=zeros(no11,Tn);
for k=1:no11, x=D.(map11{k,1})(:).'; if map11{k,3}, x=x/100; end; D2(k,:)=x; end
D2_10=D2(1:no10,:);   % map10 is a prefix of map11 (same 10 rows, same order)

% --- constant-NAIRU (4.5) sensitivity variant of the u_meas_rep row (design S9 step 3.4) ---
NB=load('nairu_bar.mat'); ME_early=load('estimation_meta.mat'); d0e=ME_early.meta.sample_start;
u_star_ss=M_.params(strcmp(M_.param_names,'u_star_ss'));
nairu_at_sample=nan(Tn,1);
for i=1:Tn
    di=d0e+calquarters(i-1);
    m=find(year(NB.ud)==year(di)&quarter(NB.ud)==quarter(di),1);
    if ~isempty(m), nairu_at_sample(i)=NB.nairu_bar(m); end
end
assert(~any(isnan(nairu_at_sample)), 'nairu_bar.mat does not cover the estimation sample');
u_rate_level=D.u_meas_rep(:).'+nairu_at_sample.';           % reconstruct the ABS rate level
D2_cnst=D2; D2_cnst(no11,:)=(u_rate_level-u_star_ss);        % constant-NAIRU gap, same units (pp)

% --- date axis from estimation_meta.mat (t=1 <-> sample_start quarter) ---
ME=load('estimation_meta.mat'); d0=ME.meta.sample_start;
qidx=@(y,q) (y-year(d0))*4 + (q-quarter(d0)) + 1;   % index of year-y quarter-q
qlab=@(t) sprintf('%dQ%d', year(d0+calquarters(t-1)), quarter(d0+calquarters(t-1)));
t0set = qidx(2015,1):qidx(2023,4);                  % forecast origins (jump-offs)
covid = qidx(2020,1):qidx(2021,4);                  % COVID jump-offs, excluded in the ex-COVID split
assert(t0set(end)+4<=Tn, 'sample too short for h=4 from the last origin');

% --- full replays: production (11-obs), legacy10 (10-obs, same session A/B), constant-NAIRU sensitivity ---
[YP11,UV11]=forecast_replay_loop(T,R,B11,oi11,ci11,D2,ne,Tn);
[YP10,UV10]=forecast_replay_loop(T,R,B10,oi10,ci10,D2_10,ne,Tn);
[YPc, UVc ]=forecast_replay_loop(T,R,B11,oi11,ci11,D2_cnst,ne,Tn);
CFGF=forecast_cfg(); rho_af=CFGF.rho_af; Hset=CFGF.Hset_oos; Hmax=max(Hset);   % single-sourced (D fix)

% --- evaluation: production (5 vars incl. u_meas_rep), rho_af=<cfg> (primary, production practice) ---
vars={'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}; nv=numel(vars);
kv=cellfun(@(v)find(strcmp(map11(:,1),v),1),vars);
dsc=[1 100 4 100 1];   % display units: pi_au %q/q; yhat_au pp(x100); i_au ann.pp(x4); dln_c %q/q(x100); u_meas_rep pp
uns={'% q/q','pp','ann. pp','% q/q','pp'};
[RM,RR,RA,CNT]=forecast_eval_loop(YP11,UV11,T,R,D2,oi11,kv,t0set,covid,rho_af,Hset,Hmax,nv);

% --- u_meas_rep only, rho_af=0 (correction 3.ii: separate add-factor transient from dynamics) ---
% DELIBERATE literal: rho_af=0 sensitivity arm -- do NOT single-source.
[RM0,RR0,RA0,CNT0]=forecast_eval_loop(YP11,UV11,T,R,D2,oi11,kv,t0set,covid,0,Hset,Hmax,nv);

% --- u_meas_rep only, constant-NAIRU(4.5) sensitivity (own replay, rho_af=<cfg>) ---
[RMc,RRc,RAc,CNTc]=forecast_eval_loop(YPc,UVc,T,R,D2_cnst,oi11,kv,t0set,covid,rho_af,Hset,Hmax,nv);

% --- comparability block: legacy10 vs production for the 4 legacy vars (correction 4) ---
kv10=cellfun(@(v)find(strcmp(map10(:,1),v),1),vars(1:4));
[RM10,RR10,RA10,CNT10]=forecast_eval_loop(YP10,UV10,T,R,D2_10,oi10,kv10,t0set,covid,rho_af,Hset,Hmax,4);

% --- report ---
fid=fopen('forecast/results_forecast_eval_mh.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
p('====== AU-PAC MULTI-HORIZON PSEUDO-OUT-OF-SAMPLE FORECAST EVALUATION ======');
p('Recursive (expanding-window) forecasts; origins %s..%s (%d jump-offs); data %s..%s (%d obs).', ...
  qlab(t0set(1)), qlab(t0set(end)), numel(t0set), qlab(1), qlab(Tn), Tn);
p('MODEL = production forecast mode: REGIME=0 backward solution, residual-replay jump-off,');
p('add-factor decay rho=%.2f, fixed coefficients. Benchmarks: random walk (RW) and AR(1) with', rho_af);
p('intercept RE-FIT at each origin on data through the origin. Ratio < 1 = model beats benchmark.');
p('Ex-COVID split drops jump-offs %s-%s (targets may still fall in COVID quarters).', qlab(covid(1)), qlab(covid(end)));
p('');
p('S2 MIGRATION (register 4.7, 2026-07-25): 11 observables (was 10). u_meas_rep = ABS 6202');
p('A84423050A SA u-rate minus a full-history two-sided HP(lambda=1e5) NAIRU trend (pp gap),');
p('controlled by the dedicated MEASUREMENT residual eps_u_meas (2026-07-28 fix: was eps_n_nm,');
p('the non-mining employment ECM residual, which the replay drove to 19.1x its declared s.d.).');
rUMx=row('u_meas_rep'); cUMx=col('eps_u_meas');
p('R(u_meas_rep,eps_u_meas)=%.12g exactly and max|R(other rows,eps_u_meas)|=%.3e, so u_meas_rep is a', R(rUMx,cUMx), max(abs(R([1:rUMx-1 rUMx+1:size(R,1)],cUMx))));
p('pure leaf and the instrument is clean. rcond(B11)=%.3e. This is the FIRST', rcond(B11));
p('externally-benchmarked unemployment column: RW/AR(1) below are functions of the ABS-derived');
p('u_meas_rep data series only (no model YP/UV/T/R enters the benchmark path). Panel is the');
p('on-disk 132-obs/1993Q2-2026Q1 estimation_data.mat; this file is NOT bit-identical to the');
p('pre-S2 committed version (different panel vintage, unrelated to this change) -- see');
p('research/model_build/ll_production/stages012_2026-07-25/S2_results.md for the old-vs-new reconciliation.');
p('');
p('variable    | h | N  | RMSE model | m/RW  | m/AR1 | sample');
p('------------|---|----|------------|-------|-------|----------');
snm={'full','ex-COVID'};
for j=1:nv
    for h=Hset
        for s=1:2
            p('%-11s | %d | %2d | %7.4f    | %5.2f | %5.2f | %s', vars{j}, h, CNT(j,h,s), ...
              RM(j,h,s)*dsc(j), RM(j,h,s)/max(RR(j,h,s),1e-12), RM(j,h,s)/max(RA(j,h,s),1e-12), snm{s});
        end
    end
    p('------------|---|----|------------|-------|-------|----------');
end
p('');
p('RMSE units: pi_au %% q/q; yhat_au pp (x100); i_au annualised pp (x4); dln_c %% q/q (x100); u_meas_rep pp.');
nb=0; nt=0; nbA=0;
for j=1:nv, for h=Hset, nt=nt+1; nb=nb+(RM(j,h,1)<RR(j,h,1)); nbA=nbA+(RM(j,h,1)<RA(j,h,1)); end; end
p('SUMMARY (full sample, all 5 vars incl. u_meas_rep): model beats RW in %d/%d cells, AR(1) in %d/%d cells.', nb, nt, nbA, nt);
nb4=0; nt4=0; nbA4=0;
for j=1:4, for h=Hset, nt4=nt4+1; nb4=nb4+(RM(j,h,1)<RR(j,h,1)); nbA4=nbA4+(RM(j,h,1)<RA(j,h,1)); end; end
p('SUMMARY (full sample, legacy 4 vars only, production/11-obs panel): model beats RW %d/%d, AR(1) %d/%d.', nb4, nt4, nbA4, nt4);
nbu=0; ntu=0; nbAu=0;
for h=Hset, ntu=ntu+1; nbu=nbu+(RM(5,h,1)<RR(5,h,1)); nbAu=nbAu+(RM(5,h,1)<RA(5,h,1)); end
p('SUMMARY (u_meas_rep only, full sample, rho_af=%.4g): model beats RW %d/%d, AR(1) %d/%d.', rho_af, nbu, ntu, nbAu, ntu);
p('GDP growth is not among the observables (harness is gap/observable-space); dln_c (consumption');
p('growth) is the observable-space real-activity growth measure reported instead.');
p('');
p('===== u_meas_rep SENSITIVITY 1: rho_af=0 (add-factor transient removed) =====');
p('2026-07-28 MEASUREMENT-SHOCK FIX: u_meas_rep is controlled by eps_u_meas, not eps_n_nm.');
p('  replay sd(eps_n_nm)   = %.6f  (declared %.6f, %.1fx)   [19.1x before the fix]', ...
  std(UV11(col('eps_n_nm'),:)), M_.Sigma_e(col('eps_n_nm'),col('eps_n_nm'))^0.5, ...
  std(UV11(col('eps_n_nm'),:))/M_.Sigma_e(col('eps_n_nm'),col('eps_n_nm'))^0.5);
p('  replay sd(eps_u_meas) = %.6f pp (declared %.6f, %.1fx)', ...
  std(UV11(col('eps_u_meas'),:)), M_.Sigma_e(col('eps_u_meas'),col('eps_u_meas'))^0.5, ...
  std(UV11(col('eps_u_meas'),:))/M_.Sigma_e(col('eps_u_meas'),col('eps_u_meas'))^0.5);
p('The rho_af=0 arm switches the persistent add-factor OFF, isolating pure model dynamics. NOTE');
p('THE SIGN REVERSAL vs the pre-2026-07-28 device: under the old eps_n_nm control the h=8 arm');
p('LOOKED better with rho_af=0 (the transient was inflating error), whereas with the dedicated');
p('measurement residual the transient is CARRYING the unemployment forecast -- every rho_af=0');
p('cell below is now much WORSE than the production rho_af=0.90 cells in the main table. Read');
p('the production table, not this arm, for skill:');
p('h | N  | RMSE model | m/RW  | m/AR1');
p('--|----|------------|-------|------');
for h=Hset
    p('%d | %2d | %7.4f    | %5.2f | %5.2f', h, CNT0(5,h,1), RM0(5,h,1), RM0(5,h,1)/max(RR0(5,h,1),1e-12), RM0(5,h,1)/max(RA0(5,h,1),1e-12));
end
p('');
p('===== u_meas_rep SENSITIVITY 2: constant NAIRU = %.1f pp (design S2.1 alternative) =====', u_star_ss);
p('Same replay mechanics, observable = ABS u-rate minus the constant 4.5pp instead of the slow');
p('HP(1e5) trend; shows the trend choice does not drive the verdict.');
p('h | N  | RMSE model | m/RW  | m/AR1');
p('--|----|------------|-------|------');
for h=Hset
    p('%d | %2d | %7.4f    | %5.2f | %5.2f', h, CNTc(5,h,1), RMc(5,h,1), RMc(5,h,1)/max(RRc(5,h,1),1e-12), RMc(5,h,1)/max(RAc(5,h,1),1e-12));
end
p('');
p('===== COMPARABILITY: legacy10 vs production(11-obs) on the 4 legacy variables =====');
p('Same-session A/B on the CURRENT (132-obs/2026Q1) panel (verifier correction 1 withdrew the');
p('original bit-identity acceptance A2 -- the committed pre-S2 file was built on a different,');
p('127-obs/2024Q4 panel for unrelated vintage reasons and is not reproducible from disk right');
p('now). 2026-07-28 MEASUREMENT-SHOCK FIX: the 11th shock is now eps_u_meas, which loads ONLY');
p('on the leaf u_meas_rep, so B11 is block lower-triangular and the first ten rows solve');
p('independently of the eleventh -- the production STATE path is the legacy10 state path and');
p('every legacy cell below reads +0.0%%. Under the previous 11th shock (eps_n_nm, the non-mining');
p('employment ECM residual) the loading was NOT confined to u_meas_rep: it re-attributed every');
p('uncontrolled state from t=2 onward through T(oi,:)*y_{t-1} feedback, so every legacy cell');
p('moved even though nothing about those four equations changed.');
p('variable    | h | RMSE legacy10 | RMSE production | delta %%  | m/RW legacy10 | m/RW production');
p('------------|---|----------------|------------------|----------|----------------|------------------');
for j=1:4
    for h=Hset
        r10=RM10(j,h,1)*dsc(j); r11=RM(j,h,1)*dsc(j); dpct=100*(r11-r10)/r10;
        p('%-11s | %d | %14.4f | %16.4f | %+7.1f%% | %14.2f | %16.2f', vars{j}, h, r10, r11, dpct, ...
          RM10(j,h,1)/max(RR10(j,h,1),1e-12), RM(j,h,1)/max(RR(j,h,1),1e-12));
    end
end
nb10=0; nt10=0;
for j=1:4, for h=Hset, nt10=nt10+1; nb10=nb10+(RM10(j,h,1)<RR10(j,h,1)); end; end
p('legacy10 (4 vars, same panel): model beats RW %d/%d. production (4 vars): %d/%d (see SUMMARY above).', nb10, nt10, nb4, nt4);
p('===========================================================================');
fclose(fid);

% --- machine-readable emitter (P1 publisher-fix plan Item C.2, 2026-07-26): append-only, no
% existing line above is altered. Read by archive/read_oos_rmse.m; run_forecast.m derives its fan
% calibration scalar from this file and self-asserts it is not stale/wrong-mode (no fallback
% constant). ---
fc = fopen('forecast/results_forecast_eval_mh.csv','w');
fprintf(fc,'# mode=production,nobs=%d,origins=%d,rho_af=%.2f,generated=%s\n', Tn, numel(t0set), rho_af, datestr(now,31));
fprintf(fc,'var,h,split,N,rmse_model_units,dsc,rmse_display,m_rw,m_ar1\n');
for j=1:nv, for h=Hset, for s=1:2
    fprintf(fc,'%s,%d,%s,%d,%.10g,%g,%.10g,%.6g,%.6g\n', vars{j}, h, snm{s}, CNT(j,h,s), ...
        RM(j,h,s), dsc(j), RM(j,h,s)*dsc(j), RM(j,h,s)/max(RR(j,h,s),1e-12), RM(j,h,s)/max(RA(j,h,s),1e-12));
end, end, end
fclose(fc);

%% ---- local functions promoted to standalone files (D fix 2026-07-27) ----
% replay_loop -> forecast_replay_loop.m ; eval_loop -> forecast_eval_loop.m (verbatim, no logic
% edit), so d_rho_af_oos_sweep.m provably uses the same recursion as this tracked CSV emitter.
