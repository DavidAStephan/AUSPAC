% ROW N1.4 SMOKE — generate only. Does the consol rewrite produce the model it claims?
% No solve: this tests the GENERATOR and the compiled dimensions (P1), nothing economic.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))))), 'dd_twin');
assert(isfolder(root), 'n14: dd_twin not at %s', root);
addpath(root); addpath(fullfile(root,'model')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'blocks'));
cd(fullfile(root,'model'));
info = build_joint_mce(struct('mode','mce','fin',true));  %#ok<NASGU>
txt = fileread('consumption_joint_mce.mod');
ok = @(lbl,c) fprintf('N14 %-52s %s\n', lbl, string(logical(c)));
ok('AU_PV_I is the consol',            ~isempty(regexp(txt, 'AU_PV_I\s*=\s*\(1-0\.97\)\*\(\(AU_I_AU-au_iss_dom\)-AU_PV_ANCHOR_I\)\+0\.97\*AU_PV_I\(\+1\)', 'once')));
ok('AU_PV_ANCHOR_I declared + defined', ~isempty(regexp(txt, 'AU_PV_ANCHOR_I\s*=\s*0\.995\*AU_PV_ANCHOR_I\(-1\)\+\(1-0\.995\)\*AU_I_GAP', 'once')));
ok('the 40-term average is GONE',       isempty(regexp(txt, 'AU_I_GAP\(\+39\)', 'once')));
ok('AU_I10Y_GAP identity UNCHANGED',   ~isempty(regexp(txt, 'AU_I10Y_GAP\s*=\s*AU_PV_I\+AU_TP_GAP\+res_AU_I10Y;', 'once')));
ok('no belief literal left in AU_PV_I', isempty(regexp(txt, 'AU_PV_I\s*=\s*0\.1848', 'once')));
m = regexp(txt, 'AU_I_GAP\(\+(\d+)\)', 'tokens');
fprintf('N14 max explicit AU_I_GAP lead now: %d (was 39)\n', max([0 cellfun(@(c) str2double(c{1}), m)]));
dynare consumption_joint_mce.mod nograph nostrict console
fprintf('N14 COMPILED endo=%d exo=%d param=%d maximum_lead=%d orig_maximum_endo_lead=%d\n', ...
        M_.endo_nbr, M_.exo_nbr, M_.param_nbr, M_.maximum_lead, M_.orig_maximum_endo_lead);
fprintf('N14 DONE\n');
