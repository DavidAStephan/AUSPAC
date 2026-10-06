% a2_rhos_cf.m -- register 1.-58 item A2, question (2)/(3): current-vintage re-run of the
% 2026-07-30 A3141 counterfactual. Scratch mod au_pac_A2RS_SCRATCH.mod differs from live
% au_pac.mod by ONE hunk: the PVMODE_iuip==1 s_gap branch gains rho_s*s_gap(-1) and its NFA
% leg gains the matching (1-rho_s) normalisation -- i.e. the forward branch becomes
% form-identical to the backward branch. No parameter changes.
%
% Measures, for REGIME=2 and REGIME=1: eig spectrum (vs EIG_PIN 1.089241403 / 2.221546778),
% BK counts, and the 100bp monetary IRF (fan, FX, exports, rates, nominal side).
% Controls are the committed auspac_shock_matrix.txt + EIG_PIN values (bit-identical vintage).
% au_pac.mod NOT touched; scratch compiles into its own build dirs.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
outdir = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_residuals_2026-08-18';
fid = fopen(fullfile(outdir,'a2_rhos_cf.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

H = 60;
pp('A2 rho_s-restored counterfactual (symmetric s_gap spec), current vintage');
pp('scratch: au_pac_A2RS_SCRATCH.mod = live + rho_s*s_gap(-1) + (1-rho_s) NFA normalisation on the forward branch');
pp('controls: committed auspac_shock_matrix.txt (same model sha) + EIG_PIN.R2=1.089241403 EIG_PIN.R1=2.221546778');
pp('');

for reg = [2 1]
    eval(sprintf('dynare au_pac_A2RS_SCRATCH.mod -DREGIME=%d nograph nolog noclearall fast', reg));
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('a2_rhos_cf(R%d)', reg));
    ev = oo_.dr.eigval; ev = ev(isfinite(ev)); aev = sort(abs(ev),'descend');
    n_exp = sum(aev > 1+1e-9); nfwd = M_.nsfwrd;
    pp('================ REGIME=%d ================', reg);
    pp('explosive roots %d  nsfwrd %d  [BK needs equal]   max|eig| = %.9f', n_exp, nfwd, max(aev));
    pp('top |eig|: %s', sprintf('%.6f ', aev(1:min(8,end))));
    if reg == 2
        pp('vs EIG_PIN.R2 1.089241403  drift %+0.3e rel', (max(aev)-1.089241403)/1.089241403);
    else
        pp('vs EIG_PIN.R1 2.221546778  drift %+0.3e rel', (max(aev)-2.221546778)/2.221546778);
    end
    s = 'eps_i'; sig = sqrt(M_.Sigma_e(strcmp(M_.exo_names,s),strcmp(M_.exo_names,s)));
    sc = 0.25/sig;
    LV = {'yhat_au','ln_Q','ln_C','ln_IB','ln_IH','ln_N','s_gap','ln_G'};
    RT = {'pi_au','pi_w','piQ','i_au','i_10y'};
    pp('   %-10s %9s %9s %6s %9s %9s %9s', 'variable','Q1','peak','@Q','Q4','Q8','Q20');
    for v = [LV {'ln_X'} RT]
        vn = v{1}; y = [];
        if strcmp(vn,'ln_X')
            if isfield(oo_.irfs,['dln_x_' s]), y = cumsum(oo_.irfs.(['dln_x_' s])(:))*sc; end
        elseif isfield(oo_.irfs,[vn '_' s])
            y = oo_.irfs.([vn '_' s])(:)*sc;
        end
        if isempty(y), continue; end
        if numel(y) > H, y = y(1:H); end
        f = 100; if any(strcmp(vn,RT)), f = 4; end
        y = y*f; [~,q] = max(abs(y));
        pp('   %-10s %+9.4f %+9.4f %6d %+9.4f %+9.4f %+9.4f', vn, y(1), y(q), q, y(min(4,end)), y(min(8,end)), y(min(20,end)));
    end
    yc = oo_.irfs.(['pi_c_' s])(:)*sc; yc = yc(1:min(H,end));
    ye = yc(4:end)+yc(3:end-1)+yc(2:end-2)+yc(1:end-3); [~,qq] = max(abs(ye));
    pp('   %-10s %+9.4f %+9.4f %6d', 'pi_c[y/y]', ye(1), ye(qq), qq+3);
    pp('');
end
pp('done. au_pac.mod untouched; scratch build dirs are disposable.');
fclose(fid);
fprintf('\nwrote a2_rhos_cf.txt\n');
