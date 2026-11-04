#!/usr/bin/env python3
"""apply_RX1.py -- programme RX, row RX1 (ruling R409, register §1.-1131; PREREG_RX1.md): an RBA-type real exchange rate in the dd-form model.
E1 the gap's history is the real TWI NET of AU_S_BAR (build_dbase.m) + control RX-C1 (financial_anchors.m);
E2 the gap law gains the RBA momentum term au_s_mom*d(AU_S_GAP + AU_S_BAR)(-1), estimated in financial.m with au_s_rho at the ruled 0.775 (R273);
E3 the nominal law is the real-rate identity in differences (prices.mod/prices.m), au_lambda_ppp retired; auspac_baseline.m's PPP add-factor is 0 without it.
Every anchor is asserted to occur exactly once. Usage: python3 apply_RX1.py --root <tree> [--live]  (--live is required to edit the real repo)."""
import pathlib, sys
REPO = pathlib.Path('/Users/davidstephan/Documents/AUSPAC').resolve()
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve() if '--root' in sys.argv else None
assert root is not None, 'apply_RX1: --root is required'
assert root != REPO or '--live' in sys.argv, 'apply_RX1: refusing to edit the live repo without --live'

def edit(rel, pairs):
    p = root / rel; t = p.read_text()
    for old, new in pairs:
        n = t.count(old); assert n == 1, f'apply_RX1: {rel}: anchor found {n} times: {old[:90]!r}'
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_RX1: {rel}: {len(pairs)} edit(s)')

# ---- E1: history (build_dbase.m) ----
edit('auspac/data/build_dbase.m', [
 ("AU_S_GAP    = -(ln_twi - mean(ln_twi, 'omitnan'));   % NEGATIVE = APPRECIATION\n",
  "AU_S_GAP    = -(ln_twi - mean(ln_twi, 'omitnan'));   % NEGATIVE = APPRECIATION\n"
  "% ⭐⭐ ROW RX1 (R409, register §1.-1131; research/model_build/programmes/rba_exchange_rate_2026-11-05/PREREG_RX1.md): THE GAP IS A GAP. The model's total real\n"
  "% exchange rate is AU_S_BAR + AU_S_GAP (the nominal law, R368's A$ commodity price), so the gap's history is the real TWI NET of the commodity equilibrium\n"
  "% AU_S_BAR = -theta_rer_com*100*(AU_PCOM_BAR - mean) -- financial_anchors.m's formula, bar = level on history, the FEER leg zero on history. theta_rer_com is\n"
  "% the PORTED 0.214 (BIS-corroborated, register 2026-08-11: 'do not move it'). [superseded by RX1] the gap's history was the WHOLE real TWI (IRD1c, §1.-1130).\n"
  "% The whole rate is kept as AU_S_REAL_HIST for control RX-C1 (financial_anchors.m).\n"
  "rx1_real = AU_S_GAP;\n"
  "rx1_sbar = -pprod('theta_rer_com')*100*(AU_PCOM_L - mean(AU_PCOM_L(isfinite(AU_PCOM_L))));\n"
  "AU_S_GAP = rx1_real - rx1_sbar;\n"
  "fprintf('build_dbase ROW RX1: AU_S_GAP = real TWI net of AU_S_BAR (theta %.3f): sd %.3f (whole rate %.3f), launch %+.3f (whole %+.3f)\\n', pprod('theta_rer_com'), ...\n"
  "        std(AU_S_GAP, 'omitnan'), std(rx1_real, 'omitnan'), AU_S_GAP(find(isfinite(AU_S_GAP), 1, 'last')), rx1_real(find(isfinite(rx1_real), 1, 'last')));\n"),
 ("                 AU_X_RES AU_X_NR AU_MN_DOM AU_XR_M AU_BUF_M AU_X_RES_O AU_X_RES_O_EST], q1, names);   % ROW IG3 (register 1.-545)\n",
  "                 AU_X_RES AU_X_NR AU_MN_DOM AU_XR_M AU_BUF_M AU_X_RES_O AU_X_RES_O_EST], q1, names);   % ROW IG3 (register 1.-545)\n"
  "dbase.AU_S_REAL_HIST = dseries(rx1_real, dbase.dates(1), 'AU_S_REAL_HIST');   % ROW RX1: the whole real TWI (PERCENT, + = depreciation), for control RX-C1 only\n"),
])
edit('auspac/blocks/financial_anchors.m', [
 ("h24b_db.AU_S_BAR = dseries(h24b_sbar, h24b_db.dates(1), 'AU_S_BAR');\n",
  "h24b_db.AU_S_BAR = dseries(h24b_sbar, h24b_db.dates(1), 'AU_S_BAR');\n"
  "% ⭐ ROW RX1 CONTROL RX-C1 (R409, §1.-1131): the gap's history is the real TWI net of THIS equilibrium, to machine precision (build_dbase.m built it\n"
  "% from the same formula and the same norm rule), so the total AU_S_GAP + AU_S_BAR the nominal law and R368 read IS the data.\n"
  "h24b_rx1c1 = h24b_db.AU_S_GAP.data + h24b_sbar - h24b_db.AU_S_REAL_HIST.data; h24b_rx1k = isfinite(h24b_rx1c1);\n"
  "assert(sum(h24b_rx1k) > 100 && max(abs(h24b_rx1c1(h24b_rx1k))) < 1e-10, 'financial_anchors ROW RX1 (RX-C1): AU_S_GAP + AU_S_BAR is not the real TWI (max %.3e over %d q)', ...\n"
  "       max(abs(h24b_rx1c1(h24b_rx1k))), sum(h24b_rx1k));\n"
  "fprintf('financial_anchors ROW RX1 (RX-C1): AU_S_GAP + AU_S_BAR = the real TWI on %d quarters (max %.1e): PASS\\n', sum(h24b_rx1k), max(abs(h24b_rx1c1(h24b_rx1k))));\n"
  "clear h24b_rx1c1 h24b_rx1k\n"),
])
# ---- E2: the gap law (financial.mod, financial.m) ----
edit('auspac/blocks/financial.mod', [
 ("\nau_s_uip\n", "\nau_s_uip\nau_s_mom      // ROW RX1 (R409): the RBA momentum coefficient on d(AU_S_GAP + AU_S_BAR)(-1)\n"),
 ("au_s_rho     = 0.775;  // PORTED from rho_s\n",
  "au_s_rho     = 0.775;  // PORTED from rho_s\n"
  "au_s_mom     = 0;      // ROW RX1: placeholder; ESTIMATED in financial.m with au_s_rho at the ruled 0.775 (R273)\n"),
 ("  AU_S_GAP = au_s_rho*AU_S_GAP(-1)\n  - au_s_uip*(100*AU_PV_I_UIP)\n",
  "  AU_S_GAP = au_s_rho*AU_S_GAP(-1)\n"
  "  // ⭐⭐ ROW RX1 (R409, register §1.-1131; PREREG_RX1.md): THE RBA ERROR-CORRECTION FORM. With the gap's history the real TWI net of AU_S_BAR, this law is\n"
  "  // the RBA ECM (Hambur et al. RDP 2015-12; Chapman et al. Bulletin 2018) term for term on the TOTAL real rate q = AU_S_GAP + AU_S_BAR:\n"
  "  //     dq = -(1 - au_s_rho)*(q - AU_S_BAR)(-1) + d(AU_S_BAR) + au_s_mom*dq(-1) + short-run legs,\n"
  "  // speed 1 - 0.775 = 0.225/q (the RBA's gamma -0.22; ruled R273), long run AU_S_BAR (theta 0.214, ruled), momentum = the RBA's alpha1*dRTWI(t-1), ESTIMATED.\n"
  "  // Four additive regressors sharing one parameter, the au_s_pi idiom below (one bracketed difference is the shape dyn_ols's parser refuses).\n"
  "  + au_s_mom*AU_S_GAP(-1)\n"
  "  - au_s_mom*AU_S_GAP_LAG(-1)\n"
  "  + au_s_mom*AU_S_BAR(-1)\n"
  "  - au_s_mom*AU_S_BAR(-2)\n"
  "  - au_s_uip*(100*AU_PV_I_UIP)\n"),
])
edit('auspac/blocks/financial.m', [
 ("assert(pval('au_s_uip') == pprod('alpha_s_uip'), ...\n    'financial ROW 3.2 (C13b): au_s_uip did not land on production''s alpha_s_uip');\n",
  "assert(pval('au_s_uip') == pprod('alpha_s_uip'), ...\n    'financial ROW 3.2 (C13b): au_s_uip did not land on production''s alpha_s_uip');\n"
  "% ⭐⭐ ROW RX1 (R409, register §1.-1131; PREREG_RX1.md): THE RBA MOMENTUM COEFFICIENT, ESTIMATED with au_s_rho AT THE RULED 0.775 (R273) -- the coefficient\n"
  "% policy: the target (theta 0.214) and the speed are ruled, the short-run dynamics are estimated. OLS without a constant (the law has none), every other leg\n"
  "% of the law at its compiled value moved to the left:\n"
  "%   y = AU_S_GAP - rho*AU_S_GAP(-1) + uip*100*AU_PV_I_UIP + tot*(AU_PCOM_L - AU_PCOM_BAR) - pi*(AU_PI_GAP - AU_PI_US_GAP) + nfa*100*(AU_NFA_GDP - AU_NFA_BAR)(-1)\n"
  "%   x = d(AU_S_GAP + AU_S_BAR)(-1).  BAR (fixed before the run): Newey-West(4) |t| >= 1.96, else au_s_mom = 0 and the row says so.\n"
  "% Runs AFTER the native au_s_rho comparator (dyn_ols above, au_s_mom = 0 there, the record's object) and after the port, so rho here IS the shipped 0.775.\n"
  "rx_L = @(x) [NaN; x(1:end-1)];\n"
  "rx_g = dbase.AU_S_GAP.data; rx_q = rx_g + dbase.AU_S_BAR.data;\n"
  "rx_y = rx_g - pval('au_s_rho')*rx_L(rx_g) + pval('au_s_uip')*100*dbase.AU_PV_I_UIP.data + pval('au_s_tot')*(dbase.AU_PCOM_L.data - dbase.AU_PCOM_BAR.data) ...\n"
  "     - pval('au_s_pi')*(dbase.AU_PI_GAP.data - dbase.AU_PI_US_GAP.data) + pval('au_s_nfa')*100*(rx_L(dbase.AU_NFA_GDP.data) - rx_L(dbase.AU_NFA_BAR.data));\n"
  "rx_x = rx_L(rx_q - rx_L(rx_q));\n"
  "rx_k = isfinite(rx_y) & isfinite(rx_x); rx_X = rx_x(rx_k); rx_Y = rx_y(rx_k);\n"
  "rx_b = (rx_X'*rx_Y)/(rx_X'*rx_X); rx_e = rx_Y - rx_X*rx_b; rx_u = rx_X.*rx_e; rx_S = rx_u'*rx_u;\n"
  "for rx_l = 1:4, rx_S = rx_S + 2*(1 - rx_l/5)*(rx_u(rx_l+1:end)'*rx_u(1:end-rx_l)); end\n"
  "rx_t = rx_b/sqrt(rx_S/(rx_X'*rx_X)^2); rx_ok = abs(rx_t) >= 1.96;\n"
  "set_param_value('au_s_mom', rx_b*rx_ok);\n"
  "fprintf('financial ROW RX1: au_s_mom OLS %+.6f (rho at the ruled %.3f, N %d, Newey-West(4) t %+.2f; bar |t| >= 1.96: %s) -> shipped %+.6f\\n', ...\n"
  "        rx_b, pval('au_s_rho'), sum(rx_k), rx_t, char(string(rx_ok)), pval('au_s_mom'));\n"
  "assert(abs(pval('au_s_rho') - 0.775) < 1e-12, 'financial ROW RX1: au_s_mom was estimated at rho %.6f, not the ruled 0.775', pval('au_s_rho'));\n"),
])
# ---- E3: one real exchange rate (prices.mod, prices.m, auspac_baseline.m) ----
edit('auspac/blocks/prices.mod', [
 ("// ⭑⭑ PHASE B: the PPP-anchor speed. Placeholder only — prices.m overwrites it from\n// model_object.json via pprod and asserts to 1e-12.\nau_lambda_ppp\n",
  "// SUPERSEDED 2026-11-05, ROW RX1 (R409, §1.-1131): au_lambda_ppp, the PPP-anchor speed, RETIRED -- the nominal law is the real-rate identity in differences.\n"),
 ("au_lambda_ppp = 0.0937;   // = lambda_ppp  (compiled, exact). NOT zero: PPPANCHOR = 1 at\n                          // au_pac.mod:39, so :2624-2626 is COMPILED, not dead code.\n",
  "// SUPERSEDED 2026-11-05, ROW RX1: au_lambda_ppp = 0.0937 (= the reference's BIS lambda_ppp): retired with the PPP leg.\n"),
 ("         - au_lambda_ppp*(AU_PCM_AUD_L(-1) - AU_PQ_NM_CYC(-1) - AU_S_BAR(-1));\n",
  "  // ⭐⭐ ROW RX1 (R409, register §1.-1131; PREREG_RX1.md): ONE REAL EXCHANGE RATE. The nominal rate moves with the total real rate AU_S_GAP + AU_S_BAR\n"
  "  // PLUS the inflation differential, so in deviations the PPP real rate 100*AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC) IS AU_S_GAP + AU_S_BAR (ECB-BASE\n"
  "  // eq. 38's prices at 1/-1; FR-BDF's q = xi + p - p*). SUPERSEDED: - au_lambda_ppp*(AU_PCM_AUD_L(-1) - AU_PQ_NM_CYC(-1) - AU_S_BAR(-1)): a PPP\n"
  "  // correction that let the latent gap and the PPP real rate part (IRD, §1.-1130: +12.5 % against -0.2 % at Q40 under a nominal pin). All PERCENT.\n"
  "         + (AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1)) - (AU_PCM_F_L - AU_PCM_F_L(-1));\n"),
])
edit('auspac/blocks/prices.m', [
 ("                  'au_lambda_ppp', pprod('lambda_ppp'), ...\n", ""),
 ("nppp = 0;\n",
  "nppp = 0;\n"
  "% ROW RX1 (R409, §1.-1131): the nominal law is the real-rate identity in differences -- the relative-price change d(pqcyc) - d(pcmf), 0 where undefined.\n"
  "rx1_dp = [0; diff(pqcyc(:))] - [0; diff(pcmf(:))]; rx1_dp(~isfinite(rx1_dp)) = 0;\n"),
 ("    eL(t)   = eL(t-1) + d_sg + d_sb - port_pib.au_lambda_ppp*ppp;\n",
  "    eL(t)   = eL(t-1) + d_sg + d_sb + rx1_dp(t);   % ROW RX1 [superseded] - port_pib.au_lambda_ppp*ppp\n"),
 ("        h5f_res_e(t) = eL(t) - (eL(t-1) + d_sg + d_sb - port_pib.au_lambda_ppp*ppp);\n",
  "        h5f_res_e(t) = eL(t) - (eL(t-1) + d_sg + d_sb + rx1_dp(t));   % ROW RX1 [superseded] - port_pib.au_lambda_ppp*ppp\n"),
 ("% ⭐ CONTROL B-C4 — lambda_ppp is LIVE. At zero this is branch (i), the PARTIAL T18 REFUSED,\n% wearing the full port's name.\n"
  "assert(pprod('lambda_ppp') ~= 0, ...\n"
  "    ['prices PHASE B (B-C4): lambda_ppp is ZERO in production. The PPP anchor is then a ' ...\n"
  "     'structural zero and this port should be re-adjudicated, not shipped as a full port.']);\n",
  "% [superseded 2026-11-05, ROW RX1 (R409, §1.-1131)] CONTROL B-C4 (lambda_ppp is LIVE): RETIRED with the PPP leg -- the nominal law is the real-rate identity.\n"),
 ("fprintf(fid, '  %-20s = %+.16g   <- production lambda_ppp\\n', 'au_lambda_ppp', pval('au_lambda_ppp'));\n",
  "fprintf(fid, '  ROW RX1 (R409): au_lambda_ppp RETIRED -- AU_E_L moves with d(AU_S_GAP + AU_S_BAR) + d(AU_PQ_NM_CYC) - d(AU_PCM_F_L)\\n');\n"),
 ("fprintf(fid, '  CONTROL B-C4 (lambda_ppp is LIVE in production): PASS\\n');\n",
  "fprintf(fid, '  CONTROL B-C4: RETIRED (ROW RX1)\\n');\n"),
])
edit('auspac/parity/auspac_baseline.m', [
 ("afel = M_.params(strcmp(M_.param_names, 'au_lambda_ppp'))*Gpp;",
  "afel = 0; jlp = strcmp(M_.param_names, 'au_lambda_ppp'); if any(jlp), afel = M_.params(jlp)*Gpp; end   % ROW RX1 (R409): no PPP leg in the nominal law -> no PPP add-factor"),
])
print('apply_RX1: DONE')
