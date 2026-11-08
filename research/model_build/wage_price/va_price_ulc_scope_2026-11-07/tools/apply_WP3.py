#!/usr/bin/env python3
"""apply_WP3.py -- WP3 (ruling R423, register §1.-1153; SCOPE.md §3): the market VA price target becomes the markup over TREND unit labour cost
through AUSPAC's own CES (the labour FOC; EMMA eq 6 / FR-BDF eq 38), and the wage-side real-wage correction is dropped -- both IMPOSED against the
WP1 data (prices do not error-correct to ULC there; the wage-level correction is significant) by the principal's ruling, disclosed.
  prices.mod  AU_PRICE_TARGET: AU_PQ_O = au_pq_c0 + log AU_W(-1) - AU_PROD_LAB(-1) - 1/(s-1)*log[(1-a) + a*exp(r*(log AU_KB_NM(-1) - AU_ELS_L(-1) - kl0))]
              + res; AU_KB_NM / AU_ELS_L declared foreign reads; au_pq_c0 / au_pq_sigma / au_pq_alpha / au_pq_kl0 declared (OWN names: the supply
              block owns au_ces_*, and prices.m asserts the values equal supply_calib.mat's, the source supply.m reads).
  prices.m    the target history by the same law (c0 = the mean markup over the OLS range, estimated); the perceived law of its growth ESTIMATED
              again (AR(1), the pre-11.14 dyn_ols); the host: EC speed CALIBRATED 0.06 (FR-BDF wp736 Table 4.4.3 beta0; unidentified on AUSPAC
              data, WP1 t 1.0), short-run ULC leg 0 (FR-BDF has none; its native is insignificant); the lag keeps the block's own rule (ESTIMATED
              iff its ex-COVID conditional t >= 1.96); the report tags follow.
  wages.m     au_ecm_pac_w and au_w_rw_gap IMPOSED 0 (the closed lambda_rw_lvl 0.055 cited; register line 3040's rule); AU_RW_L stays (the hours
              target's CES real-wage leg reads it).
Usage: python3 apply_WP3.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new, n=1): E.setdefault(path, []).append((old, new, n))
T = 'ROW WP3 (ruling R423, register §1.-1153)'
CES = '1/(au_pq_sigma-1)*log(1-au_pq_alpha+au_pq_alpha*exp((au_pq_sigma-1)/au_pq_sigma*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_pq_kl0)))'

p = 'auspac/blocks/prices.mod'
ed(p, "  AU_PQ_tmp = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O;\n",
      "  // ⭐ " + T + ": the desired price is a MARKUP OVER TREND UNIT LABOUR COST through the market CES (the labour FOC with Q/E substituted\n"
      "  // from the technology; EMMA eq 6, FR-BDF wp736 eq 38): unit elasticity on the trend ULC imposed, the K/E term from the supply block's\n"
      "  // technology, c0 the mean markup. IMPOSED against WP1's data (not cointegrated there; the price EC insignificant), R423, disclosed.\n"
      "  // [superseded 2026-11-07, ROW WP3] AU_PQ_tmp = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O (the price's own trend path, row 11.14).\n"
      "  AU_PQ_tmp = au_pq_c0 + log(AU_W(-1)) - AU_PROD_LAB(-1) - " + CES + " + res_AU_PQ_O;\n")
ed(p, "AU_PROD_LAB   // ROW 11.26 (R63): [superseded] AU_PROD_TR\n",
      "AU_PROD_LAB   // ROW 11.26 (R63): [superseded] AU_PROD_TR\nAU_KB_NM AU_ELS_L   // " + T + ": the price target's capital per effective worker, foreign reads (supply)\n")
ed(p, "\nau_pq_o_ar_L1\n", "\nau_pq_o_ar_L1\nau_pq_c0 au_pq_sigma au_pq_alpha au_pq_kl0   // " + T + "\n")
ed(p, "au_pq_o_drift      = 0.00625;   // ROW 11.14: IMPOSED = au_piss_au/100 in prices.m (the CYC identity)\n"
      "au_pq_o_ar_L1      = 0.0;       // ROW 11.14: IMPOSED = 0, same identity\n",
      "au_pq_o_drift      = 0.00625;   // " + T + ": ESTIMATED again in prices.m (the target is no longer the CYC identity) [superseded: IMPOSED = au_piss_au/100]\n"
      "au_pq_o_ar_L1      = 0.0;       // " + T + ": ESTIMATED again in prices.m [superseded: IMPOSED = 0]\n"
      "au_pq_c0           = 0;         // " + T + ": SET by prices.m, the mean markup over the OLS range\n"
      "au_pq_sigma        = 0.5366;    // " + T + ": SET by prices.m = supply_calib.mat sigma_nm (asserted)\n"
      "au_pq_alpha        = 0.35;      // " + T + ": SET by prices.m = supply_calib.mat alpha_nm (asserted)\n"
      "au_pq_kl0          = -0.85;     // " + T + ": SET by prices.m = supply_calib.mat au_ces_kl0_nm (asserted)\n")
ed(p, "  // ⭐ ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is\n",
      "  // ⭐ " + T + ": AU_PQ_O is the markup over trend ULC again, so this AR(1) is ESTIMATED (prices.m). [superseded, row 11.14:]\n"
      "  // ⭐ ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is\n")

p = 'auspac/blocks/prices.m'
ed(p, "r1114_lp  = log(dbase.AU_PQ_NM.data);\nr1114_cyc = dbase.AU_PQ_NM_CYC.data;\nr1114_o   = r1114_lp - r1114_cyc/100;\n",
      "% ⭐ " + T + ": the target is the MARKUP OVER TREND ULC through the market CES (prices.mod AU_PRICE_TARGET), built by the same law; c0 =\n"
      "% the mean of log P - (log W(-1) - prod(-1) + K/E term(-1)) over rangeOLS. [superseded 2026-11-07, ROW WP3] r1114_o = log(AU_PQ_NM) - AU_PQ_NM_CYC/100.\n"
      "wp3C = load(fullfile('..', 'data', 'supply_calib.mat')); wp3_s = wp3C.sigma_nm; wp3_a = wp3C.alpha_nm; wp3_k0 = wp3C.au_ces_kl0_nm; wp3_r = (wp3_s - 1)/wp3_s;\n"
      "if any(strcmp(dbase.name, 'AU_PROD_LAB')), wp3_pl = dbase.AU_PROD_LAB.data; else, wp3_pl = dbase.AU_EFF_L.data + dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data; end\n"
      "wp3_z  = log(dbase.AU_W.data) - wp3_pl - 1/(wp3_s - 1)*log(1 - wp3_a + wp3_a*exp(wp3_r*(log(dbase.AU_KB_NM.data) - dbase.AU_ELS_L.data - wp3_k0)));\n"
      "wp3_zl = [NaN; wp3_z(1:end-1)];\n"
      "r1114_lp  = log(dbase.AU_PQ_NM.data);\n"
      "wp3_mk = dseries(r1114_lp - wp3_zl, dbase.dates(1), 'WP3_MK'); wp3_mkr = wp3_mk(rangeOLS).data; wp3_c0 = mean(wp3_mkr, 'omitnan');\n"
      "assert(all(isfinite(wp3_mkr)), 'prices ROW WP3: the markup is not finite over rangeOLS (%d NaN)', sum(~isfinite(wp3_mkr)));\n"
      "set_param_value('au_pq_c0', wp3_c0); set_param_value('au_pq_sigma', wp3_s); set_param_value('au_pq_alpha', wp3_a); set_param_value('au_pq_kl0', wp3_k0);\n"
      "r1114_o   = wp3_c0 + wp3_zl;\n"
      "fprintf('prices ROW WP3: AU_PQ_O = the markup over trend ULC (CES FOC): c0 %+.6f, the markup gap sd %.4f over rangeOLS; sigma %.4f alpha %.3f kl0 %+.4f (supply_calib.mat)\\n', wp3_c0, std(wp3_mkr - wp3_c0), wp3_s, wp3_a, wp3_k0);\n")
ed(p, "r1114_d = diff(r1114_o); r1114_d = r1114_d(isfinite(r1114_d));\n"
      "r1114_dev = max(abs(r1114_d - pval('au_piss_au')/100));\n"
      "assert(r1114_dev < 1e-10, 'prices ROW 11.14 (C-1114b): diff(AU_PQ_O) deviates from au_piss_au/100 by %.3e -- the identity does not hold on history', r1114_dev);\n"
      "fprintf('prices ROW 11.14: AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 built residual-free; C-1114a finite over rangeOLS; C-1114b max|diff - au_piss_au/100| = %.3e\\n', r1114_dev);\n",
      "% " + T + ": C-1114b retired with the identity it asserted (the target's growth is no longer au_piss_au/100). The law's own control: the history\n"
      "% equals c0 + the lagged ULC/CES expression to rounding wherever finite.\n"
      "wp3_chk = r1114_o - (wp3_c0 + wp3_zl); assert(max(abs(wp3_chk(isfinite(wp3_chk)))) < 1e-12, 'prices ROW WP3: AU_PQ_O history breaks its own law');\n")
ed(p, "set_param_value('au_pq_o_drift', pval('au_piss_au')/100);\nset_param_value('au_pq_o_ar_L1', 0);\n"
      "assert(abs(pval('au_pq_o_drift') - pval('au_piss_au')/100) < 1e-15 && pval('au_pq_o_ar_L1') == 0, ...\n"
      "    'prices ROW 11.14: the imposed perceived law did not land on M_');\n",
      "% " + T + ": the perceived law ESTIMATED again (the pre-11.14 call); the target's own residual history (zero, residual-free) is restored after it,\n"
      "% because dyn_ols writes the perceived law's residual under the same name. [superseded] drift = au_piss_au/100, AR = 0, IMPOSED.\n"
      "wp3_res0 = dbase.res_AU_PQ_O;\n"
      "dbase = dyn_ols(dbase, {}, {'AU_PQ_O'}, {}, {{'au_pq_o_drift', 'au_pq_o_ar_L1'}}, rangeOLS);\n"
      "dbase.res_AU_PQ_O = wp3_res0;\n"
      "fprintf('prices ROW WP3: the target-growth perceived law ESTIMATED: drift %+.6f, AR %+.4f\\n', pval('au_pq_o_drift'), pval('au_pq_o_ar_L1'));\n")
ed(p, "    'au_ecm_pac_pq', pprod('b0_pQ'), ...                              % 1:1, both EC gaps own-unit\n",
      "    'au_ecm_pac_pq', 0.06, ...                                        % " + T + ": CALIBRATED at FR-BDF wp736 Table 4.4.3 beta0 (unidentified here, WP1 t 1.0) [superseded: pprod('b0_pQ') 0.2577]\n")
ed(p, "    'au_pq_ulc_sr',  pprod('gamma_ulc_nm'));                          % 1:1, on the DEMEANED ULC leg\n",
      "    'au_pq_ulc_sr',  0);                                              % " + T + ": 0, FR-BDF has no short-run ULC leg (native insignificant) [superseded: pprod('gamma_ulc_nm')]\n")
ed(p, "port_ok = abs(pval('au_ecm_pac_pq') - pprod('b0_pQ'))        < 1e-12 ...\n",
      "port_ok = abs(pval('au_ecm_pac_pq') - port_host.au_ecm_pac_pq) < 1e-12 ...   % " + T + "\n")
ed(p, "       && abs(pval('au_pq_ulc_sr')  - pprod('gamma_ulc_nm')) < 1e-12 ...\n",
      "       && abs(pval('au_pq_ulc_sr')  - port_host.au_pq_ulc_sr) < 1e-12 ...\n")
ed(p, "fprintf(fid, '  %-24s = %+.10f   <- b0_pQ        (1:1, both EC gaps own-unit)\\n', ...\n",
      "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED (R423: CALIBRATED at FR-BDF beta0 0.06; unidentified on AUSPAC data; the ported b0_pQ 0.2577 superseded)\\n', ...\n")
ed(p, "fprintf(fid, '  %-24s = %+.10f   <- gamma_ulc_nm (1:1, ON THE DEMEANED ULC LEG)\\n', ...\n",
      "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (R423: FR-BDF has no short-run ULC leg; the native is insignificant; gamma_ulc_nm superseded)\\n', ...\n")

p = 'auspac/blocks/wages.m'
ed(p, "    'au_w_rw_gap',  lambda_rw, ...                     % 1:1 — on diff(AU_RW_L(-1)) = rw_gap(-1)\n"
      "    'au_ecm_pac_w', lambda_rw_lvl, ...                 % 1:1 — on AU_RW_L(-1) = ln_rw_level(-1)\n",
      "    'au_w_rw_gap',  0, ...                             % " + T + ": IMPOSED 0 with the level leg [superseded: lambda_rw 0.03]\n"
      "    'au_ecm_pac_w', 0, ...                             % " + T + ": IMPOSED 0 -- the real wage is pinned by the price markup now; the closed lambda_rw_lvl\n"
      "    ...                                                %   0.055 is cited, not re-litigated (register line 3040's rule); WP1's free estimate 0.125 (t -3.4) is overruled by R423\n")
ed(p, "fprintf(fid, '  %-24s = %+.10f   <- lambda_rw      on diff(AU_RW_L(-1)) = rw_gap(-1)\\n', 'au_w_rw_gap', pval('au_w_rw_gap'));\n"
      "fprintf(fid, '  %-24s = %+.10f   <- lambda_rw_lvl  on AU_RW_L(-1) = ln_rw_level(-1)\\n', 'au_ecm_pac_w', pval('au_ecm_pac_w'));\n",
      "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (R423; lambda_rw 0.03 superseded)\\n', 'au_w_rw_gap', pval('au_w_rw_gap'));\n"
      "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (R423: the price markup pins the real wage; the closed lambda_rw_lvl 0.055 cited; WP1 free estimate 0.125, t -3.4, overruled)\\n', 'au_ecm_pac_w', pval('au_ecm_pac_w'));\n")
ed(p, "fprintf(fid, 'OLS (ROW E1-w) -- under homogeneity, EC lambda_rw_lvl %.4f held (closed): lag %+.6f (t %.2f), T %d\\n',",
      "fprintf(fid, 'OLS (ROW E1-w) -- under homogeneity, the level EC %.4f held (R423: 0): lag %+.6f (t %.2f), T %d\\n',")

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw, n in edits:
        c = t.count(old); assert c == n, '%s: anchor found %d times (want %d): %r' % (path, c, n, old[:100]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_WP3: %-28s %2d edits' % (path, len(E[path])))
print('apply_WP3: DONE')
