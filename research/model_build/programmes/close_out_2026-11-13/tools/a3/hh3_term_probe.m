% hh3_term_probe -- ROW HH3 landing form (2026-11-20): on the R0 no-shock path of the joint in the CWD's tree, each switched term's object less
% its reference, quarter by quarter. A gap-form row is exact iff every one is zero. A read. CWD = auspac/model. ENV: TP_OUT, TP_T (default 200).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'hh3_term_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; if ~isempty(getenv('TP_T')), T = str2double(getenv('TP_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, ~, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
rs = (lastB+1):(lastB+T); rl = lastB:(lastB+T-1);
P = {'AU_HH_NLA', 'X_AU_HHNREF', 1; 'AU_HH_IFA', 'X_AU_HHIREF', 1; 'AU_HH_HA', 'X_AU_HHHREF', 1; 'AU_WEALTH_GAP', 'X_AU_HHWREF', 1; ...
     'AU_HH_YNP', 'X_AU_HHYREF', 0; 'AU_YH_DIS_REP', 'X_AU_YHDREF', 0; 'AU_DWH_REAL', 'X_AU_DWHREF', 0};
fid = fopen(getenv('TP_OUT'), 'w');
for k = 1:size(P, 1)
    if P{k, 3}, o = s0{P{k, 1}}(rl).data; else, o = s0{P{k, 1}}(rs).data; end
    x = innov0B{P{k, 2}}.data; x = x(1:T); d = o - x;
    [m, im] = max(abs(d));
    fprintf(fid, '%-14s - %-12s %s | max %.3e at Q%d | Q1..Q4 %s\n', P{k, 1}, P{k, 2}, ternary(P{k, 3}), m, im, sprintf(' %+.3e', d(1:4)));
end
fclose(fid); fprintf('HH3 TERM PROBE: DONE\n');
function s = ternary(l), if l, s = '(t-1)'; else, s = '(t)  '; end, end
