% n22j_supply_split -- ROW N2.2j: ATTRIBUTE THE MCE SUPPLY-ARM LABOUR SPLIT.
%
% ⛔ IT MEASURES AND FIXES NOTHING. No .mod edit, no recompile, no rebuild, no battery: every candidate is a
% PURE PARAMETER SWITCH set post-compile on M_.params (the AUSPAC_G_TYPED / ROW N2.2a idiom), restored after use.
%
% THE QUESTION (register §1.-484, PROMPT_NEXT_SESSION_2026-09-19 §5). On a PERMANENT SUPPLY arm, MCE absorbs the
% shock as UNEMPLOYMENT and LOWER PARTICIPATION instead of EMPLOYMENT, while R0 and HY do not:
%   eps_pop_bar_B, L106A:  AU_N  R0 1.0069 / HY 1.0070 / MCE 0.9376
%                          AU_U_GAP +0.0421 and AU_LFP_GAP -0.0406, near-equal and opposite.
% ⚠ N2.2a ran this idiom on eps_s / eps_tp / eps_c ONLY -- the SUPPLY arms were never measured. That is the gap
% this row fills, and it is why N2.2a's four candidates are re-run here rather than assumed to carry over.
%
% ⭐ THE ALGEBRA, USED TO CHOOSE WHAT TO MEASURE AND NOT TO PREDICT THE OUTCOME (memory
% feedback_predict_nothing_from_one_equation; three pre-registrations died this session reasoning from one
% equation while holding a GE model still). Read off the compiled .mod, cited line by line:
%   consumption_joint.mod:2779  AU_U_GAP   = 100*(au_phi_lfp*AU_LFP_GAP - AU_N_LEVEL) + res_AU_U_GAP
%   consumption_joint.mod:2866  AU_LFP_GAP = au_rho_lfp*AU_LFP_GAP(-1) + au_alpha_lfp_u*AU_U_GAP(-1)/100 + res
%   consumption_joint.mod:2863  AU_N_LEVEL = log(AU_N) - AU_NSTAR_L
%   consumption_joint.mod:2764  AU_NSTAR_L = AU_NSUP_L + log(1 - AU_UBAR_EFF/100)
% The U<->LFP pair is a CLOSED two-equation subsystem: it reads each other, AU_N_LEVEL, and its two residuals.
% So AU_N_LEVEL is its ONLY forcing, and the split is not a free parameter -- it is whatever the loop maps
% AU_N_LEVEL onto. IN THE PROBE'S OWN UNITS (both gaps carried to pp, the *100 bridges visible below) that is an
% EXACT IDENTITY, printed and checked every row:
%       IDENT-U    AU_U_GAP_pp  ==  au_phi_lfp*AU_LFP_GAP_pp - AU_N_LEVEL_pp
%       IDENT-N    AU_N_LEVEL_pp ==  AU_N_%  -  AU_NSTAR_L_%
% ⭐ A residual on either identity means THIS PROBE'S UNIT READING IS WRONG, not that the model is -- that is the
% 100x seam CLAUDE.md names, wired as a self-check rather than trusted. Both are printed per switch per arm.
% AU_NSUP_L is a VAREXO shocked +1 % by the arm itself, so AU_NSTAR_L takes the full +1 % by construction and the
% whole question reduces to WHETHER log(AU_N) FOLLOWS IT. That is why the AU_N_TARGET chain is instrumented.
%
% ⚖ WHAT IS MCE-SPECIFIC, AND WHY THAT ORDERS THE CANDIDATES. Of the whole labour block only THREE parameters
% exist in consumption_joint_mce.mod and not in consumption_joint.mod / _hyb.mod: au_nlive, au_n_mkt_w, au_n_rw.
% They all sit in ONE equation, the MCE-only live employment target (consumption_joint_mce.mod:2225):
%   AU_N_HAT = au_n_hat_rho*AU_N_HAT(-1)
%            + au_nlive*au_n_mkt_w*( (AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)/au_w_qn_nm*au_n_hat_y
%                                    + au_n_rw*(AU_RW_L(-1)-X_AU_RWREF) )
%            + au_n_hat_pop*AU_DPOP_BAR(-1) + res_b_nhat
% against the backward form (consumption_joint.mod:2338) AU_N_HAT = rho*AU_N_HAT(-1) + AU_YHAT_NM(-1)*au_n_hat_y
%                                                                 + au_n_hat_pop*AU_DPOP_BAR(-1) + res_b_nhat.
% A REGIME-COMMON parameter cannot BY ITSELF make a regime-specific split, but it can be the AMPLIFIER that turns
% a small MCE-only forcing into a large one -- so the common four are measured too, as amplifier tests.
% MEASURED, not assumed: the demand leg's gearing is au_n_mkt_w*au_n_hat_y/au_w_qn_nm = 0.644*0.257/0.583
% = 0.2839 against the backward 0.257, i.e. 1.10x. NOT a unit seam. The real-wage leg is NEW in MCE.
%
% ⚠⚠ ONE CONFOUND, NAMED UP FRONT AND NOT DESIGNED AWAY. pf_uref_auspac.m:25 forces au_nlive = 0 ON THE REFERENCE
% SOLVE ONLY. So zeroing au_nlive (or au_n_mkt_w -- they multiply the same product, so EITHER kills it in BOTH the
% main and the reference solve) also removes that part of the reference-vs-main model mismatch of §1.-479/-480.
% S1 therefore CANNOT separate "the live target" from "the reference mismatch" on its own, and this probe does not
% claim it can. ⭐ au_n_rw is NOT forced by pf_uref_auspac, so S2 kills ONLY the real-wage leg and leaves the demand
% leg AND its reference mismatch fully intact -- S1 vs S2 is what apportions the two legs.
% ⚖ The reference mismatch as the SUPPLY-ARM cause is already substantially ruled out at §1.-485 (m=2 cleans the
% reference 3.9-6.2x, 118 rows move, ZERO verdicts flip), which is why this row spends its solves on the target's
% CONTENT rather than re-chasing the reference (DO-NOT-RE-CHASE, prompt §4).
%
% ⚖ PRE-REGISTERED -- WHAT IS MEASURED AND HOW IT IS READ, NEVER WHAT IT WILL SAY:
%   A switch ATTRIBUTES the split on an arm iff, against that switch's OWN no-shock reference, the arm's
%   |miss| on BOTH AU_U_GAP and AU_LFP_GAP falls below the LR1/LR2 gap tolerance TOLG = 0.05 pp
%   (lr_probe.m:514, principal ruling R67) while its own no-shock GAP drift stays flat.
%   A switch is an AMPLIFIER iff both misses shrink by >= 2x without crossing that bar.
%   A switch is INERT iff both misses move < 10 %. Anything else is reported verbatim and adjudicated by hand.
% ⚠ au_phi_lfp is EXPECTED-ADVERSE by §1.-474 (measured STABILISING) -- it is measured to attribute, NOT to fix,
%   and a worse number there is a RESULT, not a failure of the row.
% ⛔ NO PREDICTION OF ANY SIGN OR MAGNITUDE IS REGISTERED HERE. The identities above choose the objects; they do
%   not license a forecast of the outcome in a general-equilibrium model.
%
% CWD CONTRACT: CWD = auspac/model, as lr_probe and n22a.
% ⚠ CALL IT BY NAME, NOT VIA run() -- run() temporarily cd's to the script's own folder and the assert fires.

assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'n22j: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
rep = fullfile(root,'probes','n22j_supply_split_report.txt');
global M_ options_ %#ok<NUSED>
T = 200; H = T/2;

fid = fopen(rep,'w'); frep = @(varargin) fprintf(fid, varargin{:});
cleanupFid = onCleanup(@() fclose(fid));   % ⭐ an incomplete artefact must still be a readable one
[~,sha]  = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
[~,shaM] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint_mce.mod', repo));
frep('ROW N2.2j -- MCE SUPPLY-ARM LABOUR SPLIT, ATTRIBUTED BY CHANNEL SWITCH. MEASURES; FIXES NOTHING.\n');
frep('stamp %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('consumption_joint.mod %s | consumption_joint_mce.mod %s | T=%d, reads at Q%d and Q%d\n', ...
     strtrim(sha(1:min(12,end))), strtrim(shaM(1:min(12,end))), T, H, T);
frep('env: AUSPAC_UREF_MULT=[%s] AUSPAC_WAGE_SLACK=[%s] (both EMPTY = the default, byte-identical build)\n\n', ...
     getenv('AUSPAC_UREF_MULT'), getenv('AUSPAC_WAGE_SLACK'));

dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
S0 = pf_exhibit_setup(T/2);   % ⚠ ONCE: the terminal is the BASE model's fixed point for every switch (n22a's note)

% ---- the two SUPPLY arms, defined EXACTLY as lr_probe.m:93/97 define them ---------------------------------
ARMS = struct( ...
  'id',   {'eps_pop_bar_B',                          'eps_eff_bar'}, ...
  'wall', {'LR1',                                    'LR2'}, ...
  'exo',  {{'AU_POP_L','AU_NSUP_L','AU_LSUP_L'},     {'AU_EFF_L'}}, ...
  'size', {0.01,                                     0.01}, ...
  'note', {'population +1 %: heads, trend heads, trend hours together', 'labour-augmenting efficiency +1 %'});

% ---- the switch ladder ------------------------------------------------------------------------------------
% S2 NESTS INSIDE S1 (au_n_rw sits inside the bracket au_nlive multiplies), so S1 minus S2 is the demand leg.
SW = { ...
 'BASE',                '',              NaN, 'control: every parameter at its compiled value'; ...
 'no live N target',    'au_nlive',      0,   'MCE-only live employment target OFF (BOTH legs) -- see confound note'; ...
 'no RW leg',           'au_n_rw',       0,   'ONLY the real-wage leg OFF; demand leg AND its reference mismatch intact'; ...
 'no Okun lfp',         'au_phi_lfp',    0,   'the U<->LFP loop damper (EXPECTED-ADVERSE, §1.-474)'; ...
 'K out of potential',  'au_ces_alpha',  0,   'the AU_KB_NM -> potential edge cut (⚠ moves POTENTIAL''s LEVEL)'; ...
 'no user cost',        'sigma_nm_w',    0,   'user cost -> the investment target'};

% ---- objects. UNITS ARE lr_probe.m:450-505's OWN DISPATCH, reproduced with the bridges VISIBLE -------------
% walled objects carry their LR1/LR2 requirement (lr_probe.m:524-543); diagnostics carry NaN and are never scored.
%   {key, unit, kind, req_LR1, req_LR2}    kind: 'dl' = 100*dlog(level); 'dv100' = 100*(P1-P0); 'dv' = P1-P0
OBJ = { ...
 'AU_N',            '%',  'dl',    1.00,  0.00; ...   % ⚠ LR2 wants AU_N = 0 (lr_probe.m:532), LR1 wants +1
 'AU_YER',          '%',  'dl',    1.00,  1.00; ...
 'AU_KB_NM',        '%',  'dl',    1.00,  1.00; ...
 'AU_YSTAR_L',      '%',  'dv100', 1.00,  1.00; ...   % log level, FRACTION -> %
 'AU_RW_L',         '%',  'dv100', 0.00,  0.00; ...
 'real_wage',       '%',  'rw',    0.00,  1.00; ...   % 100*dlog(AU_W) - 100*dlog(AU_PQ_NM)
 'AU_U_GAP',        'pp', 'dv',    0.00,  0.00; ...   % PERCENT class already -- NO bridge
 'AU_LFP_GAP',      'pp', 'dv100', 0.00,  0.00; ...   % FRACTION class -> pp
 'AU_H_GAP',        'pp', 'dv100', 0.00,  0.00; ...
 'AU_Y_GAP',        'pp', 'dv100', 0.00,  0.00; ...
 'AU_YHAT_NM_DEM',  'pp', 'dv100', 0.00,  0.00; ...
 'AU_N_LEVEL',      'pp', 'dv100', NaN,   NaN;  ...   % DIAGNOSTIC: the loop's ONLY forcing
 'AU_NSTAR_L',      '%',  'dv100', NaN,   NaN;  ...   % DIAGNOSTIC: +1 % by construction on LR1
 'AU_N_O',          '%',  'dv100', NaN,   NaN;  ...   % DIAGNOSTIC: the target's LEVEL anchor
 'AU_N_HAT',        '%',  'dv100', NaN,   NaN;  ...   % DIAGNOSTIC: the target's GAP part (the MCE-only equation)
 'AU_N_TARGET',     '%',  'dv100', NaN,   NaN};       % DIAGNOSTIC: AU_N_O + AU_N_HAT*au_n_hat_w

NEED = unique([OBJ(:,1); {'AU_W';'AU_PQ_NM'}]);        % raw endogenous to pull off each path
NEED = NEED(~strcmp(NEED,'real_wage'));

% ⭐ EVERY name this probe reads must BE in the compiled MCE model. paths_of/isfield SILENTLY SKIP a missing
% one, which would print a short report that LOOKS complete -- the "name what your instrument cannot see"
% discipline, wired as an assert rather than trusted.
missing = NEED(~ismember(NEED, M_.endo_names));
assert(isempty(missing), 'n22j: not endogenous in the compiled MCE model: %s', strjoin(missing.', ', '));
for k = 1:numel(ARMS)
    miss_x = ARMS(k).exo(~ismember(ARMS(k).exo, S0.xnames));
    assert(isempty(miss_x), 'n22j: arm %s names a non-exogenous: %s', ARMS(k).id, strjoin(miss_x, ', '));
end
frep('OBJECT/EXO PRESENCE: all %d endogenous and all arm exogenous found in the compiled MCE model.\n\n', numel(NEED));

frep('LADDER (%d switches x %d supply arms). S2 nests in S1: (S1 - S2) = the demand leg.\n', size(SW,1), numel(ARMS));
for s = 1:size(SW,1), frep('  %-20s %-14s %s\n', SW{s,1}, SW{s,2}, SW{s,4}); end
frep(['\nrow format: N22J | switch | arm | object | unit | Q%d | Q%d | required@T | miss | flag\n' ...
      '  miss = dev@T - required; flag MISS>tol only for WALLED objects (TOLQ=0.05 %%, TOLG=0.05 pp); "-" = diagnostic.\n\n'], H, T);

iphi = find(strcmp(M_.param_names,'au_phi_lfp'),1);
drBASE = NaN;   % set from switch 1 (BASE); the drift bar is relative to it
orig = containers.Map();
for s = 1:size(SW,1)
    nm = SW{s,1}; pn = SW{s,2}; pv = SW{s,3};
    if ~isempty(pn)
        ip = find(strcmp(M_.param_names, pn), 1);
        assert(~isempty(ip), 'n22j: %s is not a compiled parameter of the MCE model', pn);
        if ~isKey(orig, pn), orig(pn) = M_.params(ip); end
        M_.params(ip) = pv;
        frep('=== SWITCH %-20s : %s %.6g -> %.6g\n', nm, pn, orig(pn), pv);
    else
        frep('=== %-27s : every parameter at its compiled value\n', nm);
    end
    phi = M_.params(iphi);    % ⚠ read AFTER the switch: S3 sets it to 0 and IDENT-U must use the LIVE value

    % ---- this switch's OWN no-shock reference, re-solved (§1.-474) -----------------------------------------
    b0 = S0.fullb; b0.guess = S0.oo2T0.endo_simul;
    [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
    if ~(d0.ok && d0.relres < 1e-10)
        frep('  ⛔ no-shock reference did not converge (ok %d relres %.2e) -- SWITCH NOT MEASURED\n\n', d0.ok, d0.relres);
        if ~isempty(pn), M_.params(find(strcmp(M_.param_names,pn),1)) = orig(pn); end, continue
    end
    P0 = paths_of(oo0, NEED, S0.a.mlP, T);
    % ⚠ GAP-object drift, never a LEVEL one: levels carry BGP growth and fire on the control itself (n22a pass 1's
    % defective detector). Gaps are flat at zero on a no-shock path BY CONSTRUCTION.
    dr = 0;
    for v = {'AU_Y_GAP','AU_U_GAP','AU_YHAT_NM_DEM'}
        if isfield(P0,v{1}), dr = max(dr, abs(P0.(v{1})(T) - P0.(v{1})(H))); end
    end
    % ⚠⭐ THE BAR IS CALIBRATED AGAINST THE CONTROL, NOT TYPED. The BASE no-shock path is NOT exactly flat --
    % n22a measured its drift at 0.0211 and this probe reproduces 0.021052 -- so an absolute bar tighter than that
    % FIRES ON ITS OWN CONTROL and measures nothing (n22a pass 1's defect, in a new disguise; and the standing
    % lesson "check a new threshold against your OWN earlier measurements before registering it", §1.-481's P3).
    % First pass of THIS probe was written with 5e-4 and did exactly that. The bar is n22a's 0.05, and additionally
    % RELATIVE to the control: a switch is flagged only if its drift is >= 3x the BASE drift measured in this run.
    if s == 1, drBASE = dr; end
    drBar = max(0.05, 3*drBASE);
    frep('  no-shock reference: relres %.2e | NO-SHOCK GAP DRIFT |Q%d-Q%d| = %.6f (bar %.4f = max(0.05, 3x BASE %.6f)) %s\n', ...
         d0.relres, T, H, dr, drBar, drBASE, ...
         tern(dr > drBar, '<- ⛔ TERMINAL INCONSISTENT FOR THIS SWITCH: rows below are UNRELIABLE', '<- flat, rows readable'));

    for k = 1:numel(ARMS)
        a = S0.a;
        a.ishk = find(ismember(S0.xnames, ARMS(k).exo));
        if numel(a.ishk) ~= numel(ARMS(k).exo) || ~all(S0.a.x2p(a.ishk) > 0)
            frep('  N22J | %-20s | %-14s | REFUSED: an exogenous of the arm is not mapped into the MCE model\n', nm, ARMS(k).id); continue
        end
        a.shock = ARMS(k).size; a.shape = ones(T,1);   % kind='level' (lr_probe shape_of): a PERMANENT shift
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
        [oo1, d1] = pf_solve_auspac(T, a, b1);
        if ~(d1.ok && d1.relres < 1e-10)
            frep('  N22J | %-20s | %-14s | REFUSED (ok %d relres %.2e)\n', nm, ARMS(k).id, d1.ok, d1.relres); continue
        end
        P1 = paths_of(oo1, NEED, S0.a.mlP, T);
        X = struct();
        for v = 1:size(OBJ,1)
            key = OBJ{v,1};
            switch OBJ{v,3}
              case 'dl',    if ~isfield(P1,key), continue, end, x = 100*(log(P1.(key)) - log(P0.(key)));
              case 'dv100', if ~isfield(P1,key), continue, end, x = 100*(P1.(key) - P0.(key));
              case 'dv',    if ~isfield(P1,key), continue, end, x = P1.(key) - P0.(key);
              case 'rw',    x = 100*(log(P1.AU_W)-log(P0.AU_W)) - 100*(log(P1.AU_PQ_NM)-log(P0.AU_PQ_NM));
            end
            X.(key) = x;
            req = OBJ{v, 3 + k};  tol = tern(strcmp(OBJ{v,2},'pp'), 0.05, 0.05);
            if isnan(req)
                frep('  N22J | %-20s | %-14s | %-15s | %-3s | Q%d %+10.4f | Q%d %+10.4f | %10s | %8s | -\n', ...
                     nm, ARMS(k).id, key, OBJ{v,2}, H, x(H), T, x(T), 'diag', '-');
            else
                miss = x(T) - req;
                frep('  N22J | %-20s | %-14s | %-15s | %-3s | Q%d %+10.4f | Q%d %+10.4f | %+10.2f | %+8.4f | %s\n', ...
                     nm, ARMS(k).id, key, OBJ{v,2}, H, x(H), T, x(T), req, miss, tern(abs(miss) > tol, 'MISS', 'ok'));
            end
        end
        % ---- the two identities. A residual here impeaches THIS PROBE'S UNITS, not the model. ---------------
        if all(isfield(X, {'AU_U_GAP','AU_LFP_GAP','AU_N_LEVEL'}))
            rU = X.AU_U_GAP(T) - (phi*X.AU_LFP_GAP(T) - X.AU_N_LEVEL(T));
            frep('  IDENT-U | %-20s | %-14s | U_GAP %+9.4f == phi %.3g * LFP %+9.4f - NLVL %+9.4f | resid %+.3e %s\n', ...
                 nm, ARMS(k).id, X.AU_U_GAP(T), phi, X.AU_LFP_GAP(T), X.AU_N_LEVEL(T), rU, tern(abs(rU)>1e-6,'<- ⛔ UNIT READING WRONG','ok'));
        end
        if all(isfield(X, {'AU_N_LEVEL','AU_N','AU_NSTAR_L'}))
            rN = X.AU_N_LEVEL(T) - (X.AU_N(T) - X.AU_NSTAR_L(T));
            frep('  IDENT-N | %-20s | %-14s | NLVL %+9.4f == N %+9.4f - NSTAR %+9.4f            | resid %+.3e %s\n', ...
                 nm, ARMS(k).id, X.AU_N_LEVEL(T), X.AU_N(T), X.AU_NSTAR_L(T), rN, tern(abs(rN)>1e-6,'<- ⛔ UNIT READING WRONG','ok'));
        end
    end
    frep('\n');
    if ~isempty(pn), M_.params(find(strcmp(M_.param_names,pn),1)) = orig(pn); end
end
frep('N2.2j SUPPLY-SPLIT CHANNEL PROBE: DONE (%d switches x %d supply arms)\n', size(SW,1), numel(ARMS));
fprintf('n22j: done -> %s\n', rep);

function s = tern(c,a,b)
if c, s = a; else, s = b; end
end

function P = paths_of(oo, V, mlP, T)
global M_
P = struct();
for i = 1:numel(V)
    ix = find(strcmp(M_.endo_names, V{i}), 1);
    if ~isempty(ix), P.(V{i}) = oo.endo_simul(ix, mlP+(1:T)).'; end
end
end
