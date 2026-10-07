% dd-auspac STRUCTURAL supply block estimation (register §1.-76). CWD = auspac/blocks/.
% Estimates the Okun relation and pins the five calibrated production-function
% constants from the SAME source the series were built with.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));

% Every series this block touches goes in the mask. The labour panel ends 2025Q4, a
% quarter before the consumption panel, and the symptom of forgetting is
% "pac.estimate.init: Some variable values are missing in the database", which names
% neither the block nor the series (§1.-75).
ok = find(isfinite(dbase.AU_U_GAP.data) & isfinite(dbase.AU_Y_GAP.data) ...
        & isfinite(dbase.AU_K.data)     & isfinite(dbase.AU_ELS_L.data) ...
        & isfinite(dbase.AU_NSTAR_L.data) & isfinite(dbase.AU_NSUP_L.data) ...
        & isfinite(dbase.AU_LSUP_L.data)  & isfinite(dbase.AU_EFF_L.data) ...
        & isfinite(dbase.AU_UBAR.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+supply', pwd())), rmdir('+supply', 's'); end
if isfolder(sprintf('%s/supply', pwd())), rmdir('supply', 's'); end

dynare('supply', 'nopreprocessoroutput', 'notime')

% ⚠ PIN THE CALIBRATED CONSTANTS FROM THE BRIDGE, NOT FROM THIS FILE. supply.mod ships
% placeholders; the authoritative values are the ones build_dbase.m used to CONSTRUCT
% AU_K, AU_YSTAR_L and AU_PROD_TR. Setting them here means the model cannot solve with
% a different CES than the data was built with — the class of decoupling that has bitten
% this repo three times with hardcoded baselines.
C = load(fullfile('..', 'data', 'supply_calib.mat'));
assignp('au_delta_k',     C.delta_k);
assignp('au_delta_h',     C.delta_h);
assignp('au_ces_sigma',   C.sigma_nm);
assignp('au_ces_alpha',   C.alpha_nm);
assignp('au_ces_gamma_l', C.au_ces_gamma_l);
assignp('au_rho_hd',      C.au_rho_hd);      % §1.-96, ported from au_pac.mod:2533

% Independent re-derivation of the production-function identity ON DATA, before the
% model ever runs. If the .mod's algebra and build_dbase.m's algebra ever drift apart
% this fires here rather than surfacing as an inexplicable replication miss ten steps
% later. It is the data-side counterpart of gate WALL 8.
xi   = (C.sigma_nm - 1)/C.sigma_nm;
kk   = dbase.AU_K(rangeOLS).data;
elsl = dbase.AU_ELS_L(rangeOLS).data;
ystar_chk = C.au_ces_gamma_l + elsl + (1/xi)*log(C.alpha_nm*exp(xi*(log(kk) - elsl)) + (1 - C.alpha_nm));
ces_resid = max(abs(ystar_chk - dbase.AU_YSTAR_L(rangeOLS).data));
assert(ces_resid < 1e-12, 'supply: the .mod CES and build_dbase disagree by %.3e', ces_resid);

dyn_ols(dbase, {}, {'AU_U_GAP'}, {}, {{'au_u_rho', 'au_okun'}}, rangeOLS);

okun = pval('au_okun'); urho = pval('au_u_rho');

fid = fopen('supply_block_report.txt', 'w');
fprintf(fid, 'dd-auspac STRUCTURAL supply side — CES potential output, PIM capital, Okun\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: %s..%s (DERIVED)\n\n', char(rangeOLS(1)), char(rangeOLS(end)));

fprintf(fid, 'WHAT REPLACED WHAT (§1.-75 -> §1.-76):\n');
fprintf(fid, '  AU_YSTAR_L  potential emp x cumulated trailing-mean productivity growth\n');
fprintf(fid, '              -> CES PRODUCTION FUNCTION over perpetual-inventory capital and\n');
fprintf(fid, '                 trend effective labour, at the compiled model''s own sigma_nm\n');
fprintf(fid, '                 and alpha_nm. Capital accumulates the AUSPAC''S OWN investment,\n');
fprintf(fid, '                 so potential output is ENDOGENOUS and reads ACTUAL capital —\n');
fprintf(fid, '                 production''s own standing ruling.\n');
fprintf(fid, '  AU_PROD_TR  cumulated trailing-mean of measured productivity\n');
fprintf(fid, '              -> AU_YSTAR_L - AU_NSTAR_L, the production function''s own trend\n');
fprintf(fid, '                 productivity, whose efficiency component is the wp1044 Eq-7\n');
fprintf(fid, '                 BROKEN DETERMINISTIC TREND — a trend that cannot bend to the\n');
fprintf(fid, '                 cycle, which is what the §1.-75 price-sign finding required.\n');
fprintf(fid, '  AU_UBAR     40q ONE-SIDED trailing mean of the unemployment rate\n');
fprintf(fid, '              -> production''s OWN NAIRU proxy, the full-history two-sided\n');
fprintf(fid, '                 HP(1e5) of data/build_u_meas_rep_observable.m.\n\n');

fprintf(fid, '⚠⚠ THE NAIRU IS STILL NOT A STRUCTURAL OBJECT, AND THAT IS SAID PLAINLY.\n');
fprintf(fid, 'It is a trend of the unemployment rate. Two structural constructions were built\n');
fprintf(fid, 'and BOTH FAILED, measured (data/supply_construction_report.txt §1):\n');
fprintf(fid, '  (a) a wage-Phillips-curve NAIRU as an unobserved AR(0.97) state estimated by\n');
fprintf(fid, '      ML with a Kalman filter — PILED UP at signal/noise 1e-6 and returned a\n');
fprintf(fid, '      CONSTANT 6.28pp NAIRU with a slack coefficient of -0.019. The repo''s own\n');
fprintf(fid, '      flat-AU-Phillips finding arriving from a new direction.\n');
fprintf(fid, '  (b) an Okun-identified NAIRU — DEGENERATE, and the reason generalises: the\n');
fprintf(fid, '      NAIRU re-enters potential output through the labour-supply term (1-u*) at\n');
fprintf(fid, '      CES weight 1-alpha = 0.65, so a NAIRU identified FROM the output gap has\n');
fprintf(fid, '      no independent content. The fixed point collapses onto u* = u: y_gap sd\n');
fprintf(fid, '      falls to 0.9%% and u_gap sd to 0.33pp, i.e. no cycle at all.\n');
fprintf(fid, '  Production escapes the same circularity by making u_star_gap EXOGENOUS\n');
fprintf(fid, '  (au_pac.mod:2713, AR(0.97) on eps_ustar) and calibrating it. The auspac now\n');
fprintf(fid, '  does the same thing with the same object. NAMED DEBT, open.\n');
fprintf(fid, '  What the swap DID fix, and it is not cosmetic: the trailing mean is ONE-SIDED\n');
fprintf(fid, '  and carried a measured 0.68pp end-of-sample bias — a permanent phantom\n');
fprintf(fid, '  unemployment gap under every block that loads slack.\n\n');

fprintf(fid, 'imposed (all five read from data/supply_calib.mat, written by build_dbase.m):\n');
for nm = {'au_ces_sigma','au_ces_alpha','au_delta_k','au_delta_h','au_ces_gamma_l'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '  sigma_nm and alpha_nm are the pair au_pac.mod:2480 writes into ln_QN_nm;\n');
fprintf(fid, '  sigma_ces = 0.5178 is a DIFFERENT object (the aggregate labour-FOC estimate)\n');
fprintf(fid, '  and is a comparator only. gamma is pinned by the wp1044 §3.1.2 normalisation\n');
fprintf(fid, '  K = E*L at a base period chosen STRUCTURALLY (the quarter closest to\n');
fprintf(fid, '  potential), NOT to centre the gap — which is what leaves the gate''s mean-zero\n');
fprintf(fid, '  wall able to fail.\n');
fprintf(fid, '  CES identity re-derived on data before the model ran: max|diff| = %.3e\n\n', ces_resid);

fprintf(fid, 'estimated (dyn_ols):\n');
fprintf(fid, '  %-24s = %+.10f   (unemployment-gap persistence)\n', 'au_u_rho', urho);
fprintf(fid, '  %-24s = %+.10f   (Okun: pp of unemployment per unit of log output gap)\n', 'au_okun', okun);
fprintf(fid, '  sign check — a POSITIVE output gap must LOWER unemployment, au_okun > 0 : %s\n', string(okun > 0));
fprintf(fid, '  implied LONG-RUN Okun ratio = %.4f pp per 1%% output gap\n', okun/(1-urho)/100);
fprintf(fid, '\ncomparators (WARNINGS, never walls): the conventional Okun ratio is 0.5 and\n');
fprintf(fid, '§1.-61 measured production''s IMPLIED ratio at 0.66. Production has no single\n');
fprintf(fid, 'Okun coefficient to borrow — its unemployment comes out of a labour-supply\n');
fprintf(fid, 'block — so this is estimated, not ported. §1.-75''s values on the filter gap\n');
fprintf(fid, 'were 0.9565 / 1.7651; they are NOT comparable, because the gap they were\n');
fprintf(fid, 'estimated on is a different object.\n');

fprintf(fid, '\n⚠ THE OKUN ESTIMATE IS A GENUINE FREE ESTIMATE, AND UNDER ONE OF THE REJECTED\n');
fprintf(fid, 'DESIGNS IT WOULD NOT HAVE BEEN. Had the NAIRU been identified from the output\n');
fprintf(fid, 'gap (design (b) above), these coefficients would have BEEN the identifying\n');
fprintf(fid, 'restriction and this regression a tautology. The NAIRU is built from the\n');
fprintf(fid, 'unemployment rate alone and the output gap from the production function alone,\n');
fprintf(fid, 'so their agreement is evidence.\n');

fprintf(fid, '\nUNITS, and they matter more here than anywhere else in the auspac:\n');
fprintf(fid, '  AU_Y_GAP   FRACTION class (0.01 = 1pp), matching production''s yhat_nm_dem\n');
fprintf(fid, '             EXACTLY, so loadings on it port with NO bridge.\n');
fprintf(fid, '  AU_U_GAP   PERCENT class (pp) while production''s u_gap is FRACTION — so\n');
fprintf(fid, '             every consumer of it carries its own visible /100.\n');
fprintf(fid, '  AU_K*      $bn — and since §1.-94 SO ARE THE FLOWS, so the accumulation carries\n');
fprintf(fid, '             NO bridge at all: build_dbase.m applies M_PER_BN once per series and a\n');
fprintf(fid, '             second division inside the identity would be the double-bridge 1000x\n');
fprintf(fid, '             (the §1.-84 ik_closure_probe was VOID on exactly that). Why $bn is\n');
fprintf(fid, '             unchanged: dynatol.f is an ABSOLUTE residual tolerance (§1.-73), so a\n');
fprintf(fid, '             stock carried in $m at ~8e6 would floor its accumulation residual at\n');
fprintf(fid, '             ~1e-9 — the gate''s own wall.\n');
fprintf(fid, '  AU_N       MILLIONS of persons since §1.-94 (it was persons, ~1.5e7 at launch and\n');
fprintf(fid, '             7.1e7 by Q346), and AU_NSTAR_L / AU_NSUP_L / AU_LSUP_L are the log of\n');
fprintf(fid, '             the SAME head-count unit — the error corrections and AU_PROD_TR only\n');
fprintf(fid, '             mean anything if the two sides share a unit.\n');

fprintf(fid, '\nWHAT THIS BLOCK OWES THE GATE (new walls this pass):\n');
fprintf(fid, '  WALL 7  the capital accumulation identity inverts to machine zero\n');
fprintf(fid, '  WALL 8  the production function holds END TO END THROUGH THE SIMULATION\n');
fprintf(fid, '  WALL 9  the output gap is mean-zero and driftless WITHOUT being re-centred\n');
fprintf(fid, '  and it makes AU_UBAR a LIVE MODEL STATE: the (1 - u*/100) margin is applied\n');
fprintf(fid, '  INSIDE the model rather than folded into the bridge series, so a NAIRU shock —\n');
fprintf(fid, '  one of the ten certified standard shocks — now has transmission. Without the\n');
fprintf(fid, '  split it had NONE, because AU_U feeds no other equation. Live, still not\n');
fprintf(fid, '  structural.\n');
fprintf(fid, '  each with a negative control that can be seen failing (§1.-56).\n');

fprintf(fid, '\nSUPPLY BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('supply', fullfile('..', 'simulation', 'estimation', 'supply'), ...
    {'AU_KB', 'AU_KH', 'AU_K', 'AU_NSTAR_L', 'AU_ELS_L', 'AU_YSTAR_L', ...
     'AU_PROD_TR', 'AU_U_GAP', 'AU_U', 'AU_HD_GAP', 'AU_DPOP'}, false);
% ⚠ THE LAST TWO ARE THE REALIZED LAWS OF STATES WHOSE PERCEIVED LAWS LIVE ELSEWHERE, and
% both must be listed HERE or the joint model never gets them: AU_HD_GAP (§1.-96, the
% dwelling block carries only the perceived AR) and AU_DPOP (§1.-98 follow-up, the
% employment block likewise). ⚠⚠ OMITTING ONE DOES NOT FAIL LOUDLY — it fails as
% "res_AU_<X> ABSENT from the inverted residuals" in the identity wall that guards it,
% which is how WALL 13 caught this exact omission on its first run. That is the wall
% earning its keep, and it is the reason the §1.-96 template makes a new state owe a new
% identity wall rather than trusting the aggregation to notice.

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('supply block: estimated, cherrypicked\n');
type('supply_block_report.txt');

function assignp(nm, v)
% Write a parameter into the LIVE global M_. Never through an anonymous handle:
% @(nm) M_.params(...) captures M_ BY VALUE at creation and turns every later read
% into a vacuous one (measured 2026-08-20, register §1.-71).
global M_
ix = find(strcmp(M_.param_names, nm), 1);
assert(~isempty(ix), 'supply: parameter %s not declared in supply.mod', nm);
M_.params(ix) = v;
end
