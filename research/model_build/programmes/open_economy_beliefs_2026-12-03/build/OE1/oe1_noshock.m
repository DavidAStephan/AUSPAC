function oe1_noshock()
% oe1_noshock -- programme OB, row OE1: K5, R127's test (specs/OE1_SPEC.md section 7 K5; run N1). The NO-SHOCK R0 path of the tree it runs in, to
% Q40, written for oe1_k5.py, which differences two such files (the record's tree and the W1 workspace AFTER run_unconditional.sh and Check RC, each
% on its own calibration). READ-ONLY on the tree (it compiles the joint there, as every probe does). CWD = <tree>/auspac/model, CALLED BY NAME.
%   ENV: OE1_NS_OUT (the output file, required). Token (last line of the file): OE1 NOSHOCK: DONE
% The path is the production wrapper's (auspac_simul_bw, [2 9 0], as dev_panel.m:43) on auspac_baseline(200) with the tree's own calibration
% (no AUSPAC_REBASE_* override: K5 is read after recalibration). Columns: quarter, 100*log AU_YER, 100*log AU_M, AU_TB_GAP (pp of GDP),
% 100*(AU_M_O - log AU_M), 100*AU_Y_GAP. Levels, so the comparator can difference them across trees.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'oe1_noshock: CWD must be <tree>/auspac/model');
out = getenv('OE1_NS_OUT'); assert(~isempty(out), 'oe1_noshock: OE1_NS_OUT is required');
for v = {'AUSPAC_REBASE_YUP', 'AUSPAC_REBASE_NADD', 'AUSPAC_REBASE_MUP', 'AUSPAC_REBASE_WINDOW', 'AUSPAC_RES_DECAY', 'AUSPAC_REBASE_SET'}
    assert(isempty(getenv(v{1})), 'oe1_noshock: %s must be unset (K5 reads each tree on its own calibration)', v{1});
end
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 200; [init, innov0, ~, last, desc] = auspac_baseline(T); rs = (last+1):(last+T);
s0 = auspac_simul_bw(init, T, innov0, [2 9 0]);
yer = s0.AU_YER(rs).data; m = s0.AU_M(rs).data; tb = s0.AU_TB_GAP(rs).data; mo = s0.AU_M_O(rs).data; yg = s0.AU_Y_GAP(rs).data;
assert(all(isfinite([yer(1:40); m(1:40); tb(1:40); mo(1:40); yg(1:40)])), 'oe1_noshock: the no-shock path is not finite to Q40');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt')); hm = regexp(cal, 'model_md5=([0-9a-f]+)', 'tokens', 'once');
f = fopen(out, 'w');
fprintf(f, '# oe1_noshock tree %s | launch %s | res_carry %s res_decay %g | calibration model_md5 %s\n', fileparts(root), char(last), desc.res_carry, desc.res_decay, hm{1});
fprintf(f, 'q gdp_log100 imports_log100 tb_gap_pp mgap_pct ygap_pct\n');
for q = 1:40, fprintf(f, '%d %.10f %.10f %.10f %.10f %.10f\n', q, 100*log(yer(q)), 100*log(m(q)), tb(q), 100*(mo(q) - log(m(q))), 100*yg(q)); end
fprintf(f, 'OE1 NOSHOCK: DONE\n'); fclose(f);
fprintf('OE1 NOSHOCK: DONE (%s)\n', out);
end
