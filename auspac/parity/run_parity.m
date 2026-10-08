% run_parity — re-run the parity exercises against the already-built joint model
% (blocks estimated and aggregated on disk). Recompiles consumption_joint (fast) to
% get M_. Judge by parity/*_report.txt tokens, never the exit code.
% ⚠⚠ "ALREADY-BUILT" MEANS AFTER A FULL run_pilot, AND NOT AFTER A SINGLE BLOCK CHECK.
% The sentence above was true only in the first case and did not say so; the assert below
% now enforces what it assumes. See that comment for the mechanism (2026-09-01, §1.-245).
%   $AUSPAC_MATLAB -batch "run('auspac/parity/run_parity.m')"
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);                                   % pval.m
addpath(fullfile(root, 'parity'));
try
    cd(fullfile(root, 'model'));
    % ⭐⭐⭐ PRECONDITION ASSERT (2026-09-01, G10 S1.2; register §1.-245). THIS SCRIPT'S HEADER
    % CLAIM WAS TRUE ONLY IMMEDIATELY AFTER A FULL run_pilot, AND SAID NOTHING ABOUT THAT.
    %
    % auspac/data/dbase_updated.mat is built INCREMENTALLY BY EVERY BLOCK IN SEQUENCE: each
    % block loads it, adds its own series and re-saves. But consumption.m:45 loads `dbase.mat`
    % -- the BASE database -- and :1141 saves `dbase_updated.mat`. Consumption runs FIRST
    % (run_pilot's order: consumption -> policy -> mining -> business_inv -> dwelling ->
    % employment -> prices -> wages -> exports -> imports -> fiscal), so running it ALONE
    % RESETS the shared database to base+consumption and DISCARDS ten blocks' contributions.
    %
    % ⛔ AND IT IS INVISIBLE: dbase_updated.mat is GITIGNORED (.gitignore:309), so the tree looks
    % clean; run_block_check.sh's header warns about CONCURRENCY ("contends for the same
    % dbase_updated.mat") but not about SEQUENTIAL RESIDUE; and run_step.sh always begins with
    % run_pilot, which repairs it -- which is why this had never been hit. Running one block
    % check and then a parity exercise is the only way to meet it, and it then died inside
    % Dynare as `dseries::plus: wrong inputs` from equation.evaluate, naming nothing.
    %
    % ⚠ THE SENTINEL IS CHOSEN BY THE PIPELINE, NOT ARBITRARILY: AU_G_DEM_GAP is written by
    % `fiscal`, the LAST block in run_pilot's order (fiscal.m:457), and every block after
    % consumption LOADS dbase_updated -- so its presence proves the WHOLE chain ran, and its
    % absence proves it did not. A series from an early block would prove nothing.
    dbchk = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    assert(ismember('AU_G_DEM_GAP', dbchk.name), ...
        ['run_parity: auspac/data/dbase_updated.mat does NOT carry AU_G_DEM_GAP, which the ' ...
         'LAST block in the pipeline (fiscal) writes. The database has been truncated by a ' ...
         'SINGLE-BLOCK run -- run_block_check.sh resets it to base+consumption, because ' ...
         'consumption.m loads dbase.mat rather than dbase_updated.mat. The parity exercises ' ...
         'read this database and cannot run against a partial one.\n' ...
         '  FIX: matlab -batch "run(''auspac/run_pilot.m'')"  (rebuilds every block in order), ' ...
         'then re-run this script.']);
    clear dbchk
    monetary_irf;
    tot_parking;
    govt_shock;
    cutover_package;   % scoping §6 items 1 and 4 (§1.-76)
catch ME
    fprintf('PARITY: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
