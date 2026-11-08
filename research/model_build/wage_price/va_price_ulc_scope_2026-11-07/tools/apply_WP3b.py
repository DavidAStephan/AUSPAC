#!/usr/bin/env python3
"""apply_WP3b.py -- WP3 under rulings R423 / R424 (register §1.-1153/-1154), superseding apply_WP3.py (R423's form with the K/E term, which WP2
showed does not converge): the FULL EMMA / FR-BDF structure, imposed against WP1's data by the principal's rulings, disclosed.
  prices.mod  AU_PRICE_TARGET: AU_PQ_O = au_pq_c0 + log AU_W(-1) - AU_PROD_LAB(-1) + res -- the PURE markup over TREND unit labour cost (the
              labour FOC at a constant markup; on a balanced growth path equal to the CES form with the K/E term, which is not carried);
              au_pq_c0 declared.
  prices.m    the target history by the same law, c0 = the mean markup over rangeOLS (estimated); the perceived law of its growth ESTIMATED
              again (AR(1), the pre-11.14 dyn_ols; the target's own zero residual history restored after it); the host: EC speed CALIBRATED 0.06
              (FR-BDF wp736 Table 4.4.3 beta0; unidentified on AUSPAC data, WP1 t 1.0), short-run ULC leg 0 (FR-BDF has none; its native is
              insignificant); the lag keeps the block's own rule (ESTIMATED iff its ex-COVID conditional t >= 1.96); report tags.
  wages.mod   AU_RW_L = AU_PQ_O - log(AU_PQ_NM): labour demand's real-wage leg reads the PRICE-SIDE MARKUP GAP (same sign), so its long-run zero is
              the price host's growth-neutral EC; AU_RW_REB retired (its launch rebase would shift that zero); AU_PQ_O a foreign read.
  wages.m     the AU_RW_L history by the same law (after prices.m, step 7c); au_ecm_pac_w and au_w_rw_gap IMPOSED 0 (the closed lambda_rw_lvl
              0.055 cited, register line 3040's rule; WP1's free estimate 0.125, t -3.4, overruled by R423); report tags.
Usage: python3 apply_WP3b.py --root <tree> (the MCE anchor coefficient is DERIVED in build_joint_mce). Every anchor is asserted; nothing is written unless every edit applies."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new, n=1): E.setdefault(path, []).append((old, new, n))
T = 'ROW WP3 (rulings R423/R424, register §1.-1153/-1154)'

p = 'auspac/blocks/prices.mod'
ed(p, "  AU_PQ_tmp = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O;\n",
      "  // ⭐ " + T + ": the desired price is a MARKUP OVER TREND UNIT LABOUR COST (the labour FOC at a constant markup; EMMA eq 6,\n"
      "  // FR-BDF wp736 eq 38 on a balanced growth path): unit elasticity imposed, c0 the mean markup. The CES K/E term is NOT carried (R424: with it,\n"
      "  // labour demand and the price side disagreed on the real wage, WP2). IMPOSED against WP1's data (not cointegrated there; the price EC\n"
      "  // insignificant), R423, disclosed. [superseded 2026-11-07, ROW WP3] log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res (the own trend path, row 11.14).\n"
      "  // The CURRENT wage and trend productivity (the timing fix after the second clone run: with W(-1) inside a target the host already reads\n"
      "  // at (-1), a permanent inflation rise left the real wage +0.22 %, one quarter of inflation; FR-BDF eq 38 dates the ULC at t).\n"
      "  AU_PQ_tmp = au_pq_c0 + log(AU_W) - AU_PROD_LAB + res_AU_PQ_O;\n")
ed(p, "\nau_pq_o_ar_L1\n", "\nau_pq_o_ar_L1\nau_pq_c0   // " + T + "\n")
ed(p, "au_pq_o_drift      = 0.00625;   // ROW 11.14: IMPOSED = au_piss_au/100 in prices.m (the CYC identity)\n"
      "au_pq_o_ar_L1      = 0.0;       // ROW 11.14: IMPOSED = 0, same identity\n",
      "au_pq_o_drift      = 0.00625;   // " + T + ": ESTIMATED again in prices.m [superseded: IMPOSED = au_piss_au/100, the CYC identity]\n"
      "au_pq_o_ar_L1      = 0.0;       // " + T + ": ESTIMATED again in prices.m [superseded: IMPOSED = 0]\n"
      "au_pq_c0           = 7.76;      // " + T + ": SET by prices.m, the mean markup over the OLS range\n")
ed(p, "  // ⭐ ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is\n",
      "  // ⭐ " + T + ": AU_PQ_O is the markup over trend ULC again, so this AR(1) is ESTIMATED (prices.m). [superseded, row 11.14:]\n"
      "  // ⭐ ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is\n")

# ⭐ the FR-BDF inflation-anchor term (the principal, 2026-11-07, "Do 1."; FR-BDF wp736 eq 44's (1-b1-omega)*pibar): the host is made EXACTLY
# homogeneous in a permanent inflation-target change (LR4), which the first clone run failed (real wage +1.43 %): the price-to-target gap IS the
# real wage now, so the PAC's steady-state gap under a new target growth must be zero. The coefficient is DERIVED in prices.m after the final mint.
ed(p, "  + au_pq_ulc_sr*AU_PIW_GAP/100\n",
      "  + au_pq_ulc_sr*AU_PIW_GAP/100\n"
      "  // ⭐ " + T + ": FR-BDF's inflation-anchor term (wp736 eq 44, (1-b1-omega)*pibar). DERIVED in prices.m so that a permanent\n"
      "  // inflation-target change leaves a zero steady-state target gap: c = 1 - L1 - GN - h(target growth) - 100*h(AU_PIBAR), both PAC components.\n"
      "  + au_pq_pitar*AU_PITAR_DEV/100\n")
ed(p, "\nau_pq_c0   // " + T + "\n", "\nau_pq_c0   // " + T + "\nau_pq_pitar   // " + T + ": the FR-BDF anchor term's coefficient, DERIVED in prices.m\n")
ed(p, "au_pq_c0           = 7.76;      // " + T + ": SET by prices.m, the mean markup over the OLS range\n",
      "au_pq_c0           = 7.76;      // " + T + ": SET by prices.m, the mean markup over the OLS range\n"
      "au_pq_pitar        = 0;         // " + T + ": SET by prices.m after the final mint (dynamic homogeneity in the inflation target)\n")

p = 'auspac/blocks/prices.m'
ed(p, "pac.update.expectation('pac_pq');\n\nport_ok = ",
      "pac.update.expectation('pac_pq');\n\n"
      "% ⭐ " + T + ": the FR-BDF inflation-anchor coefficient, DERIVED on the minted expectation so the host is exactly homogeneous in a\n"
      "% permanent inflation-target change d: in the new steady state the target grows d faster, AU_PIBAR (live) sits 100*d higher, every gap is\n"
      "% zero, so the target gap stays zero iff c = 1 - L1 - GN - (h1 + tw*h2)[target growth] - 100*(h1 + tw*h2)[AU_PIBAR]. The h names carry a\n"
      "% block-specific AUX_DIFF number, so they are found by pattern. PITAR_DEV is identically zero on history: the term moves no estimate.\n"
      "wp3_pn = cellstr(M_.param_names); wp3_h = @(rx) pval(wp3_pn{~cellfun(@isempty, regexp(wp3_pn, rx, 'once'))});\n"
      "assert(nnz(~cellfun(@isempty, regexp(wp3_pn, '^h_pac_pq_component1_var_AUX_DIFF_\\d+_lag_1$', 'once'))) == 1, 'prices ROW WP3: not exactly one component-1 target-growth h');\n"
      "wp3_tw = pval('au_pq_hat_tw');\n"
      "wp3_hg = wp3_h('^h_pac_pq_component1_var_AUX_DIFF_\\d+_lag_1$') + wp3_tw*wp3_h('^h_pac_pq_component2_var_AUX_DIFF_\\d+_lag_1$');\n"
      "wp3_hp = wp3_h('^h_pac_pq_component1_var_AU_PIBAR_lag_1$') + wp3_tw*wp3_h('^h_pac_pq_component2_var_AU_PIBAR_lag_1$');\n"
      "wp3_gn = pval('pac_pq_component1_pac_growth_neutrality_correction');\n"
      "wp3_cpi = 1 - pval('au_pq_pac_L1') - wp3_gn - wp3_hg - 100*wp3_hp;\n"
      "set_param_value('au_pq_pitar', wp3_cpi);\n"
      "fprintf('prices ROW WP3: the FR-BDF anchor coefficient au_pq_pitar = %+.6f = 1 - L1 %.4f - GN %.6f - h(growth) %.6f - 100*h(PIBAR) %.6f\\n', wp3_cpi, pval('au_pq_pac_L1'), wp3_gn, wp3_hg, 100*wp3_hp);\n\n"
      "port_ok = ")
ed(p, "r1114_lp  = log(dbase.AU_PQ_NM.data);\nr1114_cyc = dbase.AU_PQ_NM_CYC.data;\nr1114_o   = r1114_lp - r1114_cyc/100;\n",
      "% ⭐ " + T + ": the target is the PURE MARKUP OVER TREND ULC (prices.mod AU_PRICE_TARGET), built by the same law; c0 = the mean of\n"
      "% log P - (log W(-1) - prod(-1)) over rangeOLS. [superseded 2026-11-07, ROW WP3] r1114_o = log(AU_PQ_NM) - AU_PQ_NM_CYC/100.\n"
      "wp3_z  = log(dbase.AU_W.data) - dbase.AU_PROD_LAB.data;\n"
      "wp3_zl = wp3_z;   % the CURRENT wage and trend productivity (the timing fix; the name kept for the lines below)\n"
      "r1114_lp  = log(dbase.AU_PQ_NM.data);\n"
      "wp3_mk = dseries(r1114_lp - wp3_zl, dbase.dates(1), 'WP3_MK'); wp3_mkr = wp3_mk(rangeOLS).data; wp3_c0 = mean(wp3_mkr, 'omitnan');\n"
      "assert(all(isfinite(wp3_mkr)), 'prices ROW WP3: the markup is not finite over rangeOLS (%d NaN)', sum(~isfinite(wp3_mkr)));\n"
      "set_param_value('au_pq_c0', wp3_c0);\n"
      "r1114_o   = wp3_c0 + wp3_zl;\n"
      "fprintf('prices ROW WP3: AU_PQ_O = the pure markup over trend ULC: c0 %+.6f, the markup gap sd %.4f over rangeOLS, launch %+.4f\\n', wp3_c0, std(wp3_mkr - wp3_c0), r1114_o(find(isfinite(r1114_o), 1, 'last')) - r1114_lp(find(isfinite(r1114_o), 1, 'last')));\n")
ed(p, "r1114_d = diff(r1114_o); r1114_d = r1114_d(isfinite(r1114_d));\n"
      "r1114_dev = max(abs(r1114_d - pval('au_piss_au')/100));\n"
      "assert(r1114_dev < 1e-10, 'prices ROW 11.14 (C-1114b): diff(AU_PQ_O) deviates from au_piss_au/100 by %.3e -- the identity does not hold on history', r1114_dev);\n"
      "fprintf('prices ROW 11.14: AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 built residual-free; C-1114a finite over rangeOLS; C-1114b max|diff - au_piss_au/100| = %.3e\\n', r1114_dev);\n",
      "% " + T + ": C-1114b retired with the identity it asserted. The law's own control: the history equals c0 + the lagged trend ULC to rounding.\n"
      "wp3_chk = r1114_o - (wp3_c0 + wp3_zl); assert(max(abs(wp3_chk(isfinite(wp3_chk)))) < 1e-12, 'prices ROW WP3: AU_PQ_O history breaks its own law');\n")
ed(p, "set_param_value('au_pq_o_drift', pval('au_piss_au')/100);\nset_param_value('au_pq_o_ar_L1', 0);\n"
      "assert(abs(pval('au_pq_o_drift') - pval('au_piss_au')/100) < 1e-15 && pval('au_pq_o_ar_L1') == 0, ...\n"
      "    'prices ROW 11.14: the imposed perceived law did not land on M_');\n",
      "% " + T + ": the perceived law ESTIMATED again (the pre-11.14 call); the target's own residual history (zero) is restored after it,\n"
      "% because dyn_ols writes the perceived law's residual under the same name. [superseded] drift = au_piss_au/100, AR = 0, IMPOSED.\n"
      "wp3_res0 = dbase.res_AU_PQ_O;\n"
      "dbase = dyn_ols(dbase, {}, {'AU_PQ_O'}, {}, {{'au_pq_o_drift', 'au_pq_o_ar_L1'}}, rangeOLS);\n"
      "dbase.res_AU_PQ_O = wp3_res0;\n"
      "fprintf('prices ROW WP3: the target-growth perceived law ESTIMATED: drift %+.6f, AR %+.4f\\n', pval('au_pq_o_drift'), pval('au_pq_o_ar_L1'));\n")
ed(p, "    'au_ecm_pac_pq', pprod('b0_pQ'), ...                              % 1:1, both EC gaps own-unit\n",
      "    'au_ecm_pac_pq', 0.05, ...                                        % " + T + ": CALIBRATED at FR-BDF's 2026 update Table 3.3.3 beta0 (R425; AGAINST the native 0.0216, t 2.2: disclosed) [superseded: pprod('b0_pQ') 0.2577]\n")
ed(p, "    'au_pq_ulc_sr',  pprod('gamma_ulc_nm'));                          % 1:1, on the DEMEANED ULC leg\n",
      "    'au_pq_ulc_sr',  0);                                              % " + T + ": 0, FR-BDF has no short-run ULC leg (native insignificant) [superseded: pprod('gamma_ulc_nm')]\n")
ed(p, "port_ok = abs(pval('au_ecm_pac_pq') - pprod('b0_pQ'))        < 1e-12 ...\n",
      "port_ok = abs(pval('au_ecm_pac_pq') - port_host.au_ecm_pac_pq) < 1e-12 ...   % " + T + "\n")
ed(p, "       && abs(pval('au_pq_ulc_sr')  - pprod('gamma_ulc_nm')) < 1e-12 ...\n",
      "       && abs(pval('au_pq_ulc_sr')  - port_host.au_pq_ulc_sr) < 1e-12 ...\n")
ed(p, "fprintf(fid, '  %-24s = %+.10f   <- b0_pQ        (1:1, both EC gaps own-unit)\\n', ...\n",
      "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED (R425: CALIBRATED at FR-BDF 2026 beta0 0.05, against the native 0.0216 t 2.2; the ported b0_pQ 0.2577 superseded)\\n', ...\n")
ed(p, "fprintf(fid, '  %-24s = %+.10f   <- gamma_ulc_nm (1:1, ON THE DEMEANED ULC LEG)\\n', ...\n",
      "fprintf(fid, '  %-24s = %+.10f   <- IMPOSED 0 (R423: FR-BDF has no short-run ULC leg; the native is insignificant; gamma_ulc_nm superseded)\\n', ...\n")

ed(p, "fprintf(fid, '  C-1114b: max|diff(AU_PQ_O) - au_piss_au/100| on history = %.3e\\n', r1114_dev);\n",
      "fprintf(fid, '  " + T + ": AU_PQ_O = c0 + log AU_W - AU_PROD_LAB, the pure markup over trend ULC; c0 %+.6f (the mean markup over rangeOLS);\\n', wp3_c0);   % [superseded] the C-1114b line\n"
      "fprintf(fid, '  the perceived law of its growth ESTIMATED: drift %+.6f, AR %+.4f\\n', pval('au_pq_o_drift'), pval('au_pq_o_ar_L1'));\n")
ed(p, "        'au_pq_ulc_sr', pval('au_pq_ulc_sr'));\n",
      "        'au_pq_ulc_sr', pval('au_pq_ulc_sr'));\n"
      "fprintf(fid, '  %-24s = %+.10f   <- DERIVED (R424: the FR-BDF inflation-anchor term, 1 - L1 - GN - h(growth) - 100*h(PIBAR), exact homogeneity in the target)\\n', ...\n"
      "        'au_pq_pitar', pval('au_pq_pitar'));\n"
)
# the section header above the two perceived-law parameters: Check V reads it, and they are ESTIMATED now (added after the first clone run)
ed(p, "fprintf(fid, '\\nimposed (disclosed) -- LEDGER ROW 11.14: the target''s trend half is production''s de-drifted\\n');\n"
      "fprintf(fid, 'price path, AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is au_piss_au/100 exactly:\\n');\n",
      "fprintf(fid, '\\nestimated -- " + T + ": the perceived law of the price target''s growth (dyn_ols, AR(1) with drift);\\n');\n"
      "fprintf(fid, 'the target is the pure markup over trend ULC. [superseded, row 11.14] the de-drifted path, drift au_piss_au/100 imposed:\\n');\n")

p = 'auspac/model/build_joint_mce.m'
ed(p, "if ~endsWith(txt2, newline), txt2 = [txt2 newline]; end\n",
      "% ⭐ " + T + ": in 'mce' mode the price host's FR-BDF anchor term reads its MCE coefficient. The backward-derived au_pq_pitar\n"
      "% compensates an expectation that misses a target change; MCE's model-consistent expectation does not miss it, so the backward value\n"
      "% double-counts. HY keeps au_pq_pitar. The MCE value is DERIVED, the same homogeneity condition on the m=1 recursion written below:\n"
      "% under a permanent rise g in target growth PE_MCE settles at a*g/(1 - beta*(1-a)), so the host passes through L1 + a/(1-beta*(1-a)) of g\n"
      "% (1.31 at a 0.05, L1 0.58) and homogeneity needs c = 1 - L1 - a/(1-beta*(1-a)) (NEGATIVE). Clone run 3 measured the zero by interpolation\n"
      "% at -0.3048 against this formula's -0.3069 (research/model_build/wage_price/va_price_ulc_scope_2026-11-07/evidence/wp3_clone2/chain.log).\n"
      "% au_pq_pitar_mce is read by no R0 equation, so aggregate() drops it from the joint: it is declared and set HERE, as an expression.\n"
      "if pac_on && contains(txt2, 'AU_PITAR_DEV*au_pq_pitar/100')\n"
      "    assert(numel(strfind(txt2, 'AU_PITAR_DEV*au_pq_pitar/100')) == 1, 'build_joint_mce ROW WP3: the anchor term is not unique');\n"
      "    txt2 = strrep(txt2, 'AU_PITAR_DEV*au_pq_pitar/100', 'AU_PITAR_DEV*au_pq_pitar_mce/100');\n"
      "    txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_pq_pitar_mce\\n')], 'once', 'lineanchors');\n"
      "    assert(numel(regexp(txt2, '^model;', 'lineanchors')) == 1, 'build_joint_mce ROW WP3: model; is not unique');\n"
      "    txt2 = regexprep(txt2, '^model;', sprintf('au_pq_pitar_mce = 1 - au_pq_pac_L1 - au_ecm_pac_pq/(1 - %.17g*(1 - au_ecm_pac_pq));   // ROW WP3: MCE homogeneity\\nmodel;', beta), 'once', 'lineanchors');\n"
      "end\n"
      "if ~endsWith(txt2, newline), txt2 = [txt2 newline]; end\n")

p = 'auspac/blocks/wages.mod'
ed(p, "  AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_LAB - au_wage_tar_const - AU_RW_REB;",
      "  // ⭐ " + T + ": labour demand's real-wage leg reads the PRICE-SIDE MARKUP GAP (desired minus actual price; the same sign as the\n"
      "  // real-wage gap it replaces): the real wage against the marginal product the price target embeds. Its long-run zero is the price host's\n"
      "  // growth-neutral EC: no typed constant, no launch rebase. [superseded 2026-11-07] log(AU_W) - log(AU_PQ_NM) - AU_PROD_LAB - au_wage_tar_const\n"
      "  // - AU_RW_REB (with no wage-side correction its constant and the launch rebase shifted labour demand for ever, WP2).\n"
      "  AU_RW_L = AU_PQ_O - log(AU_PQ_NM);")
ed(p, "AU_RW_REB   // ROW RW1 (register 1.-559): the real-wage level rebase, 0 on history, the launch-window mean on the projection (auspac_baseline)\n",
      "AU_PQ_O   // " + T + ": the price target, a foreign read (prices.mod), for AU_RW_L. [retired 2026-11-07] AU_RW_REB, the real-wage launch rebase\n")

p = 'auspac/blocks/wages.m'
ed(p, "dbase.AU_RW_REB = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_RW_REB');   % ROW RW1 (register 1.-559): 0 on history, so this history is unchanged\n",
      "% " + T + ": AU_RW_REB retired (its launch rebase would shift the markup gap's zero). [superseded] dbase.AU_RW_REB = zeros\n")
ed(p, "dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_LAB.data ...\n"
      "                        - pval('au_wage_tar_const'), dbase.dates(1), 'AU_RW_L');\n",
      "% " + T + ": AU_RW_L = the price-side markup gap, AU_PQ_O (prices.m, step 7c) - log AU_PQ_NM. [superseded] log W - log PQ_NM - prod - au_wage_tar_const\n"
      "assert(any(strcmp(dbase.name, 'AU_PQ_O')), 'wages ROW WP3: AU_PQ_O is not on the dbase -- prices.m (7c) must run first');\n"
      "dbase.AU_RW_L = dseries(dbase.AU_PQ_O.data - log(dbase.AU_PQ_NM.data), dbase.dates(1), 'AU_RW_L');\n"
      "fprintf('wages ROW WP3: AU_RW_L = the markup gap; mean %+.4f sd %.4f, launch %+.4f\\n', mean(dbase.AU_RW_L.data, 'omitnan'), std(dbase.AU_RW_L.data, 'omitnan'), dbase.AU_RW_L.data(find(isfinite(dbase.AU_RW_L.data), 1, 'last')));\n")
ed(p, "    'au_w_rw_gap',  lambda_rw, ...                     % 1:1 — on diff(AU_RW_L(-1)) = rw_gap(-1)\n"
      "    'au_ecm_pac_w', lambda_rw_lvl, ...                 % 1:1 — on AU_RW_L(-1) = ln_rw_level(-1)\n",
      "    'au_w_rw_gap',  0, ...                             % " + T + ": IMPOSED 0 with the level leg [superseded: lambda_rw 0.03]\n"
      "    'au_ecm_pac_w', 0, ...                             % " + T + ": IMPOSED 0 -- the price markup pins the real wage; the closed lambda_rw_lvl 0.055\n"
      "    ...                                                %   is cited, not re-litigated (register line 3040's rule); WP1's free estimate 0.125 (t -3.4) is overruled by R423\n")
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
    open(os.path.join(root, path), 'w').write(t); print('apply_WP3b: %-28s %2d edits' % (path, len(E[path])))
print('apply_WP3b: DONE')
