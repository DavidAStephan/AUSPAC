#!/usr/bin/env python3
"""apply_SP_C1.py -- ROW SP.C1 (R212, register §1.-805; PREREG_SP_C1.md), the R0 stage: firms choose TOTAL HOURS.
(1) data/build_dbase.m      : histories AU_HRS_TR_L (trend log hours per worker), AU_LSTAR_MKT_L (trend market hours), AU_L_MKT (market
                              total hours = market heads x aggregate hours per worker, disclosed), AU_L_TOT and AU_YPH_L (GDP per hour).
(2) blocks/employment.mod/.m, employment_xcovid_nls.m : the host family renamed N -> L (the PAC host is market total hours); the hours
                              host's EC speed ADOPTED from its native NLS iff |t| >= 1.96 (R89), else CARRIED from the heads host; L1/dy
                              by the conditional NLS ex-2020/21 under R89, else carried (the heads host's held values).
(3) blocks/supply.mod/.m    : the hours-per-worker equation reads the CONTEMPORANEOUS output gap and is ESTIMATED (OLS ex-2020Q1-2021Q4,
                              R89; a STOP if the slope is not significant -- the hand-calibrated 0.50 must not return).
(4) simulation/identities   : heads the RESIDUAL  AU_N_MKT = AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP); AU_HRS_TR_L, AU_LSTAR_MKT_L,
                              AU_L_TOT, AU_YPH_L.
(5) model/apply_live_n_target.m : the live legs read au_l_hat_y with the FULL cyclical requirement (theta_h leaves the target).
(6) the R0/pilot name lists : pe_eval_names.m, gates/pilot_gate.m, parity/auspac_baseline.m, parity/tot_parking.m,
                              probes/unconditional_close.m; scenario/scenario_run.m gains total_hours_pct and gdp_per_hour_pct.
The forward regimes (build_joint_mce.m, pf_*, W3d5/W3d6, the wedge probe) are stage C2; guards, pins and paper are C3.
Usage: python3 apply_SP_C1.py [--root <auspac dir>] [--dry]. Every anchor is asserted ONCE; a second run refuses (sentinel ROW SP.C1)."""
import sys, re, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv
EDITS = {}

def load(rel):
    if rel not in EDITS: EDITS[rel] = (root / rel).read_text(encoding='utf-8')
    return EDITS[rel]

def rep(rel, old, new, count=1):
    s = load(rel); n = s.count(old)
    assert n == count, 'apply_SP_C1: %s: anchor found %dx (want %d): %r' % (rel, n, count, old[:100])
    EDITS[rel] = s.replace(old, new)

def sub(rel, pat, new, minimum=1):
    s = load(rel); s2, n = re.subn(pat, new, s)
    assert n >= minimum, 'apply_SP_C1: %s: pattern %r matched %d (want >= %d)' % (rel, pat, n, minimum)
    EDITS[rel] = s2; return n

assert 'ROW SP.C1' not in load('blocks/employment.mod'), 'apply_SP_C1: sentinel present -- refusing a second run'

# ---------------------------------------------------------------- (1) the histories
rep('data/build_dbase.m',
    "dbase.AU_NSTAR_MKT_L = dseries(log(exp(dbase.AU_NSTAR_L.data) - nm_ - nk_ - na_), dbase.dates(1), 'AU_NSTAR_MKT_L');\n",
    "dbase.AU_NSTAR_MKT_L = dseries(log(exp(dbase.AU_NSTAR_L.data) - nm_ - nk_ - na_), dbase.dates(1), 'AU_NSTAR_MKT_L');\n"
    "% ⭐ ROW SP.C1 (R212, register §1.-805): FIRMS CHOOSE TOTAL HOURS. Market total hours = market heads x the AGGREGATE hours per worker\n"
    "% (no market-sector hours exist; disclosed); trend market hours = trend market heads x trend hours per worker (AU_LSUP_L - AU_NSUP_L,\n"
    "% the same trend the CES reads). AU_L_TOT and AU_YPH_L (GDP per hour) are the economy-wide objects. Levels are exp(log heads + log\n"
    "% hours) in heads-units x hours per worker per month: only their LOGS and GROWTH enter the model.\n"
    "spc1_htr = dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data; spc1_h = spc1_htr + dbase.AU_H_GAP.data;\n"
    "dbase.AU_HRS_TR_L    = dseries(spc1_htr, dbase.dates(1), 'AU_HRS_TR_L');\n"
    "dbase.AU_LSTAR_MKT_L = dseries(dbase.AU_NSTAR_MKT_L.data + spc1_htr, dbase.dates(1), 'AU_LSTAR_MKT_L');\n"
    "dbase.AU_L_MKT       = dseries(dbase.AU_N_MKT.data .* exp(spc1_h), dbase.dates(1), 'AU_L_MKT');\n"
    "dbase.AU_L_TOT       = dseries(nall .* exp(spc1_h), dbase.dates(1), 'AU_L_TOT');\n"
    "dbase.AU_YPH_L       = dseries(log(dbase.AU_YER.data) - log(dbase.AU_L_TOT.data), dbase.dates(1), 'AU_YPH_L');\n"
    "spc1_ok = isfinite(dbase.AU_L_MKT.data);\n"
    "assert(sum(spc1_ok) >= 100 && all(dbase.AU_L_MKT.data(spc1_ok) > 0), 'build_dbase ROW SP.C1: market total hours is not a positive series with >= 100 quarters');\n"
    "spc1_c1 = max(abs(log(dbase.AU_L_MKT.data(spc1_ok)) - log(dbase.AU_N_MKT.data(spc1_ok)) - spc1_h(spc1_ok)));\n"
    "assert(spc1_c1 < 1e-12, 'build_dbase ROW SP.C1 C1: log AU_L_MKT - log AU_N_MKT - hours per worker = %.3e on history', spc1_c1);\n"
    "fprintf('build_dbase ROW SP.C1: market total hours history, %d quarters; construction C1 |log L - log N - hours| = %.1e\\n', sum(spc1_ok), spc1_c1);\n")

# ---------------------------------------------------------------- (2) the host family N -> L
REN = [  # (regex, replacement), word-bounded; ORDER matters (longer names first)
    (r'\bAU_N_TARGET_ns\b', 'AU_L_TARGET_ns'), (r'\bAU_N_TARGET\b', 'AU_L_TARGET'), (r'\bres_AU_N_MKT\b', 'res_AU_L_MKT'),
    (r'\bres_AU_N_O\b', 'res_AU_L_O'), (r'\bAU_N_MKT\b', 'AU_L_MKT'), (r'\bAU_N_O\b', 'AU_L_O'), (r'\bAU_N_tmp\b', 'AU_L_tmp'),
    (r'\bAU_N_HAT\b', 'AU_L_HAT'), (r'\bAU_DLN_N([123])\b', r'AU_DLN_L\1'), (r'\bAU_NSTAR_MKT_L\b', 'AU_LSTAR_MKT_L'),
    (r'\bres_b_nhat\b', 'res_b_lhat'), (r'\bpe_n_hat\b', 'pe_l_hat'), (r'\bpe_n_o\b', 'pe_l_o'), (r'\besat_n\b', 'esat_l'),
    (r'\bh_pac_n(?=[_\'])', 'h_pac_l'), (r'\bpac_n_component', 'pac_l_component'), (r'\bpac_n\b', 'pac_l'),
    (r'\bAU_EMP_PAC\b', 'AU_HRS_PAC'), (r'\bAU_EMP_TARGET\b', 'AU_HRS_TARGET'),
    (r'\bau_ecm_pac_n\b', 'au_ecm_pac_l'), (r'\bau_n_pac_L([123])\b', r'au_l_pac_L\1'), (r'\bau_n_dy\b', 'au_l_dy'),
    (r'\bau_n_ygap_sr\b', 'au_l_ygap_sr'), (r'\bau_n_hat_(rho|y|pop|w)\b', r'au_l_hat_\1'), (r'\bau_n_dpop_rho\b', 'au_l_dpop_rho'),
    (r'\bau_n_o_drift\b', 'au_l_o_drift'), (r'\bau_n_o_ar_L1\b', 'au_l_o_ar_L1'), (r'\bau_emp_tar_const\b', 'au_hrs_tar_const'),
    (r'\bau_emp_scale\b', 'au_hrs_scale'), (r'\bau_beta_discount_n\b', 'au_beta_discount_l')]
for rel in ('blocks/employment.mod', 'blocks/employment.m', 'blocks/employment_xcovid_nls.m'):
    s = load(rel); tot = 0
    for pat, new in REN:
        s, n = re.subn(pat, new, s); tot += n
    EDITS[rel] = s; print('apply_SP_C1: %s renamed (%d substitutions)' % (rel, tot))
rep('blocks/employment.mod', "var\nAU_L_MKT   //",
    "var\n// ⭐ ROW SP.C1 (R212, register §1.-805, PREREG_SP_C1.md): FIRMS CHOOSE TOTAL HOURS -- the PAC host is MARKET TOTAL HOURS\n"
    "// (AU_L_MKT); market heads are the residual AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP) in simulation/identities, and the cyclical hours per\n"
    "// worker is supply.mod's AU_H_GAP. The whole family was the heads host (AU_N_MKT, pac_n, AU_N_HAT, ...), renamed N -> L.\n"
    "AU_L_MKT   //")
# the hours host's speeds: native EC adopted iff |t| >= 1.96 (R89), else carried from the heads host
rep('blocks/employment.m', "set_param_value('au_ecm_pac_l', pprod('b0_n'));\n",
    "% ⭐ ROW SP.C1 v2 (R212; the SET RULE, R214/R215, register §1.-806): the hours host's speeds come from ONE fit. The native joint NLS on\n"
    "% market total hours (EC, L1, dy) is ADOPTED AS A SET iff EVERY member has |t| >= 1.96 (R89) and the EC speed is positive; otherwise the\n"
    "% heads host's whole set is CARRIED (EC b0_n PORTED, L1/dy HELD at R195's values), disclosed. A mixture of fits is never adopted (v1's\n"
    "% native EC with the held L1 oscillated, §1.-806). The conditional NLS below runs at the decided EC as a comparator only.\n"
    "ec_anchor = pprod('b0_n'); HOLD_L1 = 0.7979630648079559; HOLD_DY = 0.2313605526606332;\n"
    "nat_t = @(nm) nat_T_n(strcmp(nat_N_n, nm)); t_ec = nat_t('au_ecm_pac_l'); t_l1 = nat_t('au_l_pac_L1'); t_dy = nat_t('au_l_dy');\n"
    "set_ok = nat_ec_n > 0 && abs(t_ec) >= 1.96 && abs(t_l1) >= 1.96 && abs(t_dy) >= 1.96;\n"
    "if set_ok\n"
    "    ec_live = nat_ec_n; L1_live = nat_L1_n; dy_live = nat_dy_n; stag = sprintf('ROW SP.C1 v2 SET RULE (R214/R215): the native joint NLS on market total hours, every member |t| >= 1.96 (EC %.2f, L1 %.2f, dy %.2f)', t_ec, t_l1, t_dy);\n"
    "    ec_tag = ['ESTIMATED (' stag ')']; L1_tag = ec_tag; dy_tag = ec_tag;\n"
    "else\n"
    "    ec_live = ec_anchor; L1_live = HOLD_L1; dy_live = HOLD_DY; stag = sprintf('ROW SP.C1 v2 SET RULE: the native joint set fails (t EC %.2f, L1 %.2f, dy %.2f) -- the heads host''s set CARRIED', t_ec, t_l1, t_dy);\n"
    "    ec_tag = ['PORTED (b0_n; ' stag ')']; L1_tag = ['HELD at the heads host''s record value (R195; ' stag ')']; dy_tag = L1_tag;\n"
    "end\n"
    "set_param_value('au_ecm_pac_l', ec_live);\n")
s = load('blocks/employment.m'); i0 = s.index('HOLD_N = true; HOLD_L1 = '); i1 = s.index("port_n_host = struct(", i0); i2 = s.index('\n', i1) + 1
EDITS['blocks/employment.m'] = s[:i0] + (
    "fprintf('employment ROW SP.C1 v2: HOURS host EC %+.6f, L1 %+.6f, dy %+.6f [%s]; conditional NLS comparator L1 %+.6f (t %.2f), dy %+.6f (t %.2f); rangePAC %s..%s\\n', ec_live, L1_live, dy_live, stag, cL1, tL1, cdy, tdy, char(rangePAC(1)), char(rangePAC(end)));\n"
    "port_n_host = struct('au_ecm_pac_l', ec_live, 'au_l_pac_L1', L1_live, 'au_l_dy', dy_live);   % ROW SP.C1 v2\n") + s[i2:]
rep('blocks/employment.m', "port_ok = abs(pval('au_ecm_pac_l') - pprod('b0_n')) < 1e-12", "port_ok = abs(pval('au_ecm_pac_l') - ec_live) < 1e-12")
rep('blocks/employment.m', "fprintf(fid, '  %-24s = %+.10f   <- b0_n\\n', 'au_ecm_pac_l', pval('au_ecm_pac_l'));",
    "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_ecm_pac_l', pval('au_ecm_pac_l'), ec_tag);   % ROW SP.C1")
rep('blocks/employment.m', "the EC speed held at b0_n %.4f: au_l_pac_L1", "the EC speed held at %.4f (ROW SP.C1: the adopted value): au_l_pac_L1")
s = load('blocks/employment.m'); m = re.search(r"the EC speed held at %\.4f \(ROW SP\.C1: the adopted value\)[^\n]*?\\n', pprod\('b0_n'\)", s)
assert m, 'apply_SP_C1: the CONDITIONAL NLS report line argument'
EDITS['blocks/employment.m'] = s[:m.end() - len("pprod('b0_n')")] + 'ec_live' + s[m.end():]
for nm_, anc_ in (('au_ecm_pac_l', 'ec_anchor'), ('au_l_pac_L1', 'HOLD_L1'), ('au_l_dy', 'HOLD_DY')):
    sub('blocks/employment.m', r"anchor_test\(fid, '%s', (nat_\w+), (nat_T_n\(strcmp\(nat_N_n, '%s'\)\)), pval\('%s'\)" % (nm_, nm_, nm_),
        r"anchor_test(fid, '%s', \1, \2, %s" % (nm_, anc_))   # ROW SP.C1 v2: the anchor is the CARRIED heads value
rep('blocks/employment.m', "fprintf(fid, 'AUSPAC employment — SIMPLE kind=dd PAC target (production''s n_nm)\\n');",
    "fprintf(fid, 'AUSPAC employment — the PAC host is MARKET TOTAL HOURS (ROW SP.C1, R212); heads are the residual. Target kind=dd (production''s n_nm, carried)\\n');")

# ---------------------------------------------------------------- (3) the hours-per-worker equation
rep('blocks/supply.mod', "  AU_H_GAP = au_rho_h*AU_H_GAP(-1) + au_alpha_h_y*AU_Y_GAP(-1)\n",
    "  // ⭐ ROW SP.C1 (R212, register §1.-805): LIVE since SP.C1 -- heads = market total hours / exp(trend hours + AU_H_GAP), so this is the\n"
    "  // margin the hours host does not adjust. ESTIMATED in supply.m on the CONTEMPORANEOUS gap (was the reference's hand-calibrated\n"
    "  // 0.70/0.50 on the lagged gap, rejected at t -8.8, §1.-803). The \"leaf\" text above is history.\n"
    "  AU_H_GAP = au_rho_h*AU_H_GAP(-1) + au_alpha_h_y*AU_Y_GAP\n")
rep('blocks/supply.m', "assert(lworst < 1e-12, 'supply: M6 STAGE 3 labour port failed, worst |diff| %.3e on %s', ...\n       lworst, lworstname);\n",
    "assert(lworst < 1e-12, 'supply: M6 STAGE 3 labour port failed, worst |diff| %.3e on %s', ...\n       lworst, lworstname);\n"
    "% ⭐ ROW SP.C1 (R212, register §1.-805, PREREG_SP_C1.md §1.2): the hours-per-worker equation ESTIMATED on the dd history by OLS,\n"
    "% H = c + (rho - lambda)*H(-1) + a*Y_GAP, ex-2020Q1-2021Q4 (one dummy per quarter, row LB1's device); lambda stays ported (0.10: H_STAR\n"
    "% is zero on history, so lambda is not identified -- disclosed). R89: a is adopted iff |t| >= 1.96; otherwise STOP (0.50 is rejected).\n"
    "spc1_H = dbase.AU_H_GAP.data; spc1_Y = dbase.AU_Y_GAP.data; spc1_q = dbase.dates.strings; spc1_q = spc1_q(:);\n"
    "spc1_cov = ismember(spc1_q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});\n"
    "spc1_t = (2:numel(spc1_H))'; spc1_X = [ones(numel(spc1_t),1), spc1_H(spc1_t-1), spc1_Y(spc1_t)];\n"
    "spc1_i = find(spc1_cov(spc1_t)); spc1_D = zeros(numel(spc1_t), numel(spc1_i)); for k = 1:numel(spc1_i), spc1_D(spc1_i(k), k) = 1; end\n"
    "spc1_Z = [spc1_X spc1_D]; spc1_y = spc1_H(spc1_t); spc1_k = all(isfinite([spc1_y spc1_Z]), 2); spc1_Z = spc1_Z(spc1_k, :); spc1_y = spc1_y(spc1_k);\n"
    "spc1_b = spc1_Z \\ spc1_y; spc1_e = spc1_y - spc1_Z*spc1_b; spc1_s2 = (spc1_e'*spc1_e)/(numel(spc1_y) - size(spc1_Z,2)); spc1_se = sqrt(diag(spc1_s2*inv(spc1_Z'*spc1_Z)));\n"
    "spc1_a = spc1_b(3); spc1_ta = spc1_a/spc1_se(3); spc1_r = spc1_b(2); spc1_tr = spc1_r/spc1_se(2);\n"
    "assert(abs(spc1_ta) >= 1.96 && spc1_a > 0, ['supply ROW SP.C1: the hours-per-worker slope on the output gap is %+.4f (t %.2f): not adoptable under R89. ' ...\n"
    "       'STOP for the principal (PREREG_SP_C1.md §1.2) -- the reference''s 0.50 is rejected (t -8.8) and must not return.'], spc1_a, spc1_ta);\n"
    "assignp('au_alpha_h_y', spc1_a); assignp('au_rho_h', spc1_r + pval('au_lambda_h'));\n"
    "fprintf('supply ROW SP.C1: hours per worker ESTIMATED ex-2020Q1-2021Q4: a %+.4f (t %.2f; t vs the retired 0.50 %+.2f), H(-1) %+.4f (t %.2f) -> au_rho_h %.4f (lambda %.2f ported), T %d\\n', ...\n"
    "        spc1_a, spc1_ta, (spc1_a - 0.5)/spc1_se(3), spc1_r, spc1_tr, pval('au_rho_h'), pval('au_lambda_h'), numel(spc1_y));\n")
rep('blocks/supply.m', "for nm = fn_l'\n    fprintf(fid, '  %-24s = %+.10f\\n', nm{1}, pval(nm{1}));\nend\n",
    "for nm = fn_l'\n    if any(strcmp(nm{1}, {'au_rho_h','au_alpha_h_y'})), continue, end   % ROW SP.C1: estimated, printed below with their tags\n"
    "    fprintf(fid, '  %-24s = %+.10f\\n', nm{1}, pval(nm{1}));\nend\n"
    "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.C1, R89: OLS on the dd history ex-2020Q1-2021Q4, t %.2f; t vs the retired 0.50 %+.2f)\\n', 'au_alpha_h_y', pval('au_alpha_h_y'), spc1_ta, (spc1_a - 0.5)/spc1_se(3));\n"
    "fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED (ROW SP.C1: the H(-1) coefficient %+.4f, t %.2f, plus the ported lambda %.2f)\\n', 'au_rho_h', pval('au_rho_h'), spc1_r, spc1_tr, pval('au_lambda_h'));\n")
rep('blocks/supply.m', "fprintf(fid, '  worst |auspac - production| over the seven = %.3e\\n', lworst);",
    "fprintf(fid, '  worst |auspac - production| over the seven = %.3e  (before ROW SP.C1 re-estimated au_rho_h / au_alpha_h_y)\\n', lworst);")

# ---------------------------------------------------------------- (4) identities: heads the residual; total hours; GDP per hour
rep('simulation/identities/model.inc', "[name='AU_N', type='longrun']\nAU_N = AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG;",
    "[name='AU_N_MKT']\nAU_N_MKT = AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP);   // ROW SP.C1 (R212, register §1.-805): MARKET HEADS ARE THE RESIDUAL of the hours host and the cyclical hours per worker\n\n"
    "[name='AU_HRS_TR_L']\nAU_HRS_TR_L = AU_LSUP_L - AU_NSUP_L;   // ROW SP.C1: trend log hours per worker (the CES's own trend)\n\n"
    "[name='AU_LSTAR_MKT_L', type='longrun']\nAU_LSTAR_MKT_L = AU_NSTAR_MKT_L + AU_HRS_TR_L;   // ROW SP.C1: trend market hours, the hours host's O-target driver\n\n"
    "[name='AU_L_TOT']\nAU_L_TOT = AU_N*exp(AU_HRS_TR_L + AU_H_GAP);   // ROW SP.C1: total hours worked, all sectors (aggregate hours per worker)\n\n"
    "[name='AU_YPH_L']\nAU_YPH_L = log(AU_YER) - log(AU_L_TOT);   // ROW SP.C1: GDP per hour worked (log)\n\n"
    "[name='AU_N', type='longrun']\nAU_N = AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG;")
rep('simulation/identities/endogenous.inc', "\tAU_NSTAR_MKT_L\n",
    "\tAU_NSTAR_MKT_L\n\tAU_N_MKT\t// ROW SP.C1: the residual of the hours host\n\tAU_HRS_TR_L\n\tAU_LSTAR_MKT_L\n\tAU_L_TOT\n\tAU_YPH_L\n")

# ---------------------------------------------------------------- (5) the live target legs: the full cyclical requirement
rep('model/apply_live_n_target.m', "anc  = 'AU_YHAT_NM(-1)*au_n_hat_y';", "anc  = 'AU_YHAT_NM(-1)*au_l_hat_y';   % ROW SP.C1: the hours host's hat")
rep('model/apply_live_n_target.m', "    live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)+au_n_rw*AU_RW_L(-1))';",
    "    live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_l_hat_y+au_n_rw*AU_RW_L(-1))';   % ROW SP.C1 (R212): the HOURS target carries the FULL cyclical requirement (theta_h left with ROW DH3's heads target)")
sub('model/apply_live_n_target.m', r"\bau_n_hat_y\b", 'au_l_hat_y', 3)
sub('model/apply_live_n_target.m', r"\bau_n_hat_rho\b", 'au_l_hat_rho', 2)
rep('model/apply_live_n_target.m', "if any(strcmp(legs, {'ygap', 'ygap_rw'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it",
    "if any(strcmp(legs, {'ygap'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it (ROW SP.C1: ygap_rw no longer does)")

# ---------------------------------------------------------------- (6) the R0 / pilot name lists, the scenario outputs
for rel, pairs in {
    'pe_eval_names.m': [(r"'pe_n_o', 'pe_n_hat', 'AU_N_TARGET'", "'pe_l_o', 'pe_l_hat', 'AU_L_TARGET'")],
    'gates/pilot_gate.m': [(r"dbase\{'res_AU_N_MKT'\}", "dbase{'res_AU_L_MKT'}"), (r"'AU_N', true; 'AU_N_O', false;", "'AU_N', true; 'AU_L_O', false;"),
                           (r"'employment',  'h_pac_n',           'AU_N_O',       \{\{'component2','AU_N_HAT','au_n_hat_w'\}\}",
                            "'employment',  'h_pac_l',           'AU_L_O',       {{'component2','AU_L_HAT','au_l_hat_w'}}")],
    'parity/auspac_baseline.m': [(r"\bres_AU_N_MKT\b", 'res_AU_L_MKT'), (r"\bres_AU_N_O\b", 'res_AU_L_O'), (r"\bAU_N_TARGET\b", 'AU_L_TARGET'),
                                 (r"dbase_full\{'AU_N_MKT'\}", "dbase_full{'AU_L_MKT'}"), (r"'AU_N_MKT', Dn", "'AU_L_MKT', Dn"), (r"\{'AU_N_O', 'AU_L_TARGET'\}", "{'AU_L_O', 'AU_L_TARGET'}")],
    'parity/tot_parking.m': [(r"'res_AU_N_MKT'", "'res_AU_L_MKT'")],
    'probes/unconditional_close.m': [(r"\^AU_N_HAT\$", "^AU_L_HAT$")],
}.items():
    for pat, new in pairs: sub(rel, pat, new)
rep('scenario/scenario_run.m', "      'participation_gap_pct', @(a, b) 100*(a.AU_LFP_GAP(rs).data - b.AU_LFP_GAP(rs).data); ...\n",
    "      'participation_gap_pct', @(a, b) 100*(a.AU_LFP_GAP(rs).data - b.AU_LFP_GAP(rs).data); ...\n"
    "      'total_hours_pct', @(a, b) 100*(log(a.AU_L_TOT(rs).data) - log(b.AU_L_TOT(rs).data)); ...   % ROW SP.C1 (R212)\n"
    "      'gdp_per_hour_pct', @(a, b) 100*(a.AU_YPH_L(rs).data - b.AU_YPH_L(rs).data); ...           % ROW SP.C1 (R212)\n")

if DRY:
    print('apply_SP_C1: DRY -- all anchors found once; %d files would change: %s' % (len(EDITS), ', '.join(sorted(EDITS)))); sys.exit(0)
for rel, s in EDITS.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_C1: edited', root / rel)
