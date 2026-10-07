function ir8_2_drift()
% ir8_2_drift -- IR8.2's C-Q1 STOP, DIAGNOSIS ONLY, on the built tree (before the revert): the no-shock R0 path's two new objects -- (c) the
% import income term and (b) the core-vs-headline gap read by the target -- at Q0 (launch) .. Q200. Writes evidence/ir8_2/drift.txt.
repo = pwd; root = fullfile(repo, 'auspac'); assert(isfolder(root), 'run from the repo root');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); fd = fopen(fullfile(here, '..', 'evidence', 'ir8_2', 'drift.txt'), 'w'); c1 = onCleanup(@() fclose(fd));
cd(fullfile(root, 'model')); global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(n) M_.params(strcmp(M_.param_names, n));
T = 200; evalc('[init, innov0, ~, last] = auspac_baseline(T);'); s = auspac_simul_bw(init, T, innov0);
Q = [0 1 4 8 20 40 100 200]; fprintf(fd, 'ir8_2_drift | au_tgm_res %.4f | au_tgm_rp0 %.6f | au_c_tw_pi_live %.6f\n', P('au_tgm_res'), P('au_tgm_rp0'), P('au_c_tw_pi_live'));
fprintf(fd, '%5s %12s %12s %12s %14s %14s\n', 'Q', 'relprice', 'term_c', 'M/YPOT', 'core-PIBAR', 'PI_GAP');
for q = Q
    t = last + q; g = @(v) s.(v)(t).data;
    if q == 0, g = @(v) init.(v)(t).data; end
    rp = exp((g('AU_P_M_L') - g('AU_P_C_L'))/100); m = g('AU_M'); yp = g('AU_HH_YPOT');
    tc = -P('au_c_tg')*log(1 + P('au_tgm_res')*m*(rp - P('au_tgm_rp0'))/yp);
    fprintf(fd, '%5d %12.6f %+12.6f %12.4f %+14.6f %+14.6f\n', q, rp, tc, m/yp, g('AU_PI_AU_CORE') - g('AU_PIBAR'), g('AU_PI_GAP'));
end
fprintf(fd, '\nIR8.2 DRIFT: DONE\n');
end
