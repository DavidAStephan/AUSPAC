% b1_c2_negative.m -- ROW B1 control C2, SEEN TO FAIL. Recompiles the consumption BLOCK (its json is what
% cherrypick reads) and runs Dynare's own cherrypick() twice into scratch folders OUTSIDE the repo:
%   (+) the block's real list  -> belief_state_arrival must PASS;
%   (-) the same list WITHOUT 'AU_BS_U_GAP' -> it must RAISE. AU_BS_U_GAP is the adversarial choice: its NAME
%       survives in model.inc inside AU_BS_I_GAP's law, so a name-presence test would pass this case.
% Run by NAME with this folder as the start dir (run() re-anchors CWD, README 'Conventions'):
%   matlab -sd research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence -batch "b1_c2_negative"
% Writes nothing under dd_twin/ except the block's gitignored build dir. Judge by the final line.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
repo = fileparts(fileparts(fileparts(pwd))); root = fullfile(repo, 'dd_twin');
assert(isfile(fullfile(root, 'blocks', 'consumption.mod')), 'b1_c2_negative: start dir must be ROW_B1_evidence');
addpath(root); addpath(fullfile(root, 'blocks'));
scr = fullfile(tempdir, 'b1_c2_negative'); if isfolder(scr), rmdir(scr, 's'); end; mkdir(scr);
cd(fullfile(root, 'blocks'));
dynare('consumption', 'nopreprocessoroutput', 'notime');
% ⚠ ONLY THE TWELVE AU_BS_* TAGS: cherrypick() of the PAC host needs M_.pac populated by pac.initialize, which
% only consumption.m's full run provides (first trial: "Unrecognized field name
% list_of_variables_in_companion_var"). The arrival check reads only the AU_BS_* equations, and the drop
% mechanism -- an unlisted tag is not written -- does not depend on which other tags are listed.
full = {'AU_BS_YHAT_NM', 'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', ...
        'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP', 'AU_BS_I_GAP', 'AU_BS_I_GAP_LAG', 'AU_BS_PI_GAP', ...
        'AU_BS_U_GAP', 'AU_BS_YHAT_US'};
% the list must be the one consumption.m actually carries -- asserted, not assumed
src = fileread('consumption.m');
for k = 1:numel(full)
    assert(~isempty(strfind(src, ['''' full{k} ''''])), 'b1_c2_negative: %s is not in consumption.m''s cherrypick list', full{k});
end
okP = false; okN = false;
cherrypick('consumption', fullfile(scr, 'pos'), full, false);
try
    belief_state_arrival(fullfile(scr, 'pos'), 'belief_state_decl.inc'); okP = true;
catch ME
    fprintf('(+) UNEXPECTED FAILURE: %s\n', ME.message);
end
drop = setdiff(full, {'AU_BS_U_GAP'}, 'stable');
cherrypick('consumption', fullfile(scr, 'neg'), drop, false);
minc = fileread(fullfile(scr, 'neg', 'model.inc'));
fprintf('(-) AU_BS_U_GAP name still present in the dropped model.inc (read by AU_BS_I_GAP): %d\n', ...
        ~isempty(regexp(minc, '(?<![A-Za-z0-9_])AU_BS_U_GAP(?![A-Za-z0-9_])', 'once')));
try
    belief_state_arrival(fullfile(scr, 'neg'), 'belief_state_decl.inc');
    fprintf('(-) ⛔ DID NOT FIRE on a list missing AU_BS_U_GAP\n');
catch ME
    okN = true; fprintf('(-) FIRED as it must: %s\n', ME.message);
end
fprintf('B1 C2 NEGATIVE CONTROL: positive %s ; negative %s => %s\n', string(okP), string(okN), ...
        ternary(okP && okN, 'PASS', 'FAIL'));
cd(repo);
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
