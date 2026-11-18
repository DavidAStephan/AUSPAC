% run_pf_phase0_only -- programme A3 (2026-11-18): run_pf_battery's header and its FIRST leg alone (the backward-against-perfect-foresight wall), a pre-test.
addpath(fullfile(getenv('AUSPAC_ROOT'), 'auspac')); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(getenv('AUSPAC_ROOT'), 'auspac'); addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
cd(fullfile(root, 'model')); pf_phase0_probe;
