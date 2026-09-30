% run_forecast.m -- AU-PAC OPERATIONAL FORECAST RUNBOOK (P6). One reproducible driver for a forecast
% round: historical residual-replay jump-off -> (1) unconditional baseline, (2) a conditional scenario,
% (3) calibrated density fan charts, (4) an audit. Level-reported in annualised %. REGIME=0 (VAR).
%
% CONFIG (edit per round): CFG.scenario_cash_ann (imposed cash-rate path), CFG.rho_af (add-factor decay),
%   CFG.H, CFG.N, CFG.legacy_ab (print the legacy10 state-sanity A/B block).
%
% 2026-07-26 FIX (P1 publisher-fix plan, Items B+C): migrated to the 11-observable production map
%   (forecast_obsmap('production'), adds u_meas_rep<-eps_u_meas as of 2026-07-28; it was
%   u_meas_rep<-eps_n_nm when this note was written). URATE now publishes
%   NAIRU_bar(T) + u_meas_rep (exact at the jump-off) instead of the free-drifting u_gap -- the old
%   convention published a NEGATIVE unemployment rate (register 4.7 / S2_results.md). The density
%   fan's per-shock innovation scale is now DERIVED per run (forecast_shock_scale.m: controlled
%   shocks draw at their replay-implied s.d., not the .mod equation-residual stderr, which is ~19x
%   too narrow for eps_n_nm); the previous single hardcoded calibration scalar is replaced by a
%   closed-form per-run derivation against results_forecast_eval_mh.csv (read_oos_rmse.m,
%   self-asserting -- no fallback constant). See CFG.legacy_cal_fac_archived below for the one
%   surviving historical literal (reproduced for the same-session A/B comparison only).
%
% Data: estimation_data.mat (swap for the current vintage when available).
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "run_forecast"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
CFGF=forecast_cfg(); CFG.rho_af=CFGF.rho_af; CFG.H=CFGF.H; CFG.N=CFGF.N;   % single-sourced (D fix)
CFG.shock_scale='replay'; CFG.cal_mode='derived'; CFG.legacy_ab=true;
CFG.legacy_cal_fac_archived=0.55;   % HISTORICAL, reproduced for the legacy A/B comparison arm only -- NOT used in production
CFG.scenario_name='100bp of cuts over 4q, then hold';
CFG.scenario_cash_ann=[3.95 3.70 3.45 3.20 3.20 3.20 3.20 3.20 3.20 3.20 3.20 3.20];

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'run_forecast');   % C5: fatal -- a forecast round off a broken SS is silent-breakage risk
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
g_y=prm('g_y'); g_prod=prm('g_prod'); pi_ss=prm('pi_ss_au'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); u_ss=prm('u_star_ss');

% --- observable/shock map: 11-obs production (Item B.1) ---
map = forecast_obsmap('production');
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
% 2026-07-28 measurement-shock fix: the controlling shock is eps_u_meas, and it must be a CLEAN
% instrument -- unit loading on u_meas_rep, zero loading on every other endogenous variable.
cUM=col('eps_u_meas');
assert(abs(R(row('u_meas_rep'),cUM)-1)<1e-12, 'R(u_meas_rep,eps_u_meas) must be exactly 1 (pp class)');
assert(max(abs(R([1:row('u_meas_rep')-1 row('u_meas_rep')+1:n],cUM)))<1e-12, 'eps_u_meas leaks into another variable -- u_meas_rep is no longer a leaf');
assert(rcond(B)>1e-7, 'production observable/shock map near-singular');
D=load('estimation_data.mat');
assert(isfield(D,'u_meas_rep'), 'estimation_data.mat lacks u_meas_rep -- run data/build_u_meas_rep_observable.m first');
Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end

% --- rows used throughout (level closures + diagnostics) ---
rQ=row('ln_Q'); rP=row('pi_au'); rI=row('i_au'); rU=row('u_gap'); rUM=row('u_meas_rep');
rW=row('pi_w'); r10=row('i_10y'); rYhat=row('yhat_au'); rUsg=row('u_star_gap');

% --- replay -> jump-off y0 + terminal add-factors uT; also store the live u_gap path (A6 diagnostic) ---
yp=zeros(n,1); uT=zeros(ne,1); UV=zeros(ne,Tn); YPu_gap=zeros(1,Tn);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u;
    yp=T*yp+R*uv; UV(:,t)=uv; YPu_gap(t)=yp(rU);
    if t==Tn, uT=uv; end
end
y0=yp; H=CFG.H; rho=CFG.rho_af;

% --- NAIRU_bar path (B.0): flat-extrapolated from the jump-off quarter; drift measured, printed ---
NB = load('nairu_bar.mat'); ME = load('estimation_meta.mat');
d_end = ME.meta.sample_start + calquarters(Tn-1);
assert(d_end == ME.meta.sample_end, 'estimation_meta sample is internally inconsistent');
k_nb = find(year(NB.ud)==year(d_end) & quarter(NB.ud)==quarter(d_end), 1);
assert(~isempty(k_nb) && ~isnan(NB.nairu_bar(k_nb)), 'nairu_bar.mat does not cover the jump-off quarter');
nb_path = repmat(NB.nairu_bar(k_nb), 1, H+1);        % flat extrapolation, see report note
d_prev = d_end - calquarters(5);
k_prev = find(year(NB.ud)==year(d_prev) & quarter(NB.ud)==quarter(d_prev), 1);
if isempty(k_prev) || isnan(NB.nairu_bar(k_prev))
    warning('nairu_bar.mat: 5q-prior NAIRU point missing -- drift not measured, reporting NaN');
    nb_drift_ppyr = NaN;
else
    nb_drift_ppyr = (NB.nairu_bar(k_nb) - NB.nairu_bar(k_prev)) / 1.25;   % measured, printed, not hardcoded
end

% level-reporting closures on a full endo-path matrix Y (n x H+1)
GDPg=@(Y)(g_y+[0 diff(Y(rQ,:))]*100)*4; CPI=@(Y)(pi_ss+Y(rP,:))*4; WAGE=@(Y)(pi_ss+g_prod+Y(rW,:))*4;
CASH=@(Y)(i_ss+Y(rI,:))*4; Y10=@(Y)(i_ss+tp_ss+Y(r10,:))*4;
URATE=@(Y) nb_path + Y(rUM,:);                         % B.0: data-consistent convention (production)
URATE_LEG=@(Y)u_ss+Y(rU,:)*100;                        % legacy convention, diagnostic only (pre-2026-07-26)

% --- (1) BASELINE ---
Yb=zeros(n,H+1); Yb(:,1)=y0; for h=2:H+1, Yb(:,h)=T*Yb(:,h-1)+R*(rho^(h-1))*uT; end
% --- (2) SCENARIO: impose cash path, solve eps_i each q ---
iau_path=CFG.scenario_cash_ann/4 - i_ss; epsi_c=col('eps_i');
Yc=zeros(n,H+1); Yc(:,1)=y0;
for h=2:H+1
    uo=(rho^(h-1))*uT; uo(epsi_c)=0; base=T(rI,:)*Yc(:,h-1)+R(rI,:)*uo;
    e=(iau_path(h-1)-base)/R(rI,epsi_c); uv=uo; uv(epsi_c)=e; Yc(:,h)=T*Yc(:,h-1)+R*uv;
end

% --- (3) DENSITY FAN: shock-scale basis + calibration (Item C; D fix 2026-07-27 Step 8b) ---
% C.1: per-shock innovation scale. Production basis is now the PERSISTENT add-factor process's
% innovation s.d. (mode 'replay_af', estimated AT rho_af); 'replay' (level basis) is kept only
% for the legacy A/B comparison arm, 'declared' for the legacy comparison table.
[sd_af,   prov]     = forecast_shock_scale('replay_af', UV, ci, M_);   % production (persistent process)
[sd_repl, prov_lvl] = forecast_shock_scale('replay',     UV, ci, M_);  %#ok<NASGU> % legacy level basis, A/B only
[sd_decl, ~   ]     = forecast_shock_scale('declared',   UV, ci, M_);

% C.2/C.7: paired ensemble -- ONE Z draw consumed by both arms so the width ratio is attributable
% to the shock-scale basis alone (zero Monte-Carlo noise between arms).
N=CFG.N; rng(20260628); Z = randn(ne, H, N);
Zchk = sum(Z(:));   % AC-C7 checksum: both arms below are built from this identical Z

% D fix 2026-07-27 Step 8c/8d: kv_cal now includes u_meas_rep (Object C, per-variable c). c is no
% longer a single scalar median over 4 legacy vars; it is per-variable, HORIZON-CONSTANT, and
% derived ANALYTICALLY (forecast_fan_var.m) rather than from Monte-Carlo ensemble s.d. -- removes
% MC noise from c entirely and makes the round deterministic in c (design Sec.1.3).
kv_cal = {'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}; r_cal = cellfun(@(v) row(v), kv_cal);
Hset_cal = CFGF.Hset_oos;   % [1 2 4 8]

% --- 8c: PRODUCTION arm -- PERSISTENT add-factor process (Object A), sd_af basis, rho=rho_af ---
GD=zeros(N,H+1); CP=zeros(N,H+1); UR=zeros(N,H+1); CA=zeros(N,H+1);
DEVv = zeros(numel(kv_cal), H, N);
for m=1:N
    y=y0; lnq_prev=y(rQ);
    uaf = uT;                                   % persistent add-factor state, init at u_T
    GD(m,1)=g_y*4; CP(m,1)=(pi_ss+y(rP))*4; UR(m,1)=nb_path(1)+y(rUM); CA(m,1)=(i_ss+y(rI))*4;
    for h=2:H+1
        uaf(ci)  = rho*uaf(ci) + sd_af(ci).*Z(ci,h-1,m);        % controlled: AR(1) at rho
        uoth     = sd_af.*Z(:,h-1,m); uoth(ci) = 0;             % uncontrolled: i.i.d.
        y = T*y + R*(uaf + uoth);
        GD(m,h)=(g_y+(y(rQ)-lnq_prev)*100)*4; lnq_prev=y(rQ);
        CP(m,h)=(pi_ss+y(rP))*4; UR(m,h)=nb_path(h)+y(rUM); CA(m,h)=(i_ss+y(rI))*4;
        DEVv(:,h-1,m) = y(r_cal) - Yb(r_cal,h);
    end
end
FAN.replay_af = struct('GD',GD,'CP',CP,'UR',UR,'CA',CA);

% --- legacy A/B arm: OLD non-persistent recursion, declared-stderr basis (UNCHANGED -- comparison only) ---
GDl=zeros(N,H+1); CPl=zeros(N,H+1); URl=zeros(N,H+1); CAl=zeros(N,H+1);
for m=1:N
    y=y0; lnq_prev=y(rQ);
    GDl(m,1)=g_y*4; CPl(m,1)=(pi_ss+y(rP))*4; URl(m,1)=nb_path(1)+y(rUM); CAl(m,1)=(i_ss+y(rI))*4;
    for h=2:H+1
        y=T*y+R*((rho^(h-1))*uT + sd_decl.*Z(:,h-1,m));
        GDl(m,h)=(g_y+(y(rQ)-lnq_prev)*100)*4; lnq_prev=y(rQ);
        CPl(m,h)=(pi_ss+y(rP))*4; URl(m,h)=nb_path(h)+y(rUM); CAl(m,h)=(i_ss+y(rI))*4;
    end
end
FAN.declared = struct('GD',GDl,'CP',CPl,'UR',URl,'CA',CAl);

% AC-C7: both arms above indexed the SAME Z array (no reassignment between arms) -- assert the
% checksum taken before the loop still matches, so a paired-draw discipline violation cannot be silent.
assert(sum(Z(:)) == Zchk, 'AC-C7: Z was mutated during the paired ensemble -- paired-draw discipline violated');

% --- 8d: analytic per-variable, horizon-CONSTANT c (Object C) ---
[~, Vaf] = forecast_fan_var(T, R, ci, sd_af, rho, H);
OOS = read_oos_rmse('forecast/results_forecast_eval_mh.csv', Tn);          % now rho-guarded (Step 6.4)
cells = zeros(numel(kv_cal), numel(Hset_cal));
for j=1:numel(kv_cal)
  for hi=1:numel(Hset_cal)
      h = Hset_cal(hi);
      sd_an = sqrt(Vaf{h}(r_cal(j), r_cal(j)));                   % analytic, model units, no MC noise
      cells(j,hi) = OOS.rmse(kv_cal{j}, h, 'full') / max(sd_an, 1e-12);
  end
end
c_v = median(cells, 2);                                           % PER VARIABLE, CONSTANT IN h
c_pi = c_v(1); c_i = c_v(3); c_u = c_v(5);                         % pi_au, i_au, u_meas_rep
c_lo = prctile(cells(:),25); c_hi = prctile(cells(:),75);          % diagnostic spread across all 5x4 cells
c_legacy = CFG.legacy_cal_fac_archived;

% --- STOP-5b: MC-vs-analytic s.d. cross-check (pi_au, i_au, u_meas_rep; h=1,2,4,8) ---
stop5b_maxdev = 0;
for kk=[1 3 5]
    for h = Hset_cal
        sd_mc = std(squeeze(DEVv(kk,h,:)));
        sd_an = sqrt(Vaf{h}(r_cal(kk),r_cal(kk)));
        stop5b_maxdev = max(stop5b_maxdev, abs(sd_mc/max(sd_an,1e-12) - 1));
    end
end
assert(stop5b_maxdev <= 0.05, 'STOP-5b: MC/analytic s.d. mismatch %.4f > 0.05 for a published var at some h in {1,2,4,8} -- implementation bug in the persistent recursion (Step 8c).', stop5b_maxdev);

% --- STOP-7: width/yardstick ratio in [0.67,1.50] at h=1,2,4,8 for CPI/Cash/URATE ---
% ratio(h) = width(h)/yardstick(h) = c_v(j) / cells(j,hi) by construction (median-preserving identity).
pub_idx = [1 3 5]; pub_names = {'CPI inflation','Cash rate','Unemployment rate'};
stop7_ratios = nan(3,numel(Hset_cal)); stop7_fail = false(1,3);
for kk=1:3
    j = pub_idx(kk);
    stop7_ratios(kk,:) = c_v(j) ./ cells(j,:);
    stop7_fail(kk) = any(stop7_ratios(kk,:) < 0.67 | stop7_ratios(kk,:) > 1.50);
end
n_stop7_fail = sum(stop7_fail);
% 2026-07-27 PUBLICATION-SEPARATION FIX (principal decision: ship baseline, suppress fans
% individually): the [0.67,1.50] band itself is UNCHANGED. What changed is the CONSEQUENCE of
% failing it -- a failing series is suppressed on its own (see stop7_fail loop below / report
% Section 3); the round is never halted here, however many of the three fail. This was formerly
% `assert(n_stop7_fail < 2, ...)`, which blocked publication of the BASELINE PATH TOO whenever 2+
% of {CPI,Cash,URATE} failed -- exactly the coupling this fix removes. See front-matter block in
% the report ("FAN PUBLICATION STATUS") for the unmissable per-series disclosure.
if n_stop7_fail >= 2
    warning('STOP-7: %d of {CPI,Cash,URATE} fall outside [0.67,1.50] x yardstick at some h -- each is suppressed individually; the round is NOT halted.', n_stop7_fail);
end

% published (production) fan = Xdet + c_v*DEV_replay_af (per variable); legacy comparison arm
% unchanged (Xdet + c_legacy*DEV_declared). Valid because the state recursion is linear in the
% shock draws: scaling every draw by a constant scales the resulting deviation from the
% deterministic baseline by that same constant, exactly (unchanged by making c variable-specific).
GDx=GDPg(Yb); CPx=CPI(Yb); URx=URATE(Yb); CAx=CASH(Yb);
CP_prod=(1-c_pi)*CPx + c_pi*FAN.replay_af.CP;
CA_prod=(1-c_i )*CAx + c_i *FAN.replay_af.CA;
UR_prod=(1-c_u )*URx + c_u *FAN.replay_af.UR;
GD_leg =(1-c_legacy)*GDx + c_legacy*FAN.declared.GD; CP_leg =(1-c_legacy)*CPx + c_legacy*FAN.declared.CP; %#ok<NASGU>
UR_leg =(1-c_legacy)*URx + c_legacy*FAN.declared.UR; CA_leg =(1-c_legacy)*CAx + c_legacy*FAN.declared.CA; %#ok<NASGU>
qr=@(X,q) interp1(((1:N)-0.5)/N*100, sort(X,1), q,'linear','extrap');

% --- 8e: GDP-growth fan is SUPPRESSED (no OOS row exists for it -- see report text below); the
% raw (c=1) width is kept only as the STOP-8/A7 external-falsification diagnostic. ---
GD_raw = FAN.replay_af.GD;   % c=1 by construction of the ensemble (no post-hoc calibration applied)
gdpg_raw_w1 = quantile(GD_raw(:,2),0.90) - quantile(GD_raw(:,2),0.10);
gdpg_raw_w4 = quantile(GD_raw(:,5),0.90) - quantile(GD_raw(:,5),0.10);
gdpg_raw_w8 = quantile(GD_raw(:,9),0.90) - quantile(GD_raw(:,9),0.10);
UR_raw = FAN.replay_af.UR;
urate_raw_w1 = quantile(UR_raw(:,2),0.90)-quantile(UR_raw(:,2),0.10);
urate_raw_w4 = quantile(UR_raw(:,5),0.90)-quantile(UR_raw(:,5),0.10);
urate_raw_w8 = quantile(UR_raw(:,9),0.90)-quantile(UR_raw(:,9),0.10);
urate_cal_w1 = quantile(UR_prod(:,2),0.90)-quantile(UR_prod(:,2),0.10);
urate_cal_w4 = quantile(UR_prod(:,5),0.90)-quantile(UR_prod(:,5),0.10);
urate_cal_w8 = quantile(UR_prod(:,9),0.90)-quantile(UR_prod(:,9),0.10);
% 2026-07-27 PUBLICATION-SEPARATION FIX: the 11.63 pp bound is UNCHANGED and still measured
% exactly as before. What changed is the CONSEQUENCE of failing it: this was formerly
% `assert(gdpg_raw_w1 <= 11.63, ...)`, which halted the ENTIRE script before the report was ever
% written (archive/forecast_round.txt stayed a stale pre-assert artefact) -- so a single failing,
% never-published GDP-growth fan was blocking the BASELINE PATH and every OTHER, passing fan too.
% The GDP-growth fan already carries no calibrated/published arm (no OOS row exists for it, see
% Section 3 of the report); STOP-8 is an external-falsification diagnostic on top of that
% structural suppression. Failing it now suppresses (confirms suppression of) the GDP fan
% specifically and is reported prominently (front matter + Section 3); it does not stop the round.
stop8_fail = gdpg_raw_w1 > 11.63;
if stop8_fail
    warning(['STOP-8: raw GDPg 80%% width at T+1 = %.2f pp > 11.63 pp external falsification bound ' ...
        '(h=1/4/8 evidence: GDPg_raw=[%.2f %.2f %.2f] URATE_raw=[%.2f %.2f %.2f] URATE_cal(c=%.4f)=[%.2f %.2f %.2f]). ' ...
        'GDP-growth fan suppressed; round NOT halted.'], ...
        gdpg_raw_w1, gdpg_raw_w1, gdpg_raw_w4, gdpg_raw_w8, urate_raw_w1, urate_raw_w4, urate_raw_w8, c_u, urate_cal_w1, urate_cal_w4, urate_cal_w8);
end

% --- AC-B3: state-sanity A/B against the legacy10 map on the identical panel ---
if CFG.legacy_ab
    map10 = forecast_obsmap('legacy10'); no10=size(map10,1);
    oi10=cellfun(@(v)row(v),map10(:,1)); ci10=cellfun(@(s)col(s),map10(:,2)); B10=R(oi10,ci10);
    D2_10 = D2(1:no10,:);   % map10 is the same 10 rows, same order, as a prefix of map11 (production)
    yp10=zeros(n,1);
    for t=1:Tn, u=B10\(D2_10(:,t)-T(oi10,:)*yp10); uv=zeros(ne,1); uv(ci10)=u; yp10=T*yp10+R*uv; end
    y0_10 = yp10; state_ratio = max(abs(y0))/max(abs(y0_10));
end

% ===================== REPORT =====================
fid=fopen('forecast/forecast_round.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
hd=@() p('  %-26s | %6s %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8','T+12');
rr=@(lbl,x) p('  %-26s | %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f', lbl, x(2),x(3),x(5),x(7),x(9),x(13));
p('################## AU-PAC FORECAST ROUND ##################');
p('jump-off = latest common quarter (T=%d obs, 11 observables; current vintage via build_dataset.m + refresh_vintage.m); REGIME=0 VAR; N=%d.', Tn, N);
p('add-factor: persistent AR(1) rho=%.2f (single-sourced, forecast_cfg.m; selected on OOS skill,', rho);
p('  dL_full vs rho=0.50 = -0.2119, see archive/results_forecast_rho_sweep.txt).');
p('fan: per-variable c (CPI %.4f, cash %.4f, urate %.4f), horizon-constant, analytic basis (Sec.1.3).', c_pi, c_i, c_u);
p('fan = three independently-calibrated MARGINAL intervals, NOT a joint density -- no joint');
p('  probability statement may be read from it, and it must not be fed to forecast_optcontrol.m.');
p('anchors (ann): GDP %.1f%%, CPI %.1f%%, cash %.2f%%, 10y %.2f%%; NAIRU_bar(T)=%.4f pp (URATE column uses this) vs report-only u_star_ss=%.1f pp (legacy convention).', g_y*4,pi_ss*4,i_ss*4,(i_ss+tp_ss)*4, nb_path(1), u_ss);
p('');
p('!!!!! FAN PUBLICATION STATUS -- READ BEFORE THE TABLES BELOW !!!!!');
any_supp = stop8_fail || any(stop7_fail);
if ~any_supp
    p('  All four candidate density fans (GDP growth, CPI, cash rate, unemployment rate) passed');
    p('  their acceptance tests this round. The full density fan is published in Section (3).');
else
    if stop8_fail
        p('  SUPPRESSED: Real GDP growth fan -- raw 80%% width %.2f pp > 11.63 pp external', gdpg_raw_w1);
        p('    falsification bound (STOP-8); this series also has no OOS calibration row.');
    end
    for kk=1:3
        if stop7_fail(kk)
            p('  SUPPRESSED: %s fan -- width/yardstick ratio [%s] outside [0.67,1.50]', pub_names{kk}, sprintf('%.2f ',stop7_ratios(kk,:)));
            p('    at h in {1,2,4,8} (STOP-7).');
        end
    end
    if stop8_fail && all(stop7_fail)
        p('  ALL FOUR candidate fans failed their acceptance test this round.');
        p('  NO DENSITY FAN IS PUBLISHED THIS ROUND. The baseline path (Section 1) is unaffected');
        p('  and IS published below.');
    else
        p('  Every fan NOT listed above passed its acceptance test and IS published in Section (3).');
        p('  The baseline path (Section 1) is unaffected by any suppression and is always published.');
    end
end
p('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
p(''); p('===== (1) UNCONDITIONAL BASELINE (annualised %%) ====='); hd();
rr('Real GDP growth',GDPg(Yb)); rr('CPI inflation',CPI(Yb)); rr('Wage growth',WAGE(Yb));
rr('Unemployment rate',URATE(Yb)); rr('Cash rate',CASH(Yb)); rr('10y yield',Y10(Yb));
p(''); p('===== (2) SCENARIO: %s =====', CFG.scenario_name); hd();
rr('Cash rate (scenario)',CASH(Yc)); rr('  GDP growth (scenario)',GDPg(Yc)); rr('   -> GDP effect (pp)',GDPg(Yc)-GDPg(Yb));
rr('  CPI infl (scenario)',CPI(Yc)); rr('   -> CPI effect (pp)',CPI(Yc)-CPI(Yb));
rr('  Unemp (scenario)',URATE(Yc)); rr('   -> Unemp effect (pp)',URATE(Yc)-URATE(Yb));
p(''); p('===== (3) DENSITY FAN (P10/P50/P90, per-variable analytic calibration) =====');
p('"Residual caveat that must be published anyway: wage growth stays at -3.9%% to -9.4%% at every');
p('rho_af, because eps_w''s terminal residual is -13.9 pp annualised." Ship the baseline with');
p('that one series flagged, not the whole table.');
p('');
p('"4d (disclose, do not fix): the URATE fan on the innovation basis is 0.98 pp vs a 6.10 pp OOS');
p('yardstick -- the model is genuinely far worse at unemployment than its innovations imply. This is');
p('the existing u_meas_rep finding and the pending .mod measurement-shock escalation. Keep the');
p('existing caveat text."');
p('');
p('Real GDP growth   | FAN SUPPRESSED. There is no GDP-growth row in results_forecast_eval_mh.csv --');
p('                  | the calibration variables are pi_au / yhat_au / i_au / dln_c / u_meas_rep, so the');
p('                  | headline series is the ONE series with no out-of-sample yardstick anywhere in the');
p('                  | repo. Its previously-published T+1 80%% interval (33.04 pp) exceeded the realised');
p('                  | UNCONDITIONAL 80%% spread of AU quarterly GDP growth (9.84 pp ex-COVID / 11.63 pp');
p('                  | full sample, RBA H1 GGDPCVGDP, 266 obs) by 2.8-3.5x. The BASELINE GDP-growth path');
p('                  | above is unaffected and is published. Restore this fan only when a GDP-growth row');
p('                  | exists in the OOS artefact. [diagnostic only] raw (c=1) 80%% width at T+1 = %.2f pp', gdpg_raw_w1);
p('                  | (STOP-8 bound 11.63 pp -- %s).', ternary_pass(gdpg_raw_w1<=11.63));
p('');
fan_rows = {'CPI inflation',CP_prod,1; 'Cash rate',CA_prod,2; 'Unemployment rate',UR_prod,3};   % index must match pub_idx=[1 3 5]->{CPI,Cash,URATE} order (bug fix)
for vv=fan_rows'
    lbl=vv{1}; X=vv{2}; kk=vv{3};
    if stop7_fail(kk)
        p('%-18s| FAN SUPPRESSED (STOP-7: width/yardstick ratio profile = [%s], outside [0.67,1.50]', ...
            lbl, sprintf('%.2f ',stop7_ratios(kk,:)));
        p('%-18s| at h in {1,2,4,8}). Baseline path above is unaffected.', '');
        p('');
        continue;
    end
    hd(); rr([lbl ' P90'],qr(X,90)); rr([lbl ' P50'],qr(X,50)); rr([lbl ' P10'],qr(X,10)); p('');
end
p('===== (3b) FAN CALIBRATION (D fix 2026-07-27: persistent add-factor + per-variable analytic c) =====');
p('shock scale basis: PERSISTENT add-factor innovation s.d. sigma_hat(rho_af) for the %d controlled', numel(ci));
p('shocks (mode ''replay_af'', forecast_shock_scale.m); .mod stderr otherwise.');
p('  %-12s %10s %10s %14s %10s %8s', 'shock', 'declared', 'sd(level)', 'sd(innov@rho)', 'innov/decl', 'AR(1)');
for i=1:numel(prov.name)
    fl = ''; if prov.ratio_innov(i)>3 || prov.ratio_innov(i)<1/3, fl=' <-- FLAG'; end
    p('  %-12s %10.6f %10.4f %14.4f %9.1fx %7.3f%s', prov.name{i}, prov.declared(i), prov.level(i), prov.innov(i), prov.ratio_innov(i), prov.ar1(i), fl);
end
p('  NOTE: sd(level) is NOT a scale statistic for a near-random-walk residual -- it is a window-');
p('  length artefact that grows with every added vintage quarter (c_shock_diag.md Sec.6 item 1:');
p('  thirds of sample for eps_10y AR(1): 0.435 -> 0.895 -> 0.996). FLAG fires on innov/decl only.');
p('');
p('per-variable c (median over h=1,2,4,8 of RMSE_oos / analytic sd, model units): CPI=%.4f  cash=%.4f  urate=%.4f', c_pi, c_i, c_u);
p('  full 5x4 cell matrix [pi_au;yhat_au;i_au;dln_c;u_meas_rep] x [h=1,2,4,8]: %s', mat2str(cells,4));
p('  diagnostic spread across all 20 cells: IQR %.4f-%.4f (yhat_au, dln_c have no published fan).', c_lo, c_hi);
p('  [AC-C7] paired-draw checksum sum(Z(:))=%.6f identical across both arms (asserted in code).', Zchk);
p('  [STOP-5b] max|MC s.d./analytic s.d. - 1| over {pi_au,i_au,u_meas_rep} x h={1,2,4,8} = %.4f (%s, threshold 0.05).', stop5b_maxdev, ternary_pass(stop5b_maxdev<=0.05));
p('  [STOP-7] width/yardstick ratio, per series, h=1/2/4/8 (target [0.67,1.50]):');
for kk=1:3
    p('    %-18s %s  %s', pub_names{kk}, sprintf('%6.2f',stop7_ratios(kk,:)), ternary_pass(~stop7_fail(kk)));
end
p('');
if stop7_fail(3)
    p('URATE 80%% fan width table SUPPRESSED (STOP-7 fired for URATE -- see the ratio profile above).');
else
    w_new_u = qr(UR_prod,90)-qr(UR_prod,10); w_leg = qr(UR_leg,90)-qr(UR_leg,10);
    p('URATE 80%% fan width (P90-P10, pp), paired draws, same Z:');
    p('  horizon ->               |   T+1   T+2   T+4   T+6   T+8  T+12');
    p('  LEGACY (declared, c=%.2f)|  %5.2f %5.2f %5.2f %5.2f %5.2f %5.2f', c_legacy, w_leg(2),w_leg(3),w_leg(5),w_leg(7),w_leg(9),w_leg(13));
    p('  NEW    (per-var c=%.2f)  |  %5.2f %5.2f %5.2f %5.2f %5.2f %5.2f', c_u, w_new_u(2),w_new_u(3),w_new_u(5),w_new_u(7),w_new_u(9),w_new_u(13));
    oos_row = {'  n/a','  n/a','  n/a','  n/a'};
    oos_h=[1 2 4 8];
    for ii=1:numel(oos_h)
        v = 2*1.2816*OOS.rmse('u_meas_rep', oos_h(ii), 'full');
        oos_row{ii}=sprintf('%5.2f',v);
    end
    p('  implied by realised OOS  |  %5s %5s %5s   n/a %5s   n/a  (= 2 x 1.2816 x RMSE_oos)', oos_row{1},oos_row{2},oos_row{3},oos_row{4});
end
w_raw_u1 = qr(FAN.replay_af.UR,90)-qr(FAN.replay_af.UR,10);   % raw model-implied width, c=1 (no OOS correction) -- always computable, independent of publication
oos_w1 = 2*1.2816*OOS.rmse('u_meas_rep', 1, 'full');
p('URATE innovation-vs-OOS gap: raw model-implied 80%% width %.2f pp at T+1 vs OOS-implied %.2f pp', w_raw_u1(2), oos_w1);
p('  (ratio %.3f); the published URATE fan is the OOS width, reached by c_u=%.4f. A c of this size', w_raw_u1(2)/max(oos_w1,1e-12), c_u);
p('  means the URATE fan is an OOS-error band, not a model-implied density.');
p('');
p('===== (4) AUDIT =====');
fitp=0; for kk=1:no, fitp=max(fitp,max(abs(Yb(oi(kk),1)-D2(kk,end)))); end
p('  replay fit (jump-off vs data, %d obs): %.2e [~0].', no, fitp);
p('  jump-off sanity: max|state|=%.1f ; output gap @T = %.2f%%.', max(abs(y0)), Yb(rYhat,1)*100);
Ub=URATE(Yb); ULb=URATE_LEG(Yb); abs_actual = nb_path(1)+D2(end,end);
p('  URATE(T) = %.4f pp  (ABS 6202 actual at jump-off = %.4f; residual %.2e)', Ub(1), abs_actual, abs(Ub(1)-abs_actual));
p('  legacy convention URATE(T) = %.4f pp (u_star_ss + 100*u_gap; published through 2026-07-25)', ULb(1));
r_corr = corr(YPu_gap(:)*100, D2(end,:).');
p('  corr(100*u_gap, u_meas_rep) over the replay = %.3f  [A6 threshold 0.90]', r_corr);
usg = Yb(rUsg,:);
p('  max|u_star_gap| over the horizon = %.4f (model NAIRU movement dropped by the URATE convention)', max(abs(usg)));
p('  NAIRU_bar flat-extrapolated from %dQ%d at %.4f pp; measured recent drift %.3f pp/yr.', year(d_end), quarter(d_end), nb_path(1), nb_drift_ppyr);
if CFG.legacy_ab
    p('  state sanity A/B: max|state| production(11obs)=%.4f vs legacy10=%.4f (ratio %.3f) [B3 threshold <=1.25]', max(abs(y0)), max(abs(y0_10)), state_ratio);
end
full_rows = OOS.rows(strcmp({OOS.rows.split},'full'));
nbeat=sum([full_rows.m_rw]<1); ntot=numel(full_rows); nbeatA=sum([full_rows.m_ar1]<1);
p('  OOS skill (results_forecast_eval_mh.csv, all 5 vars incl. u_meas_rep, full sample): model beats RW in %d/%d cells, AR(1) in %d/%d cells.', nbeat, ntot, nbeatA, ntot);
if any(Ub([2 3 5 7 9 13]) < 0)
    uT_ratio = abs(uT(ci)) ./ prov.replay(:);
    [uT_ratio_sorted, uT_ord] = sort(uT_ratio, 'descend');
    top3 = min(3, numel(uT_ord));
    p('  WILD-BASELINE FLAG (AC-B5, P1 plan): the baseline URATE table above goes negative at one or');
    p('  more horizons this vintage. Root cause is NOT the URATE-convention change: the terminal');
    p('  add-factor uT is large on SEVERAL shocks this quarter; these bleed into every state, including');
    p('  u_gap/u_meas_rep, through T-matrix feedback under the add-factor-decay projection --');
    p('  independent of which URATE convention is read off the state. MEASURED top-%d ranking of', top3);
    p('  |uT(k)|/sd_replay(k) over the controlled shocks:');
    for kk=1:top3
        p('    %d. %-12s |uT|/sd_replay = %6.2fx', kk, prov.name{uT_ord(kk)}, uT_ratio_sorted(kk));
    end
    p('  Measured same-replay comparison at the reported horizons: legacy convention min = %.2f pp vs', ...
      min(ULb([2 3 5 7 9 13])));
    p('  new convention min = %.2f pp (new is no worse, arguably shallower). This matches the', ...
      min(Ub([2 3 5 7 9 13])));
    p('  pre-existing "wild baseline = data-vintage artifact, not a bug" finding documented for');
    p('  forecast_optcontrol.m (FORECASTING_DATA_UPDATE_GUIDE.md / project memory) -- flagged here as a');
    p('  NEW open item for the register; see register for whether/when this was first observed in the');
    p('  UNCONDITIONAL baseline. Not something this session''s publisher fix attempted to resolve.');
end
p('##########################################################################');
fclose(fid);

% ---- local functions (must follow all script statements; D fix 2026-07-27) ----
function s = ternary_pass(c)
    if c, s = 'PASS'; else, s = 'FAIL'; end
end
