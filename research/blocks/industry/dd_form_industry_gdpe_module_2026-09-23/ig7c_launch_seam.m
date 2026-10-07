% ig7c_launch_seam -- DIAGNOSIS ONLY. The built IG7c model, R0, no-shock baseline (calibration read). The launch jump of the property-income
% gap: every component of AU_GOS_DIST and AU_PROP_HR at the last history quarters and Q1-Q8, and their Q200 values.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig7c_launch_seam_sectors.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; setenv('AUSPAC_RES_CARRY', 'rebase'); T = 200;
[initB, innov0B, ~, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B);
nL = lastB - s0.dates(1) + 1; W = [nL-4:nL, nL+(1:8), nL+40, nL+100, nL+200];
V = {'AU_YER','AU_TLS','AU_SD','AU_Q_M','AU_Q_NMK','AU_Q_DW','AU_Q_AG','AU_Q_NM','AU_Q_WEDGE','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG','AU_X','AU_M','AU_IV_L','AU_QADJ_NM','AU_QADJ_M','AU_QADJ_NMK'};
fprintf(fid, 'ig7c_launch_seam | launch %s | columns: L-4..L, Q1..Q8, Q40, Q100, Q200\n', char(lastB));
for k = 1:numel(V)
    x = s0{V{k}}.data(W); fprintf(fid, '%-12s %s\n', V{k}, sprintf(' %10.4f', x));
end
x = log(s0{'AU_PROP_HR'}.data) - s0{'AU_NSTAR_L'}.data - s0{'AU_EFF_L'}.data - s0{'AU_LSUP_L'}.data + s0{'AU_NSUP_L'}.data;
fprintf(fid, '%-12s %s\n', 'log PROP_HR - trend', sprintf(' %10.4f', x(W)));
fprintf(fid, 'DONE\n');
