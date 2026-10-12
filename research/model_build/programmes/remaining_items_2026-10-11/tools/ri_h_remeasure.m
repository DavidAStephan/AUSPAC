% ri_h_remeasure -- ROW RI.H: two disclosed statistics re-measured on the final record (R0), each computed exactly as its disclosure names it.
% (1) disclosure 6/36: the no-shock unemployment rate's rise from the launch quarter, max over Q1..Q40 of AU_U(t) - AU_U(launch), and its quarter.
% (2) disclosure 16 / R198a (db5_6_lobes.py): the class eps_s arm (impulse from class_table_report.txt on res_AU_S_GAP + belief partner),
%     dU = AU_U deviation h1..h40; first positive peak max, opposed lobe min, ratio |min|/max. CWD = auspac/model; touches no model file.
assert(isfile(fullfile(pwd,'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
here = fileparts(mfilename('fullpath')); out = fullfile(fileparts(here), 'evidence', 'ri_h', 'ri_h_remeasure.txt');
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B);
u0 = s0.AU_U(lastB).data; u = s0.AU_U(rs).data; [mx, q] = max(u(1:40) - u0);
ctab = fileread(fullfile(root,'probes','class_table_report.txt'));
sz = str2double(regexp(ctab, '^ARM eps_s\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)', 'tokens', 'once', 'lineanchors'));
X = innov0B.data; ex = {'res_AU_S_GAP','res_bs_s_gap'}; for e = 1:2, X(1, strcmp(exonB, ex{e})) = X(1, strcmp(exonB, ex{e})) + sz; end
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); dU = s1.AU_U(rs).data - u; dU = dU(1:40);
[pmax, hmax] = max(dU); [pmin, hmin] = min(dU);
mdc = java.security.MessageDigest.getInstance('SHA-1'); fm = fopen('consumption_joint.mod','r'); mdc.update(fread(fm, Inf, '*uint8')); fclose(fm);
fid = fopen(out, 'w');
fprintf(fid, 'ri_h_remeasure | %s | consumption_joint.mod sha1 %s | R0\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), sprintf('%02x', typecast(mdc.digest(),'uint8')));
fprintf(fid, '(1) launch u swing: AU_U(launch) %.4f; max rise over Q1..Q40 %+.4f pp at Q%d; Q1 %+.4f Q8 %+.4f Q13 %+.4f Q20 %+.4f\n', u0, mx, q, u(1)-u0, u(8)-u0, u(13)-u0, u(20)-u0);
fprintf(fid, '(2) eps_s (impulse %+.7g): dU h1..h20 %s\n    first positive peak %+.3f @h%d; opposed lobe %+.3f @h%d; ratio %.3f (R198a bar 0.50; DW1 record 0.747)\n', ...
        sz, sprintf('%+.2f ', dU(1:20)), pmax, hmax, pmin, hmin, abs(pmin)/pmax);
fprintf(fid, 'RI_H REMEASURE: DONE\n'); fclose(fid); type(out);
