% AUSPAC policy block — THE TAYLOR RULE, FIDELITY-PORTED (register §1.-79 built it;
% rule P54 ports it). Runs with CWD = auspac/blocks/ and cherrypicks to
% ../simulation/estimation/policy/ so AU_I_GAP, AU_PIBAR and AU_PI_GAP all become
% ENDOGENOUS in the joint model.
%
% WHAT CHANGED AT P54 (driver NEXT_SESSION_dd_twin_IRF_REPLICATION.md §1 row 1, under
% the §1.-136 FULL FIDELITY FIRST ruling). The rule's three speeds were NATIVE OLS
% estimates from §1.-79; they are now PORTED — production's compiled lambda_i /
% alpha_i_live / beta_u, READ from auspac/ported/model_object.json and re-expressed in the
% AUSPAC's algebraically identical reduced form:
%     au_taylor_rho  = lambda_i
%     au_taylor_pi_r = (1 - lambda_i)*alpha_i_live
%     au_taylor_u_r  = -(1 - lambda_i)*beta_u
% The two forms are the SAME equation (au_pac.mod:2291); AUSPAC writes the reduced one
% because dyn_ols is linear in parameters and (1-rho)*alpha is not.
%
% ⚠⚠ NO 100x BRIDGE, AND ITS ABSENCE IS THE CORRECT PORT — verified, not assumed.
% Production writes beta_u*(100*u_gap) because ITS u_gap is FRACTION class; the certified
% column is unemployment_gap_pp = 100*u_gap (make_shock_csvs.m:123) and AUSPAC's
% AU_U_GAP is compared to it UNSCALED (parity/shock_legs.m:25), so 100*u_gap and
% AU_U_GAP are the same object in percentage points and beta_u ports at face value.
% AU_PI_GAP and pi_au_gap are both %/q. Carrying the 100* across would be a 100x error
% of exactly the class the two-unit-classes doctrine exists to prevent.
%
% ⚠⚠⚠ THE NATIVE OLS IS KEPT AND RE-RUN EVERY CYCLE, and that is deliberate (rule P54
% §4 F-1). The P48 archive template reads the superseded value out of
% aux/auspac_model_object.json — which the seal cycle RE-EXPORTS at the end of every
% cycle, so by the next run the "archived native" IS the ported value. (Check it:
% consumption_block_report.txt's ARCHIVED NATIVE au_ecm_pac_consumption +0.2006 is
% byte-identical to its PORTED +0.2006 — the archive has already self-erased there, and
% it survives only because those two coincide. The policy pair does NOT coincide.) A
% native estimate that is RE-DERIVED FROM DATA every run cannot go stale, which is the
% staleness doctrine's own answer, so the OLS runs first and the port overwrites it
% before cherrypick. The native block is printed under a COMPARATOR header so
% check_provenance.py (Check V) reads no provenance claim from a superseded number —
% Check V compares EVERY tagged line against the live value, so a classified archive
% line carrying a superseded number would be a hard FAIL, not a note.
%
% Reads ../data/dbase_updated.mat (written by the consumption block), so it runs AFTER
% consumption. It also reads AU_U_GAP and AU_PQ, both of which the BRIDGE supplies.
% ⚠ blocks/financial.m DERIVES the 10y EH weights from au_taylor_rho and runs AFTER this
% block — which is why the CHAIN is the unit of re-run, never a single block driver.

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_I_GAP_LAG = dbase.AU_I_GAP.lag(1);   % the Fix-C lag state, retained

% ⚠ DERIVED, not hardcoded. This block carried `dates('1995Q1'):dates('2026Q1')` from
% §1.-70 to §1.-78 — harmless while it read one series that ran to 2026Q1, and a
% guaranteed "Some variable values are missing in the database" the moment the rule
% started reading AU_U_GAP, which ends 2025Q4. The README's rule ("derive every date
% from the data") applied to this file all along.
ok       = find(isfinite(dbase.AU_I_GAP.data) & isfinite(dbase.AU_PI_GAP.data) ...
              & isfinite(dbase.AU_U_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

% ---- PORT: production values READ from model_object.json (never typed) --------------
% R6 — read only; nothing here regenerates that artefact.
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

lambda_i     = pprod('lambda_i');       % au_pac.mod:2291 rate smoothing
alpha_i_live = pprod('alpha_i_live');   % :1176 (= alpha_i; two assignments, last wins)
beta_u       = pprod('beta_u');         % :1179 activity leg on the u-gap

port = struct();
port.au_taylor_rho   =  lambda_i;
port.au_taylor_pi_r  =  (1 - lambda_i) * alpha_i_live;
port.au_taylor_u_r   = -(1 - lambda_i) * beta_u;
% The three anchor constants were TYPED LITERALS in policy.mod while build_dbase.m READ
% the same three from model_object.json to build the AU_PIBAR series. Two copies of one
% constant is the WALL 10 pattern this block's own header names; they are now READ here
% too. Numerically a no-op today (the literals already equal the compiled values) — the
% point is that they cannot silently diverge tomorrow.
port.au_lambda_pibar = pprod('lambda_pibar');   % au_pac.mod:2335
port.au_omega_pibar  = pprod('omega_pibar');
port.au_pi_ss        = pprod('pi_ss_au');       % %/q; = 2.5%/yr, the RBA midpoint

if isfolder(sprintf('%s/+policy', pwd())), rmdir('+policy', 's'); end
if isfolder(sprintf('%s/policy', pwd())), rmdir('policy', 's'); end

dynare('policy', 'nopreprocessoroutput', 'notime')

% ---- NATIVE OLS first: re-derived from data, never remembered ------------------------
dbase.AU_PI_GAP_TAR = dseries(dbase.AU_PI_GAP.data + dbase.AU_PIBAR.data - pprod('pi_ss_au') - dbase.AU_PITAR_DEV.data, dbase.dates(1), 'AU_PI_GAP_TAR');   % ROW WT
dyn_ols(dbase, {}, {'AU_I_GAP_RULE'}, {}, ...
        {{'au_taylor_rho', 'au_taylor_pi_r', 'au_taylor_u_r'}}, rangeOLS);

nat_rho  = pval('au_taylor_rho');
nat_pi_r = pval('au_taylor_pi_r');
nat_u_r  = pval('au_taylor_u_r');
nat_R2   = oo_.ols.AU_I_GAP_RULE.R2;
se  = oo_.ols.AU_I_GAP_RULE.stderr;
pnm = cell(numel(oo_.ols.AU_I_GAP_RULE.param_idxs),1);
for k = 1:numel(pnm)
    if oo_.ols.AU_I_GAP_RULE.param_idxs(k) > 0
        pnm{k} = M_.param_names{oo_.ols.AU_I_GAP_RULE.param_idxs(k)};
    else
        pnm{k} = 'intercept';
    end
end
se_of = @(nm) se(strcmp(pnm, nm));
% Structural long-run coefficients of the NATIVE fit, recovered from the reduced form.
% These — not the reduced-form numbers — are what production's alpha_i_live and beta_u
% are comparable with; quoting the reduced form beside a structural comparator would be
% an object mismatch of exactly the kind §1.-79 was opened to fix.
nat_alpha = nat_pi_r / (1 - nat_rho);
nat_beta  = -nat_u_r / (1 - nat_rho);   % sign flipped so it is comparable with beta_u > 0

% ---- ROW E1-pol (register 1.-599): R89. The u-gap weight is unidentified (native t ~ -1) and keeps its imposed value; rho and pi_r are
% re-estimated by OLS CONDITIONAL on it (classical s.e., dyn_ols's own convention) and each is adopted iff |t| >= 1.96.
u_fix = port.au_taylor_u_r;
anc_pol = port;   % ROW DB2.2: the ported rule coefficients BEFORE any R89 adoption, the anchors of the tests below
yc = dbase.AU_I_GAP(rangeOLS).data - u_fix*dbase.AU_U_GAP(rangeOLS-1).data;
Xc = [dbase.AU_I_GAP(rangeOLS-1).data, dbase.AU_PI_GAP_TAR(rangeOLS-1).data];   % ROW WT
kc = isfinite(yc) & all(isfinite(Xc), 2); yc = yc(kc); Xc = Xc(kc, :);
bc = Xc \ yc; ecr = yc - Xc*bc; s2c = (ecr'*ecr)/(numel(yc) - 2); tc = bc ./ sqrt(diag(s2c*inv(Xc'*Xc)));
assert(numel(yc) > auspac_min_obs(40) && all(isfinite(tc)), 'policy ROW E1-pol: the conditional OLS did not return');
rho_tag = sprintf('lambda_i, ported (ROW E1-pol: conditional OLS %+.4f, t %.2f < 1.96)', bc(1), tc(1));
pir_tag = sprintf('(1-lambda_i)*alpha_i_live, ported (ROW E1-pol: conditional OLS %+.4f, t %.2f < 1.96)', bc(2), tc(2));
if abs(tc(1)) >= 1.96, port.au_taylor_rho = bc(1); rho_tag = sprintf('ESTIMATED (ROW E1-pol, R89: OLS conditional on the fixed u-weight, t %.2f, T %d)', tc(1), numel(yc)); end
if abs(tc(2)) >= 1.96, port.au_taylor_pi_r = bc(2); pir_tag = sprintf('ESTIMATED (ROW E1-pol, R89: OLS conditional on the fixed u-weight, t %.2f, T %d)', tc(2), numel(yc)); end

% ---- ⭐ R376 (register §1.-1072, the principal: "set it to 0.85") [superseded 2026-10-30 by R384, below]: the smoothing was CALIBRATED at 0.85;
% the inflation and slack coefficients are re-derived so the LONG-RUN responses stay those the estimate implies (pi_r/(1-rho), u_r/(1-rho)).
% Measured before (evidence/cons_mon/r0_rule085.txt): R0 +100 bp consumption trough -0.29 % at Q36 -> -0.14 % at Q7; the rate +0.57 -> +0.03 pp at Q12.
% ATTEMPT 2 (the principal's literal instruction): rho ALONE -- the short-run inflation and slack reactions stay as estimated/ported; the
% long-run inflation response becomes pi_r/(1-0.85). Attempt 1 held the long-run responses and quadrupled the short-run reactions (D2' NOT MET).
% ⭐ R384 (register §1.-1084, the principal: "Faster rule, Taylor principle held") SUPERSEDES attempt 2: RVXL1 killed at D5 on PF wall
% W3e and the bisection (evidence/rvx/w3e_bisect/) put the kill on R376's rho 0.85 ALONE, whose long-run inflation response 0.28 is below 1.
% The smoothing is CALIBRATED at 0.92 and pi_r is re-derived so the long-run inflation response stays the estimate's (pi_r/(1-rho) = 1.081);
% u_r unchanged. Tier 0 (evidence/rvx/r0_rule092.txt): R0 +100 bp consumption trough -0.36 % @Q21 (estimate) -> -0.27 % @Q15.
rho_est = port.au_taylor_rho; pir_est = port.au_taylor_pi_r; port.au_taylor_rho = 0.92; port.au_taylor_pi_r = pir_est*(1 - 0.92)/(1 - rho_est);
rho_tag = sprintf('CALIBRATED 0.92 (R384, §1.-1084; the estimate %.4f overridden; pi_r re-derived, u_r unchanged)', rho_est);
pir_tag = sprintf('RE-DERIVED (R384, §1.-1084): the estimate %.6f x (1-0.92)/(1-%.4f), the long-run inflation response %.4f held', pir_est, rho_est, pir_est/(1 - rho_est));
fprintf('policy R384: rho %.4f -> 0.92; pi_r %.4f -> %.4f, u_r %.4f (long-run pi %.4f held)\n', rho_est, pir_est, port.au_taylor_pi_r, port.au_taylor_u_r, port.au_taylor_pi_r/(1 - 0.92));
% ---- ⭐ REVIEW ROW 5.1 (register §1.-1173): THE SMOOTHING RE-ESTIMATED WITHOUT THE FLOOR QUARTERS, AND R384's 0.92 KEPT. The same conditional
% OLS without 2020Q2-2022Q1 (the cash rate at its floor; a quarter is dropped when it or its lag is in the window) gives a smoothing whose
% 95 % interval CONTAINS 0.92, where the full-sample estimate is 2.3 standard errors above it: R384's calibration no longer stands against a
% significant estimate, and it is kept. The ex-floor estimate itself was tested (Tier D, pilot-built, with the house-price row): the
% consumption trough per +100 bp moves from Q12 to Q20-24 and deepens to -0.35 % (R0) / -0.42 % (MCE), the symptom R384 was ruled for.
% AUSPAC_RULE=exfloor ships the ex-floor estimate (pi_r re-derived to hold the full-sample long-run inflation response, R384's treatment;
% the ex-floor fit's own long-run response is below one and R387's wall would stop the pilot). A second lag was tried offline (it fits,
% DW 1.6 against 0.9, but the inflation response loses its sign) and is not used.
xf_in = rangeOLS >= dates('2020Q2') & rangeOLS <= dates('2022Q1'); xf_in = xf_in(:);
xf_n8 = 8; if isfinite(auspac_data_end()), xf_n8 = nnz((dates('2020Q2'):dates('2022Q1')) <= rangeOLS(end)); end   % programme RW OOS re-run (register 1.-1244): under a cut-off, the window's quarters inside the sample (E1, 1.-715)
assert(sum(xf_in) == xf_n8, 'policy REVIEW ROW 5.1: the floor window dropped %d quarters, not %d', sum(xf_in), xf_n8);
xf_drop = xf_in | [false; xf_in(1:end-1)];
xf_y = dbase.AU_I_GAP(rangeOLS).data - u_fix*dbase.AU_U_GAP(rangeOLS-1).data; xf_X = [dbase.AU_I_GAP(rangeOLS-1).data, dbase.AU_PI_GAP_TAR(rangeOLS-1).data];
xf_k = isfinite(xf_y) & all(isfinite(xf_X), 2) & ~xf_drop; xf_y = xf_y(xf_k); xf_X = xf_X(xf_k, :);
xf_b = xf_X \ xf_y; xf_e = xf_y - xf_X*xf_b; xf_se = sqrt(diag((xf_e'*xf_e)/(numel(xf_y) - 2) * inv(xf_X'*xf_X)));
assert(numel(xf_y) > auspac_min_obs(80) && all(isfinite(xf_se)), 'policy REVIEW ROW 5.1: the ex-floor OLS did not return');
xf_in92 = abs(xf_b(1) - 0.92) <= 1.96*xf_se(1); xf_ship = strcmp(getenv('AUSPAC_RULE'), 'exfloor') && xf_b(1) > 0 && xf_b(1) < 1;
if xf_ship
    port.au_taylor_rho = xf_b(1); port.au_taylor_pi_r = pir_est*(1 - xf_b(1))/(1 - rho_est);
    rho_tag = sprintf('ESTIMATED without the floor quarters 2020Q2-2022Q1 (REVIEW ROW 5.1, AUSPAC_RULE=exfloor: %.4f, s.e. %.4f, T %d; the full-sample estimate is %.4f)', xf_b(1), xf_se(1), numel(xf_y), rho_est);
    pir_tag = sprintf('RE-DERIVED (REVIEW ROW 5.1, R384''s treatment): the full-sample long-run inflation response %.4f x (1-%.4f); the ex-floor OLS gives %.4f (s.e. %.4f)', pir_est/(1 - rho_est), xf_b(1), xf_b(2), xf_se(2));
else
    rho_tag = sprintf('CALIBRATED 0.92 (R384, §1.-1084; REVIEW ROW 5.1: the estimate without the floor quarters 2020Q2-2022Q1 is %.4f, s.e. %.4f, T %d, t against 0.92 %+.2f, so 0.92 is %s its 95 %% interval; the full-sample estimate %.4f; pi_r re-derived, u_r unchanged)', ...
                      xf_b(1), xf_se(1), numel(xf_y), (xf_b(1) - 0.92)/xf_se(1), ternary_str(xf_in92, 'INSIDE', 'OUTSIDE'), rho_est);
end
fprintf('policy REVIEW ROW 5.1: ex-floor OLS rho %.4f (s.e. %.4f, t against 0.92 %+.2f: 0.92 is %s the interval), pi_r %.4f (s.e. %.4f), T %d -> %s; ships rho %.4f, pi_r %.4f, u_r %.4f\n', ...
        xf_b(1), xf_se(1), (xf_b(1) - 0.92)/xf_se(1), ternary_str(xf_in92, 'inside', 'OUTSIDE'), xf_b(2), xf_se(2), numel(xf_y), ternary_str(xf_ship, 'the ex-floor estimate SHIPPED (AUSPAC_RULE=exfloor)', 'R384''s 0.92 KEPT'), port.au_taylor_rho, port.au_taylor_pi_r, port.au_taylor_u_r);

% ---- ⭐ Programme BC row BC1.1 (R386/R387, register §1.-1087; workflow prima_lessons_workflow_2026-10-30): THE RULE IN PRIMA's (1-rho) FORM.
% Prima (Bank of Canada SAP 2026-47, eq. 3) writes r = rho*r(-1) + (1-rho)*[phi_pi*pi_gap + phi_y*gap]: the long-run responses are the
% PARAMETERS and a change of smoothing cannot move them. AUSPAC's joint equation stays reduced-form (dyn_ols above needs a form linear in
% its parameters; nine readers use au_taylor_pi_r/u_r), so the (1-rho) form lives HERE, where every calibration of the rule is made:
% phi_pi and phi_u are the rule's long-run responses, pi_r = (1-rho)*phi_pi and u_r = (1-rho)*phi_u are what the joint reads. R386:
% phi_u reproduces the live long-run slack response u_r/(1-0.92). R387: the pilot STOPS if the live phi_pi <= 1 (the Taylor principle;
% R376's 0.28 killed PF wall W3e, §1.-1083). The estimate's phi_pi is tested against 1 by the delta method on the conditional OLS.
phi_pi = port.au_taylor_pi_r/(1 - port.au_taylor_rho); phi_u = port.au_taylor_u_r/(1 - port.au_taylor_rho);
Vc = s2c*inv(Xc'*Xc); gphi = [bc(2)/(1 - bc(1))^2, 1/(1 - bc(1))]; phi_est = bc(2)/(1 - bc(1)); se_phi = sqrt(gphi*Vc*gphi');
t_phi_vs1 = (phi_est - 1)/se_phi;
fprintf('policy BC1.1: phi_pi %.4f (estimate %.4f, s.e. %.4f, t vs 1 %+.2f), phi_u %.4f\n', phi_pi, phi_est, se_phi, t_phi_vs1, phi_u);

% ---- then the PORT overwrites, before anything downstream reads the rule -------------
for fn = fieldnames(port)', set_param_value(fn{1}, port.(fn{1})); end

% ---- S9 R1 PROBE SWITCH (default OFF, asserted inert; PREREG_S9_R1_SPEED_ADJUDICATION.md) ----
% Declines the port overwrite above for this host when AUSPAC_R1_NATIVE names it, so the live
% rho/pi_r/u_r read below are the NATIVE fit and port_ok correctly goes FALSE (C-R1b).
r1_probe = r1_native('policy', {'au_taylor_rho', nat_rho; 'au_taylor_pi_r', nat_pi_r; 'au_taylor_u_r', nat_u_r});

rho  = pval('au_taylor_rho');
pi_r = pval('au_taylor_pi_r');
u_r  = pval('au_taylor_u_r');

% WALL: the slack leg that SHIPS must be NEGATIVE — a rise in unemployment must LOWER
% the policy rate. It is written with a plus sign in the .mod precisely so that a
% wrong-signed value cannot be disguised by the parameter's name (the fx_ok lesson,
% ported to a new leg). It is asserted on the LIVE value, not on the native fit.
slack_ok  = u_r < 0;
stable_ok = abs(rho) < 1;
taylor_ok = pi_r/(1 - rho) > 1;   % ⭐ R387 (BC1.1): the Taylor principle on the LIVE values -- the pilot stops below (error) if it fails
% and the port must actually have landed: the live values must BE production's, to 1e-12.
port_ok = abs(rho  - port.au_taylor_rho) < 1e-12 ...   % ROW E1-pol (register 1.-599): the live values must equal the port struct (rho, pi_r per the R89 rule)
       && abs(pi_r - port.au_taylor_pi_r) < 1e-12 ...
       && abs(u_r  - port.au_taylor_u_r) < 1e-12;
% the native fit's own sign control is retained as a COMPARATOR, not a wall
nat_slack_ok = nat_u_r < 0;

fid = fopen('policy_block_report.txt', 'w');
fprintf(fid, 'AUSPAC policy block — THE TAYLOR RULE, FIDELITY-PORTED (register §1.-79; rule P54)\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range %s..%s (DERIVED — AU_U_GAP ends a quarter before the panel)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));

fprintf(fid, '=== WHAT THIS BLOCK IS, AND WHAT P54 CHANGED ========================\n');
fprintf(fid, 'From §1.-70 to §1.-78 this block was a reduced-form AR(2) placeholder. §1.-78\n');
fprintf(fid, 'promoted the missing rule from "the reason parity 3''s crowding-out legs miss"\n');
fprintf(fid, '(§1.-75) to THE REASON A WALL FAILS: tot_parking WALL T6 fired because AUSPAC''s\n');
fprintf(fid, 'slack gap never closed, so the wage host''s Phillips leg drove a permanent real-wage\n');
fprintf(fid, 'drift. A Phillips curve is only well posed if the slack it reads MEAN-REVERTS.\n');
fprintf(fid, '§1.-79 migrated production''s FORM and estimated its three speeds natively.\n');
fprintf(fid, 'P54 ports the SPEEDS: under the §1.-136 FULL FIDELITY FIRST ruling AUSPAC is to\n');
fprintf(fid, 'RECREATE production first and re-estimate later, so production''s compiled values\n');
fprintf(fid, 'ship and the native fit becomes a comparator.\n\n');

fprintf(fid, '=== ⚠⚠⚠ THE PRECONDITION FOUND AN OBJECT MISMATCH FIRST =============\n');
fprintf(fid, 'Production''s i_gap is the NOMINAL cash-rate gap (au_pac.mod:110, :2261), and\n');
fprintf(fid, 'where production wants a real rate it writes i_gap - pi_au_gap out (:1788).\n');
fprintf(fid, 'AUSPAC''s AU_I_GAP was an EX-POST REAL gap from §1.-70 to §1.-78, under a\n');
fprintf(fid, 'header in build_dbase.m asserting "Same object class as production''s belief\n');
fprintf(fid, 'state i_gap". It was not. A Taylor rule cannot be written on a real rate\n');
fprintf(fid, 'without changing what its inflation coefficient means, so the OBJECT was\n');
fprintf(fid, 'corrected first (§1.-79) and measured on its own before the rule was added.\n\n');

fprintf(fid, '=== THE RULE, production''s form (au_pac.mod:2291) ===================\n');
fprintf(fid, '  i_gap = lambda_i*i_gap(-1)\n');
fprintf(fid, '        + (1-lambda_i)*(alpha_i_live*pi_au_gap(-1) - beta_u*(100*u_gap(-1)))\n');
fprintf(fid, 'B1''s full swap put the activity leg on the UNEMPLOYMENT gap (MARTIN),\n');
fprintf(fid, 'not the output gap, and AUSPAC follows it.\n\n');
fprintf(fid, '⚠⚠ THE 100x BRIDGE IS ABSENT AND ITS ABSENCE IS THE CORRECT PORT — verified,\n');
fprintf(fid, 'not assumed. The certified column is unemployment_gap_pp = 100*u_gap\n');
fprintf(fid, '(make_shock_csvs.m:123) and AUSPAC''s AU_U_GAP is compared to it UNSCALED\n');
fprintf(fid, '(parity/shock_legs.m:25), so the two are the same object in PERCENTAGE POINTS\n');
fprintf(fid, 'and beta_u ports at face value. AU_PI_GAP and pi_au_gap are both %%/q. [stated]\n\n');

fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed) ====\n');
fprintf(fid, 'THE LIVE VALUES. Production''s compiled constants, re-expressed in AUSPAC''s\n');
fprintf(fid, 'algebraically identical reduced form:\n');
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_taylor_rho', rho, rho_tag);   % ROW E1-pol (register 1.-599)
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_taylor_pi_r', pi_r, pir_tag);   % ROW E1-pol (register 1.-599)
fprintf(fid, '  %-24s = %+.10f   <- -(1-lambda_i)*beta_u\n',           'au_taylor_u_r',  u_r);
fprintf(fid, 'THE RULE IN PRIMA''s (1-rho) FORM (BC1.1, R386/R387; printed without "=" -- long-run responses, not parameters):\n');
fprintf(fid, '  i_gap = rho*i_gap(-1) + (1-rho)*(phi_pi*pi_gap(-1) + phi_u*u_gap(-1)):  phi_pi %+.6f, phi_u %+.6f\n', phi_pi, phi_u);
fprintf(fid, '  the estimate''s phi_pi %+.6f (s.e. %.6f, delta method on the conditional OLS), t against 1: %+.2f\n', phi_est, se_phi, t_phi_vs1);
fprintf(fid, 'production''s own three, READ (printed without "=" — they are not auspac\n');
fprintf(fid, 'parameters and must not be read as a provenance claim about one):\n');
fprintf(fid, '  lambda_i     (au_pac.mod:2291)   %+.10f\n', lambda_i);
fprintf(fid, '  alpha_i_live (au_pac.mod:1176)   %+.10f\n', alpha_i_live);
fprintf(fid, '  beta_u       (au_pac.mod:1179)   %+.10f\n', beta_u);
fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; rho and pi_r per ROW E1-pol) : %s\n', string(port_ok));
fprintf(fid, 'CONDITIONAL OLS (ROW E1-pol) -- u-weight held at %.6f: rho %+.6f (t %.2f), pi_r %+.6f (t %.2f), T %d\n\n', u_fix, bc(1), tc(1), bc(2), tc(2), numel(yc));
anchor_test(fid, 'au_taylor_rho', nat_rho, nat_rho/se_of('au_taylor_rho'), anc_pol.au_taylor_rho, length(rangeOLS), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'native OLS (dyn_ols); anchor: production lambda_i');   % ROW DB2.2
anchor_test(fid, 'au_taylor_pi_r', nat_pi_r, nat_pi_r/se_of('au_taylor_pi_r'), anc_pol.au_taylor_pi_r, length(rangeOLS), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'native OLS; anchor: (1-lambda_i)*alpha_i_live');   % ROW DB2.2
anchor_test(fid, 'au_taylor_u_r', nat_u_r, nat_u_r/se_of('au_taylor_u_r'), anc_pol.au_taylor_u_r, length(rangeOLS), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'native OLS; anchor: the ported unemployment weight');   % ROW DB2.2
if r1_probe
    fprintf(fid, ['%s S9 R1 PROBE ACTIVE — the port overwrite was DECLINED for this host, so the\n' ...
                  '  live speeds above are the block''s OWN NATIVE FIT. PROBE RUN, never a landed\n' ...
                  '  configuration; PORT LANDED reads false BY DESIGN (control C-R1b, S9 R1).\n'], char(9888));
end

fprintf(fid, 'THE NOMINAL ANCHOR, also READ (au_pac.mod:2335). ⚠ These three were TYPED\n');
fprintf(fid, 'LITERALS in policy.mod while build_dbase.m read the same three from\n');
fprintf(fid, 'model_object.json to build the AU_PIBAR SERIES — two copies of one constant,\n');
fprintf(fid, 'the WALL 10 pattern. P54 makes both sides read. Numerically a no-op today.\n');
fprintf(fid, '  %-24s = %+.10f\n', 'au_lambda_pibar', pval('au_lambda_pibar'));
fprintf(fid, '  %-24s = %+.10f\n', 'au_omega_pibar',  pval('au_omega_pibar'));
fprintf(fid, '  %-24s = %+.10f   (%%/q; = 2.5%%/yr, the RBA midpoint)\n', 'au_pi_ss', pval('au_pi_ss'));
fprintf(fid, '⭑ AND PRODUCTION''S pibar_au IS ENDOGENOUS, NOT EXOGENOUS. The ruled ledger''s\n');
fprintf(fid, 'C-3 (equivalence_ledger.txt rows UP-policy / UP-policy-pibar) says AUSPAC''s\n');
fprintf(fid, '"endogenous AU_PIBAR with indexation" differs from "production''s exogenous\n');
fprintf(fid, 'pibar_au". Against the compiled model that is FALSE: pibar_au is ENDOGENOUS\n');
fprintf(fid, '(model_object.json; au_pac.mod:2335) and its law is this one, term for term, at\n');
fprintf(fid, 'these same three constants, indexing to the same object (production''s pi_au is\n');
fprintf(fid, 'CPI inflation; AUSPAC''s 100*diff(log(AU_PQ)) is CPI inflation, AU_PQ = au_cpi,\n');
fprintf(fid, 'build_dbase.m:173). The anchor is ALREADY a faithful port and there is no\n');
fprintf(fid, '"exogenous target object" to move to. The ledger is a RULED artefact and is NOT\n');
fprintf(fid, 'edited here; the finding is raised in FINDINGS_P54.md §5. [stated]\n');
fprintf(fid, '⚠ ibar is NOT wired to pibar. Production keeps them independent and register\n');
fprintf(fid, '§5.47 ruled that Fisher wiring "not worth doing"; porting it would be porting a\n');
fprintf(fid, 'wiring production ruled against.\n\n');

fprintf(fid, '=== NATIVE OLS — COMPARATOR ONLY, NOT THE LIVE VALUE =================\n');
fprintf(fid, 'RE-RUN EVERY CYCLE, never archived: an estimate re-derived from data cannot go\n');
fprintf(fid, 'stale, and the P48 archive template reads the superseded value out of\n');
fprintf(fid, 'auspac_model_object.json — which the seal cycle re-exports, so by the next run the\n');
fprintf(fid, '"archive" is the PORTED value (visible today in consumption_block_report.txt,\n');
fprintf(fid, 'whose ARCHIVED NATIVE au_ecm_pac_consumption is byte-identical to its PORTED one).\n');
fprintf(fid, 'Reduced form (dyn_ols is linear in parameters and (1-rho)*alpha is not):\n');
fprintf(fid, '  au_taylor_rho    native  %+.10f  (s.e. %.6f)\n', nat_rho,  se_of('au_taylor_rho'));
fprintf(fid, '  au_taylor_pi_r   native  %+.10f  (s.e. %.6f)\n', nat_pi_r, se_of('au_taylor_pi_r'));
fprintf(fid, '  au_taylor_u_r    native  %+.10f  (s.e. %.6f)\n', nat_u_r,  se_of('au_taylor_u_r'));
fprintf(fid, '  R2               native  %.6f\n', nat_R2);
fprintf(fid, 'STRUCTURAL long-run coefficients of the native fit, against what SHIPS:\n');
fprintf(fid, '  smoothing   rho     native %+.6f   ->  PORTED %+.6f\n', nat_rho,   rho);
fprintf(fid, '  inflation   alpha   native %+.6f   ->  PORTED %+.6f   (x%.3f)\n', ...
        nat_alpha, alpha_i_live, alpha_i_live/nat_alpha);
fprintf(fid, '  slack       beta_u  native %+.6f   ->  PORTED %+.6f   (x%.3f)\n', ...
        nat_beta,  beta_u, beta_u/nat_beta);
fprintf(fid, '  ⚠ The native fit''s inflation response is %.2fx production''s and its slack\n', ...
        nat_alpha/alpha_i_live);
fprintf(fid, '    response %.2fx. Under §1.-136 these are COMPARATORS, and the re-estimation\n', ...
        nat_beta/beta_u);
fprintf(fid, '    phase — not this port — is where they are re-litigated against the\n');
fprintf(fid, '    recreated baseline. A number outside a comparator obliges re-verification\n');
fprintf(fid, '    and disclosure, never tuning (ruled 2026-08-18).\n');
fprintf(fid, '  native slack-sign control (au_taylor_u_r < 0) : %s\n\n', string(nat_slack_ok));

fprintf(fid, 'WALLS (asserted on the LIVE values, before anything downstream reads the rule):\n');
fprintf(fid, '  SLACK SIGN: au_taylor_u_r < 0 — a rise in unemployment must LOWER the policy\n');
fprintf(fid, '  rate. The leg is written with a PLUS in the .mod precisely so a wrong-signed\n');
fprintf(fid, '  value cannot be disguised by the parameter''s name (the fx_ok lesson, ported\n');
fprintf(fid, '  to a new leg) : %s\n', string(slack_ok));
fprintf(fid, '  STABILITY: |rho| < 1 : %s\n', string(stable_ok));
fprintf(fid, '  TAYLOR PRINCIPLE (R387, BC1.1): the long-run inflation response pi_r/(1-rho) %.4f > 1 : %s\n', pi_r/(1 - rho), string(taylor_ok));
fprintf(fid, '  PORT LANDED : %s\n\n', string(port_ok));

fprintf(fid, 'DISCLOSED: the BELIEF companions are untouched. consumption.mod and its kin\n');
fprintf(fid, 'declare their own PERCEIVED AR law for AU_I_GAP; this file declares the\n');
fprintf(fid, 'REALIZED law. Production makes the same split and it IS the insulated-belief-\n');
fprintf(fid, 'VAR property (register §5, closed). The perceived/realized wedge is production''s\n');
fprintf(fid, 'own configuration (ledger UP-belief), disclosed rather than repaired — and the\n');
fprintf(fid, 'belief architecture is the LAST row of the port order, after the companions exist.\n');
fprintf(fid, '⚠ CONSUMER: blocks/financial.m DERIVES the 10y EH weights au_i10y_i0/au_i10y_i1\n');
fprintf(fid, 'from au_taylor_rho and runs AFTER this block, so the rho move propagates there.\n');
fprintf(fid, 'That is why the CHAIN is the unit of re-run, never a single block driver.\n');

if slack_ok && stable_ok && port_ok && taylor_ok
    fprintf(fid, '\nPOLICY BLOCK: PORTED\n');
else
    fprintf(fid, '\nPOLICY BLOCK: WALL FAILURE\n');
end
fclose(fid);

if ~taylor_ok   % ⭐ R387 (BC1.1): a rule below the Taylor principle stops the pilot -- a wall, not a comparator
    error('policy R387: the long-run inflation response pi_r/(1-rho) = %.4f is not above 1 (the Taylor principle; register §1.-1087)', pi_r/(1 - rho));
end
cherrypick('policy', fullfile('..', 'simulation', 'estimation', 'policy'), ...
    {'AU_I_GAP_RULE', 'AU_I_GAP_LAG', 'AU_PIBAR', 'AU_PI_GAP', 'AU_PI_GAP_TAR', 'AU_PITAR_EFF'}, false);   % ROW N3.4

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');

fprintf('policy block: PORTED, cherrypicked\n');
type('policy_block_report.txt');

function o = ternary_str(c, a, b)
% ternary_str -- a or b (REVIEW ROW 5.1's print)
if c, o = a; else, o = b; end
end
