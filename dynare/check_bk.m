% check_bk.m -- fast, committed Blanchard-Kahn / steady-state diagnostic for au_pac.mod
%
% Re-confirms model stability after any parameter or equation edit, and writes a
% terse report to check_bk_report.txt. Dynare prints its own BK verdict during the
% solve; this adds an explicit eigenvalue / jump-variable tally, a steady-state check,
% and (Phase-0 hardening, R1) a hard ASSERT gate so a regression FAILS LOUDLY instead
% of merely printing.
%
% Run:  cd dynare; run('check_bk.m')
%   or  /Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk.m')"
%
% ----------------------------------------------------------------------------------------
% GATE DESIGN NOTE (Phase-0, ll->dd levels conversion).
% The workplan (NEXT_PROJECT_levels_conversion_workplan.md sec.5, "R1") proposed REPLACING
% the max|steady_state| check with a GLOBAL static-residual gate
%     resid = evaluate_static_model(oo_.steady_state, ...);  assert(max(abs(resid))<1e-8)
% That snippet is EMPIRICALLY WRONG for this model: run against the (good, unchanged) live
% model it returns max|resid| = 5.83 -- 33/250 equations exceed 1e-8. The offenders are
% nominal-pin / balance equations that carry a residual BY CONSTRUCTION in a deviation-form
% PAC model (piQ=-0.625=-pi_ss_au, ln_P_star=+0.625, b_H=+5.83, b_F, b_G, ...), plus PAC /
% pv_*_aux variables the steady_state_model block intentionally leaves unassigned. Dynare
% validates such a model via decision-rule solvability (finite oo_.dr.ghx), NOT via
% display_static_residuals. Pasting the snippet verbatim would make the assert THROW on the
% unchanged model and brick every future commit.
% => Phase-0 gate is the STRUCTURAL gate below (solved + edim==5 + nexp==5 + max|eig| band)
%    PLUS max|SS|=0, which is the correct SS invariant while the model is still all-gaps.
%    The dd-correct residual gate (gating ONLY the dd level-accumulator subset, excluding the
%    by-construction nominal-pin/balance/PAC equations) will be designed when the FIRST dd
%    accumulator actually lands (Phase 3+), against a model where the right subset is visible.
% ----------------------------------------------------------------------------------------

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod                 % Dynare prints "Blanchard-Kahn conditions are satisfied" on success

ev     = oo_.dr.eigval;
n_exp  = sum(abs(ev) > 1 + 1e-9);  % explosive (modulus > 1) eigenvalues
maxeig = max(abs(ev));
maxss  = max(abs(oo_.steady_state));
% Authoritative BK signal: Dynare aborts the solve on a BK violation, so a populated,
% finite decision rule (oo_.dr.ghx) means the Blanchard-Kahn conditions were satisfied.
solved = isfield(oo_, 'dr') && isfield(oo_.dr, 'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
edim   = NaN; if isfield(oo_.dr, 'edim'), edim = oo_.dr.edim; end

% --- Hardened gate predicates (the known-good au_pac.mod invariant) -----------------------
EIG_REF  = 1.08708;                 % live max|eig| reference
edim_ok  = isfield(oo_.dr, 'edim') && oo_.dr.edim == 5;
nexp_ok  = n_exp == 5;
eig_ok   = maxeig <= EIG_REF*(1+1e-4);   % ~1.08719 band (tight kill-criterion)
ss_ok    = maxss < 1e-8;                  % all-gaps deviation model => SS vector is ~0
gate_ok  = solved && edim_ok && nexp_ok && eig_ok && ss_ok;
gate_str = 'FAIL'; if gate_ok, gate_str = 'PASS'; end

lines = {};
lines{end+1} = sprintf('========== au_pac BK / steady-state diagnostic ==========');
lines{end+1} = sprintf('Dynare %s', dynare_version);
if solved
    lines{end+1} = sprintf('Decision rule solved: YES  ->  Blanchard-Kahn SATISFIED');
else
    lines{end+1} = sprintf('Decision rule solved: NO   ->  *** BK / SOLVE FAILED ***');
end
lines{end+1} = sprintf('explosive eigenvalues (|.|>1): %d   [gate expects 5]', n_exp);
lines{end+1} = sprintf('oo_.dr.edim (explosive-subspace dim): %d   [gate expects 5]', edim);
lines{end+1} = sprintf('largest |eig| = %.5f   [gate band <= %.5f]', maxeig, EIG_REF*(1+1e-4));
lines{end+1} = sprintf('max|steady_state| = %.3e (all-gaps deviation model -> expect ~0)', maxss);
lines{end+1} = sprintf('HARDENED GATE: solved=%d edim=%d nexp=%d eig=%d ss=%d  => %s', ...
                       solved, edim_ok, nexp_ok, eig_ok, ss_ok, gate_str);
lines{end+1} = sprintf('=========================================================');

txt = strjoin(lines, '\n');
fprintf('\n%s\n', txt);
fid = fopen('check_bk_report.txt', 'w');
fprintf(fid, '%s\n', txt);
fclose(fid);
fprintf('Wrote check_bk_report.txt\n');

% Hard gate LAST so the report is written even on failure, then fail loudly.
assert(gate_ok, 'check_bk GATE FAILED: solved=%d edim_ok=%d nexp_ok=%d eig_ok=%d ss_ok=%d (max|eig|=%.6f, max|SS|=%.3e)', ...
       solved, edim_ok, nexp_ok, eig_ok, ss_ok, maxeig, maxss);
fprintf('check_bk GATE PASSED.\n');
