% nl6_c1c_controls -- ROW NL6-C1c controls (SPEC_NL6-C.md sec3 C-NL6-1..8; Amendment 2 sec A2.1/A2.2,
% R110/R111). POST-BUILD (apply_NL6C1c.py already applied to auspac), R0 only (the "all regimes" reach
% of C-NL6-6/-7 is left to the phase battery -- disclosed below, not silently narrowed), T=200 for every
% control that needs a "before" reference plus a separate T=400 no-shock arm (A2.2's own instruction) for
% the accounting-only Q400 REPORT. CWD auspac/model. Mirrors nl6_c1b_controls.m's own mechanics.
%
% ⚠ NEEDS A PRE-BUILD REFERENCE for the GE deltas (A2.2), WHICH THIS SCRIPT DOES NOT AND MUST NOT CREATE
% (it can only run AFTER the row is applied). Before applying apply_NL6C1c.py, from auspac/model:
%
%     NL_TAG=NL6C1cpre NL_SNAP=save matlab -batch "nl_baseline_snap"
%
% (nl_baseline_snap.m's own V list needed 'AU_NFA_BAR' added for this row's own ΔNFA_BAR≡0 control --
% NOT part of apply_NL6C1c.py's sentinel-gated auspac edits, since nl_baseline_snap.m is a research/
% script, the SAME class of addition ROW NL6-C1b made to the same file for its own AU_NFA_GDP/AU_TB_GAP/
% AU_S_GAP fields.) This writes research/model_build/programmes/nonlinear_scope_2026-09-26/nl_snap_NL6C1cpre.mat. If that file
% is missing, the GE-delta section below prints the instruction and SKIPS (not a fatal error -- every
% OTHER control in this script still runs and can still fail on its own terms).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl6_c1c_controls: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
addpath(fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26'));   % nl6_seam_stat.m, the single source
global M_ options_ %#ok<NUSED>
T = 200;
out = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl6_c1c_controls.txt');
fid = fopen(out, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl6_c1c_controls | %s | R0 | T=%d | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, pwd);

% ================================================================================================
% CONTROL C-NL6-4 (block-side, RESTATED sec6.1): blocks/financial.mod, CODE LINES ONLY.
% ================================================================================================
finmod = fullfile(root, 'blocks', 'financial.mod');
assert(isfile(finmod), 'nl6_c1c_controls: %s not found', finmod);
srcfin = fileread(finmod);
codelines = regexprep(strsplit(srcfin, newline), '//.*', '');
codefin = strjoin(codelines, newline);
n_she = numel(strfind(codefin, 'AU_SHE_X*(1 - exp(AU_X_GAP))'));
n_yen_blk = numel(strfind(codefin, 'AU_YEN(-1)/AU_YEN'));
n_theta_blk = numel(strfind(codefin, 'AU_NFA_GDP(-1)*au_theta_nfa'));
frep('\nCONTROL C-NL6-4 (block-side, blocks/financial.mod, code lines only, sec6.1 restated):\n');
frep('  ''AU_SHE_X*(1 - exp(AU_X_GAP))'' occurs %d x (expect 1, C1b''s own share)\n', n_she);
frep('  ''AU_YEN(-1)/AU_YEN'' occurs %d x (expect 2, C1c''s own share)\n', n_yen_blk);
frep('  ''AU_NFA_GDP(-1)*au_theta_nfa'' occurs %d x (expect 0, C1c REPLACED this term)\n', n_theta_blk);
okC4blk = (n_she == 1) && (n_yen_blk == 2) && (n_theta_blk == 0);
frep('  C-NL6-4 (block-side): %s\n', string(okC4blk));
if ~okC4blk
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-4 (block-side) FAILED -- see %s', out);
end

% ---- joint-side (whitespace-stripped), sec6.1: "any further joint-side count is taken whitespace-
% stripped, and its pre-build value is printed before the build" (done in apply_NL6C1c.py). Here:
% POST-build. AU_YEN(-1)/AU_YEN is PRINTED ONLY (never asserted absolute, sec6.1's own instruction --
% it was already >=2x pre-C1c via NL5-D1); AU_NFA_GDP(-1)*au_theta_nfa MUST now be 0x in each joint .mod.
frep('\nCONTROL C-NL6-4 (joint-side, whitespace-stripped, POST-build):\n');
okC4joint = true;
for jm = {'consumption_joint.mod', 'consumption_joint_pf.mod', 'consumption_joint_mce.mod'}
    jp = fullfile(root, 'model', jm{1});
    if ~isfile(jp)
        frep('  %s: NOT FOUND -- SKIPPED, said plainly rather than assumed\n', jm{1});
        continue
    end
    jt = fileread(jp);
    jcode = regexprep(jt, '//.*', ''); jcode = regexprep(jcode, '\s+', '');
    n_yen_j = numel(strfind(jcode, regexprep('AU_YEN(-1)/AU_YEN', '\s+', '')));
    n_theta_j = numel(strfind(jcode, regexprep('AU_NFA_GDP(-1)*au_theta_nfa', '\s+', '')));
    frep('  %-28s AU_YEN(-1)/AU_YEN = %d x (printed only) | AU_NFA_GDP(-1)*au_theta_nfa = %d x (expect 0)\n', ...
         jm{1}, n_yen_j, n_theta_j);
    okC4joint = okC4joint && (n_theta_j == 0);
end
frep('  C-NL6-4 (joint-side, theta term gone): %s\n', string(okC4joint));
if ~okC4joint
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-4 (joint-side) FAILED -- AU_NFA_GDP(-1)*au_theta_nfa still present, see %s', out);
end

% ================================================================================================
% CONTROL C-NL6-8 (cold-dbase pilot precondition, checked here as a static text scan): financial.m
% must NEVER read AU_YEN / AU_SHE_X / AU_SHE_M / AU_GOS_M HISTORY (build_sector_layer builds those
% AFTER the blocks). A genuine cold-dbase PILOT is the real test; this is the mechanical pre-check.
% ================================================================================================
finm = fullfile(root, 'blocks', 'financial.m');
srcfinm = fileread(finm);
% ⚠ CONSTRUCTION FIX (orchestrator, 2026-09-27, register 1.-647): the first run scanned COMMENTS too and fired on the apply
% script's own comment line "nothing below reads dbase.AU_YEN ..." (financial.m:904). A comment is not a read. FULL-LINE
% comments and %{ %} blocks are stripped; a trailing comment on a code line is KEPT (over-detection is the safe side).
% NEGATIVE CONTROL: a synthetic real read appended to a text copy must be found.
codefinm = regexprep(srcfinm, '%\{.*?%\}', '', 'dotexceptnewline', 'once');
codefinm = regexprep(codefinm, '(?m)^\s*%[^\n]*$', '');
forbidden = {'dbase.AU_YEN', 'dbase.AU_SHE_X', 'dbase.AU_SHE_M', 'dbase.AU_GOS_M'};
frep('\nCONTROL C-NL6-8 (static text scan of CODE lines, blocks/financial.m; the real test is a cold-dbase PILOT):\n');
okC8 = true;
for k = 1:numel(forbidden)
    hit = contains(codefinm, forbidden{k}); hitall = contains(srcfinm, forbidden{k});
    frep('  %-16s : in code = %s (must be false) | anywhere incl. comments = %s (REPORTED)\n', forbidden{k}, string(hit), string(hitall));
    okC8 = okC8 && ~hit;
end
negsrc = [codefinm newline 'x_c8 = dbase.AU_YEN.data;' newline];
negfire = contains(regexprep(negsrc, '(?m)^\s*%[^\n]*$', ''), 'dbase.AU_YEN');
frep('  C-NL6-8 NEGATIVE CONTROL (a synthetic code read appended) is found : %s (must be true)\n', string(negfire));
okC8 = okC8 && negfire;
frep('  C-NL6-8 (static scan): %s\n', string(okC8));
if ~okC8
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-8 FAILED -- financial.m reads a history this row''s block must never see, see %s', out);
end

% ================================================================================================
% dynare compile, R0 no-shock baseline (T=200).
% ================================================================================================
[~, sha] = system('git hash-object consumption_joint.mod');
frep('\nconsumption_joint.mod %s -- must differ from the record''s pre-row sha (SPEC_NL6-C.md sec2: mod_sha1\n', strtrim(sha));
frep('changes for C1b and C1c, not for C2).\n');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = @(nm) M_.params(find(strcmp(M_.param_names, nm), 1));   % nl6_t0.m's own idiom, unchanged
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = simul_backward_model(initB, T, innov0B);
rs = (lastB+1):(lastB+T);
assert(max(abs(s0.AU_PITAR_DEV(rs).data)) < 1e-12, 'nl6_c1c_controls: AU_PITAR_DEV is not zero on the R0 baseline');

au_pi_ss = P('au_pi_ss'); au_g_y = P('au_g_y'); au_nfa_rho0 = P('au_nfa_rho0'); au_nfa_carry = P('au_nfa_carry');
au_theta_nfa = P('au_theta_nfa'); au_chi_nfa_i = P('au_chi_nfa_i'); au_i_ss = P('au_i_ss'); au_tp_ss = P('au_tp_ss');
n_bgp = au_g_y + au_pi_ss;

% ================================================================================================
% CONTROL C-NL6-1 (joint, RE-CHECKED independently of financial.m's own asserts): au_nfa_rho0 == h7_ero
% (recomputed HERE from the compiled joint parameters, 1e-12); 0 < theta_prime_ss < au_theta_nfa;
% au_g_y == auspac_bgp_rate() (1e-12, joint-level tolerance -- financial.m itself used 1e-15); au_pi_ss ==
% pprod-sourced value -- RE-STATED per A2.4's own finding (financial.m:444 is a text-match list, not a
% read; the true regressor MAY parse before financial.m's own au_pi_ss set, so "before any use" is
% ASSERTED here as "the compiled value equals production's", not as a strict ordering claim).
% ================================================================================================
h7_ero_joint = 1 - au_theta_nfa + au_chi_nfa_i*((au_i_ss + au_tp_ss)/100);
theta_prime_ss = au_nfa_carry*exp(-n_bgp/100) - au_nfa_rho0;
g_bgp_check = auspac_bgp_rate();
c1_ok = abs(au_nfa_rho0 - h7_ero_joint) < 1e-12 && (theta_prime_ss > 0) && (theta_prime_ss < au_theta_nfa) ...
        && abs(au_g_y - g_bgp_check) < 1e-12;
frep('\nCONTROL C-NL6-1 (joint, re-checked):\n');
frep('  au_nfa_rho0 = %.10f | h7_ero (recomputed) = %.10f | |diff| = %.3e (tol 1e-12)\n', au_nfa_rho0, h7_ero_joint, abs(au_nfa_rho0 - h7_ero_joint));
frep('  theta_prime_ss = %.7f  (0 < . < au_theta_nfa=%.7f) : %s\n', theta_prime_ss, au_theta_nfa, string(theta_prime_ss > 0 && theta_prime_ss < au_theta_nfa));
frep('  au_g_y = %.10f | auspac_bgp_rate() = %.10f | |diff| = %.3e (tol 1e-12)\n', au_g_y, g_bgp_check, abs(au_g_y - g_bgp_check));
frep('  au_pi_ss = %.10f (READ, never typed; C-NL6-1''s "before any use" is worded per A2.4: the compiled\n', au_pi_ss);
frep('  value equals production''s, not a strict ordering claim -- financial.m:444 is a text-match list, not a read)\n');
frep('  C-NL6-1: %s\n', string(c1_ok));
if ~c1_ok
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-1 FAILED, see %s', out);
end

% ================================================================================================
% CONTROL C-NL6-2 (joint): au_pi_ss == au_piss_au (the multi-block declaration pattern, prices.mod's
% own copy -- both READ from the SAME production source, pprod('pi_ss_au')).
% ================================================================================================
au_piss_au = P('au_piss_au');
c2_ok = ~isempty(au_piss_au) && abs(au_pi_ss - au_piss_au) < 1e-12;
frep('\nCONTROL C-NL6-2 (joint): au_pi_ss = %.10f | au_piss_au = %.10f | %s\n', au_pi_ss, au_piss_au, string(c2_ok));
if ~c2_ok
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-2 FAILED -- au_pi_ss != au_piss_au, see %s', out);
end

% ================================================================================================
% CONTROL C-NL6-3 (the term is alive on HISTORY): std over history of [YEN(-1)/YEN - exp(-n/100)] > 1e-4.
% Read DIRECTLY from dbase_updated.mat (never from inside financial.m -- C-NL6-8 forbids it there).
% ================================================================================================
dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
yen_h = dbase.AU_YEN.data; yen_h = yen_h(isfinite(yen_h));
ratio_h = yen_h(1:end-1) ./ yen_h(2:end);   % YEN(t-1)/YEN(t), t = 2..end (history convention: index 1 = earliest)
ebar_h = exp(-n_bgp/100);   % PITAR_DEV == 0 on history (fiscal.m:299-303 asserts it; re-used, not re-derived)
c3_std = std(ratio_h - ebar_h);
c3_ok = c3_std > 1e-4;
frep('\nCONTROL C-NL6-3 (the dilution ratio term is alive on history): std[YEN(-1)/YEN - exp(-n/100)] = %.6e (wall 1e-4) : %s\n', ...
     c3_std, string(c3_ok));
if ~c3_ok
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-3 FAILED -- the dilution ratio term is degenerate on history, see %s', out);
end

% ================================================================================================
% CONTROL C-NL6-5 (compiled SS root == au_nfa_rho0, for ANY PITAR_DEV) -- DISCLOSED BEST-EFFORT METHOD.
% The auspac has NO literal Dynare steady state (pf_phase0_probe.m / pf_phase3_probe.m's own finding:
% "There is no steady state to find"), so this control evaluates at a REAL point on the R0 no-shock
% projection (Q100, past any launch transient) with AU_YEN's OWN backward slot manually OVERRIDDEN to
% ratio exp(-n/100) exactly (the spec's own construction), and takes a NUMERICAL (central-difference)
% derivative of the AU_NFA_GDP equation's residual w.r.t. AU_NFA_GDP(-1) via [M_.fname '.dynamic_resid']
% (the p60_nan_probe.m / m1_prestage_probe.m idiom: a stacked [backward; current; forward] vector, each
% M_.endo_nbr long). Precision is therefore NUMERICAL (~1e-6), not the spec's own 1e-12 (an analytic
% Jacobian measurement this script does not attempt) -- REPORTED, not asserted fatally: this is this
% script's OWN construction and could not be validated against a live MATLAB run while writing it.
% ================================================================================================
frep('\nCONTROL C-NL6-5 (compiled SS root, DISCLOSED best-effort numerical method -- see header comment):\n');
try
    n_e = M_.endo_nbr; enames = cellstr(M_.endo_names);
    q_eval = lastB + 100;
    y_now = zeros(n_e,1); y_prev = zeros(n_e,1); y_next = zeros(n_e,1);
    for kk = 1:n_e
        nm = enames{kk};
        if ismember(nm, s0.name)
            y_now(kk)  = s0.(nm)(q_eval:q_eval).data;
            y_prev(kk) = s0.(nm)(q_eval-1:q_eval-1).data;
            y_next(kk) = s0.(nm)(q_eval+1:q_eval+1).data;
        end
    end
    yen_idx = find(strcmp(enames, 'AU_YEN'), 1);
    nfa_idx = find(strcmp(enames, 'AU_NFA_GDP'), 1);
    assert(~isempty(yen_idx) && ~isempty(nfa_idx), 'AU_YEN/AU_NFA_GDP not both in M_.endo_names');
    z = [y_prev; y_now; y_next];
    z(yen_idx) = z(n_e + yen_idx) * exp(-n_bgp/100);   % OVERRIDE: AU_YEN(-1) forced to the ratio exp(-n/100)
    eq_idx = 0;
    for tt = 1:size(M_.equations_tags,1)
        if strcmp(M_.equations_tags{tt,2}, 'name') && strcmp(M_.equations_tags{tt,3}, 'AU_NFA_GDP')
            eq_idx = M_.equations_tags{tt,1};
        end
    end
    assert(eq_idx > 0, 'AU_NFA_GDP equation tag not found in M_.equations_tags');
    xexo = zeros(1, M_.exo_nbr);
    hstep = 1e-6 * max(1, abs(z(n_e + nfa_idx)));
    zp = z; zp(nfa_idx) = zp(nfa_idx) + hstep;
    zm = z; zm(nfa_idx) = zm(nfa_idx) - hstep;
    rp = feval([M_.fname '.dynamic_resid'], zp, xexo, M_.params, zeros(n_e,1));
    rm = feval([M_.fname '.dynamic_resid'], zm, xexo, M_.params, zeros(n_e,1));
    dresid = (rp(eq_idx) - rm(eq_idx)) / (2*hstep);
    coef_measured = -dresid;   % residual = LHS - RHS => d(residual)/d(NFA(-1)) = -d(RHS)/d(NFA(-1))
    c5_diff = abs(coef_measured - au_nfa_rho0);
    c5_ok = c5_diff < 1e-4;   % NUMERICAL tolerance, not the spec's own analytic 1e-12 -- disclosed above
    frep('  evaluation point: Q%d of the R0 no-shock projection (a REAL point, not an abstract fixed point)\n', 100);
    frep('  measured coefficient on AU_NFA_GDP(-1) = %.10f | au_nfa_rho0 = %.10f | |diff| = %.3e (tol 1e-4) : %s\n', ...
         coef_measured, au_nfa_rho0, c5_diff, string(c5_ok));
    if ~c5_ok
        frep('  C-NL6-5 MISS under THIS script''s own construction -- REPORTED, not asserted fatally (best-effort,\n');
        frep('  disclosed method; the principal''s own analytic re-derivation via M_.lead_lag_incidence is authoritative).\n');
    else
        frep('  C-NL6-5: PASS (within this script''s disclosed numerical construction)\n');
    end
catch errC5
    frep('  C-NL6-5 MEASUREMENT THREW: %s -- SKIPPED, said plainly rather than assumed (best-effort construction)\n', errC5.message);
end

% ================================================================================================
% CONTROL C-NL6-6 (the three residuals identically zero, forward projection, R0 ONLY -- "all regimes"
% in the spec's own wording is left to the phase battery, disclosed rather than silently narrowed).
% ================================================================================================
frep('\nCONTROL C-NL6-6 (three residuals identically zero, forward projection, R0 ONLY):\n');
resnames = {'res_AU_TB_GAP', 'res_AU_INC_OUT_GAP', 'res_AU_NFA_GDP'};
okC6 = true;
for k = 1:numel(resnames)
    ii = find(strcmp(exonB, resnames{k}), 1);
    assert(~isempty(ii), 'nl6_c1c_controls: %s not an exogenous of the backward model', resnames{k});
    resfwd = innov0B.data(:, ii);
    maxabs = max(abs(resfwd));
    frep('  max|%s| over Q1-Q%d = %.3e (must be exactly 0)\n', resnames{k}, T, maxabs);
    okC6 = okC6 && (maxabs == 0);
end
frep('  C-NL6-6 (R0): %s -- "all regimes" (HY/MCE) is the phase battery''s own job, NOT tested here\n', string(okC6));
if ~okC6
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-6 FAILED, see %s', out);
end

% ================================================================================================
% CONTROL C-NL6-7 (the NFA_BAR LR row is +0.000000 on a representative shock arm; C-37c is UNCHANGED
% by this row and is INHERITED here, not independently re-derived -- its own law and inputs are untouched).
% ================================================================================================
frep('\nCONTROL C-NL6-7 (NFA_BAR LR row, one representative arm eps_s = res_AU_S_GAP; C-37c inherited):\n');
ii_s = find(strcmp(exonB, 'res_AU_S_GAP'), 1);
assert(~isempty(ii_s), 'nl6_c1c_controls: res_AU_S_GAP not an exogenous of the backward model');
X1 = innov0B.data; X1(1, ii_s) = X1(1, ii_s) + 1.0;   % a one-time unit residual shock, Q1 only
s1_arm = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
lr_nfabar = s1_arm.AU_NFA_BAR(rs(end):rs(end)).data - s0.AU_NFA_BAR(rs(end):rs(end)).data;
c7_ok = (lr_nfabar == 0);
frep('  LR (Q%d, shock minus baseline) of AU_NFA_BAR = %+.6f (must be exactly 0) : %s\n', T, lr_nfabar, string(c7_ok));
frep('  C-37c (history NFA gap == 0, financial.m''s own assertion): UNTOUCHED by this row, INHERITED here,\n');
frep('  not independently re-derived (its own law and inputs, NFA_BAR''s recursion, are not edited by C1c).\n');
frep('  C-NL6-7: %s\n', string(c7_ok));
if ~c7_ok
    fclose(fid);
    error('nl6_c1c_controls: CONTROL C-NL6-7 FAILED -- AU_NFA_BAR moved under a shock, see %s', out);
end

% ================================================================================================
% Shat_post (A2.1/A2.2, R111): clause 3.4/3.5 restated as "|Shat_post| > b = STOP". Also try to read
% nl6_t0.txt's OWN printed Shat for a disclosure-only delta (not fatal if missing/stale).
% ================================================================================================
frep('\nShat_post (A2.1, via nl6_seam_stat.m, the SINGLE SOURCE nl6_t0.m also calls):\n');
YEN_hist10 = s0.AU_YEN((lastB-9):lastB).data;
dlogYEN_hist = 100*diff(log(YEN_hist10));
YEN0 = s0.AU_YEN(lastB:lastB).data; YENf = [YEN0; s0.AU_YEN(rs).data];
dlogYEN = 100*diff(log(YENf));
dvec_pct = [dlogYEN_hist(end), dlogYEN(1:10)'];
[Shat_post, FCpost, ~, dpost, Epost, sipost] = nl6_seam_stat(dvec_pct, n_bgp); %#ok<ASGLU>
frep('  Shat_post = %.6f | FC(2)=%.6f FC(3)=%.6f | STOP fires = %s | FC VALID = %s\n', ...
     Shat_post, sipost.FC2, sipost.FC3, string(sipost.stop), string(sipost.valid));
t0path = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl6_t0.txt');
if isfile(t0path)
    t0txt = fileread(t0path);
    m = regexp(t0txt, 'Shat = E\(8\) - M\(8\) = ([\-0-9.]+)', 'tokens', 'once');
    if ~isempty(m)
        Shat_T0 = str2double(m{1});
        frep('  Shat_T0 (read from nl6_t0.txt) = %.6f | |Shat_post - Shat_T0| = %.6f (prediction: <= 0.02, [I], disclosure only)\n', ...
             Shat_T0, abs(Shat_post - Shat_T0));
    else
        frep('  nl6_t0.txt found but the Shat line did not match the expected pattern -- SKIPPED, said plainly rather than assumed\n');
    end
else
    frep('  nl6_t0.txt not found at %s -- Shat_T0 comparison SKIPPED (disclosure only, not fatal)\n', t0path);
end
assert(~sipost.stop, 'nl6_c1c_controls: Shat_post STOP line FIRED (|Shat_post| > 0.5) -- SPEC_NL6-C.md sec4.5''s restated clause, STOP, do not proceed');

% ================================================================================================
% A2.2 G(t) ACCOUNTING -- self-contained (no "before" reference needed): G_0 = 0, G_t = au_nfa_rho0*
% G_{t-1} + au_nfa_carry*(D_t - ebar_t)*NFA_{t-1}, D_t = YEN(t-1)/YEN(t), ebar_t = exp(-n/100) (PITAR_DEV
% == 0 on R0). Reported at Q8, peak within Q12-Q40, Q100, Q200 (T=200 run); Q400 from a SEPARATE T=400
% no-shock arm below (A2.2's own instruction: "REPORTS Q400", accounting only, no GE delta).
% ================================================================================================
frep('\nA2.2 G(t) ACCOUNTING (self-contained, T=200 run):\n');
NFA_path = [s0.AU_NFA_GDP(lastB:lastB).data; s0.AU_NFA_GDP(rs).data];   % index 1 = launch (t=0), 2..T+1 = t=1..T
D_path = YENf(1:end-1) ./ YENf(2:end);   % D_t = YEN(t-1)/YEN(t), t = 1..T
ebar = exp(-n_bgp/100);
Gt = zeros(T,1); Gprev = 0;
for t = 1:T
    Gt(t) = au_nfa_rho0*Gprev + au_nfa_carry*(D_path(t) - ebar)*NFA_path(t);   % NFA_path(t) = NFA_{t-1}
    Gprev = Gt(t);
end
[peakG, peakQ] = max(Gt(12:40)); peakQ = peakQ + 11;
frep('  G(Q8) = %+.4f pp | peak = %+.4f pp at Q%d (within Q12-Q40) | G(Q100) = %+.4f pp | G(Q200) = %+.4f pp\n', ...
     Gt(8), peakG, peakQ, Gt(100), Gt(200));
frep('  Predicted (A2.2, disclosure only): Q8 in [1.6,2.6]; peak in [1.8,3.0] within Q12-Q40; Q200 in [1.0,2.0]\n');

% ================================================================================================
% GE DELTAS vs the pre-build reference nl_snap_NL6C1cpre.mat (A2.2): ΔNFA, ΔS_GAP, ΔYER, ΔU_GAP,
% ΔNFA_BAR (control, must be EXACTLY 0). SKIPS (does not fail the whole script) if the reference is
% absent, printing the exact command to build it -- nl6_c1b_controls.m's own precedent.
% ================================================================================================
frep('\nGE DELTAS (T=200, no-shock, vs nl_snap_NL6C1cpre.mat -- A2.2):\n');
ref = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl_snap_NL6C1cpre.mat');
if ~isfile(ref)
    frep('  PRE-BUILD REFERENCE NOT FOUND at %s\n', ref);
    frep('  This script CANNOT invent a "before" state after the row has landed. Before applying\n');
    frep('  apply_NL6C1c.py, from auspac/model, run:\n');
    frep('      NL_TAG=NL6C1cpre NL_SNAP=save matlab -batch "nl_baseline_snap"\n');
    frep('  (nl_baseline_snap.m''s V list needs ''AU_NFA_BAR'' added for this row''s own ΔNFA_BAR≡0 control.)\n');
    frep('  Re-run this script once that file exists. SKIPPING the GE-delta section only.\n');
    fprintf('nl6_c1c_controls: pre-build reference missing -- see %s for the exact command\n', out);
else
    Rref = load(ref); Rs = Rref.S;
    needed = {'AU_YER', 'AU_U_GAP', 'AU_NFA_GDP', 'AU_S_GAP', 'AU_NFA_BAR'};
    okv = true;
    Sn = struct();
    for k = 1:numel(needed)
        if ~isfield(Rs, needed{k})
            frep('  reference is missing field %s -- was it saved BEFORE nl_baseline_snap.m''s V list was\n', needed{k});
            frep('  extended (ROW NL6-C1c: ''AU_NFA_BAR'')? Re-save it and re-run. SKIPPING.\n');
            okv = false;
        else
            Sn.(needed{k}) = s0.(needed{k})(rs).data;
        end
    end
    if okv
        dYER = 100*(log(Sn.AU_YER) - log(Rs.AU_YER));
        dU = Sn.AU_U_GAP - Rs.AU_U_GAP;
        dNFA = Sn.AU_NFA_GDP - Rs.AU_NFA_GDP;
        dS = Sn.AU_S_GAP - Rs.AU_S_GAP;
        dNFABAR = Sn.AU_NFA_BAR - Rs.AU_NFA_BAR;
        [mY, iY] = max(abs(dYER)); [mU, iU] = max(abs(dU)); [mN, iN] = max(abs(dNFA)); [mS, iS] = max(abs(dS)); [mB, iB] = max(abs(dNFABAR));
        frep('  max|Delta YER|     = %.6f %% at Q%d\n', mY, iY);
        frep('  max|Delta U_GAP|   = %.6f pp at Q%d\n', mU, iU);
        frep('  max|Delta NFA|     = %+.6f pp at Q%d (peak Q8-Q20) | at Q200 = %+.6f pp\n', mN, iN, dNFA(end));
        frep('  max|Delta S_GAP|   = %.6f %% at Q%d\n', mS, iS);
        frep('  max|Delta NFA_BAR| = %.6e pp at Q%d (CONTROL: must be EXACTLY 0)\n', mB, iB);
        frep('  ΔNFA/G(Q%d) ratio (GE vs accounting, MEASURED not predicted) = %.4f\n', iN, dNFA(iN)/max(Gt(iN), eps));
        okNFABAR = (mB == 0);
        frep('  ΔNFA_BAR ≡ 0 control: %s\n', string(okNFABAR));
        if ~okNFABAR
            frep('  MISS -- ΔNFA_BAR is NOT exactly zero; AU_NFA_BAR''s law is untouched by this row, so this is\n');
            frep('  reported for the principal to adjudicate (Section 4''s kill clauses), not reverted here.\n');
        end
    end
end

% ================================================================================================
% T=400 NO-SHOCK ARM (A2.2: "REPORTS Q400", accounting only -- no GE delta, no reference needed).
% ================================================================================================
frep('\nT=400 NO-SHOCK ARM (A2.2, accounting G(Q400) only -- no pre-build reference exists at T=400):\n');
T400 = 400;
[initB4, innov0B4, exonB4, lastB4] = auspac_baseline(T400); %#ok<ASGLU>
s04 = simul_backward_model(initB4, T400, innov0B4);
rs4 = (lastB4+1):(lastB4+T400);
NFA_path4 = [s04.AU_NFA_GDP(lastB4:lastB4).data; s04.AU_NFA_GDP(rs4).data];
YEN04 = s04.AU_YEN(lastB4:lastB4).data; YENf4 = [YEN04; s04.AU_YEN(rs4).data];
D_path4 = YENf4(1:end-1) ./ YENf4(2:end);
Gt4 = zeros(T400,1); Gprev4 = 0;
for t = 1:T400
    Gt4(t) = au_nfa_rho0*Gprev4 + au_nfa_carry*(D_path4(t) - ebar)*NFA_path4(t);
    Gprev4 = Gt4(t);
end
frep('  G(Q400) = %+.4f pp (REPORTED; SPEC_NL6-C.md sec2''s own "Q200 gap NOT closed" finding, A2.2)\n', Gt4(400));

frep('\nNL6 C1c CONTROLS: DONE\n');
fclose(fid);
fprintf('nl6_c1c_controls -> %s\n', out);
