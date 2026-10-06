#!/usr/bin/env python3
"""p_entries.py -- ROW 5.3d (WORKFLOW_UNBLOCK W0.2): WRITE THE SIX P-ENTRIES ROW 5.3b LEFT OWED.

WHY IT EXISTS. §1.-361 (row 5.3b) adjudicated the 12 INHERITED (shock, leg) objects against the
audit §4 P-table under a DIRECTION TEST -- a P-entry earns an object only if the mechanism IT NAMES
pushes THIS leg in the direction MEASURED -- and got 6 FILED / 6 `NO TICKET EXISTS`, closing with
"six new P-entries are owed". This row writes them, under the same test, plus 5.3b's own trap:

  ⛔ A `.mod` SAYS WHERE A VARIABLE **ENTERS**, NEVER WHERE AN OVER-RESPONSE **LIVES**. So every
     entry below NAMES A TERM SET and declares a direction; none attributes the excess to one term,
     because this row runs no decomposition. Where an entry IS an attribution it is because a
     LONG-RUN IDENTITY makes it one, and the identity's residual is printed (P18).

⭐ WHAT THIS ROW ADDS: THE HORIZON TEST (H1/H2), and it is a CORRECTION to 5.3b's method, so it
carries its own check (§6.11: a correction is a new claim). 5.3b's "measured direction" is read at
production's ARGMAX quarter, while the class bands are quoted AT A HORIZON -- `class_bands.txt`'s
own eps_tot_perm row says "TEMPORARY shocks vs AUSPAC's PERMANENT one (weak comparator, disclosed)"
and production's argmax for that object is Q200. So the direction the test consumes can be a
property of the READING HORIZON rather than of the model. Two mechanical stages:

  H1  is production's argmax quarter OUTSIDE the longest horizon any source in class_bands.txt
      quotes? H is PARSED from that file's own "<n> y" strings (never typed) and printed with the
      string it came from.
  H2  if so, does the verdict SURVIVE at H -- same sign, same side of the band? An object that
      fails H2 CANNOT BE TICKETED: it is the `OBJECT-MISMATCH/UNAVAILABLE` category this repo
      already uses at P40 C4, a scoring-object mismatch and not a production defect.

  H1/H2 are also run over the 6 objects 5.3b already FILED (control C3) -- a regression control that
  cannot touch the prior row's verdicts is not a regression control.

CONTROLS, each asserted so a failure is an exit code and not a paragraph:
  C1  H1/H2 must kill at least one object AND spare at least one. A horizon rule that kills nothing
      is decorative; one that kills everything is doing the work of a verdict.
  C2  ANTI-ARM: every new entry re-tested with its OWN declared effect INVERTED must be REJECTED.
      A test that accepts a claim and its negation is vacuous (5.3b's C4 class).
  C3  REGRESSION: the 6 objects 5.3b FILED keep their owners under the widened entry set, and their
      H1/H2 results are PRINTED whether or not they fire.
  C4  PROVENANCE: the object list is PARSED from miss_adjudicate_report.txt's ADJUDICATION block,
      the band from class_bands.txt, production's path from the certified CSVs, every parameter
      value from dd_twin/ported/model_object.json. Nothing in the six objects is typed.
  C5  REPRODUCTION: the argmax recomputed from the certified CSV must reproduce the `prod` value
      §1.-351's class table published, for every one of the 12 objects. If it does not, this file
      is reading a different object from the one 5.3b adjudicated.
  C6  every parameter name any entry cites must RESOLVE in model_object.json (a typo must fail).

USAGE:  python3 dd_twin/aux/p_entries.py     # writes p_entries_report.txt
EXIT:   0 all controls hold, 1 any control fails.
"""
import csv, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
import miss_adjudicate as MA                 # ONE source of truth for the direction test itself

ADJ   = os.path.join(HERE, 'miss_adjudicate_report.txt')
BANDS = os.path.join(REPO, 'dd_twin', 'parity', 'class_bands.txt')
CSVD  = os.path.join(REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv')
MOBJ  = os.path.join(REPO, 'dd_twin', 'ported', 'model_object.json')
CLS   = os.path.join(REPO, 'dd_twin', 'probes', 'class_table_report.txt')
OUT   = os.path.join(HERE, 'p_entries_report.txt')

# ---------------------------------------------------------------------------------------------
# THE PROPOSED ENTRIES. `eff` / `shock` are in MA.P_MECH's own format so MA.survives() -- the row
# 5.3b direction test, imported and NOT re-implemented -- judges them by exactly the same code that
# judged P1..P14. `params` are the names the entry cites: every one is looked up in the compiled
# model object and PRINTED, so a name that does not exist fails C6 instead of reading as authority.
# ---------------------------------------------------------------------------------------------
NEW = {
    'P16': dict(obj=('eps_i', 'consumption_pct'),
                eff={'consumption': 'TOO-LARGE'}, shock='eps_i',
                params=['b2_c', 'alpha_c_r', 'alpha_c_w', 'b_HtM', 'b_HtM_tr', 'b_HtM_pr',
                        'a_c_i', 'alpha_DSR', 'alpha_dep', 'omega_lh'],
                head='Consumption is the deepest leg of production\'s monetary transmission, and '
                     'every DIRECT rate channel in its short-run equation is exactly zero',
                body=[
 'Production\'s consumption trough is 2.4x the class deep edge on a 100 bp tightening while its GDP',
 'trough is INSIDE its own band -- a C/GDP ratio of 1.144 against FR-BDF 1.03/0.81 and RSH 0.48.',
 '(⚠ peak-to-peak across DIFFERENT quarters, the same disclosure the u/gdp factorisation below',
 'carries; production\'s own same-quarter ratios are COMPUTED and printed after P18 below, and they',
 'bracket it. FR-BDF publishes no path, so peak-to-peak is the only object on their side.)',
 'In the SR equation (au_pac.mod:2131) the direct policy-rate leg b2_c and the real-rate PV leg',
 'alpha_c_r are BOTH ZERO, and so is the wealth/hand-to-mouth quartet alpha_c_w / b_HtM / b_HtM_tr /',
 'b_HtM_pr. The whole monetary transmission to consumption therefore sits in TWO objects: the',
 'permanent-income target c_hat\'s a_c_i on i_gap(-1)/100 (:2138), and the cash-flow pair alpha_DSR',
 '(mortgage debt service, at omega_lh = 1 -- ALL mortgages variable-rate) and alpha_dep (deposit',
 'interest income). Both live legs push consumption DOWN on a tightening, which is the direction',
 'measured. WHICH of the two carries the excess is NOT measured here.',
 'DISCLOSE, do not "fix": alpha_c_r = 0 is a CLAUDE.md CLOSED item and load-bearing (ECB-(RE)BASE\'s',
 'device against the forward-guidance puzzle) and b2_c CLOSED NEGATIVE at register 1.-49.']),

    'P17': dict(obj=('eps_s', 'exports_pct'),
                eff={'exports': 'TOO-LARGE'}, shock='eps_s',
                params=['b3_x', 'gamma_x', 'b0_x', 'chi_xdd', 'chi_xsup', 'b_xres', 'w_x_res'],
                head='Exports over-respond to an APPRECIATION on an RER elasticity that was IMPOSED '
                     'because the Australian estimate was wrong-signed',
                body=[
 'The appreciation reaches AGGREGATE exports through: the DIRECT leg b3_x*s_gap in dln_x (:2966),',
 'whose value is IMPOSED TO THEORY at :1320 with the .mod\'s own reason "AU OLS wrong-signed/insig";',
 'and ln_x_eq\'s competitiveness term gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100) (:2961),',
 'reaching dln_x through b0_x*x_gap(-1). The SAME equation also carries a domestic-absorption term',
 'at chi_xdd and a mining-utilisation term at chi_xsup, both of which an appreciation moves and',
 'NEITHER of which is tested here. The entry names the set; it does not decompose it.',
 'THIS IS NOT A CONTRADICTION OF P11, and the two must be read together. P11 declares exports',
 'TOO-SMALL to WORLD DEMAND (b_xres = 0, w_x_res capacity-tied, psi_qm = 0) and is direction-',
 'REJECTED on THIS object at 1.-361 for exactly that reason. The driver here is the RER. They are',
 'independent parameters and production can be -- and is -- out of family on both, in opposite',
 'directions.']),

    'P18': dict(obj=('eps_tot_perm', 'real_exchange_rate_pct'),
                eff={'fx': 'TOO-LARGE'}, shock='eps_tot_perm',
                params=['theta_rer_com', 'beta_s_tot'],
                head='The whole permanent terms-of-trade appreciation is ONE UNRATIFIED PARAMETER, '
                     'and that is a LONG-RUN IDENTITY rather than an attribution',
                body=[
 'The certified leg is 100*s_gap + s_bar (make_shock_csvs.m:128) and s_bar = -theta_rer_com*pcom_bar',
 '(au_pac.mod:2380) is the ONLY PERMANENT commodity->FX channel: s_gap reads the TRANSITORY',
 'pcom_gap at beta_s_tot -- "Small by design", a CLAUDE.md CLOSED value -- and pcom_gap goes to zero',
 'under a permanent pcom_bar shift. So at the argmax the identity -theta_rer_com * (the certified',
 'impulse, read from shock_index.csv) should reproduce the measured leg; its RESIDUAL is printed',
 'below and IS the measurement that s_gap contributes nothing THERE -- asymptotically, not at 5 y.',
 'theta_rer_com\'s own assignment line reads "PERMANENT Dutch-disease real appreciation. CANDIDATE',
 '2026-08-08" -- it was never ratified, and it sets the LONG-RUN appreciation on its own.',
 '⚠ THE ATTRIBUTION IS LICENSED IN THE LONG RUN ONLY, and the row\'s own horizon test is what says',
 'so: at H = Q{H} -- the horizon at which this ticket\'s H2 verdict was taken -- the identity\'s',
 'residual is {residH} %, not {resid} %, because the transitory s_gap has not died by 5 years and',
 'offsets {offset} % of the identity\'s band excess. Both are COMPUTED below, and this sentence',
 'INTERPOLATES them rather than repeating them -- a constant typed into a measurement instrument',
 'is a claim (§1.-358). The TICKET is unaffected:',
 'the leg is outside the SAME edge at BOTH horizons (H1 trips, H2 SURVIVES), so the miss is not a',
 'reading artefact -- but "one parameter explains the whole miss" is true asymptotically, not at 5 y.']),

    'P19': dict(obj=('eps_wdr', 'imports_pct'),
                eff={'imports': 'TOO-SMALL'}, shock='eps_wdr',
                params=['beta_m_ne', 'chi_m_cyc', 'b0_m_ne', 'q_iad_xres', 'q_iad_xoth',
                        'w_x_res', 'w_iad_ne_x', 'kappa_xq'],
                head='A world-demand boom that lands on RESOURCE exports imports less, and no output '
                     'gap opens to make up the difference',
                body=[
 'Production\'s GDP response to a permanent +1 % world-demand rise is INSIDE its band while imports',
 'are ~2x too small, so the miss is the import elasticity TO ACTIVITY, not the activity response.',
 'Imports are an I-O-weighted absorption index iad entering dln_m_ne at a UNIT coefficient (:3015)',
 'with beta_m_ne on ln_d_iad_ne in the target (:3008), so the COMPOSITION of the demand rise decides',
 'the import response. Two named, direction-consistent features: (i) the boom lands on exports, and',
 'the resource half of exports carries import content q_iad_xres against q_iad_xoth for the rest at',
 'a resource weight w_x_res -- the ratio is COMPUTED below, not asserted; (ii) no output gap opens',
 '(P7\'s kappa_xq mechanism -- potential +0.196 vs output +0.198, CITED from audit D §2.5 and NOT',
 're-measured here), so ln_m_ne_eq\'s cyclical leg chi_m_cyc*yhat_nm_dem(-1)/w_qn_nm is silent.',
 'Both push imports TOO SMALL, which is the direction measured. WHICH carries the shortfall is NOT',
 'measured here, and P7 is NOT hereby extended to the import leg: it declares gdp and inflation.']),
}

# A NAMED CANDIDATE THAT MUST BE SEEN TO BE REJECTED. The one labour-side mechanism that could
# plausibly own eps_s/unemployment_rate_pp is the participation (discouraged-worker) leg. It is
# registered here as a proposed entry SO THAT THE DIRECTION TEST CAN REJECT IT IN PUBLIC, rather
# than being left out of the report and read as "never considered".
CAND = {
    'N-LFP': dict(obj=('eps_s', 'unemployment_rate_pp'),
                  eff={'unemployment': 'TOO-SMALL'}, shock='eps_s',
                  params=['alpha_lfp_u', 'rho_lfp', 'phi_lfp'],
                  head='PROPOSED AND REJECTED -- the participation leg damps the MEASURED '
                       'unemployment leg, so it cannot own a TOO-LARGE miss',
                  body=[
 'u_meas_rep = 100*(-ln_n_level + lfp_gap) (:2739) loads the participation gap at 1.0, while the',
 'u_gap the Taylor rule reads loads it at phi_lfp (:2684) -- a real and non-obvious asymmetry.',
 'But lfp_gap = rho_lfp*lfp_gap(-1) + alpha_lfp_u*u_gap(-1) with alpha_lfp_u NEGATIVE, so a rise in',
 'unemployment LOWERS participation and SUBTRACTS from the measured rate. The leg declares',
 'TOO-SMALL on the unemployment class; the measured direction is TOO-LARGE. REJECTED.']),
}

ALL_PROPOSED = dict(NEW, **CAND)


def load_params():
    d = json.load(open(MOBJ))
    return {p['name']: p['value'] for p in d['param']}, d['stamp']


def parse_adjudication():
    """The 6 NO TICKET and the 6 FILE objects, PARSED from 5.3b's own report (C4)."""
    noticket, filed = [], []
    for l in open(ADJ, encoding='utf-8'):
        m = re.match(r'^\s{3}FILE\s+(\S+)\s+(\S+)\s+->\s+(P\d+)\b', l)
        if m:
            filed.append((m.group(1), m.group(2), m.group(3)))
            continue
        m = re.match(r'^\s{3}NO TICKET\s+(\S+)\s+(\S+)\s', l)
        if m:
            noticket.append((m.group(1), m.group(2)))
    return noticket, filed


def parse_H():
    """H, the longest horizon any class_bands.txt source quotes, PARSED from that file (C5)."""
    best, src = 0, None
    for l in open(BANDS, encoding='utf-8'):
        if l.lstrip().startswith('#') or '|' not in l:
            continue
        # ⛔ NOT `(\d+)\s*y\b`: that matches the `386` of "-0.386 y/y", a LEG NAME, and returned
        # H = 386 y on the first run. A horizon is a whole number followed by a bare `y`.
        for m in re.finditer(r'(?<![\d.])(\d+)\s*y(?![/\w])', l):
            n = int(m.group(1))
            if n > best:
                best, src = n, l.strip()
    return best * 4, best, src


def parse_bands():
    b = {}
    for l in open(BANDS, encoding='utf-8'):
        if l.lstrip().startswith('#') or l.count('|') < 4:
            continue
        f = [x.strip() for x in l.split('|')]
        if len(f) < 5 or not f[0].startswith('eps_'):
            continue
        # ⭐ ROW 7.1 (2026-09-12): class_bands.txt v2 inserts a SIGN column as field 5 and pushes
        # the SOURCE text to field 6. `f[-1]` is the source in v1 AND in v2, so this reader is
        # correct across the format change and stays correct if a further column is appended.
        b[(f[0], f[1])] = (f[2], f[3], f[-1])
    return b


_PATH = {}
def prod_path(shock, leg):
    """production's certified path, regime 0, from the CSV the `cert` column is derived from.

    ⚠ `cpi_inflation_yy_pp` is NOT a CSV column: it is a DERIVED certified column
    (dd_twin/parity/shock_cert_derived.m, ladder row 0.1) -- the 4-quarter trailing sum of the
    quarterly deviation with a ZERO pre-shock history. Reproduced here in that file's own words so
    the two cannot disagree; the derivation's own control (a constant c must give c,2c,3c,4c,4c...)
    is re-asserted below rather than assumed.
    """
    if shock not in _PATH:
        rows = [r for r in csv.DictReader(open(os.path.join(CSVD, shock + '.csv')))
                if r['regime'] == '0']
        _PATH[shock] = rows
    if leg == 'cpi_inflation_yy_pp':
        q = [float(r['cpi_inflation_qtr_pp']) for r in _PATH[shock]]
        return [sum(q[max(0, t - 3):t + 1]) for t in range(len(q))]
    return [float(r[leg]) for r in _PATH[shock]]


def yy4_control():
    """shock_cert_derived.m's own L01-C1, re-run here: it can be seen to fail."""
    c, n = 0.37, 9
    q = [c] * n
    got = [sum(q[max(0, t - 3):t + 1]) for t in range(n)]
    want = [c * k for k in (1, 2, 3, 4, 4, 4, 4, 4, 4)]
    return max(abs(a - b) for a, b in zip(got, want)) < 1e-12


def impulse(shock):
    for r in csv.DictReader(open(os.path.join(CSVD, 'shock_index.csv'))):
        if r['shock'] == shock:
            return float(r['target_size'])
    return None


def argmax_abs(v, upto=None):
    seg = v[:upto] if upto else v
    i = max(range(len(seg)), key=lambda k: abs(seg[k]))
    return seg[i], i + 1


def side(x, lo, hi):
    """'ABOVE' / 'BELOW' / 'IN' -- which side of the band, or inside it."""
    f = lambda s: None if s in ('NA', 'NaN', '') else float(s)
    lo, hi = f(lo), f(hi)
    if hi is not None and x > hi:
        return 'ABOVE'
    if lo is not None and x < lo:
        return 'BELOW'
    return 'IN'


def main():
    P, stamp = load_params()
    noticket, filed = parse_adjudication()
    H, Hy, Hsrc = parse_H()
    bands = parse_bands()
    out, fails = [], []
    p = out.append

    p('dd-twin THE OWED P-ENTRIES -- ROW 5.3d (WORKFLOW_UNBLOCK W0.2 + W0.3)')
    p('=' * 94)
    p('')
    p('  INPUTS, all CONSUMED, none typed:')
    p('    objects         dd_twin/aux/miss_adjudicate_report.txt   (§1.-361\'s ADJUDICATION block)')
    p('    bands           dd_twin/parity/class_bands.txt')
    p('    production      research/standard_shocks_2026-08-19/csv/<shock>.csv  (regime 0)')
    p('    normalisation   research/standard_shocks_2026-08-19/csv/shock_index.csv')
    p('    parameters      dd_twin/ported/model_object.json  mod_sha1 %s' % stamp['mod_sha1'][:12])
    p('                    generated %s  flags %s' % (stamp['generated'], stamp['flags']))
    p('    direction test  dd_twin/aux/miss_adjudicate.py, IMPORTED (MA.survives) -- the same code')
    p('                    that judged P1..P14 at §1.-361, not a re-implementation.')
    p('')
    p('  ⛔ A .mod SAYS WHERE A VARIABLE ENTERS, NEVER WHERE AN OVER-RESPONSE LIVES. Every entry')
    p('     below NAMES A TERM SET and declares a DIRECTION. None attributes the excess to one term.')
    p('     The one exception is P18, where a LONG-RUN IDENTITY makes it an attribution, and that')
    p('     identity\'s RESIDUAL is printed as the evidence.')
    p('')
    p('-' * 94)
    p('H -- THE HORIZON, PARSED (control C5)')
    p('-' * 94)
    p('  longest horizon any class_bands.txt source quotes: %d y => H = Q%d' % (Hy, H))
    p('  the line it was read from:')
    p('    %s' % (Hsrc[:110] if Hsrc else '(none)'))
    if not (4 <= H <= 200):
        fails.append('C5: H = Q%d is not a horizon a class_bands source could quote (1..50 y); the '
                     'parse has picked up a leg name or a number, not a horizon' % H)
    p('')

    # ---- C5 reproduction + H1/H2 over all 12 objects 5.3b adjudicated -------------------------
    p('-' * 94)
    p('C5 REPRODUCTION and H1/H2 -- all 12 objects §1.-361 adjudicated')
    p('-' * 94)
    p('  %-13s %-24s %10s %5s %10s %8s %-6s %-9s' %
      ('shock', 'leg', 'argmax', 'q', 'at Q%d' % H, 'band', 'H1', 'H2'))
    hres, prod_at = {}, {}
    nkill = nspare = 0
    for shock, leg, *rest in [(s, l) for s, l in noticket] + [(s, l, o) for s, l, o in filed]:
        v = prod_path(shock, leg)
        pk, q = argmax_abs(v)
        atH = v[H - 1] if len(v) >= H else None
        lo, hi, srctxt = bands.get((shock, leg), ('NA', 'NA', ''))
        s_pk, s_H = side(pk, lo, hi), (side(atH, lo, hi) if atH is not None else 'NA')
        h1 = q > H
        h2 = None
        if h1:
            h2 = (s_H == s_pk and s_H != 'IN' and (pk * atH) > 0)
            nkill += (0 if h2 else 1)
            nspare += (1 if h2 else 0)
        hres[(shock, leg)] = (h1, h2, pk, q, atH, s_pk, s_H)
        prod_at[(shock, leg)] = pk
        p('  %-13s %-24s %10.4f %5d %10s %8s %-6s %-9s' %
          (shock, leg, pk, q, ('%.4f' % atH) if atH is not None else 'NA',
           '%s..%s' % (lo, hi), 'FIRES' if h1 else '.',
           ('.' if not h1 else ('SURVIVES' if h2 else '⛔ KILLS'))))
    p('')
    p('  the y/y CPI legs are DERIVED, not CSV columns (shock_cert_derived.m\'s 4-quarter trailing')
    p('  sum, reproduced here); its own control L01-C1 re-run: %s' % ('PASS' if yy4_control() else 'FAIL'))
    if not yy4_control():
        fails.append('C5: the y/y derivation control L01-C1 FAILS -- the window is mis-aligned')

    # C5 proper: one pass over §1.-361's own printed `prod` column.
    pubv = {}
    cur = None
    for l in open(ADJ, encoding='utf-8'):
        m = re.match(r'^(eps_\S+)\s+(\S+)\s+(EXACT|CANDIDATE|UNMAPPED)\s+\S+\s+([-+][0-9.]+)\s', l)
        if m:
            pubv[(m.group(1), m.group(2))] = float(m.group(4))
    nrep = 0
    for k, want in pubv.items():
        got = prod_at.get(k)
        if got is None:
            continue
        nrep += 1
        if abs(got - want) > 5e-4:
            fails.append('C5: %s/%s recomputed argmax %.6f != §1.-361 published %.6f'
                         % (k[0], k[1], got, want))
    p('  C5 argmax reproduced against §1.-361\'s own `prod` column : %d of %d object(s), tol 5e-4'
      % (nrep, len(pubv)))
    if nrep < 12:
        fails.append('C5: only %d of 12 objects cross-read against §1.-361' % nrep)
    p('  C1 H1/H2 discrimination: killed %d, spared %d (both must be > 0)' % (nkill, nspare))
    if nkill == 0:
        fails.append('C1: H1/H2 killed nothing -- a horizon rule that kills nothing is decorative')
    if nspare == 0:
        fails.append('C1: H1/H2 killed every object it examined -- the rule is doing a verdict\'s work')
    p('')

    # ---- C6 every named parameter resolves ---------------------------------------------------
    p('-' * 94)
    p('C6 -- every parameter any entry cites, READ from the compiled model object')
    p('-' * 94)
    ncite, cited = 0, set()
    for pid in sorted(ALL_PROPOSED):
        E = ALL_PROPOSED[pid]
        vals = []
        for nm in E['params']:
            ncite += 1
            cited.add(nm)
            if nm not in P:
                fails.append('C6: %s cites parameter %s, which does not exist in model_object.json'
                             % (pid, nm))
                vals.append('%s=MISSING' % nm)
            else:
                vals.append('%s=%.6g' % (nm, P[nm]))
        p('  %-6s %s' % (pid, ', '.join(vals)))
    # ⛔ THE COUNT IS PRINTED BY THE RUN. Its first draft was TYPED into three documents as "22"
    # and was wrong -- a number in prose and in no artefact is not a measurement (§A).
    p('  C6: %d citation(s), %d DISTINCT parameter name(s), all resolved in model_object.json'
      % (ncite, len(cited)))
    p('')

    # ---- the entries themselves --------------------------------------------------------------
    p('-' * 94)
    p('THE PROPOSED ENTRIES, each direction-tested by MA.survives()')
    p('-' * 94)
    # numbers the ENTRY BODIES interpolate (never type a value the run also computes -- §1.-358)
    _imp = impulse('eps_tot_perm')
    _pred = -P['theta_rer_com'] * _imp
    _m200 = prod_at[('eps_tot_perm', 'real_exchange_rate_pct')]
    _mH = prod_path('eps_tot_perm', 'real_exchange_rate_pct')[H - 1]
    _lo18 = abs(float(bands[('eps_tot_perm', 'real_exchange_rate_pct')][0]))
    BODYNUM = dict(H=H,
                   resid='%.2f' % (100 * abs(_m200 - _pred) / abs(_m200)),
                   residH='%.1f' % (100 * abs(_mH - _pred) / abs(_mH)),
                   offset='%.0f' % (100 * (abs(_pred) - abs(_mH)) / (abs(_pred) - _lo18)))
    verdict = {}
    for pid in sorted(ALL_PROPOSED):
        E = ALL_PROPOSED[pid]
        shock, leg = E['obj']
        lo, hi, srctxt = bands.get((shock, leg), ('NA', 'NA', ''))
        pk = prod_at[(shock, leg)]
        meas, sd = MA.direction(pk, lo, hi)
        h1, h2, _, q, atH, s_pk, s_H = hres[(shock, leg)]
        # register the proposal in the direction test's own table, then ask that test to judge it
        MA.P_MECH[pid] = dict(eff=E['eff'], shock=E['shock'], quote=E['head'])
        ok, why = MA.survives(pid, shock, leg, meas)
        anti = {k: ('TOO-SMALL' if v == 'TOO-LARGE' else 'TOO-LARGE') for k, v in E['eff'].items()}
        MA.P_MECH[pid + '~ANTI'] = dict(eff=anti, shock=E['shock'], quote='ANTI-ARM of ' + pid)
        aok, awhy = MA.survives(pid + '~ANTI', shock, leg, meas)
        # ⛔ C2 IS SYMMETRIC, AND THE FIRST VERSION WAS NOT. "the anti-arm must be REJECTED" is
        # right only for an entry that EARNS; for a proposal the test REJECTS, its negation being
        # accepted is exactly what a discriminating test does, and the first run flagged N-LFP as a
        # control failure for behaving correctly. The real property is: EXACTLY ONE of {entry,
        # anti-arm} is accepted. That fires on both outcomes and cannot be satisfied by a vacuous
        # test, which would accept both (or, if shock/class-locked out, neither).
        if ok == aok:
            fails.append('C2: %s and its ANTI-ARM were BOTH %s -- the direction test does not '
                         'discriminate on this object (entry: %s / anti: %s)'
                         % (pid, 'ACCEPTED' if ok else 'REJECTED', why, awhy))
        blocked = (h1 and h2 is False)
        verdict[pid] = ('FILE' if (ok and not blocked) else 'NO TICKET')
        p('')
        p('  %s  %s / %s' % (pid, shock, leg))
        p('      %s' % E['head'])
        p('      band %-14s production %+0.4f @Q%-4d measured %s%s'
          % ('%s..%s' % (lo, hi), pk, q, meas, '  ⚠ SIGN-DIFFERS' if sd else ''))
        p('      band source: %s' % srctxt[:100])
        if h1:
            p('      H1 FIRES (argmax Q%d > H=Q%d); at Q%d production is %+0.4f, side %s vs %s'
              ' => H2 %s' % (q, H, H, atH, s_H, s_pk, 'SURVIVES' if h2 else '⛔ KILLS'))
        else:
            p('      H1 does not fire (argmax Q%d <= H=Q%d): the band\'s own horizon covers it'
              % (q, H))
        p('      DIRECTION TEST : %s -- %s' % ('EARNS' if ok else 'REJECT', why))
        p('      C2 ANTI-ARM    : %s -- %s   [C2 wants EXACTLY ONE of the two accepted: %s]'
          % ('ACCEPTED' if aok else 'REJECTED', awhy, 'OK' if ok != aok else '⛔ FAIL'))
        for b in E['body']:
            p('        | %s' % (b.format(**BODYNUM) if '{' in b else b))
        p('      => %s' % verdict[pid])
    p('')

    # P18's identity residual (P4 of the prereg) ------------------------------------------------
    p('-' * 94)
    p('P18 -- THE LONG-RUN IDENTITY, and its residual (the row\'s prediction P4)')
    p('-' * 94)
    imp = impulse('eps_tot_perm')
    pred = -P['theta_rer_com'] * imp
    meas18 = prod_at[('eps_tot_perm', 'real_exchange_rate_pct')]
    resid = abs(meas18 - pred) / abs(meas18)
    p('  s_bar = -theta_rer_com * pcom_bar ; theta_rer_com = %.6g (au_pac.mod:1297, "CANDIDATE")'
      % P['theta_rer_com'])
    p('  certified impulse on pcombar, READ from shock_index.csv : %+.4f' % imp)
    p('  identity  -theta_rer_com * impulse = %+.4f' % pred)
    p('  measured  real_exchange_rate_pct   = %+.4f  (argmax)' % meas18)
    p('  RESIDUAL  = %.3f %% of the measured leg  => s_gap\'s contribution there' % (100 * resid))
    # ⛔⭐⭐ THE IDENTITY MUST BE READ AT THE ROW'S OWN H, TOO -- the first version of this section
    # computed it ONLY at the argmax (Q200), i.e. at exactly the horizon the row's own H1/H2 test
    # had just disqualified as the reading a band verdict may be taken at, and then wrote "it ALONE
    # sets how far outside the class this leg lands". At H the transitory s_gap has NOT died. A
    # CORRECTION IS A NEW CLAIM THAT NEEDS ITS OWN CHECK, and applying H to the verdict but not to
    # the row's single attribution is that check being skipped. Both horizons print; the STOP wall
    # applies to the LONG-RUN reading, which is the only thing a long-run identity claims.
    vH = prod_path('eps_tot_perm', 'real_exchange_rate_pct')[H - 1]
    residH = abs(vH - pred) / abs(vH)
    lo18, hi18, _s18 = bands[('eps_tot_perm', 'real_exchange_rate_pct')]
    edge = abs(float(lo18))
    exc_id, exc_H = abs(pred) - edge, abs(vH) - edge
    p('')
    p('  ⚠ AND AT THE ROW\'S OWN HORIZON H = Q%d, WHERE THE TICKET\'S H2 VERDICT WAS TAKEN:' % H)
    p('    measured @Q%-4d = %+.4f  => RESIDUAL %.2f %% of the leg -- the transitory s_gap has NOT'
      % (H, vH, 100 * residH))
    p('    died by 5 years, and it offsets %.1f %% of the identity\'s own band excess (identity is'
      % (100 * (abs(pred) - abs(vH)) / exc_id))
    p('    %.4f outside the %.1f edge, the measured leg %.4f).' % (exc_id, edge, exc_H))
    p('    ⇒ THE ONE-PARAMETER ATTRIBUTION IS LICENSED IN THE LONG RUN ONLY. theta_rer_com sets the')
    p('      PERMANENT appreciation; it does NOT alone set how far outside the class this leg sits')
    p('      at the comparator\'s horizon, where s_gap is still ~%.0f %% of the leg. P18\'s TICKET is'
      % (100 * residH))
    p('      unaffected -- the leg is outside the SAME edge at BOTH horizons (H2 SURVIVES).')
    p('')
    p('  P19\'s import-content ratio, COMPUTED from the same object: q_iad_xres / q_iad_xoth = '
      '%.3f' % (P['q_iad_xres'] / P['q_iad_xoth']))
    p('  (< 0.5 is what "less than half the content per dollar" means; the resource weight is '
      'w_x_res = %.4f)' % P['w_x_res'])
    cP, gP = prod_path('eps_i', 'consumption_pct'), prod_path('eps_i', 'gdp_pct')
    cpk, cq = argmax_abs(cP); gpk, gq = argmax_abs(gP)
    cq_r = [abs(cP[q_ - 1] / gP[q_ - 1]) for q_ in (gq, cq)]
    p('  P16\'s C/GDP ratio, COMPUTED: peak-to-peak %.4f (C @Q%d, GDP @Q%d); same-quarter Q%d %.4f, '
      'Q%d %.4f -- %s' % (abs(cpk / gpk), cq, gq, gq, cq_r[0], cq, cq_r[1],
                          'they BRACKET it' if min(cq_r) <= abs(cpk / gpk) <= max(cq_r)
                          else '⚠ they do NOT bracket it'))
    if resid > 0.01:
        fails.append('P4/STOP: the theta_rer_com identity leaves %.2f %% unexplained (> 1 %%) -- a '
                     'second permanent channel exists and P18 would be an attribution' % (100 * resid))
    p('')

    # the two NO-TICKET objects, said plainly ---------------------------------------------------
    p('-' * 94)
    p('THE TWO OBJECTS THAT GET NO TICKET, AND WHY')
    p('-' * 94)
    h1, h2, pk, q, atH, s_pk, s_H = hres[('eps_tot_perm', 'gdp_pct')]
    lo, hi, srctxt = bands[('eps_tot_perm', 'gdp_pct')]
    p('  eps_tot_perm / gdp_pct  -- OBJECT-MISMATCH (horizon), MEASURED, not asserted.')
    p('    production %+0.4f @Q%d, but %+0.4f at the peers\' own horizon Q%d -- side %s vs %s.'
      % (pk, q, atH, H, s_H, s_pk))
    p('    The band\'s own source says so in advance: "%s"' % srctxt[:96])
    p('    So the "TOO-LARGE" the direction test consumes is a property of reading a PERMANENT')
    p('    shock at Q%d against a TEMPORARY shock\'s peak. At the comparator\'s horizon the sign is'
      % q)
    p('    OPPOSITE. This is the P40 C4 category -- a SCORING object mismatch, not a production')
    p('    defect -- and no production ticket may be filed on it. NO NEW P-ENTRY.')
    p('')
    v = prod_path('eps_s', 'unemployment_rate_pp'); u, uq = argmax_abs(v)
    g = prod_path('eps_s', 'gdp_pct'); gg, gq = argmax_abs(g)
    ulo, uhi, usrc = bands[('eps_s', 'unemployment_rate_pp')]
    glo, ghi, gsrc = bands[('eps_s', 'gdp_pct')]
    # FR-BDF is the ONLY source on the u leg, and its own gdp number is quoted in the gdp source.
    frb_u = float(uhi)
    mfr = re.search(r'FR-BDF\s+(-?[0-9.]+)', gsrc)
    frb_g = float(mfr.group(1)) if mfr else None
    p('  eps_s / unemployment_rate_pp -- NO TICKET: the one named candidate is direction-REJECTED,')
    p('    and the residual excess is mostly the GDP leg\'s own position INSIDE its band.')
    p('    u    production %+0.4f @Q%d  vs the band %s..%s (a POINT: "%s")'
      % (u, uq, ulo, uhi, usrc[:60]))
    p('    gdp  production %+0.4f @Q%d  vs %s..%s  -> %s'
      % (gg, gq, glo, ghi, side(gg, glo, ghi)))
    if frb_g:
        rg, ru = abs(gg / frb_g), abs(u / frb_u)
        rr = ru / rg
        import math
        shr = math.log(rg) / math.log(ru)
        p('    Against the SAME source on both legs (FR-BDF gdp %+0.3f, u %+0.3f):' % (frb_g, frb_u))
        p('      gdp %.3fx  x  (u/gdp ratio) %.3fx  =  u %.3fx   [%.4f/%.4f vs %.4f/%.4f]'
          % (rg, rr, ru, u, gg, frb_u, frb_g))
        p('      => %.0f %% of the LOG excess on the u leg is the GDP leg, which its OWN band'
          % (100 * shr))
        p('         (%s..%s, spanning %.2f) scores INSIDE. The u band is one model\'s single point.'
          % (glo, ghi, abs(float(ghi) - float(glo))))
        if abs(rg * rr - ru) > 1e-6:
            fails.append('the u/gdp decomposition does not multiply back to the measured ratio')
        # ⚠ THE RATIO ABOVE IS PEAK-TO-PEAK AND THE TWO PEAKS ARE AT DIFFERENT QUARTERS (Q%d, Q%d)
        # -- a magnitude comparison across quarters, the §6.3 trap. FR-BDF publishes one number per
        # leg and no path, so peak-to-peak is the only object available on that side; on THIS side
        # the same ratio at a COMMON quarter is computable, so it is printed rather than assumed
        # away. If the same-quarter ratios straddle the peak-to-peak one, the statement is robust.
        p('      ⚠ peak-to-peak across DIFFERENT quarters (u @Q%d, gdp @Q%d): FR-BDF publishes one'
          % (uq, gq))
        p('        number per leg and no path, so that is the only object on their side. On OURS,')
        cq = [abs(v[qq - 1] / g[qq - 1]) for qq in (gq, uq)]
        p('        production\'s own u/gdp at a COMMON quarter: %s'
          % ', '.join('Q%d %.3f' % (qq, r) for qq, r in zip((gq, uq), cq)))
        p('        peak-to-peak u/gdp = %.3f, and the two same-quarter readings %s it (%.3f, %.3f)'
          % (abs(u / gg), 'BRACKET' if min(cq) <= abs(u / gg) <= max(cq) else '⚠ do NOT bracket',
             min(cq), max(cq)))
    p('    N-LFP (the participation leg) is proposed above and REJECTED on direction: it DAMPS the')
    p('    measured rate. NO NEW P-ENTRY; the object is recorded CONDITIONALLY INHERITED on')
    p('    eps_s/gdp_pct, which is INSIDE its band and carries no ticket either.')
    p('')

    # ---- C3 regression -----------------------------------------------------------------------
    p('-' * 94)
    p('C3 REGRESSION -- the 6 objects §1.-361 already FILED, re-judged under the widened table')
    p('-' * 94)
    nmoved = 0
    for shock, leg, owner in filed:
        pk = prod_at[(shock, leg)]
        lo, hi, _ = bands.get((shock, leg), ('NA', 'NA', ''))
        meas, _sd = MA.direction(pk, lo, hi)
        still, why = MA.survives(owner, shock, leg, meas)
        # would any NEW entry now also earn it?
        steal = [q2 for q2 in NEW if MA.survives(q2, shock, leg, meas)[0]]
        h1, h2, _pk, q, atH, s_pk, s_H = hres[(shock, leg)]
        p('  %-13s %-24s owner %-4s %-7s  H1 %-5s  H2 %-8s%s'
          % (shock, leg, owner, 'HOLDS' if still else 'LOST',
             'FIRES' if h1 else '.',
             ('.' if not h1 else ('SURVIVES' if h2 else 'KILLS')),
             ('  ⛔ also earned by %s' % ','.join(steal)) if steal else ''))
        if not still:
            nmoved += 1
            fails.append('C3: %s/%s LOST its §1.-361 owner %s' % (shock, leg, owner))
        if steal:
            fails.append('C3: %s/%s is now also earned by %s -- two tickets for one object'
                         % (shock, leg, ','.join(steal)))
        if h1 and h2 is False:
            fails.append('C3/H2: FILED object %s/%s does NOT survive the horizon test -- §1.-361\'s '
                         'ticket rests on a reading artefact and must be re-opened' % (shock, leg))
    p('  %d of %d FILED objects moved owner (0 expected).' % (nmoved, len(filed)))
    p('')

    # ---- W0.3 --------------------------------------------------------------------------------
    p('-' * 94)
    p('W0.3 -- THE HOMELESS OWED ITEM: the PF cell of eps_s/unemployment_rate_pp')
    p('-' * 94)
    p('  §1.-361 routed the PF cell (OPPOSED: twin BELOW the band, production ABOVE) to a TWIN')
    p('  STAGE, and the driver\'s §8 named that stage as 3.8C -- "measure it there". §1.-369 then')
    p('  put 3.8C BLOCKED, so the item has no home.')
    p('')
    p('  MEASURED, not asserted: 3.8C\'s own measurement run NEVER REACHED THE PF LEG. Battery')
    p('  L55A ABORTED at pf_termpe on the row\'s own typed stationary-host wall')
    p('  (research/ecb_ladder_2026-09-02/L55A_evidence/L55A_token_ABORTED.txt: "PF BATTERY:')
    p('  ABORTED", "RB3A PROBE: ABORTED"). So the PF cell was not merely left unrouted by the')
    p('  revert -- it was NOT MEASURABLE in that run either.')
    p('')
    p('  RE-ROUTE: the item stays on 3.8C AND gains a named precondition it did not have --')
    p('  §1.-369(ii)\'s OWED pf_termpe stationary-host wall repair (proposed there, reverted with')
    p('  the row, never re-run). Without that repair a 3.8C re-land aborts the PF leg again and')
    p('  the cell is unmeasurable a second time. Recorded as: BLOCKED on 3.8C, whose own PF leg is')
    p('  blocked on the pf_termpe repair. NOT re-routed to another row: no other ledger row moves')
    p('  the employment basing, and the PF/R0 difference is not evidence that the object is the PF')
    p('  transform -- R22(β) moves R0 too (§1.-369: three of four labour legs flip 0 -> 1).')
    p('')

    p('=' * 94)
    p('ADJUDICATION (ROW 5.3d): %d NEW P-ENTRIES FILED, %d NO TICKET'
      % (sum(1 for k in NEW if verdict[k] == 'FILE'),
         2 + sum(1 for k in NEW if verdict[k] != 'FILE')))
    for pid in sorted(NEW):
        E = NEW[pid]
        p('   %-9s %-6s %-13s %-24s  %s'
          % (verdict[pid], pid, E['obj'][0], E['obj'][1], E['head'][:44]))
    p('   %-9s %-6s %-13s %-24s  %s' % ('NO TICKET', '--', 'eps_tot_perm', 'gdp_pct',
                                        'OBJECT-MISMATCH (horizon), MEASURED'))
    p('   %-9s %-6s %-13s %-24s  %s' % ('NO TICKET', 'N-LFP', 'eps_s', 'unemployment_rate_pp',
                                        'the one candidate is direction-REJECTED'))
    p('')
    for f in fails:
        p('  ⛔ %s' % f)
    p('P-ENTRIES: %s' % ('PASS' if not fails else 'FAIL (%d control finding(s))' % len(fails)))

    open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
    print('\n'.join(out))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
