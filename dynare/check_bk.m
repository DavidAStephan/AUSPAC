% check_bk.m -- Blanchard-Kahn + IRF-sanity gate for the REGIME=1/2 HYBRID/MCE au_pac.mod
% (the ECB-BASE rebuild branch ecbbase-p0).
%
% HISTORY: this gate formerly asserted edim==5 for the legacy all-`ll`/full-MCE hybrid (still
% the gate on `main`). On ecbbase-p0 the default flipped to REGIME=0 (VAR, gated by
% check_bk_var.m), and full MCE on the trending-dl core is BK-determinate but IRF-CATASTROPHIC
% (yhat_au -4.1%, s_gap -99%). The shipped HYBRID is the ECB-MC selective-MCE config "O2":
% VAR-belief on the rate/UIP present-value objects, model-consistent on income/unemployment
% (-DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0). This gate therefore checks the GENERAL BK
% condition (#explosive == #forward-looking, so it works for ANY PVMODE config) PLUS an
% IRF-MAGNITUDE bound -- the bound is load-bearing: it is what distinguishes the usable O2
% hybrid from the determinate-but-catastrophic full-MCE diagnostic.
%
% Run (default = O2):  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"
% Other config:        DYN_FLAGS="-DREGIME=1" matlab ... -batch "check_bk"   (full MCE -> expected FAIL on IRF)
% REGIME=0 has its own gate: check_bk_var.m.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS');
if isempty(flags)
    flags = '-DREGIME=1 -DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0';   % shipped O2 stable-HYBRID-dl
end
clear oo_ M_;          % never grade a stale workspace's results (interactive-session hazard)
ok = true;
try
    eval(['dynare au_pac.mod ' flags ' nograph']);
catch ME
    ok = false; fprintf('[check_bk] dynare threw: %s\n', ME.message);
end

solved = ok && exist('oo_','var') && isfield(oo_,'dr') && isfield(oo_.dr,'ghx') ...
         && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));

% --- steady-state residual check (load-bearing here: the demote configs set
% options_.steadystate.nocheck=1, so Dynare's own SS verification is OFF for the
% shipped O2 hybrid — this is its replacement; audit H3 2026-06-10). oo_.dr.ys is
% the SS actually used. tol 1e-6 (the H1 regen made the pv literals SS-exact). ---
maxres = NaN;
if solved
    res_stat = au_pac.static_resid(oo_.dr.ys, zeros(M_.exo_nbr,1), M_.params);
    maxres = max(abs(res_stat));
end
ss_ok = solved && (maxres < 1e-6);
n_exp = NaN; maxeig = NaN; nfwd = NaN;
if solved && isfield(oo_.dr,'eigval')
    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    % tolerance = Dynare's qz_criterium (1e-6), NOT 1e-9: unit-root accumulators inside
    % coupled loops evaluate with O(1e-8) QZ fuzz (e.g. p_Qg_level @1.000000015, T0.6) and
    % are NOT explosive roots; Dynare's own BK count uses the same criterion. (2026-06-11)
    n_exp = sum(abs(ev) > 1 + 1e-6);
    maxeig = max(abs(ev));
end
if isfield(M_,'nsfwrd'), nfwd = M_.nsfwrd; end

% --- 100bp eps_i IRF (matches check_bk_var) ---
yhat_peak = NaN; sgap_peak = NaN; yhat_end = NaN; nfa_peak = NaN; nfa_end = NaN;
yp_early = NaN; nfa_tail_drift = NaN;
Wrev = 40; frev = 0.10;
if solved && isfield(oo_,'irfs') && isfield(oo_.irfs,'yhat_au_eps_i')
    stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
    sc = 0.25/stdv;   % 1-std IRF -> 100bp
    yv = oo_.irfs.yhat_au_eps_i*sc*100; [~,yq]=max(abs(yv)); yhat_peak=yv(yq); yhat_end=yv(end);
    yp_early = max(abs(yv(1:min(Wrev,numel(yv)))));
    sv = oo_.irfs.s_gap_eps_i*sc*100;   [~,sq]=max(abs(sv)); sgap_peak=sv(sq);
    if isfield(oo_.irfs,'nfa_gdp_eps_i')
        nv = oo_.irfs.nfa_gdp_eps_i*sc*100; [~,nq]=max(abs(nv)); nfa_peak=nv(nq); nfa_end=nv(end);
        nfa_tail_drift = abs(nv(end) - nv(max(1,end-8)));   % nfa is I(1): test CONVERGENCE, not reversion
    end
end

% --- gate predicates ---
bk_ok   = solved && (n_exp == nfwd);                          % general BK: #explosive == #jumpers
% Part A (MCE-PAC, REGIME=2): the model-consistent consumption PAC legitimately introduces a forward jumper with
% root ~1/(beta_pac*(1-b0_c))~1.33 -- ABOVE the legacy 1.08708 near-unit-root-saddle band. bk_ok (#explosive==#jumpers)
% is the real determinacy test (it passes); widen the eig band for REGIME=2 so the legitimate MCE-PAC root is not flagged.
eig_band = 1.08708*(1+1e-3);
if ~isempty(strfind(flags,'REGIME=2')), eig_band = 3.0; end   % Part A all-5-PAC-blocks: fastest ECM (housing b0_ih=0.60) gives a legitimate jumper root ~1/(beta_pac*(1-b0))~2.55; n_exp==nfwd remains the real determinacy test.
eig_ok  = solved && (maxeig <= eig_band);                     % bounded forward saddle (widened for the MCE-PAC jumper)
irf_ok  = solved && (abs(yhat_peak) < 2.0) && (abs(sgap_peak) < 5.0);   % SANE magnitude
% reversion: the old test compared |end| to the abs-max of the SAME vector (holds
% identically — a diverging IRF passed). Real tests: yhat must come back inside
% frev x its EARLY-window peak; nfa_gdp is I(1) so it must CONVERGE (flat tail,
% |last - last-8| small), not revert to zero (it legitimately shifts level).
rev_ok  = solved && (yp_early > 1e-9) && (abs(yhat_end) < frev * yp_early) ...
          && (isnan(nfa_tail_drift) || nfa_tail_drift < 0.05);
gate_ok = ok && bk_ok && eig_ok && irf_ok && rev_ok && ss_ok;
gs = 'FAIL'; if gate_ok, gs='PASS'; end

L = {};
L{end+1} = sprintf('========== au_pac REGIME=1/2 HYBRID gate ==========');
L{end+1} = sprintf('config flags: %s', flags);
L{end+1} = sprintf('decision rule solved (finite ghx): %d', solved);
L{end+1} = sprintf('explosive eig (|.|>1): %d   forward-looking nsfwrd: %d   [BK needs equal]', n_exp, nfwd);
L{end+1} = sprintf('max|eig| = %.6f   [band <= %.6f]', maxeig, eig_band);
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; replaces the nocheck-disabled Dynare SS check]', maxres);
L{end+1} = sprintf('100bp eps_i IRF: yhat_au peak %+.4f%% (end %+.4f%%) ; s_gap peak %+.4f%% ; nfa_gdp peak %+.4f%% (end %+.4f%%, tail drift %.4f)', yhat_peak, yhat_end, sgap_peak, nfa_peak, nfa_end, nfa_tail_drift);
L{end+1} = sprintf('  [SANE: |yhat|<2%%, |s_gap|<5%% ; revert: |yhat end| < %.2f x Q1-%d peak ; nfa_gdp tail drift(8q) < 0.05]', frev, Wrev);
L{end+1} = sprintf('HYBRID GATE: ran=%d solved=%d ss=%d bk(nexp==nfwd)=%d eig=%d irf=%d revert=%d  => %s', ok, solved, ss_ok, bk_ok, eig_ok, irf_ok, rev_ok, gs);
L{end+1} = sprintf('===================================================');
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('check_bk_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, 'check_bk HYBRID GATE FAILED: ran=%d solved=%d ss=%d bk=%d eig=%d irf=%d revert=%d (n_exp=%d nsfwrd=%d max|eig|=%.6f maxres=%.2e yhat=%+.4f%% s_gap=%+.4f%%)', ...
       ok, solved, ss_ok, bk_ok, eig_ok, irf_ok, rev_ok, n_exp, nfwd, maxeig, maxres, yhat_peak, sgap_peak);
fprintf('check_bk HYBRID GATE PASSED.\n');
