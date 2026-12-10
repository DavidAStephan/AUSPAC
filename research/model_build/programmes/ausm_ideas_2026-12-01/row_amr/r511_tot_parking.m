% R511 (register §1.-1247): re-run PARITY 2 alone on the record so its token cites the ruling.
% CWD = auspac/model (the parity contract). Compiles the joint as build_joint does, then tot_parking.
here = pwd;
assert(endsWith(here, fullfile('auspac','model')), 'run with CWD = auspac/model');
root = fileparts(here);
addpath(root); addpath(auspac_paths('dynare')); dynare_config;
addpath(fullfile(root,'parity'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
tot_parking;
fprintf('R511 TOT_PARKING DONE\n');
