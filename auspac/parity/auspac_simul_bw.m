function s = auspac_simul_bw(init, H, innov, order)
% auspac_simul_bw -- THE production backward (R0) simulation of the dd-form model (R180, register §1.-726; IR4.2). Same inputs and output
% as Dynare's simul_backward_model, which it calls.
%   * The DEFAULT solver (options_.solve_algo as the caller left it) runs first. Wherever it converges the result is the plain call's,
%     bit for bit, and nothing is printed.
%   * Dynare 7.0's default trust region (solve_algo 4) can stop at a spurious point although a solution exists (errorcode 4; R130,
%     §1.-665; at 4 of 7 tested T0 launches, IR2.F1). On a THROW or on ANY non-finite endogenous value in the simulated block, the
%     call is retried with solve_algo 9, then 0, then 2 (14 fails a control launch; 3 is identical to 9), and the solver that ran is
%     printed: "AUSPAC_SIMUL_BW: solve_algo k (fallback after ...)". Where the default converges, those solvers agree with it to its own
%     tolerance error (<= 7.9e-7 on the scored variables, evidence/ir2/F1).
%   * If every solver fails it THROWS (AUSPAC:simul_bw). A failed simulation never returns: simul_backward_model itself returns a NaN path
%     without an error once the failure branch can run (IR2.F1 D1), so the finiteness test here is the guarantee, not the throw.
%   * It puts the fail-loud Newton helper (auspac/aux/newton_diag, R182) on the path, so a failure names its errorcode, period and
%     equations instead of Dynare 7.0's masked "Undefined function".
%   * ORDER (optional; ROW SB, programme A3, R449): the fallback solvers in the order tried, default [9 0 2] (R180's, what every production caller
%     gets). The battery probes that hold an exactness wall pass [2 9 0]: solve_algo 2 is the default's own block-recursive class and agrees
%     with it to 1.3e-8 absolute over all 450 variables wherever both converge, where the whole-system solvers 9 and 0 sit 2.9e-6 away
%     (evidence/a3/diag/solver_diag_A3F1.txt: the A3F1 launch, where the default stops at Q2 and 9, 0 and 2 all converge).
% options_.solve_algo is restored on every exit.
global options_ %#ok<GVMIS>
persistent nd
if isempty(nd)
    nd = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'aux', 'newton_diag');
    assert(isfile(fullfile(nd, 'dynamic_backward_model_for_simulation.m')), 'auspac_simul_bw: the Newton helper is missing (%s)', nd);
end
if ~contains([pathsep path pathsep], [pathsep nd pathsep]), addpath(nd); end
alg0 = options_.solve_algo; c = onCleanup(@() restore_algo(alg0));
if nargin < 4, order = [9 0 2]; end
algs = [alg0, setdiff(order, alg0, 'stable')];
why = '';
for k = 1:numel(algs)
    options_.solve_algo = algs(k);
    try
        s = simul_backward_model(init, H, innov);
        nb = n_nonfinite(s, H);
        if nb == 0
            if k > 1, fprintf('AUSPAC_SIMUL_BW: solve_algo %d (fallback after %s)\n', algs(k), why); end
            return
        end
        why = sprintf('%s solve_algo %d: %d non-finite endogenous values', why, algs(k), nb);
    catch err
        why = sprintf('%s solve_algo %d: %s', why, algs(k), strtok(err.message, newline));
    end
end
error('auspac:simul_bw', 'AUSPAC_SIMUL_BW: every backward solver failed --%s', why);
end

function nb = n_nonfinite(s, H)
global M_ %#ok<GVMIS>
en = intersect(s.name, M_.endo_names(1:M_.orig_endo_nbr), 'stable');
X = s{en{:}}.data; nb = nnz(~isfinite(X(end-H+1:end, :)));
end

function restore_algo(a)
global options_ %#ok<GVMIS>
options_.solve_algo = a;
end
