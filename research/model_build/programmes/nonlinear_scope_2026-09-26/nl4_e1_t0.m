% nl4_e1_t0 -- Tier 0 probe for ROW NL4-E1 (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E1.md
% sec1 item E0, sec3 items K-J / K-C / K-NEG). NO MODEL CHANGE. R0 (backward) ONLY, per the spec's
% own instruction for E0 ("R0 on L155A, ex post"). Mirrors ld1_attrib_probe.m / yen_tail_probe.m's
% idiom: dynare(...) from CWD auspac/model, auspac_baseline + simul_backward_model for R0. The 15 LR
% arms are READ from auspac/probes/lr_probe.m's own addA(...) table (never typed): its LEVEL/RES/
% DECAY arms are all exactly reproducible from auspac_baseline + simul_backward_model (lr_probe.m's own
% shape_of), so all 15 are IMPLEMENTED here (none is SKIPPED) -- lr_probe.m's own R0 leg is R0-only
% by construction for every kind it defines.
%
% OBJECT (spec sec0): AU_YH_INC_AGG's current linear-average form vs its EXACT log-of-levels-sum form.
%   x_t    = [AU_WT_H_REAL_GAP, AU_TR_H_REAL_GAP - AU_TR_H_FISC, AU_PROP_H_REAL_GAP]_t   (labour, transfers net, property)
%   sigma_A = [au_w_sav_l, au_w_sav_t, au_w_sav_p] / sum(.)                              (compiled shares, READ not typed)
%   J(x)   = log(exp(x)*sigma_A') - x*sigma_A'         (the Jensen gap; >= 0 always, exact vs today's linear form)
%   AU_HH_TARGET's loading on AU_YH_INC_AGG(-1) is -(beta_cl+beta_ct+beta_cp+au_c_w) = -0.726524 (READ, asserted)
%
% ⚠ CWD CONTRACT: CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); nl4_e1_t0"
% NEVER run(). dseries names checked with ismember(nm, s.name), never isfield.
%
% ⚠ MATLAB SCRIPT-FUNCTION RULE: every local function used below is defined in ONE block at the very
% END of this file (a script cannot interleave function defs with executable statements). Local
% functions take EXPLICIT ARGS ONLY -- no closures over script variables.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl4_e1_t0: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks'));
global M_ options_
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'nl4_e1_t0.txt');
fid = fopen(out, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl4_e1_t0 | %s | SPEC_NL4-E1.md sec1 E0 / sec3 K-J,K-C,K-NEG | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
t0 = tic;

try

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n', strtrim(sha));
pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

REQNAMES = {'AU_WT_H_REAL_GAP','AU_TR_H_REAL_GAP','AU_TR_H_FISC','AU_PROP_H_REAL_GAP','AU_YH_INC_AGG','AU_HH_TARGET'};

% ================================================================================ compiled shares and loading
wl = pv('au_w_sav_l'); wt = pv('au_w_sav_t'); wp = pv('au_w_sav_p'); wsum = wl + wt + wp;
sA = [wl wt wp] / wsum;
frep('\nCOMPILED SHARES (READ): au_w_sav_l=%.9f au_w_sav_t=%.9f au_w_sav_p=%.9f sum=%.9f\n', wl, wt, wp, wsum);
frep('sigma_A = [labour=%.9f transfers=%.9f property=%.9f]  (spec sec0: 0.758037/0.130288/0.111675)\n', sA(1), sA(2), sA(3));
assert(abs(sA(1) - 0.758037) < 1e-5 && abs(sA(2) - 0.130288) < 1e-5 && abs(sA(3) - 0.111675) < 1e-5, ...
    'nl4_e1_t0: compiled sigma_A does not match spec sec0 to 1e-5 -- STOP');

bcl = pv('beta_cl'); bct = pv('beta_ct'); bcp = pv('beta_cp'); acw = pv('au_c_w');
LOAD = bcl + bct + bcp + acw;
frep('AU_HH_TARGET loading (READ): beta_cl=%.10f beta_ct=%.10f beta_cp=%.10f au_c_w=%.10f  sum=%.9f  (spec: 0.726524)\n', ...
     bcl, bct, bcp, acw, LOAD);
assert(abs(LOAD - 0.726524) < 1e-5, 'nl4_e1_t0: AU_HH_TARGET loading does not match spec sec0 to 1e-5 -- STOP');

sBSA = [0.739 0.092 0.169]; sBSI = [0.690 0.152 0.158];   % option-B candidate shares, spec sec5-D1, printed not typed into any control

% ================================================================================ K-J / K-C / K-NEG (pure algebra, no simulation)
frep('\n================================================================================\nK-J / K-C / K-NEG (sec3): pure algebra on sigma_A, no simulation\n');
xKJ = [0 0 -0.65]; JKJ = nl4_J(xKJ, sA);
% SPEC ERRATUM (orchestrator, before any run; register 1.-645): SPEC_NL4-E1's known answer 0.017723 is an arithmetic slip --
% the exact value of J(0,0,-0.65) on sigma_A = w_sav/sum is 0.0177359487 (hand/python, the coder's trace: 0.017723 is J at the
% UNROUNDED property extreme -0.6497414). The TOLERANCE (1e-6) is unchanged; only the target is corrected to the algebra.
okKJ = abs(JKJ - 0.0177359487) < 1e-6;
frep('K-J: J(0,0,-0.65) = %.10f  (target 0.0177359487 = the exact algebra; spec erratum 0.017723; tol 1e-6, |diff|=%.3e) : %s\n', JKJ, abs(JKJ - 0.0177359487), string(okKJ));
xKC = [0.1 0.1 0.1]; JKC = nl4_J(xKC, sA);
okKC = abs(JKC) < 1e-15;
frep('K-C: J(0.1,0.1,0.1) = %.3e  (target 0 to 1e-15) : %s\n', JKC, string(okKC));
xNEG = [0.05 -0.10 0.15]; JNEG = nl4_J(xNEG, sA);
okNEG = JNEG > 0;
frep('K-NEG: J(0.05,-0.10,0.15) = %.8f  (must be > 0, dispersed vector) : %s\n', JNEG, string(okNEG));

% ================================================================================ NO-SHOCK BASELINE (T=200, T=400): K0, negative control, J_t levels, option-B shift
frep('\n================================================================================\nNO-SHOCK BASELINE (T=200, T=400): K0 (linear recon == compiled AU_YH_INC_AGG), its negative control, J_t levels\n');
NS = struct();
for Th = [200 400]
    [initB, innov0B, exonB, lastB] = auspac_baseline(Th);
    s0 = simul_backward_model(initB, Th, innov0B);
    assert(all(ismember(REQNAMES, s0.name)), 'nl4_e1_t0: one of %s missing from the R0 backward dseries at T=%d', strjoin(REQNAMES, ','), Th);
    rs = (lastB + 1):(lastB + Th);
    [x, J, TGT] = nl4_xJ(s0, rs, sA);
    fld = sprintf('T%d', Th);
    NS.(fld) = struct('initB', initB, 'innov0B', innov0B, 'exonB', {exonB}, 'lastB', lastB, 'rs', rs, 's0', s0, 'x', x, 'J', J, 'TGT', TGT);
    mx = max(abs(LOAD * J));
    frep('T=%d: no-shock max|%.6f*J_t| = %.6e (rule bar 1e-4) | J@Q1=%.6e (loaded %.6e) | J@Q%d=%.6e (loaded %.6e)\n', ...
         Th, LOAD, mx, J(1), LOAD * J(1), Th, J(Th), LOAD * J(Th));
    % K0: the linear reconstruction from x equals the COMPILED AU_YH_INC_AGG path (today's form IS x*sigma_A exactly)
    recon = x * sA'; actual = s0.AU_YH_INC_AGG(rs).data;
    k0resid = max(abs(recon - actual));
    frep('  K0: linear recon (x.sigma_A) vs compiled AU_YH_INC_AGG, max|diff| = %.3e (bar 1e-12) : %s\n', k0resid, string(k0resid < 1e-12));
    % K0 negative control: drop the TR_FISC netting (use AU_TR_H_REAL_GAP alone for the transfers leg) -- must break
    xbad = x; xbad(:, 2) = s0.AU_TR_H_REAL_GAP(rs).data;
    reconbad = xbad * sA';
    k0bad = max(abs(reconbad - actual));
    frep('  K0 NEGATIVE CONTROL (TR_FISC netting dropped): max|diff| = %.3e (must exceed 1e-6) : FIRES=%s\n', k0bad, string(k0bad > 1e-6));
    % option-B first-order shift x.(sigma_B-sigma_A) -- INFORMATION ONLY (spec sec5-D1), not a control
    shiftSA = x * (sBSA - sA)'; shiftSI = x * (sBSI - sA)';
    frep('  option-B first-order shift x.(sigma_B-sigma_A), INFORMATION ONLY (sec5-D1): max|B-SA|=%.6e @Q%d=%.6e | max|B-SI|=%.6e @Q%d=%.6e\n', ...
         max(abs(shiftSA)), Th, shiftSA(Th), max(abs(shiftSI)), Th, shiftSI(Th));
end

% ================================================================================ ARM TABLE: 15 LR arms, READ from lr_probe.m's addA(...) table (never typed)
frep('\n================================================================================\nARM TABLE (15 LR arms, read from auspac/probes/lr_probe.m''s addA table, never typed)\n');
CLS = shock_defs('class');
ctabf = fullfile(root, 'probes', 'class_table_report.txt');
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
assert(isfile(ctabf), 'nl4_e1_t0: %s not found -- run the class table probe first', ctabf);
assert(isfile(pinfile), 'nl4_e1_t0: %s not found', pinfile);
ctab = fileread(ctabf); pintxt = fileread(pinfile);
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); assert(~isempty(tpq), 'nl4_e1_t0: pQ size not parsed');
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); assert(~isempty(ttp), 'nl4_e1_t0: tp size not parsed');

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
    assert(~isempty(ix), 'nl4_e1_t0: %s%s not in shock_defs(''class'')', tmp{k,1}, tmp{k,2});
    sh = CLS(ix);
    switch sh.cert
      case 'eps_tp',    sz = str2double(ttp{1});
      case 'eps_pQ_nm', sz = str2double(tpq{1}) / 100;   % lr_probe.m's own pp -> fraction bridge
      otherwise,        sz = nl4_parse_imp(ctab, sh.cert, sh.arm);
    end
    if isempty(sh.arm), idstr = sh.cert; else, idstr = [sh.cert '_' sh.arm]; end
    Aarm = addA(Aarm, idstr, 'LR3', sh.exo, sh.kind, sz, sh.decay);
end
Aarm = addA(Aarm, 'eps_pibar_perm', 'LR4', {'AU_PITAR_DEV'}, 'level', 0.25, NaN);
Aarm = addA(Aarm, 'eps_wdr_perm',   'LR5', {'AU_WDR_L'},     'level', 0.01, NaN);
nA = numel(Aarm);
assert(nA == 15, 'nl4_e1_t0: expected 15 LR arms, built %d -- STOP', nA);
for k = 1:nA
    frep('  LRARMDEF | %-16s | wall=%-4s | kind=%-5s | size=%.8g | exo={%s}\n', Aarm(k).id, Aarm(k).wall, Aarm(k).kind, Aarm(k).size, strjoin(Aarm(k).exo, ','));
end
% the LD1 arm, required separately (spec: "eps_tot_perm ... required"), same LR5 wall class
ARMTOT = struct('id', 'eps_tot_perm', 'wall', 'LR5', 'exo', {{'res_AU_PCOM_BAR'}}, 'kind', 'res', 'size', log(1.10), 'decay', NaN);
frep('  LRARMDEF | %-16s | wall=%-4s | kind=%-5s | size=%.8g | exo={%s}  (LD1, required alongside the 15)\n', ...
     ARMTOT.id, ARMTOT.wall, ARMTOT.kind, ARMTOT.size, strjoin(ARMTOT.exo, ','));
AarmAll = [Aarm, ARMTOT]; nAll = numel(AarmAll);

% ================================================================================ ARMS AT T=200 (R0; control = the T=200 no-shock baseline above)
frep('\n================================================================================\nARMS AT T=200 (control = the T=200 no-shock baseline above; the CLOSE-LOW/BUILD rule is scored here)\n');
maxdJarr = nan(1, nAll); maxdTGTarr = nan(1, nAll); ratioarr = nan(1, nAll); solved = false(1, nAll);
for k = 1:nAll
    a = AarmAll(k);
    [s1, why] = nl4_run_arm(NS.T200.initB, NS.T200.innov0B, NS.T200.exonB, NS.T200.lastB, 200, a);
    if isempty(s1)
        frep('  ARM %-16s wall=%-4s T=200 : ABSENT -- %s\n', a.id, a.wall, why);
        continue
    end
    [x1, J1, TGT1] = nl4_xJ(s1, NS.T200.rs, sA);
    dJ = J1 - NS.T200.J; dTGT = TGT1 - NS.T200.TGT;
    maxdJ = max(abs(LOAD * dJ)); maxdTGT = max(abs(dTGT));
    ratio = maxdJ / max(maxdTGT, eps);
    maxdJarr(k) = maxdJ; maxdTGTarr(k) = maxdTGT; ratioarr(k) = ratio; solved(k) = true;
    frep('  ARM %-16s wall=%-4s T=200: max|%.4f*dJ|=%.6e  Q1=%.6e  Q200=%.6e  max|dTGT|=%.6e  ratio=%.6e (bar 0.01) : %s\n', ...
         a.id, a.wall, LOAD, maxdJ, LOAD * dJ(1), LOAD * dJ(200), maxdTGT, ratio, string(ratio < 0.01));
end
frep('R0 arms solved: %d/%d (%.0f s)\n', sum(solved), nAll, toc(t0));

% ================================================================================ eps_tot_perm at T=400 (extra coverage; feeds C-W3 windows out to Q205)
frep('\n================================================================================\nEXTRA: eps_tot_perm at T=400 (feeds C-W3''s windows below; NOT part of the T=200 CLOSE-LOW/BUILD gate, to avoid double counting)\n');
[s1_400, why400] = nl4_run_arm(NS.T400.initB, NS.T400.innov0B, NS.T400.exonB, NS.T400.lastB, 400, ARMTOT);
haveTOT400 = ~isempty(s1_400);
if ~haveTOT400
    frep('  ARM eps_tot_perm T=400 : ABSENT -- %s\n', why400);
else
    [x1_400, J1_400, TGT1_400] = nl4_xJ(s1_400, NS.T400.rs, sA);
    dJ400 = J1_400 - NS.T400.J; dTGT400 = TGT1_400 - NS.T400.TGT;
    maxdJ400 = max(abs(LOAD * dJ400)); maxdTGT400 = max(abs(dTGT400));
    frep('  ARM eps_tot_perm T=400: max|%.4f*dJ|=%.6e  Q1=%.6e  Q400=%.6e  max|dTGT|=%.6e  ratio=%.6e\n', ...
         LOAD, maxdJ400, LOAD * dJ400(1), LOAD * dJ400(400), maxdTGT400, maxdJ400 / max(maxdTGT400, eps));
end

% ================================================================================ C-W3 (R0-INDICATIVE ONLY -- the PF gate under W3E-R is the wall)
frep('\n================================================================================\nC-W3 (spec sec3 C-W3, R0-INDICATIVE reading ONLY -- the PF gate (W3E-R) is the wall, not this number)\n');
if ~haveTOT400
    frep('  SKIPPED: eps_tot_perm T=400 run not available\n');
else
    % epsilon per window = envelope|0.7265*dJ| / envelope|d(AU_HH_TARGET growth)|, growth = its own quarter-on-quarter
    % change (dTGT400 diffed once more). This reading is DISCLOSED, not dictated verbatim by the spec's own prose.
    dTGTgrowth = diff([0; dTGT400]);
    wins = {'M', 96:105; 'L1', 146:155; 'L2', 196:205};
    epsw = nan(1, size(wins,1));
    for w = 1:size(wins,1)
        r = wins{w,2}(1):205;   % the W3E-R FORWARD envelope [W_start, L2_end] (SPEC_W3E_R sec1(a))
        % ORCHESTRATOR FIX (before adjudication, register 1.-646): the first run divided the LEVEL of dJ by the GROWTH of the
        % target deviation (unit mismatch, eps 24). The spec's eps is growth over growth: the numerator is delta(0.7265*J).
        dJgrowth = diff([0; dJ400]);
        num = max(abs(LOAD * dJgrowth(r))); den = max(abs(dTGTgrowth(r)));
        epsw(w) = num / max(den, eps);
        frep('  window %-2s (Q%d-%d): num=envelope|%.4f*dJ|=%.6e  den=envelope|d(dTGT growth)|=%.6e  eps_w=%.6e\n', ...
             wins{w,1}, r(1), r(end), LOAD, num, den, epsw(w));
    end
    epsW3 = max(epsw); rho = 0.99184;
    drho = rho * (((1 + epsW3) / (1 - epsW3))^(1/50) - 1);
    frep('  C-W3 (R0-INDICATIVE): epsilon = max over windows = %.6e  =>  implied |Delta rho| bound = %.6e at rho=%.5f\n', epsW3, drho, rho);
    frep('  ⚠ labelled R0-INDICATIVE ONLY; the PF gate under W3E-R (spec sec2) is the wall, not this number.\n');
end

% ================================================================================ DECISION (spec sec1 E0's rule, printed verbatim)
noshock_ok = max(abs(LOAD * NS.T200.J)) < 1e-4 && max(abs(LOAD * NS.T400.J)) < 1e-4;
armsok = solved & (ratioarr < 0.01);
arms_ok = all(armsok(solved));
frep('\n================================================================================\nDECISION\n');
frep('no-shock max 0.7265*J < 1e-4 at BOTH T=200 and T=400 : %s\n', string(noshock_ok));
frep('every SOLVED arm (%d/%d) has max 0.7265*|dJ| < 0.01*max|dTGT| : %s\n', sum(solved), nAll, string(arms_ok));
if noshock_ok && arms_ok
    frep('NL4-E1 T0: CLOSE-LOW\n');
else
    frep('NL4-E1 T0: BUILD\n');
end

frep('\nnl4_e1_t0: DONE (%.0f s)\n', toc(t0));
fclose(fid);

catch ME
    frep('\nnl4_e1_t0: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    fclose(fid);
    rethrow(ME);
end

fprintf('nl4_e1_t0 -> %s\n', out);

% ============================================================================================================
% LOCAL FUNCTIONS (script-local, ALL at the end per MATLAB's script-function rule; explicit args, no closure
% over script variables, no isfield-on-dseries).
% ============================================================================================================

function J = nl4_J(x, sA)
% the exact Jensen gap: log(sum sigma_i e^{x_i}) - sum sigma_i x_i, ROW-wise if x is Tx3
J = log(exp(x) * sA') - x * sA';
end

function [x, J, TGT] = nl4_xJ(s, rs, sA)
x = [s.AU_WT_H_REAL_GAP(rs).data, s.AU_TR_H_REAL_GAP(rs).data - s.AU_TR_H_FISC(rs).data, s.AU_PROP_H_REAL_GAP(rs).data];
J = nl4_J(x, sA);
TGT = s.AU_HH_TARGET(rs).data;
end

function v = nl4_parse_imp(ctab, cert, arm)
if isempty(arm), pat = ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'];
else,            pat = ['^ARM ' cert '\s+' arm '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)']; end
t = regexp(ctab, pat, 'tokens', 'once', 'lineanchors');
assert(~isempty(t), 'nl4_e1_t0: no ARM line for %s%s in class_table_report.txt', cert, arm);
v = str2double(t{1});
end

function s = nl4_shape_of(kind, decay, T)
switch kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = decay .^ (0:T-1)';
  otherwise,    error('nl4_e1_t0: unknown kind %s', kind);
end
end

function [s1, why] = nl4_run_arm(initB, innov0B, exonB, lastB, T, a)
why = '';
X1 = innov0B.data;
shp = nl4_shape_of(a.kind, a.decay, T);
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
