addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model'));
try
    cd(fullfile(root, 'model'));
    pf_seed_convention_probe;
catch ME
    fprintf('PF SEED CONVENTION PROBE: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
