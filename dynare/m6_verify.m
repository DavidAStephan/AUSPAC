% m6_verify.m -- M6 (2026-07-26) SCRATCH/UNTRACKED. Independent verification of the
% "commodity elasticity of s_gap is wrong-signed in REGIME=1/2" claim.
%
% Runs the UNMODIFIED tracked dynare/au_pac.mod at REGIME=0,1,2 and extracts the
% eps_pcom IRFs for s_gap and pcom_gap on the CURRENT_IRF_PINS convention
% (eps_pcom = 10%, i.e. sc = 10/stderr(eps_pcom)).
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m6_verify"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
OUT = '/Users/davidstephan/Documents/AUSPAC/research/m6_2026-07-26';
res = struct();

for r = [0 1 2]
    clear oo_ M_ options_ ys0_ ex0_ estim_params_ bayestopt_ dataset_ dataset_info;
    fprintf('\n########## M6_VERIFY REGIME=%d (baseline, tracked mod) ##########\n', r);
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall', r));

    stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_pcom'), strcmp(M_.exo_names,'eps_pcom')));
    sc   = 10.0/stdv;                      % pins convention: eps_pcom = 10 (percent-class dln_pcom)

    s  = oo_.irfs.s_gap_eps_pcom(:)    * sc;   % fraction class
    p  = oo_.irfs.pcom_gap_eps_pcom(:) * sc;   % percent class (level of real commodity price, %)

    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    k = sprintf('r%d', r);
    res.(k).stdv   = stdv;
    res.(k).sc     = sc;
    res.(k).s_gap  = s;
    res.(k).pcom   = p;
    res.(k).maxeig = max(abs(ev));
    res.(k).n_exp  = sum(abs(ev) > 1 + 1e-6);
    res.(k).nfwd   = M_.nsfwrd;
    res.(k).endo_nbr = M_.endo_nbr;

    fprintf('\n=== REGIME=%d : 10%% eps_pcom (sigma=%.4f, sc=%.6f) ===\n', r, stdv, sc);
    fprintf('  maxeig=%.6f  n_exp=%d  nfwd=%d\n', res.(k).maxeig, res.(k).n_exp, res.(k).nfwd);
    fprintf('   q   pcom_gap(%%)   s_gap(x100=%%)   APPREC(%%)   elast_dep=s/pcom  elast_app=-s/pcom\n');
    for t = [1 2 3 4 5 6 8 10 13 16 20 30 40]
        fprintf('%4d %12.5f %14.5f %12.5f %16.6f %18.6f\n', t, p(t), 100*s(t), -100*s(t), ...
                100*s(t)/p(t), -100*s(t)/p(t));
    end
    [~,ipk] = max(abs(s));
    fprintf('  s_gap PEAK %+.4f%% @Q%d ; first quarter with s_gap<0 (apprec): Q%d\n', ...
            100*s(ipk), ipk, find(s<0,1));
    fprintf('  sign pattern Q1..Q8 (+ = DEPRECIATION): %s\n', ...
            regexprep(num2str(sign(s(1:8))'),'\s+',' '));
end

save(fullfile(OUT,'m6_baseline.mat'),'res');
fprintf('\n[m6_verify] wrote %s/m6_baseline.mat\n', OUT);
