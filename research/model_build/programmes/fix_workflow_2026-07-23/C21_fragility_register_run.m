% C21_fragility_register_run.m  -- Fragility Register Battery (2026-07-23, repair 2026-07-24, repair-2 2026-07-24)
%
% PURPOSE: For each "zeroed-for-stability" channel, re-enable it ALONE at its
%   documented free-estimate value and record max|eig|, gate outcome, and the
%   100bp monetary yhat_au trough under REGIME=0 and REGIME=2.
%
%   REPAIR (2026-07-24): Added reversion gate. For beta_cl and psi_dw the
%   documented hazard is LONG-HORIZON REVERSION/SIGN-FLIP, not a trough or
%   eigenvalue event:
%     - psi_dw=0.0119: 'Q200 non-reversion hazard' (MODEL_HISTORY_AND_FINDINGS.md:399).
%     - beta_cl=0.80: see SPEC NOTE below.
%
%   SPEC NOTE FOR BETA_CL (repair-2, 2026-07-24; REWRITTEN 2026-08-09 -- the 2026-07-24
%   text below the line is now FALSE and is kept only as history):
%   THE MODEL IS NOW NETTED. P1 F3 (2026-08-08) rewrote the three c_hat income legs into
%   RECOMPOSITION form beta_cj*(x_j(-1) - yh_inc_agg(-1)), and XM-C1 (2026-08-09) brought
%   the wealth leg in as a_c_w*(wealth_gap(-1) - yh_inc_agg(-1)). So this runner DOES now
%   perturb a netted spec -- one close in spirit to the candidate the 2026-06-19 scoping
%   rejected, but netted against the share-weighted INCOME aggregate rather than against
%   wealth alone, which is the ECB-MC OCOR identity (ecb-mc.pdf p.70).
%   THE MEASURED CONSEQUENCE: the beta_cl=0.80 hazard is GONE. At the netted spec it returns
%   hump +0.032%% R0 / +0.038%% R2 against the 0.25%% threshold and PASSES both regimes, where
%   the additive spec gave +0.240%% (R2) and, at the 2026-08-08 theta-closure vintage, +0.298%%
%   (a FAIL). A larger tilt coefficient in the netted form prices RECOMPOSITIONS, not the
%   income level, so it damps rather than amplifies. That measurement is what licensed XM-C4
%   (beta_cl 0.0716 -> 0.5135 etc., the family's adding-up ordering).
%   NOTE base_val in the channel table below is the PRE-XM-C4 baseline (0.03/0.02, A2 stage 2
%   display space); the live values are now 0.5135/0.2735/0.0937, so the beta_cl/beta_ct rows
%   are perturbations DOWNWARD from production. Retained deliberately: the register's job is
%   to keep re-testing the historically documented hazard points, not to track the baseline.
%   ---- history (2026-07-24, superseded 2026-08-09) ----
%   The scoping document WEALTH_INCOME_...2026-06-19.md:53 documented '+0.59%@Q31
%   sign-flip; BK/eig band ok throughout' for beta_cl=0.80. That measurement was
%   taken under a NETTED candidate loading form:
%     candidate: beta_cl*(wt_H_real_gap(-1) - wealth_gap(-1)) routed into LR target
%   The scoping NET VERDICT REJECTED this form. The current PRODUCTION spec is ADDITIVE:
%     production: c_hat = ... + a_c_w*wealth_gap(-1) + beta_cl*wt_H_real_gap(-1) + ...
%   (au_pac.mod:1951) with wealth entering separately. No netting exists in the model.
%   This runner perturbs the scalar beta_cl only in the ADDITIVE spec. It does NOT
%   exercise the rejected netted form. The documented +0.59% and the additive-spec
%   +0.240% (R2, beta_cl=0.80) are from different loading forms and are not directly
%   comparable. The 0.25% gate is a heuristic (2.3x baseline rebound ~0.108%), NOT
%   calibrated from the netted-spec sign-flip magnitude.
%   If the netted form is ever re-introduced, a SEPARATE test is required.
%
%   IMPORTANT CALIBRATION NOTE: The production baseline itself has a normal
%   post-trough rebound: yhat_au goes briefly positive at Q38-Q100 (max ~+0.108%)
%   before returning to zero. A binary 'post_hump = any(yhat>0 after Q20)' flag
%   fires on the baseline and is uninformative. The correct gate is:
%
%   OVERSHOOT metric: max_pos_after20 = max(yhat_au(21:H), 0) in %.
%   Threshold: FAIL if max_pos_after20 > HUMP_THRESHOLD (= 0.25%).
%     - This is ~2.3x the baseline rebound (0.108%). Heuristic for ADDITIVE spec.
%       NOT calibrated from the netted-spec +0.59%@Q31 (different loading form).
%
%   REVERSION metric: |end|/|peak| = |yhat_au(H)| / max(|yhat_au|).
%   Threshold: FAIL if |end|/|peak| > 0.10.
%     - Baseline is ~0.0000 (cleans to machine zero). Tests that IRF returns
%       to near-zero by H=400, regardless of sign.
%
%   H = 400 in both regimes (was 200).
%
% CHANNELS TESTED (all currently zeroed/clamped in au_pac.mod):
%   1. alpha_c_r   = -0.95  (FR-BDF wp1044 value; before ECB demotion)
%   2. alpha_c_r   = -1.10  (item description free-estimate)
%   3. beta_cl     =  0.80  (ECB labour-dominant weight; sign-flip trigger)
%   4. beta_cl     =  0.10  (near-reversion boundary from scoping)
%   5. beta_ct     =  0.10  (modest transfer-leg boost)
%   6. psi_dw      =  0.0119 (AU OLS; near-unit-root chain via ph_gap I(1))
%   7. psi_qm      =  0.0199 (AU OLS price-channel; spurious commodity->mining)
%   8. b3_ih       =  0.6066 (free OLS; currently shrunk to 0.2179)
%
% USAGE (run from repo root or dynare/ dir):
%   cd /Users/davidstephan/Documents/AUSPAC/dynare
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare \
%       -batch "run('/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"
%
% OUTPUT: C21_fragility_register_results.txt in the same directory as this script.
%
% RULES: DO NOT edit au_pac.mod. All overrides are in-memory via set_param_value.
%   Parameters are restored to baseline after each test point.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
% Must cd to dynare/ so that au_pac.mod is found and generated +au_pac/ is on path
cd('/Users/davidstephan/Documents/AUSPAC/dynare');

OUTFILE = '/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_results.txt';
fid = fopen(OUTFILE, 'w');
pp = @(varargin) fprintf(fid, '%s\n', sprintf(varargin{:})) + fprintf('%s\n', sprintf(varargin{:}));

% Gate thresholds
H            = 400;      % IRF horizon (quarters) -- must be >=400 to catch reversion/sign-flip
HUMP_THRESH  = 0.25;     % % -- max positive overshoot after Q20 that passes; ~2.3x baseline rebound
EOP_THRESH   = 0.10;     % |end|/|peak| ratio threshold
IRF_BOUND    = 2.0;      % % -- trough absolute bound
SGAP_BOUND   = 5.0;      % % -- s_gap absolute bound
CPI_BOUND    = 0.15;     % fraction -- nominal CPI bound
WAGE_BOUND   = 0.50;     % fraction -- nominal wage bound

pp('C21 FRAGILITY REGISTER BATTERY -- 2026-07-24 (repair: H=%d, overshoot+reversion gates added)', H);
pp('=========================================================================================');
% BASELINES ARE READ FROM THE PIN FILE, NOT RETYPED (2026-08-11, workflow W7).
% They used to be hardcoded as "REGIME=0 yhat_au -0.3388%@Q7, max|eig|=1.000000" and
% "REGIME=2 -0.3861%@Q7, 1.087546". By 2026-08-11 the live values were -0.5486% and 1.090631 --
% the header had silently decoupled from the model, which is the exact failure mode the project
% has hit three times ("Never hardcode pin values into scripts or doc headers -- read them from
% the pin file"). These lines are informational context for the gate thresholds below; the
% THRESHOLDS themselves (IRF_BOUND, HUMP_THRESH, EOP_THRESH) are deliberate constants and are
% NOT read from the pins.
pinfile = '/Users/davidstephan/Documents/AUSPAC/dynare/pins/CURRENT_IRF_PINS.txt';
if isfile(pinfile)
    ptxt = fileread(pinfile);
    tok = regexp(ptxt, '100bp eps_i:\s*yhat_au peak\s*(-?\d+\.?\d*)%\s*@Q(\d+)', 'tokens', 'once');
    if ~isempty(tok)
        pp('Baseline (from CURRENT_IRF_PINS.txt): REGIME=0 yhat_au %s%%@Q%s', tok{1}, tok{2});
    else
        pp('Baseline: could not parse yhat_au from CURRENT_IRF_PINS.txt -- pin format changed?');
    end
else
    pp('Baseline: CURRENT_IRF_PINS.txt NOT FOUND -- run repin_irf; baselines below are unverified.');
end
pp('Baseline natural rebound: max_pos_after_Q20 ~ +0.108%% (Q68, REGIME=0) [heuristic, sets HUMP_THRESH]');
pp(' ');
pp('Gate criteria (applied uniformly to all channels):');
pp('  R0: max|eig|<=1+1e-6 AND |yhat_au_trough|<%.1f%% AND |s_gap|<%.1f%%', IRF_BOUND, SGAP_BOUND);
pp('      AND max_pos_after20 < %.2f%%  (overshoot gate; baseline rebound ~0.108%%)', HUMP_THRESH);
pp('      AND |end|/|peak| <= %.2f    (reversion gate; baseline ~0.0000)', EOP_THRESH);
pp('  R2: n_exp==nfwd (determinacy) AND the same IRF/overshoot/reversion criteria.');
pp('      NO eigenvalue band: it was a stale copy of check_bk.m''s, and check_bk.m has since');
pp('      split that band into determinacy (bk_ok) + a drift tripwire. A drift tripwire is the');
pp('      WRONG test here -- this runner perturbs parameters, so every point drifts by design.');
pp('      max|eig| is REPORTED for every channel but is not a pass/fail criterion. See the note');
pp('      at the R2 baseline below.');
pp(' ');
pp('Overshoot gate rationale: HUMP_THRESH=%.2f%% ~ 2.3x baseline rebound; far below the', HUMP_THRESH);
pp('  documented beta_cl=0.80 hazard (+0.59%%@Q31 from scoping; the sign-flip concern).');
pp('  A binary post_hump flag is uninformative because the production baseline also has');
pp('  yhat_au>0 briefly at Q38-Q100 as rates normalize (this is physically expected).');
pp(' ');

%% ---- fragility channels definition ----
% columns: label, param_name, free_value, baseline_value, note
channels = { ...
  'alpha_c_r=-0.95',  'alpha_c_r',  -0.95,   0.0,    'FR-BDF wp1044 PV(r_LH); before ECB demotion'; ...
  'alpha_c_r=-1.10',  'alpha_c_r',  -1.10,   0.0,    'Item free-estimate; dominant MCE explosion amplifier'; ...
  'beta_cl=0.80',     'beta_cl',     0.80,   0.03,   'ECB labour-dominant weight. SPEC NOTE (2026-08-09): the spec is NOW NETTED -- beta_cl*(wt_H_real_gap-yh_inc_agg), P1 F3 + XM-C1 -- and the documented hazard is GONE (hump +0.032%% R0 / +0.038%% R2 vs 0.25%%, PASS both regimes, against +0.240%% additive). That measurement licensed XM-C4. base_val 0.03 is the PRE-XM-C4 baseline; live beta_cl is 0.5135, so this row now perturbs DOWNWARD.'; ...
  'beta_cl=0.10',     'beta_cl',     0.10,   0.03,   'Borderline: scoping |end|/peak=0.124>0.10 (earlier model)'; ...
  'beta_ct=0.10',     'beta_ct',     0.10,   0.02,   'Transfer-leg moderate boost; countercyclical amplifier'; ...
  'psi_dw=0.0119',    'psi_dw',      0.0119, 0.0,    'AU OLS; Q200 non-reversion hazard (MODEL_HISTORY:399)'; ...
  'psi_qm=0.0199',    'psi_qm',      0.0199, 0.0,    'AU OLS price; spurious commodity->mining->GDP chain'; ...
  'b3_ih=0.6066',     'b3_ih',       0.6066, 0.2179, 'Free OLS (t=1.21 insig); currently shrunk to 0.2179'; ...
};
Nch = size(channels,1);

% Result storage:
% R0: {label, fval, maxeig, gate_eig, yhat_trough, yhat_q, end_over_peak, max_pos_after20, gate_overall}
% R2: {label, fval, maxeig, bk_ok, [eig column RETIRED->NaN], yhat_trough, yhat_q, end_over_peak, max_pos_after20, gate_overall}
R0_results = cell(Nch, 9);
R2_results = cell(Nch, 10);

%% ============================================================
%%  REGIME=0 (VAR -- purely backward)
%% ============================================================
pp('=== COMPILING au_pac REGIME=0 ===');
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
n = M_.endo_nbr; ne = M_.exo_nbr;
maxres0 = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'C21_R0', 'assert', false);
pp('SS residual: %.3e', maxres0);

% --- baseline R0 ---
[bsl0_eig, bsl0_gate, bsl0_tr, bsl0_q, bsl0_sg, bsl0_nom, bsl0_eop, bsl0_maxpos] = eval_regime0(M_, oo_, H, CPI_BOUND, WAGE_BOUND);
pp('R0 baseline: max|eig|=%.6f gate_eig=%d trough=%+.4f%%@Q%d s_gap=%+.4f%% nom=%d |end|/|peak|=%.4f max_pos_after20=%+.4f%%', ...
   bsl0_eig, bsl0_gate, bsl0_tr, bsl0_q, bsl0_sg, bsl0_nom, bsl0_eop, bsl0_maxpos);
% BASELINE SELF-ASSERT + HEADROOM REPORT (2026-08-04). See the long note at the R2 band below for
% why: the R2 arm went vacuous for two days because nothing checked whether the UNPERTURBED model
% already failed a gate criterion. The overshoot criterion is the one at risk here -- the pinned
% baseline rebound in this file's header is +0.108% against HUMP_THRESH=0.25%, but it MOVES with
% the model, so print the live margin every run instead of trusting the pinned figure.
pp('R0 baseline headroom: overshoot %.4f%% / %.2f%% thresh (%.0f%% consumed) ; reversion %.4f / %.2f (%.0f%% consumed)', ...
   bsl0_maxpos, HUMP_THRESH, 100*bsl0_maxpos/HUMP_THRESH, bsl0_eop, EOP_THRESH, 100*bsl0_eop/EOP_THRESH);
if ~(~isnan(bsl0_eig) && bsl0_gate && ~isnan(bsl0_eop) && bsl0_eop <= EOP_THRESH && ...
     ~isnan(bsl0_maxpos) && bsl0_maxpos < HUMP_THRESH)
    pp('!! R0 ARM VACUOUS ON AT LEAST ONE CRITERION: the BASELINE itself fails it, so that criterion');
    pp('!! cannot discriminate between channels and the R0 GATE column must not be read as fragility.');
elseif bsl0_maxpos > 0.75*HUMP_THRESH
    pp('!! R0 OVERSHOOT MARGIN THIN: baseline is at %.0f%% of HUMP_THRESH. The next model change that', 100*bsl0_maxpos/HUMP_THRESH);
    pp('!! deepens monetary transmission may push the BASELINE through the gate and void this arm.');
end

pp(' ');
pp('--- R0 channel tests ---');
pp('%-22s %+8s  %10s  %6s  %15s  %5s  %12s  %16s  %5s', ...
   'Channel','freeVal','max|eig|','eig<=1','yhat_trough%','@Q','|end|/|peak|','max_pos_after20%','GATE');
pp(repmat('-',1,115));
for k = 1:Nch
    lbl    = channels{k,1};
    pnm    = channels{k,2};
    fval   = channels{k,3};
    bval   = channels{k,4};
    set_param_value(pnm, fval);
    try
        [meig, geig, ytr, yq, sgpk, nom_ok, eop, maxpos] = eval_regime0(M_, oo_, H, CPI_BOUND, WAGE_BOUND);
        irf_ok     = (abs(ytr) < IRF_BOUND) && (abs(sgpk) < SGAP_BOUND);
        revert_ok  = (eop <= EOP_THRESH) && (maxpos < HUMP_THRESH);
        gall       = geig && irf_ok && nom_ok && revert_ok;
        pp('%-22s %+8.4f  %.6f  %6d  %+15.4f%%  Q%3d  %12.4f  %+16.4f%%  %s', ...
           lbl, fval, meig, geig, ytr, yq, eop, maxpos, gg(gall));
        R0_results(k,:) = {lbl, fval, meig, geig, ytr, yq, eop, maxpos, gall};
    catch ME
        pp('%-22s FAIL: %s', lbl, ME.message);
        R0_results(k,:) = {lbl, fval, NaN, false, NaN, NaN, NaN, NaN, false};
    end
    set_param_value(pnm, bval);
end

%% ============================================================
%%  REGIME=2 (HYBRID -- financial markets forward)
%% ============================================================
pp(' ');
pp('=== COMPILING au_pac REGIME=2 (HYBRID) ===');
clear oo_ M_;
dynare au_pac.mod -DREGIME=2 nograph nolog noclearall fast
maxres2 = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'C21_R2', 'assert', false);
pp('SS residual: %.3e', maxres2);

% ---- R2 EIGENVALUE CRITERION: REMOVED, and deliberately so (2026-08-04) ----
%
% HISTORY, in two steps, both on 2026-08-04.
% STEP 1 -- a defect fixed. This runner carried a HARDCODED COPY of check_bk.m's band formula,
%   `max(1./disc)*(1+1e-3)` = 1.088043. check_bk.m re-based its headroom twice on 2026-08-02
%   (1e-3 -> 1.5e-3 -> 1.9e-3) and this copy was never updated, so the R2 BASELINE ITSELF
%   (1.088584 then, 1.088646 now) already sat above the stale band: eig_ok was 0 for the baseline
%   and therefore for EVERY channel, and every R2 row printed GATE=FAIL regardless of merit. The
%   whole R2 arm had been vacuous for two days while emitting a full-looking table.
% STEP 2 -- the copied concept itself retired. check_bk.m's single eigenvalue band was SPLIT into
%   (a) bk_ok, the determinacy test (n_exp == nsfwrd), and (b) a two-sided DRIFT TRIPWIRE pinned to
%   the measured jumper root. See check_bk.m and ROOT_DISPLACEMENT_RULING.md §4.
%
% A DRIFT TRIPWIRE IS THE WRONG TEST FOR THIS RUNNER, and importing it would recreate the vacuity
% in a new form. C21 exists to PERTURB parameters to their free-estimate values and ask whether the
% model stays sound. Every such perturbation moves the jumper root by construction, so a tripwire
% pinned to the unperturbed root would fire on all eight channels and discriminate nothing --
% exactly the failure mode Step 1 fixed. The band was never measuring fragility here; it was
% measuring "is this the committed model", which is not the question.
%
% WHAT REPLACES IT: nothing new. The R2 gate now rests on the criteria that actually bear on
% fragility -- bk_ok (determinacy, already computed by eval_regime2), IRF magnitude, the nominal
% block, reversion, and the overshoot gate. Verified 2026-08-04 that dropping the eigenvalue
% criterion changes NO verdict: the three channels that fail (alpha_c_r x2, beta_cl=0.80) all fail
% on IRF magnitude (-2.73%, -2.96% against IRF_BOUND=2.0) or overshoot (0.4610 against 0.25), not
% on the eigenvalue. max|eig| is still REPORTED for every channel, and remains the right thing to
% read when adjudicating -- it is simply no longer a pass/fail criterion here.
% --- baseline R2 ---
[bsl2_eig, bsl2_nexp, bsl2_nfwd, bsl2_bk, bsl2_tr, bsl2_q, bsl2_sg, bsl2_nom, bsl2_eop, bsl2_maxpos] = ...
    eval_regime2(M_, oo_, options_, H, CPI_BOUND, WAGE_BOUND);
pp('R2 baseline: max|eig|=%.6f n_exp=%d nfwd=%d bk=%d trough=%+.4f%%@Q%d nom=%d |end|/|peak|=%.4f max_pos_after20=%+.4f%%', ...
   bsl2_eig, bsl2_nexp, bsl2_nfwd, bsl2_bk, bsl2_tr, bsl2_q, bsl2_nom, bsl2_eop, bsl2_maxpos);
% BASELINE SELF-ASSERT (2026-08-04): if the UNPERTURBED model already violates a gate criterion,
% that criterion cannot discriminate between channels and the arm is vacuous. Report in-band and
% loudly rather than error() -- this runner must always produce a complete register table. The
% eigenvalue half of this assert was retired with the band itself (see the note above); what
% remains are the criteria the R2 gate still uses.
if ~(~isnan(bsl2_bk) && bsl2_bk)
    pp('!! R2 ARM VACUOUS: the BASELINE fails BK (n_exp=%d vs nsfwrd=%d), so every R2 verdict below', bsl2_nexp, bsl2_nfwd);
    pp('!! is FAIL by construction. Fix the model before reading the R2 column.');
end
if ~(~isnan(bsl2_eop) && bsl2_eop <= EOP_THRESH && ~isnan(bsl2_maxpos) && bsl2_maxpos < HUMP_THRESH)
    pp('!! R2 REVERSION/OVERSHOOT ARM VACUOUS: baseline eop=%.4f (thresh %.2f), max_pos_after20=%+.4f%% (thresh %.2f%%).', ...
       bsl2_eop, EOP_THRESH, bsl2_maxpos, HUMP_THRESH);
end

pp(' ');
pp('--- R2 channel tests ---');
pp('%-22s %+8s  %10s  %5s  %5s  %15s  %5s  %12s  %16s  %5s', ...
   'Channel','freeVal','max|eig|','BK_ok','(eig)','yhat_trough%','@Q','|end|/|peak|','max_pos_after20%','GATE');
pp(repmat('-',1,125));
for k = 1:Nch
    lbl    = channels{k,1};
    pnm    = channels{k,2};
    fval   = channels{k,3};
    bval   = channels{k,4};
    set_param_value(pnm, fval);
    try
        [meig, nexp, nfwd, bk_ok, ytr, yq, sgpk, nom_ok, eop, maxpos] = eval_regime2(M_, oo_, options_, H, CPI_BOUND, WAGE_BOUND);
        irf_ok     = ~isnan(ytr)  && (abs(ytr) < IRF_BOUND) && ~isnan(sgpk) && (abs(sgpk) < SGAP_BOUND);
        revert_ok  = ~isnan(eop) && (eop <= EOP_THRESH) && ~isnan(maxpos) && (maxpos < HUMP_THRESH);
        gall       = bk_ok && irf_ok && nom_ok && revert_ok;   % NB no eigenvalue criterion -- see the note above
        pp('%-22s %+8.4f  %.6f  %5d  %5d  %+15.4f%%  Q%3d  %12.4f  %+16.4f%%  %s', ...
           lbl, fval, meig, bk_ok, NaN, ytr, yq, eop, maxpos, gg(gall));
        R2_results(k,:) = {lbl, fval, meig, bk_ok, NaN, ytr, yq, eop, maxpos, gall};
    catch ME
        pp('%-22s FAIL: %s', lbl, ME.message);
        R2_results(k,:) = {lbl, fval, NaN, false, false, NaN, NaN, NaN, NaN, false};
    end
    set_param_value(pnm, bval);
end

%% ============================================================
%%  SUMMARY REGISTER TABLE + DELTA
%% ============================================================
pp(' ');
pp('=== MASTER REGISTER TABLE ===');
pp('%-22s | %-10s | %-10s | R0_eig     | R0_GATE | R0_trough%% @Q | R0_eop  | R0_hump%% | R2_eig     | R2_BK | R2_GATE | R2_trough%% @Q | R2_eop  | R2_hump%% | delta_R0%% | delta_R2%%', ...
   'Channel', 'free_val', 'base_val');
pp(repmat('-',1,190));
for k = 1:Nch
    lbl    = channels{k,1};
    fval   = channels{k,3};
    bval   = channels{k,4};
    r0eig  = R0_results{k,3}; r0gate = R0_results{k,9};
    r0irf  = R0_results{k,5}; r0q    = R0_results{k,6};
    r0eop  = R0_results{k,7}; r0mp   = R0_results{k,8};
    r2eig  = R2_results{k,3}; r2gate = R2_results{k,10}; r2bk = R2_results{k,4};
    r2irf  = R2_results{k,6}; r2q    = R2_results{k,7};
    r2eop  = R2_results{k,8}; r2mp   = R2_results{k,9};
    d0 = NaN; d2 = NaN;
    if ~isnan(r0irf) && ~isnan(bsl0_tr), d0 = r0irf - bsl0_tr; end
    if ~isnan(r2irf) && ~isnan(bsl2_tr), d2 = r2irf - bsl2_tr; end
    pp('%-22s | %+10.4f | %+10.4f | %.6f | %-7s | %+9.4f%% Q%-3d | %7.4f | %9.4f | %.6f | %5d | %-7s | %+9.4f%% Q%-3d | %7.4f | %9.4f | %+9.4f%% | %+9.4f%%', ...
       lbl, fval, bval, r0eig, gg(r0gate), r0irf, r0q, r0eop, r0mp, ...
       r2eig, r2bk, gg(r2gate), r2irf, r2q, r2eop, r2mp, d0, d2);
end

pp(' ');
pp('=== CHANNEL NOTES ===');
for k = 1:Nch
    pp('  %s: %s', channels{k,1}, channels{k,5});
end
pp(' ');
pp('Gate summary:');
pp('  |end|/|peak| (eop): |yhat_au(H=%d)| / max|yhat_au|. Baseline ~0.000. FAIL if >%.2f.', H, EOP_THRESH);
pp('  max_pos_after20 (hump): max(yhat_au[21:%d], 0)%%. Baseline ~+0.108%%. FAIL if >%.2f%%.', H, HUMP_THRESH);
pp('  HUMP_THRESH=%.2f%% chosen as ~2.3x baseline rebound; below scoping hazard (+0.59%%@Q31).', HUMP_THRESH);
pp('  References: WEALTH_INCOME_...2026-06-19.md:53 (beta_cl), MODEL_HISTORY_AND_FINDINGS.md:399 (psi_dw).');
pp(' ');
pp('DONE. File: %s', OUTFILE);
fclose(fid);
fprintf('\nC21 fragility register COMPLETE. Results at:\n  %s\n', OUTFILE);

%% ============================================================
%%  LOCAL FUNCTIONS
%% ============================================================

function [maxeig, gate_eig, yhat_trough, yhat_q, sgap_peak, nom_ok, end_over_peak, max_pos_after20] = ...
         eval_regime0(M_, oo_, H, CPI_BOUND, WAGE_BOUND)
    % Evaluate REGIME=0 stability and IRF from current M_.params.
    % H >= 400 to catch long-horizon reversion and sign-flip hazards.
    n = M_.endo_nbr; ne = M_.exo_nbr;
    ss = oo_.dr.ys;
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
    T = -(J0 \ Jm1); R = -(J0 \ Jexo);
    ev = eig(T); maxeig = max(abs(ev));
    gate_eig = (maxeig <= 1 + 1e-6);

    stdv = sqrt(diag(M_.Sigma_e));
    ji = find(strcmp(M_.exo_names,'eps_i'),1);
    sc = 0.25 / stdv(ji);
    Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc;
    for t=2:H, Y(:,t)=T*Y(:,t-1); end
    gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:);
    yhat = gv('yhat_au')*100;
    sgap = gv('s_gap')*100;
    pi_au_v = gv('pi_au'); pi_w_v = gv('pi_w');
    [yhat_trough, yhat_q] = min(yhat);
    [sp,~] = max(abs(sgap)); sgap_peak = sgap(find(abs(sgap)==sp,1));
    nom_ok = (max(abs(pi_au_v)) < CPI_BOUND) && (max(abs(pi_w_v)) < WAGE_BOUND);

    % Reversion metric: |yhat(end)| / max|yhat|
    peak_abs = max(abs(yhat));
    if peak_abs < 1e-10
        end_over_peak = 0;
    else
        end_over_peak = abs(yhat(end)) / peak_abs;
    end

    % Overshoot metric: max positive value after Q20 (sign-flip / hump hazard)
    % Note: production baseline has natural rebound ~+0.108%; this metric captures
    % EXCESS overshoot relative to that. Gate: max_pos_after20 < HUMP_THRESH.
    if H >= 21
        max_pos_after20 = max([yhat(21:end), 0]);  % clamped at 0 (negative is fine)
    else
        max_pos_after20 = 0;
    end
end

function [maxeig, n_exp, nfwd, gate_bk, yhat_trough, yhat_q, sgap_peak, nom_ok, end_over_peak, max_pos_after20] = ...
         eval_regime2(M_, oo_, options_, H, CPI_BOUND, WAGE_BOUND)
    % Evaluate REGIME=2 stability and IRF via stoch_simul.
    % H >= 400 to catch long-horizon reversion and sign-flip hazards.
    opts = options_; opts.irf = H; opts.nograph = 1; opts.noprint = 1;
    vl = {'yhat_au','s_gap','pi_au','pi_w'};
    vl = vl(ismember(vl, M_.endo_names));
    % stoch_simul returns [info, oo_, options_, M_]
    [~, oo2, ~, M2] = stoch_simul(M_, opts, oo_, vl);
    % eigenvalues are in oo2.dr (Dynare 7 convention); nsfwrd is in M2
    if isfield(oo2,'dr') && isfield(oo2.dr,'eigval')
        ev = oo2.dr.eigval; ev = ev(isfinite(ev));
    else
        ev = [];
    end
    if isempty(ev), maxeig = NaN; else, maxeig = max(abs(ev)); end
    n_exp  = sum(abs(ev) > 1 + 1e-6);
    if isfield(M2,'nsfwrd'), nfwd = M2.nsfwrd;
    elseif isfield(M_,'nsfwrd'), nfwd = M_.nsfwrd;
    else, nfwd = NaN; end
    gate_bk = (n_exp == nfwd);

    % Use M2 if it has Sigma_e, otherwise fall back to M_
    if isfield(M2,'Sigma_e'), Muse = M2; else, Muse = M_; end
    stdv2 = Muse.Sigma_e(strcmp(Muse.exo_names,'eps_i'),strcmp(Muse.exo_names,'eps_i'));
    sc = 0.25 / sqrt(stdv2);
    get_irf = @(v,s) deal_irf(oo2, v, s, sc);
    [yv, ~] = get_irf('yhat_au','eps_i'); yv = yv*100;
    [sv, ~] = get_irf('s_gap','eps_i');   sv = sv*100;
    [pav,~] = get_irf('pi_au','eps_i');
    [pwv,~] = get_irf('pi_w','eps_i');
    if isempty(yv), yhat_trough=NaN; yhat_q=NaN;
    else, [yhat_trough, yhat_q] = min(yv); end
    if isempty(sv), sgap_peak=NaN;
    else, [~,sk]=max(abs(sv)); sgap_peak=sv(sk); end
    nom_ok = (isempty(pav)||max(abs(pav))<CPI_BOUND) && (isempty(pwv)||max(abs(pwv))<WAGE_BOUND);

    % Reversion metric: |yhat(end)| / max|yhat|
    if isempty(yv)
        end_over_peak = NaN; max_pos_after20 = NaN;
    else
        peak_abs = max(abs(yv));
        if peak_abs < 1e-10
            end_over_peak = 0;
        else
            end_over_peak = abs(yv(end)) / peak_abs;
        end
        if length(yv) >= 21
            max_pos_after20 = max([yv(21:end), 0]);
        else
            max_pos_after20 = 0;
        end
    end
end

function [vec, sc] = deal_irf(oo2, varname, shockname, sc_in)
    sc = sc_in;
    fn = [varname '_' shockname];
    if isfield(oo2,'irfs') && isfield(oo2.irfs, fn)
        vec = oo2.irfs.(fn) * sc;
    else
        vec = [];
    end
end

function v = local_getparam(pn, pv, s, d)
    ix = find(strcmp(pn, s), 1);
    if isempty(ix), v = d; else, v = pv(ix); end
end

function s = gg(g)
    if isequal(g, true) || (isnumeric(g) && g == 1), s = 'PASS';
    elseif isequal(g, false) || (isnumeric(g) && g == 0), s = 'FAIL';
    else, s = '?';
    end
end
