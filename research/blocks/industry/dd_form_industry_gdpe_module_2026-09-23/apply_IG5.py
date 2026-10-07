#!/usr/bin/env python3
"""apply_IG5.py -- ROW IG5 (ROW_IG5_SPEC.md; the principal's rulings §1.-551): industry employment, N = sum of N_i.
  IG5-D   sector employment HISTORIES from ABS Labour Account SHARES applied to the LFS AU_N (auspac/emp_division_shares.m, one source);
          the leaves' add-factors AU_NADJ_* become time-varying on history (they carry the care-economy and farm trends), held at launch;
          the sector shares READ from those histories over the launch window (were production's typed 0.02 / 0.31 / 0.026).
  HOST    MARKET employment AU_N_MKT is the PAC host (the ported speeds kept); its O-target is labour-supply-consistent market employment
          AU_NSTAR_MKT_L = log(exp(AU_NSTAR_L) - AU_N_M - AU_N_NMK - AU_N_AG); AU_N = AU_N_MKT + sum of heads is an identity.
          The host's residual is res_AU_N_MKT (build_joint_mce splices PE_MCE_<host> before res_<host>).
  LEGS    au_n_mkt_w = 1 (the host IS market employment), the aggregate-gap object kept (T0-b: the market gap moved the monetary cell to
          2.1x the band's far edge and lost the farm Okun sign).
  U-GAP   exact: AU_U_GAP = 100*(-AU_N_LEVEL + phi*AU_LFP_GAP); au_nsec, au_nmkt_share and AU_N_LEVEL_AGG RETIRED.
  READERS every live reader of a renamed or retired name (lesson 3).
Anchors asserted ONCE; a sentinel refuses a second run. Never run with stderr suppressed.
"""
import pathlib, sys

REPO = pathlib.Path(__file__).resolve().parents[2]
R = REPO / 'auspac'
SENT = 'ROW IG5 (register 1.-553)'


def edit(path, pairs, sentinel=True):
    p = path if isinstance(path, pathlib.Path) else R / path
    t = p.read_text()
    if sentinel and SENT in t:
        sys.exit(f'apply_IG5: {p} already carries the sentinel -- refusing to run twice')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1:
            sys.exit(f'apply_IG5: {p}: anchor for {what} found {n} times')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_IG5: edited {p.relative_to(REPO)}')


# ---------------------------------------------------------------- data/build_dbase.m (IG5-D histories)
edit('data/build_dbase.m', [
    ("\ndbase.save(fullfile(root, 'dbase'), 'mat');\n",
     f"\n% {SENT} IG5-D: SECTOR EMPLOYMENT HISTORIES FROM ABS DATA. The Labour Account's division SHARES (emp_division_shares.m, the one source)\n"
     "% applied to the LFS AU_N -- levels are never mixed. Market employment is the data remainder, and AU_NSTAR_MKT_L is labour-supply-consistent\n"
     "% market employment, the market host's O-target driver: trend employment at the NAIRU less what the output-driven sectors employ.\n"
     "addpath(fileparts(root)); es = emp_division_shares(dbase.dates(1), dbase.nobs); nall = dbase.AU_N.data;\n"
     "nm_ = es.m.*nall; nk_ = es.nmk.*nall; na_ = es.ag.*nall;\n"
     "dbase.AU_N_M = dseries(nm_, dbase.dates(1), 'AU_N_M'); dbase.AU_N_NMK = dseries(nk_, dbase.dates(1), 'AU_N_NMK'); dbase.AU_N_AG = dseries(na_, dbase.dates(1), 'AU_N_AG');\n"
     "dbase.AU_N_MKT = dseries(nall - nm_ - nk_ - na_, dbase.dates(1), 'AU_N_MKT');\n"
     "dbase.AU_NSTAR_MKT_L = dseries(log(exp(dbase.AU_NSTAR_L.data) - nm_ - nk_ - na_), dbase.dates(1), 'AU_NSTAR_MKT_L');\n"
     "assert(all(dbase.AU_N_MKT.data(isfinite(nall)) > 0), 'build_dbase IG5-D: market employment is not positive somewhere');\n"
     "iE = find(isfinite(nall), 1, 'last');\n"
     "fprintf('build_dbase IG5-D at %s: employment shares (ABS Labour Account) mining %.4f | non-market %.4f | farm %.4f | market %.4f\\n', char(dbase.dates(iE)), es.m(iE), es.nmk(iE), es.ag(iE), es.mkt(iE));\n"
     "\ndbase.save(fullfile(root, 'dbase'), 'mat');\n", 'the dbase save'),
])

# ---------------------------------------------------------------- data/build_sector_layer.m (leaves from the data heads)
edit('data/build_sector_layer.m', [
    ("sh = struct('M', pprod('share_n_m'), 'NMK', pprod('share_n_nmk'), 'AG', pprod('share_n_ag')); shmkt = pprod('share_n_nm') - sh.NMK - sh.AG;\n",
     f"% {SENT} IG5-D: the heads are ABS DATA (build_dbase); the shares are the SUPPLY block's compiled values (read from its parameter file, one\n"
     "% source); each leaf's HISTORY is the level its head implies, and its add-factor AU_NADJ_* is TIME-VARYING on history (it carries the\n"
     "% care-economy and farm trends the Leontief leg does not), held at its launch value on the projection (exogenous levels are held).\n"
     "% The SHARES: the launch-window (last 12 finite quarters) mean of each head's share of AU_N -- DATA, generated into the identities block's\n"
     "% parameter files below (TP): no supply-block equation reads them since the composite retired (lesson: a parameter lives where its READER is).\n"
     "lw = @(v) mean(v(find(isfinite(v), 12, 'last')));\n"
     "sh = struct('M', lw(g('AU_N_M')./g('AU_N')), 'NMK', lw(g('AU_N_NMK')./g('AU_N')), 'AG', lw(g('AU_N_AG')./g('AU_N')));\n"
     "assert(all(isfinite([sh.M sh.NMK sh.AG])) && numel([sh.M sh.NMK sh.AG]) == 3, 'build_sector_layer IG5-D: a sector share is not a finite scalar');\n",
     'the shares line'),
    ("fl = fieldnames(raw); LEAF = struct(); nsum = zeros(n, 1);\n", "fl = fieldnames(raw); LEAF = struct();\n", 'the LEAF init'),
    ("    adj = -mean(x(okx(end-11:end))); LEAF.(fl{k}) = x + adj;\n"
     "    dbase.(['AU_NADJ_' fl{k}])  = dseries(adj*ones(n, 1), d0, ['AU_NADJ_' fl{k}]);\n"
     "    dbase.(['AU_NLEAF_' fl{k}]) = dseries(LEAF.(fl{k}), d0, ['AU_NLEAF_' fl{k}]);\n"
     "    ni = sh.(fl{k})*exp(nst + LEAF.(fl{k})); dbase.(['AU_N_' fl{k}]) = dseries(ni, d0, ['AU_N_' fl{k}]); nsum = nsum + ni;\n",
     "    LEAF.(fl{k}) = log(g(['AU_N_' fl{k}])/sh.(fl{k})) - nst;   % the head identity AU_N_i = share*exp(NSTAR + LEAF) holds on history EXACTLY\n"
     "    adj = LEAF.(fl{k}) - x; fa = find(isfinite(adj), 1); adj(1:fa-1) = adj(fa);   % time-varying on history; the first finite value backwards\n"
     "    dbase.(['AU_NADJ_' fl{k}])  = dseries(adj, d0, ['AU_NADJ_' fl{k}]);\n"
     "    dbase.(['AU_NLEAF_' fl{k}]) = dseries(LEAF.(fl{k}), d0, ['AU_NLEAF_' fl{k}]);\n", 'the leaf loop body'),
    ("nmkt = g('AU_N') - nsum; dbase.AU_N_MKT = dseries(nmkt, d0, 'AU_N_MKT');\n"
     "agg = shmkt*g('AU_N_LEVEL') + sh.NMK*LEAF.NMK + sh.M*LEAF.M + sh.AG*LEAF.AG; dbase.AU_N_LEVEL_AGG = dseries(agg, d0, 'AU_N_LEVEL_AGG');\n"
     "iN = find(isfinite(nmkt) & isfinite(agg), 1, 'last');\n"
     "fprintf('build_sector_layer M3/M4 at %s: employment (m)  mining %.3f | non-market %.3f | farm %.3f | market (residual) %.3f | total %.3f ; gap: host %+.5f, four-sector composite %+.5f\\n', ...\n"
     "        char(dbase.dates(iN)), dbase.AU_N_M.data(iN), dbase.AU_N_NMK.data(iN), dbase.AU_N_AG.data(iN), nmkt(iN), dbase.AU_N.data(iN), dbase.AU_N_LEVEL.data(iN), agg(iN));\n"
     "assert(all(nmkt(isfinite(nmkt)) > 0), 'build_sector_layer M3: residual market employment is not positive somewhere');\n",
     "nmkt = g('AU_N_MKT'); iN = find(isfinite(nmkt), 1, 'last');   % ROW IG5: market employment is DATA (build_dbase); the composite AU_N_LEVEL_AGG is RETIRED\n"
     "sum5 = nmkt + g('AU_N_M') + g('AU_N_NMK') + g('AU_N_AG') - g('AU_N'); k5 = isfinite(sum5); assert(max(abs(sum5(k5))) < 1e-12, 'build_sector_layer IG5: the four heads do not add to AU_N on history');\n"
     "fprintf('build_sector_layer IG5 at %s: employment (m)  mining %.3f | non-market %.3f | farm %.3f | market %.3f | total %.3f (ABS shares)\\n', ...\n"
     "        char(dbase.dates(iN)), dbase.AU_N_M.data(iN), dbase.AU_N_NMK.data(iN), dbase.AU_N_AG.data(iN), nmkt(iN), dbase.AU_N.data(iN));\n",
     'the market residual and composite'),
    ("TP = [TP; {'au_od_rent', bw('dw_c')/bw('s_crent_val')}];\n",
     "TP = [TP; {'au_od_rent', bw('dw_c')/bw('s_crent_val')}];\n"
     "TP = [TP; {'au_share_n_m', sh.M; 'au_share_n_nmk', sh.NMK; 'au_share_n_ag', sh.AG}];   % ROW IG5-D (register 1.-553): ABS DATA shares, READ here, one source\n", 'the TP shares'),
])

# ---------------------------------------------------------------- simulation/identities (AU_N the identity sum; AU_NSTAR_MKT_L)
edit('simulation/identities/model.inc', [
    ("[name='AU_N_MKT', type='longrun']\nAU_N_MKT = AU_N - AU_N_M - AU_N_NMK - AU_N_AG;   // MARKET employment is the RESIDUAL of the aggregate the auspac's one host determines: adding-up is exact\n",
     f"[name='AU_N', type='longrun']\nAU_N = AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG;   // {SENT}: total employment is the SUM of the industries' (P-1): market from its PAC host, the three others from their output-driven leaves\n\n"
     f"[name='AU_NSTAR_MKT_L', type='longrun']\nAU_NSTAR_MKT_L = log(exp(AU_NSTAR_L) - AU_N_M - AU_N_NMK - AU_N_AG);   // {SENT}: labour-supply-consistent MARKET employment (trend employment at the NAIRU less what the output-driven sectors employ) -- the market host's O-target driver, read at a lag\n",
     'the AU_N_MKT residual identity'),
    ("AU_COE_MKT = AU_W*AU_N_MKT;   // the four add to AU_W*AU_N exactly, because market employment is the residual",
     "AU_COE_MKT = AU_W*AU_N_MKT;   // the four add to AU_W*AU_N exactly, because AU_N is their sum (ROW IG5)", 'the COE_MKT comment'),
])
ENDO = R / 'simulation/identities/endogenous.inc'
et = ENDO.read_text()
assert et.count('\tAU_N_MKT\n') == 1, 'identities endogenous: AU_N_MKT line'
ENDO.write_text(et.replace('\tAU_N_MKT\n', '\tAU_N\n\tAU_NSTAR_MKT_L\n'))
print('apply_IG5: edited auspac/simulation/identities/endogenous.inc')

# ---------------------------------------------------------------- blocks/employment.mod (the market host)
edit('blocks/employment.mod', [
    ('\nAU_N\n', f'\nAU_N_MKT   // {SENT}: the PAC host is MARKET employment; AU_N is the identity sum (simulation/identities)\n', 'var AU_N'),
    ('\nAU_NSTAR_L\n', '\nAU_NSTAR_MKT_L   // ROW IG5: labour-supply-consistent market employment (simulation/identities), the O-target driver\n', 'varexo AU_NSTAR_L'),
    ('\nres_AU_N\n', '\nres_AU_N_MKT\n', 'varexo res_AU_N'),
    ('  AU_DLN_N1 = diff(log(AU_N(-1)));\n', '  AU_DLN_N1 = diff(log(AU_N_MKT(-1)));\n', 'AU_DLN_N1'),
    ('  diff(log(AU_N)) = au_ecm_pac_n*(AU_N_TARGET(-1) - log(AU_N(-1)))\n  + au_n_pac_L1*diff(log(AU_N(-1)))\n',
     f'  // {SENT}: the host is MARKET employment. Production\'s ported speeds are kept (its host is non-mining employment, 98 % of the\n'
     '  // total; the auspac\'s market host is 65 %): DISCLOSED. The native NLS fit on the market series is reported beside the port.\n'
     '  diff(log(AU_N_MKT)) = au_ecm_pac_n*(AU_N_TARGET(-1) - log(AU_N_MKT(-1)))\n  + au_n_pac_L1*diff(log(AU_N_MKT(-1)))\n', 'the host'),
    ('  + res_AU_N;\n', '  + res_AU_N_MKT;\n', 'the host residual'),
    ('  AU_N_tmp = au_emp_tar_const + au_emp_scale*AU_NSTAR_L(-1) + res_AU_N_O;\n',
     '  AU_N_tmp = au_emp_tar_const + au_emp_scale*AU_NSTAR_MKT_L(-1) + res_AU_N_O;   // ROW IG5: labour-supply-consistent MARKET employment\n', 'the O-target'),
])

# ---------------------------------------------------------------- blocks/employment.m
edit('blocks/employment.m', [
    ("dbase.AU_N_tmp = log(dbase.AU_N);   % the O-target block is written in logs\n",
     f"dbase.AU_N_tmp = log(dbase.AU_N_MKT);   % the O-target block is written in logs. {SENT}: the host is MARKET employment (ABS shares, build_dbase)\n", 'AU_N_tmp'),
    ("dln_n = [NaN; diff(log(dbase.AU_N.data))];\n", "dln_n = [NaN; diff(log(dbase.AU_N_MKT.data))];   % ROW IG5: the market host's own growth lags\n", 'dln_n'),
    ("ok       = find(isfinite(dbase.AU_N.data) & isfinite(dbase.AU_YER.data) ...\n              & isfinite(dbase.AU_Y_GAP.data) & isfinite(dbase.AU_NSTAR_L.data) ...\n",
     "ok       = find(isfinite(dbase.AU_N_MKT.data) & isfinite(dbase.AU_YER.data) ...\n              & isfinite(dbase.AU_Y_GAP.data) & isfinite(dbase.AU_NSTAR_MKT_L.data) ...\n", 'the ok mask'),
    ("emp_rhs = dbase.AU_NSTAR_L(rangeOLS-1).data;\n", "emp_rhs = dbase.AU_NSTAR_MKT_L(rangeOLS-1).data;   % ROW IG5\n", 'emp_rhs'),
    ("dbase.res_AU_N = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_N');\n",
     "dbase.res_AU_N_MKT = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_N_MKT');   % ROW IG5\n", 'res_AU_N'),
])

# ---------------------------------------------------------------- blocks/supply.mod / supply.m (the composite retired; data shares)
edit('blocks/supply.mod', [
    ('AU_NLEAF_M AU_NLEAF_NMK AU_NLEAF_AG AU_N_LEVEL_AGG\n', f'AU_NLEAF_M AU_NLEAF_NMK AU_NLEAF_AG   // {SENT}: AU_N_LEVEL_AGG RETIRED -- the u-gap reads the exact sum\n', 'var AU_N_LEVEL_AGG'),
    ('au_share_n_m au_share_n_nmk au_share_n_ag au_nmkt_share au_n_q_m au_n_q_nmk au_n_q_ag au_a3_nem au_nsec\n',
     'au_n_q_m au_n_q_nmk au_n_q_ag au_a3_nem   // ROW IG5: au_nmkt_share and au_nsec RETIRED; the sector shares moved to simulation/identities (ABS data, build_sector_layer.m)\n', 'the M3/M4 parameters'),
    ('au_share_n_m = 0.02; au_share_n_nmk = 0.31; au_share_n_ag = 0.026; au_nmkt_share = 0.644; ',
     '', 'the placeholder values'),
    ('  [name=\'AU_N_LEVEL_AGG\']\n  AU_N_LEVEL_AGG = au_nmkt_share*AU_N_LEVEL + au_share_n_nmk*AU_NLEAF_NMK + au_share_n_m*AU_NLEAF_M + au_share_n_ag*AU_NLEAF_AG;\n', '', 'the composite equation'),
    ('  AU_U_GAP = 100*( -((1 - au_nsec)*AU_N_LEVEL + au_nsec*AU_N_LEVEL_AGG) + au_phi_lfp*AU_LFP_GAP ) + res_AU_U_GAP;\n',
     f'  // {SENT}: the EXACT u-gap -- AU_N is the sum of the industries\' employment, so its gap needs no composite (the composite counted the\n'
     '  // host\'s gap at 0.644 on top of target legs already scaled by 0.644, §1.-550 F1). Law = history: build_dbase builds this exact form.\n'
     '  AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ) + res_AU_U_GAP;\n', 'the u-gap'),
])
t = (R / 'blocks/supply.mod').read_text()
import re
m = re.search(r"\nau_nsec = 1;[^\n]*\n", t)
assert m and t.count('\nau_nsec = 1;') == 1, 'supply.mod: au_nsec assignment'
(R / 'blocks/supply.mod').write_text(t.replace(m.group(0), '\n'))
print('apply_IG5: removed the au_nsec assignment from supply.mod')

edit('blocks/supply.m', [
    ("for ph34 = {'AU_N_LEVEL_AGG',0; 'AU_NLEAF_M',0;", f"for ph34 = {{'AU_NLEAF_M',0;", 'the placeholders'),
    ("m34 = struct('au_share_n_m', pprod('share_n_m'), 'au_share_n_nmk', pprod('share_n_nmk'), 'au_share_n_ag', pprod('share_n_ag'), ...\n"
     "             'au_nmkt_share', pprod('share_n_nm') - pprod('share_n_nmk') - pprod('share_n_ag'), ...\n"
     "             'au_n_q_m', pprod('n_q_m'), 'au_n_q_nmk', pprod('n_q_nmk'), 'au_n_q_ag', pprod('n_q_ag'), 'au_a3_nem', pprod('a3_nem'));\n",
     "m34 = struct('au_n_q_m', pprod('n_q_m'), 'au_n_q_nmk', pprod('n_q_nmk'), 'au_n_q_ag', pprod('n_q_ag'), 'au_a3_nem', pprod('a3_nem'));\n", 'm34'),
    ("assert(abs(m34.au_nmkt_share + m34.au_share_n_nmk + m34.au_share_n_m + m34.au_share_n_ag - 1) < 1e-12, 'supply M3/M4: production''s four employment weights no longer sum to 1');\n",
     "", 'the four-weights assert'),
    ("fprintf(fid, '  %-24s = %+.10f   <- production share_n_nm - share_n_nmk - share_n_ag   (DERIVED, STAGE M4: the market weight of the four-sector employment gap, au_pac.mod:2196)\\n', 'au_nmkt_share', pval('au_nmkt_share'));\n",
     "fprintf(fid, '  au_share_n_m / _nmk / _ag MOVED (ROW IG5): ABS Labour Account shares, generated into simulation/identities by build_sector_layer.m\\n');\n", 'the nmkt_share report line'),
    ("for r34 = {'au_share_n_m','share_n_m'; 'au_share_n_nmk','share_n_nmk'; 'au_share_n_ag','share_n_ag'; 'au_n_q_m','n_q_m';",
     "for r34 = {'au_n_q_m','n_q_m';", 'the ported-constants report'),
    ("fprintf(fid, '  %-24s = %+.10f   (IMPOSED, STAGE M4: the auspac''s VISIBLE SWITCH -- 0 = the host''s gap alone, 1 = production''s four-sector composite)\\n', 'au_nsec', pval('au_nsec'));\n",
     "fprintf(fid, '  au_nsec / au_nmkt_share / AU_N_LEVEL_AGG RETIRED (ROW IG5): the u-gap reads the exact sum of the industries'' employment\\n');\n", 'the au_nsec report line'),
    ("     'AU_NLEAF_M', 'AU_NLEAF_NMK', 'AU_NLEAF_AG', 'AU_N_LEVEL_AGG', ...\n", "     'AU_NLEAF_M', 'AU_NLEAF_NMK', 'AU_NLEAF_AG', ...   % ROW IG5: AU_N_LEVEL_AGG RETIRED\n", 'the cherrypick list'),
])

# ---------------------------------------------------------------- model/apply_live_n_target.m (au_n_mkt_w = 1; the false header)
alt = R / 'model/apply_live_n_target.m'
t = alt.read_text()
old_h = "% ⛔ NOT CALLED BY ANY BUILDER SINCE 2026-09-16: row 12.7 was KILLED on L97B (register §1.-450).\n"
assert t.count(old_h) == 1, 'apply_live_n_target header'
t = t.replace(old_h, "% ⛔ [superseded 2026-09-23, ROW IG5: this header said 'NOT CALLED BY ANY BUILDER SINCE 2026-09-16' -- FALSE since ROW N1.12:\n"
              "%   build_joint.m and build_joint_pf.m BOTH call it, with legs = AUSPAC_NLEG]. Row 12.7 was KILLED on L97B (register §1.-450).\n")
n0 = t.count("au_n_mkt_w = %.16g;   // share_n_nm - share_n_nmk - share_n_ag, READ: ")
assert n0 == 3, f'apply_live_n_target: au_n_mkt_w assignments {n0}'
t = t.replace("au_n_mkt_w = %.16g;   // share_n_nm - share_n_nmk - share_n_ag, READ: production''s n_hat drives the MARKET employment clone only",
              "au_n_mkt_w = %.16g;   // ROW IG5: IMPOSED 1 -- the host IS market employment (production''s clone weight share_n_nm - share_n_nmk - share_n_ag retired)")
assert t.count("n_mkt_w = pprod('share_n_nm') - pprod('share_n_nmk') - pprod('share_n_ag');") == 1
t = t.replace("n_mkt_w = pprod('share_n_nm') - pprod('share_n_nmk') - pprod('share_n_ag');",
              f"n_mkt_w = 1;   % {SENT}: the host IS market employment, so its target's live legs carry weight 1 (was production's market clone weight)")
t = t.replace("assert(n_mkt_w > 0 && n_mkt_w < 1, ...", "assert(n_mkt_w > 0 && n_mkt_w <= 1, ...")
alt.write_text(t)
print('apply_IG5: edited auspac/model/apply_live_n_target.m')

# ---------------------------------------------------------------- the readers of res_AU_N / the host name
for rel, pairs in [
    ('parity/auspac_baseline.m', [("dbase{'res_AU_N'}      = [];", "dbase{'res_AU_N_MKT'}  = [];   % ROW IG5: the market host's residual"),
                                ("'res_AU_M','res_AU_G','res_AU_N','res_AU_PQ_NM','res_AU_W', ...", "'res_AU_M','res_AU_G','res_AU_N_MKT','res_AU_PQ_NM','res_AU_W', ...")]),
    ('gates/pilot_gate.m', [("dbase{'res_AU_N'}      = [];", "dbase{'res_AU_N_MKT'}  = [];   % ROW IG5")]),
    ('parity/tot_parking.m', [("'res_AU_M','res_AU_G','res_AU_N','res_AU_PQ_NM','res_AU_W'};", "'res_AU_M','res_AU_G','res_AU_N_MKT','res_AU_PQ_NM','res_AU_W'};   % ROW IG5")]),
    ('probes/res_window_probe.m', [("'res_AU_M','res_AU_G','res_AU_N','res_AU_PQ_NM','res_AU_W'};", "'res_AU_M','res_AU_G','res_AU_N_MKT','res_AU_PQ_NM','res_AU_W'};   % ROW IG5")]),
    ('probes/pf_price_host_rate_probe.m', [("kN   = find(strcmp(S.binfo.hosts, 'AU_N'), 1);", "kN   = find(strcmp(S.binfo.hosts, 'AU_N_MKT'), 1);   % ROW IG5: the employment host is MARKET employment")]),
]:
    edit(rel, [(o, n, o[:40]) for o, n in pairs], sentinel=False)
for rel in ['probes/pf_hosts_loo_probe.m', 'probes/pf_price_host_rate_probe.m', 'probes/baseline_residual_probe.m']:
    p = R / rel
    t = p.read_text()
    k = t.count("'res_AU_N'")
    assert k >= 1, f'{rel}: no res_AU_N'
    p.write_text(t.replace("'res_AU_N'", "'res_AU_N_MKT'"))
    print(f'apply_IG5: {rel}: {k} res_AU_N -> res_AU_N_MKT')

edit('gates/pf_gates_auspac.m', [
    ("iNN = find(strcmp(M_.endo_names, 'AU_N'), 1);\n", "iNN = find(strcmp(M_.endo_names, 'AU_N_MKT'), 1);   % ROW IG5: the employment HOST is market employment (AU_N is their identity sum)\n", 'iNN'),
    ("iPEN = find(strcmp(M_.endo_names, 'PE_MCE_AU_N'), 1);", "iPEN = find(strcmp(M_.endo_names, 'PE_MCE_AU_N_MKT'), 1);   % ROW IG5", 'iPEN'),
    ("if ~isempty(iPEN), w6(end+1,:) = {'PE_MCE_AU_N', dev(iPEN)}; end", "if ~isempty(iPEN), w6(end+1,:) = {'PE_MCE_AU_N_MKT', dev(iPEN)}; end", 'w6 PE row'),
], sentinel=False)

edit('parity/phase_attribution.m', [
    ("    nsec = pval('au_nsec'); wmk = (1 - nsec) + nsec*pval('au_nmkt_share');\n    dlf = zeros(size(du));\n"
     "    for lf = {'M','NMK','AG'}\n        dlf = dlf + pval(['au_share_n_' lower(lf{1})]) * (s1.(['AU_NLEAF_' lf{1}])(rs).data - s0.(['AU_NLEAF_' lf{1}])(rs).data);\n    end\n"
     "    a   = -100 * wmk * (dn - dns);\n    c   = -100 * nsec * dlf;\n",
     "    % ROW IG5 (register 1.-553): the composite is RETIRED -- AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ), AU_N the sum of the\n"
     "    % industries' employment. The sector leaves reach it THROUGH AU_N, so the leaf term is zero by construction and kept as a visible row.\n"
     "    a   = -100 * (dn - dns);\n    c   = zeros(size(du));\n", 'the M4 decomposition'),
    ("    eqtxt = ['AU_U_GAP = 100*( -((1-nsec)*AU_N_LEVEL + nsec*AU_N_LEVEL_AGG) + au_phi_lfp*AU_LFP_GAP )   (au_pac.mod:2684 with the M4 composite)' ...",
     "    eqtxt = ['AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ), AU_N = sum of the industries (au_pac.mod:2684; ROW IG5 retired the M4 composite)' ...", 'eqtxt'),
    ("    tab = {'-100*w*AU_N_LEVEL      [employment gap, host]',  a(q), a(q)/du(q), 'AU_N'\n           '-100*nsec*sum share_i*AU_NLEAF_i [sector leaves]', c(q), c(q)/du(q), 'AU_NLEAF'\n",
     "    tab = {'-100*AU_N_LEVEL        [employment gap, the sum]',  a(q), a(q)/du(q), 'AU_N'\n           '(sector leaves reach it through AU_N)', c(q), c(q)/du(q), 'AU_NLEAF'\n", 'tab'),
], sentinel=False)

edit('probes/sector_layer_probe.m', [("'AU_N_LEVEL','AU_N_LEVE", "'AU_N_LEVEL','AU_NSTAR_MKT_L','AU_N_LEVE", 'LATE list')], sentinel=False)
t = (R / 'probes/sector_layer_probe.m').read_text()
t = t.replace(",'AU_NSTAR_MKT_L','AU_N_LEVEL_AGG'", ",'AU_NSTAR_MKT_L'")
(R / 'probes/sector_layer_probe.m').write_text(t)

edit('aux/check_belief_fidelity.py', [("    ('n_nm',   'AU_N',      'employment',          DORMANT, 'REGIME=0 runs kappa_pac_n, au_pac.mod:2250'),",
                                       "    ('n_nm',   'AU_N_MKT',  'employment',          DORMANT, 'REGIME=0 runs kappa_pac_n, au_pac.mod:2250; ROW IG5: the auspac host is MARKET employment'),", 'the Check B host row')],
     sentinel=False)
print('apply_IG5: done')

# ---------------------------------------------------------------- the coverage map (Check C): ln_n_level is exact now
cm = R / 'aux/coverage_map_pin.txt'
L = cm.read_text().split('\n')
hit = [k for k, x in enumerate(L) if x.startswith('ln_n_level | AU_N_LEVEL_AGG | PARTIAL |')]
assert len(hit) == 1, 'coverage map: ln_n_level row'
L[hit[0]] = ("ln_n_level | AU_N_LEVEL | DDFORM | au_pac.mod:2196, the four-sector employment gap. ⭐ ROW IG5 (register §1.-553, 2026-09-23): EXACT -- "
             "AU_N is the SUM of the industries' employment (market from its PAC host, mining/non-market/farm from their output-driven leaves, "
             "ABS Labour Account shares on history), so its gap AU_N_LEVEL IS the four-sector gap and needs no composite; AU_N_LEVEL_AGG and au_nsec RETIRED. "
             "DDFORM: production weights a market CLONE's gap at share_n_nm - share_n_nmk - share_n_ag and adds the leaves (au_pac.mod:2196); the auspac's "
             "hosts are the industries themselves. [superseded 2026-09-23, ROW IG5] PARTIAL on AU_N_LEVEL_AGG (the M4 composite, §1.-512).")
cm.write_text('\n'.join(L))
print('apply_IG5: edited auspac/aux/coverage_map_pin.txt')
print('apply_IG5: complete')
