% run_baseline_paths_dump -- the R0 no-shock baseline over history and T quarters of projection, written for the paper's long-run
% convergence figure (FR-BDF section 5.1; programme RW generator G9, register §1.-1244). Reads nothing it writes; changes no model file.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_baseline_paths_dump.m')"
% Writes auspac/probes/baseline_paths.csv (header: mod_sha1, T, last history quarter), one column per series in the variable's own units.
% Token: BASELINE PATHS DUMP: DONE.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    T = 200;
    global M_ options_ %#ok<GVMIS,NUSED> -- the class-table probe's own setup (class_table_probe.m:87,119)
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    [init, innov0, exon, last] = auspac_baseline(T);
    sim0 = auspac_simul_bw(init, T, innov0);
    V = {'AU_YER', 'AU_YSTAR_L', 'AU_Y_GAP', 'AU_U', 'AU_U_GAP', 'AU_PI_AU', 'AU_PITAR_EFF', 'AU_I_AU', 'AU_I_GAP', 'AU_S_GAP', 'AU_NFA_GDP', ...
         'AU_HH_COR', 'AU_IB', 'AU_IH', 'AU_X', 'AU_M'};
    [~, sha] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
    fp = fopen(fullfile(root, 'probes', 'baseline_paths.csv'), 'w');
    fprintf(fp, '# baseline_paths: R0 no-shock baseline (auspac_baseline + auspac_simul_bw), mod_sha1 %s, T = %d, last history quarter %s\n', ...
            strtrim(sha), T, char(last));
    fprintf(fp, 'date'); fprintf(fp, ',%s', V{:}); fprintf(fp, '\n');
    d = sim0.dates;
    n = size(sim0.(V{1}).data, 1);   % numel() of a dates object is 1; the series length is the row count
    X = zeros(n, numel(V));
    for k = 1:numel(V)
        X(:, k) = sim0.(V{k}).data;
    end
    for t = 1:n
        fprintf(fp, '%s', char(d(t))); fprintf(fp, ',%.10g', X(t, :)); fprintf(fp, '\n');
    end
    fclose(fp);
    fprintf('BASELINE PATHS DUMP: DONE -- %d quarters (%s to %s), %d series, model %s\n', n, char(d(1)), char(d(n)), numel(V), strtrim(sha));
catch e
    fprintf(2, 'run_baseline_paths_dump: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack)
        fprintf(2, '  at %s:%d\n', e.stack(k).name, e.stack(k).line);
    end
end
