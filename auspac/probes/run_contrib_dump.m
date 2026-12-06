% run_contrib_dump -- the HISTORY of every model variable after the residual inversion, and the compiled parameter vector, for the paper's
% dynamic-contribution charts (FR-BDF's per-equation charts; programme RW generator G7, register §1.-1244; the principal 2026-12-06: "Build all
% nine now"). Reads nothing it writes; changes no model file.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_contrib_dump.m')"
% Writes auspac/probes/contrib_history.csv (header: mod_sha1, last history quarter; one column per variable of auspac_baseline's init, then
% the inverted residuals desc.residuals that init does not already carry) and auspac/probes/contrib_params.csv (name,value: M_.params).
% Units are each variable's own. Token: CONTRIB DUMP: DONE.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    global M_ options_ %#ok<GVMIS,NUSED> -- the class-table probe's own setup (class_table_probe.m:87,119)
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    [init, ~, ~, last, desc] = auspac_baseline(8);
    [~, sha] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
    V = init.name;
    R = struct('names', {{}}, 'data', []);
    if isfield(desc, 'residuals') && isa(desc.residuals, 'dseries')
        rr = desc.residuals;
        keep = ~ismember(rr.name, V);
        if any(keep)
            kn = rr.name(keep);
            rr = rr{kn{:}};
            R.names = rr.name; R.data = rr.data;
        end
    end
    n = init.nobs;
    X = init.data;
    if ~isempty(R.names)   % align the residual block on init's dates (it may start later)
        RX = NaN(n, numel(R.names));
        for t = 1:size(R.data, 1)   % align on dates; quarters outside init's range are dropped
            it = find(init.dates == rr.dates(t), 1);
            if ~isempty(it), RX(it, :) = R.data(t, :); end
        end
        X = [X, RX]; V = [V; R.names(:)];
    end
    fp = fopen(fullfile(root, 'probes', 'contrib_history.csv'), 'w');
    fprintf(fp, '# contrib_history: auspac_baseline init (history after the residual inversion) + desc.residuals, mod_sha1 %s, last history quarter %s\n', strtrim(sha), char(last));
    fprintf(fp, 'date'); fprintf(fp, ',%s', V{:}); fprintf(fp, '\n');
    d = init.dates;
    for t = 1:n
        fprintf(fp, '%s', char(d(t))); fprintf(fp, ',%.15g', X(t, :)); fprintf(fp, '\n');
    end
    fclose(fp);
    fp = fopen(fullfile(root, 'probes', 'contrib_params.csv'), 'w');
    fprintf(fp, 'name,value\n');
    for k = 1:M_.param_nbr, fprintf(fp, '%s,%.17g\n', M_.param_names{k}, M_.params(k)); end
    fclose(fp);
    fprintf('CONTRIB DUMP: DONE -- %d variables x %d quarters (%s..%s), %d parameters\n', numel(V), n, char(d(1)), char(d(n)), M_.param_nbr);
catch err
    fprintf('CONTRIB DUMP: FAILED -- %s\n', err.message);
    disp(getReport(err, 'extended', 'hyperlinks', 'off'));
end
