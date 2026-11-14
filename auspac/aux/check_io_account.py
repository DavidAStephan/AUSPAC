#!/usr/bin/env python3
"""check_io_account.py -- CHECK IOA, the exact market account (ROW IOC1, R397, register §1.-1101).
READS auspac/probes/io_account_dump.csv (auspac/probes/io_account_probe.m via auspac/run_sector_probe.sh), the compiled parameters and data/io_bridge_coefficients.csv;
RUNS NOTHING. AU_Q_NM is the level residual of GDP(E) (P-8). This guard proves what that residual IS, shock by shock, instead of leaving it a plug:
    Q_NM = sum_k m_k F_k - Z + IV_net + FARM - DWC - NMK_RENT + REST
  the market column m_k = 1 - rT tl_k - rM mn_k - rN n_k - od(k=rent) - iota_k - alpha_k, every row the MODEL's OWN (TLS, mining, non-market, rent), imports and farm at their
  bridge contents scaled to launch. Z = M - sum iota_k F_k (imports away from their input-output content: relative prices, the estimated lag, the index weights).
  IV_net = inventories less the mining buffer, the farm inventories and the in-transit harvest stock's change, less their tax; IVF = the exogenous farm inventories (ROW FS3, R414); IVS = AU_IV_AGS, the change in the
  in-transit farm stock (ROW CO7, register entry of the CO7 landing). FARM = farm's content of demand less farm output. DWC = dwelling output less the rent it is delivered through.
  S0  the dump is COMPLETE and on the LIVE model (md5), the compiled object is fresh -- otherwise NOT MEASURED, never a pass
  S1  the account closes on every arm at every quarter, the ratios taken from the NO-SHOCK path only: a row that a shock moves off its launch ratio fails here (wall 1e-8 $bn)
  S2  every market column coefficient lies in (0, 1)
  S3  the identities the account reads are textually the same in R0, MCE and HY, so the R0 proof covers the forward regimes
  S4  negative control: a 1 % error planted in one non-market coefficient must fail S1
  S5  ROW IOC2: no arm moves the nominal discrepancy SHARE from the no-shock path (wall 1e-10, a fraction of nominal GDP); the market margin takes the timing gap and is printed
  S6  ROW CO7: the calibrated au_ags_cx (the farm VA per $ of farm exports the in-transit stock nets off the harvest) equals this account's own farm export content alpha_xag = xiA*ag_xag*basis_xag,
      computed from the dump's LAUNCH row (base, quarter 0: the last history observation the simulation starts from, ROW AF1.a), to 1e-6 relative (CO7 spec 3.4). The build COMPUTES the
      constant from the same quarter of the history (apply_review_rows.m); it is read here from the live .mod, so a stale one fails instead of standing. A dump with no quarter-0 row is an S6 finding.
      The quarter-0 row is removed from the arms before the account runs, so S1-S5 never see it
STATED LIMITS: Z and IV_net are NOT an error term, they are behaviour with no input-output column; the table prints their size per shock and walls nothing on it. FARM and DWC stay
because farm output is not delivered to its uses one for one (the farm's content of demand differs from farm output by the harvest not yet shipped, which ROW CO7 books in IVS) and the dwelling cycle has no use leg. S1 is an accounting proof: it cannot see a wrong coefficient that is wrong on every path."""
import collections, csv, hashlib, json, math, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); REPO = os.path.dirname(ROOT)
DUMP = os.path.join(ROOT, 'probes', 'io_account_dump.csv'); MOD = os.path.join(ROOT, 'model', 'consumption_joint.mod')
WALL = 1e-8; CX_REL = 1e-6      # CX_REL: CO7 spec 3.4 (S6, relative); WALL: IOC1
def legs(x):
    return {'cnr': x['AU_HH_COR'] - x['AU_C_RENT_K'], 'crent': x['AU_C_RENT_K'], 'ibnm': (x['AU_IB'] - x['AU_IB_M']) if 'AU_IB' in x else x['AU_IB_NM'], 'ibm': x['AU_IB_M'], 'ih': x['AU_IH'], 'g': x['AU_G'], 'gi': x['AU_IG'], 'xnr': x['AU_X_NR'], 'xres': x['AU_X_RES'], 'xag': x['AU_X_AG']}   # ROW FS3 (R414): AU_X_NR is the non-farm slice
def account(D, p, c, L0=None):   # L0: the launch row (ROW AF1.a), only for the S6 content; the arms D carry quarters 1.. only
    s = c['s_crent_val']; rent = lambda n: (c[n + '_c'] - (1 - s)*c[n + '_cnr'])/s
    tl = dict(cnr=p['au_tlsp_cnr'], crent=p['au_tlsp_crent'],   # ROW IS7 (review M4): the rent line's own rate
               ibnm=p['au_tlsp_ibx'], ibm=p['au_tlsp_ibx'], ih=p['au_tlsp_ih'], g=p['au_tlsp_gc'], gi=p['au_tlsp_gi'], xnr=p['au_tlsp_x'], xres=p['au_tlsp_x'], xag=p['au_tlsp_x'])
    mn = dict(cnr=p['au_mnio_c'], crent=p['au_mnio_c'], ibnm=p['au_mnio_ibx'], ibm=p['au_mnio_ibx'], ih=p['au_mnio_ih'], g=p['au_mnio_gc'], gi=p['au_mnio_gi'], xnr=p['au_mnio_xnr'], xres=p['au_mn_xres_c'], xag=p['au_mnio_xag'])
    nk = dict(cnr=p['au_n_cnr'], crent=p['au_n_crent'], ibnm=p['au_n_ib'], ibm=p['au_phi_mcapex_nmk'], ih=p['au_n_ih'], g=p['au_w_nm_g'], gi=p['au_n_gi'], xnr=p['au_n_xoth'], xres=p['au_n_xres'], xag=p['au_n_xag'])
    tx = dict(cnr=c['tax_cnr'], crent=rent('tax'), ibnm=c['tax_ibx'], ibm=c['tax_ibx'], ih=c['tax_ih'], g=c['tax_g'], gi=c['tax_gi'], xnr=c['tax_xoth'], xres=c['tax_xres'], xag=c['tax_xag'])
    im = dict(cnr=c['imp_cnr'], crent=rent('imp'), ibnm=c['imp_ibx'], ibm=c['imp_ibx'], ih=c['imp_ih'], g=c['imp_g'], gi=c['imp_gi'], xnr=c['imp_xoth'], xres=c['imp_xres'], xag=c['imp_xag'])
    ag = dict(cnr=c['ag_cnr'], crent=rent('ag'), ibnm=c['ag_ibx'], ibm=c['ag_ibx'], ih=c['ag_ih_io'], g=c['ag_g'], gi=c['ag_gi_io'], xnr=c['ag_xoth'], xres=c['ag_xres'], xag=c['ag_xag'])
    basis = {k: (1 - tl[k])/(1 - tx[k]) for k in tl}          # the bridge is per basic-price $, the components are purchasers'-price volumes
    Tl = lambda x, F: sum(tl[k]*F[k] for k in tl) + p['au_tlsp_inv']*x['AU_IV_L']
    Mn = lambda F: sum(mn[k]*F[k] for k in mn)
    Nk = lambda x, F: sum(nk[k]*F[k] for k in nk) + F['crent']*p['au_n_crent']*(math.exp(x['AU_YHAT_DW_GAP']*p['au_chi_csup']) - 1)
    b1 = D['base'][1]; f1 = legs(b1)
    xiM = b1['AU_M']/sum(im[k]*basis[k]*f1[k] for k in f1); xiA = b1['AU_Q_AG']/sum(ag[k]*basis[k]*f1[k] for k in f1)
    iota = {k: xiM*im[k]*basis[k] for k in f1}; alpha = {k: xiA*ag[k]*basis[k] for k in f1}
    out = {}; col = None
    for arm in D:
        rows = []
        for q in sorted(D[arm]):
            x = D[arm][q]; y = D['base'][q]; F = legs(x); Fy = legs(y)
            rT = y['AU_TLS']/Tl(y, Fy); rM = (y['AU_Q_M'] - y['AU_BUF_M'])/Mn(Fy); rN = y['AU_Q_NMK']/Nk(y, Fy)     # the NO-SHOCK ratios, on every arm: S1's content
            m = {k: 1 - rT*tl[k] - rM*mn[k] - rN*nk[k] - (p['au_od_rent'] if k == 'crent' else 0) - iota[k] - alpha[k] for k in F}
            if q == 1 and arm == 'base': col = m
            t = dict(IO=sum(m[k]*F[k] for k in F), Z=-(x['AU_M'] - sum(iota[k]*F[k] for k in F)), IV_net=x['AU_IV_L'] - x['AU_IV_FARM'] - x['AU_IV_AGS'] - x['AU_BUF_M'] - rT*p['au_tlsp_inv']*x['AU_IV_L'], IVF=x['AU_IV_FARM'], IVS=x['AU_IV_AGS'], FARM=sum(alpha[k]*F[k] for k in F) - x['AU_Q_AG'],
                     DWC=-(x['AU_Q_DW'] - p['au_od_rent']*x['AU_C_RENT_K']), NMK_RENT=-rN*F['crent']*p['au_n_crent']*(math.exp(x['AU_YHAT_DW_GAP']*p['au_chi_csup']) - 1),
                     REST=x['AU_REST_DEM'] + x['res_AU_YER'] + x['AU_C_RDEV'] - x['AU_SD'])
            t['rem'] = x['AU_Q_NM'] - sum(t.values()); rows.append(t | dict(QNM=x['AU_Q_NM'], Zwt=(y['AU_M']*(x['AU_IAD_L'] - y['AU_IAD_L']) - sum(iota[k]*(F[k] - Fy[k]) for k in F))))
        out[arm] = rows
    cx0 = float('nan')
    if L0 is not None:   # ROW AF1.a: the build's formula (apply_review_rows.m) on the launch row: xiA at quarter 0, alpha_xag = xiA*ag_xag*basis_xag
        f0 = legs(L0); cx0 = L0['AU_Q_AG']/sum(ag[k]*basis[k]*f0[k] for k in f0)*ag['xag']*basis['xag']
    return out, col, dict(xiM=xiM, xiA=xiA, cx=alpha['xag'], cx0=cx0)
def load():
    t = open(DUMP, encoding='utf-8').read().splitlines(); D = collections.defaultdict(dict); H = None
    for r in csv.reader(l for l in t if not l.startswith('#')):
        if r[0] == 'arm': H = r[2:]; continue
        D[r[0]][int(r[1])] = dict(zip(H, map(float, r[2:])))
    return t, D
def main():
    if not os.path.isfile(DUMP): print('CHECK IOA: NOT MEASURED -- run zsh auspac/run_sector_probe.sh'); return 2
    t, D = load()
    if t[-1] != '# IO ACCOUNT PROBE: DONE': print('CHECK IOA: NOT MEASURED -- the dump is truncated (no DONE token)'); return 2
    m = re.search(r'model_md5=([0-9a-f]{32})', t[0]); live = hashlib.md5(open(MOD, 'rb').read()).hexdigest()
    if not m or m.group(1) != live: print('CHECK IOA: NOT MEASURED -- the dump was made on model %s, the live model is %s; re-run auspac/run_sector_probe.sh' % (m.group(1)[:12] if m else '?', live[:12])); return 2
    obj = json.load(open(os.path.join(ROOT, 'aux', 'auspac_model_object.json'))); p = {x['name']: x['value'] for x in obj['param']}
    c = {}
    for l in open(os.path.join(REPO, 'data', 'io_bridge_coefficients.csv'), encoding='utf-8'):
        q = l.split(',')
        try: c[q[0]] = float(q[1])
        except (ValueError, IndexError): pass
    L0 = D['base'].pop(0, None)     # ROW AF1.a: quarter 0 is the launch row; removed BEFORE account() so S1-S5 (arms zipped against base by quarter) are unchanged
    out, col, xi = account(D, p, c, L0); F = []
    dev = lambda arm, key: [a[key] - b[key] for a, b in zip(out[arm], out['base'])]
    arms = [a for a in out if a != 'base']; rms = lambda x: math.sqrt(sum(v*v for v in x[:40])/len(x[:40]))
    S1 = max(abs(r['rem']) for a in out for r in out[a]); Sd = max(abs(v) for a in arms for v in dev(a, 'rem'))
    if max(S1, Sd) > WALL: F.append('S1 the account leaves %.3e $bn (wall %.0e)' % (max(S1, Sd), WALL))
    if not all(0 < v < 1 for v in col.values()): F.append('S2 a market column coefficient is outside (0, 1): %s' % col)
    pats = (r'^\s*AU_Q_NM =.*$', r'^\s*AU_TLS =.*$', r'^\s*AU_BUF_M =.*$', r'^\s*AU_YER =.*$', r'^\s*AU_Q_NMK_DEM_L =.*$', r'^\s*AU_C_RENT_K =.*$', r'^\s*AU_MN_DOM =.*$', r'^\s*AU_IV_L =.*$', r'^\s*AU_Q_NMK =.*$', r'^\s*AU_S_AGS =.*$', r'^\s*AU_IV_AGS =.*$')
    txt = [open(os.path.join(ROOT, 'model', 'consumption_joint%s.mod' % s), encoding='utf-8').read() for s in ('', '_mce', '_hyb')]
    for pt in pats:
        g = [re.findall(pt, x, re.M) for x in txt]
        if not g[0] or g[0] != g[1] or g[0] != g[2]: F.append('S3 %s differs across the regime files' % pt[4:pt.index(' =')])
    shr = lambda arm: [D[arm][q]['AU_SD_N']/D[arm][q]['AU_YEN'] - D['base'][q]['AU_SD_N']/D['base'][q]['AU_YEN'] for q in sorted(D[arm])]
    S5 = max(abs(v) for a in arms for v in shr(a))
    if S5 > 1e-10: F.append('S5 a shock moved the nominal discrepancy share by %.3e' % S5)
    mc = re.search(r'^au_ags_cx\s*=\s*([-+0-9.eE]+)\s*;', txt[0], re.M)     # S6: read from the live .mod (the file the dump's md5 is held to), never typed here
    S6 = float('nan')
    if not mc: F.append('S6 au_ags_cx is not assigned in the live joint')
    elif L0 is None: F.append('S6 the dump has no launch row (quarter 0): re-run auspac/run_sector_probe.sh')
    elif not math.isfinite(xi['cx0']): F.append('S6 the launch row (quarter 0) does not give a finite farm export content: re-run auspac/run_sector_probe.sh')
    else:
        cx_live = float(mc.group(1)); S6 = abs(cx_live - xi['cx0'])/xi['cx0']
        if S6 > CX_REL: F.append('S6 au_ags_cx = %.6f but the launch-quarter farm export content alpha_xag = %.6f (relative gap %.2e, wall %.0e): the build computes it, so rebuild the joint and re-run auspac/run_sector_probe.sh' % (cx_live, xi['cx0'], S6, CX_REL))
    plant = dict(p); plant['au_n_cnr'] = p['au_n_cnr']*1.01; o2 = account(D, plant, c)[0]     # the account re-derives its ratio, so the plant shows wherever a shock moves the demand composition
    Sp = max(abs(a['rem'] - b['rem']) for arm in arms for a, b in zip(o2[arm], o2['base']))
    if Sp <= WALL: F.append('S4 the planted coefficient reads %.3e $bn, inside the wall' % Sp)
    if '-v' in sys.argv or '--report' in sys.argv:
        L = ['CHECK IOA -- the exact market account, $bn, RMS of the deviation over Q1-40, R0; the account closes to the remainder column', 'market column m_k: ' + '  '.join('%s %.4f' % kv for kv in col.items()), 'Q1 ratios imports %.4f farm %.4f; Q1 farm export content %.6f; launch-quarter farm export content alpha_xag (= au_ags_cx) %.6f' % (xi['xiM'], xi['xiA'], xi['cx'], xi['cx0']), '']
        L.append('%-10s %8s %8s %8s %8s %8s %8s %8s %8s %8s %11s %8s' % ('shock', 'Q_NM', 'content', 'Z', 'IV_net', 'IVF', 'IVS', 'FARM', 'DWC', 'NMK_RENT', 'remainder', 'Z:index'))
        for a in arms: L.append('%-10s %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %8.3f %11.2e %8.3f' % (a, rms(dev(a, 'QNM')), rms(dev(a, 'IO')), rms(dev(a, 'Z')), rms(dev(a, 'IV_net')), rms(dev(a, 'IVF')), rms(dev(a, 'IVS')), rms(dev(a, 'FARM')), rms(dev(a, 'DWC')), rms(dev(a, 'NMK_RENT')), max(abs(v) for v in dev(a, 'rem')), rms(dev(a, 'Zwt'))))
        L += ['', 'market margin, %% of market VA at the host price, RMS Q1-40, deviation from no-shock: ' + '  '.join('%s %.3f' % (a, math.sqrt(sum((D[a][q]['AU_MARGIN_NM'] - D['base'][q]['AU_MARGIN_NM'])**2 for q in range(1, 41))/40)) for a in arms)]
        print('\n'.join(L))
        if '--report' in sys.argv: open(os.path.join(ROOT, 'probes', 'io_account_report.txt'), 'w', encoding='utf-8').write('\n'.join(L) + '\n')
    if F: print('CHECK IOA: FAIL -- ' + ' ; '.join(F)); return 1
    print('CHECK IOA: PASS -- the market account closes to %.1e $bn on %d arms (wall %.0e); %d identities the same in R0, MCE, HY; au_ags_cx = the launch-quarter farm export content %.6f (rel gap %.1e, wall %.0e); control fires at %.3f $bn' % (max(S1, Sd), len(arms), WALL, len(pats), xi['cx0'], S6, CX_REL, Sp)); return 0
sys.exit(main())
