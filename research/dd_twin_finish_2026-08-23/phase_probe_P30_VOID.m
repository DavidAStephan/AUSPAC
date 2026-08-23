% phase_probe — PASS 30, driver STAGE 1 (rule DECISION_RULE_P30.md, PRE-REGISTERED).
%
% ⛔ THE STAGE-1 QUESTION: 4 of 4 peak-quarter walls fail in parity 1 — consumption Q30 vs Q10,
% business investment Q15 vs Q11, dwelling Q11 vs Q7, prices Q37 vs Q5 — and §1.-120 left PHASE
% BLOCKING and RED because the memo that ruled the walls claimed it was met and that claim was
% false when written. Phase, unlike magnitude, has a MECHANICAL determinant: the peak quarter of
% an EC/PAC host is set by its EC speed, its AR lag and its forcing. This probe measures which.
%
% ⚠⚠⚠ WHY THE OBVIOUS COUNTERFACTUAL IS INCOHERENT, RECORDED BEFORE IT WAS RUN (rule §1).
% Dynare's +pac/+update/parameters.m:87 builds
%     pacvalues = M_.params([pacmodel.ec.params; pacmodel.ar.params(1:max_lag)'])
% and hands it to pac-tools/hVectors.m, where it becomes `alpha` and sets A_1 = polyval(A,1),
% A_b = polyval(A,beta) and the G matrix. THE PAC EXPECTATION WEIGHTS h_pac_* ARE A FUNCTION OF
% THE EC SPEED AND THE AR LAG. The twin's joint model carries those weights as FROZEN LITERALS
% (consumption_joint.mod:340-381) with no var_model/pac_model left to re-mint from, so
% overwriting au_ecm_pac_consumption in M_.params and re-simulating would run a host that
% error-corrects at production's speed while looking forward with weights minted for the twin's.
% That is not "production's speed in the twin"; it is a model that exists nowhere. §1.-107's class
% — "pinning is not a one-time act" — reached from a new direction.
%
% WHAT IS RUN INSTEAD. The host equation is LINEAR in (log y, target, forcing), so the
% shock-difference of the host is exact:
%     y_t - y_{t-1} = ec*(tau_{t-1} - y_{t-1}) + ar*(y_{t-1} - y_{t-2}) + r_t
% with y = 100*(log Y1 - log Y0), tau = the composite target's shock difference, and r = the
% shock difference of EVERY OTHER TERM IN THE HOST. Hold (tau, r) fixed at their simulated paths,
% vary only (ec, ar), re-solve recursively, read the peak quarter. Holding r fixed is exactly
% "hold the forward weights' OUTPUT fixed rather than their inputs", which is what makes the
% re-mint unnecessary.
%
% ⚠ IT IS A PARTIAL-EQUILIBRIUM DIAGNOSTIC AND THAT IS STATED AT EVERY READ: it suppresses
% general-equilibrium feedback (a faster consumption host moves GDP, which moves the target).
% ⚠ It is a DIAGNOSTIC, NOT A PROPOSAL — production's speed is estimated on a different object
% (§1.-71 measured 0.1313 vs 0.2006, "same order, different thing").
%
% ⭑⭑ THE CONTROL IS THE WHOLE POINT AND IT IS NOT A TAUTOLOGY. r_t is ENUMERATED term by term
% from the model's own variables — never backed out by inverting the recursion, which would make
% arm A0 an algebraic identity that cannot fail (the T7-D tautology class named at §1.-119 and the
% vacuous-control class at §1.-121). Mis-enumerate one term and A0 FAILS VISIBLY. K1 voids the
% leg if it does.
%
% DIAGNOSE ONLY. No default, wall, tolerance, weight or call site moves. Production untouched.
% CWD = dd_twin/model/, called BY NAME through run_phase_probe.m. Judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'phase_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
repo   = fileparts(root);
report = fullfile(root, 'probes', 'phase_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin PHASE PROBE (PASS 30, driver STAGE 1; rule DECISION_RULE_P30.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

REPRO_WALL = 1e-10;      % K1: A0's relative reproduction error must be under this
CLASS_BAND = 2;          % rule §5(A): the classification band, in quarters. TOUCHES NO WALL.

% ---------------------------------------------------------------- the certified side (READ)
% Read the SAME way parity 1 reads it, from the SAME two artefacts, so the quarters this probe
% rules on are the quarters the walls are computed from. Never typed.
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
csvfile = fullfile(repo, 'research', 'standard_shocks_2026-08-19', 'csv', 'eps_i.csv');
assert(isfile(pinfile) && isfile(csvfile), 'phase_probe: certified artefacts not found');
pintxt = fileread(pinfile);
tok = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock_size = str2double(tok{1});
S = readtable(csvfile); S = S(S.regime == 0, :);
cq = struct();
for cc = {'consumption_pct','business_investment_pct','dwelling_investment_pct','cpi_inflation_qtr_pp'}
    x = S.(cc{1}); [~, ix] = max(abs(x)); cq.(cc{1}) = S.quarter(ix);
end

% ---------------------------------------------------------------- the twin side (SIMULATED)
% The SHIPPED baseline and the SHIPPED shock, both read from twin_baseline / the pin file so this
% probe measures the object parity 1 measures and not a lookalike (§1.-122's lesson: a probe that
% reproduces the CALL but not the SEED is not measuring the shipped object).
T = 60;
[init, innov0, exon, last, bdesc] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock_size;
sim1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
rng_sim = (last+1):(last+T);

frep('BASELINE, READ from twin_baseline and never typed: res_carry = ''%s'', res_window = %d,\n', ...
     bdesc.res_carry, bdesc.res_window);
frep('  res_decay = %.3g, trend %s; T = %d quarters; shock = %+.4f on res_AU_I_GAP at Q1,\n', ...
     bdesc.res_decay, string(bdesc.trend), T, shock_size);
frep('  READ from dynare/pins/CURRENT_IRF_PINS.txt. Only the shock column differs between the\n');
frep('  two runs, so every UNSHOCKED residual cancels EXACTLY in the difference — which is why\n');
frep('  the res_* terms are omitted from the enumerated forcing below and why that omission is\n');
frep('  not an approximation.\n\n');

% Helpers on the shock difference.
D  = @(v) sim1.(v)(rng_sim).data - sim0.(v)(rng_sim).data;          % level difference
DL = @(v) 100*(log(sim1.(v)(rng_sim).data) - log(sim0.(v)(rng_sim).data));  % % log difference
% ⚠ pval(), never an anonymous @(p) M_.params(...) handle: pval.m exists because such a handle
% captures M_ BY VALUE at creation and silently turns an invariance check vacuous (§1.-56).
lag1 = @(x) [0; x(1:end-1)];                                          % one-quarter lag, pre-shock 0

% ---------------------------------------------------------------- the four legs
% Each leg names: the host, its target, its (ec, ar) parameters, production's counterparts, and
% a FORCING function that enumerates every remaining term of the host equation as compiled into
% consumption_joint.mod. The forcing enumeration is what arm A0 tests.
L = struct([]);

% -- leg 1: CONSUMPTION. consumption_joint.mod:648.
L(1).name = 'consumption';  L(1).host = 'AU_HH_COR';  L(1).target = 'AU_HH_TARGET';
L(1).ec = 'au_ecm_pac_consumption';  L(1).ar = 'au_hh_cor_pac_L1';
L(1).pec = 'b0_c';  L(1).par = 'b1_c';  L(1).pecv = 0.2006;  L(1).parv = 0.0100;
L(1).certq = cq.consumption_pct;  L(1).on = 'level';
L(1).forcing = @() D('pe_ocor') ...
    + pval('pac_consumption_component1_pac_growth_neutrality_correction')*lag1(D('AU_HH_OCOR_L') - lag1(D('AU_HH_OCOR_L'))) ...
    + pval('a_c_i')*D('pe_i_gap') + pval('a_c_pi')*D('pe_pi_gap') + pval('a_c_pv_yh')*D('pe_yh') ...
    + pval('a_c_pv_ygap')*D('pe_c_ygap') + pval('a_c_pv_ugap')*D('pe_c_ugap');

% -- leg 2: BUSINESS INVESTMENT, the PAC host AU_IB_NM. consumption_joint.mod:690.
L(2).name = 'business inv (AU_IB_NM)';  L(2).host = 'AU_IB_NM';  L(2).target = 'AU_IB_NM_TARGET';
L(2).ec = 'au_ecm_pac_binv';  L(2).ar = 'au_ib_nm_pac_L1';
L(2).pec = 'b0_ib';  L(2).par = 'b1_ib';  L(2).pecv = 0.0960;  L(2).parv = 0.3300;
L(2).certq = cq.business_investment_pct;  L(2).on = 'level';
L(2).forcing = @() D('pe_ibnm_o') ...
    + pval('pac_binv_component1_pac_growth_neutrality_correction')*lag1(D('AU_IB_NM_O') - lag1(D('AU_IB_NM_O'))) ...
    + pval('sigma_nm_w')*D('pe_rkb') + pval('au_binv_ygap')*lag1(D('AU_Y_GAP') - lag1(D('AU_Y_GAP')));

% -- leg 3: DWELLING INVESTMENT. consumption_joint.mod:717.
L(3).name = 'dwelling (AU_IH)';  L(3).host = 'AU_IH';  L(3).target = 'AU_IH_TARGET';
L(3).ec = 'au_ecm_pac_ih';  L(3).ar = 'au_ih_pac_L1';
L(3).pec = 'b0_ih';  L(3).par = 'b1_ih';  L(3).pecv = 0.5397;  L(3).parv = 0.2910;
L(3).certq = cq.dwelling_investment_pct;  L(3).on = 'level';
L(3).forcing = @() D('pe_ih_o') ...
    + pval('pac_ih_component1_pac_growth_neutrality_correction')*lag1(D('AU_IH_O') - lag1(D('AU_IH_O'))) ...
    + pval('a_ih_uc_w')*D('pe_ih_igap') + pval('a_ih_hd_w')*D('pe_ih_hd') ...
    + pval('au_ih_dy')*(DL('AU_YER') - lag1(DL('AU_YER')))/100;

% -- leg 4: PRICES. consumption_joint.mod:759. ⚠ The parity wall reads the peak of INFLATION
% (diff log AU_PQ), not of the level, so this leg's peak is taken on the flow. Matched to
% monetary_irf.m:260-263, not assumed.
L(4).name = 'prices (AU_PQ)';  L(4).host = 'AU_PQ';  L(4).target = 'AU_PQ_TARGET';
L(4).ec = 'au_ecm_pac_pq';  L(4).ar = 'au_pq_pac_L1';
L(4).pec = 'b0_pQ';  L(4).par = 'b1_pQ';  L(4).pecv = 0.2577;  L(4).parv = 0.3037;
L(4).certq = cq.cpi_inflation_qtr_pp;  L(4).on = 'flow';
L(4).forcing = @() D('pe_pq_o') ...
    + pval('pac_pq_component1_pac_growth_neutrality_correction')*lag1(D('AU_PQ_O') - lag1(D('AU_PQ_O'))) ...
    + pval('a_pQ_w_w')*D('pe_pq_piw') + pval('a_pQ_i_w')*D('pe_pq_igap') + pval('a_pQ_y_w')*D('pe_pq_ygap') ...
    + pval('a_pQ_pi_w')*D('pe_pq_pigap') + pval('a_pQ_u_w')*D('pe_pq_ugap') ...
    + pval('au_pq_ulc_sr')*((DL('AU_COE') - DL('AU_YER')) - lag1(DL('AU_COE') - DL('AU_YER')))/100;


frep('=== SECTION 1 — THE STATIC ANATOMY: the mechanical determinants of phase ===\n');
frep('Every twin value is READ from the compiled joint model (M_.params); every production value\n');
frep('is the compiled au_pac.mod value (dynare/aux/model_facts.py, model-sha1 8115287...).\n');
frep('⚠ THEY ARE NOT THE SAME OBJECT — §1.-71 measured the consumption pair 0.1313 vs 0.2006 and\n');
frep('recorded "same order, different thing". The comparison is a diagnostic, never a target.\n\n');
frep('  %-24s %10s %10s %8s   %10s %10s\n', 'leg', 'twin ec', 'prod ec', 'ratio', 'twin ar', 'prod ar');
for i = 1:numel(L)
    frep('  %-24s %+10.4f %+10.4f %8.2f   %+10.4f %+10.4f\n', L(i).name, pval(L(i).ec), L(i).pecv, ...
         L(i).pecv/pval(L(i).ec), pval(L(i).ar), L(i).parv);
end

% Perceived persistence of the DOMINANT expectation component, DERIVED not restated: for each
% leg take the pe_* term with the largest |contribution| at the twin's own peak quarter, and
% report the persistence of the state it loads. ⚠ §1.-96's lesson — READ THE LIVE LOADINGS PER
% BLOCK; do not assume a leg has the components consumption has.
frep('\n  PERCEIVED PERSISTENCE of the expectation the monetary shock travels through\n');
frep('  (the companions are DIAGONAL — §1.-97 measured every cross-state h exactly zero — so a\n');
frep('   component''s perceived law IS its own AR(1) coefficient):\n');
persist = {'au_i_gap_ar_L1','consumption/dwelling/prices: the perceived POLICY-RATE law'; ...
           'au_c_ygap_ar_L1','consumption: the perceived OUTPUT-GAP law'; ...
           'au_c_ugap_ar_L1','consumption: the perceived UNEMPLOYMENT-GAP law'; ...
           'rho_yh_aux','consumption: the perceived INCOME-RATIO law (the 54.6%% channel)'; ...
           'au_taylor_rho','the REALIZED policy rule''s own-lag persistence'};
for k = 1:size(persist,1)
    if any(strcmp(M_.param_names, persist{k,1}))
        frep('    %-22s = %+.6f   %s\n', persist{k,1}, pval(persist{k,1}), persist{k,2});
    else
        frep('    %-22s   ABSENT from the joint model — %s\n', persist{k,1}, persist{k,2});
    end
end

frep('\n=== SECTION 2 — THE FOUR ARMS, PER LEG ===\n');
frep('A0 REPRODUCTION (twin ec, twin ar) | A1 EC-ONLY | A2 AR-ONLY | A3 BOTH at production''s.\n');
frep('A1 and A2 are SEPARATED deliberately: on business investment ec pulls the peak IN and ar\n');
frep('pushes it OUT, and a single combined arm would report a net with no way to read which did it.\n\n');

res = struct([]);
for i = 1:numel(L)
    tau = 100*D(L(i).target);                 % the composite target's shock difference, in %
    y   = DL(L(i).host);                      % the host's own IRF, in %, as parity 1 computes it
    r   = L(i).forcing();                     % the ENUMERATED remaining terms, in log units
    r   = 100*r;                              % ...to % to match y and tau

    y0  = rollout(tau, r, pval(L(i).ec), pval(L(i).ar));
    den = max(abs(y)); if den == 0, den = 1; end
    repro = max(abs(y0 - y)) / den;
    ok0 = repro < REPRO_WALL;

    [pk_s, q_s]   = peakof(y,  L(i).on);      % the SHIPPED simulated peak
    [~,    q_a0]  = peakof(y0, L(i).on);
    y1  = rollout(tau, r, L(i).pecv,      pval(L(i).ar));   [~, q_a1] = peakof(y1, L(i).on);
    y2  = rollout(tau, r, pval(L(i).ec),     L(i).parv);    [~, q_a2] = peakof(y2, L(i).on);
    y3  = rollout(tau, r, L(i).pecv,      L(i).parv);    [pk3, q_a3] = peakof(y3, L(i).on);

    % The FORCING's own phase: when does the thing pushing the host peak?
    [~, q_tau] = peakof(tau, L(i).on);
    [~, q_r]   = peakof(r,   'level');

    res(i).name = L(i).name; res(i).q_s = q_s; res(i).certq = L(i).certq;
    res(i).q_a1 = q_a1; res(i).q_a2 = q_a2; res(i).q_a3 = q_a3; res(i).q_tau = q_tau;
    res(i).ok0 = ok0; res(i).repro = repro; res(i).pk_s = pk_s; res(i).pk3 = pk3;

    frep('--- %s   [peak read on the %s, as parity 1 reads it] ---\n', L(i).name, L(i).on);
    frep('  A0 CONTROL  reproduction error = %.3e (wall %.0e) : %s\n', repro, REPRO_WALL, string(ok0));
    if ~ok0
        frep('  ⛔ K1 FIRES ON THIS LEG. The enumerated forcing does NOT reproduce the shipped host,\n');
        frep('     so the recursion is not measuring the shipped object. NO RULING IS TAKEN FROM IT.\n');
        frep('     A1/A2/A3 are printed below for the record and are NOT adjudicable.\n');
    end
    frep('  shipped peak            %+.6f @Q%-3d      certified @Q%d   (miss %+d quarters)\n', ...
         pk_s, q_s, L(i).certq, q_s - L(i).certq);
    frep('  A0 twin ec / twin ar                     -> Q%-3d\n', q_a0);
    frep('  A1 PROD ec / twin ar  (%s = %.4f)  -> Q%-3d  (%+d vs A0)\n', L(i).pec, L(i).pecv, q_a1, q_a1-q_a0);
    frep('  A2 twin ec / PROD ar  (%s = %.4f)  -> Q%-3d  (%+d vs A0)\n', L(i).par, L(i).parv, q_a2, q_a2-q_a0);
    frep('  A3 PROD ec / PROD ar                     -> Q%-3d  (%+d vs A0)  peak %+.6f\n', q_a3, q_a3-q_a0, pk3);
    frep('  FORCING PHASE: the composite target %s peaks @Q%d; the enumerated non-EC forcing\n', L(i).target, q_tau);
    frep('    peaks @Q%d. ⭑ NO HOST SPEED WHATEVER CAN PUT THE PEAK BEFORE ITS FORCING ARRIVES.\n\n', q_r);
end

frep('=== SECTION 3 — THE RULING, applied mechanically from DECISION_RULE_P30.md §5 ===\n');
frep('(A) SPEED-EXPLAINED -> S-3  if |Q_A3 - Q_cert| <= %d\n', CLASS_BAND);
frep('(B) FORCING-BOUNDED -> DEMOTE  if Q_force >= Q_cert AND the responsible component is NAMED\n');
frep('    with its already-measured reduced/absent status. "The forcing is late" alone is NOT\n');
frep('    sufficient — the demotion route needs the SAME measured-permanent cause as magnitude.\n');
frep('(C) NEITHER -> stays BLOCKING and RED.\n');
frep('⚠ The %d-quarter band is a CLASSIFICATION band on a diagnostic, fixed before the numbers.\n', CLASS_BAND);
frep('  It touches NO wall: P3 / P5q / P7q / P10 remain EXACT peak-quarter equality.\n\n');

nA = 0; nB = 0; nC = 0; nVOID = 0; verdicts = cell(numel(L),1);
for i = 1:numel(L)
    if ~res(i).ok0
        verdicts{i} = 'VOID'; nVOID = nVOID + 1;
        frep('  %-24s VOID — A0 failed (K1). No ruling taken.\n', res(i).name); continue
    end
    if abs(res(i).q_a3 - res(i).certq) <= CLASS_BAND
        verdicts{i} = 'A'; nA = nA + 1;
        frep('  %-24s (A) SPEED-EXPLAINED: A3 Q%d lands within %d of certified Q%d.\n', ...
             res(i).name, res(i).q_a3, CLASS_BAND, res(i).certq);
        frep('  %-24s     -> S-3. New economics; recorded as a sized opportunity, NOT chased here.\n', '');
        frep('  %-24s     -> THE LEG STAYS BLOCKING AND RED. S-3 is not a demotion.\n', '');
    elseif res(i).q_tau >= res(i).certq
        verdicts{i} = 'B'; nB = nB + 1;
        frep('  %-24s (B1) FORCING-BOUNDED: the target peaks @Q%d, at or after certified Q%d, so no\n', ...
             res(i).name, res(i).q_tau, res(i).certq);
        frep('  %-24s      host speed could reach it (A3 = Q%d). (B2) is adjudicated in the memo.\n', '', res(i).q_a3);
    else
        verdicts{i} = 'C'; nC = nC + 1;
        frep('  %-24s (C) NEITHER: A3 Q%d misses certified Q%d by %d (> %d), and the forcing peaks\n', ...
             res(i).name, res(i).q_a3, res(i).certq, abs(res(i).q_a3-res(i).certq), CLASS_BAND);
        frep('  %-24s     @Q%d, BEFORE certified Q%d — so lateness is not forcing-bounded either.\n', '', res(i).q_tau, res(i).certq);
        frep('  %-24s     -> STAYS BLOCKING AND RED, in those words.\n', '');
    end
end

frep('\n--- WHAT THIS PROBE DOES NOT ESTABLISH, stated so nothing is read into it ---\n');
frep('  * It is PARTIAL EQUILIBRIUM. The target and the enumerated forcing are HELD at their\n');
frep('    shipped paths, so a faster host''s feedback into GDP, prices and the rest is suppressed.\n');
frep('    A3 is therefore a bound on what the host''s own speed can do, not a re-simulation.\n');
frep('  * (B2) — that a late forcing is late BECAUSE OF measured-permanent absent belief content —\n');
frep('    is NOT decidable by this probe. It is adjudicated per leg in the memo against the\n');
frep('    register, and a leg whose lateness cannot be NAMED goes to (C).\n');
frep('  * Nothing here is evidence for or against the dd form (R6), and nothing here is\n');
frep('    conformance evidence for production.\n');

frep('\nPHASE PROBE: MEASURED — %d SPEED-EXPLAINED (S-3), %d FORCING-BOUNDED, %d STAY RED, %d VOID\n', ...
     nA, nB, nC, nVOID);
fclose(fid);
fprintf('phase_probe: wrote %s\n', report);

% ---------------------------------------------------------------- local functions
% MATLAB requires a script's local functions at the END of the file. These touch no workspace
% variable — everything they need is an argument — so the recursion cannot silently pick up a
% stale path. The recursion. y in %, tau in % (the target is a log level, so its difference x100 matches).
function y = rollout(tau, r, ec, ar)
    n = numel(tau); y = zeros(n,1);
    for t = 1:n
        ym1 = 0; ym2 = 0;
        if t >= 2, ym1 = y(t-1); end
        if t >= 3, ym2 = y(t-2); end
        y(t) = ym1 + ec*(tauL(tau,t) - ym1) + ar*(ym1 - ym2) + r(t);
    end
end
function v = tauL(tau, t)
    if t >= 2, v = tau(t-1); else, v = 0; end
end
function [pk, q] = peakof(y, on)
    if strcmp(on, 'flow'), x = [y(1); diff(y)]; else, x = y; end
    [~, q] = max(abs(x)); pk = x(q);
end
