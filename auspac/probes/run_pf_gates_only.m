% run_pf_gates_only — the PF GATES exhibit alone (P63 diagnosis); judge by the report token.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
try, cd(fullfile(root,'model')); pf_gates_auspac; catch ME, fprintf('PF GATES: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end
