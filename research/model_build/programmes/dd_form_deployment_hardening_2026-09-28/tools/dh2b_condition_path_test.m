% dh2b_condition_path_test -- DH2b: auspac/scenario/condition_path.m reproduces the DH2a measurements and the eps_i arm.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model')); addpath(fullfile(root, 'scenario'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh2', 'condition_path_test.txt');
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
H = 60; [init, innov0, exon, last] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
gdp = @(s) 100*(log(s.AU_YER(rs).data) - log(s0.AU_YER(rs).data)); pk = @(v) v(find(abs(v(1:40)) == max(abs(v(1:40))), 1));
leg = @(v, i, p, w) struct('var', v, 'instr', i, 'mode', 'delta', 'path', p, 'window', w);
ok = true;
% T1: partnered 1-q +0.25 == the directly fired arm
[s1, ~, info] = condition_path(init, H, innov0, exon, last, s0, leg('AU_I_GAP', 'res_AU_I_GAP', 0.25, [1 1]));
X = innov0.data; j = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, 'res_bs_i_gap')); X(1, [j jp]) = X(1, [j jp]) + 0.25;
sa = simul_backward_model(init, H, dseries(X, last+1, exon)); d = max(abs(gdp(s1) - gdp(sa)));
rep('T1 partnered (i) vs the fired eps_i arm: max|dGDP| %.2e  partner %s  S2 %d S3 %d : %d\n', d, info.leg(1).partner, info.leg(1).S2, info.leg(1).S3, d < 1e-9); ok = ok && d < 1e-9;
% T2: 4-q path, both conventions, against DH2a's printed peaks (-0.6160 P, -0.3814 N)
for c = {{'partnered', -0.6160}, {'naive', -0.3814}}
    s1 = condition_path(init, H, innov0, exon, last, s0, leg('AU_I_GAP', 'res_AU_I_GAP', 0.25*ones(4,1), [1 4]), struct('beliefs', c{1}{1}));
    v = pk(gdp(s1)); rep('T2 %-9s (ii) GDP peak %+8.4f vs DH2a %+8.4f : %d\n', c{1}{1}, v, c{1}{2}, abs(v - c{1}{2}) < 5e-5); ok = ok && abs(v - c{1}{2}) < 5e-5;
end
% T3: exogenous driver and residual driver (DH2a (iv) +0.2526, (v) +0.0822)
s1 = condition_path(init, H, innov0, exon, last, s0, leg('AU_PCOM_L', 'res_AU_PCOM', 0.10*ones(8,1), [1 8])); v = pk(gdp(s1));
rep('T3 commodity (iv) GDP peak %+8.4f vs DH2a +0.2526 : %d\n', v, abs(v - 0.2526) < 5e-5); ok = ok && abs(v - 0.2526) < 5e-5;
s1 = condition_path(init, H, innov0, exon, last, s0, leg('AU_WDR_L', 'AU_WDR_L', 0.01*ones(8,1), [1 8])); v = pk(gdp(s1));
rep('T3 world demand (v) GDP peak %+8.4f vs DH2a +0.0822 : %d\n', v, abs(v - 0.0822) < 5e-5); ok = ok && abs(v - 0.0822) < 5e-5;
% T4: two interacting legs solved jointly (rate path + commodity path), both hit exactly
L2 = [leg('AU_I_GAP', 'res_AU_I_GAP', 0.25*ones(4,1), [1 4]), leg('AU_PCOM_L', 'res_AU_PCOM', 0.10*ones(8,1), [1 8])];
[s1, ~, info] = condition_path(init, H, innov0, exon, last, s0, L2);
rep('T4 joint legs: hits %.2e / %.2e  S3 %d  solves %d : %d\n', info.leg(1).hit, info.leg(2).hit, info.leg(1).S3, info.solves, all([info.leg.S2]) && info.leg(1).S3);
ok = ok && all([info.leg.S2]) && info.leg(1).S3;
rep('CONDITION_PATH TEST: %s\n', char(string(ifelse_(ok, 'ALL PASS', 'A TEST FAILED'))));
function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
