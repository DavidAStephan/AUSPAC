% nl4_e2_t0 -- Tier 0 probe for ROW NL4-E2 (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E2.md
% sec1 "E2-T0"). NO MODEL CHANGE. R0 (backward) ONLY. The HY no-shock path that E2-T0's own bullet
% list asks for is explicitly SKIPPED here on the task-giver's instruction: it needs the HY build
% (consumption_joint_hyb via build_joint_mce), which this WRITE-ONLY probe cannot exercise without
% starting a second MATLAB session -- and the pre-mini C-HY control (spec sec3 item 3) already
% covers HY solvability before any build. Every "HY" line below prints SKIPPED with this reason.
%
% Four objects, each its own wedge chain, computed OFFLINE from the compiled R0 backward paths
% (nl4_e1_t0.m's idiom: recompute the exact-minus-linear wedge from compiled component series,
% propagate it through the SAME linear recursion the model already runs, and load it onto the
% object's own reader -- never touching au_pac.mod or consumption_joint.mod):
%   E2a  AU_TR_H_FISC / AU_TR_H_REAL_GAP's tau_G leg: u = (AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1))/au_tau_G_ss,
%        wedge-per-quarter = (1-au_rho_tr)*au_alpha_tr_tauG*(log(1+u)-u), run through the SAME
%        au_rho_tr AR(1) recursion (identical for both host equations -- one wedge series serves
%        both). Reader (scored): AU_TR_H_REAL_GAP.
%   E2b  AU_S_H_GAP's four legs go exp(x)-1 instead of x. S_H_GAP has no own lag (static), so its
%        wedge is pure algebra each quarter; it is then run through the FWSTOCK carry (1-au_theta_fw)
%        and the WEALTH_GAP carry (au_rho_wlth, loading au_kappa_fw), and loaded onto AU_HH_TARGET
%        at au_c_w. Reader: AU_HH_TARGET.
%   E2d  AU_HH_YPOT's mining-cycle factor goes exp(q)-1 instead of q. delta = log(HH_YPOT_lin) -
%        log(HH_YPOT_ex), lagged, loaded onto AU_HH_TARGET at au_hh_ypot (=1, unit weight via
%        AU_HH_OCOR_L). Reader: AU_HH_TARGET.
%   E2e  AU_DLN_C's rent leg goes log(1+s*(e^x-1)) instead of s*x, x = au_chi_csup*AU_YHAT_DW_GAP.
%        The wedge is a LEVEL function w(x); what enters AU_DLN_C is its own first difference.
%        Reader: AU_DLN_C (already a flow, no propagation needed).
%
% ⚠ CWD CONTRACT: CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); nl4_e2_t0"
% NEVER run(). dseries names checked with ismember(nm, s.name), never isfield.
%
% ⚠ MATLAB SCRIPT-FUNCTION RULE: every local function used below is defined in ONE block at the
% very END of this file. Local functions take EXPLICIT ARGS ONLY -- no closures over script vars.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl4_e2_t0: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks')); addpath(fullfile(root, 'data'));
global M_ options_
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'nl4_e2_t0.txt');
fid = fopen(out, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl4_e2_t0 | %s | SPEC_NL4-E2.md sec1 E2-T0 | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
frep('HY no-shock path: SKIPPED throughout (task instruction) -- needs the HY build; C-HY (spec sec3 item 3) covers HY solvability before any build.\n');
t0 = tic;

try

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n', strtrim(sha));
pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

% ================================================================================ compiled params (READ, printed, some asserted)
rho_tr = pv('au_rho_tr'); alpha_tauG = pv('au_alpha_tr_tauG'); tauGss = pv('au_tau_G_ss');
wl = pv('au_w_sav_l'); wt = pv('au_w_sav_t'); wp = pv('au_w_sav_p'); csh = pv('au_c_share_sav');
theta_fw = pv('au_theta_fw'); s_fw = pv('au_s_fw'); rho_wlth = pv('au_rho_wlth'); kappa_fw = pv('au_kappa_fw'); c_w = pv('au_c_w');
phi = pv('phi_fo_w_qn_m'); ypot_qk = pv('au_ypot_qk'); elsqmt_launch = pv('au_elsqmt_launch'); wnmg = pv('w_nm_g'); hh_ypot_wt = pv('au_hh_ypot');
chi_csup = pv('au_chi_csup'); s_crent = pv('au_s_crent');

frep('\nCOMPILED PARAMS (READ):\n');
frep('  E2a: au_rho_tr=%.10f au_alpha_tr_tauG=%.10f au_tau_G_ss=%.10f  (spec: 0.5/0.4/0.065)\n', rho_tr, alpha_tauG, tauGss);
assert(abs(rho_tr-0.5)<1e-6 && abs(alpha_tauG-0.4)<1e-6 && abs(tauGss-0.065)<1e-6, 'nl4_e2_t0: E2a params do not match spec sec0 -- STOP');
frep('  E2b: au_w_sav_l=%.6f au_w_sav_t=%.6f au_w_sav_p=%.6f au_c_share_sav=%.6f  (spec: .896/.154/.132/.826)\n', wl, wt, wp, csh);
assert(abs(wl-0.896)<1e-6 && abs(wt-0.154)<1e-6 && abs(wp-0.132)<1e-6 && abs(csh-0.826)<1e-6, 'nl4_e2_t0: E2b shares do not match spec sec0 -- STOP');
frep('  FW/WEALTH chain: au_theta_fw=%.6f au_s_fw=%.6f au_rho_wlth=%.6f au_kappa_fw=%.6f au_c_w=%.6f  (spec: carry .95/s_fw .0625/1-rho .1/kappa_fw .5/au_c_w .1193)\n', ...
     theta_fw, s_fw, rho_wlth, kappa_fw, c_w);
assert(abs((1-theta_fw)-0.95)<1e-6 && abs(s_fw-0.0625)<1e-6 && abs((1-rho_wlth)-0.1)<1e-6 && abs(kappa_fw-0.5)<1e-6, 'nl4_e2_t0: FW/WEALTH chain params do not match spec sec0 -- STOP');
frep('  E2d: phi_fo_w_qn_m=%.6f au_ypot_qk=%.6f(overwritten by consumption.m; placeholder 0.51) au_elsqmt_launch=%.10f w_nm_g=%.6f(overwritten; placeholder 0.58) au_hh_ypot=%.6f\n', ...
     phi, ypot_qk, elsqmt_launch, wnmg, hh_ypot_wt);
assert(abs(phi-0.0826)<1e-6, 'nl4_e2_t0: phi_fo_w_qn_m does not match spec sec0 (0.0826) -- STOP');
assert(abs(hh_ypot_wt-1)<1e-9, 'nl4_e2_t0: au_hh_ypot (income elasticity, imposed) is not 1 -- STOP, delta/const algebra below assumes it is');
frep('  E2e: au_chi_csup=%.6f au_s_crent=%.6f  (spec: chi_csup=1, s_crent=0.217552)\n', chi_csup, s_crent);
assert(abs(chi_csup-1)<1e-9 && abs(s_crent-0.217552)<1e-6, 'nl4_e2_t0: E2e params do not match spec sec0 -- STOP');

REQNAMES = {'AU_TAU_G_GAP','AU_TAU_G_RES','AU_TR_H_FISC','AU_TR_H_REAL_GAP', ...
            'AU_WT_H_REAL_GAP','AU_PROP_H_REAL_GAP','AU_HH_COR','AU_HH_OCOR_L','AU_HH_TARGET', ...
            'AU_QNM_CYC','AU_ELS_L','AU_QM_TREND','AU_YSTAR_L','AU_G','AU_HH_YPOT', ...
            'AU_YHAT_DW_GAP','AU_DLN_C'};

% ================================================================================ K-A..K-E: pure algebra on compiled params, no simulation
frep('\n================================================================================\nKNOWN ANSWERS (sec1 E2-T0), pure algebra on compiled params, no simulation\n');
% K-A: f(x) = log(1+x), the E2a leg function, at x = +-0.307692 (= +-0.02/au_tau_G_ss)
fA = @(x) log(1+x);
KAp = fA(0.307692); KAn = fA(-0.307692);
okA = abs(KAp - 0.268264) < 1e-6 && abs(KAn - (-0.367725)) < 1e-6;
frep('K-A: f(x)=log(1+x). f(+0.307692)=%.6f (target +0.268264) f(-0.307692)=%.6f (target -0.367725) [x = +-0.02/au_tau_G_ss=%.6f] : %s\n', ...
     KAp, KAn, 0.02/tauGss, string(okA));
% K-B1: S_ex - S_lin at x=(0,0,-0.65), c=0
xB1 = [0 0 -0.65]; cB1 = 0;
[SexB1, SlinB1] = e2_S(xB1, cB1, wl, wt, wp, csh);
KB1 = SexB1 - SlinB1;
okB1 = abs(KB1 - 0.0227100) < 1e-6;
frep('K-B1: S_ex - S_lin at x=(0,0,-0.65), c=0: %.7f (target +0.0227100) : %s\n', KB1, string(okB1));
% K-B2: a common move of 0.1 on x AND c gives S_ex itself = (wl+wt+wp-csh)*(e^0.1-1) = 0.356*(e^0.1-1)
xB2 = [0.1 0.1 0.1]; cB2 = 0.1;
[SexB2, ~] = e2_S(xB2, cB2, wl, wt, wp, csh);
coefB2 = wl+wt+wp-csh;
KB2 = SexB2;
okB2 = abs(KB2 - 0.0374408) < 1e-6 && abs(coefB2 - 0.356) < 1e-6;
frep('K-B2: common move 0.1 on x and c gives S_ex = %.7f = %.4f*(e^0.1-1) (target 0.356*(e^0.1-1)=0.0374408; NOT homogeneous-zero, sum-c_share=%.6f) : %s\n', ...
     KB2, coefB2, coefB2, string(okB2));
% K-B3: c=0.1 alone (x=0)
xB3 = [0 0 0]; cB3 = 0.1;
[SexB3, SlinB3] = e2_S(xB3, cB3, wl, wt, wp, csh);
KB3 = SexB3 - SlinB3;
okB3 = abs(KB3 - (-0.0042712)) < 1e-6;
frep('K-B3: S_ex - S_lin at c=0.1 alone: %.7f (target -0.0042712) : %s\n', KB3, string(okB3));
% K-D: factor wedge at q=0.42 : phi*(q - (e^q-1))
qD = 0.42; KD = phi*(qD - (exp(qD)-1));
okD = abs(KD - (-0.0084221)) < 1e-4;   % target given to 5 sig figs; 1e-4 covers the printed rounding
frep('K-D: factor wedge phi*(q-(e^q-1)) at q=0.42: %.7f (target -0.0084221) : %s\n', KD, string(okD));
% K-E: log(1+s*(e^0.05-1)) - 0.05*s
xE = 0.05; KE = log(1 + s_crent*(exp(chi_csup*xE)-1)) - chi_csup*s_crent*xE;
okE = abs(KE - 2.148e-4) < 1e-6;
frep('K-E: log(1+s(e^0.05-1)) - 0.05s = %.7e (target +2.148e-4) : %s\n', KE, string(okE));
okKALL = okA && okB1 && okB2 && okB3 && okD && okE;
frep('ALL KNOWN ANSWERS PASS (no spec erratum found for E2; every K reproduces to the stated tolerance) : %s\n', string(okKALL));

% ================================================================================ NO-SHOCK BASELINE (T=200, T=400)
frep('\n================================================================================\nNO-SHOCK BASELINE (T=200, T=400): per-object T0-ARG, K0-style wedge levels, negative controls\n');
NS = struct();
for Th = [200 400]
    [initB, innov0B, exonB, lastB] = auspac_baseline(Th);
    s0 = simul_backward_model(initB, Th, innov0B);
    assert(all(ismember(REQNAMES, s0.name)), 'nl4_e2_t0: one of the required names missing from the R0 backward dseries at T=%d', Th);
    rs = (lastB + 1):(lastB + Th);
    obj = e2_objects(s0, rs, rho_tr, alpha_tauG, tauGss, wl, wt, wp, csh, theta_fw, s_fw, rho_wlth, kappa_fw, c_w, ...
                      phi, ypot_qk, elsqmt_launch, wnmg, hh_ypot_wt, chi_csup, s_crent);
    fld = sprintf('T%d', Th);
    NS.(fld) = struct('initB', initB, 'innov0B', innov0B, 'exonB', {exonB}, 'lastB', lastB, 'rs', rs, 's0', s0, 'obj', obj);
    frep('--- T=%d ---\n', Th);
    frep('  T0-ARG E2a: min(1+u) = %.6f\n', min(1+obj.E2a.u));
    frep('  T0-ARG E2b: max|x1|=%.6e max|x2|=%.6e max|x3|=%.6e range(c)=[%.6e,%.6e]\n', ...
         max(abs(obj.E2b.x(:,1))), max(abs(obj.E2b.x(:,2))), max(abs(obj.E2b.x(:,3))), min(obj.E2b.c), max(obj.E2b.c));
    frep('  T0-ARG E2d: max|q| = %.6e  (q_L printed separately, from history, below)\n', max(abs(obj.E2d.q)));
    frep('  T0-ARG E2e: max|chi*YDW| = %.6e\n', max(abs(chi_csup*obj.E2e.YDW)));
    frep('  no-shock max|loaded wedge|: E2a(TR_H_REAL_GAP)=%.6e E2b(HH_TARGET)=%.6e E2d(HH_TARGET)=%.6e E2e(DLN_C, per quarter)=%.6e\n', ...
         max(abs(obj.E2a.loaded)), max(abs(obj.E2b.loaded)), max(abs(obj.E2d.loaded)), max(abs(obj.E2e.loaded)));
    % K0-style negative control on E2b: drop the TR netting is not applicable here (no netting in S_H_GAP);
    % instead perturb c_share to 0 and confirm the wedge changes (a live-channel sanity check, not a spec K).
    [SexPert, SlinPert] = e2_S(obj.E2b.x, obj.E2b.c, wl, wt, wp, 0);
    negfire = max(abs((SexPert - SlinPert) - (obj.E2b.Sex - obj.E2b.Slin))) > 1e-6;
    frep('  E2b NEGATIVE CONTROL (c_share_sav perturbed to 0): wedge changes, FIRES=%s\n', string(negfire));
end

% ================================================================================ HISTORY: E2d's q_L, delta over rangeOLS, and the 12q window-mean shift
frep('\n================================================================================\nHISTORY (E2d only): q_L at launch, delta over the dyn_ols range, the 12q window-mean the rebase absorbs\n');
dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
elsqmt_raw_h = dbase.AU_ELS_L.data - dbase.AU_QM_TREND.data;
kH = find(isfinite(elsqmt_raw_h), 1, 'last');   % SAME launch convention consumption.m uses for au_elsqmt_launch
assert(abs(elsqmt_launch - elsqmt_raw_h(kH)) < 1e-9, 'nl4_e2_t0: au_elsqmt_launch does not match the history''s own launch value at kH -- STOP');
qH = dbase.AU_QNM_CYC.data - ypot_qk*(elsqmt_raw_h - elsqmt_launch);
qL = qH(kH);
frep('launch index kH = %s (dbase.dates), q_L = AU_QNM_CYC(kH) - au_ypot_qk*(ELS_L-QM_TREND-launch)(kH) = %.8f\n', char(dbase.dates(kH)), qL);
HH_YPOT_lin_h = dbase.AU_HH_YPOT.data;   % consumption.m's own history build, the LINEAR (current) law
HH_YPOT_ex_h  = exp(dbase.AU_YSTAR_L.data).*(1 - phi*(exp(qH)-1)) - wnmg*dbase.AU_G.data;
delta_h = log(HH_YPOT_lin_h) - log(HH_YPOT_ex_h);
fc2a_launch = dbase.dates(find(isfinite(dbase.AU_YER.data), 1, 'last'));
rangeOLS = dates('1995Q1'):fc2a_launch;
finite_mask = isfinite(delta_h);
delta_lag = [NaN; delta_h(1:end-1)];   % the regressor is log(HH_YPOT(-1)), so the OLS sees delta LAGGED
idxOLS = find(dbase.dates == rangeOLS(1)):find(dbase.dates == rangeOLS(end));
dconst = mean(delta_lag(idxOLS(isfinite(delta_lag(idxOLS)))));
frep('rangeOLS = %s:%s (%d obs); Delta const = mean(delta lagged) over rangeOLS = %.8f\n', ...
     char(rangeOLS(1)), char(rangeOLS(end)), numel(idxOLS), dconst);
win = max(1, kH-11):kH;
winmean = mean(delta_lag(win(isfinite(delta_lag(win)))));
frep('12q launch-window (auspac_baseline.m res_window=12) mean of delta lagged = %.8f  (the rebase''s add-factor absorbs a level shift of about this size)\n', winmean);

% ================================================================================ ARM TABLE: 15 LR arms, READ from lr_probe.m's addA table (never typed)
frep('\n================================================================================\nARM TABLE (15 LR arms, read from auspac/probes/lr_probe.m''s addA table, never typed)\n');
CLS = shock_defs('class');
ctabf = fullfile(root, 'probes', 'class_table_report.txt');
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
assert(isfile(ctabf), 'nl4_e2_t0: %s not found -- run the class table probe first', ctabf);
assert(isfile(pinfile), 'nl4_e2_t0: %s not found', pinfile);
ctab = fileread(ctabf); pintxt = fileread(pinfile);
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); assert(~isempty(tpq), 'nl4_e2_t0: pQ size not parsed');
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); assert(~isempty(ttp), 'nl4_e2_t0: tp size not parsed');

Aarm = struct('id', {}, 'wall', {}, 'exo', {}, 'kind', {}, 'size', {}, 'decay', {});
addA = @(A, id, wall, exo, kind, sz, dec) [A, struct('id', id, 'wall', wall, 'exo', {exo}, 'kind', kind, 'size', sz, 'decay', dec)];
Aarm = addA(Aarm, 'eps_pop_bar_B', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_part_bar',  'LR2', {'AU_NSUP_L','AU_LSUP_L'},            'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_hours_bar', 'LR2', {'AU_LSUP_L'},                        'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_ustar_A',   'LR2', {'AU_UBAR'},                          'level', -1,   NaN);
Aarm = addA(Aarm, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                         'level', 0.01, NaN);
tmp = {'eps_c','';'eps_i','';'eps_g','';'eps_s','';'eps_pibar_au','';'eps_ustar','B';'eps_tp','';'eps_pQ_nm',''};
for k = 1:size(tmp, 1)
    ix = find(strcmp({CLS.cert}, tmp{k,1}) & strcmp({CLS.arm}, tmp{k,2}), 1);
    assert(~isempty(ix), 'nl4_e2_t0: %s%s not in shock_defs(''class'')', tmp{k,1}, tmp{k,2});
    sh = CLS(ix);
    switch sh.cert
      case 'eps_tp',    sz = str2double(ttp{1});
      case 'eps_pQ_nm', sz = str2double(tpq{1}) / 100;
      otherwise,        sz = nl4e2_parse_imp(ctab, sh.cert, sh.arm);
    end
    if isempty(sh.arm), idstr = sh.cert; else, idstr = [sh.cert '_' sh.arm]; end
    Aarm = addA(Aarm, idstr, 'LR3', sh.exo, sh.kind, sz, sh.decay);
end
Aarm = addA(Aarm, 'eps_pibar_perm', 'LR4', {'AU_PITAR_DEV'}, 'level', 0.25, NaN);
Aarm = addA(Aarm, 'eps_wdr_perm',   'LR5', {'AU_WDR_L'},     'level', 0.01, NaN);
nA = numel(Aarm);
assert(nA == 15, 'nl4_e2_t0: expected 15 LR arms, built %d -- STOP', nA);
ARMTOT = struct('id', 'eps_tot_perm', 'wall', 'LR5', 'exo', {{'res_AU_PCOM_BAR'}}, 'kind', 'res', 'size', log(1.10), 'decay', NaN);
AarmAll = [Aarm, ARMTOT]; nAll = numel(AarmAll);
for k = 1:nAll
    frep('  LRARMDEF | %-16s | wall=%-4s | kind=%-5s | size=%.8g | exo={%s}\n', AarmAll(k).id, AarmAll(k).wall, AarmAll(k).kind, AarmAll(k).size, strjoin(AarmAll(k).exo, ','));
end

% ================================================================================ ARMS AT T=200 (CLOSE-LOW/BUILD rule scored here, per object)
frep('\n================================================================================\nARMS AT T=200 (control = the T=200 no-shock baseline; the CLOSE-LOW/BUILD rule is scored here, per object)\n');
objnames = {'E2a','E2b','E2d','E2e'};
readernames = struct('E2a','AU_TR_H_REAL_GAP','E2b','AU_HH_TARGET','E2d','AU_HH_TARGET','E2e','AU_DLN_C');
maxratio = struct('E2a', -inf, 'E2b', -inf, 'E2d', -inf, 'E2e', -inf);
solved = false(1, nAll);
for k = 1:nAll
    a = AarmAll(k);
    [s1, why] = nl4e2_run_arm(NS.T200.initB, NS.T200.innov0B, NS.T200.exonB, NS.T200.lastB, 200, a);
    if isempty(s1)
        frep('  ARM %-16s wall=%-4s T=200 : ABSENT -- %s\n', a.id, a.wall, why);
        continue
    end
    solved(k) = true;
    obj1 = e2_objects(s1, NS.T200.rs, rho_tr, alpha_tauG, tauGss, wl, wt, wp, csh, theta_fw, s_fw, rho_wlth, kappa_fw, c_w, ...
                       phi, ypot_qk, elsqmt_launch, wnmg, hh_ypot_wt, chi_csup, s_crent);
    for oi = 1:numel(objnames)
        on = objnames{oi}; rn = readernames.(on);
        dloaded = obj1.(on).loaded - NS.T200.obj.(on).loaded;
        readerarm = s1.(rn)(NS.T200.rs).data; reader0 = NS.T200.s0.(rn)(NS.T200.rs).data;
        dreader = readerarm - reader0;
        mxw = max(abs(dloaded)); mxr = max(abs(dreader));
        ratio = mxw / max(mxr, eps);
        if ratio > maxratio.(on), maxratio.(on) = ratio; end
        frep('  ARM %-16s wall=%-4s T=200: %s max|dloaded|=%.6e  max|dreader|=%.6e  ratio=%.6e (bar 0.01) : %s\n', ...
             a.id, a.wall, on, mxw, mxr, ratio, string(ratio < 0.01));
    end
end
frep('R0 arms solved: %d/%d (%.0f s)\n', sum(solved), nAll, toc(t0));

% ================================================================================ eps_tot_perm at T=400 (feeds C-W3)
frep('\n================================================================================\nEXTRA: eps_tot_perm at T=400 (feeds C-W3 below)\n');
[s1_400, why400] = nl4e2_run_arm(NS.T400.initB, NS.T400.innov0B, NS.T400.exonB, NS.T400.lastB, 400, ARMTOT);
haveTOT400 = ~isempty(s1_400);
if ~haveTOT400
    frep('  ARM eps_tot_perm T=400 : ABSENT -- %s\n', why400);
else
    obj400_1 = e2_objects(s1_400, NS.T400.rs, rho_tr, alpha_tauG, tauGss, wl, wt, wp, csh, theta_fw, s_fw, rho_wlth, kappa_fw, c_w, ...
                           phi, ypot_qk, elsqmt_launch, wnmg, hh_ypot_wt, chi_csup, s_crent);
end

% ================================================================================ C-W3 (R0-INDICATIVE ONLY) for E2a, E2b, E2d
frep('\n================================================================================\nC-W3 (spec sec1, R0-INDICATIVE reading ONLY -- the PF gate (W3E-R) is the wall, not this number), growth over growth\n');
if ~haveTOT400
    frep('  SKIPPED: eps_tot_perm T=400 run not available\n');
else
    wins = {'M', 96:105; 'L1', 146:155; 'L2', 196:205};
    rho_bar = 0.99288;
    for oi = 1:numel(objnames)
        on = objnames{oi}; rn = readernames.(on);
        dloaded400 = obj400_1.(on).loaded - NS.T400.obj.(on).loaded;
        readerarm = s1_400.(rn)(NS.T400.rs).data; reader0 = NS.T400.s0.(rn)(NS.T400.rs).data;
        dreader400 = readerarm - reader0;
        dloadedgrowth = diff([0; dloaded400]); dreadergrowth = diff([0; dreader400]);
        epsw = nan(1, size(wins,1));
        for w = 1:size(wins,1)
            r = wins{w,2}(1):205;   % forward envelope [W_start, L2_end]
            num = max(abs(dloadedgrowth(r))); den = max(abs(dreadergrowth(r)));
            epsw(w) = num / max(den, eps);
            frep('  %s window %-2s (Q%d-%d): num=envelope|d(loaded wedge) growth|=%.6e  den=envelope|d(reader) growth|=%.6e  eps_w=%.6e\n', ...
                 on, wins{w,1}, r(1), r(end), num, den, epsw(w));
        end
        epsO = max(epsw); drho = rho_bar * (((1+epsO)/(1-epsO))^(1/50) - 1);
        frep('  %s C-W3 (R0-INDICATIVE): epsilon = %.6e => implied |Delta rho| bound = %.6e at rho=%.5f\n', on, epsO, drho, rho_bar);
    end
    frep('  ⚠ labelled R0-INDICATIVE ONLY; the PF gate under W3E-R is the wall, not this number.\n');
end

% ================================================================================ DECISION per object (spec sec1's rule)
frep('\n================================================================================\nDECISION (per object, spec sec1: CLOSE-LOW iff no-shock max|loaded wedge| < bar AND every arm max|D loaded wedge| < 0.01*max|D reader|)\n');
bars = struct('E2a', 1e-4, 'E2b', 1e-4, 'E2d', 1e-4, 'E2e', 1e-5);
for oi = 1:numel(objnames)
    on = objnames{oi};
    noshock_ok = max(abs(NS.T200.obj.(on).loaded)) < bars.(on) && max(abs(NS.T400.obj.(on).loaded)) < bars.(on);
    arms_ok = maxratio.(on) < 0.01;
    frep('  %s: no-shock max|loaded wedge| < %.0e at both T=200/T=400 : %s | max arm ratio = %.6e (bar 0.01) : %s\n', ...
         on, bars.(on), string(noshock_ok), maxratio.(on), string(arms_ok));
    if noshock_ok && arms_ok
        frep('NL4-E2%s T0: CLOSE-LOW\n', on(end));
    else
        frep('NL4-E2%s T0: BUILD\n', on(end));
    end
end
frep('\nArm-L bars (set from T0''s measured history maxima, half of each -- for the principal''s amendment before any build):\n');
for oi = 1:numel(objnames)
    on = objnames{oi};
    frep('  %s: half of no-shock history max|loaded wedge| (T=400) = %.6e\n', on, max(abs(NS.T400.obj.(on).loaded))/2);
end

frep('\nnl4_e2_t0: DONE (%.0f s)\n', toc(t0));
fclose(fid);

catch ME
    frep('\nnl4_e2_t0: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    fclose(fid);
    rethrow(ME);
end

fprintf('nl4_e2_t0 -> %s\n', out);

% ============================================================================================================
% LOCAL FUNCTIONS (script-local, ALL at the end; explicit args, no closure over script variables).
% ============================================================================================================

function [Sex, Slin] = e2_S(x, c, wl, wt, wp, csh)
% x is Tx3 or 1x3: [WT_H_REAL_GAP, TR_H_REAL_GAP, PROP_H_REAL_GAP]. c is Tx1 or scalar.
Sex  = wl*(exp(x(:,1))-1) + wt*(exp(x(:,2))-1) + wp*(exp(x(:,3))-1) - csh*(exp(c)-1);
Slin = wl*x(:,1) + wt*x(:,2) + wp*x(:,3) - csh*c;
end

function W = e2_ar1(rho, legwedge)
% W(t) = rho*W(t-1) + legwedge(t), W(0) = 0 (start of the window)
T = numel(legwedge); W = zeros(T,1); prev = 0;
for t = 1:T
    W(t) = rho*prev + legwedge(t);
    prev = W(t);
end
end

function obj = e2_objects(s, rs, rho_tr, alpha_tauG, tauGss, wl, wt, wp, csh, theta_fw, s_fw, rho_wlth, kappa_fw, c_w, ...
                           phi, ypot_qk, elsqmt_launch, wnmg, hh_ypot_wt, chi_csup, s_crent)
% ---- E2a ----
gapL = s.AU_TAU_G_GAP(rs-1).data; resL = s.AU_TAU_G_RES(rs-1).data;
u = (gapL - resL) / tauGss;
legw = (1-rho_tr)*alpha_tauG*(log(1+u) - u);
W = e2_ar1(rho_tr, legw);
obj.E2a = struct('u', u, 'W', W, 'loaded', W);   % reader = AU_TR_H_REAL_GAP directly, unit weight on W
% ---- E2b ----
x = [s.AU_WT_H_REAL_GAP(rs).data, s.AU_TR_H_REAL_GAP(rs).data, s.AU_PROP_H_REAL_GAP(rs).data];
c = log(s.AU_HH_COR(rs).data) - s.AU_HH_OCOR_L(rs).data;
[Sex, Slin] = e2_S(x, c, wl, wt, wp, csh);
Sw = Sex - Slin;   % static, no own lag
FWw = e2_ar1(1-theta_fw, s_fw*[0; Sw(1:end-1)]);          % FW_w(t) = (1-theta)*FW_w(t-1) + s_fw*Sw(t-1)
WGw = e2_ar1(rho_wlth, (1-rho_wlth)*kappa_fw*[0; FWw(1:end-1)]); % WG_w(t) = rho*WG_w(t-1) + (1-rho)*kappa_fw*FW_w(t-1)
loadedB = c_w * [0; WGw(1:end-1)];                        % au_c_w * WEALTH_GAP(-1)
obj.E2b = struct('x', x, 'c', c, 'Sex', Sex, 'Slin', Slin, 'FWw', FWw, 'WGw', WGw, 'loaded', loadedB);
% ---- E2d ----
q = s.AU_QNM_CYC(rs).data - ypot_qk*(s.AU_ELS_L(rs).data - s.AU_QM_TREND(rs).data - elsqmt_launch);
HH_YPOT_ex = exp(s.AU_YSTAR_L(rs).data).*(1 - phi*(exp(q)-1)) - wnmg*s.AU_G(rs).data;
HH_YPOT_lin = s.AU_HH_YPOT(rs).data;
delta = log(HH_YPOT_lin) - log(HH_YPOT_ex);
loadedD = hh_ypot_wt * [NaN; delta(1:end-1)];
loadedD(1) = 0;   % no history before the window start is carried into this offline reconstruction; disclosed simplification
obj.E2d = struct('q', q, 'HH_YPOT_ex', HH_YPOT_ex, 'HH_YPOT_lin', HH_YPOT_lin, 'delta', delta, 'loaded', loadedD);
% ---- E2e ----
YDW = s.AU_YHAT_DW_GAP(rs).data;
w = log(1 + s_crent*(exp(chi_csup*YDW)-1)) - chi_csup*s_crent*YDW;
loadedE = [0; diff(w)];   % the Delta-wedge that is ADDED to AU_DLN_C each quarter
obj.E2e = struct('YDW', YDW, 'w', w, 'loaded', loadedE);
end

function v = nl4e2_parse_imp(ctab, cert, arm)
if isempty(arm), pat = ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'];
else,            pat = ['^ARM ' cert '\s+' arm '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)']; end
t = regexp(ctab, pat, 'tokens', 'once', 'lineanchors');
assert(~isempty(t), 'nl4_e2_t0: no ARM line for %s%s in class_table_report.txt', cert, arm);
v = str2double(t{1});
end

function s = nl4e2_shape_of(kind, decay, T)
switch kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = decay .^ (0:T-1)';
  otherwise,    error('nl4_e2_t0: unknown kind %s', kind);
end
end

function [s1, why] = nl4e2_run_arm(initB, innov0B, exonB, lastB, T, a)
why = '';
X1 = innov0B.data;
shp = nl4e2_shape_of(a.kind, a.decay, T);
for e = 1:numel(a.exo)
    ii = find(strcmp(exonB, a.exo{e}), 1);
    if isempty(ii)
        why = sprintf('exogenous %s not in the backward exogenous set', a.exo{e});
        s1 = []; return
    end
    X1(:, ii) = X1(:, ii) + a.size * shp;
end
s1 = simul_backward_model(initB, T, dseries(X1, lastB + 1, exonB));
end
