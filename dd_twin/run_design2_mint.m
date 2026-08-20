% run_design2_mint — standalone driver for the DESIGN II composite-target mint on
% the REAL production consumption companion (register §1.-70 Step 1).
% Judge by dd_twin/blocks/consumption_design2_mint.txt's final token, never the
% exit code (§1.-66: MATLAB R2026a can segfault at teardown after successful work).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_design2_mint.m')"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(mfilename('fullpath'));
addpath(root);                            % pval.m — the live-M_ parameter reader

try
    cd(fullfile(root, 'blocks'));
    consumption_design2;      % BY NAME, with blocks/ as CWD (the twin's contract)
catch ME
    fprintf('DESIGN2 MINT: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
