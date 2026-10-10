% run_pf_tail -- CN1 v3 clone only (register §1.-785): the three run_pf_battery steps the clone's CN1C3 battery never reached (pf_e2_e3
% crashed on a file the clone lacked, archive/pf/pf_e2_report.txt). Same preamble and order as run_pf_battery.m.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac')); addpath(auspac_paths('dynare')); dynare_config;
set(0,'DefaultFigureVisible','off'); root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
try
    cd(fullfile(root, 'model')); pf_e2_e3;
    cd(fullfile(root, 'model')); pf_gates_auspac;
    cd(fullfile(root, 'model')); hyb_monetary_irf;
    fprintf('PF TAIL: DONE\n');
catch ME
    fprintf('PF TAIL: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
