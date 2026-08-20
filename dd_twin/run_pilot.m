% run_pilot — dd-twin consumption-pilot orchestrator (register §1.-69 §4 block 0,
% extended at §1.-70 Step 1 part 2 with the Design II composite target).
% Sequence: data bridge -> Design II mint on the production companion -> block
% estimation -> aggregate joint model -> pilot gate.
% Run from anywhere: matlab -batch "run('dd_twin/run_pilot.m')" or -sd dd_twin.
% Judge by the report FILES' final tokens, never the exit code (§1.-66):
%   blocks/consumption_design2_mint.txt   DESIGN II MINT: ALL PASS
%   blocks/consumption_block_report.txt   CONSUMPTION BLOCK: ESTIMATED
%   gates/pilot_gate_report.txt           PILOT GATE: ALL PASS

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(mfilename('fullpath'));
addpath(root);                              % pval.m — the live-M_ parameter reader

try
    fprintf('=== PILOT step 1: data bridge ===\n');
    run(fullfile(root, 'data', 'build_dbase.m'));

    fprintf('=== PILOT step 2: DESIGN II mint on the production 23-state companion ===\n');
    cd(fullfile(root, 'blocks'));
    consumption_design2;

    fprintf('=== PILOT step 3: consumption block estimation (composite target) ===\n');
    cd(fullfile(root, 'blocks'));
    consumption;

    fprintf('=== PILOT step 4: aggregate + compile joint model ===\n');
    cd(fullfile(root, 'model'));
    build_joint;

    fprintf('=== PILOT step 5: gates ===\n');
    addpath(fullfile(root, 'gates'));
    pilot_gate;   % CWD stays model/ (the script's documented contract)
catch ME
    fprintf('PILOT: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
