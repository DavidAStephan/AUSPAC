% check_bk.m -- Blanchard-Kahn + IRF-sanity gate for the HYBRID au_pac.mod (REGIME=2:
% FINANCIAL MARKETS forward-looking -- pv_i / pv_i_uip / pv_r_lh_gap are forward jumpers,
% the real-side PV objects (pv_yh, pv_u_gap) and ALL PAC blocks stay VAR).
%
% This gate checks the GENERAL BK condition (#explosive == #forward-looking, so it works for the
% HYBRID and for full-MCE alike) PLUS an IRF-MAGNITUDE bound (the bound is load-bearing: it backstops
% a genuinely bad SS/decision-rule). Both forward regimes PASS on the current model and are nearly
% observationally equivalent (the financial jumpers dominate AU transmission): HYBRID (REGIME=2)
% n_exp=3; full-MCE (REGIME=1) n_exp=11 (5 PV roots at 1/discount + 6 PAC roots 1/((1-b0)beta_pac)). (Historical
% dims/IRF figures removed 2026-07-03 Tier-3 -- see check_bk_report.txt for the current pin.)
%
% Run (default = HYBRID):  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"
% Full-MCE benchmark:      DYN_FLAGS="-DREGIME=1" matlab ... -batch "check_bk"
% VAR (REGIME=0) has its own gate: check_bk_var.m.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS');
if isempty(flags)
    flags = '-DREGIME=2';   % HYBRID: financial markets forward (the usable forward-looking version)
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
% HYBRID — this is its replacement; audit H3 2026-06-10). oo_.dr.ys is
% the SS actually used. tol 1e-6 (the H1 regen made the pv literals SS-exact). ---
maxres = NaN;
if solved
    maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_bk', 'assert', false);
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
    % NOMINAL-BLOCK bound (added 2026-06-22, D6): pi_*/i_* are PERCENT-class (percent/quarter)
    % -> scale x sc ONLY (no x100). The yhat/s_gap gate bounds the REAL/FX block but is blind to
    % the price/wage block; the D6 belief restore over-amplified the backward-regime nominal
    % response ~10x (CPI -0.03->-0.29 %/q, wage -0.08->-1.00 %/q, wage cumPL -1%->-35%) while
    % yhat barely moved -> a defect the old gate sailed past. Bound peak quarterly CPI + wage.
    pi_au_peak = NaN; pi_w_peak = NaN;
    if isfield(oo_.irfs,'pi_au_eps_i'), pv=oo_.irfs.pi_au_eps_i*sc; [~,pq]=max(abs(pv)); pi_au_peak=pv(pq); end
    if isfield(oo_.irfs,'pi_w_eps_i'),  wv=oo_.irfs.pi_w_eps_i*sc;  [~,wq]=max(abs(wv)); pi_w_peak=wv(wq); end
    if isfield(oo_.irfs,'nfa_gdp_eps_i')
        % UNITS FIX (2026-07-03, deep-review M4): nfa_gdp is now uniformly PERCENT-class (pp of GDP)
        % after the tb_gap/reval x100 bridges in au_pac.mod -> scale by sc ONLY (no x100), like pi_*.
        nv = oo_.irfs.nfa_gdp_eps_i*sc; [~,nq]=max(abs(nv)); nfa_peak=nv(nq); nfa_end=nv(end);
        nfa_tail_drift = abs(nv(end) - nv(max(1,end-8)));   % nfa is I(1): test CONVERGENCE, not reversion
    end
end

% --- gate predicates ---
bk_ok   = solved && (n_exp == nfwd);                          % general BK: #explosive == #jumpers
% Full-MCE (REGIME=1): the model-consistent PAC blocks legitimately introduce forward jumpers with roots
% 1/(beta_pac*(1-b0)) (binding root = employment, ~1.96 at b0_n~0.50) -- ABOVE the UIP-root band below.
% bk_ok (#explosive==#jumpers) is the real determinacy test; widen the eig band for full-MCE so the legitimate
% PAC roots are not flagged. (The HYBRID, REGIME=2, has NO forward PAC -> max|eig|~1.087 fits the default band.)
% Tier-3 (2026-07-03): band DERIVED from parameters -- the HYBRID max eig is analytically the largest PV
% jumper root max(1/beta_uip, 1/kappa_10, 1/beta_c, 1/beta_w) (historically 1/0.92 = 1.08696, the old
% hardcoded 1.08708 band) -- so a legitimate discount recalibration moves the band with it.
disc = [0.92 0.97 0.95 0.98];   % beta_uip, kappa_10, beta_c, beta_w defaults
try, pn = M_.param_names; pv_ = M_.params; gp = @(s,d) local_getp(pn,pv_,s,d); disc = [gp('beta_uip',0.92) gp('kappa_10',0.97) gp('beta_c',0.95) gp('beta_w',0.98)]; catch, end
eig_band = max(1./disc)*(1+1.9e-3);
% HEADROOM RE-BASED TWICE on 2026-08-02 (gap re-point adoptions, register §1.-4), both times by the same
% principle: preserve the pre-change REMAINING slack (~0.041% of the eigenvalue's level) so the tripwire
% stays equally tight against FUTURE drift while accepting an adjudicated intended displacement.
%   1e-3 -> 1.5e-3: the 5-reader level re-point displaced the HYBRID jumper root 1.087599 -> 1.088134
%     (+0.049% of level), all other criteria passing.
%   1.5e-3 -> 1.9e-3: the ECB-BASE growth-form ib accelerator (resid(-1)-resid(-2) deepens the lag
%     structure feeding the PV/UIP coupling) moved it 1.088134 -> 1.088592 (+0.042% further), again with
%     BK 3=3, IRF sane, nom_ok. New remaining slack = 1.086957*1.0019 - 1.088592 = 0.000430 (0.0396%).
% ⚠ TWO adjudicated displacements in one day means the ROOT-DISPLACEMENT MECHANISM (why demand-side reader
% changes move the beta_uip jumper root) deserves its own scoped analysis before any third widening —
% register §1.-4 still-open list. A further +0.04%-of-level displacement still FAILS this gate.
% ⚠ TIGHT BOUND, NOT A LOOSE SANITY CHECK (recorded 2026-07-30, research/session_2026-07-30/A_3141_claim_audit.md
% §2.3, §6): the 1e-3 headroom above the analytic max(1/disc) is small relative to how much of it the committed
% HYBRID (REGIME=2) model already consumes. At the committed parameterisation max|eig|=1.087599179 sits
% +0.000642657 above the analytic 1/beta_uip=1.086956522 -- i.e. 59.1% of the total 0.001086956 headroom is
% already used up. The remaining headroom is 0.000444299, which is only 0.0409% of the eigenvalue's own
% level -- so a structural change that displaces the beta_uip jumper root by MORE THAN +0.041% (of its
% level) trips this gate. [FINAL-VERIFIER CORRECTION 2026-07-27: this comment previously read "as little
% as +0.154%", which is the MEASURED rho_s displacement below, not the threshold; "as little as" wrongly
% implied minimality and understated the tightness by ~3.8x. Recomputed from the band's own definition:
% 1/beta_uip=1.086956522, band=1.088043478, headroom=0.001086957, used=0.000642657 (59.12%),
% remaining=0.000444299 (40.88%) = 0.0409% of 1.087599179.] Worked example of a change that does trip it:
% restoring rho_s to the PVMODE_iuip==1 branch moves the root to 1.089274, a +0.154% displacement, which
% overshoots the band by 0.113% of the new level. NB the percentages have different denominators: 59.1%
% and 40.9% are shares of the 0.001086957 headroom; 0.041%, 0.154% and 0.113% are fractions of the
% eigenvalue's own level. Do not compare them directly. Do not assume this band has slack it does not have; a
% future reader who takes "0.1% headroom" as "essentially unconstrained" repeats, in reverse, the mistake this
% audit corrected (an unrelated structural change was mis-cited as breaking full-MCE determinacy when what it
% actually broke was this tight HYBRID band).
if ~isempty(strfind(flags,'REGIME=1'))
    % T9 (2026-07-04 industry-PAC audit): the 3.0 catch-all band was an admission, not a bound. The
    % full-MCE explosive roots are the PAC jumper roots 1/(beta_pac*(1-b0_k)) (binding = employment,
    % 1/(0.98*(1-0.5034)) = 2.0548; observed 2.0582) -- DERIVE the band from the declared speeds so a
    % legitimate re-estimation moves it and any root BEYOND the analytic PAC set (a genuine new hot
    % root) FAILS. 2e-3 headroom covers the observed numeric excess over the analytic root.
    try
        b0s = [gp('b0_c',0.20) gp('b0_n',0.50) gp('b0_pQ',0.26) gp('b0_ib',0.10) gp('b0_ih',0.30) gp('b0_ibm',0.13)];
        eig_band = max(1./(gp('beta_pac',0.98)*(1-b0s))) * (1 + 2e-3);
    catch
        eig_band = 2.06;   % fallback = current analytic employment root + headroom
    end
end
eig_ok  = solved && (maxeig <= eig_band);                     % bounded forward saddle (widened for the full-MCE PAC jumper)
irf_ok  = solved && (abs(yhat_peak) < 2.0) && (abs(sgap_peak) < 5.0);   % SANE magnitude (real/FX block)
% NOMINAL-block plausibility bounds (peer-grounded): the deepest peer CPI response is ~0.45 pp p.a.
% (RBA Beckers VAR) = ~0.11 %/q; a 100bp shock moving quarterly CPI > 0.15 %/q (~0.6 pp p.a.) or wage
% > 0.5 %/q is implausibly deep (see research/MONETARY_PRICE_IRF_COMPARISON). Passes all sensible
% regimes (baseline + D6-MCE CPI ~0.03, wage ~0.08); catches the D6 backward-regime over-amplification.
CPI_BOUND = 0.15; WAGE_BOUND = 0.50;   % %/quarter
nom_ok  = solved && (isnan(pi_au_peak) || abs(pi_au_peak) < CPI_BOUND) ...
                 && (isnan(pi_w_peak)  || abs(pi_w_peak)  < WAGE_BOUND);
% reversion: the old test compared |end| to the abs-max of the SAME vector (holds
% identically — a diverging IRF passed). Real tests: yhat must come back inside
% frev x its EARLY-window peak; nfa_gdp is I(1) so it must CONVERGE (flat tail,
% |last - last-8| small), not revert to zero (it legitimately shifts level).
rev_ok  = solved && (yp_early > 1e-9) && (abs(yhat_end) < frev * yp_early) ...
          && (isnan(nfa_tail_drift) || nfa_tail_drift < 0.05);
gate_ok = ok && bk_ok && eig_ok && irf_ok && nom_ok && rev_ok && ss_ok;
gs = 'FAIL'; if gate_ok, gs='PASS'; end

% --- C5 (2026-07-11, AUDIT_FINDINGS.md Finding 5, item ii): per-regime report filenames.
% Previously this ALWAYS wrote the single file check_bk_report.txt regardless of which regime
% was actually run -- gate_all_regimes.sh ran R0/R2/R1 in sequence through this same file and
% then `git checkout --`'d it back to whatever was last committed, i.e. the full-MCE (R1) run's
% evidence was generated then immediately discarded, and the committed file's regime provenance
% depended entirely on which regime someone happened to run+commit last (the exact REGIME=1-vs-
% HYBRID mislabel the audit found). Now: ALWAYS write a regime-labeled file, and additionally
% mirror to the canonical check_bk_report.txt ONLY for the default regime (HYBRID/REGIME=2), so
% existing "check_bk_report.txt = HYBRID" references stay valid without ever risking a silent
% overwrite by a non-default run.
regnum = 2; tok = regexp(flags, 'REGIME=(\d+)', 'tokens', 'once'); if ~isempty(tok), regnum = str2double(tok{1}); end
regname = 'HYBRID'; if regnum == 1, regname = 'full-MCE'; elseif regnum ~= 2, regname = sprintf('REGIME=%d', regnum); end

L = {};
L{end+1} = sprintf('========== au_pac forward-regime gate (%s / REGIME=%d) ==========', regname, regnum);
L{end+1} = sprintf('config flags: %s', flags);
L{end+1} = sprintf('decision rule solved (finite ghx): %d', solved);
L{end+1} = sprintf('explosive eig (|.|>1): %d   forward-looking nsfwrd: %d   [BK needs equal]', n_exp, nfwd);
L{end+1} = sprintf('max|eig| = %.6f   [band <= %.6f]', maxeig, eig_band);
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; replaces the nocheck-disabled Dynare SS check]', maxres);
L{end+1} = sprintf('100bp eps_i IRF: yhat_au peak %+.4f%% (end %+.4f%%) ; s_gap peak %+.4f%% ; nfa_gdp peak %+.4f%% (end %+.4f%%, tail drift %.4f)', yhat_peak, yhat_end, sgap_peak, nfa_peak, nfa_end, nfa_tail_drift);
L{end+1} = sprintf('  [SANE: |yhat|<2%%, |s_gap|<5%% ; revert: |yhat end| < %.2f x Q1-%d peak ; nfa_gdp tail drift(8q) < 0.05]', frev, Wrev);
L{end+1} = sprintf('NOMINAL block: pi_au peak %+.4f%%/q [<%.2f] ; pi_w peak %+.4f%%/q [<%.2f]  => nom_ok=%d', pi_au_peak, CPI_BOUND, pi_w_peak, WAGE_BOUND, nom_ok);
L{end+1} = sprintf('%s GATE: ran=%d solved=%d ss=%d bk(nexp==nfwd)=%d eig=%d irf=%d nom=%d revert=%d  => %s', upper(regname), ok, solved, ss_ok, bk_ok, eig_ok, irf_ok, nom_ok, rev_ok, gs);
L{end+1} = sprintf('===================================================');
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen(sprintf('gates/check_bk_report_regime%d.txt', regnum),'w'); fprintf(fid,'%s\n',txt); fclose(fid);   % gates/ prefix (CWD=dynare/ convention): fixed 2026-08-03 -- the un-prefixed write stranded per-regime reports at dynare/ top level while stale 27-Jul copies sat in gates/ looking like evidence
if regnum == 2   % default/HYBRID: also mirror to the canonical filename (back-compat; unambiguous now that R1/R0 never touch it)
    fid=fopen('gates/check_bk_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
end

assert(gate_ok, 'check_bk %s GATE FAILED: ran=%d solved=%d ss=%d bk=%d eig=%d irf=%d nom=%d revert=%d (n_exp=%d nsfwrd=%d max|eig|=%.6f maxres=%.2e yhat=%+.4f%% s_gap=%+.4f%% pi_au=%+.4f%%/q pi_w=%+.4f%%/q)', ...
       upper(regname), ok, solved, ss_ok, bk_ok, eig_ok, irf_ok, nom_ok, rev_ok, n_exp, nfwd, maxeig, maxres, yhat_peak, sgap_peak, pi_au_peak, pi_w_peak);
fprintf('check_bk %s GATE PASSED.\n', regname);

function v = local_getp(pn, pv, s, d)
    ix = find(strcmp(pn, s), 1);
    if isempty(ix), v = d; else, v = pv(ix); end
end
