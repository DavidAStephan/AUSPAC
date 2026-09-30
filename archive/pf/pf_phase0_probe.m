% pf_phase0_probe.m -- PFMODE Phase-0 feasibility probe (register 1.-65 scope -> 1.-66).
%
% Run from repo root:  matlab -sd archive -batch "pf_phase0_probe"
% CWD convention: writes 'pf/...'-prefixed, loads bare. Script (not function): dynare.m
% evalin('base')s the driver, so M_/options_/oo_ land in the base workspace this script shares.
%
% What it does, in order:
%   A. Compile REGIME=1 PFMODE=0, capture the fresh R1 stoch_simul IRFs (the G1 reference --
%      re-derived here, never read from a doc or pin header).
%   B. Compile REGIME=1 PFMODE=1 (unknown #1: preprocessor acceptance of perfect_foresight_*
%      alongside log_trend_var/log_deflator). The compile itself runs steady + a zero-path
%      400q PF solve -- the R4 check: the solver must return the steady state everywhere.
%   C. E1: unanticipated 100bp eps_i, PF vs stoch IRF (G1), plus a 1bp run -- the relative
%      gap must SHRINK with shock size (CES curvature is the only nonlinearity).
%   D. G3: horizon insensitivity, periods 300 vs 600, paths over Q1-200 invariant.
%   E. G4: permanent shock eps_tot_perm -- jumpers revert, I(1) accumulators PARK.
%
% R6 (verbatim from the scope): PF will happily solve things the stochastic gates would refuse.
% PFMODE results are SCENARIO EXHIBITS, NEVER GATE EVIDENCE: no pin, no battery item, no
% conformance verdict may cite a PF path where a stochastic object exists.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

report = fopen('pf/pf_phase0_report.txt','w');
fprintf(report, 'PFMODE Phase-0 probe -- %s\n', datestr(now,'yyyy-mm-dd HH:MM'));
fprintf(report, 'Measurements only; asserting gates are pf_gates.m (Phase 1).\n\n');

%% ---------- A. Reference: fresh R1 stoch_simul IRF (PFMODE=0) ----------
fprintf('=== A: compiling REGIME=1 PFMODE=0 for the reference IRF ===\n');
t0 = tic;
dynare au_pac.mod -DREGIME=1 nograph
t_compile_r1 = toc(t0);

ref = struct();
ref.irfs       = oo_.irfs;
ref.endo_names = M_.endo_names;
ref.exo_names  = M_.exo_names;
ixa = find(strcmp(M_.exo_names,'eps_i'));
ref.sd_eps_i   = sqrt(M_.Sigma_e(ixa,ixa));
ixa = find(strcmp(M_.exo_names,'eps_tot_perm'));
ref.sd_eps_tot_perm = sqrt(M_.Sigma_e(ixa,ixa));
ref.ys = oo_.dr.ys;
save('pf/pf_r1_ref_irf.mat','-struct','ref');
fprintf(report, 'A. R1 PFMODE=0 compile+stoch_simul: %.1f s. sd(eps_i)=%g, sd(eps_tot_perm)=%g\n', ...
        t_compile_r1, ref.sd_eps_i, ref.sd_eps_tot_perm);

%% ---------- B. Unknown #1: compile REGIME=1 PFMODE=1 ----------
fprintf('=== B: compiling REGIME=1 PFMODE=1 (unknown #1 resolves here) ===\n');
t0 = tic;
dynare au_pac.mod -DREGIME=1 -DPFMODE=1 nograph
t_compile_pf = toc(t0);
fprintf(report, 'B. R1 PFMODE=1 compile + steady + zero-path 400q PF solve: %.1f s.\n', t_compile_pf);
fprintf(report, '   UNKNOWN #1 RESOLVED: preprocessor + solver accepted perfect_foresight_* alongside\n');
fprintf(report, '   log_trend_var/log_deflator declarations. [stated]\n');

maxlag = M_.maximum_lag;
ss     = oo_.steady_state;
fprintf(report, '   endo=%d exo=%d maximum_lag=%d maximum_lead=%d\n', ...
        M_.endo_nbr, M_.exo_nbr, maxlag, M_.maximum_lead);

% Jumper inventory: endos appearing with a lead (D5 says 11 stationary gaps in R1)
jump_idx = find(M_.lead_lag_incidence(end,:) ~= 0);
fprintf(report, '   lead-carrying endos (%d): %s\n', numel(jump_idx), strjoin(M_.endo_names(jump_idx)', ' '));

% R4: the compile-time zero-path solve must return the steady state everywhere.
zero_dev = max(max(abs(oo_.endo_simul - ss)));
fprintf(report, '   R4 zero-path check: max|endo_simul - ss| = %.3e (must be ~0: the SS is then a\n', zero_dev);
fprintf(report, '   genuine equilibrium of the stacked nonlinear system). max|ss| = %.4g\n\n', max(abs(ss)));
if zero_dev > 1e-6
    fclose(report);
    error('pf_phase0_probe: zero-path PF solve did not return the steady state (max dev %.3e) -- R4 FAIL, stopping.', zero_dev);
end

ix_eps_i  = find(strcmp(M_.exo_names,'eps_i'));
ix_eps_tp = find(strcmp(M_.exo_names,'eps_tot_perm'));

%% ---------- C. E1 + G1: 100bp and 1bp ----------
fprintf('=== C: E1 100bp / 1bp, G1 comparison ===\n');
[dev100, wall100, ok100, oo_] = pf_impulse_(M_, options_, oo_, ss, maxlag, ix_eps_i, 1.00, 400);
fprintf(report, 'C. E1 100bp (eps_i = 1.00, percent class): solver status=%d, wall=%.1f s  [unknown #2]\n', ok100, wall100);
[dev001, wall001, ok001, oo_] = pf_impulse_(M_, options_, oo_, ss, maxlag, ix_eps_i, 0.01, 400);
fprintf(report, '   E1   1bp (eps_i = 0.01):               solver status=%d, wall=%.1f s\n', ok001, wall001);

H = 200;
[mx100, md100, tab100] = irf_gap_(ref, M_.endo_names, dev100, 1.00/ref.sd_eps_i, H);
[mx001, md001, ~     ] = irf_gap_(ref, M_.endo_names, dev001, 0.01/ref.sd_eps_i, H);
fprintf(report, '   G1 rel gap vs fresh R1 stoch IRF (Q1-%d, per-var maxabs gap / maxabs irf):\n', H);
fprintf(report, '     100bp: max=%.3e median=%.3e over %d vars\n', mx100, md100, size(tab100,1));
fprintf(report, '       1bp: max=%.3e median=%.3e\n', mx001, md001);
fprintf(report, '     shrink ratio (100bp/1bp): max %.1fx, median %.1fx  (theory: ~100x if the only\n', ...
        mx100/max(mx001,eps), md100/max(md001,eps));
fprintf(report, '     deviation is CES curvature, whose RELATIVE gap is linear in shock size)\n');
fprintf(report, '   worst-10 vars at 100bp:\n');
for k = 1:min(10,size(tab100,1))
    fprintf(report, '     %-24s %.3e\n', tab100{k,1}, tab100{k,2});
end
fprintf(report, '\n');

%% ---------- D. G3: horizon insensitivity ----------
fprintf('=== D: G3 horizon insensitivity ===\n');
[dev300, w300, ok300, oo_] = pf_impulse_(M_, options_, oo_, ss, maxlag, ix_eps_i, 1.00, 300);
[dev600, w600, ok600, oo_] = pf_impulse_(M_, options_, oo_, ss, maxlag, ix_eps_i, 1.00, 600);
g3abs = max(max(abs(dev300(:,1:200) - dev600(:,1:200))));
g3den = max(max(abs(dev600(:,1:200))));
fprintf(report, 'D. G3: max abs diff Q1-200, periods 300 vs 600: %.3e (rel %.3e); status %d/%d, wall %.1f/%.1f s\n\n', ...
        g3abs, g3abs/g3den, ok300, ok600, w300, w600);

%% ---------- E. G4: permanent shock parks, jumpers revert ----------
fprintf('=== E: G4 permanent shock (eps_tot_perm) ===\n');
[devP, wP, okP, oo_] = pf_impulse_(M_, options_, oo_, ss, maxlag, ix_eps_tp, ref.sd_eps_tot_perm, 400);
ib = find(strcmp(M_.endo_names,'pcom_bar'));
fprintf(report, 'E. G4 eps_tot_perm one-period impulse (1 sd = %g): status=%d, wall=%.1f s\n', ref.sd_eps_tot_perm, okP, wP);
fprintf(report, '   pcom_bar dev: Q1=%.4g Q100=%.4g Q200=%.4g Q390=%.4g  (PARK = flat and nonzero,\n', ...
        devP(ib,1), devP(ib,100), devP(ib,200), devP(ib,390));
fprintf(report, '   never dragged to the terminal SS -- the D5 argument, empirically)\n');
fprintf(report, '   jumpers at Q395: max |dev| = %.3e (stationary gaps must revert)\n', max(abs(devP(jump_idx,395))));
fprintf(report, '   all endos at Q395: max |dev| = %.4g (I(1) levels may legitimately be nonzero)\n\n', max(abs(devP(:,395))));

%% ---------- save ----------
res = struct('dev100',dev100,'dev001',dev001,'dev300',dev300,'dev600',dev600,'devP',devP, ...
             'wall',[wall100 wall001 w300 w600 wP],'jump_idx',jump_idx, ...
             'g1',[mx100 md100 mx001 md001],'g3',[g3abs g3abs/g3den],'zero_dev',zero_dev, ...
             'endo_names',{M_.endo_names},'ss',ss,'maxlag',maxlag);
save('pf/pf_phase0_results.mat','-struct','res');
fprintf(report, 'Saved pf/pf_phase0_results.mat + pf/pf_r1_ref_irf.mat. Measurements only -- the\n');
fprintf(report, 'asserting gate script (Phase 1) sets walls from these measured values.\n');
fclose(report);
fprintf('PHASE 0 PROBE COMPLETE\n');

%% ---------- local functions (own workspace; everything passed explicitly) ----------
function [dev, wall, ok, oo_] = pf_impulse_(M_, options_, oo_, ss, maxlag, exo_ix, val, T)
    % one-period impulse `val` to exogenous column exo_ix at the first simulated quarter
    options_.periods = T;
    oo_ = perfect_foresight_setup(M_, options_, oo_);
    oo_.exo_simul(:) = 0;
    oo_.exo_simul(maxlag+1, exo_ix) = val;
    tt = tic;
    oo_ = perfect_foresight_solver(M_, options_, oo_);
    wall = toc(tt);
    ok = oo_.deterministic_simulation.status;
    dev = oo_.endo_simul(:, maxlag+1:maxlag+T) - ss;
end

function [mx, md, tab] = irf_gap_(ref, endo_names, dev, scale, H)
    % per-variable relative gap between PF deviations and the scaled stochastic IRF
    fn = fieldnames(ref.irfs);
    fn = fn(endsWith(fn,'_eps_i'));
    rows = {}; gaps = [];
    for k = 1:numel(fn)
        v  = fn{k}(1:end-6);
        iv = find(strcmp(endo_names, v));
        if isempty(iv), continue; end
        irf = ref.irfs.(fn{k})(1:H) * scale;
        m   = max(abs(irf));
        if m < 1e-12, continue; end
        g = max(abs(dev(iv,1:H) - irf(:)')) / m;
        rows{end+1,1} = v; gaps(end+1,1) = g; %#ok<AGROW>
    end
    mx = max(gaps); md = median(gaps);
    [~,srt] = sort(gaps,'descend');
    tab = [rows(srt), num2cell(gaps(srt))];
end
