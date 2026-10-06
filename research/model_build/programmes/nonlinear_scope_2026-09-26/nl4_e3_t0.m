% nl4_e3_t0 -- Tier 0 probe for ROW NL4-E3 (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md
% E3 sec1 "E0", the domestic-demand proxy AU_YHAT_DOM -> AU_YHAT_NM at launch expenditure shares).
% NO MODEL CHANGE. R0 (backward) ONLY, in the nl4_e1_t0.m idiom.
%
% OBJECT (spec E3 sec0): AU_YHAT_DOM's fixed production weights (au_w_c/ib/ih/gc/gi/x/m, au_w_nm_g,
% and the au_w_ib*au_w_ib_m mining-investment netting) vs the SAME growth-share form at LAUNCH-QUARTER
% REAL expenditure shares D_j(k)/AU_YER(k). Two reconstructions from the SAME component paths:
%   YNM_A = the compiled law, production weights (must reproduce AU_YHAT_NM exactly -- K-HIST)
%   YNM_B = the same law, launch shares instead
% Every leg but the weights is UNCHANGED (the IV_GAP/IV_AG/IV_M diffs and AU_EPS_Q are identical in
% both, so they cancel in Delta-YNM and are only needed for the K-HIST full reconstruction).
%
% ⚠ CWD CONTRACT: CWD = dd_twin/model, called BY NAME:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); nl4_e3_t0"
% NEVER run(). dseries names checked with ismember(nm, s.name), never isfield.
%
% ⚠ MATLAB SCRIPT-FUNCTION RULE: every local function used below is defined in ONE block at the
% very END of this file. Local functions take EXPLICIT ARGS ONLY -- no closures over script vars.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl4_e3_t0: CWD must be dd_twin/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks')); addpath(fullfile(root, 'data'));
global M_ options_
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'nl4_e3_t0.txt');
fid = fopen(out, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl4_e3_t0 | %s | SPEC_NL4-E3_E4.md E3 sec1 E0 | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
t0 = tic;

try

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n', strtrim(sha));
pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

% ================================================================================ compiled production weights (READ, asserted)
w.c = pv('au_w_c'); w.ib = pv('au_w_ib'); w.ih = pv('au_w_ih'); w.gc = pv('au_w_gc'); w.gi = pv('au_w_gi');
w.x = pv('au_w_x'); w.m = pv('au_w_m'); w.nmg = pv('au_w_nm_g'); w.ibm = pv('au_w_ib_m'); rho_ynm = pv('au_rho_ynm');
frep('\nCOMPILED PRODUCTION WEIGHTS (READ): c=%.4f ib=%.4f ih=%.4f gc=%.4f gi=%.4f x=%.4f m=%.4f nm_g=%.6f ib_m=%.4f rho_ynm=%.4f\n', ...
     w.c, w.ib, w.ih, w.gc, w.gi, w.x, w.m, w.nmg, w.ibm, rho_ynm);
assert(abs(w.c-0.55)<1e-6 && abs(w.ib-0.13)<1e-6 && abs(w.ih-0.06)<1e-6 && abs(w.gc-0.20)<1e-6 && abs(w.gi-0.04)<1e-6 ...
    && abs(w.x-0.25)<1e-6 && abs(w.m-0.23)<1e-6 && abs(w.nmg-0.577098)<1e-6 && abs(w.ibm-0.21)<1e-6 && abs(rho_ynm-0.3)<1e-6, ...
    'nl4_e3_t0: production weights do not match SPEC sec0 -- STOP');

REQNAMES = {'AU_DLN_C','AU_IB','AU_IH','AU_G','AU_IG','AU_X','AU_M','AU_IB_M','AU_G_QNM', ...
            'AU_IV_GAP','AU_IV_AG','AU_IV_M','AU_EPS_Q','AU_YHAT_DOM','AU_YHAT_NM','AU_HH_COR','AU_YER'};

% ================================================================================ E1: launch shares (helper inlined, no model change)
frep('\n================================================================================\nLAUNCH SHARES (ydom_launch_shares.m''s own convention, inlined here -- T0 makes NO model change)\n');
dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
fields9 = {'AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG','AU_X','AU_M','AU_IB_M','AU_YER'};
mask = true(size(dbase.AU_YER.data));
for f = 1:numel(fields9), mask = mask & isfinite(dbase.(fields9{f}).data); end
kAll = find(mask, 1, 'last');
kIBM = find(isfinite(dbase.AU_IB_M.data), 1, 'last');
frep('launch index (all-9-finite) k = %s ;  find(isfinite(AU_IB_M),1,''last'') = %s\n', char(dbase.dates(kAll)), char(dbase.dates(kIBM)));
assert(kAll == kIBM, 'nl4_e3_t0: launch index (all-9-finite) does not equal find(isfinite(AU_IB_M),1,''last'') -- STOP, per spec E1''s own assert');
k = kAll;
YERk = dbase.AU_YER.data(k);
ldsh = struct('c', dbase.AU_HH_COR.data(k)/YERk, 'ibt', dbase.AU_IB.data(k)/YERk, 'ih', dbase.AU_IH.data(k)/YERk, ...
              'gc', dbase.AU_G.data(k)/YERk, 'gi', dbase.AU_IG.data(k)/YERk, 'x', dbase.AU_X.data(k)/YERk, ...
              'm', dbase.AU_M.data(k)/YERk, 'ibm', dbase.AU_IB_M.data(k)/YERk);
fn = fieldnames(ldsh); sumshares = 0;
for i = 1:numel(fn)
    v = ldsh.(fn{i});
    assert(v > 0 && v < 1, 'nl4_e3_t0: launch share %s = %.6f not in (0,1) -- STOP', fn{i}, v);
    if ~strcmp(fn{i}, 'ibm'), sumshares = sumshares + v; end   % ibm is a netting share, not part of the additive-100% partition
end
frep('LAUNCH SHARES at k=%s: c=%.6f ibt=%.6f ih=%.6f gc=%.6f gi=%.6f x=%.6f m=%.6f ibm=%.6f  sum(c..m, signed C+IB+IH+G+IG+X-M)=%.6f\n', ...
     char(dbase.dates(k)), ldsh.c, ldsh.ibt, ldsh.ih, ldsh.gc, ldsh.gi, ldsh.x, ldsh.m, ldsh.ibm, ...
     ldsh.c+ldsh.ibt+ldsh.ih+ldsh.gc+ldsh.gi+ldsh.x-ldsh.m);
frep('spec sec0 comparator (its own read): C 0.514, IB 0.148, IH 0.053, G 0.229, IG 0.039, X 0.247, M 0.241\n');

% ================================================================================ ARM TABLE: 15 LR arms, READ from lr_probe.m's addA table (never typed)
frep('\n================================================================================\nARM TABLE (15 LR arms, read from dd_twin/probes/lr_probe.m''s addA table, never typed)\n');
CLS = shock_defs('class');
ctabf = fullfile(root, 'probes', 'class_table_report.txt');
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
assert(isfile(ctabf), 'nl4_e3_t0: %s not found -- run the class table probe first', ctabf);
assert(isfile(pinfile), 'nl4_e3_t0: %s not found', pinfile);
ctab = fileread(ctabf); pintxt = fileread(pinfile);
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); assert(~isempty(tpq), 'nl4_e3_t0: pQ size not parsed');
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); assert(~isempty(ttp), 'nl4_e3_t0: tp size not parsed');

Aarm = struct('id', {}, 'wall', {}, 'exo', {}, 'kind', {}, 'size', {}, 'decay', {});
addA = @(A, id, wall, exo, kind, sz, dec) [A, struct('id', id, 'wall', wall, 'exo', {exo}, 'kind', kind, 'size', sz, 'decay', dec)];
Aarm = addA(Aarm, 'eps_pop_bar_B', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_part_bar',  'LR2', {'AU_NSUP_L','AU_LSUP_L'},            'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_hours_bar', 'LR2', {'AU_LSUP_L'},                        'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_ustar_A',   'LR2', {'AU_UBAR'},                          'level', -1,   NaN);
Aarm = addA(Aarm, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                         'level', 0.01, NaN);
tmp = {'eps_c','';'eps_i','';'eps_g','';'eps_s','';'eps_pibar_au','';'eps_ustar','B';'eps_tp','';'eps_pQ_nm',''};
for k2 = 1:size(tmp, 1)
    ix = find(strcmp({CLS.cert}, tmp{k2,1}) & strcmp({CLS.arm}, tmp{k2,2}), 1);
    assert(~isempty(ix), 'nl4_e3_t0: %s%s not in shock_defs(''class'')', tmp{k2,1}, tmp{k2,2});
    sh = CLS(ix);
    switch sh.cert
      case 'eps_tp',    sz = str2double(ttp{1});
      case 'eps_pQ_nm', sz = str2double(tpq{1}) / 100;
      otherwise,        sz = nl4e3_parse_imp(ctab, sh.cert, sh.arm);
    end
    if isempty(sh.arm), idstr = sh.cert; else, idstr = [sh.cert '_' sh.arm]; end
    Aarm = addA(Aarm, idstr, 'LR3', sh.exo, sh.kind, sz, sh.decay);
end
Aarm = addA(Aarm, 'eps_pibar_perm', 'LR4', {'AU_PITAR_DEV'}, 'level', 0.25, NaN);
Aarm = addA(Aarm, 'eps_wdr_perm',   'LR5', {'AU_WDR_L'},     'level', 0.01, NaN);
nA = numel(Aarm);
assert(nA == 15, 'nl4_e3_t0: expected 15 LR arms, built %d -- STOP', nA);
ARMTOT = struct('id', 'eps_tot_perm', 'wall', 'LR5', 'exo', {{'res_AU_PCOM_BAR'}}, 'kind', 'res', 'size', log(1.10), 'decay', NaN);
AarmAll = [Aarm, ARMTOT]; nAll = numel(AarmAll);
for kk = 1:nAll
    frep('  LRARMDEF | %-16s | wall=%-4s | kind=%-5s | size=%.8g | exo={%s}\n', AarmAll(kk).id, AarmAll(kk).wall, AarmAll(kk).kind, AarmAll(kk).size, strjoin(AarmAll(kk).exo, ','));
end

% ================================================================================ NO-SHOCK BASELINE (T=200, T=400): K-HIST, K-ID, NEG
frep('\n================================================================================\nNO-SHOCK BASELINE (T=200, T=400): K-HIST (recon==compiled), K-ID (shares:=prod weights => 0), NEG (drop IB_M netting)\n');
NS = struct();
for Th = [200 400]
    [initB, innov0B, exonB, lastB] = twin_baseline(Th);
    s0 = simul_backward_model(initB, Th, innov0B);
    assert(all(ismember(REQNAMES, s0.name)), 'nl4_e3_t0: one of the required names missing from the R0 backward dseries at T=%d', Th);
    rs = (lastB + 1):(lastB + Th);
    [YNM_A, YDOM_A] = e3_recon(s0, rs, w, rho_ynm);
    NS.(sprintf('T%d', Th)) = struct('initB', initB, 'innov0B', innov0B, 'exonB', {exonB}, 'lastB', lastB, 'rs', rs, 's0', s0, 'YNM_A', YNM_A, 'YDOM_A', YDOM_A);
    k0resid = max(abs(YNM_A - s0.AU_YHAT_NM(rs).data));
    % K-HIST bar restated BEFORE its first valid reading (register 1.-652): 1e-12 sat below the backward solver's floor (~1e-11 absolute
    % measured on AU_YHAT_DOM); a reconstruction check on SOLVED paths is scored at 1e-9.
    frep('T=%d K-HIST (no-shock): max|YNM_A - compiled AU_YHAT_NM| = %.3e (bar 1e-9, the solver floor) : %s\n', Th, k0resid, string(k0resid < 1e-9));
    wID = w; wID_ldsh = struct('c',w.c,'ibt',w.ib,'ih',w.ih,'gc',w.gc,'gi',w.gi,'x',w.x,'m',w.m,'ibm',w.ib*w.ibm);
    [YNM_ID, ~] = e3_recon_ldsh(s0, rs, wID_ldsh, w.nmg, rho_ynm);
    kidresid = max(abs(YNM_ID - YNM_A));
    frep('T=%d K-ID (shares := production weights): max|dYNM| = %.3e (bar 1e-15) : %s\n', Th, kidresid, string(kidresid < 1e-15));
    [YNM_NEG, ~] = e3_recon_noibm(s0, rs, w, rho_ynm);
    negresid = max(abs(YNM_NEG - s0.AU_YHAT_NM(rs).data));
    frep('T=%d NEG (IB_M netting dropped): max|dYNM vs compiled| = %.3e (must exceed 1e-6) : FIRES=%s\n', Th, negresid, string(negresid > 1e-6));
end

% ================================================================================ ARMS AT T=200 (CLOSE-LOW/BUILD rule scored here)
frep('\n================================================================================\nARMS AT T=200 (control = the T=200 no-shock baseline; the CLOSE-LOW/BUILD rule is scored here)\n');
maxratio = -inf; solved = false(1, nAll);
ldsh_launch = ldsh;
for kk = 1:nAll
    a = AarmAll(kk);
    [s1, why] = nl4e3_run_arm(NS.T200.initB, NS.T200.innov0B, NS.T200.exonB, NS.T200.lastB, 200, a);
    if isempty(s1)
        frep('  ARM %-16s wall=%-4s T=200 : ABSENT -- %s\n', a.id, a.wall, why);
        continue
    end
    solved(kk) = true;
    [YNM_A1, ~] = e3_recon(s1, NS.T200.rs, w, rho_ynm);
    [YNM_B1, ~] = e3_recon_ldsh(s1, NS.T200.rs, ldsh_launch, w.nmg, rho_ynm);
    YNM_A0 = NS.T200.YNM_A;
    [YNM_B0, ~] = e3_recon_ldsh(NS.T200.s0, NS.T200.rs, ldsh_launch, w.nmg, rho_ynm);
    dYNM_arm  = YNM_B1 - YNM_A1;   % the E3 reweighting wedge UNDER this arm
    dYNM_base = YNM_B0 - YNM_A0;   % the same wedge on the no-shock baseline (already reported below via T200's own dYNM)
    dYNM_move = dYNM_arm - dYNM_base;   % arm-INDUCED change in the reweighting wedge (the CLOSE-LOW/BUILD quantity)
    mxw = max(abs(dYNM_move)); mxYNM = max(abs(YNM_A1));
    ratio = mxw / max(mxYNM, eps);
    if ratio > maxratio, maxratio = ratio; end
    dYNM_dPAC = nan(1,5);   % placeholder: the 5-host direct PAC-term move is reported qualitatively below, not scored
    frep('  ARM %-16s wall=%-4s T=200: max|dYNM_move|=%.6e  max|YNM_A|=%.6e  ratio=%.6e (bar 0.01)  dYNM@Q1=%.6e dYNM@Q200=%.6e : %s\n', ...
         a.id, a.wall, mxw, mxYNM, ratio, dYNM_arm(1)-dYNM_base(1), dYNM_arm(end)-dYNM_base(end), string(ratio < 0.01));
end
frep('R0 arms solved: %d/%d (%.0f s)\n', sum(solved), nAll, toc(t0));

% ================================================================================ eps_tot_perm at T=400 (feeds C-W3)
frep('\n================================================================================\nEXTRA: eps_tot_perm at T=400 (feeds C-W3 below)\n');
[s1_400, why400] = nl4e3_run_arm(NS.T400.initB, NS.T400.innov0B, NS.T400.exonB, NS.T400.lastB, 400, ARMTOT);
haveTOT400 = ~isempty(s1_400);
if ~haveTOT400
    frep('  ARM eps_tot_perm T=400 : ABSENT -- %s\n', why400);
else
    [YNM_A1_400, ~] = e3_recon(s1_400, NS.T400.rs, w, rho_ynm);
    [YNM_B1_400, ~] = e3_recon_ldsh(s1_400, NS.T400.rs, ldsh_launch, w.nmg, rho_ynm);
    [YNM_B0_400, ~] = e3_recon_ldsh(NS.T400.s0, NS.T400.rs, ldsh_launch, w.nmg, rho_ynm);
end

% ================================================================================ C-W3 (R0-INDICATIVE ONLY), growth over growth. Reader = YNM_A (production law); wedge = dYNM_move
frep('\n================================================================================\nC-W3 (R0-INDICATIVE reading ONLY -- the PF gate (W3E-R) is the wall, not this number), growth over growth\n');
if ~haveTOT400
    frep('  SKIPPED: eps_tot_perm T=400 run not available\n');
else
    dYNM_move400 = (YNM_B1_400 - YNM_A1_400) - (YNM_B0_400 - NS.T400.YNM_A);
    dYNMgrowth = diff([0; dYNM_move400]); readergrowth = diff([0; YNM_A1_400]);
    wins = {'M', 96:105; 'L1', 146:155; 'L2', 196:205};
    epsw = nan(1, size(wins,1));
    for wI = 1:size(wins,1)
        r = wins{wI,2}(1):205;
        num = max(abs(dYNMgrowth(r))); den = max(abs(readergrowth(r)));
        epsw(wI) = num / max(den, eps);
        frep('  window %-2s (Q%d-%d): num=envelope|d(YNM_move) growth|=%.6e  den=envelope|d(YNM_A) growth|=%.6e  eps_w=%.6e\n', ...
             wins{wI,1}, r(1), r(end), num, den, epsw(wI));
    end
    epsW3 = max(epsw); rho_bar = 0.99288;
    drho = rho_bar * (((1+epsW3)/(1-epsW3))^(1/50) - 1);
    frep('  C-W3 (R0-INDICATIVE): epsilon = %.6e => implied |Delta rho| bound = %.6e at rho=%.5f\n', epsW3, drho, rho_bar);
    frep('  ⚠ labelled R0-INDICATIVE ONLY; the PF gate under W3E-R is the wall, not this number.\n');
    frep('  history max|dYNM_move| proxy (from T=400''s no-shock reweighting wedge, calibrates C-E3''s arm L at 0.5x): %.6e\n', max(abs(YNM_B0_400 - NS.T400.YNM_A)));
end

% ================================================================================ DECISION (spec E3 sec1 E0's rule)
frep('\n================================================================================\nDECISION\n');
noshock_dYNM = NS.T200.YNM_A;  %#ok<NASGU>
dYNM_ns200 = (e3_recon_ldsh(NS.T200.s0, NS.T200.rs, ldsh_launch, w.nmg, rho_ynm)) - NS.T200.YNM_A;
dYNM_ns400 = (e3_recon_ldsh(NS.T400.s0, NS.T400.rs, ldsh_launch, w.nmg, rho_ynm)) - NS.T400.YNM_A;
noshock_ok = max(abs(dYNM_ns200)) < 1e-4 && max(abs(dYNM_ns400)) < 1e-4;
arms_ok = maxratio < 0.01;
frep('no-shock max|dYNM| < 1e-4 at both T=200 (%.3e) and T=400 (%.3e) : %s\n', max(abs(dYNM_ns200)), max(abs(dYNM_ns400)), string(noshock_ok));
frep('every SOLVED arm has max|dYNM_move| < 0.01*max|YNM_A| (max over arms = %.6e) : %s\n', maxratio, string(arms_ok));
if noshock_ok && arms_ok
    frep('NL4-E3 T0: CLOSE-LOW\n');
else
    frep('NL4-E3 T0: BUILD\n');
end
frep('Arm-L bar (half of no-shock T=400 history max|dYNM|): %.6e\n', max(abs(dYNM_ns400))/2);

frep('\nnl4_e3_t0: DONE (%.0f s)\n', toc(t0));
fclose(fid);

catch ME
    frep('\nnl4_e3_t0: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    fclose(fid);
    rethrow(ME);
end

fprintf('nl4_e3_t0 -> %s\n', out);

% ============================================================================================================
% LOCAL FUNCTIONS (script-local, ALL at the end; explicit args, no closure over script variables).
% ============================================================================================================

function [YDOM, gQ] = e3_ydom_legs(s, rs, wgt_c, wgt_ib, wgt_ih, wgt_gc, wgt_gi, wgt_x, wgt_m, wgt_nmg)
gQ = s.AU_G_QNM(rs).data / 100;
YDOM = wgt_c*(s.AU_DLN_C(rs).data - gQ) ...
     + wgt_ib*(diff(log([s.AU_IB(rs(1)-1).data; s.AU_IB(rs).data])) - gQ) ...
     + wgt_ih*(diff(log([s.AU_IH(rs(1)-1).data; s.AU_IH(rs).data])) - gQ) ...
     + (1-wgt_nmg)*wgt_gc*(diff(log([s.AU_G(rs(1)-1).data; s.AU_G(rs).data])) - gQ) ...
     + wgt_gi*(diff(log([s.AU_IG(rs(1)-1).data; s.AU_IG(rs).data])) - gQ) ...
     + wgt_x*(diff(log([s.AU_X(rs(1)-1).data; s.AU_X(rs).data])) - gQ) ...
     - wgt_m*(diff(log([s.AU_M(rs(1)-1).data; s.AU_M(rs).data])) - gQ) ...
     + diff([s.AU_IV_GAP(rs(1)-1).data; s.AU_IV_GAP(rs).data]) ...
     + diff([s.AU_IV_AG(rs(1)-1).data;  s.AU_IV_AG(rs).data]) ...
     + diff([s.AU_IV_M(rs(1)-1).data;   s.AU_IV_M(rs).data]);
end

function [YNM, YDOM] = e3_recon(s, rs, w, rho_ynm)
% production weights, full reconstruction (IV legs + AU_EPS_Q included, for K-HIST)
[YDOM, ~] = e3_ydom_legs(s, rs, w.c, w.ib, w.ih, w.gc, w.gi, w.x, w.m, w.nmg);
ibmdiff = diff(log([s.AU_IB_M(rs(1)-1).data; s.AU_IB_M(rs).data]));
epsQ = s.AU_EPS_Q(rs).data;
T = numel(epsQ); YNM = zeros(T,1); prev = s.AU_YHAT_NM(rs(1)-1).data;   % numel on a dates range is 1 (the first-run defect)
for t = 1:T
    YNM(t) = rho_ynm*prev + (YDOM(t) - w.ib*w.ibm*ibmdiff(t) + epsQ(t));
    prev = YNM(t);
end
end

function [YNM, YDOM] = e3_recon_ldsh(s, rs, ldsh, wnmg, rho_ynm)
% launch shares, full reconstruction (IV legs + AU_EPS_Q included)
[YDOM, ~] = e3_ydom_legs(s, rs, ldsh.c, ldsh.ibt, ldsh.ih, ldsh.gc, ldsh.gi, ldsh.x, ldsh.m, wnmg);
ibmdiff = diff(log([s.AU_IB_M(rs(1)-1).data; s.AU_IB_M(rs).data]));
epsQ = s.AU_EPS_Q(rs).data;
T = numel(epsQ); YNM = zeros(T,1); prev = s.AU_YHAT_NM(rs(1)-1).data;   % numel on a dates range is 1 (the first-run defect)
for t = 1:T
    YNM(t) = rho_ynm*prev + (YDOM(t) - ldsh.ibm*ibmdiff(t) + epsQ(t));
    prev = YNM(t);
end
end

function [YNM, YDOM] = e3_recon_noibm(s, rs, w, rho_ynm)
% NEG control: production weights but the IB_M netting term dropped entirely
[YDOM, ~] = e3_ydom_legs(s, rs, w.c, w.ib, w.ih, w.gc, w.gi, w.x, w.m, w.nmg);
epsQ = s.AU_EPS_Q(rs).data;
T = numel(epsQ); YNM = zeros(T,1); prev = s.AU_YHAT_NM(rs(1)-1).data;   % numel on a dates range is 1 (the first-run defect)
for t = 1:T
    YNM(t) = rho_ynm*prev + (YDOM(t) + epsQ(t));   % no -w.ib*w.ibm*ibmdiff term
    prev = YNM(t);
end
end

function v = nl4e3_parse_imp(ctab, cert, arm)
if isempty(arm), pat = ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'];
else,            pat = ['^ARM ' cert '\s+' arm '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)']; end
t = regexp(ctab, pat, 'tokens', 'once', 'lineanchors');
assert(~isempty(t), 'nl4_e3_t0: no ARM line for %s%s in class_table_report.txt', cert, arm);
v = str2double(t{1});
end

function s = nl4e3_shape_of(kind, decay, T)
switch kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = decay .^ (0:T-1)';
  otherwise,    error('nl4_e3_t0: unknown kind %s', kind);
end
end

function [s1, why] = nl4e3_run_arm(initB, innov0B, exonB, lastB, T, a)
why = '';
X1 = innov0B.data;
shp = nl4e3_shape_of(a.kind, a.decay, T);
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
