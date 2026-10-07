function ir5_2_scenario_check()
% ir5_2_scenario_check -- ROW IR5.2 (R169, register §1.-720): is the PRODUCTION scenario tool exposed to the C8 belief-partner
% accumulation? Reproduces scenario_run.m:37-42 (the R0 path) for the shipped EXAMPLE_policy_rate leg (+100 bp held 4 quarters, rule ON,
% beliefs 'partnered') and for the same leg held 16 quarters, and reads the belief rate AU_BS_I_GAP against the live AU_I_GAP and the
% partner residual res_bs_i_gap. Writes ONLY evidence/ir5/scenario_check.txt; touches no report of auspac/scenario (Check SCN's examples).
% CWD CONTRACT: auspac/model. Judge by the file's last line 'IR5.2 CHECK: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir5_2_scenario_check: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'scenario'));
here = fileparts(mfilename('fullpath')); od = fullfile(here, '..', 'evidence', 'ir5'); if ~isfolder(od), mkdir(od); end
fd = fopen(fullfile(od, 'scenario_check.txt'), 'w'); c = onCleanup(@() fclose(fd));
global M_ options_ oo_ %#ok<GVMIS,NUSED>
spec = jsondecode(fileread(fullfile(root, 'scenario', 'specs', 'EXAMPLE_policy_rate.json')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
setenv('AUSPAC_RES_CARRY', '');
H = spec.H; [init, innov0, exon, last] = auspac_baseline(H, struct('res_carry', spec.res_carry, 'trend', logical(spec.trend)));
s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
fprintf(fd, 'ir5_2_scenario_check | %s | spec %s | beliefs %s | H %d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), spec.name, spec.beliefs, H);
for nq = [4 16]
    L = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25*ones(nq, 1), 'window', [1 nq]);
    [s1, X] = condition_path(init, H, innov0, exon, last, s0, L, struct('beliefs', spec.beliefs));
    d = @(v) s1.(v)(rs).data - s0.(v)(rs).data;
    jb = find(strcmp(exon, 'res_bs_i_gap'), 1); jl = find(strcmp(exon, 'res_AU_I_GAP'), 1);
    dX = X - innov0.data;
    di = d('AU_I_GAP'); db = d('AU_BS_I_GAP');
    fprintf(fd, '\n=== +100 bp held %d quarters, rule ON (the scenario tool''s own loop) ===\n', nq);
    fprintf(fd, '%-22s', 'h (1 = first quarter)'); fprintf(fd, ' %8d', 1:min(H, nq + 8)); fprintf(fd, '\n');
    row = @(lab, x) fprintf(fd, '%-22s%s\n', lab, sprintf(' %+8.4f', x(1:min(H, nq + 8))));
    row('AU_I_GAP %/q', di); row('AU_BS_I_GAP %/q', db); row('res_AU_I_GAP', dX(1:H, jl)); row('res_bs_i_gap', dX(1:H, jb));
    fprintf(fd, 'max|dBS_I - dI| over the hold: %.4f %%/q (held rate 0.25); belief/held at the hold''s end: %.2f\n', ...
        max(abs(db(1:nq) - di(1:nq))), db(nq) / di(nq));
end
fprintf(fd, '\nIR5.2 CHECK: DONE\n');
end
