% dh1_levels -- DH1: the no-shock R0 path to T=200 on the LIVE rebase calibration (whatever rebase_calibration.txt holds now).
% Writes evidence/dh1/levels_<DH1_TAG>.txt. Run from the repo root:
%   DH1_TAG=held matlab -batch "addpath('research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/tools'); dh1_levels"
repo = pwd; root = fullfile(repo, 'auspac'); tag = getenv('DH1_TAG'); if isempty(tag), tag = 'live'; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh1', ['levels_' tag '.txt']);
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare consumption_joint.mod nograph noclearall nopreprocessoroutput;
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
H = 200; [init, innov0, ~, last, desc] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
Q = [1 4 8 20 40 100 160 200];
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
md = strtrim(regexp(cal, 'model_md5=(\w+)', 'tokens', 'once')); md = md{1};
fprintf(fid, 'dh1_levels | %s | tag %s | calibration model_md5 %s | res_carry %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), tag, md, desc.res_carry);
for k = {'YUP','NADD','MUP','YUP_REF','NADD_REF','MUP_REF'}
    t = regexp(cal, ['(?m)^' k{1} '=(\S+)'], 'tokens', 'once'); fprintf(fid, '%-9s %s\n', k{1}, t{1});
end
fprintf(fid, '%-22s%s\n', 'quarter', sprintf('%11s', strcat('Q', string(Q))));
row = @(nm, v) fprintf(fid, '%-22s%s\n', nm, sprintf('%+11.5f', v(Q)));
row('100*log AU_YER', 100*log(s0.AU_YER(rs).data));
row('AU_Y_GAP x100', 100*s0.AU_Y_GAP(rs).data);
row('AU_YHAT_NM_DEM x100', 100*s0.AU_YHAT_NM_DEM(rs).data);
row('AU_U_GAP pp', s0.AU_U_GAP(rs).data);
row('policy rate % ann', 4*s0.AU_I_AU(rs).data);
row('CPI % ann', 4*s0.AU_PI_AU(rs).data);
fprintf(fid, 'finite over %d q: %d\n', H, all(isfinite(s0.AU_YER(rs).data)));
fprintf('dh1_levels -> %s\n', out);
