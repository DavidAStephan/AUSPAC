% lr5_dump.m -- SCRATCH DIAGNOSTIC (Tier D workspace only, 2026-12-18): the LR5 arm (AU_WDR_L +0.01 permanent), R0,
% the same baseline, solver and shock as lr_probe.m's R0 section. Dumps EVERY variable's deviation (shock - no shock) in raw model units.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));
addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model'));
T = 200; if ~isempty(getenv('LR5_T')), T = str2double(getenv('LR5_T')); end
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T);
sim0 = auspac_simul_bw(initB, T, innov0B, [2 9 0]);
X1 = innov0B.data; ii = find(strcmp(exonB, 'AU_WDR_L'), 1); assert(~isempty(ii));
X1(:, ii) = X1(:, ii) + 0.01;
s1 = auspac_simul_bw(initB, T, dseries(X1, lastB+1, exonB), [2 9 0]);
names = intersect(s1.name, sim0.name, 'stable');
D = nan(T, numel(names)); B = nan(T, numel(names));
for i = 1:numel(names)
    D(:,i) = s1{names{i}}(rs).data - sim0{names{i}}(rs).data;
    B(:,i) = sim0{names{i}}(rs).data;
end
out = fullfile(root, 'probes', sprintf('lr5_dump_T%d.mat', T));
save(out, 'D', 'B', 'names', 'T');
P = struct('names', {M_.param_names}, 'values', M_.params); save(fullfile(root,'probes','lr5_params.mat'), 'P');
fprintf('LR5 DUMP: DONE %d vars -> %s\n', numel(names), out);
