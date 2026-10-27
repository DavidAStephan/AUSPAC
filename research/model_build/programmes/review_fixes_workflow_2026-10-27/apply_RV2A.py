#!/usr/bin/env python3
"""apply_RV2A.py -- PROGRAMME RV, batch A (PREREG_RV2A.md; register §1.-1049+): two port defects found by the 2026-10-27 review.
  RV2.2 (E2/E3, RVQ2 provisional): the US-block couplings are PERCENT -> PERCENT, so the reference's /100 bridges are unit errors:
        AU_PI_US_GAP = ... + au_kappa_pi_us*AU_YHAT_US(-1)      (was *(AU_YHAT_US(-1)/100))
        AU_I_US      = ... + au_beta_i_us*AU_YHAT_US(-1)        (was *(AU_YHAT_US(-1)/100))
        AU_PCM_F_L   = ... + au_beta_pcmf_us*(AU_PIBAR_US(-1) - au_piss_us)   (was .../100)
      with the history builders in financial.m / mining.m changed identically (the laws and their histories must agree).
  RV2.3 (E8): the business capital stock is the SUM of the two stocks the model already carries, so mining investment depreciates at its
        own rate:  AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB   (was (1 - au_delta_k)*AU_KB(-1) + AU_IB_M + AU_IB_NM + res_AU_KB).
        On history this is the SP.KS identity (AU_KB = AU_KB_NM + the ABS mining stock = exp(AU_KM_L), build_dbase.m:689 and mining.m SP.DN3).
Usage: apply_RV2A.py --root <clone>/auspac [--dry]. Every anchor asserted exactly once; a sentinel refuses a second application."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RV2A: --root <...>/auspac is required (never the live tree by default)'
DRY = '--dry' in sys.argv; NO13 = '--no-rv13' in sys.argv; E = {}   # --no-rv13: the batch without RV1.3 (its screen voided W3E-R's control)
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old)
    assert n == 1, 'apply_RV2A: %s anchor found %dx: %r' % (rel, n, old[:90]); E[rel] = s.replace(old, new)
assert 'ROW RV2.2' not in (root / 'blocks/financial.mod').read_text(encoding='utf-8'), 'apply_RV2A: already applied'
# ---- RV2.2: financial.mod laws
rep('blocks/financial.mod', "               + au_kappa_pi_us*(AU_YHAT_US(-1)/100) + res_AU_PI_US_GAP;",
    "               + au_kappa_pi_us*AU_YHAT_US(-1) + res_AU_PI_US_GAP;   // ROW RV2.2 (RVQ2, §1.-1049+): percent gap -> %/q rate, NO bridge (the reference's /100 was a unit error)")
rep('blocks/financial.mod', "          + au_beta_i_us*(AU_YHAT_US(-1)/100) + res_AU_I_US;",
    "          + au_beta_i_us*AU_YHAT_US(-1) + res_AU_I_US;   // ROW RV2.2: percent gap -> %/q rate, NO bridge")
# ---- RV2.2: financial.m histories (law-built, then the SP.M7 data residuals) -- the same algebra
for old, new in [
    ("pg(t) = port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*(yv(t-1)/100);", "pg(t) = port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*yv(t-1);   % ROW RV2.2: no bridge"),
    ("iu(t) = port_f.au_iss_us + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*(yv(t-1)/100);", "iu(t) = port_f.au_iss_us + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*yv(t-1);   % ROW RV2.2"),
    ("m7_rpi(t) = pg(t) - (port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*(yv(t-1)/100));", "m7_rpi(t) = pg(t) - (port_f.au_lambda_pi_us*pg(t-1) + port_f.au_kappa_pi_us*yv(t-1));   % ROW RV2.2"),
    ("m7_riu(t) = iu(t) - (m7_ib(t) + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*(yv(t-1)/100));", "m7_riu(t) = iu(t) - (m7_ib(t) + port_f.au_alpha_i_us*pg(t-1) + port_f.au_beta_i_us*yv(t-1));   % ROW RV2.2"),
    ("fprintf(fid, '  ⛔ THE ONE BRIDGE: au_kappa_pi_us and au_beta_i_us multiply AU_YHAT_US/100.\\n');",
     "fprintf(fid, '  ⭐ ROW RV2.2 (RVQ2): au_kappa_pi_us and au_beta_i_us multiply AU_YHAT_US (percent) with NO bridge -- [superseded] the reference''s /100.\\n');"),
]:
    rep('blocks/financial.m', old, new)
# ---- RV2.2: mining.mod law and mining.m history
rep('blocks/mining.mod', "             + au_beta_pcmf_us*(AU_PIBAR_US(-1) - au_piss_us)/100\n",
    "             + au_beta_pcmf_us*(AU_PIBAR_US(-1) - au_piss_us)   // ROW RV2.2 (RVQ2): %/q into a percent level, NO bridge (the reference's /100 was a unit error)\n")
rep('blocks/mining.m', "b1_pcmf_inc = pval('au_beta_pcmf_us')*([NaN; b1_pius(1:end-1)] - pval('au_piss_us'))/100 ...",
    "b1_pcmf_inc = pval('au_beta_pcmf_us')*([NaN; b1_pius(1:end-1)] - pval('au_piss_us')) ...   % ROW RV2.2: no bridge (identically zero on history, asserted below)")
# ---- RV2.3: the two-stock business capital identity
rep('blocks/supply.mod', "  AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB;",
    "  // ⭐ ROW RV2.3 (E8, §1.-1049+): the SUM of the two stocks the model carries -- mining investment depreciates at au_delta_k_m inside\n"
    "  // AU_KM_L's own PIM (mining.mod), not at au_delta_k. On history it is the SP.KS identity (build_dbase.m:689, AU_KM_L = log of the ABS stock).\n"
    "  // [superseded] AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB;\n"
    "  AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB;")
# ---- RV2.3: WALL 7 restated for the identity (pilot_gate.m). Under SP.KS res_AU_KB was data minus a one-rate PIM: (a) after the last
# benchmark it equalled (delta_k - delta_k_m)*KM(-1), (b) within June years it was a depreciation wedge per KM(-1). With AU_KB the two-stock SUM
# it is an aggregation residual, ~0 on the whole history; (a) and (b) test that instead, at a wall of 1e-6 $bn (1e-10 of the ~8e3 $bn stock).
G = 'gates/pilot_gate.m'
rep(G, "    ks7_a = [max(abs(ks7_rN(ks7_post))), max(abs(ks7_rH(ks7_post))), max(abs(ks7_rB(ks7_post) - (ks7_dk - ks7_dm)*ks7_KM(ks7_ix(ks7_post) - 1)))];\n    ks7_oka = all(ks7_a < 1e-9);",
       "    ks7_a = [max(abs(ks7_rN(ks7_post))), max(abs(ks7_rH(ks7_post))), max(abs(ks7_rB(ks7_post)))];   % ROW RV2.3: res_AU_KB is the two-stock identity's residual\n    ks7_oka = all(ks7_a(1:2) < 1e-9) && ks7_a(3) < 1e-6;")
rep(G, "max|res_AU_KB - (delta_k - delta_k_m)*KM(-1)| %.2e (wall 1e-9) : %s\\n'",
       "max|res_AU_KB| (RV2.3 identity, wall 1e-6) %.2e (walls 1e-9 / 1e-6) : %s\\n'")
rep(G, "ks7_wM = (ks7_rB(ks7_s) - ks7_rN(ks7_s)) ./ ks7_KM(ks7_lg);",
       "ks7_wM = ks7_rB(ks7_s) ./ ks7_KB(ks7_lg);   % ROW RV2.3: the identity residual per KB(-1) -- ~0, so its spread is ~0")
rep(G, "KB-after-removing-KB_NM per KM(-1) %.2e (wall 1e-9) : %s\\n'",
       "res_AU_KB per KB(-1) (RV2.3 identity) %.2e (wall 1e-9) : %s\\n'")
# ---- RV1.3 (E6; PREREG_RV1.md, measured evidence/rv1/rv1_tier0.txt): the forward UIP PV gets its OWN fixed-point terminal, as AU_PV_YH has
# since ROW 10.0b. RI.B removed its anchor, so its law (1-b)*D + b*PV(+1), D = AU_I_GAP - (AU_I_US - AU_IBAR_US), has the fixed point D for a
# settled differential; the 0 pin is a terminal wedge (measured: D(T) = +0.24 %/q on the MCE no-shock path, 0.015 % of FX at Q160; <= 2.2e-5 % in
# the published deviations).
S = 'model/pf_solve_auspac.m'
if not NO13:
  rep(S, "    ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & ~strcmp(M_.endo_names(:), 'AU_PV_U') & M_.lead_lag_incidence(end, :)' > 0);   % last ROW = the lead",
         "    ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & ~strcmp(M_.endo_names(:), 'AU_PV_U') & ~strcmp(M_.endo_names(:), 'AU_PV_I_UIP') & M_.lead_lag_incidence(end, :)' > 0);   % last ROW = the lead; ROW RV1.3: the UIP PV has its own fixed point below")
  rep(S, "ipuT = []; ipuU = []; ipuA = []; ipuX = []; ipuL = 1;\n",
         "ipuT = []; ipuU = []; ipuA = []; ipuX = []; ipuL = 1;\n"
         "% ⭐ ROW RV1.3 (2026-10-27, register §1.-1049+): the UNANCHORED forward UIP PV (RI.B removed its slow anchor) has the fixed point\n"
         "% AU_PV_I_UIP = D for a settled differential D = AU_I_GAP - (AU_I_US - AU_IBAR_US), so AU_PV_I_UIP(T+1) = D(T) of the SOLVED path, iterated with\n"
         "% the other terminals (the 10.0b device). The 0 pin it replaces left +0.24 %/q of differential unpriced at T on the MCE no-shock path.\n"
         "iuT = []; iuD = [];\n"
         "if M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence)\n"
         "    iuT = find(strcmp(M_.endo_names(:), 'AU_PV_I_UIP') & M_.lead_lag_incidence(end, :)' > 0);\n"
         "    if ~isempty(iuT), iuD = [find(strcmp(M_.endo_names, 'AU_I_GAP'), 1), find(strcmp(M_.endo_names, 'AU_I_US'), 1), find(strcmp(M_.endo_names, 'AU_IBAR_US'), 1)];\n"
         "        assert(numel(iuD) == 3, 'pf_solve_auspac ROW RV1.3: AU_I_GAP / AU_I_US / AU_IBAR_US not all endogenous'); end\n"
         "end\n")
  rep(S, "ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux) || ~isempty(ipuT);",
         "ntermfp = 0; hasfp = ~isempty(iyhT) || ~isempty(ilaux) || ~isempty(ipuT) || ~isempty(iuT);   % ROW RV1.3: + the UIP PV")
  rep(S, "if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end\n",
         "if ~isempty(iyhT), oo.endo_simul(iyhT, end) = oo.endo_simul(iyhD, end-1); end\n"
         "if ~isempty(iuT), oo.endo_simul(iuT, end) = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); end   % ROW RV1.3\n")
  rep(S, "if fpmv <= 1e-14, break; end\n",
         "if ~isempty(iuT), pu3 = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); fpmv = max(fpmv, abs(pu3 - oo.endo_simul(iuT, end))/max(1, abs(pu3))); end   % ROW RV1.3\n"
         "if fpmv <= 1e-14, break; end\n")
if DRY:
    for k in E: print('would write', k)
else:
    for k, v in E.items(): (root / k).write_text(v, encoding='utf-8'); print('apply_RV2A: wrote', k)
