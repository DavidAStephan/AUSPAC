#!/usr/bin/env python3
"""apply_OE2.py <tree root> --rows X,M,P,T [--m-form s|c] [--m-composite] [--m-break YYYYQn] [--feer-qm W] [--dry-run]

PROGRAMME OB, ROW OE2 (register 1.-1238; specs/OE2_SPEC.md section 10). For the workspace pilot OE2-W1 (root ~/AUSPAC_devws) and, after an
ADOPT verdict, the landing (root = the live repo). The root is REQUIRED: with no argument the script exits. Every anchor is a literal, asserted
EXACTLY ONCE in its file before anything is written; each edited file gets a sentinel ('ROW OE2.<row>') and a second run on the same tree STOPS.
No file is written unless every anchor of every requested row is found (all-or-nothing). Nothing in archive/ or auspac/ported/ is touched; blocks/
feer_theta.m is NOT edited (its reference formula stays the source of the calibrated 0.5895 that financial.m writes, spec finding 5).

  X  auspac/blocks/exports.m   the non-resource target's elasticity, trend and constant by DYNAMIC OLS (leads and lags -2..+2 of the change in
                               AU_RER_PQ_GAP added to ROW XT's regression; the block's own asserts on gamma and the trend stay, exports.m:111)
  M  auspac/blocks/imports.m   au_gamma_m_ne_w / au_gamma_m_e_w ESTIMATED with the target constant (probe I2; --m-composite: probe I3's one gap at
                               w_m_ne), a STOP assert on sign and t; the constant (and in form c OE1's shift) from the same regression, AU_M_O moved
                               by the difference; the report lists both under 'estimated' (the DERIVED lines and their continuation line go).
                               --m-form c needs OE1's apply_OE1c.py applied FIRST (AU_M_SHIFT, au_imp_tar_shift) with --date = --m-break; oe2_w1.sh
                               does that for a W1 set in form c (fix round 2026-12-03). Stacked, OE1's in-block date assert runs at OE2.M's slopes:
                               the probe pre-reads that date (I2c_lsdate / I3c_lsdate) and oe2_devset.py keeps M out of W1 when it moves.
  P  auspac/blocks/prices.m    au_pmne_w = 1 - b, b the dynamic-OLS long-run pass-through (probe T2), estimated BEFORE the star is built (the level
                               is the same data overlay up to its seed, a constant); re-asserted after ROW DF on the dbase histories; T3's EC STOP;
                               au_pmne_w leaves the block report's PORTED loop.
  T  auspac/model/apply_review_rows.m   au_theta_feer recomputed from the joint's OWN values (Marshall-Lerner, energy pass-through 1) after the pilot,
                               replacing ROW RV4's calibration; au_feer_qm set to --feer-qm (row FQ's rule at that theta, run OE2-FQ / oe2_w1.sh).

Traps checked for this build (spec 'known traps'): no equation gains a term or a branch (parameters only), so no tool that zeroes or rewrites an
equation by pattern is affected; the constants move with their slopes in the SAME regression (the target-constant trap); no regexprep is used here.
At LAND (not this script): Check V's provenance (the report sections), provenance_pin.txt's au_theta_feer verdict, DISCLOSURES 12 and 25, the
generated records; never run make_provenance_table.py without --check.
"""
import argparse, os, re, sys

SENT = {'X': 'ROW OE2.X', 'M': 'ROW OE2.M', 'P': 'ROW OE2.P', 'T': 'ROW OE2.T'}
REG = 'register 1.-1238; research/model_build/programmes/open_economy_beliefs_2026-12-03/build/OE2'


def edits_X():
    a1 = "xt_X = [ones(numel(xt_r), 1), xt_rer(xt_r), xt_tr(xt_r), xt_D];"
    b1 = ("xt_dr = [NaN; diff(xt_rer)]; xt_LL = [[xt_dr(3:end); NaN; NaN], [xt_dr(2:end); NaN], xt_dr, [NaN; xt_dr(1:end-1)], [NaN; NaN; xt_dr(1:end-2)]];   "
          "% ROW OE2.X (" + REG + "): DYNAMIC OLS, the change in AU_RER_PQ_GAP at leads +2, +1, 0 and lags 1, 2 (probe E4)\n"
          "xt_n0 = numel(xt_r); xt_kL = all(isfinite(xt_LL(xt_r, :)), 2); xt_r = xt_r(xt_kL); xt_D = xt_D(xt_kL, :); xt_D = xt_D(:, any(xt_D, 1));\n"
          "assert(numel(xt_r) >= xt_n0 - 4, 'exports ROW OE2.X: the dynamic-OLS sample lost %d quarters (at most the two lead and two lag quarters)', xt_n0 - numel(xt_r));\n"
          "xt_X = [ones(numel(xt_r), 1), xt_rer(xt_r), xt_tr(xt_r), xt_D, xt_LL(xt_r, :)];")
    a2 = "OLS on the block range with one dummy per quarter 2020Q1-2021Q4, Newey-West(8) ==="
    b2 = "DYNAMIC OLS (ROW OE2.X, register 1.-1238: leads and lags -2..+2 of the change in AU_RER_PQ_GAP) on the block range with one dummy per quarter 2020Q1-2021Q4, Newey-West(8) ==="
    return 'auspac/blocks/exports.m', [(a1, b1), (a2, b2)]


def edits_M(form, comp, brk):
    a1 = "assert(pprod('beta_m_ne') == 1, 'imports: production beta_m_ne is not 1 — the elasticity map is void.');"
    stepline = ("oe2m_S = zeros(numel(oe2m_r), 0);   % form s: no step" if form == 's' else
                "assert(any(strcmp(dbase.name, 'AU_M_SHIFT')), 'imports ROW OE2.M (form c): no AU_M_SHIFT history -- apply OE1''s (c) form first');\n"
                "oe2m_st = dbase.AU_M_SHIFT.data(:); oe2m_bk = find(oe2m_st == 1, 1);\n"
                "assert(~isempty(oe2m_bk) && strcmp(oe2m_ds{oe2m_bk}, '@@BRK@@') && all(oe2m_st(oe2m_bk:end) == 1) && all(oe2m_st(1:oe2m_bk-1) == 0), "
                "'imports ROW OE2.M (form c): AU_M_SHIFT is not the 0/1 step from @@BRK@@ the probe read');\n"
                "oe2m_S = oe2m_st(oe2m_r);")
    if comp:
        xline = ("oe2m_w = pprod('w_m_ne');   % the composite weight: au_wm_ne's source (the port struct below)\n"
                 "oe2m_X = [ones(numel(oe2m_r), 1), oe2m_w*oe2m_ne(oe2m_r) + (1 - oe2m_w)*oe2m_e(oe2m_r), oe2m_S, oe2m_D];")
        setline = ("assert(oe2m_b(2) < 0 && abs(oe2m_t(2)) >= 1.96, 'imports ROW OE2.M: the composite price slope is not identified (%+.4f, t %.2f) -- STOP, the principal decides', oe2m_b(2), oe2m_t(2));\n"
                   "oe2m_gne = oe2m_b(2)*oe2m_w; oe2m_ge = oe2m_b(2)*(1 - oe2m_w); oe2m_tne = oe2m_t(2); oe2m_te = oe2m_t(2); oe2m_js = 3;\n"
                   "oe2m_tag = sprintf('ROW OE2.M: ESTIMATED, ONE composite gap at w_m_ne %.4f, slope %+.4f (NW(8) t %.2f), form @@FORM@@, %d obs', oe2m_w, oe2m_b(2), oe2m_t(2), numel(oe2m_r));")
    else:
        xline = "oe2m_X = [ones(numel(oe2m_r), 1), oe2m_ne(oe2m_r), oe2m_e(oe2m_r), oe2m_S, oe2m_D];"
        setline = ("assert(oe2m_b(2) < 0 && abs(oe2m_t(2)) >= 1.96 && oe2m_b(3) < 0 && abs(oe2m_t(3)) >= 1.96, 'imports ROW OE2.M: the price slopes are not identified "
                   "(non-energy %+.4f t %.2f, energy %+.4f t %.2f) -- STOP, the principal decides', oe2m_b(2), oe2m_t(2), oe2m_b(3), oe2m_t(3));\n"
                   "oe2m_gne = oe2m_b(2); oe2m_ge = oe2m_b(3); oe2m_tne = oe2m_t(2); oe2m_te = oe2m_t(3); oe2m_js = 4;\n"
                   "oe2m_tag = sprintf('ROW OE2.M: ESTIMATED, two slopes, form @@FORM@@, %d obs', numel(oe2m_r));")
    b1 = (a1 + "\n"
          "% ⭐ ROW OE2.M (" + REG + "): THE TWO IMPORT PRICE ELASTICITIES ESTIMATED with the target constant, by one OLS on the block's own target rows\n"
          "% (the range less its first quarter: the rows dyn_ols writes, asserted after it), au_m_abs = 1 kept (register 1.-78):\n"
          "%   log M - AU_IAD_L - chi_m_cyc_w*AU_YHAT_NM_DEM(-1) = c + g_ne*AU_RPM_NE_GAP + g_e*AU_RPM_E_GAP [+ s*AU_M_SHIFT] + one dummy per quarter 2020Q1-2021Q4,\n"
          "% Newey-West(8); the dummies stay out of the target (row XT's convention). Form @@FORM@@@@COMPTXT@@. The probe's I2 / I3 (build/OE2/probes/oe2_trade_probe.m) is the\n"
          "% same arithmetic. ⛔ each slope negative with |t| >= 1.96, or the block STOPS. [superseded] w_m_ne*gamma_m_pne, w_m_e*gamma_m_pe (ROW 3.5m, DERIVED).\n"
          "oe2m_ds = arrayfun(@(i) strtrim(char(dbase.dates(i))), (1:dbase.nobs)', 'UniformOutput', false);\n"
          "oe2m_i1 = find(strcmp(oe2m_ds, strtrim(char(rangeOLS(1))))); oe2m_i2 = find(strcmp(oe2m_ds, strtrim(char(rangeOLS(end)))));\n"
          "assert(isscalar(oe2m_i1) && isscalar(oe2m_i2), 'imports ROW OE2.M: the OLS range is not inside dbase');\n"
          "oe2m_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); oe2m_k = oe2m_q1(1)*4 + oe2m_q1(2) - 1 + (0:dbase.nobs-1)';\n"
          "oe2m_yd = dbase.AU_YHAT_NM_DEM.data(:); oe2m_y = log(dbase.AU_M.data(:)) - dbase.AU_IAD_L.data(:) - pval('chi_m_cyc_w')*[NaN; oe2m_yd(1:end-1)];\n"
          "oe2m_ne = dbase.AU_RPM_NE_GAP.data(:); oe2m_e = dbase.AU_RPM_E_GAP.data(:);\n"
          "oe2m_r = (oe2m_i1+1:oe2m_i2)'; oe2m_r = oe2m_r(isfinite(oe2m_y(oe2m_r)) & isfinite(oe2m_ne(oe2m_r)) & isfinite(oe2m_e(oe2m_r)));\n"
          "assert(numel(oe2m_r) > 100 && all(diff(oe2m_r) == 1), 'imports ROW OE2.M: the regression rows are not a contiguous block (%d rows)', numel(oe2m_r));\n"
          "oe2m_D = double(oe2m_k(oe2m_r) == (2020*4:2021*4+3)); oe2m_D = oe2m_D(:, any(oe2m_D, 1));\n"
          + stepline + "\n" + xline + "\n"
          "oe2m_b = oe2m_X \\ oe2m_y(oe2m_r); oe2m_u = oe2m_y(oe2m_r) - oe2m_X*oe2m_b; oe2m_Q = inv(oe2m_X'*oe2m_X); oe2m_V = (oe2m_X.*oe2m_u)'*(oe2m_X.*oe2m_u);\n"
          "for oe2m_L = 1:8, oe2m_G = (oe2m_X(oe2m_L+1:end, :).*oe2m_u(oe2m_L+1:end))'*(oe2m_X(1:end-oe2m_L, :).*oe2m_u(1:end-oe2m_L)); oe2m_V = oe2m_V + (1 - oe2m_L/9)*(oe2m_G + oe2m_G'); end\n"
          "oe2m_t = oe2m_b ./ sqrt(diag(oe2m_Q*oe2m_V*oe2m_Q));\n"
          + setline + "\n"
          "fprintf('imports %s: au_gamma_m_ne_w %+.6f, au_gamma_m_e_w %+.6f, constant %+.6f (the reference-derived %+.6f / %+.6f)\\n', oe2m_tag, oe2m_gne, oe2m_ge, oe2m_b(1), "
          "pprod('w_m_ne')*pprod('gamma_m_pne'), pprod('w_m_e')*pprod('gamma_m_pe'));")
    a2 = "'au_gamma_m_ne_w', pprod('w_m_ne')*pprod('gamma_m_pne'), ...   % ROW 3.5m: DERIVED, au_pac.mod:1699 x :3008"
    b2 = "'au_gamma_m_ne_w', oe2m_gne, ...   % ROW OE2.M: ESTIMATED above. [superseded] ROW 3.5m, DERIVED: pprod('w_m_ne')*pprod('gamma_m_pne'), au_pac.mod:1699 x :3008"
    a3 = "'au_gamma_m_e_w',  pprod('w_m_e')*pprod('gamma_m_pe'));        % ROW 3.5m: DERIVED, au_pac.mod:1700 x :3028"
    b3 = "'au_gamma_m_e_w',  oe2m_ge);   % ROW OE2.M: ESTIMATED above. [superseded] ROW 3.5m, DERIVED: pprod('w_m_e')*pprod('gamma_m_pe'), au_pac.mod:1700 x :3028"
    a4 = "imp_const = pval('au_imp_tar_const');"
    shift = ("" if form == 's' else
             "oe2m_dsh = oe2m_b(oe2m_js) - pval('au_imp_tar_shift'); dbase.AU_M_O = dseries(dbase.AU_M_O.data + oe2m_dsh*dbase.AU_M_SHIFT.data, dbase.dates(1), 'AU_M_O'); "
             "set_param_value('au_imp_tar_shift', oe2m_b(oe2m_js));   % form c: OE1's step coefficient from the same regression\n")
    b4 = ("% ROW OE2.M: the target constant is the regression's (the same regression as the slopes; its dummies stay out of the target): the level moves by the\n"
          "% difference, in the parameter and in the series dyn_ols wrote (the exports.m ROW XT idiom). The rows dyn_ols wrote must be the regression's.\n"
          "oe2m_fin = find(isfinite(dbase.AU_M_O.data)); oe2m_fin = oe2m_fin(oe2m_fin >= oe2m_i1 & oe2m_fin <= oe2m_i2);\n"
          "assert(isequal(oe2m_fin(:), oe2m_r(:)), 'imports ROW OE2.M: dyn_ols wrote AU_M_O on %d rows of the range, the regression used %d from %s: not the same rows', numel(oe2m_fin), numel(oe2m_r), oe2m_ds{oe2m_r(1)});\n"
          "oe2m_dc = oe2m_b(1) - pval('au_imp_tar_const'); dbase.AU_M_O = dseries(dbase.AU_M_O.data + oe2m_dc, dbase.dates(1), 'AU_M_O'); set_param_value('au_imp_tar_const', oe2m_b(1));\n"
          + shift +
          "fprintf('imports ROW OE2.M: the target constant %+.6f (dyn_ols at the estimated slopes without the dummies gave %+.6f)\\n', oe2m_b(1), oe2m_b(1) - oe2m_dc);\n"
          + a4)
    a5 = "fprintf(fid, '  %-24s = %+.10f   (perceived law, standalone-only — not shipped)\\n', 'au_m_o_drift', pval('au_m_o_drift'));"
    b5 = ("fprintf(fid, '  %-24s = %+.10f   <- %s; non-energy NW(8) t %.2f (ROW OE2.M, register 1.-1238)\\n', 'au_gamma_m_ne_w', pval('au_gamma_m_ne_w'), oe2m_tag, oe2m_tne);\n"
          "fprintf(fid, '  %-24s = %+.10f   <- %s; energy NW(8) t %.2f (ROW OE2.M, register 1.-1238)\\n', 'au_gamma_m_e_w', pval('au_gamma_m_e_w'), oe2m_tag, oe2m_te);\n"
          + a5)
    a6 = ("fprintf(fid, '  %-24s = %+.10f   (ROW 3.5m: = w_m_ne*gamma_m_pne, DERIVED, on AU_RPM_NE_GAP = (AU_P_M_NE_L - AU_P_QNM_L)/100)\\n', ...\n"
          "        'au_gamma_m_ne_w', pval('au_gamma_m_ne_w'));\n"
          "fprintf(fid, '  %-24s = %+.10f   (ROW 3.5m: = w_m_e*gamma_m_pe, DERIVED, on AU_RPM_E_GAP = (AU_P_M_E_L - AU_P_QNM_L)/100)\\n', ...\n"
          "        'au_gamma_m_e_w', pval('au_gamma_m_e_w'));\n"
          "fprintf(fid, '                              a dearer import LOWERS desired imports — production''s sign; [superseded] gamma_m_w*AU_S_GAP)\\n');")
    # fix round 2026-12-03 (build finding 4): the continuation line (imports.m:334) belongs to the two DERIVED lines and goes with them
    b6 = ("fprintf(fid, '  [superseded, ROW OE2.M] the two import price elasticities were DERIVED from the reference (w_m_ne*gamma_m_pne, w_m_e*gamma_m_pe): now under estimated, above\\n');\n"
          "fprintf(fid, '                              (a dearer import LOWERS desired imports: both estimated slopes are asserted negative in the block)\\n');")
    E = [(a1, b1), (a2, b2), (a3, b3), (a4, b4), (a5, b5), (a6, b6)]
    E = [(a, b.replace('@@FORM@@', form).replace('@@COMPTXT@@', ', ONE composite gap at w_m_ne (probe I3)' if comp else ', two slopes').replace('@@BRK@@', brk or '')) for a, b in E]
    return 'auspac/blocks/imports.m', E


def edits_P():
    a1 = "starne = pqnml + (1 - port_pmx.au_pmne_w)*(pcmA - pqcyc);"
    b1 = ("% ⭐ ROW OE2.P (" + REG + "): THE LONG-RUN PASS-THROUGH of the A$ foreign price into the non-energy import deflator, ESTIMATED:\n"
          "% dynamic OLS of the level AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L on (AU_PCM_AUD_L - AU_PQ_NM_CYC), a constant, row PMT's linear trend and trend to 2011Q3 (R466),\n"
          "% and leads and lags -2..+2 of the regressor's change; Newey-West(8); the ROW DF rows from 1994Q1. The level is built HERE from the same data overlay\n"
          "% the history below uses (ROW SP.H2a), up to its seed, a constant the regression's constant absorbs, so the weight is known before the star is built.\n"
          "% The probe's T2 (build/OE2/probes/oe2_trade_probe.m) is the same arithmetic on the dbase histories; re-asserted after ROW DF below. [superseded] beta0_pm, PORTED.\n"
          "oe2p_fin = isfinite(pcmA) & isfinite(pqcyc) & isfinite(pqnml) & isfinite(Bq) & isfinite(fuelaud) & isfinite(dpq);   % finpm's mask (below)\n"
          "oe2p_i0 = find(oe2p_fin, 1); oe2p_ne = (h2a_pi('ipd_m') - pprod('w_m_e')*h2a_pi('mpi_fuel'))/pprod('w_m_ne');   % h2a_ne (below), verbatim\n"
          "oe2p_lv = nan(size(Bq)); oe2p_lv(oe2p_i0) = 0;\n"
          "for oe2p_q = oe2p_i0+1:numel(Bq), if oe2p_fin(oe2p_q), oe2p_lv(oe2p_q) = oe2p_lv(oe2p_q-1) + (oe2p_ne(oe2p_q) - Bq(oe2p_q)) + port_pib.au_piss_au; end, end\n"
          "oe2p_rel = pcmA(:) - pqcyc(:); oe2p_y = oe2p_lv(:) + psl(:) - pqnml(:); oe2p_n = numel(oe2p_y);\n"
          "oe2p_i94 = find(dbase.dates == dates('1994Q1'), 1); oe2p_kq = find(dbase.dates == dates('2011Q3'), 1); assert(~isempty(oe2p_i94) && ~isempty(oe2p_kq), 'prices ROW OE2.P: 1994Q1 or 2011Q3 is not in dbase');\n"
          "oe2p_dd = @(r) [NaN; diff(r(:))]; oe2p_LLf = @(d) [[d(3:end); NaN; NaN], [d(2:end); NaN], d, [NaN; d(1:end-1)], [NaN; NaN; d(1:end-2)]];\n"
          "oe2p_dols = @(r, kq) [ones(numel(r), 1), r(:), (1:numel(r))', min((1:numel(r))', kq), oe2p_LLf(oe2p_dd(r))];   % constant, regressor, the two trends, leads/lags -2..+2\n"
          "oe2p_X = oe2p_dols(oe2p_rel, oe2p_kq);\n"
          "oe2p_t = (max(oe2p_i94, 3):oe2p_n)'; oe2p_t = oe2p_t(isfinite(oe2p_y(oe2p_t)) & all(isfinite(oe2p_X(oe2p_t, :)), 2));\n"
          "oe2p_Xs = oe2p_X(oe2p_t, :); oe2p_ys = oe2p_y(oe2p_t); oe2p_b = oe2p_Xs \\ oe2p_ys; oe2p_e = oe2p_ys - oe2p_Xs*oe2p_b; oe2p_Q = inv(oe2p_Xs'*oe2p_Xs); oe2p_S = (oe2p_Xs.*oe2p_e)'*(oe2p_Xs.*oe2p_e);\n"
          "for oe2p_l = 1:8, oe2p_G = (oe2p_Xs(oe2p_l+1:end, :).*oe2p_e(oe2p_l+1:end))'*(oe2p_Xs(1:end-oe2p_l, :).*oe2p_e(1:end-oe2p_l)); oe2p_S = oe2p_S + (1 - oe2p_l/9)*(oe2p_G + oe2p_G'); end   % NW(8), exports.m:107\n"
          "oe2p_tt = oe2p_b ./ sqrt(diag(oe2p_Q*oe2p_S*oe2p_Q));\n"
          "assert(oe2p_b(2) > 0 && oe2p_b(2) <= 1 && abs(oe2p_tt(2)) >= 1.96, 'prices ROW OE2.P: the pass-through %+.4f (t %.2f) is not in (0, 1] and significant -- STOP, the principal decides', oe2p_b(2), oe2p_tt(2));\n"
          "port_pmx.au_pmne_w = 1 - oe2p_b(2); set_param_value('au_pmne_w', port_pmx.au_pmne_w);\n"
          "assert(abs(pval('au_pmne_w') - port_pmx.au_pmne_w) < 1e-12, 'prices ROW OE2.P: au_pmne_w did not land');\n"
          "fprintf('prices ROW OE2.P: au_pmne_w = %.6f (pass-through %.4f, NW(8) t %.2f, n %d, %s..%s; the ported %.2f)\\n', pval('au_pmne_w'), oe2p_b(2), oe2p_tt(2), numel(oe2p_t), "
          "char(dbase.dates(oe2p_t(1))), char(dbase.dates(oe2p_t(end))), 1 - pprod('beta0_pm'));\n"
          + a1)
    a2 = "assert(st.b(4) < 0.5, 'prices ROW PMT: the non-energy import EC %.4f is implausibly fast', st.b(4));"
    b2 = (a2 + "\n"
          "% ROW OE2.P: the weight's regression re-run on the dbase histories ROW DF reads (the probe's frame) must give the weight the star was built at; T3's EC STOP\n"
          "oe2p_y2 = df_g('AU_P_M_NE_L') + df_psl - df_qnm; oe2p_X2 = oe2p_dols(df_pcm - df_g('AU_PQ_NM_CYC'), oe2p_kq);\n"
          "oe2p_t2 = (max(oe2p_i94, 3):numel(oe2p_y2))'; oe2p_t2 = oe2p_t2(isfinite(oe2p_y2(oe2p_t2)) & all(isfinite(oe2p_X2(oe2p_t2, :)), 2)); oe2p_b2 = oe2p_X2(oe2p_t2, :) \\ oe2p_y2(oe2p_t2);\n"
          "assert(isequal(oe2p_t2, oe2p_t) && abs(oe2p_b2(2) - oe2p_b(2)) < 1e-9, 'prices ROW OE2.P: on the dbase histories the pass-through is %.10f, the star was built at %.10f', oe2p_b2(2), oe2p_b(2));\n"
          "assert(st.b(4) > 0 && abs(st.t(4)) >= 1.96, 'prices ROW OE2.P (T3): the non-energy import EC at the estimated weight is %+.4f (t %.2f) -- STOP', st.b(4), st.t(4));\n"
          "df_rep = [df_rep, {sprintf('  %-24s = %+.16g   <- ESTIMATED (ROW OE2.P, register 1.-1238: the long-run pass-through %.4f by dynamic OLS with row PMT''s two trends, NW(8) t %.2f; n %d, %s..%s; the ported pass-through %.2f)', ...\n"
          "    'au_pmne_w', pval('au_pmne_w'), 1 - pval('au_pmne_w'), oe2p_tt(2), numel(oe2p_t), char(dbase.dates(oe2p_t(1))), char(dbase.dates(oe2p_t(end))), 1 - pprod('beta0_pm'))}];")
    # fix round 2026-12-03 (build finding 4): au_pmne_w leaves the report's PORTED loop (prices.m:3039); its ESTIMATED line is df_rep's (b2)
    a3 = "for nm = {'au_pmne_rho','au_pmne_alpha','au_pmne_sr','au_pmne_ecm','au_pmne_w', ..."
    b3 = "for nm = {'au_pmne_rho','au_pmne_alpha','au_pmne_sr','au_pmne_ecm', ...   % ROW OE2.P: au_pmne_w is ESTIMATED (df_rep), not PORTED"
    return 'auspac/blocks/prices.m', [(a1, b1), (a2, b2), (a3, b3)]





def edits_T(qm):
    a1 = ("assert(abs(rv4_p('au_theta_feer') - 0.5894640047284505) < 1e-9, 'apply_review_rows ROW RV4: au_theta_feer is %.10f, not the calibrated 0.5894640047 -- a change to feer_theta.m or "
          "its inputs needs a ruling (D4)', rv4_p('au_theta_feer'));\n"
          "txt = strrep(txt, rv4_ln{1}, [rv4_ln{1} '   // ROW RV4 (register 1.-1236): CALIBRATED, Marshall-Lerner at the frozen reference''s trade elasticities (blocks/feer_theta.m); "
          "the live elasticities give 0.6748, read and not adopted (D4)']);")
    b1 = ("% ROW OE2.T (" + REG + "). au_theta_feer DERIVED ON THE LIVE MODEL, row N4.2's own instruction (register 1.-518) carried out: the\n"
          "%     Marshall-Lerner formula of blocks/feer_theta.m at internal balance on the JOINT's values -- the non-resource export elasticity on the non-resource share of\n"
          "%     exports, the two import elasticities, the non-energy pass-through 1 - au_pmne_w and the ENERGY pass-through 1 (the live energy import deflator is an identity on\n"
          "%     the A$ fuel price, prices.m ROW DF (1b); au_pme_w is read by no live equation). financial.m runs before the trade blocks, so it still writes the reference\n"
          "%     value (asserted here) and this block overwrites it. RVT4 (12-02) used au_pme_w for the energy pass-through: -0.0028 against this formula, disclosed.\n"
          "%     [superseded: ROW RV4, the value kept at 0.5894640047 as a CALIBRATION at the reference elasticities]\n"
          "assert(abs(rv4_p('au_theta_feer') - 0.5894640047284505) < 1e-9, 'apply_review_rows ROW OE2.T: financial.m wrote au_theta_feer = %.10f, not the reference 0.5894640047', rv4_p('au_theta_feer'));\n"
          "oe2t_snr = 1 - rv4_p('au_w_x_res') - rv4_p('au_w_x_ag_val');\n"
          "oe2t_den = rv4_p('au_w_x')*oe2t_snr*rv4_p('au_xnr_gamma') - rv4_p('au_w_m')*(rv4_p('au_gamma_m_ne_w')*(1 - rv4_p('au_pmne_w')) + rv4_p('au_gamma_m_e_w')*1);\n"
          "assert(isfinite(oe2t_snr) && isfinite(oe2t_den) && oe2t_den > 0, 'apply_review_rows ROW OE2.T: the Marshall-Lerner denominator is %.6g (not positive, or an input is not a literal in the joint)', oe2t_den);\n"
          "oe2t_th = rv4_p('au_w_x')*oe2t_snr*rv4_p('au_xnr_wdr')/oe2t_den;\n"
          "assert(oe2t_th > 0.1 && oe2t_th < 3, 'apply_review_rows ROW OE2.T: theta = %.4f is outside (0.1, 3)', oe2t_th);\n"
          "txt = strrep(txt, rv4_ln{1}, sprintf('au_theta_feer = %.16g;   // ROW OE2.T (register 1.-1238): DERIVED, Marshall-Lerner at internal balance on the LIVE trade elasticities, energy pass-through 1 (apply_review_rows ROW OE2.T); the reference elasticities gave 0.5894640047 (ROW RV4, superseded)', oe2t_th));\n"
          "fprintf('apply_review_rows ROW OE2.T: au_theta_feer = %.10f from the live elasticities (denominator %.6f; the reference 0.5894640047), au_feer_qm @@QM@@\\n', oe2t_th, oe2t_den);")
    a2 = "au_feer_qm = 0.186;   // ROW FQ:"
    b2 = "au_feer_qm = @@QM@@;   // ROW OE2.T (register 1.-1238): row FQ rule re-run at the live theta (0.186 before); ROW FQ:"
    q = repr(float(qm)) if qm is not None else None
    E = [(a1, b1.replace('@@QM@@', q or '')), (a2, b2.replace('@@QM@@', q or ''))]
    return 'auspac/model/apply_review_rows.m', E


def main():
    if len(sys.argv) < 2 or sys.argv[1].startswith('-'):
        sys.exit('apply_OE2.py: the tree root is required (e.g. ~/AUSPAC_devws for W1, the repo for LAND); nothing done')
    ap = argparse.ArgumentParser()
    ap.add_argument('root'); ap.add_argument('--rows', required=True)
    ap.add_argument('--m-form', choices=['s', 'c']); ap.add_argument('--m-composite', action='store_true'); ap.add_argument('--m-break')
    ap.add_argument('--feer-qm', type=float); ap.add_argument('--dry-run', action='store_true', help='write each edited file to <file>.oe2dry instead')
    a = ap.parse_args()
    root = os.path.abspath(os.path.expanduser(a.root))
    assert os.path.isfile(os.path.join(root, 'auspac', 'model', 'consumption_joint.mod')), f'{root} is not an AUSPAC tree'
    rows = [r for r in a.rows.split(',') if r]
    assert rows and set(rows) <= set('XMPT'), f'--rows must be a comma list of X, M, P, T (got {a.rows})'
    if 'M' in rows:
        assert a.m_form, '--rows M needs --m-form s|c (rule M3)'
        if a.m_form == 'c':
            assert a.m_break and re.fullmatch(r'\d{4}Q[1-4]', a.m_break), '--m-form c needs --m-break YYYYQn (the date the probe read)'
    if 'T' in rows:
        assert a.feer_qm is not None and 0 <= a.feer_qm <= 1, '--rows T needs --feer-qm W in [0, 1] (row FQ\'s rule at the live theta)'
    plan = []
    if 'X' in rows: plan.append(('X',) + edits_X())
    if 'M' in rows: plan.append(('M',) + edits_M(a.m_form, a.m_composite, a.m_break))
    if 'P' in rows: plan.append(('P',) + edits_P())
    if 'T' in rows: plan.append(('T',) + edits_T(a.feer_qm))
    new = {}
    for row, rel, E in plan:                                   # pass 1: assert everything, write nothing
        p = os.path.join(root, rel); t = new.get(p, open(p, encoding='utf-8').read())
        assert SENT[row] not in t, f'{rel} already carries "{SENT[row]}": apply_OE2 ran on this tree before -- STOP (idempotence refused)'
        if row == 'M' and a.m_form == 'c':
            assert 'AU_M_SHIFT' in t and 'au_imp_tar_shift' in t, 'imports.m carries no AU_M_SHIFT / au_imp_tar_shift: apply OE1\'s apply_OE1c.py first (form c is CONDITIONAL on OE1)'
        for i, (anc, rep) in enumerate(E, 1):
            c = t.count(anc)
            assert c == 1, f'{rel}: ROW OE2.{row} anchor {i} occurs {c} times (expected exactly 1): {anc[:110]!r}'
            t = t.replace(anc, rep)
        assert SENT[row] in t
        new[p] = t
    for p, t in new.items():                                   # pass 2: write
        out = p + '.oe2dry' if a.dry_run else p
        open(out, 'w', encoding='utf-8').write(t); print(f'apply_OE2: wrote {out}')
    print(f'APPLY OE2: DONE rows={",".join(rows)} root={root}' + (' (DRY RUN: .oe2dry copies)' if a.dry_run else ''))


if __name__ == '__main__':
    main()
