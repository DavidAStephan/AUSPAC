% pf_stall_probe — S3 diagnostic (register §1.-94). The scale-hygiene pass tightened
% `pf_solve_auspac`'s DERIVED wall max(1e-9, 8*eps(scale)) — at 2T = 400 it was 9.5e-07
% before the pass (scale = AU_COE ~7.7e8) and is the typed 1e-9 floor after it, which is
% the POINT of the pass. `pf_phase2_probe`'s PESTAR seed ramp then stalled BIT-EXACTLY at
% 3.97881e-09 for 195 Newton iterations. A bit-exact stall is a FLOOR, not slow
% convergence, so the question is WHICH EQUATION floors it and AT WHAT SCALE — the
% §1.-81 doctrine: measure the offending equation's own scale, never infer from what
% failed. `pf_solve_auspac` already returns both readings (d.eq/d.absres and
% d.releq/d.relres, the latter divided by the equation's own scale from the compiled
% sparse Jacobian), so this probe only has to walk the rungs and print them.
%
% It takes NO action and changes nothing. CWD = auspac/model.

assert(isfile(fullfile(pwd, 'consumption_joint_mce.mod')), 'pf_stall_probe: CWD must be auspac/model');
root = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_stall_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF STALL PROBE — which equation floors the PF Newton (§1.-94 S3)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('The correctness assertion is the RELATIVE residual (§1.-81). The wall Dynare tests\n');
frep('is the ABSOLUTE one. This table shows both, per ramp rung, under the derived wall.\n\n');

% The setup is pf_phase2_probe's own, verbatim down to the map — NOT pf_exhibit_setup,
% which derives PESTAR internally and so contains the very solve being diagnosed.
global M_
T = 200;
binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = auspac_baseline(2*T);
enames = M_.endo_names; xnames = M_.exo_names;
ishk   = find(strcmp(exon, 'res_AU_I_GAP'));
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});
mlB    = M_.maximum_lag;
Binit  = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall   = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
a = pf_map_auspac(enames, xnames, init, last, Binit, Xall, ishk, shock);
frep('%-5s %-6s %6s %12s %12s %12s %-22s %12s %-22s\n', ...
     'rung','ok','iter','max|endo|','wall tolf','abs resid','abs: worst eq @per','rel resid','rel: worst eq @per');
for Th = [50 100 150 200 250 300 350 400]
    [oo, d] = pf_solve_ramp(Th, a, struct('tolmode','derived','auxinit',true));
    sc = max(abs(oo.endo_simul(isfinite(oo.endo_simul))));
    frep('%-5d %-6s %6d %12.4e %12.4e %12.4e %-22s %12.4e %-22s\n', Th, string(d.ok), d.iter, ...
         sc, d.tolf, d.absres, sprintf('%s@%d', d.eq, d.per), d.relres, sprintf('%s@%d', d.releq, d.relper));
    if ~d.ok
        frep('\n  RUNG %d FAILED under the derived wall %.4e.\n', Th, d.tolf);
        frep('  The absolute residual %.4e sits on %s at period %d;\n', d.absres, d.eq, d.per);
        frep('  the RELATIVE residual on its own equation''s scale is %.4e on %s at period %d.\n', ...
             d.relres, d.releq, d.relper);
        frep('  Reading: a relative residual at ~1e-16 is double precision''s floor and there\n');
        frep('  is no accuracy left to recover — the wall, not the solve, is what failed.\n');
        break
    end
end
frep('\nPF STALL PROBE: MEASURED\n');
fclose(fid); type(report);
