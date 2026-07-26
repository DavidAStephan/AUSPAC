% c1_comfx_activation_check.m -- C1 Phase B activation experiment (register 4.3, session_2026-07-26).
% Runs the ACTUAL Dynare-compiled model with -DCOMFX=1 (not the superposition approximation used in
% c1_comfx_timing_diag.m) in all three regimes, to (a) verify K1 (max|eig| unchanged to the committed
% band in each regime) and (b) report the REGIME=0 eps_pcom->s_gap Q1/Q4/Q8/Q13 elasticity at the
% wired calibration (beta_s_news=0.0395, rho_rp_com=0.35) against the current-model +0.0188/RF +0.0624.
%
% NOTE (K5 disclosure): Phase A (data/pac_blocks/estimate_comfx_news.m) found K5 FIRES (implied
% rho_rp_com=0.90 from the LP profile, not 0.35) -- see the @#ifndef COMFX header comment in au_pac.mod.
% This script demonstrates the MECHANISM does what it claims at the spec's ORIGINAL pre-Phase-A working
% calibration; it is not a re-endorsement of that calibration as production-ready.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

results = struct();

configs = {
    struct('name','VAR (REGIME=0)',      'flags','-DREGIME=0 -DCOMFX=1', 'eig_band', 1.000001)
    struct('name','HYBRID (REGIME=2)',   'flags','-DREGIME=2 -DCOMFX=1', 'eig_band', 1.088043)
    struct('name','full-MCE (REGIME=1)', 'flags','-DREGIME=1 -DCOMFX=1', 'eig_band', 2.221267)
};

for ci = 1:numel(configs)
    cfg = configs{ci};
    clear oo_ M_;
    fprintf('\n===== %s : dynare au_pac.mod %s =====\n', cfg.name, cfg.flags);
    eval(['dynare au_pac.mod ' cfg.flags ' nograph nolog']);
    if cfg.name(1)=='V'
        % backward transition matrix, same method as check_bk_var.m
        n = M_.endo_nbr; ne = M_.exo_nbr;
        ys = oo_.dr.ys;
        yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
        g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
                M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
        Jm1  = g1(:, 1:n); J0 = g1(:, n+1:2*n);
        T = -J0\Jm1;
        ev = eig(full(T));
        maxeig = max(abs(ev));
    else
        ev = oo_.dr.eigval; ev = ev(isfinite(ev));
        maxeig = max(abs(ev));
    end
    fprintf('max|eig| = %.6f   [committed band <= %.6f]   %s\n', maxeig, cfg.eig_band, ...
        tern(maxeig <= cfg.eig_band + 1e-9, 'OK (within band)', '*** EXCEEDS BAND ***'));
    results.(matlab.lang.makeValidName(cfg.name)).maxeig = maxeig;

    if cfg.name(1)=='V'
        % REGIME=0: eps_pcom -> s_gap / pcom_gap elasticity, actual Dynare stoch_simul IRF (irf=200 set at bottom of .mod)
        s = oo_.irfs.s_gap_eps_pcom; p = oo_.irfs.pcom_gap_eps_pcom;
        pia = oo_.irfs.pi_au_eps_pcom;
        stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_pcom'), strcmp(M_.exo_names,'eps_pcom')));
        sc10 = 10/stdv;   % scale the 1-std IRF to a 10pp eps_pcom shock (matches the C1 report's convention)
        fprintf('\nREGIME=0, -DCOMFX=1, beta_s_news=0.0395, rho_rp_com=0.35, 10pp eps_pcom shock:\n');
        fprintf('%4s %12s %12s %12s %10s %12s\n','q','pcom_gap','s_gap(pp)','elast','vs BASE','pi_au(%/q)');
        base_elast = containers.Map({1,4,8,13}, {0.0188, 0.1378, 0.4153, 0.8551});
        for t = [1 2 4 8 13]
            sg = -100*s(t)*sc10/10; pc = p(t)*sc10/10; el = -100*s(t)*sc10 / (10*pc);
            if isKey(base_elast,t), bl = base_elast(t); else, bl = NaN; end
            fprintf('%4d %12.5f %12.5f %12.5f %10.4f %12.5f\n', t, pc, -100*s(t)*sc10, el, bl, pia(t)*sc10);
        end
        [pk,ipk] = max(-100*s*sc10); fprintf('s_gap peak(active) %.4f pp @Q%d\n', pk, ipk);
    end
end

function s = tern(c,a,b)
    if c, s=a; else, s=b; end
end
