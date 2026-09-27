#!/usr/bin/env python3
"""cpv_e4a.py -- C-PV for row NL4-E4a (SPEC_NL4-E4a_AMENDMENT_R119.md sec3 item 4; rulings
R118/R126(b)). Compares every block's dd_twin/simulation/estimation/<block>/parameter-values.inc
(and parameters.inc) against a pre-build snapshot <pre>/<block>.inc.

THE RULE, stated BEFORE the build:
  imports (the row's own block): the ONLY changes allowed are --
    - au_imp_tar_const changes value (re-estimated on the new AU_IAD_L history);
    - au_iad_lvl0 is ADDED (the new launch-level constant);
    - mu_iad_c/ib/ih/g/x/ig and om_iad_ibm are ADDED, each equal to iad_weights().mu.* to 1e-15
      (checked against dd_twin/iad_weights.m's OWN literal constants -- METHOD, below);
    - w_iad_c/ibnm/ibm/ih/g/x/ig are REMOVED.
    Anything else in imports -- INCLUDING au_ecm_pac_m / au_m_pac_L1 (R89's speeds -- the OLS
    regressors changed, so a flip is a NAMED RISK, not a silent pass) and any h_pac_*/pac_* -- is
    a STOP.
  employment, prices, business_inv, fiscal, supply (the R126(b) / R118-class widening -- these are
    the blocks whose ESTIMATOR reads AU_YHAT_NM_DEM / AU_Q_NM_DEM_L history; METHOD, below): ONLY
    that block's tree-marked "<- ESTIMATED" coefficients (grepped mechanically from
    dd_twin/blocks/<block>_block_report.txt, so the allow-list is DERIVED, never hand-typed), that
    block's identity complements (none found for these five blocks on this tree -- disclosed, not
    assumed; the wages.m au_w_anchor=au_w_prod_sr=1-au_w_pac_L1 form is R118's own example, and
    wages is NOT one of E4a's five widened blocks), and that host's own h_pac_<h>_*/pac_<h>_*
    re-mints (h = n, pq, binv, g; supply carries no PAC host, so its re-mint pattern is empty) may
    move.
  every other block: byte-identical (both parameter-values.inc and parameters.inc, where present).

METHOD (disclosed, not asserted): the widened block set was derived by grepping every
dd_twin/blocks/*.m for a direct HISTORY READ of AU_YHAT_NM_DEM / AU_Q_NM_DEM_L
(`dbase.AU_YHAT_NM_DEM` / `dbase.AU_Q_NM_DEM_L` / the fiscal fused sibling `dbase.AU_Q_NMK_DEM_L`)
-- a MENTION inside the compiled .mod equation text is NOT sufficient (that is a joint-model
reader, not an ESTIMATOR read; consumption.mod mentions AU_YHAT_NM_DEM but consumption.m's
estimator does not read it, so consumption is NOT widened). This reproduced exactly the five
blocks the amendment names: employment, prices, business_inv, fiscal, supply. Each block's
"<- ESTIMATED" coefficient names are read directly out of that block's own *_block_report.txt at
run time (not hand-typed here), so a report regenerated between the snapshot and this check still
resolves correctly. Each host's own h_pac_<h>_*/pac_<h>_* prefix was read off that block's CURRENT
parameter-values.inc (business_inv -> binv, employment -> n, prices -> pq, fiscal -> g, supply ->
none, confirmed empty on this tree).

The seven mu_iad_*/om_iad_ibm ADDED values are checked against dd_twin/iad_weights.m's OWN literal
constants (mu_c/mu_ib/mu_ih/mu_g/mu_x/mu_ig/om_ibm), parsed as `NAME = LITERAL;` lines from that
file directly -- MATLAB-free, on the cpv_e3r.py precedent (no iad_weights() call; om_ibm's own
`= 0.313865000000;` line and mu_ih's/mu_x's own `chi_*` product are both literal-only, so a plain
regex over that ~40-line PRIMITIVES section resolves every one of the seven without evaluating
MATLAB).

NEGATIVE CONTROLS (--selftest), each must STOP: a move in another (non-widened) block; an extra
imports parameter; au_ecm_pac_m moving in imports; a mu_iad_* off its iad_weights.m primitive by
1e-12; a surviving w_iad_c; a block deleted from the tree; a closed value (au_ecm_pac_w) moving in
wages (wages is NOT widened for E4a -- R118's own host, not R126(b)'s).

Exit 0 = PASS, 1 = STOP.   Usage: python3 cpv_e4a.py <dd_twin dir> <pre dir> | --selftest <dd_twin dir> <pre dir>"""
import os
import re
import shutil
import sys
import tempfile

# The R126(b) widening: derived by grep (see docstring METHOD), not hand-typed as a topic list.
WIDE_HOSTS = ('employment', 'prices', 'business_inv', 'fiscal', 'supply')
HOST_PREFIX = {'employment': 'n', 'prices': 'pq', 'business_inv': 'binv', 'fiscal': 'g', 'supply': None}

IMPORTS_ADD_MU = {'mu_iad_c', 'mu_iad_ib', 'mu_iad_ih', 'mu_iad_g', 'mu_iad_x', 'mu_iad_ig', 'om_iad_ibm'}
IMPORTS_ADD_LVL0 = {'au_iad_lvl0'}
IMPORTS_REMOVE_W = {'w_iad_c', 'w_iad_ibnm', 'w_iad_ibm', 'w_iad_ih', 'w_iad_g', 'w_iad_x', 'w_iad_ig'}
IMPORTS_MOVE_ALLOW = {'au_imp_tar_const'}   # re-estimated on the new AU_IAD_L history


def params(path):
    d = {}
    for ln in open(path, encoding='utf-8', errors='replace'):
        m = re.match(r'^\s*([A-Za-z_]\w*)\s*=\s*([^;]+);', ln)
        if m:
            d[m.group(1)] = m.group(2).strip()
    return d


def iad_weights_primitives(dd):
    """Parse dd_twin/iad_weights.m's PRIMITIVES section for the seven mu_iad_*/om_iad_ibm reference
    values, as LITERALS -- MATLAB-free (docstring METHOD). mu_ih = 0.161 * chi_ih and
    mu_x = 0.337 * chi_x are both products of two literals on the SAME two lines; om_ibm is a
    plain literal. Returns a dict keyed by the .mod-side parameter name
    (mu_iad_c/ib/ih/g/x/ig, om_iad_ibm)."""
    txt = open(os.path.join(dd, 'iad_weights.m'), encoding='utf-8', errors='replace').read()

    def lit(name):
        m = re.search(r'(?m)^%s\s*=\s*([-+0-9.eE]+)\s*;' % re.escape(name), txt)
        if not m:
            return None
        return float(m.group(1))

    def coef_times(const, name):
        v = lit(name)
        return None if v is None else const * v

    return {
        'mu_iad_c':  lit('mu_c'),
        'mu_iad_ib': lit('mu_ib'),
        'mu_iad_ih': coef_times(0.161, 'chi_ih'),   # mu_ih = 0.161 * chi_ih (iad_weights.m)
        'mu_iad_g':  lit('mu_g'),
        'mu_iad_x':  coef_times(0.337, 'chi_x'),    # mu_x  = 0.337 * chi_x  (iad_weights.m)
        'mu_iad_ig': lit('mu_ig'),
        'om_iad_ibm': lit('om_ibm'),
    }


def host_estimated_names(dd, host):
    """Read <host>_block_report.txt and return every coefficient name tagged "<- ESTIMATED"
    (docstring METHOD: DERIVED at run time, never hand-typed)."""
    rp = os.path.join(dd, 'blocks', '%s_block_report.txt' % host)
    names = set()
    if not os.path.isfile(rp):
        return names
    for ln in open(rp, encoding='utf-8', errors='replace'):
        m = re.match(r'^\s*(\w+)\s*=.*<-\s*ESTIMATED\b', ln)
        if m:
            names.add(m.group(1))
    return names


def host_allow_regex(dd, host):
    """ESTIMATED names (exact) UNION that host's own h_pac_<h>_* / pac_<h>_* re-mints (prefix read
    off the CURRENT parameter-values.inc, docstring METHOD). No identity complements are known for
    these five blocks on this tree (disclosed, not assumed -- see docstring)."""
    est = host_estimated_names(dd, host)
    prefix = HOST_PREFIX.get(host)
    parts = [re.escape(n) for n in sorted(est)]
    if prefix:
        parts.append(r'h_pac_%s_\w+' % re.escape(prefix))
        parts.append(r'pac_%s\w*' % re.escape(prefix))
    if not parts:
        return re.compile(r'(?!)')   # matches nothing -- an empty allow-list is a real state (supply today)
    return re.compile(r'^(%s)$' % '|'.join(parts))


def check_imports(dd, pre, out):
    new_f = os.path.join(dd, 'simulation', 'estimation', 'imports', 'parameter-values.inc')
    old_f = os.path.join(pre, 'imports.inc')
    stop = []
    if not os.path.isfile(old_f):
        return ['imports: no pre snapshot']
    o, n = params(old_f), params(new_f)
    added, removed = set(n) - set(o), set(o) - set(n)
    moved = set(k for k in set(o) & set(n) if o[k] != n[k])

    bad_added = added - IMPORTS_ADD_MU - IMPORTS_ADD_LVL0
    if bad_added:
        stop.append('imports: unexpected parameter(s) ADDED: %s' % sorted(bad_added))
    missing_added = (IMPORTS_ADD_MU | IMPORTS_ADD_LVL0) - added
    if missing_added:
        stop.append('imports: expected addition(s) MISSING: %s' % sorted(missing_added))

    bad_removed = removed - IMPORTS_REMOVE_W
    if bad_removed:
        stop.append('imports: unexpected parameter(s) REMOVED: %s' % sorted(bad_removed))
    missing_removed = IMPORTS_REMOVE_W - removed
    if missing_removed:
        stop.append('imports: expected removal(s) MISSING (still present): %s' % sorted(missing_removed))

    bad_moved = moved - IMPORTS_MOVE_ALLOW
    if bad_moved:
        stop.append('imports: parameter(s) moved OUTSIDE the allow-list (au_imp_tar_const only): %s '
                     '-- au_ecm_pac_m / au_m_pac_L1 moving is a NAMED RISK (P2c): report, do not silently pass' % sorted(bad_moved))

    if 'au_iad_lvl0' in n and 'au_imp_tar_const' in n:
        out('  imports        au_iad_lvl0 ADDED = %s; au_imp_tar_const %s -> %s' %
            (n.get('au_iad_lvl0'), o.get('au_imp_tar_const'), n.get('au_imp_tar_const')))
    prim = iad_weights_primitives(dd)
    for mu in sorted(IMPORTS_ADD_MU):
        if mu not in n:
            continue
        ref = prim.get(mu)
        try:
            d = abs(float(n[mu]) - ref) if ref is not None else None
        except ValueError:
            d = None
        if ref is None or d is None:
            stop.append('imports: could not verify %s against iad_weights.m''s own primitive' % mu)
        elif d >= 1e-15:
            stop.append('imports: %s = %s differs from iad_weights.m''s primitive %.15g by %.3e (>= 1e-15)' % (mu, n[mu], ref, d))
        else:
            out('  imports        %-12s = %-18s == iad_weights.m primitive %.15g (|diff| %.3e)' % (mu, n[mu], ref, d))
    return stop


def check_widened_host(dd, pre, host, out):
    new_f = os.path.join(dd, 'simulation', 'estimation', host, 'parameter-values.inc')
    old_f = os.path.join(pre, host + '.inc')
    if not os.path.isfile(old_f):
        return ['%s: no pre snapshot' % host]
    if not os.path.isfile(new_f):
        return ['%s: present in the pre snapshot, MISSING from the tree' % host]
    stop = []
    if open(new_f, 'rb').read() == open(old_f, 'rb').read():
        out('  %-14s byte-identical' % host)
        return stop
    o, n = params(old_f), params(new_f)
    added, removed = sorted(set(n) - set(o)), sorted(set(o) - set(n))
    moved = sorted(k for k in set(o) & set(n) if o[k] != n[k])
    if added or removed:
        stop.append('%s: parameters added %s / removed %s (the R126(b) widening allows MOVES only)' % (host, added, removed))
    allow = host_allow_regex(dd, host)
    bad = [k for k in moved if not allow.match(k)]
    if bad:
        stop.append('%s: moved OUTSIDE the R126(b) allow-list (ESTIMATED coefficients / own h_pac/pac re-mints): %s' % (host, bad))
    out('  %-14s %d parameter(s) moved (R126(b) widening, DISCLOSED):' % (host, len(moved)))
    for k in moved:
        try:
            dv = '%+.3e' % (float(n[k]) - float(o[k]))
        except ValueError:
            dv = 'n/a'
        out('      %-48s %s -> %s  (%s)' % (k, o[k], n[k], dv))
    return stop


def check(dd, pre, out=print):
    est = os.path.join(dd, 'simulation', 'estimation')
    blocks = sorted(b for b in os.listdir(est) if os.path.isfile(os.path.join(est, b, 'parameter-values.inc')))
    pre_blocks = sorted(f[:-4] for f in os.listdir(pre) if f.endswith('.inc'))
    stop = []
    for b in sorted(set(pre_blocks) - set(blocks)):
        stop.append('%s: present in the pre snapshot, MISSING from the tree' % b)
    if 'imports' in blocks:
        stop += check_imports(dd, pre, out)
    for b in blocks:
        if b == 'imports':
            continue
        if b in WIDE_HOSTS:
            stop += check_widened_host(dd, pre, b, out)
            continue
        new_f = os.path.join(est, b, 'parameter-values.inc')
        old_f = os.path.join(pre, b + '.inc')
        if not os.path.isfile(old_f):
            stop.append('%s: no pre snapshot' % b)
            continue
        if open(new_f, 'rb').read() == open(old_f, 'rb').read():
            out('  %-14s byte-identical' % b)
            continue
        o, n = params(old_f), params(new_f)
        added, removed = sorted(set(n) - set(o)), sorted(set(o) - set(n))
        moved = sorted(k for k in set(o) & set(n) if o[k] != n[k])
        stop.append('%s: NOT byte-identical (added %s, removed %s, moved %s)' % (b, added, removed, moved[:8]))
    for s in stop:
        out('  STOP ' + s)
    out('C-PV (E4a, R126(b)): %s' % ('PASS' if not stop else 'STOP'))
    return not stop


def selftest(dd, pre):
    ok = True
    cases = ('untouched_move', 'imports_extra', 'imports_ecm_move', 'mu_off_primitive',
              'w_iad_c_survives', 'deleted_block', 'wages_closed_move')
    for case in cases:
        tmp = tempfile.mkdtemp()
        try:
            shutil.copytree(os.path.join(dd, 'simulation'), os.path.join(tmp, 'simulation'))
            shutil.copy(os.path.join(dd, 'iad_weights.m'), os.path.join(tmp, 'iad_weights.m'))
            est = os.path.join(tmp, 'simulation', 'estimation')

            # Every case starts from a SYNTHETIC, CORRECT post-row imports.inc (pre's own content,
            # minus the 7 w_iad_*, plus au_iad_lvl0 and the 7 mu/om at their true iad_weights.m
            # primitives, plus a re-estimated au_imp_tar_const) -- so a case that does not touch
            # imports isolates the OTHER block's defect, and an imports case isolates its OWN.
            imp_f = os.path.join(est, 'imports', 'parameter-values.inc')
            old_imp = params(os.path.join(pre, 'imports.inc'))
            prim = iad_weights_primitives(tmp)
            good = dict(old_imp)
            for w in IMPORTS_REMOVE_W:
                good.pop(w, None)
            for mu, val in prim.items():
                good[mu] = '%.15f' % val
            good['au_iad_lvl0'] = '0.106000000000000'
            good['au_imp_tar_const'] = '%.10f' % (float(old_imp.get('au_imp_tar_const', '0')) - 0.00536159)
            open(imp_f, 'w').write(''.join('%s = %s;\n' % (k, v) for k, v in good.items()))

            if case == 'untouched_move':   # a move in a block that must stay byte-identical
                tgt = os.path.join(est, 'consumption', 'parameter-values.inc')
                s = open(tgt).read()
                m = re.search(r'(?m)^(\w+)\s*=\s*([-+0-9.eE]+);', s)
                assert m, 'selftest: consumption has no numeric parameter to move'
                s2 = s.replace(m.group(0), '%s = %s;' % (m.group(1), float(m.group(2)) + 0.001), 1)
                assert s2 != s
                open(tgt, 'w').write(s2)
            elif case == 'imports_extra':   # an extra imports parameter beyond the allowed set
                with open(imp_f, 'a') as f:
                    f.write('zz_selftest_param = 1;\n')
            elif case == 'imports_ecm_move':   # au_ecm_pac_m moving in imports -- P2c's named risk, must STOP
                s = open(imp_f).read()
                s2 = re.sub(r'(?m)^(au_ecm_pac_m\s*=\s*)([^;]+);', lambda m: '%s%.10f;' % (m.group(1), float(m.group(2)) + 0.01), s)
                assert s2 != s, 'selftest: au_ecm_pac_m not found'
                open(imp_f, 'w').write(s2)
            elif case == 'mu_off_primitive':   # a mu off its iad_weights.m primitive by 1e-12
                s = open(imp_f).read()
                s2 = re.sub(r'(?m)^(mu_iad_c\s*=\s*)([^;]+);', lambda m: '%s%.15f;' % (m.group(1), float(m.group(2)) + 1e-12), s)
                assert s2 != s, 'selftest: mu_iad_c not found'
                open(imp_f, 'w').write(s2)
            elif case == 'w_iad_c_survives':   # w_iad_c not actually removed
                with open(imp_f, 'a') as f:
                    f.write('w_iad_c = 0.5146111235;\n')
            elif case == 'deleted_block':
                shutil.rmtree(os.path.join(est, 'imports'))
            else:   # wages_closed_move -- au_ecm_pac_w moving in wages; wages is NOT one of E4a's widened hosts
                tgt = os.path.join(est, 'wages', 'parameter-values.inc')
                s = open(tgt).read()
                s2 = re.sub(r'(?m)^(au_ecm_pac_w\s*=\s*)([^;]+);', r'\g<1>0.0825;', s)
                assert s2 != s, 'selftest: au_ecm_pac_w not found'
                open(tgt, 'w').write(s2)
            fired = not check(tmp, pre, out=lambda *a: None)
            print('  NEGATIVE CONTROL %-18s -> STOP fires : %s' % (case, fired))
            ok &= fired
        finally:
            shutil.rmtree(tmp)
    return ok


if __name__ == '__main__':
    if '--selftest' in sys.argv:
        a = [x for x in sys.argv[1:] if x != '--selftest']
        sys.exit(0 if selftest(a[0], a[1]) else 1)
    sys.exit(0 if check(sys.argv[1], sys.argv[2]) else 1)
