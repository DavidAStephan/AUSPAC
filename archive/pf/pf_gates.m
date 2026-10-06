% pf_gates.m -- PFMODE correctness gates G1/G3/G4 as error()-asserting checks (register 1.-66).
%
% Run from repo root:  matlab -sd archive -batch "pf_gates"
% Re-derives EVERYTHING it asserts in this run -- compiles the R1 reference stoch_simul IRF and
% the PFMODE=1 build, re-solves every path. It reads no saved artefact, no pin, no doc (a gate
% report is not proof the gate ran; this script produces its report only by running).
% Writes pf/pf_gates_report.txt; the LAST line is 'ALL PF GATES PASS' only if every wall held.
% ⚠ Leaves build artefacts in REGIME=1 PFMODE=1 state -- recompile R0 before the appendix
% checks or ending the session (standing trap, CLAUDE.md).
%
% Walls (correctness, a failure is a STOP) set 2026-08-20 from Phase-0 measured values with
% 3-5x headroom (measured: G1 100bp median 1.55e-3 / max-excl-junk 1.16e-2; 1bp median 5.6e-5 /
% max 8.9e-4; shrink 27.7x; T400-vs-T600 Q1-40 7.9e-5, Q1-200 3.9e-3; jumpers@Q395 3.1e-5;
% pcom_bar park diff 0.0). See research/model_build/numerics_bgp/pf_mode_implementation_2026-08-20/.
%
% G2 (PFMODE=0 json byte-identity) is NOT here: it was verified at the 2026-08-20 vintage
% (R0 json sha1 7c8d3633... identical before/after the branch landed) and is structural --
% the PFMODE defaults live BELOW the model block and the branch is macro-excluded. Re-verify
% manually if the sim-command region is edited.
%
% R6 -- PF output is a SCENARIO EXHIBIT, NEVER GATE EVIDENCE: no pin, no battery item, no
% conformance verdict may cite a PF path where a stochastic object exists. These gates assert
% the PF MACHINERY against the stochastic model, never the model against a PF path.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

fid = fopen('pf/pf_gates_report.txt','w');
fprintf(fid, 'PF gates run -- %s\n', datestr(now,'yyyy-mm-dd HH:MM'));

% ---------- reference: fresh R1 stoch_simul IRF ----------
dynare au_pac.mod -DREGIME=1 nograph
ref = struct('irfs', oo_.irfs);
ixe = find(strcmp(M_.exo_names,'eps_i'));      ref.sd_eps_i = sqrt(M_.Sigma_e(ixe,ixe));
ixe = find(strcmp(M_.exo_names,'eps_tot_perm')); ref.sd_tp   = sqrt(M_.Sigma_e(ixe,ixe));
fprintf(fid, 'reference: R1 stoch_simul recompiled fresh (sd_eps_i=%g)\n', ref.sd_eps_i);

% ---------- PFMODE build (includes steady + zero-path solve) ----------
dynare au_pac.mod -DREGIME=1 -DPFMODE=1 nograph
ss = oo_.steady_state; maxlag = M_.maximum_lag;
zero_dev = max(max(abs(oo_.endo_simul - ss)));
pf_assert(fid, zero_dev <= 1e-8, sprintf('R4 zero-path solve returns the steady state (max dev %.3e <= 1e-8)', zero_dev));
jump_idx = find(M_.lead_lag_incidence(end,:) ~= 0);
fprintf(fid, 'build: endo=%d exo=%d, %d lead-carrying endos\n', M_.endo_nbr, M_.exo_nbr, numel(jump_idx));

ix_i  = find(strcmp(M_.exo_names,'eps_i'));
ix_tp = find(strcmp(M_.exo_names,'eps_tot_perm'));

% ---------- G1: PF reproduces the R1 stochastic IRF; gap shrinks with shock size ----------
[dev100,~,ok1,oo_] = pf_impulse(M_, options_, oo_, ss, ix_i, 1.00, 400);
[dev001,~,ok2,oo_] = pf_impulse(M_, options_, oo_, ss, ix_i, 0.01, 400);
pf_assert(fid, ok1==1 && ok2==1, 'G1 solver convergence (100bp and 1bp)');
[mx1,md1] = pf_irfgap(ref.irfs, M_.endo_names, dev100, 1.00/ref.sd_eps_i, 200);
[mx0,md0] = pf_irfgap(ref.irfs, M_.endo_names, dev001, 0.01/ref.sd_eps_i, 200);
pf_assert(fid, md1 <= 5e-3, sprintf('G1 100bp median rel gap %.3e <= 5e-3', md1));
pf_assert(fid, mx1 <= 5e-2, sprintf('G1 100bp max    rel gap %.3e <= 5e-2', mx1));
pf_assert(fid, md0 <= 5e-4, sprintf('G1   1bp median rel gap %.3e <= 5e-4', md0));
pf_assert(fid, mx0 <= 5e-3, sprintf('G1   1bp max    rel gap %.3e <= 5e-3', mx0));
pf_assert(fid, md1/max(md0,eps) >= 5, sprintf('G1 gap SHRINKS with shock size (median ratio %.1fx >= 5)', md1/max(md0,eps)));

% ---------- G3: horizon insensitivity at the default T=400 (vs 600) ----------
[dev600,~,ok3,oo_] = pf_impulse(M_, options_, oo_, ss, ix_i, 1.00, 600);
pf_assert(fid, ok3==1, 'G3 solver convergence (T=600)');
d40  = max(max(abs(dev100(:,1:40)  - dev600(:,1:40))));
d200 = max(max(abs(dev100(:,1:200) - dev600(:,1:200))));
pf_assert(fid, d40  <= 1e-3, sprintf('G3 T400-vs-T600 max abs diff Q1-40  %.3e <= 1e-3', d40));
pf_assert(fid, d200 <= 2e-2, sprintf('G3 T400-vs-T600 max abs diff Q1-200 %.3e <= 2e-2 (slow near-unit-root levels: ln_rw_level et al.; measured 3.9e-3 at build)', d200));

% ---------- G4: permanent shock -- jumpers revert, I(1) accumulators PARK ----------
[devP,~,ok4,oo_] = pf_impulse(M_, options_, oo_, ss, ix_tp, ref.sd_tp, 400);
pf_assert(fid, ok4==1, 'G4 solver convergence (eps_tot_perm)');
ib = find(strcmp(M_.endo_names,'pcom_bar'));
jmax = max(abs(devP(jump_idx,395)));
park = abs(devP(ib,390) - devP(ib,100));
pf_assert(fid, jmax <= 1e-3, sprintf('G4 jumpers revert (max |dev| @Q395 %.3e <= 1e-3)', jmax));
pf_assert(fid, park <= 1e-8, sprintf('G4 pcom_bar PARKS flat (|Q390-Q100| %.3e <= 1e-8)', park));
pf_assert(fid, abs(devP(ib,390)) >= 0.5*ref.sd_tp, sprintf('G4 pcom_bar parks NONZERO (%.4g, never dragged to terminal SS)', devP(ib,390)));

fprintf(fid, 'ALL PF GATES PASS\n');
fclose(fid);
fprintf('ALL PF GATES PASS\n');

% ---------- local functions ----------
function pf_assert(fid, cond, msg)
    if cond
        fprintf(fid, 'PASS  %s\n', msg); fprintf('PASS  %s\n', msg);
    else
        fprintf(fid, 'FAIL  %s\n', msg); fclose(fid);
        error('pf_gates: WALL FAILURE -- %s', msg);
    end
end

function [mx, md] = pf_irfgap(irfs, endo_names, dev, scale, H)
    % per-variable rel gap vs the scaled stochastic IRF; floor 1e-9 excludes vars whose
    % stochastic IRF is numerical junk (e.g. pcom_gap under eps_i, max 3.8e-12)
    fn = fieldnames(irfs); fn = fn(endsWith(fn,'_eps_i'));
    gaps = [];
    for k = 1:numel(fn)
        v = fn{k}(1:end-6); iv = find(strcmp(endo_names, v));
        if isempty(iv), continue; end
        irf = irfs.(fn{k})(1:H) * scale;
        m = max(abs(irf));
        if m < 1e-9, continue; end
        gaps(end+1,1) = max(abs(dev(iv,1:H) - irf(:)')) / m; %#ok<AGROW>
    end
    mx = max(gaps); md = median(gaps);
end
