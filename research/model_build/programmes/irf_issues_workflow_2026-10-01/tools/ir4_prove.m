function ir4_prove()
% ir4_prove -- IR4.2 / IR4.3 / IR4.5(helper) proofs on the MAIN tree's production code (R180-R182), DIAGNOSIS ONLY (writes evidence only).
%  (a) the four failing T0 launches converge through auspac_simul_bw, with the fallback printed, and equal a direct solve_algo 9 solve;
%  (b) the converging launches: auspac_simul_bw is BIT-IDENTICAL to the plain simul_backward_model;
%  (c) condition_path (R181) vs the pre-change loop (ir4_pre/condition_path_pre.m, a byte copy renamed): bit-identical on the shipped leg
%      kinds and the near-unit FX leg; the diff(log) legs now hit;
%  (d) the shipped helper: a plain simul_backward_model at 2011Q1 throws auspac:newton with the real errorcode.
% Writes evidence/ir4/prove.txt (last line 'IR4 PROVE: DONE'). CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir4_prove: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'scenario'));
here = fileparts(mfilename('fullpath')); addpath(fullfile(here, 'ir4_pre'));
od = fullfile(here, '..', 'evidence', 'ir4'); if ~isfolder(od), mkdir(od); end
fd = fopen(fullfile(od, 'prove.txt'), 'w'); c1 = onCleanup(@() fclose(fd));
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fprintf(fd, 'ir4_prove | %s | auspac_simul_bw %s | condition_path %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), which('auspac_simul_bw'), which('condition_path'));
H = 40; c0 = onCleanup(@() setenv('AUSPAC_LAUNCH', ''));
fprintf(fd, '\n(a)/(b) T0 launches, H = 40, rebase/trend\n');
for o = {'2010Q3', '2011Q1', '2020Q4', '2023Q1', '2015Q4', '2020Q3', '2026Q2'}
    if strcmp(o{1}, '2026Q2'), setenv('AUSPAC_LAUNCH', ''); else, setenv('AUSPAC_LAUNCH', o{1}); end
    evalc('[init, innov0, ~, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
    alg0 = options_.solve_algo;
    txt = evalc('w = auspac_simul_bw(init, H, innov0);'); fb = regexp(txt, 'AUSPAC_SIMUL_BW:[^\n]*', 'match', 'once');
    wf = all(isfinite(w.data(end-H+1:end, :)), 'all'); assert(options_.solve_algo == alg0, 'solve_algo not restored');
    try, evalc('p = simul_backward_model(init, H, innov0);'); pok = all(isfinite(p.data(end-H+1:end, :)), 'all'); catch, pok = false; end
    options_.solve_algo = 9; evalc('n9 = simul_backward_model(init, H, innov0);'); options_.solve_algo = alg0;
    if pok, cmp = sprintf('plain default converges: wrapper BIT-IDENTICAL %d', isequaln(w.data, p.data));
    else, cmp = sprintf('plain default FAILS: wrapper == solve_algo 9 bit-identical %d, max|diff| %.2e', isequaln(w.data, n9.data), max(abs(w.data(end-H+1:end, :) - n9.data(end-H+1:end, :)), [], 'all', 'includenan')); end
    if isempty(fb), fb = '(no fallback printed)'; end
    fprintf(fd, '  %s: wrapper finite %d | %s | %s\n', o{1}, wf, cmp, fb);
end
setenv('AUSPAC_LAUNCH', '');
evalc('[init, innov0, exon, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
s0 = auspac_simul_bw(init, H, innov0); rs = (last+1):(last+H);
mk = @(v, i, m, p, w) struct('var', v, 'instr', i, 'mode', m, 'path', p(:), 'window', w);
lvl = @(v, w) s0.(v)(rs(w(1):w(2))).data;
C = { 'policy rate (example)', mk('AU_I_GAP', 'res_AU_I_GAP', 'delta', 0.25*ones(4,1), [1 4]);
      'commodity (example)',   mk('AU_PCOM_L', 'res_AU_PCOM', 'delta', 0.1*ones(8,1), [1 8]);
      'world demand (example)', mk('AU_WDR_L', 'AU_WDR_L', 'delta', 0.01*ones(8,1), [1 8]);
      'FX -2 (near-unit)',     mk('AU_S_GAP', 'res_AU_S_GAP', 'delta', -2*ones(4,1), [1 4]);
      'G +1% q1-8',            mk('AU_G', 'res_AU_G', 'delta', 0.01*lvl('AU_G', [1 8]), [1 8]);
      'consumption +1% q1-4',  mk('AU_HH_COR', 'res_AU_HH_COR', 'delta', 0.01*lvl('AU_HH_COR', [1 4]), [1 4]);
      'CPI level +0.5% q1-4',  mk('AU_PQ', 'res_AU_PQ_C', 'delta', 0.005*lvl('AU_PQ', [1 4]), [1 4]);
      'G +1% and rate +100bp', [mk('AU_G', 'res_AU_G', 'delta', 0.01*lvl('AU_G', [1 8]), [1 8]), mk('AU_I_GAP', 'res_AU_I_GAP', 'delta', 0.25*ones(4,1), [1 4])] };
fprintf(fd, '\n(c) condition_path (R181) vs the pre-change loop, record launch, partnered\n');
for c = 1:size(C, 1)
    L = C{c, 2}; op = struct('beliefs', 'partnered');
    try, [sn, Xn, in] = condition_path(init, H, innov0, exon, last, s0, L, op); rn = sprintf('hit %s S2 %s S3 %d divisor %s', mat2str([in.leg.hit], 3), mat2str([in.leg.S2]), in.leg(1).S3, mat2str(in.step_divisor, 5));
    catch err, sn = []; rn = ['THREW ' strtok(err.message, newline)]; end
    try, [sp, Xp] = condition_path_pre(init, H, innov0, exon, last, s0, L, op); rp = 'ok';
    catch err, sp = []; rp = ['THREW ' strtok(err.message, newline)]; end
    if ~isempty(sn) && ~isempty(sp), bi = sprintf(' | BIT-IDENTICAL path %d innovations %d', isequaln(sn.data, sp.data), isequal(Xn, Xp)); else, bi = ''; end
    fprintf(fd, '  %-24s new: %s | pre-change: %s%s\n', C{c, 1}, rn, rp, bi);
end
fprintf(fd, '\n(d) the shipped helper (on the path after any auspac_simul_bw call): plain simul_backward_model at 2011Q1, solve_algo 4\n');
fprintf(fd, '  helper: %s\n', which('dynamic_backward_model_for_simulation'));
setenv('AUSPAC_LAUNCH', '2011Q1'); evalc('[init, innov0] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
try, evalc('simul_backward_model(init, H, innov0);'); fprintf(fd, '  RETURNED without error (FAIL: the helper must throw)\n');
catch err, fprintf(fd, '  THREW [%s]: %s\n', err.identifier, regexprep(err.message, '\s+', ' ')); end
fprintf(fd, '\nIR4 PROVE: DONE\n');
end
