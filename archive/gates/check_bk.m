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
% Run (default = HYBRID):  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "check_bk"
% Full-MCE benchmark:      DYN_FLAGS="-DREGIME=1" matlab ... -batch "check_bk"
% VAR (REGIME=0) has its own gate: check_bk_var.m.
% Rationale, pin history and superseded notes for this script: research/AU_PAC_MODEL_RATIONALE.md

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

maxres = NaN;
if solved
    maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_bk', 'assert', false);
end
ss_ok = solved && (maxres < 1e-6);
n_exp = NaN; maxeig = NaN; nfwd = NaN;
if solved && isfield(oo_.dr,'eigval')
    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    n_exp = sum(abs(ev) > 1 + 1e-6);
    maxeig = max(abs(ev));
end
if isfield(M_,'nsfwrd'), nfwd = M_.nsfwrd; end

% --- 100bp eps_i IRF (matches check_bk_var) ---
yhat_peak = NaN; sgap_peak = NaN; yhat_end = NaN; nfa_peak = NaN; nfa_end = NaN;
yp_early = NaN; nfa_tail_drift = NaN; sgap_path = [];
Wrev = 40; frev = 0.10;
if solved && isfield(oo_,'irfs') && isfield(oo_.irfs,'yhat_au_eps_i')
    stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
    sc = 0.25/stdv;   % 1-std IRF -> 100bp
    yv = oo_.irfs.yhat_au_eps_i*sc*100; [~,yq]=max(abs(yv)); yhat_peak=yv(yq); yhat_end=yv(end);
    yp_early = max(abs(yv(1:min(Wrev,numel(yv)))));
    sv = oo_.irfs.s_gap_eps_i*sc*100;   [~,sq]=max(abs(sv)); sgap_peak=sv(sq);
    sgap_path = sv;   % kept whole: the FX legs below need both phases, not just the peak
    pi_au_peak = NaN; pi_w_peak = NaN;
    if isfield(oo_.irfs,'pi_au_eps_i'), pv=oo_.irfs.pi_au_eps_i*sc; [~,pq]=max(abs(pv)); pi_au_peak=pv(pq); end
    if isfield(oo_.irfs,'pi_w_eps_i'),  wv=oo_.irfs.pi_w_eps_i*sc;  [~,wq]=max(abs(wv)); pi_w_peak=wv(wq); end
    if isfield(oo_.irfs,'nfa_gdp_eps_i')
        nv = oo_.irfs.nfa_gdp_eps_i*sc; [~,nq]=max(abs(nv)); nfa_peak=nv(nq); nfa_end=nv(end);
        nfa_tail_drift = abs(nv(end) - nv(max(1,end-8)));   % nfa is I(1): test CONVERGENCE, not reversion
    end
end

% --- gate predicates ---
bk_ok   = solved && (n_exp == nfwd);                          % general BK: #explosive == #jumpers
% Jumper-root drift tripwire. HOW TO RE-PIN (the whole procedure; the assert below points here):
%   1. Run the gate; it FAILS and prints the measured max|eig| and the pinned value.
%   2. Satisfy yourself the displacement is INTENDED and that bk_ok still passes -- determinacy is
%      what actually matters; drift_ok is a notification, not a veto.
%   3. Paste the measured value into EIG_PIN WITH a one-line note saying what moved it.
%   Never widen EIG_DRIFT_TOL to make a change fit -- that is the failure mode this replaced.
% Why the tolerance is far tighter than any real change, and the dated PIN HISTORY of every
% past re-pin: research/AU_PAC_MODEL_RATIONALE.md (keyed 'check_bk.m').
EIG_PIN = struct('R2', 1.093447126, 'R1', 2.221546778);   % R2 re-pinned 2026-08-19 (register 1.-61, kappa_pac_n promotion): the employment expectation moved to the analytical kappa form, which shifts the HYBRID jumper root DOWN 1.096045377 -> 1.093447126 (-2.37e-03 rel; determinacy intact 3=3, margin consumption falls). R1 within tol (-4.71e-06) for the third consecutive change. Prior: R2 re-pinned 2026-08-18 (register 1.-60, SYMMETRIC FX SPEC): rho_s*s_gap(-1) restored to the PVMODE_iuip==1 branch (principal-directed; the asymmetry was the sole carrier of the ECB-shaped fan, register 1.-59) + (1-rho_s) NFA normalisation + ESAT conditional re-fit legs (alpha_i_belief 0.0294, beta_u_belief 0.0480) + regen. Moves the beta_uip jumper root +6.25e-03 rel (1.089241403 -> 1.096045377) via the s_gap<->pv_i_uip loop -- the exact A3141-measured mechanism (research/sessions_archive/session_2026-07-30/). Determinacy intact (3=3), 41.6% of the 1.2311 boundary margin consumed, all other legs PASS. R1 within tol (-4.71e-06), not re-pinned. Earlier: R1 re-pinned 2026-08-18 (ECB-alignment pass): a1_i 0.85->0.93 + LR-preserving rule-leg rescale + full h_pac/pv regen (research/model_build/dd_twin_port/ecb_alignment_2026-08-18/) moved the R1 root +2.99e-05 rel, determinacy intact (11=11), all other legs PASS -- same class as the 1.-49/1.-50/1.-51 regen precedents. R2 root within tol of its 2026-08-18 pin (b2_c closure vintage), not re-pinned this pass. Earlier: R2 re-pinned 2026-08-18: b2_c closed negative (family-conformance re-spec) moved the R2 root +6.65e-05 rel, determinacy intact (38.6% of the 1.2311 margin consumed, in line with the 1.-49/1.-51 precedents). Prior re-pin 2026-08-14 (third): rho_yh_aux 0.93 -> 0.7837 + h_pac_c/pv_yh regen (register 1.-51) moved the R2 root -4.26e-04 rel, determinacy intact; R1 unmoved (drift 3e-10). Prior same-day: R1 +7.59e-05 (1.-50 a_ih_uc + h_pac_ih regen); R2 +2.50e-04 (1.-49 b2_c); forward-PV cycle anchors -1.42e-04 (research/model_build/ll_production/shock_longrun_2026-08-14/)
EIG_DRIFT_TOL = 1e-5;                     % RELATIVE
regnum_eig = 2; tok_eig = regexp(flags, 'REGIME=(\d+)', 'tokens', 'once');
if ~isempty(tok_eig), regnum_eig = str2double(tok_eig{1}); end
if regnum_eig == 1, eig_pin = EIG_PIN.R1; else, eig_pin = EIG_PIN.R2; end
eig_drift = NaN;
if solved && ~isnan(maxeig), eig_drift = (maxeig - eig_pin)/eig_pin; end
drift_ok = solved && ~isnan(eig_drift) && (abs(eig_drift) <= EIG_DRIFT_TOL);
% --- permanent-shock long-run legs (2026-08-14): closes the P6 gap. No gate exercised a
% permanent shock in the forward regimes, and the forward-PV parking defect shipped unseen:
% REGIME=1 ended at GDP +1.55% on a +1% eps_pop_bar and the three regimes disagreed on the
% eps_tot_perm DESTINATION (research/model_build/ll_production/shock_longrun_2026-08-14/FINDINGS_forward_pv_anchors.md).
% Leg 1 (theory-pinned, parameter-free): +1% permanent population -> GDP/trend-labour ratio
% within POP_LR_TOL of 1 at Q1199 (long-run homogeneity; REGIME=0 delivers 1.0008).
% Leg 2 (pinned per regime): the eps_tot_perm GDP destination -- regimes may differ on the
% TRANSITION, not on where a permanent shock ENDS. Re-pin only with a written adjudication.
pop_lr = NaN; tot_lr = NaN;
POP_LR_TOL = 0.05;
TOT_LR_PIN = struct('R2', 0.7512, 'R1', 0.7645);   % measured 2026-08-14 at the forward-PV anchor fix; REGIME=0 same vintage: 0.7512
TOT_LR_TOL = 0.02;
if solved
    Tlr = 1200; drx = oo_.dr; ivx = drx.order_var;
    if isfield(drx,'nstatic'), ns_=drx.nstatic; np_=drx.npred; nb_=drx.nboth;
    else, ns_=M_.nstatic; np_=M_.npred; nb_=M_.nboth; end
    stx = ivx(ns_ + (1:(np_+nb_)));
    en_ = cellstr(M_.endo_names); ex_ = cellstr(M_.exo_names);
    gq_ = find(strcmp(en_,'ln_Q')); gl_ = find(strcmp(en_,'ln_Leff_cyc')); gp_ = find(strcmp(en_,'pcom_bar'));
    for pk_ = 1:2
        if pk_==1, sh_='eps_pop_bar'; else, sh_='eps_tot_perm'; end
        j_ = find(strcmp(ex_,sh_));
        Ylr = zeros(M_.endo_nbr,Tlr); u0_ = zeros(M_.exo_nbr,1); u0_(j_)=1;
        Ylr(ivx,1) = drx.ghu*u0_;
        for t_=2:Tlr, Ylr(ivx,t_) = drx.ghx*Ylr(stx,t_-1); end
        if pk_==1, pop_lr = Ylr(gq_,Tlr-1) / Ylr(gl_,Tlr-1);              % GDP per unit trend labour: 1 = homogeneity
        else,      tot_lr = 100*Ylr(gq_,Tlr-1) * (10/Ylr(gp_,Tlr-1)); end % GDP %-dev at pcom_bar = +10
    end
    clear Ylr
end
if regnum_eig == 1, tot_pin = TOT_LR_PIN.R1; else, tot_pin = TOT_LR_PIN.R2; end
pop_ok = solved && ~isnan(pop_lr) && (abs(pop_lr - 1) <= POP_LR_TOL);
tot_ok = solved && ~isnan(tot_lr) && (abs(tot_lr - tot_pin) <= TOT_LR_TOL);
irf_ok  = solved && (abs(yhat_peak) < 2.0) && (abs(sgap_peak) < 5.0);   % SANE magnitude (real/FX block)
FX_WIN       = 12;                                              % transmission horizon, quarters
FX_PHASE_PIN = struct('R2', 0.769819, 'R1', 0.371863);          % |hump|/|trough|; R2 re-pinned 2026-08-14 (forward-PV cycle anchors); R1 re-pinned 2026-08-14 AGAIN at register 1.-48 resolution C (belief-satellite premium): the MCE premium is now belief-scale, so the early appreciation is less offset and the Q15 hump is relatively larger -- 0.228 -> 0.372, still well below the 1.0 sign-reversal boundary (research/model_build/ll_production/shock_longrun_2026-08-14/)
FX_PHASE_TOL = 0.02;                                            % ABSOLUTE. Adjudicate and re-pin; never widen.
if regnum_eig == 1, fx_phase_pin = FX_PHASE_PIN.R1; else, fx_phase_pin = FX_PHASE_PIN.R2; end
fx_trough = NaN; fx_tq = NaN; fx_hump = NaN; fx_hq = NaN; fx_ratio = NaN;
fx_wmin = NaN; fx_wmean = NaN;
if solved && ~isempty(sgap_path)
    [fx_trough, fx_tq] = min(sgap_path);  [fx_hump, fx_hq] = max(sgap_path);
    fx_ratio = max(fx_hump, 0) / max(abs(fx_trough), eps);
    w = sgap_path(1:min(FX_WIN, numel(sgap_path)));
    fx_wmin = min(w); fx_wmean = mean(w);
end
fx_ok       = solved && (fx_wmin < 0) && (fx_wmean < 0) && (fx_tq <= FX_WIN);
fx_phase_ok = solved && (fx_ratio <= fx_phase_pin + FX_PHASE_TOL);
if solved && ~fx_phase_ok
    warning('check_bk:fxPhase', ['MONETARY FX PHASE BALANCE MOVED (REGIME=%d): |hump|/|trough| = %.6f ' ...
        '(hump %+.4f%% @Q%d vs trough %+.4f%% @Q%d) against pin %.6f (+%.2f). ADJUDICATE AND ' ...
        'RE-PIN -- do not widen the tolerance.'], regnum_eig, fx_ratio, fx_hump, fx_hq, fx_trough, ...
        fx_tq, fx_phase_pin, FX_PHASE_TOL);
end
CPI_BOUND = 0.15; WAGE_BOUND = 0.50;   % %/quarter
nom_ok  = solved && (isnan(pi_au_peak) || abs(pi_au_peak) < CPI_BOUND) ...
                 && (isnan(pi_w_peak)  || abs(pi_w_peak)  < WAGE_BOUND);
rev_ok  = solved && (yp_early > 1e-9) && (abs(yhat_end) < frev * yp_early) ...
          && (isnan(nfa_tail_drift) || nfa_tail_drift < 0.05);
gate_ok = ok && bk_ok && drift_ok && irf_ok && nom_ok && rev_ok && ss_ok && fx_ok && fx_phase_ok && pop_ok && tot_ok;
gs = 'FAIL'; if gate_ok, gs='PASS'; end

regnum = 2; tok = regexp(flags, 'REGIME=(\d+)', 'tokens', 'once'); if ~isempty(tok), regnum = str2double(tok{1}); end
regname = 'HYBRID'; if regnum == 1, regname = 'full-MCE'; elseif regnum ~= 2, regname = sprintf('REGIME=%d', regnum); end

L = {};
L{end+1} = sprintf('========== au_pac forward-regime gate (%s / REGIME=%d) ==========', regname, regnum);
L{end+1} = sprintf('config flags: %s', flags);
L{end+1} = sprintf('decision rule solved (finite ghx): %d', solved);
L{end+1} = sprintf('explosive eig (|.|>1): %d   forward-looking nsfwrd: %d   [BK needs equal]', n_exp, nfwd);
L{end+1} = sprintf('max|eig| = %.9f   [DRIFT TRIPWIRE: pin %.9f, tol %.0e rel, measured drift %+.2e => drift_ok=%d]', ...
                   maxeig, eig_pin, EIG_DRIFT_TOL, eig_drift, drift_ok);
L{end+1} = sprintf('  [determinacy is bk_ok (n_exp==nsfwrd) above, NOT this line. A drift_ok=0 means the');
L{end+1} = sprintf('   jumper root MOVED, not that the model is unstable -- adjudicate, then re-pin EIG_PIN.]');
if regnum_eig == 2
    DET_BOUNDARY = 1.231121;   % verified-determinate point, gates/determinacy_boundary_report.txt (2026-08-07 W1/chi_xddx vintage; boundary is beyond this)
    L{end+1} = sprintf('DETERMINACY MARGIN: max|eig| %.6f of verified-determinate point %.4f => %.1f%% consumed, %.2f%% of level left', ...
                       maxeig, DET_BOUNDARY, 100*(maxeig-1)/(DET_BOUNDARY-1), 100*(DET_BOUNDARY-maxeig));
    L{end+1} = sprintf('  [cumulative, NOT this change. Advisory: bk_ok is the gate. Provenance: gates/determinacy_boundary_report.txt (tracked, one-ray).]');
end
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; replaces the nocheck-disabled Dynare SS check]', maxres);
L{end+1} = sprintf('100bp eps_i IRF: yhat_au peak %+.4f%% (end %+.4f%%) ; s_gap peak %+.4f%% ; nfa_gdp peak %+.4f%% (end %+.4f%%, tail drift %.4f)', yhat_peak, yhat_end, sgap_peak, nfa_peak, nfa_end, nfa_tail_drift);
L{end+1} = sprintf('  [SANE: |yhat|<2%%, |s_gap|<5%% ; revert: |yhat end| < %.2f x Q1-%d peak ; nfa_gdp tail drift(8q) < 0.05]', frev, Wrev);
L{end+1} = sprintf('PERMANENT-SHOCK LONG RUN @Q1199: eps_pop_bar GDP/trend-labour = %.4f [|.-1| <= %.2f => pop_ok=%d] ; eps_tot_perm GDP = %+.4f%% [pin %+.4f, tol %.2f => tot_ok=%d]', pop_lr, POP_LR_TOL, pop_ok, tot_lr, tot_pin, TOT_LR_TOL, tot_ok);
L{end+1} = sprintf('NOMINAL block: pi_au peak %+.4f%%/q [<%.2f] ; pi_w peak %+.4f%%/q [<%.2f]  => nom_ok=%d', pi_au_peak, CPI_BOUND, pi_w_peak, WAGE_BOUND, nom_ok);
if fx_ok, fxs = 'SIGN OK: AUD appreciates on a tightening'; else, fxs = 'SIGN WRONG: AUD DEPRECIATES on a tightening'; end
L{end+1} = sprintf('  [FX SIGN over Q1-%d: min %+.4f%% mean %+.4f%% trough %+.4f%% @Q%d => %s]  (s_gap<0 = appreciation; fx_ok=%d)', FX_WIN, fx_wmin, fx_wmean, fx_trough, fx_tq, fxs, fx_ok);
L{end+1} = sprintf('  [FX PHASE: hump %+.4f%% @Q%d / trough %+.4f%% @Q%d => ratio %.6f vs pin %.6f (+%.2f)  fx_phase_ok=%d]', fx_hump, fx_hq, fx_trough, fx_tq, fx_ratio, fx_phase_pin, FX_PHASE_TOL, fx_phase_ok);
L{end+1} = sprintf('%s GATE: ran=%d solved=%d ss=%d bk(nexp==nfwd)=%d drift=%d irf=%d nom=%d revert=%d fx=%d fxphase=%d pop=%d tot=%d  => %s', upper(regname), ok, solved, ss_ok, bk_ok, drift_ok, irf_ok, nom_ok, rev_ok, fx_ok, fx_phase_ok, pop_ok, tot_ok, gs);
L{end+1} = sprintf('===================================================');
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen(sprintf('gates/check_bk_report_regime%d.txt', regnum),'w'); fprintf(fid,'%s\n',txt); fclose(fid);   % gates/ prefix (CWD=archive/ convention): fixed 2026-08-03 -- the un-prefixed write stranded per-regime reports at archive/ top level while stale 27-Jul copies sat in gates/ looking like evidence
if regnum == 2   % default/HYBRID: also mirror to the canonical filename (back-compat; unambiguous now that R1/R0 never touch it)
    fid=fopen('gates/check_bk_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
end

assert(gate_ok, ['check_bk %s GATE FAILED: ran=%d solved=%d ss=%d bk=%d drift=%d irf=%d nom=%d revert=%d fx=%d ' ...
       '(n_exp=%d nsfwrd=%d max|eig|=%.9f pin=%.9f drift=%+.2e tol=%.0e maxres=%.2e yhat=%+.4f%% s_gap=%+.4f%% pi_au=%+.4f%%/q pi_w=%+.4f%%/q)' ...
       '\n  NB drift=0 with bk=1 means the jumper root MOVED but determinacy HOLDS -- see the re-pin' ...
       '\n  procedure at the EIG_PIN definition. Do NOT widen EIG_DRIFT_TOL to make a change fit.'], ...
       upper(regname), ok, solved, ss_ok, bk_ok, drift_ok, irf_ok, nom_ok, rev_ok, fx_ok, n_exp, nfwd, maxeig, eig_pin, eig_drift, EIG_DRIFT_TOL, maxres, yhat_peak, sgap_peak, pi_au_peak, pi_w_peak);
fprintf('check_bk %s GATE PASSED.\n', regname);

function v = local_getp(pn, pv, s, d)
    ix = find(strcmp(pn, s), 1);
    if isempty(ix), v = d; else, v = pv(ix); end
end
