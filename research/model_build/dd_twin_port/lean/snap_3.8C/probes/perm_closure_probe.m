% perm_closure_probe — ON A PERMANENT SHOCK, WHERE DOES THE AUSPAC'S UNEMPLOYMENT SIGN
% COME FROM, AND DOES PRODUCTION'S CLOSURE DIFFER IN STRUCTURE OR ONLY IN SPEED?
%
% ⚠ WHY THIS PROBE EXISTS. research/sessions_archive/NEXT_SESSION_dd_twin_INVERTED.md §3 records a `[stated]`
% finding off equivalence_report.txt's T1b table: on PERMANENT level shocks the auspac's
% unemployment moves OPPOSITE to production's, IN BOTH DIRECTIONS.
%
%     eps_pop_bar  unemployment_rate_pp  cert -0.21092 @Q3   auspac AT Q3  +0.22439
%     eps_pop_bar  unemployment_gap_pp   cert -0.21962 @Q3   auspac AT Q3  +0.22439
%     eps_tot_perm unemployment_rate_pp  cert +0.06870 @Q11  auspac AT Q11 -0.13091
%     eps_tot_perm unemployment_gap_pp   cert +0.08893 @Q13  auspac AT Q13 -0.15160
%
% A sign error that FLIPS WITH THE SHOCK is not a coefficient. The driver attributes it to the
% trend/supply layer and marks that attribution `[inferred]`, requiring it be PROBED — by
% COUNTERFACTUAL RE-SOLVE, not by narrative — before any rule (driver §3.1). This is that probe.
%
% ⚠ eps_ustar / unemployment is OBJECT-MISMATCH (P40 C4) and is EXCLUDED: production's
% u_meas_rep excludes the NAIRU shift itself, so it is not evidence here (driver §3.1).
%
% ---------------------------------------------------------------------------------------
% THE TWO CLOSURES, READ FROM THE COMPILED MODELS (§2(B): read the EQUATION on BOTH sides;
% a value that matches proves nothing, and here the OBJECTS do not even match):
%
%   AUSPAC      auspac/model/consumption_joint.mod:1061   (source auspac/blocks/supply.mod:210)
%       AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP + res_AU_U_GAP
%       AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP                              (:1076)
%       AU_YSTAR_L = AU_ELS_L + au_ces_gamma_l + CES(log(AU_K) - AU_ELS_L)               (:1055)
%       AU_ELS_L  = log(1-AU_UBAR/100) + AU_EFF_L + AU_LSUP_L                            (:1052)
%     => an ESTIMATED OKUN REGRESSION on the AGGREGATE OUTPUT GAP. au_okun/au_u_rho are
%     estimated by dyn_ols in the auspac's own supply block (auspac/blocks/supply.m:49) --
%     they are NOT production's belief-VAR okun_coeff/rho_u_gap (au_pac.mod:2106), which was
%     the first hypothesis and is REFUTED by reading before it was ever published.
%
%   PRODUCTION  dynare/au_pac.mod:2684
%       u_gap = -ln_n_level + phi_lfp*lfp_gap
%       ln_n_level = share-weighted employment composite                                 (:2196)
%       ln_n_level_nm: PAC host on n_hat                                                 (:2257)
%       n_hat = rho*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y + ... + dln_pop_bar(-1)*a_n_pop
%               + (ln_rw_level(-1)/100)*a_n_rw + ...                                     (:2199)
%       and every leaf of the composite is DE-DRIFTED BY THE FULL LABOUR-SUPPLY TREND,
%       "- dln_pop_bar - dln_emprate - dln_lfp_star - dln_h_star - dln_lambdaN"      (:2446/:2501/:2516)
%     => an ACCOUNTING IDENTITY on a CYCLICAL EMPLOYMENT COMPOSITE whose target is driven by
%     NON-MINING demand, the REAL WAGE, and POPULATION GROWTH (a_n_pop = 1).
%
% ⭑ THE CANDIDATE CAUSE, and it is ONE cause for BOTH shocks: production's unemployment reads
% NON-MINING EMPLOYMENT DEMAND net of the labour-supply trend; the auspac's reads the AGGREGATE
% OUTPUT GAP. A permanent population shift moves those two objects in OPPOSITE directions
% because production nets it out of the composite while the auspac routes it through POTENTIAL
% into the gap; a permanent terms-of-trade gain moves them in opposite directions because it
% raises aggregate output while (in production) lowering non-mining employment demand and
% raising the real wage. THAT IS A STRUCTURE DIFFERENCE, NOT A SPEED DIFFERENCE -- and the
% claim is falsifiable term by term below.
%
% ⚠ The auspac HAS a full employment PAC block, AU_N (:956), whose target is
%       AU_N_TARGET = AU_N_O + AU_Y_GAP*a_n_y_w                                          (:962)
%       AU_N_O      = res + au_emp_tar_const + au_emp_scale*AU_NSTAR_L(-1)                (:959)
% AU_U_GAP DOES NOT READ IT. So the auspac already carries production's object and does not use
% it in the closure -- which is what makes P3 below a real test rather than a restatement.
%
% ---------------------------------------------------------------------------------------
% PRE-REGISTERED PREDICTIONS — STATED HERE, IN THE SCRIPT, BEFORE IT IS RUN:
%
%   P1  THE DRIVER'S OWN FALSIFICATION CLAUSE (§3.1(3)), on eps_pop_bar. Removing the
%       LABOUR-SUPPLY leg of the shock (LEG 2 = AU_POP_L + AU_NSUP_L, WITHOUT AU_LSUP_L, the
%       only population content of AU_ELS_L and hence of AU_YSTAR_L) FLIPS the auspac's
%       AU_U_GAP at PRODUCTION'S OWN PEAK QUARTER from POSITIVE to NEGATIVE, i.e. to
%       production's sign.
%       ⛔ IF LEG 2 IS STILL POSITIVE THERE, THE TREND/POTENTIAL ATTRIBUTION IS REFUTED and is
%       WITHDRAWN, not re-explained -- the cause is elsewhere and the next step must find it.
%
%   P2  THE CONTROL, and it must visibly fire (§1.-56). With au_okun = 0 the auspac's AU_U_GAP
%       response is IDENTICALLY ZERO (max|.| < 1e-8) on BOTH shocks -- proving 100 % of the
%       auspac's unemployment response arrives through AU_Y_GAP and through nothing else, so the
%       decomposition in P1 is a decomposition OF the whole response.
%
%   P3  THE CLOSURE TEST. Read the SHIPPED simulation through PRODUCTION'S closure using the
%       auspac's OWN employment block -- the cyclical employment deviation
%           n_cyc = 100*(dlog AU_N - au_emp_scale*dAU_NSTAR_L),   u_prod = -n_cyc
%       -- and it carries PRODUCTION'S SIGN at production's own peak quarter on BOTH shocks,
%       while the shipped AU_U_GAP carries the opposite sign on both.
%       ⛔ IF u_prod DOES NOT CARRY PRODUCTION'S SIGN ON BOTH, then the u_gap CLOSURE ALONE is
%       NOT the cause: the auspac's EMPLOYMENT TARGET is implicated too (it has no a_n_pop
%       population-growth leg, no non-mining split and no real-wage leg), and THAT is reported
%       as the finding rather than the closure being re-explained to fit.
%       ⚠ NAMED OMISSION (§0(d)): production's closure also carries phi_lfp*lfp_gap
%       (phi_lfp = 0.5, alpha_lfp_u = -0.15). The auspac has NO participation object at all --
%       verified mechanically in §1 -- so u_prod omits that leg and is a PARTIAL restatement.
%
%   P4  STRUCTURE, NOT SPEED (driver §3.1(2)), asserted MECHANICALLY by scanning both .mod
%       files rather than narrated: production's u_gap equation contains NO output-gap term and
%       the auspac's AU_U_GAP equation contains NO employment term; production's n_hat target
%       reads yhat_nm_dem / ln_rw_level / dln_pop_bar and the auspac's AU_N_TARGET reads
%       AU_Y_GAP and AU_NSTAR_L only.
%       ⛔ IF EITHER SCAN FAILS the "structure not speed" reading is REFUTED.
%
% ⭑ THE VERDICT IS GATED ON ALL FOUR (§2, the P68 lesson: a green token set is not evidence).
%
% ⚠ SCALE, DISCLOSED NOT ASSUMED: LEG 1 is run at the CERTIFIED normalisation, reproduced with
% shock_base_of / shock_index.csv exactly as equivalence_battery.m does. The COUNTERFACTUAL legs
% are run at LEG 1's OWN SCALE, not renormalised -- LEG 2's certified base (lr_AU_ELS_L) is
% ZERO by construction, so renormalising it is undefined. Same-size shock, different transmission.
%
% NOTHING IS CHANGED: every parameter override is restored and the restoration is ASSERTED.
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with probes/ and parity/ on the path.
% Judge by perm_closure_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'perm_closure_probe: CWD must be auspac/model');
for v = {'AU_U_GAP','AU_U','AU_Y_GAP','AU_YSTAR_L','AU_ELS_L','AU_N','AU_NSTAR_L','AU_YER'}
    assert(any(strcmp(M_.endo_names, v{1})), 'perm_closure_probe: %s is not in the joint model', v{1});
end
root   = fileparts(pwd); repo = fileparts(root);
csvdir = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
report = fullfile(root, 'probes', 'perm_closure_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-auspac PERMANENT-CLOSURE PROBE — where does the auspac''s unemployment sign come from on a\n');
frep('  PERMANENT shock, and does production''s closure differ in STRUCTURE or only in SPEED?\n');
frep('driver research/sessions_archive/NEXT_SESSION_dd_twin_INVERTED.md §3.1 (STEP 1; predictions pre-registered in the script header)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---- the anchor (verified, never assumed) — equivalence_battery.m's own check ----
ANCHOR = '81152876c356c591092d579de017fe671ace2b20';
[st, out] = system(sprintf('cd %s && git hash-object dynare/au_pac.mod', repo));
anchor_ok = (st == 0) && strcmp(strtrim(out), ANCHOR);
[~, twh] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
frep('\nCERTIFIED ANCHOR dynare/au_pac.mod = %s ; ANCHOR HOLDS : %s\n', strtrim(out), string(anchor_ok));
frep('AUSPAC .mod                          = %s\n', strtrim(twh));
assert(anchor_ok, 'perm_closure_probe: the reference vintage MOVED — stop.');

% ======================================================================== §1  P4: the scans
frep('\n================================================================================\n');
frep('§1 P4 — STRUCTURE OR SPEED? THE TWO CLOSURES, SCANNED MECHANICALLY FROM THE .mod FILES\n');
frep('================================================================================\n');
twmod = fileread(fullfile(pwd, 'consumption_joint.mod'));
prmod = fileread(fullfile(repo, 'dynare', 'au_pac.mod'));
grab = @(txt, pat) regexp(txt, pat, 'match', 'once');
% ⛔⛔⛔ M6 STAGE 3, GATE G4 — THIS PROBE'S PREMISE IS NOW HISTORICAL, AND IT SAYS SO
% INSTEAD OF SILENTLY PRODUCING NUMBERS FROM IT.
% The whole investigation (§1.-168) rested on the auspac's u_gap closure being an ESTIMATED
% OKUN REGRESSION where production's is an ACCOUNTING IDENTITY. Gate G4 retired the Okun
% and the auspac now runs production's identity, so P2's control (au_okun = 0 kills the
% entire unemployment response) is STRUCTURALLY VOID — there is no such coefficient any
% more, and the employment leg enters through an identity with no free coefficient at all.
% ⭑ The project's own rule is that a superseded tool which still runs is a hazard and one
% that checks itself against the authoritative artefact is not. So this asserts its own
% premise against the compiled auspac and STOPS, rather than reporting a comparison whose
% left-hand side no longer exists. Its FINDINGS remain valid AS A RECORD OF §1.-168.
tw_u   = grab(twmod, 'AU_U_GAP\s*=\s*au_u_rho[^;]*;');
assert(~isempty(tw_u), ['perm_closure_probe: the auspac''s AU_U_GAP is NO LONGER the ' ...
    'reduced-form Okun this probe was written to compare. M6 STAGE 3 (gate G4) replaced ' ...
    'it with production''s own identity u_gap = -ln_n_level + phi_lfp*lfp_gap, which is ' ...
    'the very thing this probe measured the ABSENCE of. Its P2 control (au_okun = 0) can ' ...
    'no longer fire, so the probe is a HISTORICAL RECORD and must not be re-run for a ' ...
    'verdict. See FINDINGS_M6_STAGE3.md.']);
tw_nt  = grab(twmod, 'AU_N_TARGET\s*=\s*AU_N_O[^;]*;');
tw_no  = grab(twmod, 'AU_N_O\s*=\s*res_AU_N_O[^;]*;');
pr_u   = grab(prmod, '\n\tu_gap\s*=\s*-ln_n_level[^;]*;');
pr_nh  = grab(prmod, 'n_hat\s*=\s*rho_n_aux[^;]*;');
frep('  AUSPAC        AU_U_GAP    : %s\n', strtrim(tw_u));
frep('  AUSPAC        AU_N_TARGET : %s\n', strtrim(tw_nt));
frep('  AUSPAC        AU_N_O      : %s\n', strtrim(tw_no));
frep('  PRODUCTION  u_gap       : %s\n', strtrim(pr_u));
frep('  PRODUCTION  n_hat       : %s\n', strtrim(regexprep(pr_nh, '\s+', ' ')));
s_tw_u_has_y  = contains(tw_u, 'AU_Y_GAP');
s_tw_u_no_n   = ~contains(tw_u, 'AU_N');
s_pr_u_has_n  = contains(pr_u, 'ln_n_level');
s_pr_u_no_y   = ~contains(pr_u, 'yhat') && isempty(regexp(pr_u, '[^_]y_gap', 'once'));
s_pr_nh_nm    = contains(pr_nh, 'yhat_nm_dem');
s_pr_nh_rw    = contains(pr_nh, 'ln_rw_level');
s_pr_nh_pop   = contains(pr_nh, 'dln_pop_bar');
s_tw_nt_y     = contains(tw_nt, 'AU_Y_GAP');
s_tw_nt_nostar= ~contains(tw_nt, 'rw') && ~contains(tw_nt, 'POP') && ~contains(tw_no, 'POP');
tw_has_lfp    = ~isempty(regexpi(twmod, 'lfp|particip', 'once'));
frep('\n  scan                                                                     result\n');
frep('  %-70s %s\n', 'auspac  AU_U_GAP reads the AGGREGATE output gap AU_Y_GAP',            string(s_tw_u_has_y));
frep('  %-70s %s\n', 'auspac  AU_U_GAP reads NO employment object',                          string(s_tw_u_no_n));
frep('  %-70s %s\n', 'prod  u_gap is an IDENTITY on ln_n_level',                           string(s_pr_u_has_n));
frep('  %-70s %s\n', 'prod  u_gap reads NO output gap',                                    string(s_pr_u_no_y));
frep('  %-70s %s\n', 'prod  n_hat reads NON-MINING demand (yhat_nm_dem)',                  string(s_pr_nh_nm));
frep('  %-70s %s\n', 'prod  n_hat reads the REAL WAGE (ln_rw_level)',                      string(s_pr_nh_rw));
frep('  %-70s %s\n', 'prod  n_hat reads POPULATION GROWTH (dln_pop_bar, a_n_pop)',         string(s_pr_nh_pop));
frep('  %-70s %s\n', 'auspac  AU_N_TARGET reads the AGGREGATE output gap only',              string(s_tw_nt_y));
frep('  %-70s %s\n', 'auspac  AU_N target carries NO real-wage and NO population leg',       string(s_tw_nt_nostar));
frep('  %-70s %s\n', 'auspac  has NO participation object at all (named omission for P3)',   string(~tw_has_lfp));
P4 = s_tw_u_has_y && s_tw_u_no_n && s_pr_u_has_n && s_pr_u_no_y && s_pr_nh_nm && s_pr_nh_rw && ...
     s_pr_nh_pop && s_tw_nt_y && s_tw_nt_nostar;
frep('\n  P4 (STRUCTURE, NOT SPEED) : %s\n', string(P4));
frep('  ⭑ The two closures are not the same equation estimated differently. Production''s\n');
frep('  unemployment is an ACCOUNTING IDENTITY on a cyclical employment composite driven by\n');
frep('  NON-MINING demand, the real wage and population GROWTH; the auspac''s is an ESTIMATED\n');
frep('  OKUN REGRESSION on the AGGREGATE output gap. A speed difference cannot flip a sign\n');
frep('  with the shock; a different driving object can, and does.\n');

frep('\n  THE COEFFICIENTS, read from the live compiled models (pval / model_facts):\n');
au_okun_keep = pval('au_okun'); au_u_rho_k = pval('au_u_rho'); emp_scale = pval('au_emp_scale');
frep('    auspac  au_okun       = %+.10f   au_u_rho     = %+.10f  (LR gain %.4f pp per 1%% gap)\n', ...
     au_okun_keep, au_u_rho_k, au_okun_keep/(1-au_u_rho_k)/100);
frep('    auspac  au_emp_scale  = %+.10f   a_n_y_w      = %+.10f\n', emp_scale, pval('a_n_y_w'));
frep('    prod  a_n_pop = 1 ; a_n_rw = -0.0159 ; a_n_y = 0.257 ; phi_lfp = 0.5  (au_pac.mod:2199/:2684)\n');
frep('    ⚠ prod okun_coeff = -0.1143 / rho_u_gap = 0.8261 live ONLY in the INSULATED BELIEF VAR\n');
frep('    (au_pac.mod:2106). The auspac''s au_okun/au_u_rho are estimated by dyn_ols in the auspac''s\n');
frep('    own supply block (auspac/blocks/supply.m:49) and are NOT a port of those. The\n');
frep('    "the auspac ported the belief-VAR Okun" hypothesis is REFUTED BY READING, and is\n');
frep('    recorded here rather than published as a finding it never was.\n');

% ======================================================================== §2  the setup
T = 200;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
IX   = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
frep('\n================================================================================\n');
frep('§2 THE INSTRUMENT — equivalence_battery.m''s OWN machinery, reused not reinvented\n');
frep('================================================================================\n');
frep('  T = %d from %s ; res_carry ''%s''/%d ; trend %s ; eff_regime %s\n', T, char(last+1), ...
     bdesc.res_carry, bdesc.res_window, string(bdesc.trend), string(bdesc.eff_regime));
frep('  shock_defs / shock_run_arm / shock_base_of are the battery''s helpers; the certified\n');
frep('  target_size is READ from shock_index.csv, never typed.\n');

mkarm = @(cert, kind, exo, bk) struct('cert', cert, 'label', '', 'arm', '', 'primary', true, ...
                                      'kind', kind, 'exo', {exo}, 'base_kind', bk, 'decay', NaN, 'note', '');

QSHOW = [1 2 3 4 6 8 11 13 20 40 91 200];
rowfmt = ['  %-22s' repmat(' %8.4f', 1, numel(QSHOW)) '\n'];
hdr    = ['  %-22s' repmat(' %8s', 1, numel(QSHOW)) '\n'];
qlab   = arrayfun(@(x) sprintf('Q%d', x), QSHOW, 'uni', 0);

% ======================================================================== §3  eps_pop_bar
frep('\n================================================================================\n');
frep('§3 eps_pop_bar — THE LABOUR-SUPPLY DECOMPOSITION (P1, the driver''s falsification clause)\n');
frep('================================================================================\n');
C = readtable(fullfile(csvdir, 'eps_pop_bar.csv')); C = C(C.regime == 0, :);
[~, ipk_pop] = max(abs(C.unemployment_rate_pp));  qpk_pop = C.quarter(ipk_pop);
cert_pop = C.unemployment_rate_pp(ipk_pop);
[~, ipk_popg] = max(abs(C.unemployment_gap_pp)); qpk_popg = C.quarter(ipk_popg);
cert_popg = C.unemployment_gap_pp(ipk_popg);
frep('  PRODUCTION''S OWN PEAK (read from the certified CSV, not typed):\n');
frep('    unemployment_rate_pp %+.5f @Q%d ; unemployment_gap_pp %+.5f @Q%d\n', ...
     cert_pop, qpk_pop, cert_popg, qpk_popg);
frep('  ⭑ §2(C): the question is asked AT PRODUCTION''S OWN QUARTER. Production''s own path is\n');
frep('    biphasic here (Q1 %+.4f, Q2 %+.4f, Q3 %+.4f), so max|.| alone would not settle it.\n', ...
     C.unemployment_rate_pp(1), C.unemployment_rate_pp(2), C.unemployment_rate_pp(3));

armB = mkarm('eps_pop_bar', 'level', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 'lr_AU_ELS_L');
[scale_pop, b2, npass, s_L1] = normalise(armB, IX, innov0, exon, init, T, last, sim0, rs);
frep('\n  LEG 1 SHIPPED (ARM B = AU_POP_L + AU_NSUP_L + AU_LSUP_L, PERMANENT level shift)\n');
frep('    certified base lr_AU_ELS_L -> %+.6f against target %+.6f after %d passes ; scale %.6g\n', ...
     b2, IX.target_size(strcmp(IX.shock,'eps_pop_bar')), npass, scale_pop);
armNoL = mkarm('eps_pop_bar', 'level', {'AU_POP_L','AU_NSUP_L'}, 'lr_AU_ELS_L');
armLon = mkarm('eps_pop_bar', 'level', {'AU_LSUP_L'},            'lr_AU_ELS_L');
s_L2 = shock_run_arm(armNoL, scale_pop, innov0, exon, init, T, last);
s_L3 = shock_run_arm(armLon, scale_pop, innov0, exon, init, T, last);
frep('    LEG 2 = the SAME shock WITHOUT AU_LSUP_L (the only population content of AU_ELS_L,\n');
frep('            hence of AU_YSTAR_L) -- i.e. the labour-supply/potential legs ZEROED.\n');
frep('    LEG 3 = AU_LSUP_L ALONE -- the pure potential leg, the mirror control.\n');
frep('    ⚠ LEG 2/LEG 3 run at LEG 1''S OWN SCALE (%.6g): LEG 2''s certified base is ZERO by\n', scale_pop);
frep('      construction, so renormalising it is undefined. Same-size shock, different paths.\n');

P = {pick(s_L1, sim0, rs, emp_scale), pick(s_L2, sim0, rs, emp_scale), pick(s_L3, sim0, rs, emp_scale)};
lab = {'LEG 1 SHIPPED', 'LEG 2 no AU_LSUP_L', 'LEG 3 AU_LSUP_L only'};
for f = {'u_gap','y_gap','ystar','yer'}
    frep('\n  %s (%s)\n', upper(f{1}), ternary(strcmp(f{1},'y_gap'), 'fraction', 'pp / %'));
    frep(hdr, 'leg', qlab{:});
    for k = 1:3, frep(rowfmt, lab{k}, P{k}.(f{1})(QSHOW)); end
end
u1 = P{1}.u_gap(qpk_pop); u2 = P{2}.u_gap(qpk_pop); u3 = P{3}.u_gap(qpk_pop);
frep('\n  ⭑ AT PRODUCTION''S OWN PEAK QUARTER Q%d — cert %+.5f (NEGATIVE):\n', qpk_pop, cert_pop);
frep('    LEG 1 SHIPPED        %+.5f   %s\n', u1, signword(u1, cert_pop));
frep('    LEG 2 no AU_LSUP_L   %+.5f   %s\n', u2, signword(u2, cert_pop));
frep('    LEG 3 AU_LSUP_L only %+.5f   %s\n', u3, signword(u3, cert_pop));
P1 = (u1 > 0) && (u2 < 0);
frep('    P1 (LEG 1 POSITIVE and LEG 2 FLIPS to production''s NEGATIVE sign) : %s\n', string(P1));

% ======================================================================== §4  eps_tot_perm
frep('\n================================================================================\n');
frep('§4 eps_tot_perm — THE SAME CLOSURE, THE OPPOSITE INVERSION\n');
frep('================================================================================\n');
Ct = readtable(fullfile(csvdir, 'eps_tot_perm.csv')); Ct = Ct(Ct.regime == 0, :);
[~, it] = max(abs(Ct.unemployment_rate_pp));  qpk_tot = Ct.quarter(it);  cert_tot = Ct.unemployment_rate_pp(it);
[~, itg]= max(abs(Ct.unemployment_gap_pp));   qpk_totg= Ct.quarter(itg); cert_totg= Ct.unemployment_gap_pp(itg);
frep('  PRODUCTION''S OWN PEAK: unemployment_rate_pp %+.5f @Q%d ; unemployment_gap_pp %+.5f @Q%d\n', ...
     cert_tot, qpk_tot, cert_totg, qpk_totg);
frep('  ⭑ production''s own path REVERSES: Q1 %+.5f Q2 %+.5f Q3 %+.5f then POSITIVE from Q4 --\n', ...
     Ct.unemployment_rate_pp(1), Ct.unemployment_rate_pp(2), Ct.unemployment_rate_pp(3));
frep('    an early demand boom that LOWERS unemployment, then a reversal that RAISES it. The\n');
frep('    auspac keeps the early sign and DEEPENS it. A pure-Okun object cannot reverse against\n');
frep('    its own output gap; production''s can, because its driver is NON-MINING employment\n');
frep('    demand and the real wage, which move against aggregate output on a ToT gain.\n');
armT = mkarm('eps_tot_perm', 'res', {'res_AU_PCOM_BAR'}, 'lr_AU_PCOM_L');
[scale_tot, bt, npt, t_L1] = normalise(armT, IX, innov0, exon, init, T, last, sim0, rs);
frep('\n  LEG 1 SHIPPED: certified base lr_AU_PCOM_L -> %+.6f against target %+.4f after %d passes ; scale %.6g\n', ...
     bt, IX.target_size(strcmp(IX.shock,'eps_tot_perm')), npt, scale_tot);
Pt = pick(t_L1, sim0, rs, emp_scale);
frep(hdr, 'object', qlab{:});
frep(rowfmt, 'AU_U_GAP pp',   Pt.u_gap(QSHOW));
frep(rowfmt, 'AU_Y_GAP frac', Pt.y_gap(QSHOW));
frep(rowfmt, 'AU_YSTAR_L %',  Pt.ystar(QSHOW));
frep(rowfmt, 'AU_YER %',      Pt.yer(QSHOW));
frep('  ⭑ AT PRODUCTION''S OWN PEAK Q%d — cert %+.5f (POSITIVE), auspac %+.5f : %s\n', ...
     qpk_tot, cert_tot, Pt.u_gap(qpk_tot), signword(Pt.u_gap(qpk_tot), cert_tot));

% ======================================================================== §5  P2 the control
frep('\n================================================================================\n');
frep('§5 P2 — THE CONTROL. au_okun = 0 MUST kill the auspac''s ENTIRE unemployment response.\n');
frep('================================================================================\n');
set_param_value('au_okun', 0);
c_sim0 = simul_backward_model(init, T, innov0);
c_pop  = shock_run_arm(armB, scale_pop, innov0, exon, init, T, last);
c_tot  = shock_run_arm(armT, scale_tot, innov0, exon, init, T, last);
cu_pop = c_pop.AU_U_GAP(rs).data - c_sim0.AU_U_GAP(rs).data;
cu_tot = c_tot.AU_U_GAP(rs).data - c_sim0.AU_U_GAP(rs).data;
set_param_value('au_okun', au_okun_keep);
frep('  eps_pop_bar : max|AU_U_GAP| with au_okun = 0 is %.6e (shipped %.6f)\n', ...
     max(abs(cu_pop)), max(abs(P{1}.u_gap)));
frep('  eps_tot_perm: max|AU_U_GAP| with au_okun = 0 is %.6e (shipped %.6f)\n', ...
     max(abs(cu_tot)), max(abs(Pt.u_gap)));
P2 = max(abs(cu_pop)) < 1e-8 && max(abs(cu_tot)) < 1e-8;
frep('  P2 (the response is 100 %% AU_Y_GAP, nothing else reaches AU_U_GAP) : %s\n', string(P2));
frep('  ⭑ This is what makes §3 a decomposition OF THE WHOLE RESPONSE rather than of a part.\n');

% ======================================================================== §6  P3 closure test
frep('\n================================================================================\n');
frep('§6 P3 — THE CLOSURE TEST. The SHIPPED runs read through PRODUCTION''S closure, using the\n');
frep('   AUSPAC''S OWN employment block:  u_prod = -100*(dlog AU_N - au_emp_scale*dAU_NSTAR_L)\n');
frep('================================================================================\n');
frep('  ⚠ NAMED OMISSION: production also carries phi_lfp*lfp_gap (phi_lfp = 0.5). The auspac has\n');
frep('    NO participation object (§1 scan), so u_prod omits it and is a PARTIAL restatement.\n');
frep('  ⚠ au_emp_scale = %.6f; the row below is also shown at exactly 1.0 so the reading cannot\n', emp_scale);
frep('    hinge on that choice.\n');
for k = 1:2
    if k == 1, D = P{1}; nm = 'eps_pop_bar'; qq = qpk_pop; cc = cert_pop;
    else,      D = Pt;   nm = 'eps_tot_perm'; qq = qpk_tot; cc = cert_tot; end
    frep('\n  %s\n', upper(nm));
    frep(hdr, 'object', qlab{:});
    frep(rowfmt, 'AU_N %',            D.n(QSHOW));
    frep(rowfmt, 'AU_NSTAR_L %',      D.nstar(QSHOW));
    frep(rowfmt, 'n_cyc (emp_scale)', D.n_cyc(QSHOW));
    frep(rowfmt, 'u_prod = -n_cyc',   D.u_prod(QSHOW));
    frep(rowfmt, 'u_prod @scale=1',   -(D.n(QSHOW) - D.nstar(QSHOW)));
    frep(rowfmt, 'AU_U_GAP (shipped)',D.u_gap(QSHOW));
    frep('    at production''s own Q%d : cert %+.5f | u_prod %+.5f (%s) | shipped AU_U_GAP %+.5f (%s)\n', ...
         qq, cc, D.u_prod(qq), signword(D.u_prod(qq), cc), D.u_gap(qq), signword(D.u_gap(qq), cc));
end
P3 = (sign(P{1}.u_prod(qpk_pop)) == sign(cert_pop)) && (sign(Pt.u_prod(qpk_tot)) == sign(cert_tot));
frep('\n  P3 (u_prod carries PRODUCTION''S sign at production''s own quarter on BOTH shocks) : %s\n', string(P3));

restored = abs(pval('au_okun') - au_okun_keep) == 0;
frep('\nPARAMETER RESTORATION asserted (no override left applied): %s\n', string(restored));

% ======================================================================== §7  the verdict
frep('\n================================================================================\n');
frep('§7 WHAT THIS SETTLES — gated on ALL FOUR predictions (§2: a green token set is not evidence)\n');
frep('================================================================================\n');
frep('  P1 %s   P2 %s   P3 %s   P4 %s\n', string(P1), string(P2), string(P3), string(P4));
if ~P4
    frep('\n  ⛔ P4 FAILED: the "structure not speed" reading is REFUTED by its own scan. Read §1 --\n');
    frep('  one of the two equations does not contain what this probe asserts it contains, and the\n');
    frep('  whole framing above is withdrawn until it does.\n');
end
if ~P2
    frep('\n  ⛔ P2 FAILED — THE CONTROL DID NOT FIRE. A probe whose control does not visibly fire\n');
    frep('  proves nothing (§1.-56). Something OTHER than AU_Y_GAP reaches AU_U_GAP, the §3\n');
    frep('  decomposition is NOT a decomposition of the whole response, and this run is DISCARDED\n');
    frep('  as evidence for P1/P3 rather than reinterpreted.\n');
end
if P2 && P1
    frep('\n  (1) ⭑ THE DRIVER''S FALSIFICATION CLAUSE IS *NOT* TRIGGERED: removing the labour-supply\n');
    frep('  leg FLIPS the auspac''s eps_pop_bar unemployment to production''s sign at production''s own\n');
    frep('  quarter (%+.5f -> %+.5f against cert %+.5f). The trend/potential attribution SURVIVES\n', u1, u2, cert_pop);
    frep('  its own test and is upgraded from [inferred] to [stated] FOR eps_pop_bar.\n');
    frep('  ⚠ WHAT THAT DOES NOT LICENSE: it says the auspac routes a permanent labour-supply shift\n');
    frep('  through POTENTIAL into the OUTPUT GAP and hence into unemployment. It does NOT say\n');
    frep('  production has no potential response -- production nets the SAME shift out of its\n');
    frep('  employment composite by construction (au_pac.mod:2446/:2501/:2516), which is why its\n');
    frep('  unemployment moves the other way. Those are the SAME fact seen from two closures.\n');
elseif P2 && ~P1
    frep('\n  ⛔ (1) P1 IS FALSE AND THE DRIVER''S FALSIFICATION CLAUSE IS TRIGGERED. Zeroing the\n');
    frep('  labour-supply/potential legs does NOT move the eps_pop_bar unemployment sign\n');
    frep('  (LEG 1 %+.5f, LEG 2 %+.5f, cert %+.5f). ⭑ THE TREND ATTRIBUTION IS WITHDRAWN, NOT\n', u1, u2, cert_pop);
    frep('  RE-EXPLAINED (driver §3.1(3)). The cause is elsewhere and the next step must find it;\n');
    frep('  §6''s u_prod row is the first place to look, because it reads the SAME simulation\n');
    frep('  through the other closure.\n');
end
if P2 && P3
    frep('\n  (2) ⭑⭑⭑ P3 HOLDS: the auspac''s OWN employment block, read through PRODUCTION''S closure,\n');
    frep('  carries PRODUCTION''S SIGN ON BOTH SHOCKS while the shipped AU_U_GAP carries the\n');
    frep('  opposite on both. THE AUSPAC ALREADY CONTAINS THE OBJECT PRODUCTION USES AND DOES NOT\n');
    frep('  USE IT. The inverted cluster is then the CLOSURE -- AU_U_GAP''s Okun regression on\n');
    frep('  the aggregate output gap -- and not the employment block, not a coefficient, and not\n');
    frep('  a speed. That is a PORTABLE object and it is what the P71 rule should aim at.\n');
elseif P2
    frep('\n  (2) ⛔ P3 IS FALSE AS STATED, AND THE FAILURE IS THE FINDING, not a nuisance. The auspac''s\n');
    frep('  employment block read through production''s closure does NOT reproduce production''s\n');
    frep('  sign on both shocks (eps_pop_bar u_prod %+.5f vs cert %+.5f ; eps_tot_perm u_prod\n', ...
         P{1}.u_prod(qpk_pop), cert_pop);
    frep('  %+.5f vs cert %+.5f). ⭑ SO THE CLOSURE ALONE IS NOT THE WHOLE CAUSE: the auspac''s\n', ...
         Pt.u_prod(qpk_tot), cert_tot);
    frep('  EMPLOYMENT TARGET is implicated too. It carries NO a_n_pop population-growth leg, NO\n');
    frep('  non-mining/mining split and NO real-wage leg (§1 scan) -- production''s n_hat carries\n');
    frep('  all three. A P71 rule aimed at the closure ALONE would then be aimed at half the\n');
    frep('  object, and this probe says so BEFORE the rule is written rather than after it lands.\n');
    frep('  ⚠ WHICH HALF DOMINATES IS NOT SETTLED HERE and must not be asserted: this probe reads\n');
    frep('  SIGNS through two closures, not a variance decomposition between them.\n');
end
frep('\n  ⚠ STATED LIMITS. (a) u_prod is a RESTATEMENT of the auspac''s own paths through a different\n');
frep('  accounting identity, NOT a re-solve of the auspac under production''s closure -- wiring\n');
frep('  AU_U_GAP to AU_N would feed back through the Taylor rule, the wage curve and the\n');
frep('  consumption target, and this probe does not measure that. (b) It omits phi_lfp*lfp_gap,\n');
frep('  which the auspac has no object for. (c) It reads eps_pop_bar and eps_tot_perm ONLY;\n');
frep('  eps_ustar is OBJECT-MISMATCH (P40 C4) and eps_wdr''s two INVERTED legs (business\n');
frep('  investment, the real exchange rate) are NOT unemployment and are NOT tested here.\n');

frep('\n');
if P1 && P2 && P3 && P4 && restored
    frep('PERM CLOSURE PROBE: PASS — all four pre-registered predictions hold; the inverted\n');
    frep('  unemployment cluster on permanent shocks is the AU_U_GAP CLOSURE (§7(2)).\n');
elseif ~restored
    frep('PERM CLOSURE PROBE: INVALID — parameter restoration failed, discard this run\n');
elseif ~P2 || ~P4
    frep('PERM CLOSURE PROBE: INVALID — a control or a scan failed (§7); this run is not evidence\n');
else
    frep('PERM CLOSURE PROBE: MEASURED — P1 %s / P3 %s ; the failing prediction is adjudicated in\n', string(P1), string(P3));
    frep('  §7 and its consequence is stated there. NOT a pass, and NOT re-explained to become one.\n');
end
fclose(fid);
fprintf('perm_closure_probe: report written to %s\n', report);
type(report);

% two-pass certified normalisation, equivalence_battery.m §"two-pass normalisation" (P40 §2(3))
function [scale, b2, npass, s1] = normalise(sh, IX, innov0, exon, init, T, last, sim0, rs)
    ixr    = IX(strcmp(IX.shock, sh.cert), :);
    target = ixr.target_size;
    s1     = shock_run_arm(sh, 1.0, innov0, exon, init, T, last);
    b1     = shock_base_of(sh.base_kind, s1, sim0, rs, last);
    scale  = target / b1; npass = 1;
    while true
        s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
        if abs(b2 - target)/abs(target) < 0.01 || npass >= 4, break; end
        scale = scale * target / b2;
    end
end

% every object this probe reads, from one shocked run against the common baseline
function d = pick(s1, s0, rs, emp_scale)
    d = struct();
    d.u_gap  = s1.AU_U_GAP(rs).data   - s0.AU_U_GAP(rs).data;          % pp
    d.u_rate = s1.AU_U(rs).data       - s0.AU_U(rs).data;              % pp
    d.y_gap  = s1.AU_Y_GAP(rs).data   - s0.AU_Y_GAP(rs).data;          % fraction
    d.ystar  = 100*(s1.AU_YSTAR_L(rs).data - s0.AU_YSTAR_L(rs).data);  % %
    d.els    = 100*(s1.AU_ELS_L(rs).data   - s0.AU_ELS_L(rs).data);    % %
    d.yer    = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data));% %
    d.n      = 100*(log(s1.AU_N(rs).data)   - log(s0.AU_N(rs).data));  % %
    d.nstar  = 100*(s1.AU_NSTAR_L(rs).data - s0.AU_NSTAR_L(rs).data);  % %
    d.n_cyc  = d.n - emp_scale*d.nstar;                                % cyclical employment, %
    d.u_prod = -d.n_cyc;                                               % PRODUCTION'S closure, pp
end

function s = ternary(c, a, b)
    if c, s = a; else, s = b; end
end

function w = signword(v, c)
    if v == 0
        w = 'ZERO';
    elseif sign(v) == sign(c)
        w = 'PRODUCTION''S SIGN';
    else
        w = '*** INVERTED ***';
    end
end
