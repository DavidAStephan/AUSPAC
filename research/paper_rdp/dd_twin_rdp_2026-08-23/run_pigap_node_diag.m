addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config; set(0,'DefaultFigureVisible','off');
here = fileparts(mfilename('fullpath'));
repo = fileparts(fileparts(fileparts(here)));
addpath(fullfile(repo,'dd_twin')); addpath(fullfile(repo,'dd_twin','parity')); addpath(here);
try
    cd(fullfile(repo,'dd_twin','model'));
    dynare('consumption_joint','stochastic','nopreprocessoroutput','notime')
    pigap_node_diag;
catch ME
    fprintf('PIGAP NODE DIAG: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
