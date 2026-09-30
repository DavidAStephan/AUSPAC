function check_calibration_sync()
%CHECK_CALIBRATION_SYNC  Re-run every estimator and flag which now produce DIFFERENT numbers than
%   their committed results_*.matport.txt snapshot -- i.e. whose au_pac.mod coefficients may be STALE
%   because the single-source model-data CSV changed since the coefficient was last transcribed.
%
%   It does NOT edit au_pac.mod. Auto-writeback of ~100 heterogeneously-formatted parameters into the
%   production model is unsafe, so this instead tells you WHICH blocks to refresh; then re-run that
%   estimator and transcribe its printed coefficient into au_pac.mod (or use archive/aux/patch_hpac.m /
%   patch_pv.m for the belief-VAR h/pv vectors). Uses each block's git-tracked results_*.matport.txt as
%   the "last-committed coefficient" snapshot -- no per-estimator parameter map needed. Drifted results
%   files are restored to their committed snapshot so the working tree is left clean.
%
%   Run this after build_model.m (or any model-data CSV edit) to see whether the model's calibration
%   is still consistent with the data.
%
%   Usage:  matlab -batch "cd data; check_calibration_sync"

here = fileparts(mfilename('fullpath'));
root = fileparts(here);
pb   = fullfile(here, 'pac_blocks');
addpath(here); addpath(fullfile(pb, 'matlab_io')); addpath(fullfile(pb, 'pac_helpers')); addpath(pb);

D = dir(fullfile(pb, 'estimate_*.m'));
insync = {}; drift = {}; failed = {}; noresults = {};
fprintf('\n=== check_calibration_sync: re-running %d estimators against their committed snapshots ===\n', numel(D));
for i = 1:numel(D)
    nm    = D(i).name(1:end-2);              % strip .m
    short = strrep(nm, 'estimate_', '');
    rf    = fullfile(pb, ['results_' short '.matport.txt']);
    had   = exist(rf, 'file') == 2;
    fprintf('[%3d/%3d] %-42s ... ', i, numel(D), short);
    try
        run_isolated(nm);
        if had && exist(rf, 'file') == 2
            [st, ~] = system(sprintf('git -C "%s" diff --quiet -- "%s"', root, rf));
            if st == 0
                insync{end+1} = short; fprintf('in sync\n'); %#ok<AGROW>
            else
                drift{end+1} = short; fprintf('*** DRIFTED ***\n'); %#ok<AGROW>
                system(sprintf('git -C "%s" checkout -- "%s"', root, rf));   % restore committed snapshot
            end
        else
            noresults{end+1} = short; fprintf('(no results snapshot -- not comparable)\n'); %#ok<AGROW>
        end
    catch e
        failed{end+1} = short; fprintf('RUN FAILED: %s\n', e.message); %#ok<AGROW>
    end
end

fprintf('\n=== calibration sync: %d in-sync, %d DRIFTED, %d no-snapshot, %d run-failed ===\n', ...
        numel(insync), numel(drift), numel(noresults), numel(failed));
if ~isempty(drift)
    fprintf('\nDRIFTED -- au_pac.mod coefficient(s) may be STALE; refresh these blocks:\n  %s\n', ...
            strjoin(drift, sprintf('\n  ')));
end
if ~isempty(failed)
    fprintf('\nRUN-FAILED -- need manual attention (missing input / bug):\n  %s\n', strjoin(failed, ', '));
end
if isempty(drift) && isempty(failed)
    fprintf('All estimators with a snapshot are in sync with the current model-data CSV.\n');
end
end

function run_isolated(name)
    if is_function(name), feval(name); else, run(which(name)); end
end

function tf = is_function(name)
    try, nargin(name); tf = true; catch, tf = false; end
end
