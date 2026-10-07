% nl6_t0 -- SPEC_NL6-C.md (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL6-C.md) Tier 0, sec2 items 1-5.
% CHANGES NO MODEL FILE. R0 (backward) only. Mirrors nl5_t0.m / nl2_a2_t0.m: dynare(...) from CWD auspac/model,
% auspac_baseline, simul_backward_model, shock_defs/shock_run_arm, lr_probe.m's own arm table idiom. dseries names
% are checked with ismember(nm, s.name) -- NEVER isfield on a dseries (always false; nl5_d3_controls.m:120).
%
% ⚠ CORRECTED (verifier read; the first cut of this script wrongly described AU_YEN's determination).
% AU_YEN IS endogenous in the compiled joint model TODAY, before any NL6 row lands: consumption_joint.mod
% declares it in its own `var` block and gives it a real identity law, cherrypicked from
% simulation/identities/model.inc: `AU_YEN = (AU_EN_C+AU_EN_IB+AU_EN_IH+AU_EN_G+AU_EN_IG+AU_EN_X-AU_EN_M)*
% AU_YER/(AU_HH_COR+AU_IB+AU_IH+AU_G+AU_IG+AU_X-AU_M)`, the nominal-GDP(E) identity. fiscal.mod (fiscal.mod:204)
% and financial.mod (this row) declare it/AU_SHE_X/AU_SHE_M `varexo` for their OWN standalone, block-local
% compiles ONLY -- Dynare's `aggregate.m` (called by model/build_joint.m) makes any name that is the LHS of an
% equation ANYWHERE in the merged cherrypicked set endogenous, overriding a block's local varexo declaration
% of that same name. So AU_YEN, AU_SHE_X and AU_SHE_M are ALL genuinely live, model-determined objects in the
% compiled auspac. auspac_baseline.m's generic terminal-value default for exogenous levels it does not name explicitly
% never applies to any of the three, because all three are endogenous in the joint model to begin with. Items 1,
% 2 and 4 below MEASURE what the compiled identity actually does on the R0
% no-shock baseline and under six shocks; none of them predicts the answer.
%
% ⭐ AMENDMENT 2 (SPEC_NL6-C.md sec A2.1, R111, 2026-09-27): item 2's STOP line is RESTATED. The
% reference is now the momentum path M(t) (a quadratic OLS fit to d_2..d_8, extrapolated to t=1),
% not the constant trend n -- a smooth decelerating decay would otherwise read as a false seam.
% Shat = E(8) - M(8), computed by nl6_seam_stat.m (the SINGLE SOURCE this script shares with
% nl6_c1c_controls.m). STOP iff |Shat| > 0.5; a validity control FC (seam-free anchors t0=2,3)
% must also VALIDATE (max|Shat(t0)| <= 0.25) or the STOP line's own absence-of-seam reading is
% not trustworthy. Two controls prove the code path has power: PC-A (a synthetic, arithmetic-only
% level step -- no model re-run) and PC-M (a genuinely model-propagated seam, the
% AUSPAC_RES_CARRY=none arm, yen_seam_probe.m's own idiom). The legacy quantity |d_1| (the old
% item 2's STOP line) is now printed as REPORTED ONLY, per Amendment 2's own finding that it is
% no longer a STOP.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl6_t0: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks'));
global M_ options_ %#ok<NUSED>
T = 200;
out = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl6_t0.txt');
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl6_t0 | %s | SPEC_NL6-C.md sec2 Tier 0 | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);

% ================================================================= COMPILE + PARAMETERS (READ, never typed)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod');
frep('consumption_joint.mod %s\n', strtrim(sha));
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

% au_pi_ss is ALREADY a live compiled parameter (financial.m:1038, set before C1c's row -- SPEC_NL6-C.md sec1
% C1c's "intentional earlier duplicate" note is about a DIFFERENT, not-yet-built, call site). au_g_y is NOT
% yet compiled (C1c has not landed): read the SAME auspac_bgp_rate() function C1c will assign it from, the
% single source of truth for the auspac's own BGP (register R69), never typed here.
pi_ss = P('au_pi_ss'); assert(~isempty(pi_ss) && isfinite(pi_ss), 'nl6_t0: au_pi_ss not live in the compiled model');
g_y = auspac_bgp_rate();
n_bgp = g_y + pi_ss;   % SPEC_NL6-C.md sec0: "n = g_y + pi_ss = 1.1776175 %/q"
Dbar_ss = exp(-n_bgp/100);   % SPEC_NL6-C.md sec0: "e^(-n/100) = 0.9882929"
phi_fo = P('au_phi_fo');
frep('PARAMS (M_.params of the compiled auspac; g_y from auspac_bgp_rate(), the D1-precedent single source):\n');
frep('  au_pi_ss=%.7f  g_y=auspac_bgp_rate()=%.7f  n=g_y+pi_ss=%.7f  Dbar_ss=exp(-n/100)=%.7f  au_phi_fo=%.6f\n', ...
     pi_ss, g_y, n_bgp, Dbar_ss, phi_fo);
spec_n = 1.1776175; spec_D = 0.9882929;
frep('  spec sec0 cross-check: |n - 1.1776175| = %.3e | |Dbar_ss - 0.9882929| = %.3e (STOP, do not proceed on stale numbers, if either is not tiny)\n', ...
     abs(n_bgp - spec_n), abs(Dbar_ss - spec_D));
assert(abs(n_bgp - spec_n) < 1e-3 && abs(Dbar_ss - spec_D) < 1e-6, ...
    'nl6_t0: compiled g_y/au_pi_ss diverge from SPEC_NL6-C.md sec0''s Live n / Dbar_ss -- STOP');

% ================================================================= R0 no-shock baseline
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = simul_backward_model(initB, T, innov0B);
rs = (lastB+1):(lastB+T);
assert(max(abs(s0.AU_PITAR_DEV(rs).data)) < 1e-12, 'nl6_t0: AU_PITAR_DEV is not zero on the R0 baseline -- the fixed-PITAR_DEV=0 reading of item 1/2 fails');
YEN0 = s0.AU_YEN(lastB:lastB).data; YENf = [YEN0; s0.AU_YEN(rs).data];   % index 1 = launch, 2..T+1 = quarters 1..T

% ================================================================= T0 ITEM 1: epsilon (Q161-200 mean)
frep('\n================================================================================\nT0(1) epsilon = mean over Q161-200 of [100*Delta(log YEN) - (g_y+pi_ss+PITAR_DEV)] on the no-shock R0 path\n');
dlogYEN = 100*diff(log(YENf));   % dlogYEN(k) = quarter k's growth, k=1..T
win = 161:200;
eps_val = mean(dlogYEN(win) - n_bgp);   % PITAR_DEV == 0 asserted above
frep('  100*Delta(log YEN) over Q161-Q200: mean=%.6f min=%.6f max=%.6f\n', ...
     mean(dlogYEN(win)), min(dlogYEN(win)), max(dlogYEN(win)));
frep('  epsilon = %.6f %%/q  (n = %.6f %%/q)\n', eps_val, n_bgp);
frep('  MEASURED, not assumed: AU_YEN IS endogenous in the compiled model (identities/model.inc''s own nominal-\n');
frep('  GDP(E) identity, cherrypicked into consumption_joint.mod -- see the header note), so this is a DIRECT\n');
frep('  READ of what that identity''s own compiled dynamics do to AU_YEN on the R0 no-shock baseline, not an\n');
frep('  artefact of AU_YEN being held at a constant value. epsilon != 0 reflects the identity''s own real\n');
frep('  behaviour (nominal component growth net of AU_YER''s real growth); epsilon == 0 would mean the identity\n');
frep('  happens to track n exactly on this window. Neither is assumed.\n');

% ================================================================= T0 ITEM 2: Shat, the AMENDMENT 2 / R111 STOP line
% (SPEC_NL6-C.md sec A2.1; [superseded, AMENDMENT 2] the old D_1 - Dbar_1 / 100*log(YEN_1/YEN_0) vs n reading below)
frep('\n================================================================================\nT0(2) Shat -- the AMENDMENT 2 (R111) STOP line: E(8) - M(8), M(t) the quadratic-OLS momentum fit to d_2..d_8\n');
addpath(fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26'));   % nl6_seam_stat.m, the single source
YEN_hist10 = s0.AU_YEN((lastB-9):lastB).data;             % t = -9..0 (10 points -> 9 history growth rates)
dlogYEN_hist = 100*diff(log(YEN_hist10));                 % raw growth, t = -8..0 (9 values), last one is t=0
dlogYEN_pct_vec = [dlogYEN_hist(end), dlogYEN(1:10)'];    % 11 entries: t=0 (REPORTED only), then t=1..10
[Shat, FC, M_mom, dvec, Evec, si] = nl6_seam_stat(dlogYEN_pct_vec, n_bgp); %#ok<ASGLU>
frep('  E(t), t=1..10: %s\n', sprintf(' %+8.4f', Evec));
frep('  M(t), t=1..10 (momentum fit): %s\n', sprintf(' %+8.4f', M_mom));
frep('  d(t), t=1..10: %s\n', sprintf(' %+8.4f', dvec));
frep('  OLS coefficients (a,b,c) on t=2..8: %s\n', sprintf(' %+.6f', si.ols_coef));
frep('  Shat = E(8) - M(8) = %.6f  (arithmetic self-check |Shat - (d_1-P(1))| = %.3e, must be < 1e-12)\n', ...
     Shat, si.agree_diff);
frep('  FC (validity control): Shat(t0=2) = %.6f | Shat(t0=3) = %.6f  (VALID iff max|.| <= %.2f)\n', ...
     si.FC2, si.FC3, si.b/2);
frep('  STOP iff |Shat| > %.2f : fires = %s | FC VALID = %s\n', si.b, string(si.stop), string(si.valid));
assert(~si.stop, 'nl6_t0: T0(2) Shat STOP line FIRED (|Shat| = %.6f > %.2f) -- STOP, do not proceed', abs(Shat), si.b);
assert(si.valid, 'nl6_t0: T0(2) FC INVALID (max|Shat(t0)| > %.2f) -- the STOP line''s own absence-of-seam reading is not trustworthy -- STOP', si.b/2);
frep('  REPORTED (history, NOT a STOP; A2.1 reason 1): d_0 (legacy quantity |d_1| under the OLD reading) = %+.6f %%/q\n', si.d0);
histd = dlogYEN_hist - n_bgp;   % d_{-8}..d_0, 9 values, REPORTED per A2.1 reason 1
frep('  history d_{-8}..d_0 (REPORTED, 9 values): mean=%.6f sd=%.6f : %s\n', ...
     mean(histd), std(histd), sprintf(' %+8.4f', histd));
legacy_d1 = abs(dvec(1));
frep('  legacy |d_1| (the pre-Amendment-2 STOP quantity, |100*log(YEN_1/YEN_0) - n|) = %.6f %%/q -- REPORTED ONLY, no longer a STOP\n', legacy_d1);

% ---- PC-A: synthetic, ARITHMETIC-ONLY level step (no model re-run). A uniform level shift on
% YEN_t for all t >= 1 by exp(delta/100) enters d_1 ONCE (every d_2..d_10 is a ratio of two
% shifted values and is unaffected), so it must move Shat by EXACTLY delta -- if it does not, the
% code path is broken (SPEC_NL6-C.md sec A2.1 "Controls").
frep('\n  PC-A (synthetic step, arithmetic only): delta = +/- 2*b = +/- %.2f\n', 2*si.b);
pcA_ok = true;
for delta = [2*si.b, -2*si.b]
    dvec_pc = dlogYEN_pct_vec; dvec_pc(2) = dvec_pc(2) + delta;   % index 2 = t=1 (index 1 is t=0)
    [Shat_pc, ~, ~, ~, ~, ~] = nl6_seam_stat(dvec_pc, n_bgp);
    dS = Shat_pc - Shat;
    okd = abs(dS - delta) < 1e-10;
    frep('    delta=%+.2f : Delta(Shat) = %+.10f (want %+.2f) : %s\n', delta, dS, delta, string(okd));
    pcA_ok = pcA_ok && okd;
end
assert(pcA_ok, 'nl6_t0: PC-A FAILED -- the Shat code path does not respond exactly to a synthetic Q1 level step');

% ---- PC-M: model-propagated seam, the AUSPAC_RES_CARRY=none arm (yen_seam_probe.m's own env idiom,
% restored after). Predicted from P-Y1's printed E(t): Shat ~ -1.03, Shat(2) ~ -0.47 -- both flags
% should trip (NOT-PASS: STOP fires or FC INVALID). This shows the line is not blind to a real,
% model-propagated seam; it does not by itself show the line ISOLATES that class (A2.1's own limit).
frep('\n  PC-M (model-propagated seam, AUSPAC_RES_CARRY=none):\n');
oldcarry = getenv('AUSPAC_RES_CARRY'); hadcarry = true;
setenv('AUSPAC_RES_CARRY', 'none');
restore_pcm = onCleanup(@() restore_env_nl6t0('AUSPAC_RES_CARRY', oldcarry, hadcarry));
[initM, innov0M, ~, lastM] = auspac_baseline(T);
s0m = simul_backward_model(initM, T, innov0M);
YENm_hist10 = s0m.AU_YEN((lastM-9):lastM).data;
dlogYENm_hist = 100*diff(log(YENm_hist10));
YENm0 = s0m.AU_YEN(lastM:lastM).data; rsM = (lastM+1):(lastM+T);
YENmf = [YENm0; s0m.AU_YEN(rsM).data];
dlogYENm = 100*diff(log(YENmf));
dvecm_pct = [dlogYENm_hist(end), dlogYENm(1:10)'];
[Shat_m, FCm, ~, ~, ~, sim] = nl6_seam_stat(dvecm_pct, n_bgp);
pass_pcm = (~sim.stop) && sim.valid;
frep('    Shat = %.6f (STOP fires = %s) | FC(2)=%.6f FC(3)=%.6f (VALID = %s)\n', ...
     Shat_m, string(sim.stop), sim.FC2, sim.FC3, string(sim.valid));
frep('    PC-M must read NOT-PASS: %s\n', string(~pass_pcm));
assert(~pass_pcm, 'nl6_t0: PC-M FAILED -- the AUSPAC_RES_CARRY=none arm PASSED the Shat line, which should have flagged it');
clear restore_pcm

% ================================================================= T0 ITEM 3: PE increments (ALGEBRA, not measured)
frep('\n================================================================================\nT0(3) PE increments of C1b, C1c, C1a -- ALGEBRA transcribed from SPEC_NL6-C.md, NOT computed here (the\n');
frep('spec''s own words: "used only to choose what Tier 0 measures ... not outcome predictions").\n');
frep('  C1a [PE] (sec1 C1a, NOT BUILT, R103 (C)): +1%% mining efficiency -> permanent FX gap approx -0.17%%\n');
frep('    (puts LR1/LR2''s exactness at risk); a 10%% AUD appreciation -> approx -0.8 pp/q of dividends at impact.\n');
frep('  C1b (sec1 C1b / sec6.4 disclosure, this row): AU_SHE_X/AU_SHE_M at launch (0.248496/0.228673) against\n');
frep('    au_w_x/au_w_m (0.25/0.23) is a -0.6%% share rescale; AU_X_GAP at launch = 0.01816 (history not gap-zero;\n');
frep('    R36 zeroes AU_TB_GAP itself, by fiat) gives a second-order launch difference from the old law of\n');
frep('    approx 0.004 pp -- both DISCLOSED launch increments, not steady-state PE algebra.\n');
frep('  C1c [PE] (sec2 "C1c no-shock"): "each 0.01 %%/q of epsilon gives about +0.6 pp of permanent NFA gap."\n');
frep('    [superseded in part, AMENDMENT 2 sec A2.2, R110]: EPSILON DOES NOT DECAY (yen_tail_probe_report.txt,\n');
frep('    measured over the FULL T=400 no-shock horizon, not just Q161-200): 0.0129 (Q41-80), 0.0223 (Q101-140),\n');
frep('    0.0261 (Q161-200, THIS item''s own window), 0.0290 (Q241-280), 0.0318 (Q361-400). The spec''s own\n');
frep('    0.6pp-per-0.01-of-epsilon pricing is right for the TAIL but OMITTED the launch momentum, which now\n');
frep('    carries the PEAK (A2.2''s own finding) -- G(accounting) is predicted Q8 in [1.6,2.6], peak in [1.8,3.0]\n');
frep('    within Q12-Q40, Q200 in [1.0,2.0] pp, and the Q200 gap is NOT closed (a T=400 arm REPORTS Q400).\n');
frep('    Item 1 above MEASURED epsilon on TODAY''s model (AU_YEN''s identity is UNCHANGED by C1c -- C1c only adds\n');
frep('    a NEW read of AU_YEN(-1)/AU_YEN inside AU_NFA_GDP''s dilution law, it does not touch AU_YEN''s own\n');
frep('    determination) at %.6f %%/q over Q161-200. Printed for the record, naive linear scaling only, NOT a\n', eps_val);
frep('    prediction of what C1c''s own compiled dilution law will show (the PE line is steady-state algebra; this\n');
frep('    epsilon is a single-window average, and the rising series above shows it is not even constant across\n');
frep('    windows): %.6f/0.01 * 0.6 = %.4f pp (the NAIVE, now-superseded scaling; nl6_c1c_controls.m measures\n', eps_val, eps_val/0.01*0.6);
frep('    G(t) properly, post-build, against the exact accounting law of A2.2).\n');

% ================================================================= T0 ITEM 4: six-arm Delta(log YEN) and dividend-share paths
% SIX ARMS, a DISCLOSED CHOICE (SPEC_NL6-C.md sec2 item 4 names "six arms" without listing them): the "default
% four" (eps_c, eps_i, eps_g, eps_s -- lr_probe.m:103's own term for the first four of its eight LR3 arms) PLUS
% eps_tp and eps_pQ_nm, EXCLUDING the eps_pibar_au/eps_ustar_B belief-family arms (nl5_t0.m's own precedent for
% treating that pair as a family rather than independent arms).
frep('\n================================================================================\nT0(4) six-arm paths of Delta(log YEN) and 100*au_phi_fo*(AU_GOS_M/AU_YEN) (mining-profit-share x foreign-owned\n');
frep('share, the C1a dividend-outflow object), SIX ARMS = the default four (eps_c/i/g/s) + eps_tp + eps_pQ_nm.\n');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
CLS = shock_defs('class');
pintxt = fileread(fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt'));
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); assert(~isempty(tpq), 'nl6_t0: pQ size');
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); assert(~isempty(ttp), 'nl6_t0: tp size');

A = struct('id', {}, 'exo', {}, 'kind', {}, 'size', {}, 'decay', {});
addA = @(A, id, exo, kind, sz, dec) [A, struct('id', id, 'exo', {exo}, 'kind', kind, 'size', sz, 'decay', dec)];
tmp = {'eps_c','';'eps_i','';'eps_g','';'eps_s','';'eps_tp','';'eps_pQ_nm',''};
for k = 1:size(tmp,1)
    ix = find(strcmp({CLS.cert}, tmp{k,1}) & strcmp({CLS.arm}, tmp{k,2}), 1);
    assert(~isempty(ix), 'nl6_t0: %s%s not in shock_defs(''class'')', tmp{k,1}, tmp{k,2});
    sh = CLS(ix);
    switch sh.cert
      case 'eps_tp',    sz = str2double(ttp{1});
      case 'eps_pQ_nm', sz = str2double(tpq{1}) / 100;
      otherwise,        sz = parse_imp(ctab, sh.cert, sh.arm);
    end
    A = addA(A, sh.cert, sh.exo, sh.kind, sz, sh.decay);
end
nA = numel(A);
frep('ARMS (%d):\n', nA);
for k = 1:nA
    frep('  ARMDEF | %-12s | kind=%-5s | size=%.8g | exo={%s}\n', A(k).id, A(k).kind, A(k).size, strjoin(A(k).exo, ','));
end

Q = [1 4 20 100 200]; divshare0 = 100*phi_fo*s0.AU_GOS_M(rs).data ./ s0.AU_YEN(rs).data;
frep('\nrow format: ARM | Delta log(YEN) %% (Q1/Q4/Q20/Q100/Q200) | Delta [100*phi_fo*GOS_M/YEN] pp (same quarters)\n');
frep('  BASELINE 100*phi_fo*GOS_M/YEN at Q1/Q4/Q20/Q100/Q200 = %s\n', sprintf(' %+9.4f', divshare0(Q)));
for k = 1:nA
    X1 = innov0B.data; ok_exo = true;
    for e = 1:numel(A(k).exo)
        ii = find(strcmp(exonB, A(k).exo{e}), 1);
        if isempty(ii), fprintf('nl6_t0: exogenous %s not in the backward model, arm %s SKIPPED\n', A(k).exo{e}, A(k).id); ok_exo = false; break, end
        X1(:, ii) = X1(:, ii) + A(k).size * shape_of(A(k), T);
    end
    if ~ok_exo, continue, end
    try
        s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
        if ~all(isfinite(s1.AU_YER(rs).data)), frep('  %-12s | non-finite GDP path -- SKIPPED\n', A(k).id); continue, end
    catch err
        frep('  %-12s | simul_backward_model threw: %s -- SKIPPED\n', A(k).id, err.message); continue
    end
    dlYEN = 100*(log(s1.AU_YEN(rs).data) - log(s0.AU_YEN(rs).data));
    divshare1 = 100*phi_fo*s1.AU_GOS_M(rs).data ./ s1.AU_YEN(rs).data;
    ddiv = divshare1 - divshare0;
    frep('  %-12s | dlogYEN%%%s | d[div.share]pp%s\n', A(k).id, sprintf(' %+8.4f', dlYEN(Q)), sprintf(' %+8.4f', ddiv(Q)));
end
frep('  NOTE: AU_YEN is endogenous (identities/model.inc''s own nominal-GDP identity -- see the header note), and\n');
frep('  none of these six arms perturbs the AU_YEN column of innov0 directly, so any dlogYEN%% printed above comes\n');
frep('  ENTIRELY through the compiled identity''s own inputs (nominal expenditure components, prices, AU_YER)\n');
frep('  responding to the shock -- MEASURED above, not predicted here either way. A reading of exactly 0 would\n');
frep('  itself be a finding (some channel into the identity is inert on this arm); a nonzero reading is the\n');
frep('  ordinary transmission SPEC_NL6-C.md sec0''s "Live-graph change [I]" names C1b/C1c as making newly RELEVANT\n');
frep('  to NFA (through AU_SHE_X/AU_SHE_M and, once C1c lands, the AU_YEN(-1)/AU_YEN dilution ratio) -- not newly\n');
frep('  possible, since the identity itself already existed before this row.\n');

% ================================================================= T0 ITEM 5: NFA_BAR vs ABS 5302 NIIP/GDP (comparator)
frep('\n================================================================================\nT0(5) AU_NFA_BAR vs ABS 5302 NIIP/GDP (a COMPARATOR, CLAUDE.md doctrine -- warns, does not block)\n');
niip_xlsx = fullfile(repo, 'data', 'abs_rba', 'abs_5302_iip_niip.xlsx');
if ~isfile(niip_xlsx)
    frep('  FILE NOT READABLE at %s -- SKIPPED, said plainly rather than assumed.\n', niip_xlsx);
else
    try
        Craw = readcell(niip_xlsx, 'Sheet', 'Data1');
        idrow = find(strcmp(Craw(:,1), 'Series ID'), 1);
        assert(~isempty(idrow), 'Series ID row not found');
        col = find(strcmp(Craw(idrow,:), 'A3484240C'), 1);   % "Position at end of period; NET INTERNATIONAL INVESTMENT POSITION"
        assert(~isempty(col), 'series A3484240C (NIIP, end of period) not found in row %d', idrow);
        draw = Craw(idrow+1:end, 1); vraw = Craw(idrow+1:end, col);
        okr = cellfun(@(d) isa(d,'datetime') || (isnumeric(d) && ~isempty(d) && isfinite(d)), draw) & ...
              cellfun(@(v) isnumeric(v) && ~isempty(v) && isfinite(v), vraw);
        draw = draw(okr); vraw = vraw(okr);
        dts = NaT(numel(draw),1);
        for i = 1:numel(draw)
            if isa(draw{i}, 'datetime'), dts(i) = draw{i}; else, dts(i) = datetime(draw{i}, 'ConvertFrom', 'excel'); end
        end
        niip_bn = cell2mat(vraw) / 1000;   % $m -> $bn, AU_YEN's units
        qstr = string(year(dts)) + "Q" + string(quarter(dts));

        db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
        nT = db.nobs; dq = strings(nT,1); for i = 1:nT, dq(i) = string(strtrim(char(db.dates(i)))); end
        [tf, loc] = ismember(qstr, dq);
        assert(sum(tf) >= 40, 'nl6_t0: only %d overlapping quarters between the ABS 5302 file and dbase_updated.mat', sum(tf));
        yen_at = db.AU_YEN.data(loc(tf)); nfabar_at = db.AU_NFA_BAR.data(loc(tf)); niip_at = niip_bn(tf); q_at = dq(loc(tf));
        okc = isfinite(yen_at) & isfinite(nfabar_at) & isfinite(niip_at);
        i2 = find(okc, 1, 'last');
        assert(~isempty(i2), 'nl6_t0: no quarter with all three of AU_YEN, AU_NFA_BAR, ABS NIIP finite');
        niip_pct = 100*niip_at(i2)/yen_at(i2);
        nfabar_pct = nfabar_at(i2);   % AU_NFA_BAR is already PERCENT (SPEC_NL6-C.md sec0 [H4])
        ratio = abs(nfabar_pct) / max(abs(niip_pct), eps);
        frep('  at %s: ABS 5302 NIIP/GDP = %.3f %% of GDP (A3484240C/1000 over AU_YEN) | AU_NFA_BAR = %.3f %% of GDP\n', ...
             q_at(i2), niip_pct, nfabar_pct);
        frep('  |AU_NFA_BAR| / |ABS NIIP/GDP| = %.3f (D3: "if the ABS 5302 comparison differs by more than 2x, raise a data row")\n', ratio);
        if ratio > 2 || ratio < 0.5
            frep('  COMPARATOR WARNING: ratio outside [0.5, 2] -- D3 says RAISE A DATA ROW (this does not block C1b/C1c; CLAUDE.md\n');
            frep('  comparator-bands doctrine: re-verify, disclose, do not tune the model back into the band).\n');
        else
            frep('  within [0.5, 2] -- no D3 data row triggered by this comparator.\n');
        end
    catch err
        frep('  ABS 5302 READ FAILED: %s -- SKIPPED, said plainly rather than assumed.\n', err.message);
    end
end

frep('\nNL6 T0: DONE\n');
fprintf('nl6_t0 -> %s\n', out);

% ============================================================================ LOCAL FUNCTIONS (see no script variables)
function v = parse_imp(ctab, cert, arm)
if isempty(arm), pat = ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'];
else,            pat = ['^ARM ' cert '\s+' arm '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)']; end
t = regexp(ctab, pat, 'tokens', 'once', 'lineanchors');
assert(~isempty(t), 'nl6_t0: no ARM line for %s%s in class_table_report.txt', cert, arm);
v = str2double(t{1});
end

function s = shape_of(a, T)
switch a.kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = a.decay .^ (0:T-1)';
  otherwise,    error('nl6_t0: unknown kind %s', a.kind);
end
end

function restore_env_nl6t0(varname, oldval, hadold)
% AMENDMENT 2 (SPEC_NL6-C.md sec A2.1) PC-M: yen_seam_probe.m's own restore_env idiom, copied
% here (script-local functions are not shared across files; explicit args, no script closures).
if isempty(varname), return; end
if hadold && ~isempty(oldval)
    setenv(varname, oldval);
else
    unsetenv(varname);
end
end
