#!/usr/bin/env python3
"""apply_IG3.py -- ROW IG3 (register 1.-545): the resource / non-resource export split and the supply buffers as inventory investment.
Spec: ROW_IG3_SPEC.md beside this file. Every anchor asserted ONCE; refuses a tree that already carries the sentinel (register 1.-522).
Usage: python3 apply_IG3.py [--root <AUSPAC repo root>]   (never with stderr suppressed)."""
import os, re, sys

root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
if '--root' in sys.argv: root = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
DD = os.path.join(root, 'auspac')
SENT = 'ROW IG3 (register 1.-545)'


def edit(rel, pairs, sent=True):
    p = os.path.join(DD, rel); s = open(p, encoding='utf-8').read()
    assert SENT not in s, '%s already carries IG3 -- refusing to re-apply' % rel
    for old, new in pairs:
        n = s.count(old)
        assert n == 1, '%s: anchor found %d times (expected 1): %r' % (rel, n, old[:100])
        s = s.replace(old, new)
    assert (not sent) or SENT in s, '%s: the edit did not carry the sentinel' % rel
    open(p, 'w', encoding='utf-8').write(s); print('apply_IG3: edited', rel)


# ================================================================ 1. exports.mod -- the split
ex = open(os.path.join(DD, 'blocks', 'exports.mod'), encoding='utf-8').read()
assert SENT not in ex, 'exports.mod already carries IG3'
def block(tag):   # an equation block: the run of comment lines directly above the tag, the tag, the equation (to the terminating ';')
    i = ex.index("  [name='%s']" % tag); j = ex.index(';', i) + 1
    k = i
    while True:
        b = ex.rfind('\n', 0, k - 1)
        if ex[b + 1:k].lstrip().startswith('//'): k = b + 1
        else: break
    return ex[k:j]
KEEP = '\n\n'.join('  ' + block(t).lstrip() for t in ('AU_IB', 'AU_QM_GAP', 'AU_XDD'))
m0 = ex.index('model;\n'); m1 = ex.index('\nend;', m0)
MODEL = """model;

  // ⭐⭐⭐ ROW IG3 (register 1.-545; research/blocks/industry/dd_form_industry_gdpe_module_2026-09-23/ROW_IG3_SPEC.md): THE EXPORT SPLIT. With ONE aggregate host every
  // export move carried one IO content and one loading, so no capacity loading could both deliver a permanent mining-capacity rise and keep exports
  // homogeneous (measured, register 1.-544). Resource exports (ABS BOP goods, items 1400+1450+1500 -- the IO bridge's xres) and non-resource exports
  // (total less resources) now have their own equations, and AU_X is their SUM. SUPERSEDED: the aggregate host, its resource leg and its XDD crowd-out.

  // Perceived law of the NON-RESOURCE export target -- STANDALONE-ONLY (balances the AU_X_NR_tmp/rename pair; NOT cherrypicked).
  [name='AU_X_NR_O']
  diff(AU_X_NR_O) = au_x_o_drift + au_x_o_ar_L1*diff(AU_X_NR_O(-1)) + res_AU_X_NR_O;

""" + KEEP + """

  // ---- THE NON-RESOURCE HOST: production's export ECM (:2967) re-expressed for AU_X_NR. The speeds are production's, as before. Every leg that
  // was AGGREGATE-weighted (it moved log AU_X by the non-resource share times its elasticity) is divided by (1 - au_w_x_res) -- the VISIBLE
  // re-expression, parameters unchanged -- because resource exports no longer respond to it directly. au_x_qm_sr and the XDD crowd-out leave:
  // the first now reaches exports through the resource target's actual mining output, the second through its domestic-use netting.
  [name='AU_EXP_ECM']
  diff(log(AU_X_NR)) = au_g_x/100
  + au_ecm_pac_x*AU_X_NR_GAP(-1)
  + au_x_pac_L1*(diff(log(AU_X_NR(-1))) - au_g_x/100)
  + (au_x_us*AU_YHAT_US/100 + au_x_fx*AU_S_GAP/100 + au_x_ag_val*AU_X_AG_USE)/(1 - au_w_x_res)
  + res_AU_X_NR;

  [name='AU_X_NR_GAP']
  AU_X_NR_GAP = AU_X_NR_O - log(AU_X_NR);

  // production's ln_x_eq (:2960) WITHOUT its mining-capacity leg, for AU_X_NR. au_x_wdr_eff = au_x_nr_leff = 1 - w_x_res by construction, so the
  // two legs carry unit elasticity once divided -- the non-resource slice's own elasticities, now written on its own level. The OLS constant is the
  // only estimated object, as before.
  [name='AU_EXP_TARGET', rename='AU_X_NR_tmp->AU_X_NR_O']
  AU_X_NR_tmp = au_exp_tar_const + (au_x_wdr_eff*AU_WDR_L + au_x_nr_leff*(AU_ELS_L - AU_QM_TREND) + au_gamma_x*AU_RER_PQ_GAP)/(1 - au_w_x_res) + res_AU_X_NR_O;

  // ---- THE RESOURCE HOST: a plain growth-neutral ECM (PEER-A's xmin). The target's growth enters with weights summing to one, so the gap closes on
  // ANY smooth target path; au_xres_a (impact pass-through) and au_ecm_xres (speed) are ESTIMATED in exports.m (OLS, no constant).
  [name='AU_X_RES_ECM']
  diff(log(AU_X_RES)) = diff(AU_X_RES_O(-1)) + au_xres_a*(diff(AU_X_RES_O) - diff(AU_X_RES_O(-1))) + au_ecm_xres*AU_X_RES_GAP(-1) + res_AU_X_RES;

  [name='AU_X_RES_GAP']
  AU_X_RES_GAP = AU_X_RES_O - log(AU_X_RES);

  // THE RESOURCE TARGET IS THE IO IDENTITY, NOT A LOADING: mining output net of its IO use at home and in non-resource exports, divided by the
  // resource content. Homogeneous by construction; a permanent capacity rise is delivered in full; domestic absorption crowds resource exports out
  // one-for-one (production's xdd_absm made exact). AU_XR_M is exogenous: its history is the smoothed exact ratio, its projection the exact launch
  // ratio (auspac_baseline.m), so target = actual at launch. ⛔ NO rebase add-factor may sit on this target: it would be a permanent buffer flow.
  [name='AU_X_RES_O']
  AU_X_RES_O = log((AU_Q_M - AU_XR_M*AU_MN_DOM)/(au_mn_xres_c*AU_XR_M));

  [name='AU_MN_DOM']
  AU_MN_DOM = au_mnio_c*AU_HH_COR + au_mnio_ibx*AU_IB + au_mnio_ih*AU_IH + au_mnio_gc*AU_G + au_mnio_gi*AU_IG + au_mnio_xnr*AU_X_NR;

  [name='AU_X_SUM']
  AU_X = AU_X_RES + AU_X_NR;

  // the COMPOSITE target and gap, kept for their one reader (AU_TB_GAP, financial.mod) and for phase_attribution's host table.
  [name='AU_X_O']
  AU_X_O = log(exp(AU_X_RES_O) + exp(AU_X_NR_O));

  [name='AU_X_GAP']
  AU_X_GAP = AU_X_O - log(AU_X);

  // ---- THE SUPPLY BUFFERS (P-7's last clause): a supply sector's output not taken by its IO content of actual final demand is INVENTORY
  // investment, read by AU_IV_L (supply.mod). Long run: AU_X_RES -> its target, so AU_BUF_M -> 0 exactly -- the buffer is the ECM lag only.
  // Farm exports stay inside AU_X_NR at the average non-resource content (disclosed, ROW_IG3_SPEC.md stated limits).
  [name='AU_BUF_M']
  AU_BUF_M = AU_Q_M - AU_XR_M*(AU_MN_DOM + au_mn_xres_c*AU_X_RES);

  [name='AU_BUF_AG']
  AU_BUF_AG = AU_Q_AG - AU_XR_AG*(au_agio_c*AU_HH_COR + au_agio_ibx*AU_IB + au_agio_ih*AU_IH + au_agio_gc*AU_G + au_agio_gi*AU_IG + au_agio_xnr*AU_X_NR + au_agio_xres*AU_X_RES);
"""
ex = ex[:m0] + MODEL + ex[m1:]
assert ex.count('\nAU_X_tmp\n') == 1, 'exports.mod: the AU_X_tmp var line'
ex = ex.replace('\nAU_X_tmp\n', '\nAU_X_RES   // ROW IG3 (register 1.-545): the split\nAU_X_NR\nAU_X_RES_O\nAU_X_NR_O\nAU_X_NR_tmp\nAU_X_RES_GAP\nAU_X_NR_GAP\nAU_MN_DOM\nAU_BUF_M\nAU_BUF_AG\n')
for old, new in (('res_AU_X\nres_AU_X_O\n;', 'res_AU_X_NR\nres_AU_X_NR_O\nres_AU_X_RES\n'
                  'AU_Q_M   // ROW IG3: mining output (identities), foreign read\nAU_Q_AG   // ROW IG3: farm output (identities), foreign read\n'
                  'AU_HH_COR\nAU_IG\nAU_XR_M   // ROW IG3: the mining IO ratio, exogenous\nAU_XR_AG   // ROW IG3: the farm IO ratio, exogenous\n;'),
                 ('au_g_g\n;', 'au_g_g\nau_mn_xres_c   // ROW IG3: resource exports\' mining content, the SAME number supply.mod carries (exports.m asserts it)\n'
                  'au_mnio_c\nau_mnio_ibx\nau_mnio_ih\nau_mnio_gc\nau_mnio_gi\nau_mnio_xnr\nau_agio_c\nau_agio_ibx\nau_agio_ih\nau_agio_gc\nau_agio_gi\nau_agio_xnr\nau_agio_xres\n'
                  'au_xres_a\nau_ecm_xres\n;'),
                 ('au_g_g        = 0.75;', 'au_g_g        = 0.75;\n// ROW IG3 (register 1.-545): placeholders; exports.m SETS every one (READ from io_content_weights(), or ESTIMATED)\n'
                  'au_mn_xres_c = 0.735062;\nau_mnio_c = 0; au_mnio_ibx = 0; au_mnio_ih = 0; au_mnio_gc = 0; au_mnio_gi = 0; au_mnio_xnr = 0;\n'
                  'au_agio_c = 0; au_agio_ibx = 0; au_agio_ih = 0; au_agio_gc = 0; au_agio_gi = 0; au_agio_xnr = 0; au_agio_xres = 0;\n'
                  'au_xres_a = 0.5; au_ecm_xres = 0.2;')):
    assert ex.count(old) == 1, 'exports.mod anchor %r' % old[:40]; ex = ex.replace(old, new)
assert SENT in ex
open(os.path.join(DD, 'blocks', 'exports.mod'), 'w', encoding='utf-8').write(ex); print('apply_IG3: rewrote blocks/exports.mod model section')

# ================================================================ 2. exports.m -- histories, READ weights, the resource-host OLS, cherrypick
edit('blocks/exports.m', [
    ("dbase.AU_X_tmp = log(dbase.AU_X);   % the O-target block is written in logs\n",
     "dbase.AU_X_NR_tmp = log(dbase.AU_X_NR);   % ROW IG3 (register 1.-545): the NON-RESOURCE O-target, written in logs\n"),
    ("ok       = find(isfinite(dbase.AU_X.data) & isfinite(dbase.AU_WDR_L.data) ...",
     "ok       = find(isfinite(dbase.AU_X_NR.data) & isfinite(dbase.AU_WDR_L.data) ..."),
    ("assert(count(x1_code, 'AU_X_O(-1) - log(AU_X(-1))') == 0, ...\n    'exports STEP L1 (C3): the ECM still carries the INLINE error-correction difference.');\n"
     "assert(count(x1_code, 'au_ecm_pac_x*AU_X_GAP(-1)') == 1, ...\n    'exports STEP L1 (C3): the ECM does not read au_ecm_pac_x*AU_X_GAP(-1) exactly once.');\n",
     "assert(count(x1_code, 'AU_X_NR_O(-1) - log(AU_X_NR(-1))') == 0, ...\n    'exports STEP L1 (C3): the ECM still carries the INLINE error-correction difference.');\n"
     "assert(count(x1_code, 'au_ecm_pac_x*AU_X_NR_GAP(-1)') == 1, ...   % ROW IG3: the host is the NON-RESOURCE one\n    'exports STEP L1 (C3): the ECM does not read au_ecm_pac_x*AU_X_NR_GAP(-1) exactly once.');\n"
     "% ⭐ ROW IG3 (register 1.-545): the IO contents are READ from io_content_weights() (the ONE definition build_dbase.m also uses; pilot WALL 14),\n"
     "% and resource exports' mining content is production's mn_xres_c -- the SAME number supply.mod carries, asserted equal to the bridge.\n"
     "iw3 = io_content_weights();\n"
     "for f3 = {'c','ibx','ih','gc','gi','xnr'}, set_param_value(['au_mnio_' f3{1}], iw3.mn.(f3{1})); set_param_value(['au_agio_' f3{1}], iw3.ag.(f3{1})); end\n"
     "set_param_value('au_agio_xres', iw3.ag.xres); set_param_value('au_mn_xres_c', pprod('mn_xres_c'));\n"
     "assert(abs(pval('au_mn_xres_c') - iw3.mn.xres) < 1e-6, 'exports ROW IG3: production mn_xres_c %.6f differs from the bridge mn_xres %.6f', pval('au_mn_xres_c'), iw3.mn.xres);\n"),
    ("dbase = dyn_ols(dbase, {'AU_EXP_TARGET', 'AU_X_O'}, {'AU_EXP_TARGET'}, {}, ...",
     "dbase = dyn_ols(dbase, {'AU_EXP_TARGET', 'AU_X_NR_O'}, {'AU_EXP_TARGET'}, {}, ..."),
    ("dyn_ols(dbase, {}, {'AU_X_O'}, {}, {{'au_x_o_drift', 'au_x_o_ar_L1'}}, rangeOLS);",
     "dyn_ols(dbase, {}, {'AU_X_NR_O'}, {}, {{'au_x_o_drift', 'au_x_o_ar_L1'}}, rangeOLS);"),
    ("x1_gap  = dbase.AU_X_O.data - log(dbase.AU_X.data);\ndbase.AU_X_GAP = dseries(x1_gap, dbase.dates(1), 'AU_X_GAP');",
     "% ROW IG3: the NON-RESOURCE gap (the host's own), the RESOURCE gap, and the composite target and gap their readers keep.\n"
     "x1_gap  = dbase.AU_X_NR_O.data - log(dbase.AU_X_NR.data);\ndbase.AU_X_NR_GAP = dseries(x1_gap, dbase.dates(1), 'AU_X_NR_GAP');\n"
     "dbase.AU_X_RES_GAP = dseries(dbase.AU_X_RES_O.data - log(dbase.AU_X_RES.data), dbase.dates(1), 'AU_X_RES_GAP');\n"
     "dbase.AU_X_O   = dseries(log(exp(dbase.AU_X_RES_O.data) + exp(dbase.AU_X_NR_O.data)), dbase.dates(1), 'AU_X_O');\n"
     "dbase.AU_X_GAP = dseries(dbase.AU_X_O.data - log(dbase.AU_X.data), dbase.dates(1), 'AU_X_GAP');\n"
     "% ---- ⭐ ROW IG3: THE RESOURCE HOST's TWO SPEEDS, ESTIMATED (the coefficient policy: estimate speeds). Explicit OLS, NO constant: the target's\n"
     "% growth enters with weights summing to one (growth neutrality), so the regression is  dlog X_RES - dO(-1) = a*(dO - dO(-1)) + ecm*GAP(-1) + e.\n"
     "% ⛔ SPEC P2: a in (0, 1] and ecm > 0, each |t| > 2, or the row STOPS -- calibrating either is the principal's call.\n"
     "r3o = dbase.AU_X_RES_O.data; r3x = log(dbase.AU_X_RES.data); r3g = dbase.AU_X_RES_GAP.data;\n"
     "r3do = [NaN; diff(r3o)]; r3dx = [NaN; diff(r3x)];\n"
     "r3y = r3dx - [NaN; r3do(1:end-1)]; r3X = [r3do - [NaN; r3do(1:end-1)], [NaN; r3g(1:end-1)]];\n"
     "r3ds = cellstr(char(dbase.dates)); r3i1 = find(strcmp(r3ds, char(rangeOLS(1)))); r3i2 = find(strcmp(r3ds, char(rangeOLS(end))));\nassert(isscalar(r3i1) && isscalar(r3i2), 'exports ROW IG3: the OLS range is not inside dbase');\nr3in = false(dbase.nobs, 1); r3in(r3i1:r3i2) = true;\n"
     "r3k = r3in & isfinite(r3y) & all(isfinite(r3X), 2);\n"
     "r3b = r3X(r3k,:) \\ r3y(r3k); r3e = r3y(r3k) - r3X(r3k,:)*r3b; r3s2 = (r3e'*r3e)/(sum(r3k) - 2); r3t = r3b ./ sqrt(diag(r3s2*inv(r3X(r3k,:)'*r3X(r3k,:))));\n"
     "fprintf('ROW IG3 resource host: a = %.4f (t %.2f), ecm = %.4f (t %.2f), %d obs, R2 %.3f\\n', r3b(1), r3t(1), r3b(2), r3t(2), sum(r3k), 1 - var(r3e)/var(r3y(r3k)));\n"
     "assert(r3b(1) > 0 && r3b(1) <= 1 && abs(r3t(1)) > 2 && r3b(2) > 0 && abs(r3t(2)) > 2, ...\n"
     "    'exports ROW IG3 (SPEC P2): the resource host is not identified (a %.4f t %.2f, ecm %.4f t %.2f) -- STOP, the principal decides', r3b(1), r3t(1), r3b(2), r3t(2));\n"
     "set_param_value('au_xres_a', r3b(1)); set_param_value('au_ecm_xres', r3b(2));\n"
     "dbase.res_AU_X_RES = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_RES');"),
    ("dbase.res_AU_X = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X');",
     "dbase.res_AU_X_NR = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_X_NR');"),
    ("fprintf(fid, '\\nEXPORTS BLOCK: PORTED\\n');",
     "fprintf(fid, '\\nROW IG3 (register 1.-545): THE SPLIT. resource host ESTIMATED: au_xres_a = %+.6f (t %.2f), au_ecm_xres = %+.6f (t %.2f), %d obs; READ: au_mn_xres_c %.6f, au_mnio_* and au_agio_* from io_content_weights()\\n', ...\n"
     "        r3b(1), r3t(1), r3b(2), r3t(2), sum(r3k), pval('au_mn_xres_c'));\n"
     "fprintf(fid, '\\nEXPORTS BLOCK: PORTED\\n');"),
    ("    {'AU_EXP_ECM', 'AU_EXP_TARGET', 'AU_X_GAP', 'AU_IB', 'AU_QM_GAP', 'AU_XDD'}, false);",
     "    {'AU_EXP_ECM', 'AU_EXP_TARGET', 'AU_X_NR_GAP', 'AU_X_RES_ECM', 'AU_X_RES_GAP', 'AU_X_RES_O', 'AU_MN_DOM', 'AU_X_SUM', 'AU_X_O', 'AU_X_GAP', ...   % ROW IG3 (register 1.-545): RULE 15, every name in the same edit\n"
     "     'AU_BUF_M', 'AU_BUF_AG', 'AU_IB', 'AU_QM_GAP', 'AU_XDD'}, false);"),
])

# ================================================================ 3. build_dbase.m -- the histories
BD = """% ⭐⭐⭐ ROW IG3 (register 1.-545; ROW_IG3_SPEC.md): RESOURCE / NON-RESOURCE EXPORTS AND THE SUPPLY BUFFERS, ON HISTORY.
% AU_X_RES = ABS BOP goods credits, chain volume, items 1400 + 1450 + 1500 (metal ores and minerals, coal, other mineral fuels -- the IO bridge's
% xres: MINING PRODUCTS; processed metals 1550 are manufacturing VA and stay out), read RAW from data/abs_bop_goods_exports_cvm_2026q2.csv (the ABS
% data API, fetched 2026-09-23; the older abs_bop_goods_exports_cvm.csv ends 2025Q4 and has since been revised). AU_X_NR = AU_X - AU_X_RES.
% The IO ratios: EXACT = sector output / its IO content of actual final demand; the HISTORY carries it smoothed (centred 8-quarter mean) so the
% resource host's gap is estimable -- with the exact ratio its target would equal the data. The buffers then follow from their own law, and
% AU_IV_L carries them, so AU_REST_DEM (netted by AU_IV_L below) keeps WALL 2 exact.
BG3  = readtable(fullfile(root, '..', '..', 'data', 'abs_bop_goods_exports_cvm_2026q2.csv'), 'TextType', 'string', 'Delimiter', ',');
bk3  = @(s) str2double(extractBefore(s, 5))*4 + str2double(extractAfter(s, 6)) - 1;   % '2026-Q1' -> the qkey of 2026Q1
xr3  = zeros(numel(mk), 1);
for it3 = [1400 1450 1500]
    r3 = BG3.DATA_ITEM == it3 & ~ismissing(BG3.OBS_VALUE);
    assert(sum(r3) > 100, 'build_dbase ROW IG3: BOP item %d has only %d observations', it3, sum(r3));
    xr3 = xr3 + align_on(bk3(BG3.TIME_PERIOD(r3)), BG3.OBS_VALUE(r3), mk);
end
AU_X_RES = xr3 / M_PER_BN;                          % $m -> $bn, NaN wherever any of the three items is missing
AU_X_NR  = AU_X - AU_X_RES;
SP3  = readtable(fullfile(root, '..', '..', 'data', 'sector_va_panel.csv'), 'TextType', 'string');
sk3  = qkey(datetime(SP3.date, 'InputFormat', 'yyyy-MM-dd'));
QM3  = align_on(sk3, SP3.q_mining, mk) / M_PER_BN; QA3 = align_on(sk3, SP3.q_ag, mk) / M_PER_BN;   % the SAME columns build_sector_layer.m reads
IW3  = io_content_weights();
AU_MN_DOM = IW3.mn.c*AU_HH_COR + IW3.mn.ibx*AU_IB + IW3.mn.ih*AU_IH + IW3.mn.gc*AU_G + IW3.mn.gi*AU_IG + IW3.mn.xnr*AU_X_NR;
AGC3      = IW3.ag.c*AU_HH_COR + IW3.ag.ibx*AU_IB + IW3.ag.ih*AU_IH + IW3.ag.gc*AU_G + IW3.ag.gi*AU_IG + IW3.ag.xnr*AU_X_NR + IW3.ag.xres*AU_X_RES;
XRMe3 = QM3 ./ (AU_MN_DOM + IW3.mn.xres*AU_X_RES); XRAe3 = QA3 ./ AGC3;
AU_XR_M  = movmean(XRMe3, [4 3], 'omitnan', 'Endpoints', 'shrink'); AU_XR_M(~isfinite(XRMe3)) = NaN;
AU_XR_AG = movmean(XRAe3, [4 3], 'omitnan', 'Endpoints', 'shrink'); AU_XR_AG(~isfinite(XRAe3)) = NaN;
AU_BUF_M  = QM3 - AU_XR_M .* (AU_MN_DOM + IW3.mn.xres*AU_X_RES);
AU_BUF_AG = QA3 - AU_XR_AG .* AGC3;
AU_X_RES_O = log((QM3 - AU_XR_M .* AU_MN_DOM) ./ (IW3.mn.xres*AU_XR_M));
ok3 = isfinite(AU_BUF_M) & isfinite(AU_BUF_AG);
fprintf(['build_dbase ROW IG3: X_RES %.2f of X %.2f $bn at the last quarter (share %.3f); exact mining IO ratio at launch %.5f (smoothed %.5f); ' ...
         'buffers on history: mining sd %.3f, farm sd %.3f $bn (%d obs); resource-target gap sd %.4f\\n'], AU_X_RES(find(ok3,1,'last')), AU_X(find(ok3,1,'last')), ...
        AU_X_RES(find(ok3,1,'last'))/AU_X(find(ok3,1,'last')), XRMe3(find(ok3,1,'last')), AU_XR_M(find(ok3,1,'last')), std(AU_BUF_M(ok3)), std(AU_BUF_AG(ok3)), sum(ok3), ...
        std(AU_X_RES_O(ok3) - log(AU_X_RES(ok3))));
AU_IV_L     = fin(AU_IV_GAP) .* exp(AU_YSTAR_L) + fin(AU_BUF_M) + fin(AU_BUF_AG);   % ROW IG3: the buffers are inventory investment
"""
edit('data/build_dbase.m', [
    ("AU_IV_L     = fin(AU_IV_GAP) .* exp(AU_YSTAR_L);\n", BD),
    ("'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M', 'AU_IV_L', 'AU_YHAT_DOM', 'AU_YHAT_NM', 'AU_EPS_Q'};",
     "'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M', 'AU_IV_L', 'AU_YHAT_DOM', 'AU_YHAT_NM', 'AU_EPS_Q', ...\n"
     "         'AU_X_RES', 'AU_X_NR', 'AU_MN_DOM', 'AU_XR_M', 'AU_XR_AG', 'AU_BUF_M', 'AU_BUF_AG', 'AU_X_RES_O'};   % ROW IG3 (register 1.-545)"),
    ("AU_IV_STOCK AU_IV_GAP AU_IV_AG AU_IV_M AU_IV_L AU_YHAT_DOM AU_YHAT_NM AU_EPS_Q], q1, names);",
     "AU_IV_STOCK AU_IV_GAP AU_IV_AG AU_IV_M AU_IV_L AU_YHAT_DOM AU_YHAT_NM AU_EPS_Q ...\n"
     "                 AU_X_RES AU_X_NR AU_MN_DOM AU_XR_M AU_XR_AG AU_BUF_M AU_BUF_AG AU_X_RES_O], q1, names);   % ROW IG3 (register 1.-545)"),
])

# ================================================================ 4. supply.mod -- the buffers reach AU_IV_L
edit('blocks/supply.mod', [
    ("  [name='AU_IV_L']\n  AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L);\n",
     "  // ROW IG3 (register 1.-545): the MINING and FARM buffers (exports.mod) are inventory investment -- output not taken by its IO content of actual\n"
     "  // final demand. Long run the mining buffer is the resource-export ECM's lag only.\n"
     "  [name='AU_IV_L']\n  AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M + AU_BUF_AG;\n"),
    ("AU_QM_TREND   // ROW N1.10c: the mining trend (exogenous), foreign read -- the use identity's labour leg de-trends against it\n",
     "AU_QM_TREND   // ROW N1.10c: the mining trend (exogenous), foreign read -- the use identity's labour leg de-trends against it\n"
     "AU_BUF_M AU_BUF_AG   // ROW IG3 (register 1.-545): the supply buffers (exports.mod), foreign reads\n"),
])

# ================================================================ 5. auspac_baseline.m -- rebase, hosts, the ratios' projection
edit('parity/auspac_baseline.m', [
    ("dbase{'res_AU_X'}      = [];", "dbase{'res_AU_X_NR'}   = [];   % ROW IG3 (register 1.-545): the split's two host residuals\ndbase{'res_AU_X_RES'}  = [];"),
    ("          'res_AU_X_O',    'AU_X',     'AU_X_O',         'T','',''; ...",
     "          'res_AU_X_NR_O', 'AU_X_NR',  'AU_X_NR_O',      'T','',''; ...   % ROW IG3: NON-RESOURCE only -- the resource target must carry NO add-factor"),
    ("        hosts = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X', ...",
     "        hosts = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X_NR','res_AU_X_RES', ..."),
    ("jsd = find(strcmp(exon, 'AU_SD'), 1);\n",
     "% ⭐ ROW IG3 (register 1.-545): the IO ratios' PROJECTION is the EXACT launch ratio (the history carries it smoothed), so the resource target\n"
     "% equals resource exports at launch and both buffers are 0 there. READ through io_content_weights(), the one definition build_dbase.m uses.\n"
     "jxm = find(strcmp(exon, 'AU_XR_M'), 1); jxa = find(strcmp(exon, 'AU_XR_AG'), 1);\n"
     "if ~isempty(jxm)\n"
     "    iw3 = io_content_weights(); L3 = @(v) dbase_full{v}(last).data;\n"
     "    dom3 = iw3.mn.c*L3('AU_HH_COR') + iw3.mn.ibx*L3('AU_IB') + iw3.mn.ih*L3('AU_IH') + iw3.mn.gc*L3('AU_G') + iw3.mn.gi*L3('AU_IG') + iw3.mn.xnr*L3('AU_X_NR');\n"
     "    agc3 = iw3.ag.c*L3('AU_HH_COR') + iw3.ag.ibx*L3('AU_IB') + iw3.ag.ih*L3('AU_IH') + iw3.ag.gc*L3('AU_G') + iw3.ag.gi*L3('AU_IG') + iw3.ag.xnr*L3('AU_X_NR') + iw3.ag.xres*L3('AU_X_RES');\n"
     "    xm3 = L3('AU_Q_M')/(dom3 + iw3.mn.xres*L3('AU_X_RES')); xa3 = L3('AU_Q_AG')/agc3;\n"
     "    assert(isfinite(xm3) && isfinite(xa3) && xm3 > 0 && xa3 > 0, 'auspac_baseline ROW IG3: no finite launch IO ratio');\n"
     "    X0(:, jxm) = xm3; X0(:, jxa) = xa3;\n"
     "    fprintf('auspac_baseline ROW IG3: the IO ratios held at their EXACT launch values: mining %.6f, farm %.6f\\n', xm3, xa3);\n"
     "end\n"
     "jsd = find(strcmp(exon, 'AU_SD'), 1);\n"),
])

# ================================================================ 6. pilot_gate.m
edit('gates/pilot_gate.m', [
    ("dbase{'res_AU_X'}      = [];", "dbase{'res_AU_X_NR'}   = [];   % ROW IG3 (register 1.-545)\ndbase{'res_AU_X_RES'}  = [];"),
    ("           'AU_Q_NM', true; 'AU_YHAT_NM_DEM', false};\n",
     "           'AU_Q_NM', true; 'AU_YHAT_NM_DEM', false; ...\n"
     "           ... % ROW IG3 (register 1.-545): the export split's two levels and the inventory flow that now carries the supply buffers\n"
     "           'AU_X_RES', true; 'AU_X_NR', true; 'AU_IV_L', false};\n"),
])

# ================================================================ 7. the world-demand shock's base, and one diagnostic LR arm
edit('parity/shock_base_of.m', [
    ("    dXO = s1.AU_X_O(rs).data(end) - s0.AU_X_O(rs).data(end);\n    dQC = s1.AU_QNM_CYC(rs).data(end) - s0.AU_QNM_CYC(rs).data(end);\n",
     "    % ⭐ ROW IG3 (register 1.-545): world demand now reaches ONLY the NON-RESOURCE target, where its loading is au_x_wdr_eff/(1 - au_w_x_res);\n"
     "    % the RER leg sits beside it at the same division. The composite AU_X_O is not linear in them, so it is not read here.\n"
     "    dXO = s1.AU_X_NR_O(rs).data(end) - s0.AU_X_NR_O(rs).data(end);\n"),
    ("    b = (dXO - pval('au_w_x_res')*dQC - pval('au_gamma_x')*dCP) / pval('au_x_wdr_eff');",
     "    b = (dXO*(1 - pval('au_w_x_res')) - pval('au_gamma_x')*dCP) / pval('au_x_wdr_eff');"),
])
edit('probes/lr_probe.m', [
    ("    A = addA(A, 'diag_pop_xo', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L','res_AU_X_O'}, 'level', 0.01, NaN, ...",
     "    A = addA(A, 'diag_pop_xo', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L','res_AU_X_NR_O'}, 'level', 0.01, NaN, ...   % ROW IG3 (register 1.-545): the non-resource target"),
])
edit('parity/tot_parking.m', [
    ("    hostn  = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X', ...",
     "    hostn  = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X_NR','res_AU_X_RES', ...   % ROW IG3 (register 1.-545)"),
])
print('apply_IG3: DONE')
