% run_design2_mint — the DESIGN II belief-layer mint across ALL SIX production PAC
% companions (register §1.-70 Step 1 for consumption; §1.-76 Step 5 for the other five).
%
% Judge by each report file's final token, never the exit code (§1.-66: MATLAB R2026a
% can segfault at teardown after successful work, and stdout can truncate):
%   blocks/consumption_design2_mint.txt     DESIGN II MINT: ALL PASS
%   blocks/business_inv_nm_design2_mint.txt DESIGN II MINT BUSINESS_INV_NM: ALL PASS
%   blocks/housing_inv_design2_mint.txt     DESIGN II MINT HOUSING_INV: ALL PASS
%   blocks/employment_nm_design2_mint.txt   DESIGN II MINT EMPLOYMENT_NM: ALL PASS
%   blocks/pQ_nm_design2_mint.txt           DESIGN II MINT PQ_NM: ALL PASS
%   blocks/business_inv_m_design2_mint.txt  DESIGN II MINT BUSINESS_INV_M: ALL PASS
%   blocks/step5_belief_layer_report.txt    STEP 5 BELIEF LAYER: ALL PASS
%
%   $AUSPAC_MATLAB -batch "run('auspac/run_design2_mint.m')"

addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(mfilename('fullpath'));
addpath(root);                            % pval.m — the live-M_ parameter reader
addpath(fullfile(root, 'blocks'));

auxdir = fullfile(root, '..', 'archive', 'aux');
blkdir = fullfile(root, 'blocks');

try
    cd(blkdir);

    % --- consumption: the §1.-70 hand-written article, kept verbatim. It is the
    % ratification evidence and it ships the OLD host EC form on purpose (see below).
    consumption_design2;      % BY NAME, with blocks/ as CWD (AUSPAC's contract)

    % --- the other five: GENERATED from production's own companions, then minted.
    S  = design2_spec();
    D  = cell(numel(S),1);
    for i = 1:numel(S)
        make_design2(S(i), auxdir, blkdir);
        cd(blkdir);
        D{i} = design2_mint(S(i));
    end

    step5_report(root, D);
catch ME
    fprintf('DESIGN2 MINT: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
