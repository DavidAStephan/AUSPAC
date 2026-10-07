% dkb_probe -- READ-ONLY diagnosis instrument for D-KB (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/DESIGN_D-KB.md,
% model-sha1 491d626c3d1793957fd89de87336d2afd63d48fe, ruling R124, register §1.-660). MEASURES ONLY; NEVER WRITES
% A PARAMETER, NEVER EDITS THE MODEL. Diagnoses the HY-vs-R0 AU_KB_NM overshoot on the eps_ustar_A arm of LR2 by
% decomposing the business-investment host's long-run fixed point (design doc "(1) The algebra").
%
% ============================================================================ PROVENANCE / WHAT WAS COPIED
% Per the design's "Construction" paragraph, this script copies auspac/probes/lr_probe.m's R0 section
% (lines 150, 201-235 as read 2026-09-27) and HY section (lines 298-361) VERBATIM for the SINGLE arm
% eps_ustar_A (exo={'AU_UBAR'}, kind='level', size=-1 -- the NAIRU -1pp permanent shock), plus the local
% functions shape_of/paths_ds/paths_oo (lines 492-516). The required-value formula is lr_probe.m:599-600
% ("one = 100*(log(1-(u-1)/100) - log(1-u/100))", u = the BASELINE AU_UBAR_EFF path).
%
% INTENTIONALLY NOT PORTED (out of scope for a single fixed arm; disclosed, not an oversight):
%   - AUSPAC_G_TYPED / AUSPAC_G_QNM diagnostic overrides (lr_probe:151-169,299-317) -- both default OFF in lr_probe,
%     so omitting them reproduces lr_probe's OWN default configuration exactly (needed for Control C0).
%   - LR_DIAG / LR_ARMS / the generic multi-arm loop, class_table_report.txt and CURRENT_IRF_PINS.txt parsing --
%     this probe hardcodes ONE arm, so it has no dependency on class_table_probe or repin_irf having been run.
%   - The MCE regime (lr_probe:238-292, pf_exhibit_setup). DESIGN_D-KB.md's Construction paragraph cites only
%     the R0 and HY sections; DKB_REGIMES therefore accepts only {R0,HY}. Requesting MCE errors loudly.
%
% ============================================================================ ENV KNOBS
%   DKB_T        -- horizon, integer >= 50 (default 200). The design's named report quarters are
%                   {100,160,200} always, PLUS {360,400} when DKB_T==400 (so H2 can read Q160/Q200 off
%                   BOTH a T=200 and a T=400 solve at the same calendar quarter). Other T values fall back
%                   to whichever of {100,160,200,360,400} are <= T.
%   DKB_CUT      -- empty (default), or the NAME of a compiled parameter (e.g. au_rkb_i10y, au_rkb_cit).
%                   After each compile the named parameter is set to 0 in M_.params (asserted to exist and
%                   to then read 0), and the NO-SHOCK REFERENCE is re-solved under the cut. To make Control
%                   C3 self-contained (the task instructions single it out as NOT a cross-run control, unlike
%                   C4/C5), this script solves the no-shock reference TWICE when DKB_CUT is set: once UNCUT
%                   (kept only for the C3 comparison) and once CUT (which becomes the active reference P0 that
%                   the shocked arm is measured against). When DKB_CUT is empty only one no-shock solve runs.
%   DKB_REGIMES  -- comma list, subset of {R0,HY} (default 'R0,HY').
%
% ============================================================================ OUTPUT
% Writes ONLY to research/model_build/programmes/nonlinear_scope_2026-09-26/evidence_DKB/dkb_T<T>_<cut-or-none>.txt (directory
% created if missing). NEVER touches auspac/probes/lr_neutrality_report.txt, lr_transition_dump.txt, or any
% other tracked report. LR_DUMP is never set by this script.
%
% ============================================================================ CWD CONTRACT
% CWD = auspac/model, called BY NAME, e.g.:
%   caffeinate -i matlab -batch "addpath('../probes'); dkb_probe"
%
% ============================================================================ UNIT CONVENTIONS (bridges VISIBLE)
% AU_KB_NM, AU_IB_NM are RAW levels (their own equations wrap them in log()) -> reported as 100*Δlog.
% AU_ELS_L, AU_IB_NM_O, AU_IB_NM_TARGET, AU_Q_GAP, AU_RKB_GAP, AU_I10Y_GAP, pe_ibnm_o, pe_ibhat, AU_PIBAR,
% AU_PITAR_EFF, AU_TAU_CIT_GAP, AU_CG_K are ALREADY log-level or %/q-native -> reported as a plain deviation
% (P1-P0), no further log. AU_RP_K carries a visible /100 bridge exactly where the compiled equation has one
% (joint:2369 "au_rkb_rpk*AU_RP_K/100").
%
% ============================================================================ THE "HISTORY IS IDENTICAL" ARGUMENT
% Every additive-term / leg / pe-state identity below needs lagged deviations back to t-2. Rather than fetch
% pre-sample history (which this probe does not carry), it uses an EXACT fact: the no-shock and shocked runs
% share the identical initial conditions (auspac_baseline / BinitH are built once, before the shock is applied),
% so the DEVIATION of every variable at t<=0 is EXACTLY zero -- not an approximation. shiftlag(D,lag) below
% therefore injects 0 for t-lag<=0, making every identity check below EXACT for every quarter 1..T, including
% t=1 and t=2, without reading any pre-sample data.
%
% ============================================================================ HOW THE DECOMPOSITIONS WERE BUILT
% joint:2333 (AU_IB_NM), joint:2369 (AU_RKB_GAP) and joint:2219 (AU_I_GAP, Taylor) are HARDCODED nine/six/three
% -term decompositions, because their structure is exactly what DESIGN_D-KB.md §(1) already derives by hand.
% To guard against silent staleness, this script re-reads consumption_joint.mod at run time (via its
% [blockname='',name='...'] tag, asserted EXACTLY ONCE per name) and ERRORS if the live equation text (after
% whitespace normalisation) no longer matches the string this script was written against -- it never trusts a
% cached decomposition against a changed model.
%   By contrast, pe_ibnm_o and pe_ibhat (joint:2327/2330) are PARSED at run time by regex over the same
% freshly-read equation text -- per the design's explicit instruction ("parsing the h·state terms ... rather
% than typing coefficients"). Each h_pac_binv_component{1,2}_var_<KEY>_lag_1 * <EXPR> match is decomposed into
% (coefficient NAME, read live from M_.params; and EXPR text, either "VAR(-1)" or "diff(VAR(-1))") -- so the
% <KEY> embedded in the parameter name (e.g. "AUX_DIFF_10", a Dynare-internal diff() auxiliary variable label)
% is NEVER resolved or guessed: the script only ever evaluates the literal EXPR text next to the coefficient,
% which names the real model variable directly (e.g. "diff(AU_IB_NM_O(-1))"). [inferred: this sidesteps needing
% to know whether "AUX_DIFF_10" is itself a declared endo name -- it is never looked up by that name.]
%
% ============================================================================ WHAT EACH CONTROL CAN / CANNOT SEE
%   C0 (reproduction, uncut T=200 only): byte-for-byte match of 100*Δlog KB_NM@T against two numbers copied
%      VERBATIM from DESIGN_D-KB.md (R0 +1.046077, HY +1.073409). Sees gross mechanical breakage (wrong arm,
%      wrong sign, wrong T, a botched port); CANNOT see a subtly wrong-but-plausible coefficient.
%   C1 (identities): internal algebraic self-consistency of this script's OWN decomposition to 1e-9, over
%      every quarter 1..T. Sees a transcription bug in this script; CANNOT see whether the transcribed
%      equations are the right economics -- only that dkb_probe copied them correctly.
%   C2 (reference): whether the shock and baseline satisfy the assumptions the whole algebra formula stands
%      on (ΔUBAR_EFF@T=-1, au_binv_scale=1, 100ΔELS@T=required@T). CANNOT see anything about business
%      investment itself -- a C2 failure means the WALL, not this diagnosis, is in question (design's own
%      stop rule: "needs a principal ruling").
%   C3 (cut takes effect, self-contained): compares the no-shock RKB path solved twice in THIS run (once
%      before, once after M_.params(cut)=0). Sees whether the override altered ANY channel; CANNOT see
%      whether it altered the RIGHT one -- that is what C5's placebo is for.
%   C4/C5 (cross-run): this script only PRINTS the per-run numbers named below; the comparison and verdict
%      happen by diffing two output files (by hand, or a follow-up script) -- dkb_probe cannot self-adjudicate
%      them within a single invocation.
%      To evaluate C4: run once with DKB_CUT unset and once with DKB_CUT=au_rkb_i10y (same DKB_T), then diff
%      the "top-line levels" R0 100*Δlog KB_NM@T line between the two files -- it must move by < 0.002.
%      To evaluate C5: run once with DKB_CUT unset and once with DKB_CUT=au_rkb_cit (same DKB_T), then diff
%      the HY 100*Δlog KB_NM@T line -- it must move by < 0.003 (if it moves ~0.027, the cut design used for
%      H1/C4 is uninformative, per the design's own stated placebo bar).
%
% ⚠ THIS SCRIPT HAS NOT BEEN EXECUTED. MATLAB was unavailable while it was written (another agent held the
% only slot) and it was authored and reviewed statically against lr_probe.m and consumption_joint.mod's text.
% Every external fact this script depends on is asserted, not assumed: a wrong guess should error loudly
% (wrong parameter name, wrong equation text, missing exogenous mapping, non-convergence) rather than print a
% silently-wrong number. Treat the first run as a shakedown.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'dkb_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));

global M_ options_

% ---------------------------------------------------------------------------- ENV KNOBS
tk = getenv('DKB_T');
if isempty(tk), T = 200; else, T = str2double(tk); end
assert(isfinite(T) && T >= 50 && T == fix(T), 'dkb_probe: DKB_T must be an integer >= 50');

cutname = getenv('DKB_CUT');
if ~isempty(cutname)
    assert(~isempty(regexp(cutname, '^[A-Za-z0-9_]+$', 'once')), 'dkb_probe: DKB_CUT must be a plain parameter identifier, got "%s"', cutname);
end

rtxt = getenv('DKB_REGIMES');
if isempty(rtxt), REGSEL = {'R0','HY'}; else, REGSEL = strsplit(rtxt, ','); end
assert(all(ismember(REGSEL, {'R0','HY'})), 'dkb_probe: DKB_REGIMES may only name R0 and/or HY (got %s) -- this probe has no MCE construction, see DESIGN_D-KB.md "Construction"', rtxt);

STDQ = [100 160 200 360 400];
QLIST = STDQ(STDQ <= T);
assert(~isempty(QLIST), 'dkb_probe: DKB_T=%d is too small for any of the design''s report quarters {100,160,200,360,400}', T);

% ---------------------------------------------------------------------------- OUTPUT PATH
outdir = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'evidence_DKB');
if ~exist(outdir, 'dir'), mkdir(outdir); end
cutlabel = cutname; if isempty(cutlabel), cutlabel = 'none'; end
outfile = fullfile(outdir, sprintf('dkb_T%d_%s.txt', T, cutlabel));
fid = fopen(outfile, 'w');
assert(fid > 0, 'dkb_probe: could not open %s for writing', outfile);
frep = @(varargin) fprintf(fid, varargin{:});
t0 = tic;

[~, sha] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
frep('dkb_probe -- D-KB read-only diagnosis (DESIGN_D-KB.md, model-sha1 491d626c3d1793957fd89de87336d2afd63d48fe, R124, §1.-660)\n');
frep('run stamp: %s | consumption_joint.mod %s | DKB_T=%d | DKB_CUT=%s | DKB_REGIMES=%s | report quarters: %s\n\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha(1:min(12,end))), T, ternary(isempty(cutname),'(none)',cutname), strjoin(REGSEL,','), mat2str(QLIST));
frep('M0 (the MATLAB-free git-log sweep of lr_neutrality_report.txt vintages) is done SEPARATELY, not by this script.\n');
frep('Controls C0-C5 and the output content list are per DESIGN_D-KB.md "(2) Hypotheses". See the header of this .m file for what each control can/cannot see.\n\n');

% ---------------------------------------------------------------------------- STATIC PARSE (pure text; no compile needed)
mtxt = fileread('consumption_joint.mod');

eq_ibnm    = get_eq_line(mtxt, 'AU_IB_NM');
assert_eq_text(eq_ibnm, ['diff(log(AU_IB_NM)) =  au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1)))+diff(log(AU_IB_NM(-1)))*au_ib_nm_pac_L1' ...
    '+au_ib_nm_pac_L2*AU_DLN_IB1(-1)+pe_ibnm_o+pac_binv_component1_pac_growth_neutrality_correction*diff(AU_IB_NM_O(-1))' ...
    '+au_binv_hat_w*pe_ibhat+au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))+au_binv_kacc*AU_Q_GAP(-1)+res_AU_IB_NM;'], 'joint:2333 AU_IB_NM');

eq_rkb     = get_eq_line(mtxt, 'AU_RKB_GAP');
assert_eq_text(eq_rkb, ['AU_RKB_GAP =  AU_I10Y_GAP*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)-au_rkb_fisher*(AU_PIBAR-au_pi_ss-AU_PITAR_EFF)' ...
    '+au_rkb_rpk*AU_RP_K/100-au_rkb_cgk*AU_CG_K+au_rkb_cit*AU_TAU_CIT_GAP+res_AU_RKB_GAP;'], 'joint:2369 AU_RKB_GAP');

eq_taylor  = get_eq_line(mtxt, 'AU_I_GAP');
assert_eq_text(eq_taylor, 'AU_I_GAP =  au_taylor_rho*AU_I_GAP(-1)+au_taylor_pi_r*AU_PI_GAP(-1)+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;', 'joint:2219 AU_I_GAP (Taylor)');

eq_pe1 = get_eq_line(mtxt, 'pe_ibnm_o');
eq_pe2 = get_eq_line(mtxt, 'pe_ibhat');
pe1terms = parse_pe_terms(eq_pe1, 1);
pe2terms = parse_pe_terms(eq_pe2, 2);
frep('STATIC PARSE ok: joint:2333/:2369/:2219 equation text matches this script''s hardcoded decomposition; pe_ibnm_o has %d h-state terms, pe_ibhat has %d.\n\n', numel(pe1terms), numel(pe2terms));

kbT_R0 = NaN; kbT_HY = NaN;

% ============================================================================ R0 (backward VAR) -- lr_probe.m:150,201-235
if any(strcmp(REGSEL, 'R0'))
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');

[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T);
sim_ref0 = simul_backward_model(initB, T, innov0B);
assert(all(isfinite(sim_ref0{'AU_YER'}(rs).data)), 'dkb_probe: R0 uncut no-shock reference produced non-finite GDP');
ctx_ref0 = struct('kind','ds', 'ds',sim_ref0, 'rs',rs, 'label','R0-ref-uncut');

if ~isempty(cutname)
    pidx = find(strcmp(M_.param_names, cutname), 1);
    assert(~isempty(pidx), 'dkb_probe: DKB_CUT parameter "%s" not found in M_.param_names (R0 compile)', cutname);
    M_.params(pidx) = 0;
    assert(M_.params(pidx) == 0, 'dkb_probe: R0 cut override of %s did not take', cutname);
    sim_ref1 = simul_backward_model(initB, T, innov0B);
    assert(all(isfinite(sim_ref1{'AU_YER'}(rs).data)), 'dkb_probe: R0 cut no-shock reference produced non-finite GDP');
    ctx_ref1 = struct('kind','ds', 'ds',sim_ref1, 'rs',rs, 'label','R0-ref-cut');
    dRKB0 = fetch_var(ctx_ref0, 'AU_RKB_GAP'); dRKB1 = fetch_var(ctx_ref1, 'AU_RKB_GAP');
    maxdiffC3 = max(abs(dRKB1 - dRKB0));
    frep('R0 C3 (cut takes effect, self-contained): max|RKB_cut-RKB_uncut| over the no-shock reference = %.6e  %s\n', ...
         maxdiffC3, ternary(maxdiffC3 > 1e-6, 'CHANGED (cut took effect)', 'WARNING: cut parameter appears INERT in R0 -- check the mapping'));
else
    ctx_ref1 = ctx_ref0;
    frep('R0 C3: N/A (DKB_CUT not set)\n');
end

X1 = innov0B.data;
ii = find(strcmp(exonB, 'AU_UBAR'), 1);
assert(~isempty(ii), 'dkb_probe: AU_UBAR is not in the R0 backward model''s exogenous set');
X1(:,ii) = X1(:,ii) + (-1) * ones(T,1);   % eps_ustar_A: AU_UBAR -1pp, permanent (shape_of 'level' = ones(T,1))
sim_shock = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
assert(all(isfinite(sim_shock{'AU_YER'}(rs).data)), 'dkb_probe: R0 eps_ustar_A shocked run produced non-finite GDP');
ctx_shock = struct('kind','ds', 'ds',sim_shock, 'rs',rs, 'label','R0-shocked');
frep('R0 solved (%.0f s)\n', toc(t0));

v1 = fetch_var(ctx_shock, 'AU_KB_NM'); v0 = fetch_var(ctx_ref1, 'AU_KB_NM');
kbT_R0 = 100 * (log(v1(T)) - log(v0(T)));
if isempty(cutname) && T == 200
    frep('R0 C0 (reproduction): measured 100*Δlog KB_NM@T=%.6f vs DESIGN_D-KB.md target +1.046077 (tol 1e-5) -> %s\n', ...
         kbT_R0, ternary(abs(kbT_R0 - 1.046077) < 1e-5, 'PASS', 'FAIL'));
else
    frep('R0 C0: N/A (only checked on the uncut T=200 run)\n');
end
check_C2(fid, 'R0', ctx_shock, ctx_ref1, T);
report_decomposition(fid, 'R0', ctx_shock, ctx_ref1, T, QLIST, pe1terms, pe2terms, eq_ibnm, eq_rkb);
end

% ============================================================================ HY (hybrid) -- lr_probe.m:298-361
if any(strcmp(REGSEL, 'HY'))
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH] = auspac_baseline(T);
enames = M_.endo_names; xnamesB = M_.exo_names;
ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(T, numel(xnamesB));
for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
bHyb = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
frep('HY MODEL BUILT HERE: mode=%s fin.on=%d\n', bHyb.mode, bHyb.fin.on);
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);

[oo_ref0h, d_ref0h] = pf_solve_ramp(T, a0h, opt);
okref0 = ~isfield(d_ref0h, 'rampfail') && d_ref0h.ok && d_ref0h.relres < 1e-10;
frep('HY UNCUT NO-SHOCK REFERENCE at T=%d: ok %d relres %.3e : %s\n', T, d_ref0h.ok, d_ref0h.relres, string(okref0));
assert(okref0, 'dkb_probe: HY uncut no-shock reference did not converge -- cannot proceed');
ctx_ref0h = struct('kind','oo', 'oo',oo_ref0h, 'mlP',a0h.mlP, 'T',T, 'label','HY-ref-uncut');

HY_INCOMPLETE = false;
if ~isempty(cutname)
    pidx = find(strcmp(M_.param_names, cutname), 1);
    assert(~isempty(pidx), 'dkb_probe: DKB_CUT parameter "%s" not found in M_.param_names (HY hybrid compile)', cutname);
    M_.params(pidx) = 0;
    assert(M_.params(pidx) == 0, 'dkb_probe: HY cut override of %s did not take', cutname);
    [oo_ref1h, d_ref1h] = pf_solve_ramp(T, a0h, opt);
    okref1 = ~isfield(d_ref1h, 'rampfail') && d_ref1h.ok && d_ref1h.relres < 1e-10;
    frep('HY CUT NO-SHOCK REFERENCE at T=%d: ok %d relres %.3e : %s\n', T, d_ref1h.ok, d_ref1h.relres, string(okref1));
    if ~okref1
        frep('HY C3: INCOMPLETE -- the cut no-shock reference did not converge (relres %.3e). HY is not reported under this cut.\n', d_ref1h.relres);
        HY_INCOMPLETE = true;
    else
        ctx_ref1h = struct('kind','oo', 'oo',oo_ref1h, 'mlP',a0h.mlP, 'T',T, 'label','HY-ref-cut');
        dRKB0h = fetch_var(ctx_ref0h, 'AU_RKB_GAP'); dRKB1h = fetch_var(ctx_ref1h, 'AU_RKB_GAP');
        maxdiffC3h = max(abs(dRKB1h - dRKB0h));
        frep('HY C3 (cut takes effect, self-contained): max|RKB_cut-RKB_uncut| over the no-shock reference = %.6e  %s\n', ...
             maxdiffC3h, ternary(maxdiffC3h > 1e-6, 'CHANGED (cut took effect)', 'WARNING: cut parameter appears INERT in HY -- check the mapping'));
    end
else
    ctx_ref1h = ctx_ref0h;
    frep('HY C3: N/A (DKB_CUT not set)\n');
end

if ~HY_INCOMPLETE
    a_arm = a0h;
    a_arm.ishk = find(ismember(xnamesB, {'AU_UBAR'}));
    assert(numel(a_arm.ishk) == 1 && a0h.x2p(a_arm.ishk) > 0, 'dkb_probe: AU_UBAR is not mapped into the HY model');
    a_arm.shock = -1; a_arm.shape = ones(T,1);
    activeoo = oo_ref0h; if ~isempty(cutname), activeoo = oo_ref1h; end
    b1 = opt; b1.shock = true; b1.guess = activeoo.endo_simul; b1.pereq = 0;
    [oo1, d1] = pf_solve_pereq(T, a_arm, b1);
    route = 'pf_solve_pereq(seeded)';
    if ~(any(strcmp(d1.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d1.relres) && d1.relres < 1e-10)
        b2 = opt; b2.shock = true;
        [oo1, d1b] = pf_solve_ramp(T, a_arm, b2);
        if ~isfield(d1b, 'rampfail') && d1b.ok && isfinite(d1b.relres) && d1b.relres < 1e-10
            route = sprintf('FALLBACK-RAMP (seeded pereq %s relres %.2e)', d1.pereq_mode, d1.relres); d1 = d1b;
        else
            error('dkb_probe: HY eps_ustar_A arm REFUSED: seeded pereq %s relres %.2e; ramp relres %.2e', d1.pereq_mode, d1.relres, d1b.relres);
        end
    end
    frep('HY eps_ustar_A arm SOLVED via %s relres %.2e (%.0f s)\n', route, d1.relres, toc(t0));
    ctx_shockh = struct('kind','oo', 'oo',oo1, 'mlP',a0h.mlP, 'T',T, 'label','HY-shocked');

    v1 = fetch_var(ctx_shockh, 'AU_KB_NM'); v0 = fetch_var(ctx_ref1h, 'AU_KB_NM');
    kbT_HY = 100 * (log(v1(T)) - log(v0(T)));
    if isempty(cutname) && T == 200
        frep('HY C0 (reproduction): measured 100*Δlog KB_NM@T=%.6f vs DESIGN_D-KB.md target +1.073409 (tol 1e-5) -> %s\n', ...
             kbT_HY, ternary(abs(kbT_HY - 1.073409) < 1e-5, 'PASS', 'FAIL'));
    else
        frep('HY C0: N/A (only checked on the uncut T=200 run)\n');
    end
    check_C2(fid, 'HY', ctx_shockh, ctx_ref1h, T);
    report_decomposition(fid, 'HY', ctx_shockh, ctx_ref1h, T, QLIST, pe1terms, pe2terms, eq_ibnm, eq_rkb);
else
    frep('HY: SKIPPED past C3 INCOMPLETE.\n');
end
end

% ============================================================================ C4/C5 CROSS-RUN SUMMARY (this run's own numbers only)
frep('\n================================================================================\n');
frep('C4/C5 (cross-run; diff this file against another dkb_T%d_<other-cut>.txt -- see header for exact bars):\n', T);
frep('  R0 100*Δlog KB_NM@T = %s\n', ternary(isnan(kbT_R0), 'N/A (R0 not run)', sprintf('%+.6f', kbT_R0)));
frep('  HY 100*Δlog KB_NM@T = %s\n', ternary(isnan(kbT_HY), 'N/A (HY not run or INCOMPLETE)', sprintf('%+.6f', kbT_HY)));
frep('\nDKB PROBE: DONE (regimes=%s, T=%d, cut=%s) in %.0f s\n', strjoin(REGSEL,','), T, ternary(isempty(cutname),'none',cutname), toc(t0));
fclose(fid);
fprintf('dkb_probe: done in %.0f s -- report at %s\n', toc(t0), outfile);

% ============================================================================ LOCAL FUNCTIONS

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end

% ---- copied from lr_probe.m:492-516 (verbatim, per DESIGN_D-KB.md's Construction paragraph) ----
function s = shape_of(a, T)
switch a.kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = a.decay .^ (0:T-1)';
  otherwise,    error('dkb_probe: unknown kind %s', a.kind);
end
end

function P = paths_ds(ds, V, rs)
P = struct();
for i = 1:numel(V)
    if any(strcmp(ds.name, V{i})), P.(V{i}) = ds{V{i}}(rs).data; end
end
end

function P = paths_oo(oo, V, mlP, T)
global M_
P = struct();
for i = 1:numel(V)
    ix = find(strcmp(M_.endo_names, V{i}), 1);
    if ~isempty(ix), P.(V{i}) = oo.endo_simul(ix, mlP+(1:T)).'; end
end
end
% ---- end verbatim block ----

function eqline = get_eq_line(txt, name)
% Locates "[blockname='',name='<name>']" EXACTLY ONCE, then returns the following ";"-terminated line,
% trimmed. Read-only text parse; never writes.
q = char(39);
tag = ['[blockname=' q q ',name=' q name q ']'];
idx = strfind(txt, tag);
assert(numel(idx) == 1, 'dkb_probe: tag %s found %d times in consumption_joint.mod (expected exactly 1)', tag, numel(idx));
rest = txt(idx(1)+numel(tag):end);
semi = find(rest == ';', 1, 'first');
assert(~isempty(semi), 'dkb_probe: no terminating ; found after the %s tag', name);
eqline = strtrim(rest(1:semi));
end

function assert_eq_text(actual, expected, label)
na = regexprep(strtrim(actual), '\s+', ' ');
ne = regexprep(strtrim(expected), '\s+', ' ');
if ~strcmp(na, ne)
    error(['dkb_probe: %s equation text has DRIFTED from the hardcoded reference this script was written against.\n' ...
           '  FOUND:    %s\n  EXPECTED: %s\n' ...
           '  The additive-term decomposition below assumes the EXPECTED form; update dkb_probe.m by hand before trusting this run.'], ...
          label, na, ne);
end
end

function terms = parse_pe_terms(eqline, compnum)
% Parses "h_pac_binv_component<N>_var_<KEY>_lag_1*(diff(VAR(-1))|VAR(-1))" pairs out of the LIVE equation
% text (never typed). <KEY> is kept only as a label; the real state read is the parsed VAR name.
pat = ['h_pac_binv_component' num2str(compnum) '_var_([A-Za-z0-9_]+)_lag_1\*(diff\([A-Za-z0-9_]+\(-1\)\)|[A-Za-z0-9_]+\(-1\))'];
tok = regexp(eqline, pat, 'tokens');
assert(~isempty(tok), 'dkb_probe: no h_pac_binv_component%d_var_*_lag_1 terms found in "%s" -- pattern drift?', compnum, eqline);
terms = struct('key',{}, 'exprtext',{}, 'coefname',{}, 'op',{}, 'varname',{});
for i = 1:numel(tok)
    key = tok{i}{1}; expr = tok{i}{2};
    coefname = sprintf('h_pac_binv_component%d_var_%s_lag_1', compnum, key);
    if strncmp(expr, 'diff(', 5)
        vn = regexp(expr, '^diff\(([A-Za-z0-9_]+)\(-1\)\)$', 'tokens', 'once');
        assert(~isempty(vn), 'dkb_probe: could not parse diff-expression "%s"', expr);
        terms(end+1) = struct('key',key, 'exprtext',expr, 'coefname',coefname, 'op','diff1', 'varname',vn{1}); %#ok<AGROW>
    else
        vn = regexp(expr, '^([A-Za-z0-9_]+)\(-1\)$', 'tokens', 'once');
        assert(~isempty(vn), 'dkb_probe: could not parse lag-expression "%s"', expr);
        terms(end+1) = struct('key',key, 'exprtext',expr, 'coefname',coefname, 'op','lag1', 'varname',vn{1}); %#ok<AGROW>
    end
end
cpat = sprintf('h_pac_binv_component%d_constant', compnum);
assert(~isempty(strfind(eqline, cpat)), 'dkb_probe: constant term %s not found in "%s"', cpat, eqline); %#ok<STREMP>
end

function v = getp(name)
global M_
ix = find(strcmp(M_.param_names, name), 1);
assert(~isempty(ix), 'dkb_probe: parameter %s not found in M_.param_names', name);
v = M_.params(ix);
end

function v = fetch_var(ctx, name)
% Generic path fetch: ANY declared endogenous name, not restricted to a pre-listed whitelist. Errors
% loudly (never silently) if the name is not present in this regime's compiled model.
if strcmp(ctx.kind, 'ds')
    assert(any(strcmp(ctx.ds.name, name)), 'dkb_probe: %s not present in the %s dseries', name, ctx.label);
    v = ctx.ds{name}(ctx.rs).data;
else
    global M_
    ix = find(strcmp(M_.endo_names, name), 1);
    if ~isempty(ix)
        v = ctx.oo.endo_simul(ix, ctx.mlP+(1:ctx.T)).';
    else
        % an EXOGENOUS state (e.g. AU_G_GAP is a varexo read by the pe expectation terms): the R0 dseries carries it, the PF
        % solution carries it in oo.exo_simul (periods x exo, the same period indexing as endo_simul's columns)
        jx = find(strcmp(M_.exo_names, name), 1);
        assert(~isempty(jx), 'dkb_probe: %s not present in M_.endo_names or M_.exo_names (%s)', name, ctx.label);
        v = ctx.oo.exo_simul(ctx.mlP+(1:ctx.T), jx);
    end
end
v = v(:);
end

function d = get_delta(cache, ctx1, ctx0, name)
if isKey(cache, name), d = cache(name); return, end
v1 = fetch_var(ctx1, name); v0 = fetch_var(ctx0, name);
assert(numel(v1) == numel(v0), 'dkb_probe: length mismatch fetching %s (%s vs %s)', name, ctx1.label, ctx0.label);
d = v1 - v0;
cache(name) = d;
end

function d = get_logdelta(cache, ctx1, ctx0, name)
key = ['LOG::' name];
if isKey(cache, key), d = cache(key); return, end
v1 = fetch_var(ctx1, name); v0 = fetch_var(ctx0, name);
assert(all(v1 > 0) && all(v0 > 0), 'dkb_probe: %s has a non-positive level, cannot log()', name);
d = log(v1) - log(v0);
cache(key) = d;
end

function S = shiftlag(D, lag)
% S(t) = D(t-lag) for t-lag>=1, else 0 -- exact, per the "history is identical" argument in the file header
% (pre-sample deviations are exactly zero, not approximated).
T = numel(D);
S = zeros(T,1);
if lag < T, S(lag+1:end) = D(1:end-lag); end
end

function [contribs, maxerr] = pe_breakdown(cache, ctx1, ctx0, terms, dPE, T)
sumc = zeros(T,1);
contribs = struct('key',{}, 'series',{});
for i = 1:numel(terms)
    tm = terms(i);
    coef = getp(tm.coefname);
    dvar = get_delta(cache, ctx1, ctx0, tm.varname);
    if strcmp(tm.op, 'lag1')
        s = coef .* shiftlag(dvar, 1);
    else
        s = coef .* (shiftlag(dvar, 1) - shiftlag(dvar, 2));
    end
    contribs(end+1) = struct('key', tm.key, 'series', s); %#ok<AGROW>
    sumc = sumc + s;
end
maxerr = max(abs(dPE - sumc));
end

function top = rank_top(contribs, T, n)
vals = zeros(numel(contribs), 1);
for i = 1:numel(contribs), vals(i) = abs(contribs(i).series(T)); end
[~, ord] = sort(vals, 'descend');
k = min(n, numel(contribs));
top = contribs(ord(1:k));
end

function check_C2(fid, label, ctx1, ctx0, T)
% Control C2 (reference): 100ΔELS(T)==required(T) to 1e-6; ΔAU_UBAR_EFF(T)==-1; au_binv_scale==1.
% Per DESIGN_D-KB.md's stop rule, a C2 failure puts the WALL itself in question, not this diagnosis --
% this script prints a loud disclosure but does not abort the rest of the report (measures, fixes nothing).
u0 = fetch_var(ctx0, 'AU_UBAR_EFF'); u1 = fetch_var(ctx1, 'AU_UBAR_EFF');
dUBAR_T = u1(T) - u0(T);
els0 = fetch_var(ctx0, 'AU_ELS_L'); els1 = fetch_var(ctx1, 'AU_ELS_L');
dELS_T = 100 * (els1(T) - els0(T));
req_T = 100 * (log(1 - (u0(T)-1)/100) - log(1 - u0(T)/100));
scaleval = getp('au_binv_scale');
okC2 = abs(dELS_T - req_T) < 1e-6 && abs(dUBAR_T - (-1)) < 1e-9 && abs(scaleval - 1) < 1e-9;
fprintf(fid, '%s C2 (reference): 100ΔELS@T=%.8f vs required@T=%.8f (|diff|=%.3e, want<1e-6); ΔAU_UBAR_EFF@T=%.8f (want -1); au_binv_scale=%.8f (want 1) -> %s\n', ...
    label, dELS_T, req_T, abs(dELS_T-req_T), dUBAR_T, scaleval, ternary(okC2, 'PASS', 'FAIL -- ⛔ per DESIGN_D-KB.md this needs a principal ruling; downstream numbers below are suspect'));
end

function report_decomposition(fid, label, ctx1, ctx0, T, QLIST, pe1terms, pe2terms, eq_ibnm, eq_rkb) %#ok<INUSD>
cache = containers.Map();
gd  = @(name) get_delta(cache, ctx1, ctx0, name);
gld = @(name) get_logdelta(cache, ctx1, ctx0, name);

% ---- joint:2333 additive-term decomposition (C1 identity 1) ----
ecm = getp('au_ecm_pac_binv'); L1 = getp('au_ib_nm_pac_L1'); L2 = getp('au_ib_nm_pac_L2');
gncorr = getp('pac_binv_component1_pac_growth_neutrality_correction');
hatw = getp('au_binv_hat_w'); ygap = getp('au_binv_ygap'); kacc = getp('au_binv_kacc');
scaleval = getp('au_binv_scale'); sigw = getp('sigma_nm_w'); theta_kq = getp('au_theta_kq'); uc = getp('au_uc_k_ss');

dLIBNM = gld('AU_IB_NM'); dTARGET = gd('AU_IB_NM_TARGET'); dDLNIB1 = gd('AU_DLN_IB1');
dPEIBNMO = gd('pe_ibnm_o'); dIBNMO = gd('AU_IB_NM_O'); dPEIBHAT = gd('pe_ibhat');
dYHATNMDEM = gd('AU_YHAT_NM_DEM'); dQGAP = gd('AU_Q_GAP');

LHS_ibnm = shiftlag(dLIBNM,0) - shiftlag(dLIBNM,1);
Tm1 = ecm .* (shiftlag(dTARGET,1) - shiftlag(dLIBNM,1));
Tm2 = L1  .* shiftlag(dDLNIB1,0);
Tm3 = L2  .* shiftlag(dDLNIB1,1);
Tm4 = shiftlag(dPEIBNMO,0);
Tm5 = gncorr .* (shiftlag(dIBNMO,1) - shiftlag(dIBNMO,2));
Tm6 = hatw .* shiftlag(dPEIBHAT,0);
Tm7 = ygap .* (shiftlag(dYHATNMDEM,1) - shiftlag(dYHATNMDEM,2));
Tm8 = kacc .* shiftlag(dQGAP,1);
RHSsum_ibnm = Tm1+Tm2+Tm3+Tm4+Tm5+Tm6+Tm7+Tm8;   % term9 (res_AU_IB_NM) is identically 0: not shocked in this arm
maxerr_ibnm = max(abs(LHS_ibnm - RHSsum_ibnm));

fprintf(fid, '\n==== %s | joint:2333 AU_IB_NM additive-term identity | max|LHS-sum| over Q1..%d = %.3e  %s\n', ...
    label, T, maxerr_ibnm, ternary(maxerr_ibnm < 1e-9, 'PASS <1e-9', 'FAIL'));
for qi = 1:numel(QLIST)
    q = QLIST(qi);
    fprintf(fid, '  Q%-3d | LHS %+9.6f | ecm-term %+9.6f | L1 %+9.6f | L2 %+9.6f | pe_o %+9.6f | gn-corr %+9.6f | hatw.pe_hat %+9.6f | ygap %+9.6f | kacc.Qgap %+9.6f | res 0 | sum %+9.6f\n', ...
        q, LHS_ibnm(q), Tm1(q), Tm2(q), Tm3(q), Tm4(q), Tm5(q), Tm6(q), Tm7(q), Tm8(q), RHSsum_ibnm(q));
end

% ---- joint:2369 RKB six-leg decomposition (C1 identity 2) ----
rkb_i10y = getp('au_rkb_i10y'); rkb_ar = getp('au_rkb_ar_L1'); rkb_fisher = getp('au_rkb_fisher');
rkb_rpk = getp('au_rkb_rpk'); rkb_cgk = getp('au_rkb_cgk'); rkb_cit = getp('au_rkb_cit');

dRKB = gd('AU_RKB_GAP'); dI10Y = gd('AU_I10Y_GAP'); dPIBAR = gd('AU_PIBAR'); dPITAREFF = gd('AU_PITAR_EFF');
dRPK = gd('AU_RP_K'); dCGK = gd('AU_CG_K'); dTAUCIT = gd('AU_TAU_CIT_GAP');

leg_i10y = rkb_i10y .* shiftlag(dI10Y,0);
leg_ar   = rkb_ar   .* shiftlag(dRKB,1);
leg_fisher = -rkb_fisher .* (shiftlag(dPIBAR,0) - shiftlag(dPITAREFF,0));
leg_rpk  = rkb_rpk  .* shiftlag(dRPK,0) ./ 100;   % visible /100 bridge, exactly as joint:2369 writes it
leg_cgk  = -rkb_cgk .* shiftlag(dCGK,0);
leg_cit  = rkb_cit  .* shiftlag(dTAUCIT,0);
RHS_RKB = leg_i10y+leg_ar+leg_fisher+leg_rpk+leg_cgk+leg_cit;   % + res_AU_RKB_GAP, identically 0
maxerr_rkb = max(abs(dRKB - RHS_RKB));

fprintf(fid, '\n==== %s | joint:2369 AU_RKB_GAP six-leg identity | max|Δ-sum| over Q1..%d = %.3e  %s\n', ...
    label, T, maxerr_rkb, ternary(maxerr_rkb < 1e-9, 'PASS <1e-9', 'FAIL'));
i10y_share = NaN(numel(QLIST),1);
for qi = 1:numel(QLIST)
    q = QLIST(qi);
    if abs(dRKB(q)) > 1e-12, i10y_share(qi) = leg_i10y(q) / dRKB(q); end
    fprintf(fid, '  Q%-3d | dRKB %+9.6f | i10y %+9.6f (share %+6.2f%%) | ar %+9.6f | fisher %+9.6f | rpk %+9.6f | cgk %+9.6f | cit %+9.6f | sum %+9.6f\n', ...
        q, dRKB(q), leg_i10y(q), 100*i10y_share(qi), leg_ar(q), leg_fisher(q), leg_rpk(q), leg_cgk(q), leg_cit(q), RHS_RKB(q));
end

% ---- pe_ibnm_o / pe_ibhat by-state (C1 identity 3+4; H3) ----
[contribs1, maxerr1] = pe_breakdown(cache, ctx1, ctx0, pe1terms, dPEIBNMO, T);
[contribs2, maxerr2] = pe_breakdown(cache, ctx1, ctx0, pe2terms, dPEIBHAT, T);
fprintf(fid, '\n==== %s | pe_ibnm_o by-state identity max|err| = %.3e %s | pe_ibhat by-state identity max|err| = %.3e %s\n', ...
    label, maxerr1, ternary(maxerr1 < 1e-9, 'PASS', 'FAIL'), maxerr2, ternary(maxerr2 < 1e-9, 'PASS', 'FAIL'));
top1 = rank_top(contribs1, T, 5); top2 = rank_top(contribs2, T, 5);
for qi = 1:numel(QLIST)
    q = QLIST(qi);
    fprintf(fid, '  Q%-3d pe_ibnm_o=%+9.6f (top5 by |.|@T):', q, dPEIBNMO(q));
    for i = 1:numel(top1), fprintf(fid, ' %s=%+8.6f', top1(i).key, top1(i).series(q)); end
    fprintf(fid, '\n  Q%-3d pe_ibhat =%+9.6f (top5 by |.|@T):', q, dPEIBHAT(q));
    for i = 1:numel(top2), fprintf(fid, ' %s=%+8.6f', top2(i).key, top2(i).series(q)); end
    fprintf(fid, '\n');
end

% ---- Taylor-implied long-run gap (joint:2219) ----
phipi = getp('au_taylor_pi_r'); phiu = getp('au_taylor_u_r'); rho = getp('au_taylor_rho');
dPI = gd('AU_PI_GAP'); dU = gd('AU_U_GAP'); dIGAP = gd('AU_I_GAP');
taylor_lr = (phipi .* shiftlag(dPI,0) + phiu .* shiftlag(dU,0)) ./ (1 - rho);
fprintf(fid, '\n==== %s | Taylor-implied long-run gap (φπΔPI+φuΔU)/(1-ρ) vs measured Δ AU_I_GAP\n', label);
for qi = 1:numel(QLIST)
    q = QLIST(qi);
    fprintf(fid, '  Q%-3d | taylor_lr %+9.6f | measured dI_GAP %+9.6f | dPI_GAP %+9.6f | dU_GAP %+9.6f\n', q, taylor_lr(q), dIGAP(q), dPI(q), dU(q));
end

% ---- top-line levels + required value ----
dlogKB = gld('AU_KB_NM'); dlogIBNM = gld('AU_IB_NM'); dELS = gd('AU_ELS_L');
u0path = fetch_var(ctx0, 'AU_UBAR_EFF');
reqv = 100 * (log(1 - (u0path-1)/100) - log(1 - u0path/100));
fprintf(fid, '\n==== %s | top-line levels (%%) and the required value\n', label);
for qi = 1:numel(QLIST)
    q = QLIST(qi);
    fprintf(fid, '  Q%-3d | 100.Δlog KB_NM %+9.6f | 100.Δlog IB_NM %+9.6f | 100.ΔELS %+9.6f | required %+9.6f | excess-over-required(KB) %+9.6f\n', ...
        q, 100*dlogKB(q), 100*dlogIBNM(q), 100*dELS(q), reqv(q), 100*dlogKB(q)-reqv(q));
end

% ---- wedges W_scale, W_RKB, W_PE, W_stock, W_dyn ----
% Per DESIGN_D-KB.md §(1): x - ΔELS = [ecm(scale-1)ΔELS + (ecm.σw - kacc.θkq/uc)ΔRKB + Δpe_o + hatw.Δpe_hat
%                                        - kacc(ΔlogKB - x)] / (ecm+kacc), x = Δlog IB_NM.
% Printed at EACH listed quarter (not only the terminal), so convergence/parking is visible across the run;
% W_dyn is whatever this quarter's actual (x-ΔELS) leaves unexplained by the four structural wedges -- the
% AR lags (L1/L2), growth-neutrality correction and ygap term are all folded into it by construction, which
% is exactly the design's own "UNATTRIBUTABLE if W_dyn+remainder > 30% of the excess" test.
xdev = dlogIBNM;
W_scale = ecm .* (scaleval-1) .* dELS ./ (ecm+kacc);
W_RKB   = (ecm.*sigw - kacc.*theta_kq./uc) .* dRKB ./ (ecm+kacc);
W_PE    = (dPEIBNMO + hatw .* dPEIBHAT) ./ (ecm+kacc);
W_stock = -kacc .* (dlogKB - xdev) ./ (ecm+kacc);
W_dyn   = (xdev - dELS) - (W_scale + W_RKB + W_PE + W_stock);
fprintf(fid, '\n==== %s | wedges of the (x-ΔELS) long-run fixed-point identity (x=Δlog IB_NM; ecm=%.6g kacc=%.6g scale=%.6g)\n', label, ecm, kacc, scaleval);
for qi = 1:numel(QLIST)
    q = QLIST(qi);
    fprintf(fid, '  Q%-3d | x-ΔELS %+9.6f | W_scale %+9.6f | W_RKB %+9.6f | W_PE %+9.6f | W_stock %+9.6f | W_dyn %+9.6f\n', ...
        q, xdev(q)-dELS(q), W_scale(q), W_RKB(q), W_PE(q), W_stock(q), W_dyn(q));
end
end
