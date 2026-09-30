function check_estimation_vintage(mode)
%   MODES (2026-07-03): 'current' (DEFAULT) -- no file swap; verifies the LIVE au_pac.mod core
%   speeds re-derive from the CURRENT committed data chain (all should be EXACT after the C2
%   re-transcription). 'vintage' -- swaps in the pinned 4-file historical vintage (provenance
%   archaeology for the pre-2026-07-03 values 0.1816/0.4798/0.3165/0.3632/0.2580).
if nargin < 1, mode = 'current'; end
%CHECK_ESTIMATION_VINTAGE  Reproduce au_pac.mod core PAC/trade coefficients from the pinned vintage.
%
%   Deep-review C2 (2026-07-03). The .mod's core estimated coefficients were produced BEFORE two
%   silent input drifts: (i) the root dataset.csv was deleted (7995ce7) and later REBUILT with a
%   different output-gap method; (ii) load_abs_csv_col was redirected to the consolidated
%   model-data CSV (7b57da7, byte-identical AT THE TIME) which was then REGENERATED on fresher
%   ABS vintages (dc25b3f..087b856) -- so re-running an estimator today silently uses different
%   inputs than the ones that produced the .mod values.
%
%   This harness proves the .mod values are reproducible from the repo:
%     1. swaps in the PINNED four-file vintage:
%          data/dataset_estimation_vintage.csv              (git show 7995ce7^:dataset.csv)
%          data/extended_dataset_estimation_vintage.csv     (git show 23ee1b7^:data/extended_dataset.csv)
%          data/model_data_quarterly_estimation_vintage.csv (git show 7b57da7:data/model_data_quarterly.csv)
%          data/model_data_manifest_estimation_vintage.csv  (git show 7b57da7:data/model_data_manifest.csv)
%        (data/l2_data_layer.mat is already the frozen 2026-05-31 artifact all transcriptions used;
%         it is NOT regenerated here.)
%     2. re-runs the five core estimators in ISOLATED matlab -batch subprocesses (the scripts
%        call `clear`), 3. compares key coefficients to the LIVE assignments parsed from
%        archive/au_pac.mod, 4. snapshots outputs to data/pac_blocks/vintage_snapshots/ (committed),
%     5. RESTORES everything (onCleanup-guarded).
%
%   Verdicts: EXACT (<1e-3), CLOSE (<0.01), MISMATCH. b1_c is informational (documented clamp).
%   Report: data/pac_blocks/vintage_snapshots/REPRODUCTION_REPORT.txt

here       = fileparts(mfilename('fullpath'));      % .../data
projectdir = fileparts(here);                        % repo root
pb         = fullfile(here, 'pac_blocks');
snapdir    = fullfile(pb, 'vintage_snapshots');
if ~exist(snapdir, 'dir'), mkdir(snapdir); end
matlabbin  = fullfile(matlabroot, 'bin', 'matlab');

% live-file <-> pinned-vintage pairs
swaps = { ...
  fullfile(projectdir, 'dataset.csv'),            fullfile(here, 'dataset_estimation_vintage.csv'); ...
  fullfile(here, 'extended_dataset.csv'),         fullfile(here, 'extended_dataset_estimation_vintage.csv'); ...
  fullfile(here, 'model_data_quarterly.csv'),     fullfile(here, 'model_data_quarterly_estimation_vintage.csv'); ...
  fullfile(here, 'model_data_manifest.csv'),      fullfile(here, 'model_data_manifest_estimation_vintage.csv') ...
};
for s = 1:size(swaps,1), assert(exist(swaps{s,2},'file')==2, 'missing pinned vintage: %s', swaps{s,2}); end

% estimators, results files, coefficient map
jobs = { ...
  'estimate_pac_consumption',  'results_consumption.txt', { ...
      {'beta_0\s*\([^)]*\)\s*([-+]?\d+\.?\d*)', 'b0_c', false}, ...
      {'beta_1\s*\([^)]*\)\s*([-+]?\d+\.?\d*)', 'b1_c', true}}; ...
  'estimate_pac_employment',   'results_employment.txt', { ...
      {'beta_0\s*\([^)]*\)\s*([-+]?\d+\.?\d*)', 'b0_n', false}, ...
      {'beta_1\s*\([^)]*\)\s*([-+]?\d+\.?\d*)', 'b1_n', false}}; ...
  'estimate_pac_housing_inv',  'results_housing_inv.txt', { ...
      {'beta_0\s*\([^)]*\)\s*([-+]?\d+\.?\d*)', 'b0_ih', false}, ...
      {'beta_1\s*\([^)]*\)\s*([-+]?\d+\.?\d*)', 'b1_ih', false}}; ...
  'estimate_trade_exports',    'results_exports.txt', { ...
      {'b0_x\s*=\s*([-+]?\d+\.?\d*)', 'b0_x', false}, ...
      {'b1_x\s*=\s*([-+]?\d+\.?\d*)', 'b1_x', false}}; ...
  'estimate_pac_va_price',     'results_va_price.txt', { ...
      {'beta_0\s*\([^)]*\)\s*([-+]?\d+\.?\d*)', 'b0_pQ', false}}; ...
  'estimate_trade_imports_dl', 'results_imports_dl.txt', { ...
      {'b0_m_ne\s*=\s*([-+]?\d+\.?\d*)', 'b0_m_ne', false}, ...
      {'b1_m_ne\s*=\s*([-+]?\d+\.?\d*)', 'b1_m_ne', false}} ...
};

% --- backup current state; guarantee restore ----------------------------------------------
bakdir = fullfile(tempdir, ['auspac_vintage_bak_' char(datetime('now','Format','yyyyMMddHHmmss'))]);
mkdir(bakdir);
for s = 1:size(swaps,1)
    [~, nm, ex] = fileparts(swaps{s,1});
    copyfile(swaps{s,1}, fullfile(bakdir, [nm ex]));
end
for j = 1:size(jobs,1)
    for ext = {'.txt', '.mat'}
        f = fullfile(pb, strrep(jobs{j,2}, '.txt', ext{1}));
        if exist(f, 'file'), copyfile(f, fullfile(bakdir, ['res_' strrep(jobs{j,2},'.txt',ext{1})])); end
    end
end
cleanup = onCleanup(@() restore_all(bakdir, swaps, pb, jobs)); %#ok<NASGU>

% --- swap in the vintage (vintage mode only) -----------------------------------------------
if strcmp(mode, 'vintage')
    for s = 1:size(swaps,1), copyfile(swaps{s,2}, swaps{s,1}); end
    fprintf('four-file estimation vintage swapped in (all end 2024Q4 / pre-redirect model-data)\n');
else
    fprintf('CURRENT mode: no swap; verifying live .mod vs the committed current data chain\n');
end

% --- parse live au_pac.mod assignments -----------------------------------------------------
modtxt = fileread(fullfile(projectdir, 'archive', 'au_pac.mod'));
modval = @(p) str2double(regexp(modtxt, ['^\s*' p '\s*=\s*([-+]?\d+\.?\d*)\s*;'], 'tokens', 'once', 'lineanchors'));

% --- run each estimator in an isolated subprocess ------------------------------------------
L = {}; L{end+1} = sprintf('ESTIMATION REPRODUCTION REPORT  (%s mode, %s)', upper(mode), char(datetime('now')));
if strcmp(mode, 'vintage')
    L{end+1} = 'vintage: dataset.csv @7995ce7^ | extended @23ee1b7^ | model_data @7b57da7 (pre-regen) | L2 mat frozen 2026-05-31';
else
    L{end+1} = 'current committed data chain (post build_model.m 2026-07-02; L2 v1 mat frozen 2026-05-31, force-added)';
end
L{end+1} = sprintf('%-8s %14s %14s %10s   %s', 'param', 'vintage est.', 'au_pac.mod', 'diff', 'verdict');
nfail = 0;
for j = 1:size(jobs,1)
    fprintf('\n--- running %s (subprocess) ---\n', jobs{j,1});
    cmd = sprintf('"%s" -batch "cd(''%s''); run(''%s.m'');"', matlabbin, pb, jobs{j,1});
    [rc, out] = system(cmd);
    if rc ~= 0
        L{end+1} = sprintf('%-8s ESTIMATOR FAILED (rc=%d): %s', jobs{j,1}, rc, strtrim(out(max(1,end-200):end))); %#ok<AGROW>
        nfail = nfail + 1;
        continue
    end
    rtxt = fileread(fullfile(pb, jobs{j,2}));
    copyfile(fullfile(pb, jobs{j,2}), fullfile(snapdir, strrep(jobs{j,2}, '.txt', ['_' upper(mode) '.txt'])));
    for c = 1:numel(jobs{j,3})
        spec = jobs{j,3}{c};
        tok  = regexp(rtxt, spec{1}, 'tokens', 'once');
        if isempty(tok)
            L{end+1} = sprintf('%-8s PARSE FAILURE in %s', spec{2}, jobs{j,2}); nfail = nfail + 1; continue %#ok<AGROW>
        end
        est = str2double(tok{1}); mv = modval(spec{2}); d = est - mv;
        if spec{3}
            verdict = sprintf('INFO (mod=%.4f is a documented clamp)', mv);
        elseif abs(d) < 1e-3
            verdict = 'EXACT';
        elseif abs(d) < 0.01
            verdict = 'CLOSE';
        else
            verdict = 'MISMATCH'; nfail = nfail + 1;
        end
        L{end+1} = sprintf('%-8s %14.4f %14.4f %10.4f   %s', spec{2}, est, mv, d, verdict); %#ok<AGROW>
    end
end

L{end+1} = '';
if nfail == 0
    L{end+1} = sprintf('VERDICT: REPRODUCED -- the au_pac.mod core coefficients re-derive from the %s data chain.', mode);
else
    L{end+1} = sprintf('VERDICT: %d MISMATCH/FAILURE(s) -- investigate before claiming reproducibility.', nfail);
end
txt = strjoin(L, newline);
fprintf('\n%s\n', txt);
fid = fopen(fullfile(snapdir, ['REPRODUCTION_REPORT_' upper(mode) '.txt']), 'w'); fprintf(fid, '%s\n', txt); fclose(fid);
end

function restore_all(bakdir, swaps, pb, jobs)
    for s = 1:size(swaps,1)
        [~, nm, ex] = fileparts(swaps{s,1});
        b = fullfile(bakdir, [nm ex]);
        if exist(b, 'file'), copyfile(b, swaps{s,1}); end
    end
    for j = 1:size(jobs,1)
        for ext = {'.txt', '.mat'}
            b = fullfile(bakdir, ['res_' strrep(jobs{j,2}, '.txt', ext{1})]);
            if exist(b, 'file'), copyfile(b, fullfile(pb, strrep(jobs{j,2}, '.txt', ext{1}))); end
        end
    end
    fprintf('current-vintage files + pre-run results RESTORED.\n');
end
