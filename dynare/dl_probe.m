% dl_probe.m — throwaway: dump the scaled 100bp monetary IRF for every endo var
% to PROBE_OUT (.mat), and print a core panel. Used to prove reporting-only edits
% (core vars bit-identical) and BK/IRF sanity per the dl-migration workplan.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph
sig   = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
scale = 0.25 / sig;   % 100bp monetary shock
fn = fieldnames(oo_.irfs);
S = struct();
for i = 1:numel(fn)
    if endsWith(fn{i}, '_eps_i')
        S.(fn{i}) = oo_.irfs.(fn{i}) * scale;
    end
end
outfile = getenv('PROBE_OUT'); if isempty(outfile), outfile = 'irf_probe.mat'; end
save(outfile, '-struct', 'S');
core = {'yhat_au','pi_au','i_au','piQ','dln_c','dln_ib','dln_ih','dln_n','dln_x', ...
        'dln_m','s_gap','i_10y','ln_Q','ln_IB','ln_IH','ln_C','pi_c','pQ_level_nm'};
fprintf('\n=== Monetary IRF (100bp, scale %.4f) -> %s ===\n', scale, outfile);
for k = 1:numel(core)
    f = [core{k} '_eps_i'];
    if isfield(S, f)
        x = S.(f); n = min(40, numel(x));
        [mn,qi] = min(x(1:n)); [mx,qm] = max(x(1:n));
        if abs(mn) >= abs(mx), pk = mn; q = qi; else, pk = mx; q = qm; end
        fprintf('  %-12s peak %+11.7f%% @Q%-2d | Q1 %+11.7f | Q40 %+11.7f\n', core{k}, pk, q, x(1), x(min(40,numel(x))));
    else
        fprintf('  %-12s (not in irfs)\n', core{k});
    end
end
fprintf('=== end probe ===\n');
