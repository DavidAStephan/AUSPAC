function ir4_cond_control()
% ir4_cond_control -- IR4.3's control (R181): the forecast evaluation's 2010Q1 conditional run (runs/cond/T2/2010Q1, 8 legs, harness
% two-stage: six additive legs through condition_path, then AU_G / AU_IG by its own log_legs) reproduced by the NEW condition_path ALONE,
% all 8 legs jointly, no log_legs. Run in a FRESH T2 2010Q1 clone (CWD = <clone>/auspac/model, AUSPAC_DATA_END=2010Q1). Compares the
% 21 recorded columns over the 40 forecast quarters with the recorded paths.csv. Writes IRF4C_OUT. Last line 'IR4 COND: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir4_cond_control: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'scenario'));
fd = fopen(getenv('IRF4C_OUT'), 'w'); c1 = onCleanup(@() fclose(fd));
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[~, sha] = system('git hash-object consumption_joint.mod');
FE = '/Users/davidstephan/Documents/AUSPAC/research/forecasting/forecast_evaluation_2026-10-01/runs/cond/T2/2010Q1';
fprintf(fd, 'ir4_cond_control | %s | clone %s | joint sha1 %s | condition_path %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), root, strtrim(sha), which('condition_path'));
H = 40; setenv('AUSPAC_RES_CARRY', '');
evalc('[init, innov0, exon, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
assert(strcmp(char(last), '2010Q1'), 'ir4_cond_control: launch %s, expected 2010Q1', char(last));
s0 = auspac_simul_bw(init, H, innov0);
ln = splitlines(strtrim(string(fileread(fullfile(FE, 'legs.txt'))))); L = struct('var', {}, 'instr', {}, 'mode', {}, 'path', {}, 'window', {});
for i = 1:numel(ln)
    if strlength(strtrim(ln(i))) == 0 || startsWith(ln(i), '#'), continue, end
    p = split(ln(i), ','); v = str2double(p(3:end));
    L(end+1) = struct('var', char(p(1)), 'instr', char(p(2)), 'mode', 'level', 'path', v(:), 'window', [1 numel(v)]); %#ok<AGROW>
end
[sim, ~, info] = condition_path(init, H, innov0, exon, last, s0, L, struct('beliefs', 'partnered'));
fprintf(fd, 'condition_path, all %d legs jointly: hits %s | S2 %s | S3 %d | step divisors %s | solves %d\n', numel(L), mat2str([info.leg.hit], 3), ...
        mat2str([info.leg.S2]), info.leg(1).S3, mat2str(info.step_divisor, 5), info.solves);
T = readtable(fullfile(FE, 'paths.csv'), 'TextType', 'char'); V = T.Properties.VariableNames(2:end);
rq = (last+1):(last+H); worst = 0; wv = '';
for k = 1:numel(V)
    rec = T.(V{k})(9:end);   % rows 1-8 are history (last-7..last)
    if ismember(V{k}, sim.name), x = sim.(V{k})(rq).data; elseif ismember(V{k}, exon), j = strcmp(exon, V{k}); x = innov0.data(:, j); else, continue, end
    d = max(abs(x - rec) ./ max(1, abs(rec)), [], 'includenan');
    if ~(d <= worst), worst = d; wv = V{k}; end
end
fprintf(fd, 'vs the recorded two-stage harness run (%s/paths.csv), 40 forecast quarters, 21 columns: max scale-relative |diff| %.3e (%s)\n', FE, worst, wv);
fprintf(fd, '\nIR4 COND: DONE\n');
end
