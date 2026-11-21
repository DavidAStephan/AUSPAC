% run_hyb_only -- the hybrid monetary exhibit ALONE (the last leg of probes/run_pf_battery.m), in the tree named by AUSPAC_ROOT (2026-11-21:
% full battery HHF1 aborted in this leg; the fix is tested here before another battery). The exhibit asserts its own preconditions (the
% phase-2 report on disk) and writes parity/hyb_monetary_irf_report.txt in that tree. Judge by the report's tokens.
root = fullfile(getenv('AUSPAC_ROOT'), 'auspac'); assert(isfile(fullfile(root, 'model', 'consumption_joint.mod')), 'run_hyb_only: AUSPAC_ROOT is not a tree');
set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model'));
    hyb_monetary_irf;
    fprintf('HYB ONLY: RETURNED\n');
catch ME
    fprintf('HYB ONLY: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
