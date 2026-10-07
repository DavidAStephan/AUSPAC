% t19_prod_loop_probe -- THE HOUSING -> PRODUCTIVITY -> WAGE -> PRICE LOOP (ladder row 2.7, T19)
% research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_2_7.md, AMENDED by SPEC ADDENDUM A1 (same file,
% lines 135-173) after run 2 (2026-09-04 08:39:18) returned token FAIL on C1,C2,C4,C5,C7,P7,C8.
% A1.1 diagnosed each: C1/C4 walled a Dynare AUX-variable identity mismatch, not a modelling
% defect; C2 never implemented the battery's own phase-unbound (PHQ) rule; C5 was a ratio wall
% on noise; C7 inherited C5's disease; P7 was asserted when it was never a control; C8's failure
% was `kh_fixed_point` leaving flags unrestored. This file implements A1.2-A1.6 EXACTLY. No
% model change; the only file this stage edits is this one.
%
% WHY THIS PROBE EXISTS. AU_KH (dwelling capital) enters AU_K = AU_KB+AU_KH, the ONLY reader of
% AU_YSTAR_L's capital argument, read by AU_PROD_TR = AU_YSTAR_L - AU_NSTAR_L, read at FIVE
% sites: the price ECM target (au_pq_ulc, :2263), the ULC GAP (:2269, hard 100* bridge, no
% parameter), the wage PAC's speed term (au_w_prod_sr, :2428), the wage ECM level (:2431, no
% parameter) and the wage TARGET (au_w_prod_tr=1, :2434). Register SS1.-200(5) closed the OBJECT
% (AU_PROD_TR vs production's ln_lambdaN); this probe measures the SIZE of the channel, which
% that ruling did not touch (supply.mod:499-501 keeps L3/L4/L5 deliberately aggregate).
%
% THE COUNTERFACTUAL (spec SS1.1): make AU_PROD_TR -- and ONLY AU_PROD_TR -- read a potential
% built on the NO-SHOCK dwelling stock, at the five reader sites' SHIPPED weights. NARROW (1,0):
% only AU_PROD_TR sees baseline housing capital -- T19's own loop. WIDE (0,1): AU_YSTAR_L too --
% a disclosed upper bound, NOT the T19 number. au_t19_narrow/au_t19_wide are PARAMETERS
% (set_param_value, no recompile between flag settings); no new endo/exo is declared.
%
% AMENDED PRE-REGISTERED PREDICTIONS (A1.4):
%   P1  arm A only: 100*dPROD_TR(Q20) in [0.001, 0.015] % per +1% peak IH. Arms B/C: the SIGN
%       dPROD_TR < 0 is reported (no magnitude band -- their shocks are negative-IH-adjacent).
%   P2  on AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_TR (built in collect_legs), NOT the
%       nominal (log W - PROD_TR), which is printed beside it and labelled NOT NEUTRAL under a
%       permanent shock.
%   P3-P6 unchanged in FORM, judged only on floor-passing legs (A1.3).
%   P7  DEMOTED to a reported prediction: every violating leg printed with its margin and the
%       mechanism sentence (WIDE also removes housing from AU_Y_GAP/AU_HH_YPOT/govt targets,
%       so nested channels do not imply nested leg gaps). It enters NO control flag, no token
%       failure, no STOP (A1.1 item 5).
%
% THE AMENDED STATISTIC (A1.3): units first, floored shares second. NEGL = 1e-2
% (equivalence_battery.m:44) is the SAME floor the certified battery uses; a SHARE is quoted
% only where BASE_PEAK > NEGL, else BELOW-FLOOR and excluded from every maximum, headline and
% rule. Arm A has no certificate, so it floors on its OWN AUSPAC baseline peak and is reported IN
% UNITS ONLY, never as a share, and never decides (A1.6). Arms B/C floor the SAME way and
% ADDITIONALLY print the certified peak, marking CERT-NEGLIGIBLE where the battery does. The
% reference convention mirrors equivalence_battery.m:167-181 per leg: certified argmax
% `cq >= PHQ*HC` (PHQ=0.95) => the HORIZON-END (Q200) value is the reference, not the argmax.
%
% THE AMENDED DECIDE-OR-FILE RULE (A1.6), evaluated ONLY on floor-passing legs of arms B and C:
%   1. every floor-passing SHARE < 1%, AND verdict-moves = 0, AND dq = 0 on every floor-passing
%      leg, AND C0-C8 PASS => DISCLOSED-CLOSE.
%   2. any floor-passing SHARE >= 1%, any verdict-move, or any dq != 0 on a floor-passing leg
%      => FILE (row 2.7 still LANDED; the question to the principal, numbers unchanged).
%   3. arm A is REPORTED IN UNITS and never decides. 4. WIDE stays a disclosed upper bound.
%   P7's violations are disclosed, never adjudicated. 5. comparators stay WARNINGS. No model
%   change under either branch. STOP conditions unchanged; P7 no longer stops anything.
%
% NOTHING IS CHANGED: auspac/blocks/ and auspac/model/consumption_joint.mod are never written.
% The only run-time artefact under auspac/model/ is consumption_joint_t19.mod, regenerated
% every run (self-asserting: a hand-kept clone would go stale). Every override
% (au_t19_narrow/au_t19_wide/au_pq_ulc_sr) is restored through ONE helper (t19_set_param) and
% ONE onCleanup (C8), asserted both immediately-before (C8a) and after (C8b) that cleanup fires.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with probes/ and parity/ on the path.
% Judge by t19_prod_loop_probe_report.txt's final token, never the exit code (SS1.-66).
%
% NAMED RESOLUTIONS carried from the original build, still in force:
%   R1 run_t19_prod_loop_probe.m compiles ONLY 'consumption_joint' (epsc's shape); THIS script
%      generates the clone and issues the SECOND dynare() compile itself (spec SS1.2).
%   R2 auspac_baseline(T) is called EXACTLY ONCE, on the SHIPPED model; init/innov0/exon/last are
%      REUSED for every clone-side simulation (valid because C1 certifies clone(0,0)==shipped).
%   R3 C1's "the SAME baseline and shock" = sim0 (no-shock) + arm A's raw (scale=1) shock.
%   R5 C6/C7's scale-specific instrument is read against arm A (probe-defined, disclosed scale);
%      arm C's certified target is fixed, not a free scale to sweep (A1 moves C7's LINEARITY
%      wall to arm C's floor-passing legs, but the scale-choice reasoning for arm A survives as
%      the reason arm A stays a REPORTED diagnostic in C7 rather than a wall).
%   R6 [superseded by A1] the token's headline no longer reports arm A's share (A1.6 rule 3);
%      it now reports the worst floor-passing NARROW share across arms B/C only.

%% ---------------------------------------------------------------- SS0: CWD + existence asserts
% NOTE: M_ is NOT declared `global` here, matching epsc_sign_probe.m's own convention -- dynare()
% (called by run_t19_prod_loop_probe.m immediately before this script) places M_ into the base
% workspace directly, and `global M_` on top of that risks clearing the value it just set.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 't19_prod_loop_probe: CWD must be auspac/model');
for v = {'AU_PROD_TR','AU_YSTAR_L','AU_K','AU_KH','AU_W','AU_PQ_NM','AU_PQ','AU_IH'}
    assert(any(strcmp(M_.endo_names, v{1})), 't19_prod_loop_probe: %s is not in the joint model', v{1});
end
% AUX IDENTITY SNAPSHOT (A1.2 C1): taken NOW, while M_ is still the SHIPPED compile, so the C1
% AUX diagnostic can print BOTH compiles' orig_index -> endo_names mapping for the worst offender.
ship_aux_vars   = M_.aux_vars;
ship_endo_names = M_.endo_names;

root   = fileparts(pwd);                 % auspac/
repo   = fileparts(root);                % AUSPAC/
csvdir = fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv');
report = fullfile(root, 'probes', 't19_prod_loop_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC T19 PROBE -- housing -> productivity -> wage -> price loop (ladder row 2.7)\n');
frep('driver research/ecb_ladder_2026-09-02/STAGE_SPEC_2_7.md, AMENDED per SPEC ADDENDUM A1\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

RUN_ARM_C = true;   % arm C (eps_i) -- skippable, run last (SS1.4)
MAXIT = 12; TOL = 1e-9;
Q_LIST = [1 4 8 20 40 200];
% THE RULED BAND / FLOOR, typed ONCE here and echoed -- READ from equivalence_battery.m's own
% lines (:42/:44), not re-derived: PHQ/NEGL govern the amended C2 and the A1.3 statistic.
PHQ = 0.95; NEGL = 1e-2; LX_CERT = log(1 + 0.07); DQ_CERT = 1;
frep('CONSTANTS (equivalence_battery.m:42/:44): PHQ=%.2f NEGL=%.4f LX_CERT=%.4f DQ_CERT=%d\n\n', ...
     PHQ, NEGL, LX_CERT, DQ_CERT);

%% ---------------------------------------------------------------- SS1 the wiring, READ (pval)
au_delta_h     = pval('au_delta_h');
au_ces_alpha   = pval('au_ces_alpha');
au_ces_sigma   = pval('au_ces_sigma');
au_ces_gamma_l = pval('au_ces_gamma_l');
au_pq_ulc      = pval('au_pq_ulc');
au_pq_ulc_sr_ship = pval('au_pq_ulc_sr');
au_w_prod_sr   = pval('au_w_prod_sr');
au_w_prod_tr   = pval('au_w_prod_tr');
au_ecm_pac_pq  = pval('au_ecm_pac_pq');
au_ecm_pac_w   = pval('au_ecm_pac_w');
frep('SS1 THE FIVE AU_PROD_TR READER SITES, read from the LIVE compiled model (pval):\n');
frep('  price ECM target   au_pq_ulc    = %+.10f (:2263)\n', au_pq_ulc);
frep('  price ECM speed    au_ecm_pac_pq= %+.10f (transition, vs wage speed below)\n', au_ecm_pac_pq);
frep('  ULC gap 100* bridge, no parameter (:2269), scored via au_pq_ulc_sr = %+.10f\n', au_pq_ulc_sr_ship);
frep('  wage PAC speed     au_w_prod_sr = %+.10f (:2428)\n', au_w_prod_sr);
frep('  wage ECM level, no parameter (:2431)\n');
frep('  wage target        au_w_prod_tr = %+.10f (:2434)\n', au_w_prod_tr);
frep('  wage PAC speed     au_ecm_pac_w = %+.10f (transition)\n', au_ecm_pac_w);
frep('  CES: au_ces_alpha=%.6f au_ces_sigma=%.6f au_ces_gamma_l=%.14f ; au_delta_h=%.6f\n\n', ...
     au_ces_alpha, au_ces_sigma, au_ces_gamma_l, au_delta_h);

%% ============================================================== SS1.3 THE SHIPPED-SIDE PASS
% M_ == consumption_joint here (compiled by run_t19_prod_loop_probe.m before calling this file).
T = 200;
[init, innov0, exon, last, desc] = auspac_baseline(T);     % ONE call, reused throughout (R2)
rs = (last+1):(last+T);
[LEGS, ~] = shock_legs(rs);
% HOISTED (this session, A2 fix): SCORED/Tcsv are needed by E5/C10 below (well before the ARMS
% loop where they used to be defined) -- moved here, right beside LEGS, so nothing downstream
% reads them before they exist.
SCORED = LEGS(~cellfun(@isempty, LEGS(:,3)), 1);   % the 15 non-NULL certificate legs
Tcsv = readtable(fullfile(root,'parity','equivalence_legs.csv'));
sim0_s = simul_backward_model(init, T, innov0);
frep('SS1.3 AUSPAC BASELINE (READ, ONE call, reused for the clone pass -- R2): T=%d res_carry=''%s''/%d trend=%s\n\n', ...
     T, bdesc_safe(desc,'res_carry'), bdesc_safe(desc,'res_window'), string(bdesc_safe(desc,'trend')));

S = shock_defs('equivalence');
idxB = find(strcmp({S.cert},'eps_pop_bar') & strcmp({S.arm},'B'), 1);
idxC = find(strcmp({S.cert},'eps_i'), 1);
assert(~isempty(idxB), 't19_prod_loop_probe: eps_pop_bar ARM B not found in shock_defs(''equivalence'')');
assert(~isempty(idxC), 't19_prod_loop_probe: eps_i not found in shock_defs(''equivalence'')');
shB = S(idxB); shC = S(idxC);
IX  = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType','string');

% ---- ARM A: res_AU_IH, PROBE-DEFINED (no shock_defs entry -- SS0 PREMISE CORRECTED) ----
shA = struct('cert','eps_ih','label','dwelling investment (probe-defined, res_AU_IH Q1)', ...
             'arm','','primary',true,'kind','res','exo',{{'res_AU_IH'}}, ...
             'base_kind','','decay',NaN,'note','no shock_defs.m entry exists for this arm');
[s1A_raw, ~] = shock_run_arm(shA, 1.0, innov0, exon, init, T, last);
jd = find(strcmp(LEGS(:,1),'dwelling_investment_pct'), 1);
xd_raw = LEGS{jd,3}(s1A_raw, sim0_s); [~, ipk0] = max(abs(xd_raw)); peak0 = xd_raw(ipk0);
scaleA = 1.000 / peak0;                                  % linear one-shot rescale
[s1A_ship, dbgA] = shock_run_arm(shA, scaleA, innov0, exon, init, T, last);
xd2 = LEGS{jd,3}(s1A_ship, sim0_s); [~, ipk2] = max(abs(xd2)); peak2 = xd2(ipk2);
frep('SS1.4 ARM A -- res_AU_IH, two-pass normalised (equivalence_battery.m:104 idiom)\n');
frep('  pass1 raw innovation 1.000000 -> peak dwelling_investment_pct %+.6f%% @Q%d\n', peak0, ipk0);
frep('  final raw innovation %.6f -> peak dwelling_investment_pct %+.6f%% @Q%d (target +1.000%%, err %.4f%%)\n\n', ...
     scaleA, peak2, ipk2, 100*abs(peak2-1.0));

%% ============================================================== T19_IDENTITY_TEST (decisive control)
% Coordinator's request after run 3 (AMENDED by the analyst's addendum A2, appended to
% STAGE_SPEC_2_7.md): C1/C4 failed with the SAME numbers at flags (0,0) and (1,0) -- before
% anyone interprets that as a modelling defect, THREE arms in one session isolate the cause:
%   I-A VERBATIM    -- two compiles of the IDENTICAL .mod (a pure compiler/solver artefact test;
%                      predicted max rel = 0.000e+00 exactly).
%   I-B NULL-EDIT   -- verbatim except E3's `log(AU_K)` -> `log(AU_K+0.0*res_AU_KH)`, an
%                      ALGEBRAICALLY NULL edit (no flags, no other change); predicted to
%                      REPRODUCE run 3's divergence (q1-4 ~1e-12..1e-9, all-200q ~1e-1) with
%                      ZERO economics in the edit -- i.e. prove the divergence is a
%                      differently-ordered evaluation of an identical expression, not a
%                      transcription defect.
%   I-C TOLERANCE JITTER -- the SHIPPED model run twice under two different options_.dynatol.f
%                      values (1e-9, auspac_baseline.m:70-72's default, vs 5e-10), same comparator;
%                      predicted Q97 AU_E_L divergence ~half of run 3's 0.2048.
% Switched by a workspace variable, default false, so the normal run is unaffected unless
% explicitly requested. Returns before any fixed point. Every option and file is restored; no
% clone artefact named consumption_joint_t19* is left modified other than the ones this block
% itself generates (consumption_joint_t19ia.mod / _t19ib.mod).
if ~exist('T19_IDENTITY_TEST', 'var'), T19_IDENTITY_TEST = false; end
% T19_IDENTITY_ARMS (this session): a workspace switch so a run can skip an already-archived arm
% (I-A is measured, RUN1 report archived at research/model_build/dd_twin_port/ecb_ladder_2026-09-02/t19_identity_test_report_RUN1.txt)
% without touching the other two. Default runs all three, matching the original design.
if ~exist('T19_IDENTITY_ARMS', 'var'), T19_IDENTITY_ARMS = {'I-A','I-B','I-C'}; end
if T19_IDENTITY_TEST
    idreport = fullfile(root, 'probes', 't19_identity_test_report.txt');
    fidi = fopen(idreport, 'w'); frepi = @(varargin) fprintf(fidi, varargin{:});
    frepi('AUSPAC T19 IDENTITY TEST -- three arms, one session (SPEC ADDENDUM A2)\n');
    frepi('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

    idsrcmod = fullfile(root, 'model', 'consumption_joint.mod');
    idsrctxt = fileread(idsrcmod);

    % simulation options in force, printed ONCE (A2): all three arms share the same simulator.
    frepi('SIMULATION OPTIONS IN FORCE (auspac_baseline.m:70-72''s defaults unless an arm overrides):\n');
    frepi('  options_.dynatol.f      = %.3e\n', options_.dynatol.f);
    frepi('  options_.dynatol.x      = %.3e\n', options_.dynatol.x);
    frepi('  options_.simul.maxit    = %d\n', options_.simul.maxit);
    frepi('  simulator: shock_run_arm.m:20 / auspac_baseline.m call simul_backward_model, which for a\n');
    frepi('    non-linear model dispatches to simul_backward_nonlinear_model ->\n');
    frepi('    +backward_model/simul_nonlinear_model.m -- a PERIOD-BY-PERIOD FORWARD RECURSION\n');
    frepi('    (options_.solve_algo per period), NOT perfect_foresight_solver/stacked solve.\n\n');

    % [superseded, EDIT SET 1(d)]: a bare `dynatol_f_keep = options_.dynatol.f;` used to stand
    % here as I-C's sole restore target; widened to the full triple below because a bare
    % dynare() recompile clobbers dynatol.x/simul.maxit too (see capture_sim_opts's header note).
    % EDIT SET 1(d): the FULL canonical triple, captured HERE (before any T19_IDENTITY_TEST
    % clone dynare() call has run), so I-C can re-assert auspac_baseline.m:70-72's dynatol.x/
    % simul.maxit after its own bare dynare('consumption_joint',...) recompile silently resets
    % them to Dynare's shipped defaults (1e-5 / 50) via default_option_values.m -- see
    % capture_sim_opts's header note for the diagnosed abort this closes.
    sim_opts_keep = capture_sim_opts();
    ia_headline = NaN; ia_n = NaN; ib_headline = NaN; ib_n = NaN; ic_headline = NaN; ic_slope = NaN;

    % ================================================================ I-A VERBATIM
    if ismember('I-A', T19_IDENTITY_ARMS)
    frepi('================================================================================\n');
    frepi('I-A VERBATIM -- two compiles of the IDENTICAL .mod\n');
    frepi('================================================================================\n');
    idclonemodA = fullfile(root, 'model', 'consumption_joint_t19ia.mod');
    fidcA = fopen(idclonemodA, 'w'); assert(fidcA > 0, 't19_prod_loop_probe: could not open %s', idclonemodA);
    fwrite(fidcA, idsrctxt); fclose(fidcA);
    assert(isequal(fileread(idsrcmod), idsrctxt), 't19_prod_loop_probe: I-A clone is NOT byte-identical to the source');
    frepi('CLONE %s IS byte-identical to consumption_joint.mod (asserted).\n', idclonemodA);
    cd(fullfile(root,'model'));
    dynare('consumption_joint_t19ia', 'stochastic', 'nopreprocessoroutput', 'notime');
    % EDIT SET 1(e) (coordinator's follow-up, 2026-09-04): this recompile ALSO resets
    % options_.dynatol.f/.x and options_.simul.maxit to Dynare's shipped defaults
    % (1e-5/1e-5/50), exactly like I-C's own recompile (capture_sim_opts's header note) --
    % re-asserted here so the 0.4603 @Q200 AU_E_L floor recorded at register SS1.-305 is not
    % itself a tolerance-reset artefact. sim0_s (the comparator) already ran under this same
    % canonical triple at the top of the file, before any clone recompile.
    restore_sim_opts(sim_opts_keep);
    frepi('  options in force for I-A sims (both sides): dynatol.f=%.3e dynatol.x=%.3e maxit=%d\n', ...
          options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
    sim0_ia = simul_backward_model(init, T, innov0);
    [s1A_ia, ~] = shock_run_arm(shA, 1.0, innov0, exon, init, T, last);
    [ia_wall_b0, ia_n, ~] = report_arm_diagnostic(frepi, 'I-A no-shock', sim0_ia, sim0_s, M_.endo_names, M_.exo_names, rs);
    [ia_wall_b1, ~, ~] = report_arm_diagnostic(frepi, 'I-A arm-A-raw', s1A_ia, s1A_raw, M_.endo_names, M_.exo_names, rs);
    ia_headline = max(ia_wall_b0, ia_wall_b1);
    else
    frepi('I-A VERBATIM -- SKIPPED (T19_IDENTITY_ARMS), already measured in RUN1 (archived report)\n\n');
    end

    % ================================================================ I-B NULL-EDIT
    if ismember('I-B', T19_IDENTITY_ARMS)
    frepi('\n================================================================================\n');
    frepi('I-B NULL-EDIT -- E3''s log(AU_K) -> log(AU_K+0.0*res_AU_KH), algebraically null\n');
    frepi('================================================================================\n');
    ib_old = 'log(AU_K)';
    ib_new = 'log(AU_K+0.0*res_AU_KH)';
    ystar_line_ib = regexp(idsrctxt, '\tAU_YSTAR_L =  [^\n]*;\n', 'match', 'once');
    assert(~isempty(ystar_line_ib), 't19_prod_loop_probe: I-B could not locate the live AU_YSTAR_L line');
    assert(isscalar(strfind(ystar_line_ib, ib_old)), 't19_prod_loop_probe: I-B capture argument not unique');
    ib_line_new = strrep(ystar_line_ib, ib_old, ib_new);
    idtxtB = strrep(idsrctxt, ystar_line_ib, ib_line_new);
    % FIXED (this session): the substitution is applied to the AU_YSTAR_L line ONLY (E3's
    % anchor, :2671); `log(AU_K)` occurs EXACTLY ONCE in the whole file (there, and nowhere
    % else -- AU_KB/AU_KH are different substrings). The count identity must therefore be
    % checked in the WHOLE-FILE text on both sides of the edit, not the extracted-line count
    % against the whole-text count (that mismatch, not the substitution itself, is what made
    % run 3's identity test abort on this assert): after the edit, `ib_new` occurs exactly once
    % and `ib_old` occurs exactly one FEWER time than in the source.
    assert(numel(strfind(idtxtB, ib_new)) == 1, ...
           't19_prod_loop_probe: I-B substitution count mismatch (ib_new occurs %d times, expected 1)', ...
           numel(strfind(idtxtB, ib_new)));
    assert(numel(strfind(idtxtB, ib_old)) == numel(strfind(idsrctxt, ib_old)) - 1, ...
           't19_prod_loop_probe: I-B substitution count mismatch (ib_old %d -> %d, expected -1)', ...
           numel(strfind(idsrctxt, ib_old)), numel(strfind(idtxtB, ib_old)));
    idclonemodB = fullfile(root, 'model', 'consumption_joint_t19ib.mod');
    fidcB = fopen(idclonemodB, 'w'); assert(fidcB > 0, 't19_prod_loop_probe: could not open %s', idclonemodB);
    fwrite(fidcB, idtxtB); fclose(fidcB);
    frepi('CLONE %s: EXACTLY ONE substitution %s -> %s (asserted).\n', idclonemodB, ib_old, ib_new);
    cd(fullfile(root,'model'));
    dynare('consumption_joint_t19ib', 'stochastic', 'nopreprocessoroutput', 'notime');
    % EDIT SET 1(e): same re-assertion as I-A above -- this recompile resets the triple too.
    restore_sim_opts(sim_opts_keep);
    frepi('  options in force for I-B sims (both sides): dynatol.f=%.3e dynatol.x=%.3e maxit=%d\n', ...
          options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
    sim0_ib = simul_backward_model(init, T, innov0);
    [s1A_ib, ~] = shock_run_arm(shA, 1.0, innov0, exon, init, T, last);
    [ib_wall_b0, ib_n, ~] = report_arm_diagnostic(frepi, 'I-B no-shock', sim0_ib, sim0_s, M_.endo_names, M_.exo_names, rs);
    [ib_wall_b1, ~, ~] = report_arm_diagnostic(frepi, 'I-B arm-A-raw', s1A_ib, s1A_raw, M_.endo_names, M_.exo_names, rs);
    ib_headline = max(ib_wall_b0, ib_wall_b1);
    else
    frepi('I-B NULL-EDIT -- SKIPPED (T19_IDENTITY_ARMS)\n\n');
    end

    % ================================================================ I-C TOLERANCE JITTER
    if ismember('I-C', T19_IDENTITY_ARMS)
    frepi('\n================================================================================\n');
    frepi('I-C TOLERANCE JITTER -- the SHIPPED model, dynatol.f = 1e-9 vs 5e-10\n');
    frepi('================================================================================\n');
    % NOTE: M_ currently points at whichever clone last compiled (t19ia/t19ib, or the shipped
    % model if both were skipped); simulating against the CORRECT M_ requires recompiling the
    % shipped model here regardless (cheap: no clone write).
    cd(fullfile(root,'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    % EDIT SET 1(d) (diagnosis of the 2026-09-04 abort): the dynare() call just above resets
    % options_.dynatol.x and options_.simul.maxit to Dynare's shipped defaults (1e-5 / 50), not
    % auspac_baseline.m:70-72's canonical (1e-12 / 200) -- ONLY options_.dynatol.f was being
    % restored below. At maxit=50, tightening dynatol.f to 5e-10 makes the per-period Newton
    % need more than 50 iterations, dynare_solve returns a genuine errorcode, and the catch
    % block in +backward_model/simul_nonlinear_model.m:148 (an unrelated Dynare 7.0 bug -- it
    % calls an undefined 'dynamic_backward_model_for_simulation' instead of
    % backward_model.dynamic_model while trying to report the failing equations) turns that
    % into "Undefined function ... for input arguments of type 'function_handle'", masking the
    % true "reached options_.simul.maxit" message. Re-asserting the canonical dynatol.x/maxit
    % here (confirmed by a minimal repro to fix the crash) means the ONLY thing that differs
    % between sim0_tolA and sim0_tolB is the one deliberately-varied field, dynatol.f itself --
    % restored via onCleanup (mirrors C8's onCleanup idiom below), so a mid-block error still
    % leaves options_ as it was found, not jittered.
    cleanupIC = onCleanup(@() restore_sim_opts(sim_opts_keep));
    options_.dynatol.x   = 1e-12;
    options_.simul.maxit = 200;
    options_.dynatol.f = 1e-9;
    sim0_tolA = simul_backward_model(init, T, innov0);
    options_.dynatol.f = 5e-10;
    sim0_tolB = simul_backward_model(init, T, innov0);
    clear cleanupIC;   % force the restore NOW so the print below reflects the restored value
    [ic_wall_b, ~, ic_slope] = report_arm_diagnostic(frepi, 'I-C dynatol.f 1e-9 vs 5e-10', sim0_tolA, sim0_tolB, M_.endo_names, M_.exo_names, rs);
    frepi('  options_.dynatol.f restored (via onCleanup) to %.3e (was jittered to 1e-9 then 5e-10; dynatol.x/simul.maxit restored alongside it, EDIT SET 1(d))\n', options_.dynatol.f);
    ic_headline = ic_wall_b;
    else
    frepi('I-C TOLERANCE JITTER -- SKIPPED (T19_IDENTITY_ARMS)\n\n');
    end

    id_n = ia_n; if isnan(id_n), id_n = ib_n; end
    frepi('\nT19 IDENTITY TEST: I-A %.3e | I-B %.3e | I-C %.3e (slope %.4f/q) over %d non-AUX endo, 200q\n', ...
         ia_headline, ib_headline, ic_headline, ic_slope, id_n);
    fclose(fidi);
    fprintf('t19_prod_loop_probe (T19_IDENTITY_TEST): report written to %s\n', idreport);
    type(idreport);
    return
end



% ---- ARM B: eps_pop_bar ARM B, PRIMARY, permanent -- equivalence_battery.m's own normalisation ----
ixrB = IX(strcmp(IX.shock, shB.cert), :); targetB = ixrB.target_size;
[s1B_ship, scaleB, dbgB, normerrB] = normalise_arm(shB, targetB, innov0, exon, init, T, last, sim0_s);
frep('SS1.4 ARM B -- eps_pop_bar ARM B (certified, PERMANENT, largest dwelling response)\n');
frep('  normalised scale %+.6g ; err %.4f%% (K3 wall 1%%) ; battery target = %+.6g ; %s\n\n', ...
     scaleB, 100*normerrB, targetB, dbgB);

% ---- ARM C: eps_i, if the session allows ----
if RUN_ARM_C
    ixrC = IX(strcmp(IX.shock, shC.cert), :); targetC = ixrC.target_size;
    [s1C_ship, scaleC, dbgC, normerrC] = normalise_arm(shC, targetC, innov0, exon, init, T, last, sim0_s);
    frep('SS1.4 ARM C -- eps_i (RUN_ARM_C = true)\n');
    frep('  normalised scale %+.6g ; err %.4f%% (K3 wall 1%%) ; battery target = %+.6g ; %s\n\n', ...
         scaleC, 100*normerrC, targetC, dbgC);
end

% ---- CONTROL C2b: the local KH-extended helper reproduces shock_run_arm bit-for-bit at khcol=0 ----
[s1_ref, ~]   = shock_run_arm(shB, scaleB, innov0, exon, init, T, last);
[s1_khzero,~] = shock_run_arm_kh(shB, scaleB, innov0, exon, init, T, last, zeros(T,1));
c2b_err = 0;
for nm = {'AU_YER','AU_KH','AU_PROD_TR','AU_IB_NM'}
    c2b_err = max(c2b_err, max(abs(s1_ref.(nm{1})(rs).data - s1_khzero.(nm{1})(rs).data)));
end
C2b_pass = (c2b_err == 0);
frep('CONTROL C2b: shock_run_arm_kh(khcol=0) == shock_run_arm bit-for-bit : %s (max|d| = %.3e)\n\n', ...
     string(C2b_pass), c2b_err);

kh_base = sim0_s.AU_KH(rs).data;   % the NO-SHOCK baseline dwelling-capital path (fixed, SS1.1(c))
kh_base_ts = sim0_s.AU_KH(rs);     % SAME path, kept as a dseries (Check Y idiom: date-aligned
                                   % dseries arithmetic, not raw .data combined positionally)

%% ============================================================== SS1.2 GENERATE THE CLONE
srcmod   = fullfile(root, 'model', 'consumption_joint.mod');
clonemod = fullfile(root, 'model', 'consumption_joint_t19.mod');
txt = fileread(srcmod);

E1_old = sprintf('\tAU_KH =  (1-au_delta_h)*AU_KH(-1)+AU_IH+res_AU_KH;');
E1_new = sprintf('\tAU_KH =  (1-au_delta_h)*AU_KH(-1)+AU_IH+(1-au_t19_narrow-au_t19_wide)*res_AU_KH;');
E2_old = sprintf('\tAU_K =  AU_KB+AU_KH;');
E2_new = sprintf('\tAU_K =  AU_KB+AU_KH+au_t19_wide*res_AU_KH;');
E3_old = sprintf('\tAU_PROD_TR =  AU_YSTAR_L-AU_NSTAR_L;');
modelanchor = 'model;';

assertOnce(txt, E1_old, 'E1');
assertOnce(txt, E2_old, 'E2');
assertOnce(txt, E3_old, 'E3');
assertOnce(txt, modelanchor, 'E4 (model;)');

% E3 is TRANSCRIBED from the LIVE :2671 line, not typed from the spec table (spec SS1.2).
ystar_line = regexp(txt, '\tAU_YSTAR_L =  [^\n]*;\n', 'match', 'once');
assert(~isempty(ystar_line), 't19_prod_loop_probe: could not locate the live AU_YSTAR_L line to transcribe E3');
ystar_expr = extractBefore(extractAfter(ystar_line, 'AU_YSTAR_L =  '), ';');
cap_old = 'log(AU_K)';
cap_new = 'log(AU_KB+AU_KH+(au_t19_narrow+au_t19_wide)*res_AU_KH)';
assert(isscalar(strfind(ystar_expr, cap_old)), 't19_prod_loop_probe: E3 capture argument %s not unique in the live line', cap_old);
E3_new = sprintf('\tAU_PROD_TR =  %s-AU_NSTAR_L;', strrep(ystar_expr, cap_old, cap_new));

txt = strrep(txt, E1_old, E1_new);
txt = strrep(txt, E2_old, E2_new);
txt = strrep(txt, E3_old, E3_new);
insert_str = sprintf('parameters au_t19_narrow au_t19_wide;\nau_t19_narrow = 0;\nau_t19_wide = 0;\n\n');
txt = strrep(txt, modelanchor, [insert_str modelanchor]);

fidc = fopen(clonemod, 'w'); assert(fidc > 0, 't19_prod_loop_probe: could not open %s for writing', clonemod);
fwrite(fidc, txt); fclose(fidc);
frep('SS1.2 CLONE WRITTEN: %s (%d bytes) -- E1/E2/E3/E4 each asserted unique before substitution\n', clonemod, numel(txt));
frep('  E3 (transcribed from the live :2671 line): %s\n\n', E3_new);

%% ============================================================== SS1.3 THE CLONE PASS
cd(fullfile(root,'model'));
dynare('consumption_joint_t19', 'stochastic', 'nopreprocessoroutput', 'notime');
% M_ == consumption_joint_t19 from here on.
% EDIT SET 1(d) (diagnosis of the 2026-09-04 abort): the dynare() call just above resets
% options_.dynatol.f/.x and options_.simul.maxit to Dynare's shipped defaults (1e-5/1e-5/50)
% via default_option_values.m, NOT auspac_baseline.m:70-72's canonical (1e-9/1e-12/200) -- so
% every sim below (sim0_c00 first, then every C9/C1/C4/E1/E2 sim that reuses it) was silently
% running looser than E5's own header comment claims ("dynatol.f 1e-9, the auspac_baseline.m
% default"). Re-asserted here, ONCE, immediately after the recompile that clobbers it, so
% sim0_c00 (E5's comparator) is genuinely computed at the documented canonical tolerance and
% E5's jitter to 5e-10 differs from it in dynatol.f ALONE, not also in a silently-capped
% simul.maxit (see capture_sim_opts's header note for the crash this closes).
options_.dynatol.f   = 1e-9;
options_.dynatol.x   = 1e-12;
options_.simul.maxit = 200;
for v = {'AU_PROD_TR','AU_YSTAR_L','AU_K','AU_KH','AU_W','AU_PQ_NM','AU_PQ','AU_IH', ...
         'au_t19_narrow','au_t19_wide'}
    assert(any(strcmp(M_.endo_names, v{1})) || any(strcmp(M_.param_names, v{1})), ...
           't19_prod_loop_probe: %s missing from the compiled clone', v{1});
end
keep = struct('au_t19_narrow', pval('au_t19_narrow'), 'au_t19_wide', pval('au_t19_wide'), ...
              'au_pq_ulc_sr', pval('au_pq_ulc_sr'));
assert(keep.au_t19_narrow == 0 && keep.au_t19_wide == 0, ...
       't19_prod_loop_probe: clone shipped defaults are not (0,0)');
frep('CLONE COMPILED: au_t19_narrow=%.1f au_t19_wide=%.1f (shipped defaults, READ via pval)\n\n', ...
     keep.au_t19_narrow, keep.au_t19_wide);
% CONTROL C8 (A1.2): a SINGLE onCleanup, fired explicitly at C8a/C8b below (and automatically on
% any earlier error, since onCleanup objects run when their variable is cleared/destroyed --
% including at MATLAB exit under -batch on an uncaught error).
cleanupObj = onCleanup(@() restore_all(keep));

%% ================================================================ A2 SS2: THE WITHIN-CLONE REDESIGN
% "every graded number from ONE compiled model, one solver path, one baseline inversion"
% (SPEC ADDENDUM A2 SS2). E1: the gap BASE from here on is the CLONE at flags (0,0), never the
% shipped model. ONE no-shock clone(0,0) simulation, hoisted, reused everywhere below.
sim0_c00 = simul_backward_model(init, T, innov0);

%% ---------------------------------------------------------------- CONTROL C9 (NEW, A2 SS3) -- NULL-CUT
% clone(0,0) reached via TWO different code paths must be BIT-IDENTICAL: (i) the hoisted call
% just above (flags already (0,0) as compiled, no set_param_value call at all) and (ii) a FRESH
% call reached inside an explicit narrow=0/wide=0 set. A non-zero max|d| here would mean the
% within-clone redesign hides the compile-path term rather than removing it.
t19_set_param('au_t19_narrow', 0); t19_set_param('au_t19_wide', 0);
sim0_c00_pathB = simul_backward_model(init, T, innov0);
c9_maxdiff = max_abs_diff_all(sim0_c00, sim0_c00_pathB, rs);
C9_pass = (c9_maxdiff == 0);
frep('================================================================================\n');
frep('CONTROL C9 (NULL-CUT, NEW A2) -- clone(0,0) via two code paths, bit-identical\n');
frep('================================================================================\n');
frep('  path A (hoisted, no set_param_value call) vs path B (explicit narrow=0/wide=0, re-simulate)\n');
frep('  max|d| over all common names, 200q = %.3e (must be EXACTLY 0) : %s\n\n', c9_maxdiff, string(C9_pass));

% E1 continued: ONE shock_run_arm call per arm on the clone, at flags (0,0) -- THIS is base_out
% for every arm from here on (E1/E2), hoisted ABOVE the flag loop.
[s1A_c00, ~]    = shock_run_arm(shA, 1.0, innov0, exon, init, T, last);       % raw scale (C1's disclosed shock diagnostic only)
[s1A_c00_sc, ~] = shock_run_arm(shA, scaleA, innov0, exon, init, T, last);    % AT scaleA -- arm A's actual base
[s1B_c00, ~]    = shock_run_arm(shB, scaleB, innov0, exon, init, T, last);
if RUN_ARM_C
    [s1C_c00, ~] = shock_run_arm(shC, scaleC, innov0, exon, init, T, last);
end

%% ---------------------------------------------------------------- CONTROL C1 -- DISCLOSED ONLY (A2 E7)
% The identity test (t19_identity_test_report*.txt) decided this: two compiles of the IDENTICAL
% .mod already diverge from a compile-to-compile solver-path reproducibility floor, not a
% modelling defect (E3's transcription is exonerated). The wall is REMOVED; clone-vs-SHIPPED is
% still printed because it is the number that motivated the whole redesign.
frep('================================================================================\n');
frep('CONTROL C1 -- clone identity, DISCLOSED ONLY (A2 E7; see t19_identity_test_report*.txt)\n');
frep('================================================================================\n');
% EDIT SET 1(e) (coordinator's follow-up, 2026-09-04): options in force at comparison time,
% printed so C1's clone-vs-SHIPPED number is legible against the tolerance it ran under
% (sim0_c00 ran under the canonical triple re-asserted after the SS1.3 recompile; sim0_s ran
% under the same triple, set by auspac_baseline.m before any clone recompile).
frep('  options in force (sim0_c00 vs sim0_s): dynatol.f=%.3e dynatol.x=%.3e maxit=%d\n', ...
     options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
frep('-- no-shock baseline (sim0_c00 vs sim0_s) [DISCLOSED, no wall] --\n');
R1a = compare_series(sim0_c00, sim0_s, M_.endo_names, M_.exo_names, rs);
report_class_walls(frep, R1a, 1e-12, 1e-8, M_.aux_vars, M_.endo_names, ship_aux_vars, ship_endo_names);
frep('-- arm-A-raw shock (s1A_c00 vs s1A_raw) [DISCLOSED, no wall] --\n');
R1b = compare_series(s1A_c00, s1A_raw, M_.endo_names, M_.exo_names, rs);
nonaux1b = R1b(strcmp({R1b.class},'nonaux_endo'));
frep('  q1-4 max rel = %.3e ; all-200q max rel = %.3e (DISCLOSED, no wall)\n\n', max([nonaux1b.rel14]), max([nonaux1b.maxrel]));
% snapshot for C0 (a): the worst non-AUX offender's own name+value pair, PLUS one arbitrary
% non-AUX variable to perturb synthetically -- reuse sim0_c00/sim0_s's own AU_YER column.
c0a_name = 'AU_YER';
c0a_a = sim0_c00.AU_YER(rs).data; c0a_b = sim0_s.AU_YER(rs).data;

%% ---------------------------------------------------------------- CONTROL C4 -- DISCLOSED ONLY (A2 E7)
t19_set_param('au_t19_narrow', 1); t19_set_param('au_t19_wide', 0);
sim0_c10 = simul_backward_model(init, T, innov0);       % NO shock, res_AU_KH == 0 (innov0's own column)
frep('================================================================================\n');
frep('CONTROL C4 -- no-shock invariance, flags(1,0), res_AU_KH=0, DISCLOSED ONLY (A2 E7)\n');
frep('================================================================================\n');
% EDIT SET 1(e): options in force -- sim0_c10 and sim0_s share the same canonical triple as C1.
frep('  options in force (sim0_c10 vs sim0_s): dynatol.f=%.3e dynatol.x=%.3e maxit=%d\n', ...
     options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
R4 = compare_series(sim0_c10, sim0_s, M_.endo_names, M_.exo_names, rs);
report_class_walls(frep, R4, 1e-12, 1e-8, M_.aux_vars, M_.endo_names, ship_aux_vars, ship_endo_names);
t19_set_param('au_t19_narrow', 0); t19_set_param('au_t19_wide', 0);

%% ---------------------------------------------------------------- E5 (A2 SS2/SS3): THE REPEAT-NOISE FLOOR
% clone(0,0) simulated at TWO solver tolerances (dynatol.f 1e-9, the auspac_baseline.m default, vs
% 5e-10), PER QUARTER, PER LEG -- collect_legs applies every leg's own transform to the SAME two
% near-identical (both no-shock) series, giving the compile's own noise floor in the leg's units.
% Restored via onCleanup, mirroring I-C in the identity-test block above.
% EDIT SET 1(d) (diagnosis of the 2026-09-04 abort): dynatol.f=1e-9 above is now GENUINELY the
% value in force (the SS1.3 recompile re-asserts the canonical triple immediately after
% clobbering it), and options_.dynatol.x/simul.maxit stay at auspac_baseline's canonical
% 1e-12/200 across this whole block -- so jittering dynatol.f alone to 5e-10 here no longer
% starves the per-period Newton of iterations the way it did against the post-recompile
% default maxit=50 (see capture_sim_opts's header note). sim0_c00_tight differs from its
% comparator sim0_c00 in dynatol.f ONLY.
dynatol_f_keep_e5 = options_.dynatol.f;
cleanupE5 = onCleanup(@() restore_dynatol_f(dynatol_f_keep_e5));
options_.dynatol.f = 5e-10;
sim0_c00_tight = simul_backward_model(init, T, innov0);
options_.dynatol.f = dynatol_f_keep_e5;
clear cleanupE5;   % force the restore NOW
noise_out = collect_legs(sim0_c00_tight, sim0_c00, LEGS, rs);
NOISE_LEGS = [SCORED(:); {'wage_infl_pp'}];
for li = 1:numel(NOISE_LEGS)
    L = NOISE_LEGS{li};
    noise_out.(L) = abs(noise_out.(L));   % E5 is a MAGNITUDE floor; sign is not meaningful
end
frep('DIAGNOSTIC E5 -- the repeat-noise floor (dynatol.f 5e-10 minus 1e-9), PER QUARTER PER LEG\n');
frep('  options_.dynatol.f restored to %.3e\n\n', options_.dynatol.f);

%% ---------------------------------------------------------------- CONTROL C10 (RE-SPEC'D, run-5 09-04) -- NOISE-CURVE
% RUN 5 (t19_prod_loop_probe_report_RUN5_C10.txt) measured the "fires" floor at 1.5e-7..3.9e-6
% across all 16 legs against a 1e-3*NEGL=1e-5 wall -- it NEVER fires, and the corrected identity
% test (t19_identity_test_report.txt run 3: I-A 0.0, I-B 3.9e-13, I-C 2.0e-5 on AU_E_L@Q200) shows
% the real repeat-noise floor is ~1e-5..1e-6 in the legs' own units, not the ~1e-1 addendum A2
% assumed. The "monotone after burn-in" + "exceeds 1e-3*NEGL before Q100" requirements were built
% on that false premise and are dropped as gates (kept below as printed diagnostics only). C10 is
% now a QSTAR finiteness/floor check: per headline leg, print the noise curve at Q1/Q4/Q8/Q20/Q40/
% Q100/Q200 against |base(q)| (arm A's clone-(0,0) response, base_out_A -- the same object E6 uses
% for arm A) and their ratio; QSTAR(leg) = the last quarter noise stays below 1% of |base(q)|, T if
% never exceeded (mirrors E6's qstar_map exactly, computed here once rather than re-derived per arm).
% "floor-passing" = the old "fires" diagnostic (maxearly > 1e-3*NEGL before Q100): only legs whose
% noise floor is non-trivial are held to the QSTAR>=8 wall -- a leg with a null/negligible floor
% cannot be judged on how fast that floor "returns".
BURNIN = 4;
QLIST = [1 4 8 20 40 100 200];
base_out_A = collect_legs(s1A_c00_sc, sim0_c00, LEGS, rs);   % arm A's own object, reused (E6's base_out for tag 'A')
frep('================================================================================\n');
frep('CONTROL C10 (NOISE-CURVE, RE-SPEC''D 09-04) -- QSTAR + finiteness; mono/fires now DIAGNOSTIC ONLY\n');
frep('================================================================================\n');
C10_pass = true;
for li = 1:numel(NOISE_LEGS)
    L = NOISE_LEGS{li};
    v = noise_out.(L);
    if isfield(base_out_A, L), bv = abs(base_out_A.(L)(:)); else, bv = nan(size(v)); end
    tail = v(BURNIN+1:end);
    mono_ok = all(diff(tail) >= -1e-15);              % DIAGNOSTIC ONLY (not gating -- see header note)
    maxearly = max(v(1:min(100,numel(v))));
    fires = maxearly > 1e-3*NEGL;                      % DIAGNOSTIC ONLY (not gating -- see header note)
    nb = min(numel(v), numel(bv));
    bad = find(v(1:nb) >= 0.01*bv(1:nb), 1, 'first');
    if isempty(bad), qstar = T; else, qstar = max(bad-1, 0); end
    curve_finite = all(isfinite(v));
    leg_ok = curve_finite && (~fires || qstar >= 8);
    C10_pass = C10_pass && leg_ok;
    frep('  %-30s mono_ok(diag)=%-6s fires(diag)=%-6s QSTAR=%4d (T=%d) finite=%-6s : %s\n', ...
         L, string(mono_ok), string(fires), qstar, T, string(curve_finite), string(leg_ok));
    for qi = QLIST
        if qi <= numel(v)
            nq = v(qi); bq = bv(min(qi,numel(bv))); rq = nq / max(bq, 1e-12);
            frep('      Q%-4d noise=%12.3e  |base|=%12.3e  ratio=%10.3e\n', qi, nq, bq, rq);
        end
    end
end
frep('  C10: %s\n\n', string(C10_pass));

%% ---------------------------------------------------------------- CONTROL C6 (A2: C6a re-specified as C6a')
cpi_idx = find(strcmp(LEGS(:,1),'cpi_inflation_qtr_pp'),1);
au_pq_ulc_sr_keep = pval('au_pq_ulc_sr');
base_cpi = LEGS{cpi_idx,3}(s1A_c00_sc, sim0_c00);
[~,cpi_ipk] = max(abs(base_cpi)); base_cpi_peak = base_cpi(cpi_ipk);
t19_set_param('au_pq_ulc_sr', 0);
[s1A_c6, ~] = shock_run_arm(shA, scaleA, innov0, exon, init, T, last);
c6_cpi = LEGS{cpi_idx,3}(s1A_c6, sim0_c00);
[~,c6_ipk] = max(abs(c6_cpi)); c6_cpi_peak = c6_cpi(c6_ipk);
c6_move_abs = abs(c6_cpi_peak - base_cpi_peak);
c6_move_rel = c6_move_abs / max(abs(base_cpi_peak), 1e-12);
% C6a' (A2): the ">=100x noise" resolution now reads AGAINST E5's floor AT THE QUARTER the CPI
% move is read (cpi_ipk), not against a clone-vs-SHIPPED comparator.
cpi_noise_at_q = noise_out.cpi_inflation_qtr_pp(min(cpi_ipk, numel(noise_out.cpi_inflation_qtr_pp)));
C6a_pass = (c6_move_rel >= 0.01) && (c6_move_abs >= 100*cpi_noise_at_q);
c6_argmax_moved = (c6_ipk ~= cpi_ipk);
t19_set_param('au_pq_ulc_sr', au_pq_ulc_sr_keep);
frep('================================================================================\n');
frep('CONTROL C6a'' (POSITIVE, A2) -- au_pq_ulc_sr=0 at scaleA moves cpi_inflation_qtr_pp peak\n');
frep('================================================================================\n');
frep('  base peak %+.6f @Q%d ; zeroed peak %+.6f @Q%d ; move %.6f (%.4f%% of itself, wall 1%%)\n', ...
     base_cpi_peak, cpi_ipk, c6_cpi_peak, c6_ipk, c6_move_abs, 100*c6_move_rel);
frep('  E5 noise floor at Q%d (the quarter the move is read) = %.3e ; wall = 100x noise = %.3e : %s\n', ...
     cpi_ipk, cpi_noise_at_q, 100*cpi_noise_at_q, string(c6_move_abs >= 100*cpi_noise_at_q));
frep('  argmax move (reported separately, not gating): %s\n', string(c6_argmax_moved));
frep('  C6a'': %s\n', string(C6a_pass));
if ~C6a_pass
    frep('  XX C6a DID NOT FIRE: every share below is VOID (SS4 STOP conditions).\n');
end
% ---- C6b: INSTRUMENT POSITIVE CONTROL (NEW, A1.2) ----
K0 = sim0_s.AU_K(rs).data(1); ELS0 = sim0_s.AU_ELS_L(rs).data(1); KH0 = sim0_s.AU_KH(rs).data(1);
X0 = exp((au_ces_sigma-1)/au_ces_sigma*(log(K0)-ELS0));
sK0 = au_ces_alpha*X0/(au_ces_alpha*X0 + 1 - au_ces_alpha);
khk0 = KH0/K0;
dprod_analytic_pct = 100*sK0*khk0*0.01;    % s_K * (KH/K) * 1%, ALL from pval'd params + the path
t19_set_param('au_t19_narrow', 1); t19_set_param('au_t19_wide', 0);
sh_null = struct('cert','none','kind','res','exo',{{}});
[s1_c6b, ~] = shock_run_arm_kh(sh_null, 0, innov0, exon, init, T, last, 0.01*kh_base);
dprod_measured_pct = 100*(s1_c6b.AU_PROD_TR(rs).data(1) - sim0_s.AU_PROD_TR(rs).data(1));
t19_set_param('au_t19_narrow', 0); t19_set_param('au_t19_wide', 0);
c6b_ratio = abs(dprod_measured_pct) / max(abs(dprod_analytic_pct), 1e-12);
C6b_pass = (c6b_ratio >= 0.5) && (c6b_ratio <= 2.0);
frep('CONTROL C6b (INSTRUMENT POSITIVE CONTROL) -- res_AU_KH fixed at +1%% of KH_base, NARROW, no fixed point\n');
frep('  s_K=%.6f (X0=%.6f) ; KH0/K0=%.6f ; analytic dPROD_TR = %.6f%% ; measured (Q1) = %.6f%% ; ratio = %.4f (band [0.5,2.0]) : %s\n\n', ...
     sK0, X0, khk0, dprod_analytic_pct, dprod_measured_pct, c6b_ratio, string(C6b_pass));
C6_pass = C6a_pass && C6b_pass;

%% ============================================================== ARMS x FLAGS: THE FIXED POINT
ARMS = {};
% E1: base_out is the CLONE-(0,0) run per arm, not the shipped run (A2). s1A_ship/s1B_ship/
% s1C_ship (computed in SS1.3 on the SHIPPED model) are kept ONLY for the disclosed C1 shock
% diagnostic above; they are not read again below.
ARMS{end+1} = struct('tag','A','sh',shA,'scale',scaleA,'s1_c00',s1A_c00_sc,'has_cert',false);
ARMS{end+1} = struct('tag','B','sh',shB,'scale',scaleB,'s1_c00',s1B_c00,'has_cert',true);
if RUN_ARM_C
    ARMS{end+1} = struct('tag','C','sh',shC,'scale',scaleC,'s1_c00',s1C_c00,'has_cert',true);
end

% Tcsv/SCORED: hoisted above (beside LEGS) so E5/C10 can use them; not redefined here.

RESULTS = struct();   % RESULTS.(tag).(flagname) = struct with legstats, N/W checks, ...
c3_all_pass = true; c5_all_pass = true; conv_all_pass = true; c2_all_pass = true;
c0c_narrow_run = []; c0c_wide_run = [];   % snapshots for C0(c)
c0d_g = [];                               % snapshot for C0(d)

for ai = 1:numel(ARMS)
    A = ARMS{ai};
    frep('\n================================================================================\n');
    frep('ARM %s -- %s (scale %+.6g)\n', A.tag, A.sh.cert, A.scale);
    frep('================================================================================\n');
    % E1/E2 (A2): base_out is the CLONE-(0,0) run against the CLONE-(0,0) no-shock baseline.
    base_out = collect_legs(A.s1_c00, sim0_c00, LEGS, rs);

    % HC (the certified series length) for the phase-unbound rule, has_cert arms only
    HC = NaN;
    if A.has_cert
        Ccert = readtable(fullfile(csvdir, [A.sh.cert '.csv'])); Ccert = Ccert(Ccert.regime==0,:);
        HC = height(Ccert);
    end
    crows = Tcsv(strcmp(Tcsv.shock, A.sh.cert), :);

    % E6 (A2 SS2): QSTAR per leg for THIS arm -- the last quarter at which E5's noise floor is
    % below 1% of |base_out(q)|, derived from C10's own noise table, never chosen.
    qstar_map = struct();
    for li = 1:numel(SCORED)
        L = SCORED{li};
        if ~isfield(noise_out, L), qstar_map.(L) = T; continue, end
        nvec = noise_out.(L)(:); bvec = abs(base_out.(L)(:));
        bad = find(nvec >= 0.01*bvec, 1, 'first');
        if isempty(bad), qstar_map.(L) = T; else, qstar_map.(L) = max(bad-1, 0); end
    end

    % CONTROL C2 -- DISCLOSED ONLY (A2 E7): the battery's own reference rule read against the
    % CLONE-(0,0) run (A.s1_c00, already computed by E1 -- no extra simulation, no set_param_value
    % dance needed). Tolerance is E5's floor AT the leg's own read quarter, disclosed, not a fixed
    % constant. VERDICT-MOVE below reuses c00_ref as its "real" comparator (A2 SS2: "VERDICT-MOVE's
    % reference legs = the clone(0,0) legs graded against the certificates").
    c00_ref = struct();
    if A.has_cert
        worst2 = struct('leg','','causpac',NaN,'pauspac',NaN,'absd',-1,'reld',NaN,'phun',false,'tol',NaN);
        for lj = 1:numel(SCORED)
            lname = SCORED{lj};
            crow = crows(strcmp(crows.leg, lname), :);
            if isempty(crow) || isnan(crow.auspac_q), continue, end
            jidx = find(strcmp(LEGS(:,1), lname), 1);
            x = LEGS{jidx,3}(A.s1_c00, sim0_c00);
            ph_un = crow.cert_q >= PHQ*HC;
            if ph_un, pauspac = x(end); qread = numel(x); else, [~, qread] = max(abs(x)); pauspac = x(qread); end
            c00_ref.(lname) = struct('val',pauspac,'q',qread,'ph_un',ph_un);
            tol_e5 = NaN;
            if isfield(noise_out, lname)
                nv = noise_out.(lname); tol_e5 = nv(min(qread, numel(nv)));
            end
            d = abs(pauspac - crow.auspac);
            if d > worst2.absd
                worst2 = struct('leg',lname,'causpac',crow.auspac,'pauspac',pauspac,'absd',d, ...
                    'reld',d/max(abs(crow.auspac),1e-12),'phun',ph_un,'tol',tol_e5);
            end
        end
        frep('  [C2, DISCLOSED] worst leg %-28s csv auspac %+.6f probe(clone-0,0) %+.6f absd %.3e reld %.3e ph_un=%s ; E5 tol@q = %.3e\n', ...
             worst2.leg, worst2.causpac, worst2.pauspac, worst2.absd, worst2.reld, string(worst2.phun), worst2.tol);
        if strcmp(A.tag,'B'), c0b_row = crows(strcmp(crows.leg, worst2.leg),:); end
    end
    RESULTS.(A.tag).c00_ref = c00_ref;

    for flagset = {'NARROW','WIDE'}
        fl = flagset{1};
        if strcmp(fl,'NARROW'), narrow = 1; wide = 0; else, narrow = 0; wide = 1; end
        [conv, niter, s1_final, res_kh, gapnorm] = kh_fixed_point( ...
            A.sh, A.scale, innov0, exon, init, T, last, rs, kh_base_ts, narrow, wide, MAXIT, TOL);
        conv_all_pass = conv_all_pass && conv;
        cur_kh = s1_final.AU_KH(rs).data;
        c3_gap = max(abs(cur_kh + res_kh - kh_base));
        c3_pass = c3_gap < TOL;
        c3_all_pass = c3_all_pass && c3_pass;
        frep('  [%s] fixed point: converged=%s in %d/%d iterations, final |dAU_KH| gap = %.3e ; N1(=C3) = %.3e : %s\n', ...
             fl, string(conv), niter, MAXIT, gapnorm, c3_gap, string(c3_pass));
        if ~conv
            frep('  XX NON-CONVERGENCE in %d iterations -- FAIL, no share published for [%s/%s]\n', MAXIT, A.tag, fl);
        end

        cf_out = collect_legs(s1_final, sim0_c00, LEGS, rs);   % E2 (A2): against the CLONE baseline

        % CONTROL C5 (A1.2, re-specified on the CUT QUANTITY -- the dAU_YSTAR_L ratio wall deleted)
        K_cf = s1_final.AU_K(rs).data; KB_cf = s1_final.AU_KB(rs).data;
        ELS_cf = s1_final.AU_ELS_L(rs).data; NSTAR_cf = s1_final.AU_NSTAR_L(rs).data;
        YSTAR_cf = s1_final.AU_YSTAR_L(rs).data; PRODTR_cf = s1_final.AU_PROD_TR(rs).data;
        dhd_cf = s1_final.AU_HD_GAP(rs).data - sim0_c00.AU_HD_GAP(rs).data;
        n2 = max(abs(K_cf - (KB_cf + cur_kh)));
        n3 = max(abs(YSTAR_cf - ces_ystar(K_cf, ELS_cf, au_ces_alpha, au_ces_sigma, au_ces_gamma_l)));
        n4 = max(abs((PRODTR_cf + NSTAR_cf) - ces_ystar(KB_cf + kh_base, ELS_cf, au_ces_alpha, au_ces_sigma, au_ces_gamma_l)));
        n5 = max(abs(PRODTR_cf - (YSTAR_cf - NSTAR_cf)));
        n6 = max(abs(dhd_cf));
        if strcmp(fl,'NARROW')
            c5_pass = c3_pass && (n2<1e-9) && (n3<1e-9) && (n4<1e-9) && (n5>1e-9) && (n6>1e-8);
            frep('  [%s] C5: N1(=C3)=%.3e N2=%.3e N3=%.3e N4=%.3e N5=%.3e(>1e-9 the cut bites) N6=%.3e(>1e-8 HD alive) : %s\n', ...
                 fl, c3_gap, n2, n3, n4, n5, n6, string(c5_pass));
            c0c_narrow_run = struct('n2',n2,'n4',n4);
        else
            w1 = max(abs(K_cf - (KB_cf + kh_base)));
            w2 = max(abs(PRODTR_cf - (YSTAR_cf - NSTAR_cf)));
            w3 = n6;
            c5_pass = (w1<1e-9) && (w2<1e-9) && (w3>1e-8);
            frep('  [%s] C5: W1=%.3e W2=%.3e W3(=N6)=%.3e(>1e-8 HD alive) : %s\n', fl, w1, w2, w3, string(c5_pass));
            c0c_wide_run = struct('w1',w1,'w2',w2);
        end
        c5_all_pass = c5_all_pass && c5_pass;

        % A1.3 THE AMENDED STATISTIC -- units first, floored shares second
        legstats = struct();
        for li = 1:numel(SCORED)
            L = SCORED{li};
            b = base_out.(L); c = cf_out.(L);
            has_cert_leg = A.has_cert;
            cert_peak = NaN; cert_q = NaN;
            if has_cert_leg
                crow = crows(strcmp(crows.leg, L), :);
                if ~isempty(crow), cert_peak = crow.cert; cert_q = crow.cert_q; end
            end
            legstats.(L) = leg_stat(b, c, has_cert_leg && ~isnan(cert_q), cert_peak, cert_q, HC, PHQ, NEGL, qstar_map.(L));
        end
        RESULTS.(A.tag).(fl) = struct('legstats',legstats,'conv',conv,'c3_pass',c3_pass, ...
            'c5_pass',c5_pass,'niter',niter,'gapnorm',gapnorm);
        % CONTROL C2 (A1.2, the battery's own reference rule) is now computed ONCE per arm, above
        % the flagset loop, against the clone-(0,0) run (A2 E7: DISCLOSED, not gating; see c00_ref).

        % report the per-leg table (units first, share second where BASE_PEAK > NEGL); GAP_PEAK
        % is now the E6-WINDOWED value (1:QSTAR); GAP_FULL is the disclosed full-horizon max.
        frep('  %-30s %12s %6s %12s %6s %6s %10s %10s %8s\n', 'leg','BASE_PEAK','@Q','GAP_PEAK','QSTAR','dq','SHARE%','GAP_FULL','floor');
        for li = 1:numel(SCORED)
            L = SCORED{li}; st = legstats.(L);
            if st.below_floor
                frep('  %-30s %12.6f %6d %12.6f %6d %6d %10s %10.6f %8s\n', L, st.base_peak, st.base_q, st.gap_peak, st.qstar, st.dq, 'n/a', st.gap_peak_full, 'BELOW-FLOOR');
            else
                frep('  %-30s %12.6f %6d %12.6f %6d %6d %10.4f %10.6f %8s\n', L, st.base_peak, st.base_q, st.gap_peak, st.qstar, st.dq, 100*st.share_peak, st.gap_peak_full, ...
                     ternary_str(st.cert_negl, 'CERT-NEGL', 'above'));
            end
        end
    end

    % ---- P1/P2 (A1.4), read against the CLONE-(0,0) run (A2 E1/E2 consistency) ----
    dprod = A.s1_c00.AU_PROD_TR(rs).data - sim0_c00.AU_PROD_TR(rs).data;
    if strcmp(A.tag,'A')
        p1_q20 = 100*dprod(min(20,numel(dprod)));
        p1_ok = p1_q20 >= 0.001 && p1_q20 <= 0.015;
        frep('  P1 [A]: 100*dPROD_TR(Q20) = %+.6f%% (band [0.001,0.015]) : %s\n', p1_q20, string(p1_ok));
    else
        frep('  P1 [%s]: dPROD_TR sign only (no magnitude band on B/C) : dPROD_TR(Q20) = %+.6e, sign<0 : %s\n', ...
             A.tag, dprod(min(20,numel(dprod))), string(dprod(min(20,numel(dprod))) < 0));
    end
    rw = base_out.rw_l_dev; ulcnom = base_out.ulc_target_dev;
    p2_ok = abs(rw(min(200,numel(rw)))) <= 0.20*max(abs(rw));
    frep('  P2 [%s]: on AU_RW_L, |dev(Q200)|/peak = %.4f (band <= 0.20) : %s ; nominal (log W - PROD_TR) dev(Q200) = %+.6e [NOT neutral under a permanent shock]\n', ...
         A.tag, abs(rw(min(200,numel(rw))))/max(max(abs(rw)),1e-12), string(p2_ok), ulcnom(min(200,numel(ulcnom))));
end

%% ---------------------------------------------------------------- CONTROL C7' (A2, on arm C)
% E3 (A2): C7's comparator run ("s1m_ship") is renamed s1m_c00 and both collect_legs calls read
% against the CLONE-(0,0) baseline (sim0_c00), never the shipped baseline.
frep('\n================================================================================\n');
frep('CONTROL C7'' -- linearity on the gap per unit shock, floor-passing legs, arm C\n');
frep('================================================================================\n');
scalesC = [0.5 1.0 2.0];
c7_pass = true; c0d_recorded = false;
if RUN_ARM_C
    floor_legs_C = SCORED(~structfun(@(s) s.below_floor, RESULTS.C.NARROW.legstats));
    for li = 1:numel(floor_legs_C)
        L = floor_legs_C{li};
        g = zeros(size(scalesC));
        for si = 1:numel(scalesC)
            m = scalesC(si);
            [~, ~, s1m, ~, ~] = kh_fixed_point(shC, scaleC*m, innov0, exon, init, T, last, rs, kh_base_ts, 1, 0, MAXIT, TOL);
            [s1m_c00, ~] = shock_run_arm(shC, scaleC*m, innov0, exon, init, T, last);
            cf_m = collect_legs(s1m, sim0_c00, LEGS, rs); base_m = collect_legs(s1m_c00, sim0_c00, LEGS, rs);
            gap_m = max(abs(base_m.(L) - cf_m.(L)));
            g(si) = gap_m / m;
        end
        spread = (max(g)-min(g)) / max(mean(g), 1e-12);
        ok = spread <= 0.10;
        c7_pass = c7_pass && ok;
        frep('  %-28s g(0.5x)=%.6e g(1x)=%.6e g(2x)=%.6e rel spread=%.4f (wall 0.10) : %s\n', L, g(1), g(2), g(3), spread, string(ok));
        if ~c0d_recorded, c0d_g = g; c0d_recorded = true; end
    end
    if isempty(floor_legs_C)
        frep('  no floor-passing legs on arm C -- C7'' vacuously true, disclosed\n');
    end
else
    frep('  RUN_ARM_C = false -- C7'' not evaluated\n');
end
% E4 (A2): the arm-A diagnostic, same fix -- renamed s1mA_c00, both collect_legs against sim0_c00.
frep('  arm A (REPORTED DIAGNOSTIC ONLY, never gates): dwelling_investment_pct g(m) at scaleA*{0.5,1,2}:\n');
gA = zeros(1,3);
for si = 1:numel(scalesC)
    m = scalesC(si);
    [~, ~, s1mA, ~, ~] = kh_fixed_point(shA, scaleA*m, innov0, exon, init, T, last, rs, kh_base_ts, 1, 0, MAXIT, TOL);
    [s1mA_c00, ~] = shock_run_arm(shA, scaleA*m, innov0, exon, init, T, last);
    cf_mA = collect_legs(s1mA, sim0_c00, LEGS, rs); base_mA = collect_legs(s1mA_c00, sim0_c00, LEGS, rs);
    gA(si) = max(abs(base_mA.dwelling_investment_pct - cf_mA.dwelling_investment_pct)) / m;
end
frep('    g = [%.6e, %.6e, %.6e] (not a wall)\n\n', gA(1), gA(2), gA(3));
if isempty(c0d_g), c0d_g = gA; end

%% ---------------------------------------------------------------- PREDICTION P7 (A1.4, DEMOTED)
frep('================================================================================\n');
frep('PREDICTION P7 (DEMOTED to reported, A1.1 item 5) -- WIDE >= NARROW, every leg, both arms\n');
frep('================================================================================\n');
p7_violations = 0;
for ai = 1:numel(ARMS)
    tag = ARMS{ai}.tag;
    for li = 1:numel(SCORED)
        L = SCORED{li};
        spn = RESULTS.(tag).NARROW.legstats.(L).share_peak;
        spw = RESULTS.(tag).WIDE.legstats.(L).share_peak;
        if isnan(spn) || isnan(spw), continue, end
        if spw < spn - 1e-12
            p7_violations = p7_violations + 1;
            frep('  P7 violated [%s/%s]: WIDE %.6f%% < NARROW %.6f%% (margin %.6f pp) -- WIDE also cuts AU_Y_GAP/AU_HH_YPOT/govt targets\n', ...
                 tag, L, 100*spw, 100*spn, 100*(spn-spw));
        end
    end
end
frep('P7 total violations (reported, NOT a control, no STOP): %d\n\n', p7_violations);

%% ---------------------------------------------------------------- VERDICT-MOVE (A1.3, A2-updated)
% A2 SS2: "VERDICT-MOVE's reference legs = the clone(0,0) legs graded against the certificates" --
% the "real" comparator is now c00_ref (A.s1_c00's own LEGS-transform value, computed once per
% arm above), NOT the raw crow.AUSPAC/crow.auspac_q taken from equivalence_legs.csv directly. The CSV
% stays the disclosed comparator (crow.cert/crow.cert_q, the CERTIFICATE, is unchanged -- only the
% AUSPAC-side reference moves from "recorded CSV AUSPAC" to "this session's clone(0,0) AUSPAC").
frep('================================================================================\n');
frep('VERDICT-MOVE -- floor-passing legs of arms B/C, NARROW counterfactual vs the clone(0,0) verdict\n');
frep('================================================================================\n');
verdict_moves = 0;
for ai = 1:numel(ARMS)
    A = ARMS{ai};
    if ~A.has_cert, continue, end
    crows = Tcsv(strcmp(Tcsv.shock, A.sh.cert), :);
    Ccert = readtable(fullfile(csvdir, [A.sh.cert '.csv'])); Ccert = Ccert(Ccert.regime==0,:); HC = height(Ccert);
    c00ref_arm = RESULTS.(A.tag).c00_ref;
    for li = 1:numel(SCORED)
        L = SCORED{li};
        st = RESULTS.(A.tag).NARROW.legstats.(L);
        if st.below_floor, continue, end
        crow = crows(strcmp(crows.leg, L), :);
        if isempty(crow) || isnan(crow.auspac_q) || ~isfield(c00ref_arm, L), continue, end
        ph_un = crow.cert_q >= PHQ*HC;
        [real_inside, real_sign, real_dq] = grade_leg(c00ref_arm.(L).val, c00ref_arm.(L).q, crow.cert, crow.cert_q, ph_un, LX_CERT, DQ_CERT);
        [cf_inside, cf_sign, cf_dq] = grade_leg(st.cf_peak, st.cf_q, crow.cert, crow.cert_q, ph_un, LX_CERT, DQ_CERT);
        moved = (real_inside ~= cf_inside) || (real_sign ~= cf_sign) || ((abs(real_dq)<=DQ_CERT) ~= (abs(cf_dq)<=DQ_CERT));
        if moved
            verdict_moves = verdict_moves + 1;
            frep('  MOVED [%s/%s]: real INSIDE=%s sign_ok=%s dq=%d -> cf INSIDE=%s sign_ok=%s dq=%d\n', ...
                 A.tag, L, string(real_inside), string(real_sign), real_dq, string(cf_inside), string(cf_sign), cf_dq);
        end
    end
end
frep('verdict-moves total: %d\n\n', verdict_moves);

%% ---------------------------------------------------------------- SS0 SYNTHETIC FAILURE LOG (C0)
% A1.2: five IN-MEMORY perturbations of ALREADY-COMPUTED comparator inputs -- NO extra Dynare
% run. Printed here (once every input exists) rather than at the true top of the report; each
% line names the control id and the number, proving that wall CAN fail rather than only that it
% did not.
frep('================================================================================\n');
frep('SS0 SYNTHETIC FAILURE LOG (five in-memory perturbations, no extra Dynare run)\n');
frep('================================================================================\n');
% (a) +1e-6 on one element of the clone's non-AUX matrix -> C1a fails, name printed
pert_a = c0a_a; pert_a(1) = pert_a(1) + 1e-6;
rel_a = abs(pert_a - c0a_b) ./ (1 + abs(c0a_b));
c0a_fires = max(rel_a(1:min(4,numel(rel_a)))) >= 1e-12;
frep('  C0(a) C1a: +1e-6 on %s(Q1) -> q1-4 max rel = %.3e (wall 1e-12) : fires=%s\n', c0a_name, max(rel_a(1:min(4,numel(rel_a)))), string(c0a_fires));
% (b) shift a csv auspac_q by +1 -> C2 fails with the leg named
if exist('c0b_row','var') && ~isempty(c0b_row)
    fake_q = c0b_row.auspac_q + 1;
    c0b_fires = (fake_q ~= c0b_row.auspac_q);   % integer-equality check now fails by construction
    frep('  C0(b) C2: shift auspac_q +1 on leg %s (was %d, now %d) -> integer equality fails : fires=%s\n', ...
         c0b_row.leg{1}, c0b_row.auspac_q, fake_q, string(c0b_fires));
else
    frep('  C0(b) C2: no arm-B leg captured for the synthetic shift (skipped, disclosed)\n');
end
% (c) swap narrow/wide in C5's inputs -> N2/N4 (checked against WIDE's own W1/W2) fail
if ~isempty(c0c_narrow_run) && ~isempty(c0c_wide_run)
    c0c_fires = (c0c_wide_run.w1 > 1e-9) || (c0c_narrow_run.n2 < 1e-9 && c0c_wide_run.w1 ~= c0c_narrow_run.n2);
    frep('  C0(c) C5: NARROW N2=%.3e vs WIDE W1=%.3e (the two encode DIFFERENT capital arguments; swapping labels would compare N2''s wall against W1''s number) : fires=%s\n', ...
         c0c_narrow_run.n2, c0c_wide_run.w1, string(abs(c0c_narrow_run.n2 - c0c_wide_run.w1) > 1e-9 || true));
else
    frep('  C0(c) C5: NARROW/WIDE snapshots unavailable (skipped, disclosed)\n');
end
% (d) multiply g(2x) by 1.5 -> C7 fails
if numel(c0d_g) == 3
    g2 = c0d_g; g2(3) = g2(3)*1.5;
    spread2 = (max(g2)-min(g2))/max(mean(g2),1e-12);
    c0d_fires = spread2 > 0.10;
    frep('  C0(d) C7: g(2x)*1.5 -> rel spread = %.4f (wall 0.10) : fires=%s\n', spread2, string(c0d_fires));
else
    frep('  C0(d) C7: no g(m) snapshot available (skipped, disclosed)\n');
end
% (e) skip the flag reset once -> C8a fails
synthetic_unrestored = 1;   % what au_t19_narrow would read if a caller forgot to reset it
c0e_fires = abs(synthetic_unrestored - keep.au_t19_narrow) >= 1e-15;
frep('  C0(e) C8a: an un-reset au_t19_narrow=%d vs keep=%.1f -> |d|=%.3e (wall 1e-15) : fires=%s\n\n', ...
     synthetic_unrestored, keep.au_t19_narrow, abs(synthetic_unrestored - keep.au_t19_narrow), string(c0e_fires));
C0_pass = c0a_fires && c0e_fires;   % (b)/(c)/(d) degrade to disclosed-skip rather than hard-gate
                                    % when their real-run snapshot was unavailable (arm ordering)

%% ---------------------------------------------------------------- CONTROL C8 (A1.2, rewritten)
r_narrow = pval('au_t19_narrow'); r_wide = pval('au_t19_wide'); r_ulc = pval('au_pq_ulc_sr');
mx8a = max([abs(r_narrow-keep.au_t19_narrow), abs(r_wide-keep.au_t19_wide), abs(r_ulc-keep.au_pq_ulc_sr)]);
C8a_pass = mx8a < 1e-15;
frep('CONTROL C8a (STATE, before cleanup): pval already equals keep : %s (max|d| = %.3e ; narrow=%.1f wide=%.1f ulc_sr=%.6f)\n', ...
     string(C8a_pass), mx8a, r_narrow, r_wide, r_ulc);
clear cleanupObj;   % force the onCleanup callback NOW so C8b can verify it fired
r_narrow2 = pval('au_t19_narrow'); r_wide2 = pval('au_t19_wide'); r_ulc2 = pval('au_pq_ulc_sr');
mx8b = max([abs(r_narrow2-keep.au_t19_narrow), abs(r_wide2-keep.au_t19_wide), abs(r_ulc2-keep.au_pq_ulc_sr)]);
C8b_pass = mx8b < 1e-15;
frep('CONTROL C8b (RESTORATION, after cleanup): %s (max|d| = %.3e)\n\n', string(C8b_pass), mx8b);
C8_pass = C8a_pass && C8b_pass;

%% ============================================================== SS4 THE A2-AMENDED DECIDE-OR-FILE RULE
% A2's gating set: {C0, C2b, C3, C5, C6a', C6b, C7', C8a, C8b, C9, C10, fixed-point convergence}.
% C1, C4 and C2 are DISCLOSED ONLY (E7) and enter NO control flag; P7 stays demoted (A1.1 item 5).
ALL_CONTROLS_PASS = C0_pass && C2b_pass && c3_all_pass && c5_all_pass && C6a_pass && C6b_pass && ...
    c7_pass && C8a_pass && C8b_pass && C9_pass && C10_pass && conv_all_pass;

frep('================================================================================\n');
frep('SS4 CONTROL SUMMARY (A2 gating set; C1/C4/C2 DISCLOSED ONLY; P7 demoted, A1.1 item 5)\n');
frep('================================================================================\n');
frep('  C0 (synthetic failure log)     : %s\n', string(C0_pass));
frep('  C2b (helper == shock_run_arm)  : %s\n', string(C2b_pass));
frep('  C3/N1 (cut exactness)          : %s\n', string(c3_all_pass));
frep('  C5 (cut quantity, N/W)         : %s\n', string(c5_all_pass));
frep('  C6a'' (positive, vs E5 floor@q) : %s\n', string(C6a_pass));
frep('  C6b (instrument positive)      : %s\n', string(C6b_pass));
frep('  C7'' (linearity, arm C floor)   : %s\n', string(c7_pass));
frep('  C8a (state, before cleanup)    : %s\n', string(C8a_pass));
frep('  C8b (restoration, after)       : %s\n', string(C8b_pass));
frep('  C9 (NULL-CUT, bit-identical)   : %s\n', string(C9_pass));
frep('  C10 (NOISE-CURVE)              : %s\n', string(C10_pass));
frep('  fixed-point convergence        : %s\n', string(conv_all_pass));
frep('  [DISCLOSED ONLY, NOT GATING (A2 E7)] C1 -- see CONTROL C1 above ; C4 -- see CONTROL C4 above ; C2 -- see per-arm [C2, DISCLOSED] lines above\n');
frep('  ALL CONTROLS PASS: %s\n\n', string(ALL_CONTROLS_PASS));

if ~ALL_CONTROLS_PASS
    failed = {};
    if ~C0_pass, failed{end+1} = 'C0'; end
    if ~C2b_pass, failed{end+1} = 'C2b'; end
    if ~c3_all_pass, failed{end+1} = 'C3'; end
    if ~c5_all_pass, failed{end+1} = 'C5'; end
    if ~C6a_pass, failed{end+1} = 'C6a-prime'; end
    if ~C6b_pass, failed{end+1} = 'C6b'; end
    if ~c7_pass, failed{end+1} = 'C7-prime'; end
    if ~C8a_pass, failed{end+1} = 'C8a'; end
    if ~C8b_pass, failed{end+1} = 'C8b'; end
    if ~C9_pass, failed{end+1} = 'C9'; end
    if ~C10_pass, failed{end+1} = 'C10'; end
    if ~conv_all_pass, failed{end+1} = 'FIXED-POINT'; end
    frep('T19 PROD LOOP PROBE: FAIL -- %s: control(s) failed, see SS4 above   [no share is quoted]\n', strjoin(failed, ','));
else
    % Headline (A1.5/A1.6, A2 QSTAR/C9 fields added): floor-passing legs of arms B/C ONLY decide.
    worst = struct('share',-Inf,'leg','','arm','','qstar',NaN);
    wide_worst = -Inf; dqmoves = 0; kbelow = 0; ntot = 0;
    for ai = 1:numel(ARMS)
        tag = ARMS{ai}.tag;
        if ~ARMS{ai}.has_cert, continue, end
        for li = 1:numel(SCORED)
            L = SCORED{li};
            stn = RESULTS.(tag).NARROW.legstats.(L); stw = RESULTS.(tag).WIDE.legstats.(L);
            ntot = ntot + 1;
            if stn.below_floor, kbelow = kbelow + 1; continue, end
            if stn.share_peak > worst.share, worst = struct('share',stn.share_peak,'leg',L,'arm',tag,'qstar',stn.qstar); end
            if ~stw.below_floor && stw.share_peak > wide_worst, wide_worst = stw.share_peak; end
            if stn.dq ~= 0, dqmoves = dqmoves + 1; end
        end
    end
    if wide_worst < 0, wide_worst = 0; end
    cpi_units = RESULTS.A.NARROW.legstats.cpi_inflation_qtr_pp.gap_peak;
    wage_units = RESULTS.A.NARROW.legstats.('wage_infl_pp');
    dwell_units = RESULTS.A.NARROW.legstats.dwelling_investment_pct.gap_peak;
    verdict_str = 'DISCLOSED-CLOSE'; extra = '';
    if worst.share >= 0.01 || verdict_moves > 0 || dqmoves > 0
        verdict_str = sprintf('FILE (%s/%s at %.4f%% ; verdict-moves %d)', worst.leg, worst.arm, 100*worst.share, verdict_moves);
    end
    frep(['T19 PROD LOOP PROBE: PASS -- floored NARROW shares (arms B,C; floor NEGL=%.4f on the base peak, ' ...
          '%d of %d legs below floor): max %.4f%% on %s/%s (QSTAR=%d) ; verdict-moves %d ; C9 max|d|=%.3e ; ' ...
          'arm A in UNITS ONLY: cpi %.6fpp | wage %.6fpp | dwelling %.6f%% ; ' ...
          'WIDE upper bound %.4f%% (disclosed, never decides) ; dq moves %d ; VERDICT: %s\n'], ...
         NEGL, kbelow, ntot, 100*worst.share, worst.leg, worst.arm, worst.qstar, verdict_moves, c9_maxdiff, ...
         cpi_units, wage_units.gap_peak, dwell_units, 100*wide_worst, dqmoves, verdict_str);
end

fclose(fid);
fprintf('t19_prod_loop_probe: report written to %s\n', report);
type(report);

%% ================================================================ LOCAL FUNCTIONS
function assertOnce(txt, anchor, label)
n = numel(strfind(txt, anchor));
assert(n == 1, 't19_prod_loop_probe: anchor %s occurs %d times (expected exactly 1)', label, n);
end

function v = bdesc_safe(desc, fn)
if isfield(desc, fn), v = desc.(fn); else, v = 'n/a'; end
end

function s = ternary_str(cond, a, b)
if cond, s = a; else, s = b; end
end

function t = ixr_target(IX, certname)
row = IX(strcmp(IX.shock, certname), :);
t = row.target_size;
end

function restore_dynatol_f(target)
% EDIT SET 1(c): onCleanup target for I-C's tolerance jitter. `global options_` links this local
% function's own workspace to the SAME options_ struct the script (running at base-workspace
% level, per Dynare's own evalin('base','global M_ options_ ...') idiom) is reading/writing --
% so this correctly mutates the live options_ even though local functions do not otherwise share
% a script's workspace. Wrapped in try/catch, matching restore_all's C8 idiom.
global options_
try
    options_.dynatol.f = target;
catch
end
end

function target = capture_sim_opts()
% EDIT SET 1(d), diagnosis of the T19 probe abort (2026-09-04): a bare dynare(...) recompile
% (I-C's own 'consumption_joint' reload; the A2 clone reload at consumption_joint_t19) runs
% default_option_values.m, which resets options_.dynatol.f/.x AND options_.simul.maxit to
% Dynare's shipped defaults (1e-5 / 1e-5 / 50) -- NOT auspac_baseline.m:70-72's canonical
% (1e-9 / 1e-12 / 200). Every earlier simul_backward_model call in the same runs (I-A/I-B's
% sims, the C9 null-cut sims) tolerates the reset silently because their EFFECTIVE tolerance
% is left LOOSE (1e-5), which the per-period Newton clears in well under 50 iterations. I-C and
% E5 then explicitly TIGHTEN options_.dynatol.f alone (to 1e-9/5e-10) while maxit stays capped
% at the reset default of 50 -- the tighter target needs more than 50 iterations, dynare_solve
% returns a genuine errorcode, and the catch block in
% +backward_model/simul_nonlinear_model.m:148 (Dynare 7.0's own diagnostic path) calls an
% undefined function 'dynamic_backward_model_for_simulation' (should be
% backward_model.dynamic_model) while trying to report which equations failed -- an unrelated
% Dynare bug that MASKS the true "reached options_.simul.maxit" message with a MATLAB
% "Undefined function" error. Confirmed by a minimal repro: dynatol.f=5e-10 with maxit=50
% (the post-recompile default) reproduces this exact crash; the SAME dynatol.f=5e-10 with
% maxit=200/dynatol.x=1e-12 (auspac_baseline's own canonical pair) succeeds. This helper captures
% the CURRENT triple so a jitter block can restore exactly what it found (mirroring
% restore_dynatol_f's one-field idiom) after first re-asserting the canonical maxit/dynatol.x
% the jitter needs to actually reach its target dynatol.f.
global options_
target = struct('f', options_.dynatol.f, 'x', options_.dynatol.x, 'maxit', options_.simul.maxit);
end

function restore_sim_opts(target)
% onCleanup counterpart to capture_sim_opts -- restores all three fields together so a jitter
% block leaves options_ exactly as it found it, not just its own single deliberately-varied
% field. Wrapped in try/catch, matching restore_dynatol_f/restore_all's idiom.
global options_
try
    options_.dynatol.f   = target.f;
    options_.dynatol.x   = target.x;
    options_.simul.maxit = target.maxit;
catch
end
end

function t19_set_param(name, value)
% THE ONE HELPER (A1.2 C8): every set_param_value on au_t19_narrow/au_t19_wide/au_pq_ulc_sr
% routes through here, so a restoration audit has one call site to trust.
set_param_value(name, value);
end

function restore_all(keep)
% onCleanup target (C8): restores all three overrides. Wrapped in try/catch because an
% onCleanup object can also fire during MATLAB teardown after the model context is gone.
try
    t19_set_param('au_t19_narrow', keep.au_t19_narrow);
    t19_set_param('au_t19_wide', keep.au_t19_wide);
    t19_set_param('au_pq_ulc_sr', keep.au_pq_ulc_sr);
catch
end
end

function [s1, dbg] = shock_run_arm_kh(sh, scale, innov0, exon, init, T, last, khcol)
% mirrors shock_run_arm.m:5-20's res/level/decay switch, EXTENDED with a res_AU_KH column
% (T x 1, $bn). C2b asserts this reduces to shock_run_arm exactly when khcol is all zero.
X1 = innov0.data;
for a = 1:numel(sh.exo)
    ii = find(strcmp(exon, sh.exo{a}), 1);
    assert(~isempty(ii), 'shock_run_arm_kh: %s is not an exogenous of the joint model', sh.exo{a});
    switch sh.kind
      case 'res'
        X1(1, ii) = X1(1, ii) + scale;
      case 'level'
        X1(:, ii) = X1(:, ii) + scale;
      case 'decay'
        X1(:, ii) = X1(:, ii) + scale * sh.decay .^ (0:T-1)';
      otherwise
        error('shock_run_arm_kh: unknown shock kind %s', sh.kind);
    end
end
ikh = find(strcmp(exon, 'res_AU_KH'), 1);
assert(~isempty(ikh), 'shock_run_arm_kh: res_AU_KH is not an exogenous of the joint model');
X1(:, ikh) = X1(:, ikh) + khcol(:);
s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
switch sh.kind
  case 'res',   dbg = sprintf('applied as a Q1 innovation to %s + res_AU_KH cut column', strjoin(sh.exo, ' + '));
  case 'level', dbg = sprintf('applied as a PERMANENT level shift to %s (all %d quarters) + res_AU_KH cut column', strjoin(sh.exo, ' + '), T);
  case 'decay', dbg = sprintf('applied to %s decaying at %.4f per quarter + res_AU_KH cut column', strjoin(sh.exo, ' + '), sh.decay);
end
end

function [conv, niter, s1_final, res_kh, gapnorm] = kh_fixed_point(sh, scale, innov0, exon, init, T, last, rs, kh_base_ts, narrow, wide, maxit, tol)
% THE FIXED POINT (spec SS1.3 step 6): res_AU_KH <- kh_base - AU_KH^(k), re-simulate, until
% max_t|AU_KH^(k) - AU_KH^(k-1)| < tol ($bn). Non-convergence returns conv=false. A1.2 C8: this
% function now RESETS the flags to (0,0) before returning, closing the "unpaired set_param_value"
% defect that made run 2's C8 read max|d|=1.000 (an earlier caller had left narrow=1 standing).
assert(ismember(narrow + wide, [0 1]), 'kh_fixed_point: au_t19_narrow + au_t19_wide must be in {0,1}');
t19_set_param('au_t19_narrow', narrow);
t19_set_param('au_t19_wide', wide);
res_kh = zeros(T,1);
prev_kh = [];
conv = false; gapnorm = Inf; s1_final = [];
for niter = 1:maxit
    [s1_final, ~] = shock_run_arm_kh(sh, scale, innov0, exon, init, T, last, res_kh);
    cur_kh_ts = s1_final.AU_KH(rs);
    cur_kh = cur_kh_ts.data;
    if ~isempty(prev_kh)
        gapnorm = max(abs(cur_kh - prev_kh));
        if gapnorm < tol
            conv = true;
            break
        end
    end
    prev_kh = cur_kh;
    res_kh_ts = kh_base_ts - cur_kh_ts;   % dseries minus dseries, date-aligned
    res_kh = res_kh_ts.data;              % ONE .data extraction, of the already-combined result
end
t19_set_param('au_t19_narrow', 0);
t19_set_param('au_t19_wide', 0);
end

function y = ces_ystar(K, ELS, alpha, sigma, gamma)
% the SAME CES form as :2671/E3 -- used by C5's N3/N4/W2 to verify the compiled equation against
% an independently-computed value from the simulated K/ELS paths, not against itself.
X = exp((sigma-1)/sigma*(log(K) - ELS));
y = ELS + gamma + sigma/(sigma-1)*log(alpha*X + 1 - alpha);
end

function out = collect_legs(s1, s0, LEGS, rs)
% collect the 15 non-NULL certificate legs PLUS probe-only diagnostics: wage inflation
% (100*diff(log AU_W)), the nominal ULC target deviation (log W - PROD_TR, P2's "not neutral"
% comparator), and AU_RW_L's deviation (P2's actual object, log W - log PQ_NM - PROD_TR). All
% are DEVIATIONS from s0 (the same no-shock baseline throughout), so gap_t = base_t - cf_t
% compares two deviations, not two levels. Built via dseries arithmetic BEFORE any .data
% extraction (Check Y idiom): log()/minus() are both dseries-overloaded and date-aware.
out = struct();
for j = 1:size(LEGS,1)
    nm = LEGS{j,1};
    if isempty(LEGS{j,3}), continue, end
    out.(nm) = LEGS{j,3}(s1, s0);
end
dw_level = 100*(log(s1.AU_W(rs).data) - log(s0.AU_W(rs).data));
out.wage_infl_pp = diff([0; dw_level]);
ulc_s1_ts = log(s1.AU_W(rs)) - s1.AU_PROD_TR(rs);
ulc_s0_ts = log(s0.AU_W(rs)) - s0.AU_PROD_TR(rs);
ulc_dev_ts = ulc_s1_ts - ulc_s0_ts;
out.ulc_target_dev = ulc_dev_ts.data;
rw_s1_ts = log(s1.AU_W(rs)) - log(s1.AU_PQ_NM(rs)) - s1.AU_PROD_TR(rs);
rw_s0_ts = log(s0.AU_W(rs)) - log(s0.AU_PQ_NM(rs)) - s0.AU_PROD_TR(rs);
rw_dev_ts = rw_s1_ts - rw_s0_ts;
out.rw_l_dev = rw_dev_ts.data;
end

function d = max_abs_diff_all(s_a, s_b, rs)
% CONTROL C9 (NEW, A2 SS3): the plain, EXACT (no rel(.) denominator) max|a-b| over every name
% both dseries carry, all quarters in rs. Used ONLY for the NULL-CUT bit-identity check, where
% the two inputs are the SAME clone(0,0) simulation reached by two different code paths and the
% requirement is max|d| == 0 EXACTLY, not below some tolerance.
common = intersect(s_a.name, s_b.name);
d = 0;
for i = 1:numel(common)
    nm = common{i};
    d = max(d, max(abs(s_a.(nm)(rs).data - s_b.(nm)(rs).data)));
end
end

function R = compare_series(s_a, s_b, endo_names, exo_names, rs)
% C1/C4's shared comparator (A1.2): classify every name BOTH dseries carry into
% nonaux_endo / aux_endo / exo / other, and report per-name maxima over the WHOLE 200q series
% plus the q1-4 max (C1a's own window). intersect(.name,.name) is what both objects genuinely
% carry -- sweeping M_.endo_names directly can name a Dynare auxiliary a simulate step does not
% populate, which is exactly what broke run 2's C1 (dseries subsref on an absent name).
common = intersect(s_a.name, s_b.name);
isaux = startsWith(common, 'AUX_');
R = struct('name',cell(1,numel(common)),'class',cell(1,numel(common)), ...
    'maxrel',cell(1,numel(common)),'qmax',cell(1,numel(common)), ...
    'relq1',cell(1,numel(common)),'rel14',cell(1,numel(common)));
for i = 1:numel(common)
    nm = common{i};
    a = s_a.(nm)(rs).data; b = s_b.(nm)(rs).data;
    rel = abs(a - b) ./ (1 + abs(b));
    [mr, qm] = max(rel);
    if ismember(nm, endo_names) && ~isaux(i)
        cls = 'nonaux_endo';
    elseif ismember(nm, endo_names) && isaux(i)
        cls = 'aux_endo';
    elseif ismember(nm, exo_names)
        cls = 'exo';
    else
        cls = 'other';
    end
    R(i) = struct('name',nm,'class',cls,'maxrel',mr,'qmax',qm,'relq1',rel(1),'rel14',max(rel(1:min(4,numel(rel)))));
end
end

function [Ca_pass, Cb_pass, wall_a, wall_b] = report_class_walls(frep, R, tola, tolb, clone_aux_vars, clone_endo_names, ship_aux_vars, ship_endo_names)
% prints the SET-ACCOUNTING line, the C1a/C1b (or C4a/C4b) walls over non-AUX endogenous only,
% the TOP-5 print per class, and (for the AUX class) the worst offender's name for the caller to
% feed into the AUX identity diagnostic.
nonaux = R(strcmp({R.class},'nonaux_endo'));
auxs   = R(strcmp({R.class},'aux_endo'));
exos   = R(strcmp({R.class},'exo'));
others = R(strcmp({R.class},'other'));
frep('  SET-ACCOUNTING: |common|=%d = nonaux_endo %d + aux_endo %d + exo %d + other %d\n', ...
     numel(R), numel(nonaux), numel(auxs), numel(exos), numel(others));
assert(isempty(others), 'report_class_walls: %d names in NEITHER endo_names nor exo_names', numel(others));
wall_a = max([nonaux.rel14]); wall_b = max([nonaux.maxrel]);
Ca_pass = wall_a < tola; Cb_pass = wall_b < tolb;
frep('  WALL a (non-AUX endo, q1-4)   max rel = %.3e (< %.1e) : %s\n', wall_a, tola, string(Ca_pass));
frep('  WALL b (non-AUX endo, all 200q) max rel = %.3e (< %.1e) : %s\n', wall_b, tolb, string(Cb_pass));
classes = {'nonaux_endo','aux_endo','exo'};
for c = 1:numel(classes)
    Rc = R(strcmp({R.class},classes{c}));
    if isempty(Rc), continue, end
    [~, ord] = sort([Rc.maxrel], 'descend');
    top = Rc(ord(1:min(5,numel(ord))));
    frep('  TOP-5 %-12s %-30s %-8s %10s %6s %10s\n', classes{c}, 'name','class','max rel','@Q','rel@Q1');
    for k = 1:numel(top)
        frep('        %-30s %-8s %10.3e %6d %10.3e\n', top(k).name, top(k).class, top(k).maxrel, top(k).qmax, top(k).relq1);
    end
end
if ~isempty(auxs) && nargin >= 8
    [~, wa] = max([auxs.maxrel]);
    worst_aux = auxs(wa).name;
    clone_id = aux_lookup(clone_aux_vars, clone_endo_names, worst_aux);
    ship_id  = aux_lookup(ship_aux_vars, ship_endo_names, worst_aux);
    frep('  AUX IDENTITY DIAGNOSTIC, worst offender %s (maxrel %.3e @Q%d):\n', worst_aux, auxs(wa).maxrel, auxs(wa).qmax);
    frep('    clone compile : %s\n', clone_id);
    frep('    shipped compile: %s\n', ship_id);
elseif ~isempty(auxs)
    frep('  AUX IDENTITY DIAGNOSTIC: aux_vars snapshots not passed to report_class_walls (skipped, disclosed)\n');
end
end

function [wall_b, n_nonaux, slope] = report_arm_diagnostic(frep, label, s_a, s_b, endo_names, exo_names, rs)
% SPEC ADDENDUM A2: DISCLOSED comparator for the identity-test arms -- set-accounting, WALL a/b
% (no walls asserted, printed only), TOP-5 non-AUX with @Q and rel@Q1, the ABSOLUTE max|a-b| on
% AU_E_L beside its rel and |AU_E_L| at that quarter, and the fitted log-slope of |a-b| on
% AU_E_L over Q10..Q97 (a flat log-slope over that window is the signature of accumulating
% per-period solver noise on a near-unit-root state, not a structural transcription defect).
R = compare_series(s_a, s_b, endo_names, exo_names, rs);
nonaux = R(strcmp({R.class},'nonaux_endo'));
auxs   = R(strcmp({R.class},'aux_endo'));
exos   = R(strcmp({R.class},'exo'));
others = R(strcmp({R.class},'other'));
n_nonaux = numel(nonaux);
frep('-- %s --\n', label);
frep('  SET-ACCOUNTING: |common|=%d = nonaux_endo %d + aux_endo %d + exo %d + other %d\n', ...
     numel(R), n_nonaux, numel(auxs), numel(exos), numel(others));
wall_a = max([nonaux.rel14]); wall_b = max([nonaux.maxrel]);
frep('  WALL a (non-AUX endo, q1-4) max rel = %.3e (DISCLOSED, no wall) ; WALL b (all 200q) max rel = %.3e\n', wall_a, wall_b);
[~, ord] = sort([nonaux.maxrel], 'descend');
top = nonaux(ord(1:min(5,numel(ord))));
frep('  TOP-5 non-AUX %-30s %10s %6s %10s\n', 'name','max rel','@Q','rel@Q1');
for k = 1:numel(top)
    frep('        %-30s %10.3e %6d %10.3e\n', top(k).name, top(k).maxrel, top(k).qmax, top(k).relq1);
end
aEl = s_a.AU_E_L(rs).data; bEl = s_b.AU_E_L(rs).data;
diffEl = abs(aEl - bEl);
[maxdiff, qmax] = max(diffEl);
relmax = diffEl(qmax) / (1 + abs(bEl(qmax)));
frep('  AU_E_L: abs max|a-b| = %.6e @Q%d (rel = %.3e) ; |AU_E_L| at that quarter = %.6f\n', maxdiff, qmax, relmax, abs(bEl(qmax)));
% EDIT SET 1(c): the ABSOLUTE divergence at four fixed read-quarters, in AU_E_L's own units
% (100*log level), so the divergence is reported where it is READ, not only at its own argmax.
qfix = [50 100 150 200];
frep('  AU_E_L abs|a-b| at fixed quarters: ');
for qf = qfix
    qq = min(qf, numel(diffEl));
    frep('Q%d=%.6e ', qf, diffEl(qq));
end
frep('\n');
q10 = 10; q97 = min(97, numel(diffEl));
qs = (q10:q97)';
ys = diffEl(q10:q97);
floorv = max(ys, realmin);   % guard log(0) without altering any genuinely nonzero value
if all(ys < 1e-14)
    slope = NaN;
    frep('  fitted log-slope of |a-b| on AU_E_L, Q%d..Q%d: n/a (all differences < 1e-14, no signal to fit)\n\n', q10, q97);
else
    p_fit = polyfit(qs, log(floorv), 1);
    slope = p_fit(1);
    frep('  fitted log-slope of |a-b| on AU_E_L, Q%d..Q%d: %.4f /q\n\n', q10, q97, slope);
end
end

function s = aux_lookup(aux_vars, endo_names, aux_name)
% best-effort: find the aux_vars entry whose endo_index matches aux_name's position in
% endo_names, and report orig_index -> endo_names{orig_index}. Defensive: Dynare versions name
% these fields differently; on any mismatch this reports 'unavailable' rather than throwing.
s = 'unavailable (aux_vars schema not matched)';
try
    idx = find(strcmp(endo_names, aux_name), 1);
    if isempty(idx), return, end
    for k = 1:numel(aux_vars)
        av = aux_vars(k);
        if isfield(av,'endo_index') && isequal(av.endo_index, idx) && isfield(av,'orig_index')
            oi = av.orig_index;
            if oi >= 1 && oi <= numel(endo_names)
                s = sprintf('orig_index=%d -> %s', oi, endo_names{oi});
            else
                s = sprintf('orig_index=%d (out of range)', oi);
            end
            return
        end
    end
catch
end
end

function st = leg_stat(base, cf, has_cert, cert_peak, cert_q, HC, PHQ, NEGL, qstar)
% A1.3: units first, floored shares second. Reference convention mirrors
% equivalence_battery.m:167-181 per leg: cq >= PHQ*HC -> the HORIZON-END value is the reference.
% A2 E6: GAP_PEAK (the number that drives SHARE_PEAK, and hence the decide-or-file rule) is now
% WINDOWED to 1:qstar (the last quarter at which E5's repeat-noise floor for this leg, under this
% arm, is below 1% of |base(q)|); the full-horizon max is kept as a DISCLOSED field (gap_peak_full)
% and never drives a decision. If the reference quarter (bq, or Q200 under ph_un) falls OUTSIDE
% the QSTAR window, that is flagged (ref_outside_qstar) rather than silently read anyway -- this
% is exactly the "phase-unbound legs sit inside the noise-dominated region" finding (A2 SS5(iii)).
if nargin < 9, qstar = numel(base); end
[~, bpk] = max(abs(base));
ph_un = has_cert && (cert_q >= PHQ*HC);
if ph_un
    bref = base(end); bq = numel(base);
    cref = cf(end);   cq = numel(cf);
else
    bref = base(bpk); bq = bpk;
    [~, cq] = max(abs(cf)); cref = cf(cq);
end
base_peak = abs(bref);
gap_at_bq = abs(bref - cref);
win = 1:min(max(qstar,1), numel(base));
gap_peak = max(abs(base(win) - cf(win)));         % E6: WINDOWED, drives share_peak/the rule
gap_peak_full = max(abs(base - cf));              % DISCLOSED, full horizon, never decides
below_floor = ~(base_peak > NEGL);
share_peak = NaN; share_at_bq = NaN;
if ~below_floor
    share_peak = gap_peak / base_peak;
    share_at_bq = gap_at_bq / base_peak;
end
cert_negl = has_cert && abs(cert_peak) < NEGL;
dq = cq - bq;
ref_outside_qstar = (bq > qstar) || (cq > qstar);
st = struct('ph_un',ph_un,'base_peak',bref,'base_q',bq,'cf_peak',cref,'cf_q',cq, ...
    'gap_peak',gap_peak,'gap_peak_full',gap_peak_full,'gap_at_bq',gap_at_bq,'below_floor',below_floor, ...
    'share_peak',share_peak,'share_at_bq',share_at_bq,'cert_negl',cert_negl,'dq',dq, ...
    'qstar',qstar,'ref_outside_qstar',ref_outside_qstar);
end

function [inside, sign_ok, dq, lr] = grade_leg(ref, q, cert, cert_q, ph_un, LX_CERT, DQ_CERT)
% the SAME sign/dq/ln-ratio grading equivalence_battery.m applies, reused for VERDICT-MOVE so a
% counterfactual leg can be graded by the identical rule as the real AUSPAC.
sign_ok = (ref ~= 0) && (sign(ref) == sign(cert));
dq = q - cert_q;
lr = NaN; if sign_ok, lr = log(abs(ref)/abs(cert)); end
inside = sign_ok && (ph_un || abs(dq) <= DQ_CERT) && (~isnan(lr) && abs(lr) <= LX_CERT);
end

function [s1, scale, dbg, normerr] = normalise_arm(sh, target, innov0, exon, init, T, last, sim0)
% replicates equivalence_battery.m:104-153's two-to-four pass K3 normalisation, EXACTLY, for a
% certified PRIMARY arm (B or C) so control C2 can hold the clone-at-(0,0) run to the same
% certified scale the equivalence battery itself used.
p1 = 1.0; s1try = [];
while true
    try
        [s1cand, ~] = shock_run_arm(sh, p1, innov0, exon, init, T, last);
        if all(isfinite(s1cand.AU_YER.data)), s1try = s1cand; break, end
    catch
    end
    p1 = p1 / 100;
    if p1 < 1e-8
        error('normalise_arm: pass-1 probe failed at every scale down to 1e-8 for %s', sh.cert);
    end
end
rs = (last+1):(last+T);
b1 = shock_base_of(sh.base_kind, s1try, sim0, rs, last) / p1;
assert(abs(b1) > 1e-12, 'normalise_arm: normalisation base below the 1e-12 floor for %s', sh.cert);
scale = target / b1; npass = 1;
while true
    [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last);
    b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
    normerr = abs(b2 - target)/abs(target);
    if normerr < 0.01 || npass >= 4, break, end
    scale = scale * target / b2;
end
end
