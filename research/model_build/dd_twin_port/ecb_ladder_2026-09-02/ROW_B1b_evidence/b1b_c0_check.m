% b1b_c0_check.m -- ROW B1b: re-run pf_class_shocks_probe.m's CONTROL C0 logic ALONE (verifier read: a ROW a.ishk
% from pf_exhibit_setup would fail C0's isequaln against a COLUMN clone). Same statements as
% pf_class_shocks_probe.m:216-222, T = 200 as that probe; the eps_i arm is taken from shock_defs('class'), which
% ROW B1b partnered, so this is exactly the case the verifier named. Also prints P1's runtime leg (:182-183).
%   matlab -sd research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1b_evidence -batch "b1b_c0_check"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare_config;
here = pwd; repo = fileparts(fileparts(fileparts(fileparts(fileparts(here))))); root = fullfile(repo, 'dd_twin');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model')); addpath(fullfile(root, 'probes'));
out = fullfile(here, 'pf_class_C0.txt'); fid = fopen(out, 'w');
try
    cd(fullfile(root, 'model'));
    T = 200;
    S0 = pf_exhibit_setup(T, []);
    ARMS = shock_defs('class'); ix_i = find(strcmp({ARMS.cert}, 'eps_i'), 1);
    shk_i = struct('name', {ARMS(ix_i).exo}, 'size', 0.25);
    S_fresh = pf_exhibit_setup(T, [], shk_i);
    a_clone = S0.a;
    a_clone.ishk  = find(ismember(S0.xnames, ARMS(ix_i).exo));
    a_clone.shock = 0.25;
    c0 = isequaln(S_fresh.a, a_clone);
    fprintf(fid, 'eps_i class arm exo = {%s}\n', strjoin(ARMS(ix_i).exo, ','));
    fprintf(fid, 'S0.a.ishk size %dx%d = [%s] ; S_fresh.a.ishk size %dx%d ; clone size %dx%d\n', size(S0.a.ishk), ...
            num2str(S0.a.ishk(:)'), size(S_fresh.a.ishk), size(a_clone.ishk));
    fprintf(fid, 'P1 runtime leg: S0.ishk = %d (live res_AU_I_GAP = %d) : %s\n', S0.ishk, ...
            find(strcmp(S0.xnames, 'res_AU_I_GAP')), string(isequal(S0.ishk, find(strcmp(S0.xnames, 'res_AU_I_GAP')))));
    fprintf(fid, 'C0 (isequaln(S_fresh.a, a_clone)) : %s\n', string(c0));
    fprintf(fid, 'B1b C0 CHECK: %s\n', ternary(c0, 'PASS', 'FAIL'));
catch ME
    fprintf(fid, 'B1b C0 CHECK: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
fclose(fid); cd(here); type(out);
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
