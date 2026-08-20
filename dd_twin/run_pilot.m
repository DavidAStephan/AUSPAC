% run_pilot — dd-twin consumption-pilot orchestrator (register §1.-69 §4 block 0).
% Sequence: data bridge -> block estimation -> aggregate joint model -> pilot gate.
% Run from anywhere: matlab -batch "run('dd_twin/run_pilot.m')" or -sd dd_twin.
% Judge by pilot_gate_report.txt's final token, never the exit code (§1.-66).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(mfilename('fullpath'));

try
    fprintf('=== PILOT step 1: data bridge ===\n');
    run(fullfile(root, 'data', 'build_dbase.m'));

    fprintf('=== PILOT step 2: consumption block estimation ===\n');
    cd(fullfile(root, 'blocks'));
    consumption;

    fprintf('=== PILOT step 3: aggregate + compile joint model ===\n');
    cd(fullfile(root, 'model'));
    build_joint;

    fprintf('=== PILOT step 4: baseline-replication gate ===\n');
    addpath(fullfile(root, 'gates'));
    pilot_gate;   % CWD stays model/ (the script's documented contract)
catch ME
    fprintf('PILOT: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
