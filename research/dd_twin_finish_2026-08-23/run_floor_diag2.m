addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
here = fileparts(mfilename('fullpath')); root = fullfile(fileparts(fileparts(here)),'dd_twin');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model')); addpath(here);
try
    cd(fullfile(root,'model'));
    dynare('consumption_joint','stochastic','nopreprocessoroutput','notime')
    floor_diag2;
catch ME
    fprintf('FLOOR DIAG 2: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
