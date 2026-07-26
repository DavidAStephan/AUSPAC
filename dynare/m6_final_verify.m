% m6_final_verify.m -- M6 FINAL-VERIFIER pass (2026-07-26). SCRATCH/UNTRACKED.
% Independent re-measurement, from the CURRENT (post-fix) TRACKED dynare/au_pac.mod,
% of the Q1 commodity elasticity of s_gap in all three regimes, plus the COMFX=1
% variant that the beta_s_news calibration comment now claims.
%
% Convention (CURRENT_IRF_PINS.txt): eps_pcom = 10%  => sc = 10/stderr(eps_pcom).
% s_gap is FRACTION class (x100 = %); pcom_gap is PERCENT class.
% Appreciation elasticity (pp/pp, + = AUD APPRECIATES) = -100*s_gap(t)/pcom_gap(t).
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m6_final_verify"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
OUT = '/Users/davidstephan/Documents/AUSPAC/research/m6_2026-07-26';
fin = struct();

for cf = [0 1]            % COMFX off (production) then on
for r  = [0 1 2]
    clear oo_ M_ options_ ys0_ ex0_ estim_params_ bayestopt_ dataset_ dataset_info;
    fprintf('\n########## M6_FINAL_VERIFY REGIME=%d COMFX=%d (POST-FIX tracked mod) ##########\n', r, cf);
    eval(sprintf('dynare au_pac.mod -DREGIME=%d -DCOMFX=%d nograph nolog noclearall', r, cf));

    stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_pcom'), strcmp(M_.exo_names,'eps_pcom')));
    sc   = 10.0/stdv;

    s = oo_.irfs.s_gap_eps_pcom(:)    * sc;
    p = oo_.irfs.pcom_gap_eps_pcom(:) * sc;
    e = -100*s./p;                                  % appreciation elasticity pp/pp

    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    k = sprintf('c%d_r%d', cf, r);
    fin.(k).stdv = stdv; fin.(k).sc = sc;
    fin.(k).s_gap = s; fin.(k).pcom = p; fin.(k).elast = e;
    fin.(k).maxeig = max(abs(ev));
    fin.(k).n_exp  = sum(abs(ev) > 1 + 1e-6);
    fin.(k).nfwd   = M_.nsfwrd;

    fprintf('\n=== FINAL REGIME=%d COMFX=%d : 10%% eps_pcom (sigma=%.4f, sc=%.6f) ===\n', r, cf, stdv, sc);
    fprintf('  max|eig| = %.9f   n_exp = %d   nfwd = %d\n', fin.(k).maxeig, fin.(k).n_exp, fin.(k).nfwd);
    fprintf('   q   pcom_gap(%%)    s_gap(%%)   APPREC_ELAST(pp/pp)\n');
    for t = [1 2 3 4 8 13 20 40]
        fprintf('%4d %12.5f %12.5f %20.6f\n', t, p(t), 100*s(t), e(t));
    end
    ia = find(s < 0, 1);
    fprintf('  FIRST APPRECIATING QUARTER: Q%d\n', ia);
    fprintf('  sign(s_gap) Q1..Q6 (+ = DEPRECIATION = WRONG SIGN): %s\n', ...
            regexprep(num2str(sign(s(1:6))'),'\s+',' '));
    [~,ipk] = max(abs(s));
    fprintf('  s_gap PEAK %+.4f%% @Q%d\n', 100*s(ipk), ipk);
end
end

fprintf('\n\n================ M6 FINAL SUMMARY (Q1 appreciation elasticity, pp/pp) ================\n');
fprintf('  COMFX=0 (production):  R0 %+.6f | R1 %+.6f | R2 %+.6f\n', ...
        fin.c0_r0.elast(1), fin.c0_r1.elast(1), fin.c0_r2.elast(1));
fprintf('  COMFX=1 :              R0 %+.6f | R1 %+.6f | R2 %+.6f\n', ...
        fin.c1_r0.elast(1), fin.c1_r1.elast(1), fin.c1_r2.elast(1));
fprintf('  max|eig| COMFX=0    :  R0 %.9f | R1 %.9f | R2 %.9f\n', ...
        fin.c0_r0.maxeig, fin.c0_r1.maxeig, fin.c0_r2.maxeig);
fprintf('  max|eig| COMFX=1    :  R0 %.9f | R1 %.9f | R2 %.9f\n', ...
        fin.c1_r0.maxeig, fin.c1_r1.maxeig, fin.c1_r2.maxeig);
fprintf('  SIGN TEST (all three regimes appreciate at Q1): %s\n', ...
        mat2str([fin.c0_r0.elast(1) fin.c0_r1.elast(1) fin.c0_r2.elast(1)] > 0));
save(fullfile(OUT,'m6_final_verify.mat'),'fin');
fprintf('[m6_final_verify] wrote %s/m6_final_verify.mat\n', OUT);
