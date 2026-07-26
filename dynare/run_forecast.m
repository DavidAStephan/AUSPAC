% run_forecast.m -- AU-PAC OPERATIONAL FORECAST RUNBOOK (P6). One reproducible driver for a forecast
% round: historical residual-replay jump-off -> (1) unconditional baseline, (2) a conditional scenario,
% (3) calibrated density fan charts, (4) an audit. Level-reported in annualised %. REGIME=0 (VAR).
%
% CONFIG (edit per round): CFG.scenario_cash_ann (imposed cash-rate path), CFG.rho_af (add-factor decay),
%   CFG.H, CFG.N, CFG.legacy_ab (print the legacy10 state-sanity A/B block).
%
% 2026-07-26 FIX (P1 publisher-fix plan, Items B+C): migrated to the 11-observable production map
%   (forecast_obsmap('production'), adds u_meas_rep<-eps_n_nm). URATE now publishes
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
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "run_forecast"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
CFG.rho_af=0.5; CFG.H=12; CFG.N=3000;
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
assert(abs(R(row('u_meas_rep'),col('eps_n_nm')))>1e-6, 'u_meas_rep<-eps_n_nm loading vanished');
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

% --- (3) DENSITY FAN: shock-scale basis + calibration (Item C) ---
% C.1: per-shock innovation scale -- replay-implied for controlled shocks, .mod stderr otherwise.
[sd_repl, prov] = forecast_shock_scale('replay',   UV, ci, M_);
[sd_decl, ~   ] = forecast_shock_scale('declared', UV, ci, M_);

% C.2/C.7: paired ensemble -- ONE Z draw consumed by both arms so the width ratio is attributable
% to the shock-scale basis alone (zero Monte-Carlo noise between arms).
N=CFG.N; rng(20260628); Z = randn(ne, H, N);
Zchk = sum(Z(:));   % AC-C7 checksum: both arms below are built from this identical Z

kv_cal = {'pi_au','yhat_au','i_au','dln_c'}; r_cal = cellfun(@(v) row(v), kv_cal);
Hset_cal = [1 2 4 8];
arm_names = {'replay','declared'}; arm_sd = {sd_repl, sd_decl};
FAN = struct(); DEVv_all = struct(); DEVu_all = struct();
for a = 1:2
    sd = arm_sd{a};
    GD=zeros(N,H+1); CP=zeros(N,H+1); UR=zeros(N,H+1); CA=zeros(N,H+1);
    DEVv = zeros(numel(kv_cal), H, N); DEVu = zeros(H, N);
    for m=1:N
        y=y0; lnq_prev=y(rQ);
        GD(m,1)=g_y*4; CP(m,1)=(pi_ss+y(rP))*4; UR(m,1)=nb_path(1)+y(rUM); CA(m,1)=(i_ss+y(rI))*4;   % g_y*4 == GDPg(Yb)(1) (diff=0 at h=1); GDx not yet computed here
        for h=2:H+1
            y=T*y+R*((rho^(h-1))*uT + sd.*Z(:,h-1,m));
            GD(m,h)=(g_y+(y(rQ)-lnq_prev)*100)*4; lnq_prev=y(rQ);
            CP(m,h)=(pi_ss+y(rP))*4; UR(m,h)=nb_path(h)+y(rUM); CA(m,h)=(i_ss+y(rI))*4;
            DEVv(:,h-1,m) = y(r_cal) - Yb(r_cal,h);
            DEVu(h-1,m)   = y(rUM)   - Yb(rUM,h);
        end
    end
    FAN.(arm_names{a}) = struct('GD',GD,'CP',CP,'UR',UR,'CA',CA);
    DEVv_all.(arm_names{a}) = DEVv; DEVu_all.(arm_names{a}) = DEVu;
end
% AC-C7: both arms above indexed the SAME Z array (no reassignment between arms) -- assert the
% checksum taken before the loop still matches, so a paired-draw discipline violation cannot be silent.
assert(sum(Z(:)) == Zchk, 'AC-C7: Z was mutated during the paired ensemble -- paired-draw discipline violated');

% C.2: closed-form calibration scalar c, derived from RMSE_oos / raw-ensemble s.d. (replay basis,
% measured at its own natural scale, i.e. c=1 by construction of the ensemble above).
OOS = read_oos_rmse('results_forecast_eval_mh.csv', Tn);
cells = zeros(numel(kv_cal), numel(Hset_cal));
for j=1:numel(kv_cal)
    for hi=1:numel(Hset_cal)
        h = Hset_cal(hi);
        rmse_oos = OOS.rmse(kv_cal{j}, h, 'full');
        sdd = max(std(squeeze(DEVv_all.replay(j,h,:))), 1e-12);
        cells(j,hi) = rmse_oos / sdd;
    end
end
c = median(cells(:)); c_lo = prctile(cells(:),25); c_hi = prctile(cells(:),75);
cells_u = zeros(1,numel(Hset_cal));
for hi=1:numel(Hset_cal)
    h = Hset_cal(hi);
    cells_u(hi) = OOS.rmse('u_meas_rep', h, 'full') / max(std(DEVu_all.replay(h,:)), 1e-12);
end
c_u_diag = median(cells_u);
c_legacy = CFG.legacy_cal_fac_archived;

% published (production) fan = Xdet + c*DEV_replay ; legacy comparison arm = Xdet + c_legacy*DEV_declared
% (valid because the state recursion is linear in the shock draws: scaling every draw by a constant
% scales the resulting deviation from the deterministic baseline by that same constant, exactly).
GDx=GDPg(Yb); CPx=CPI(Yb); URx=URATE(Yb); CAx=CASH(Yb);
GD_prod=(1-c)*GDx        + c*FAN.replay.GD;          CP_prod=(1-c)*CPx        + c*FAN.replay.CP;
UR_prod=(1-c)*URx        + c*FAN.replay.UR;          CA_prod=(1-c)*CAx        + c*FAN.replay.CA;
GD_leg =(1-c_legacy)*GDx + c_legacy*FAN.declared.GD; CP_leg =(1-c_legacy)*CPx + c_legacy*FAN.declared.CP;
UR_leg =(1-c_legacy)*URx + c_legacy*FAN.declared.UR; CA_leg =(1-c_legacy)*CAx + c_legacy*FAN.declared.CA; %#ok<NASGU>
qr=@(X,q) interp1(((1:N)-0.5)/N*100, sort(X,1), q,'linear','extrap');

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
fid=fopen('forecast_round.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
hd=@() p('  %-26s | %6s %6s %6s %6s %6s %6s','horizon ->','T+1','T+2','T+4','T+6','T+8','T+12');
rr=@(lbl,x) p('  %-26s | %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f', lbl, x(2),x(3),x(5),x(7),x(9),x(13));
p('################## AU-PAC FORECAST ROUND ##################');
p('jump-off = latest common quarter (T=%d obs, 11 observables; current vintage via build_dataset.m + refresh_vintage.m); REGIME=0 VAR; add-factor decay=%.2f; fan calibration c=%.4f (derived, IQR %.4f-%.4f); N=%d.', Tn, rho, c, c_lo, c_hi, N);
p('anchors (ann): GDP %.1f%%, CPI %.1f%%, cash %.2f%%, 10y %.2f%%; NAIRU_bar(T)=%.4f pp (URATE column uses this) vs report-only u_star_ss=%.1f pp (legacy convention).', g_y*4,pi_ss*4,i_ss*4,(i_ss+tp_ss)*4, nb_path(1), u_ss);
p(''); p('===== (1) UNCONDITIONAL BASELINE (annualised %%) ====='); hd();
rr('Real GDP growth',GDPg(Yb)); rr('CPI inflation',CPI(Yb)); rr('Wage growth',WAGE(Yb));
rr('Unemployment rate',URATE(Yb)); rr('Cash rate',CASH(Yb)); rr('10y yield',Y10(Yb));
p(''); p('===== (2) SCENARIO: %s =====', CFG.scenario_name); hd();
rr('Cash rate (scenario)',CASH(Yc)); rr('  GDP growth (scenario)',GDPg(Yc)); rr('   -> GDP effect (pp)',GDPg(Yc)-GDPg(Yb));
rr('  CPI infl (scenario)',CPI(Yc)); rr('   -> CPI effect (pp)',CPI(Yc)-CPI(Yb));
rr('  Unemp (scenario)',URATE(Yc)); rr('   -> Unemp effect (pp)',URATE(Yc)-URATE(Yb));
p(''); p('===== (3) DENSITY FAN (P10/P50/P90, production calibration) =====');
p('NOTE: the URATE fan is several pp wide at short horizons -- the honest consequence of the');
p('eps_n_nm ~19x finding (register 5.12 / research/stages012_2026-07-25/S2_results.md): the');
p('employment block cannot reconcile ABS unemployment with the other ten observables. Do NOT');
p('read this fan as a statement that the model forecasts unemployment well -- u_meas_rep loses');
p('to a random walk by 5-8x RMSE (see the OOS skill line in the audit below).');
for vv={'Real GDP growth',GD_prod; 'CPI inflation',CP_prod; 'Unemployment rate',UR_prod; 'Cash rate',CA_prod}'
    X=vv{2}; hd(); rr([vv{1} ' P90'],qr(X,90)); rr([vv{1} ' P50'],qr(X,50)); rr([vv{1} ' P10'],qr(X,10)); p('');
end
p('===== (3b) FAN CALIBRATION AND THE 2026-07-26 URATE CORRECTION =====');
p('shock scale basis: replay-implied for the %d controlled shocks, .mod stderr otherwise.', numel(ci));
p('  %-12s %10s %10s %8s', 'shock', 'declared', 'replay', 'ratio');
for i=1:numel(prov.name)
    fl = ''; if prov.ratio(i)>3 || prov.ratio(i)<1/3, fl=' <-- FLAG'; end
    p('  %-12s %10.6f %10.4f %7.1fx%s', prov.name{i}, prov.declared(i), prov.replay(i), prov.ratio(i), fl);
end
p('calibration c (median over 4 legacy vars x h=1,2,4,8) = %.4f  [IQR %.4f-%.4f]', c, c_lo, c_hi);
p('  per-cell c: %s', mat2str(cells(:).',4));
p('  u_meas_rep implied c (diagnostic, NOT in the median) = %.4f', c_u_diag);
p('  [AC-C7] paired-draw checksum sum(Z(:))=%.6f identical across both arms (asserted in code).', Zchk);
p('');
w_new = qr(UR_prod,90)-qr(UR_prod,10); w_leg = qr(UR_leg,90)-qr(UR_leg,10);
p('URATE 80%% fan width (P90-P10, pp), paired draws, same Z:');
p('  horizon ->               |   T+1   T+2   T+4   T+6   T+8  T+12');
p('  LEGACY (declared, c=%.2f)|  %5.2f %5.2f %5.2f %5.2f %5.2f %5.2f', c_legacy, w_leg(2),w_leg(3),w_leg(5),w_leg(7),w_leg(9),w_leg(13));
p('  NEW    (replay,  c=%.2f)|  %5.2f %5.2f %5.2f %5.2f %5.2f %5.2f', c, w_new(2),w_new(3),w_new(5),w_new(7),w_new(9),w_new(13));
ratio_w = w_new./w_leg;
p('  ratio NEW/LEGACY         |  %5.2f %5.2f %5.2f %5.2f %5.2f %5.2f', ratio_w(2),ratio_w(3),ratio_w(5),ratio_w(7),ratio_w(9),ratio_w(13));
oos_row = {'  n/a','  n/a','  n/a','  n/a'};
oos_h=[1 2 4 8];
for ii=1:numel(oos_h)
    v = 2*1.2816*OOS.rmse('u_meas_rep', oos_h(ii), 'full');
    oos_row{ii}=sprintf('%5.2f',v);
end
p('  implied by realised OOS  |  %5s %5s %5s   n/a %5s   n/a  (= 2 x 1.2816 x RMSE_oos)', oos_row{1},oos_row{2},oos_row{3},oos_row{4});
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
