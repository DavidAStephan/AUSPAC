#!/usr/bin/env python3
"""cpv_e4b.py -- C-PV for row NL4-E4b (SPEC_NL4-E4b_AMENDMENT.md F7 + sec3 item 5; ruling R129).
Compares every block's auspac/simulation/estimation/<block>/{parameter-values.inc,parameters.inc}
against a pre-build snapshot <pre>/<block>.inc / <pre>/<block>.parameters.inc, AND diffs
auspac/data/dbase_updated.mat pre vs post (a NaN-aware, whole-range comparison of every series,
read with scipy -- v5 .mat NAMES__/DATA__ arrays, the apply_NL4E3.py precedent, no MATLAB run
needed).

THE RULE, derived mechanically and stated BEFORE the build (F7):
  1. CLOSURE (the moved-history set). Seeded with {AU_PI_AU, AU_LOWE_R_FOOD, AU_LOWE_R_EN,
     AU_LOWE_R_RENT, AU_LOWE_R_CORE} and grown to a fixpoint by scanning blocks/prices.m for
     `dbase.<NAME> = ...` assignments whose right-hand side (same source line) names a current
     closure member -- this reproduces the amendment's own reading (prices.m:1746 ->
     AU_PI_AU_NONTRAD, prices.m:2764 -> res_AU_PQ_C) without hand-typing the result.
  2. ADMISSIBLE BLOCKS. A block is admissible (its ESTIMATED coefficients may move) iff a closure
     member is named within a small line-window of one of ITS OWN `pac.estimate.nls(`/`dyn_ols(`
     calls in blocks/<block>.m. This is a DISCLOSED HEURISTIC (proximity-in-source, not a real
     data-flow trace) -- it is a pre-build DIAGNOSTIC that confirms the ∅-admissible-set premise,
     NOT the enforcement gate itself: the enforcement gate below (byte-identity of every
     parameter-values.inc/parameters.inc) cannot be fooled by this heuristic missing a case, since
     it does not consult the heuristic's verdict at all when a block's files are simply compared
     byte-for-byte. Measured on THIS tree: 0 blocks are admissible (prices' own two calls, :2011
     and :2027 on 'AU_PRICE_PAC', name no closure member within +-40 lines either).
  3. A block OUTSIDE the closure's readers (i.e. every block, since the closure has no external
     readers at all on this tree -- checked by grep over every other block's blocks/*.m, excluding
     generated `+namespace` driver.m artefacts and comment-only mentions) is byte-identical, full
     stop, on BOTH parameter-values.inc and parameters.inc.
  4. THE PREDICTED RESULT: allowed parameter moves = EMPTY EVERYWHERE. Every block's
     parameter-values.inc and parameters.inc is byte-identical to its pre snapshot. ONLY prices'
     model.inc and endogenous.inc (equation/variable DECLARATIONS, not values) may change -- these
     two files are read (for information) but never compared for equality.
  5. THE dbase DIFF (data/build_dbase.m + every block's history-side dseries writes): every
     series's WHOLE finite-mask + value vector is compared pre vs post. P4's expected moved set is
     {AU_PI_AU, AU_PI_AU_NONTRAD, res_AU_PQ_C}; the expected ADDED set is the four
     AU_LOWE_R_FOOD/EN/RENT/CORE series. Any OTHER series moving or appearing is a STOP (it
     falsifies the closure this whole method rests on); the expected set moving is printed as a
     disclosure, not a STOP.

NEGATIVE CONTROLS (--selftest), each must STOP (the amendment's SIX parameter negatives, F7/sec3
item 5, plus the dbase-diff's own negative):
  1. a move in an untouched block (employment) -- byte-identity gate.
  2. an extra prices parameter.
  3. h_pac_pq_component1_constant moving in prices (an h_pac_* move).
  4. the closed au_ecm_pac_w moving in wages.
  5. a deleted block.
  6. au_pc_lvl0 moving in prices (a constant built from history that must not move, built from
     AU_P_C_L).
  7. the dbase diff's own negative: an injected move in AU_PI_GAP must be LISTED as an unexpected
     mover (outside the expected/closure set).

Exit 0 = PASS, 1 = STOP.
Usage: python3 cpv_e4b.py <auspac dir> <pre dir> [<pre_dbase.mat> <post_dbase.mat>]
       python3 cpv_e4b.py --selftest <auspac dir> <pre dir>"""
import os
import re
import shutil
import sys
import tempfile

import numpy as np
import scipy.io as sio

SEED = ['AU_PI_AU', 'AU_LOWE_R_FOOD', 'AU_LOWE_R_EN', 'AU_LOWE_R_RENT', 'AU_LOWE_R_CORE']
EXPECTED_MOVED = {'AU_PI_AU', 'AU_PI_AU_NONTRAD', 'res_AU_PQ_C'}
EXPECTED_ADDED = {'AU_LOWE_R_FOOD', 'AU_LOWE_R_EN', 'AU_LOWE_R_RENT', 'AU_LOWE_R_CORE'}
ESTIMATOR_CALL_RE = re.compile(r'pac\.estimate\.nls\(|dyn_ols\(')
PROXIMITY_WINDOW = 40   # +- lines around an estimator call, for the admissible-block heuristic (disclosed, sec above)


# ---------------------------------------------------------------------------------------------- .inc files
def params(path):
    """Parse a `NAME = VALUE;` per-line file (parameter-values.inc). Returns {} if the file does
    not exist or is a single-line `parameters a b c ;` declaration list (parameters.inc, no '=')."""
    d = {}
    if not os.path.isfile(path):
        return d
    for ln in open(path, encoding='utf-8', errors='replace'):
        m = re.match(r'^\s*([A-Za-z_]\w*)\s*=\s*([^;]+);', ln)
        if m:
            d[m.group(1)] = m.group(2).strip()
    return d


def strip_line_comments(txt):
    out = []
    for ln in txt.splitlines():
        i_mod = ln.find('//')
        i_pct = ln.find('%')
        i = min([x for x in (i_mod, i_pct) if x >= 0], default=-1)
        out.append(ln if i < 0 else ln[:i])
    return '\n'.join(out)


# ---------------------------------------------------------------------------------------------- closure (method item 1)
ASSIGN_RE = re.compile(r'^\s*(dbase\.\w+|[A-Za-z_]\w*)\s*=\s*(.+);\s*$')


def _join_continuations(txt):
    """MATLAB's `...` end-of-line continuation joined into one logical line per statement, so a
    multi-line assignment (e.g. prices.m's pic/piau-style wrapped RHS) is seen whole by ASSIGN_RE."""
    out, buf = [], ''
    for ln in txt.splitlines():
        s = ln.rstrip()
        if s.endswith('...'):
            buf += s[:-3] + ' '
        else:
            buf += s
            out.append(buf)
            buf = ''
    if buf:
        out.append(buf)
    return out


def derive_closure(dd):
    """Fixpoint over EVERY assignment in blocks/prices.m (dbase.<field> = ... AND plain local
    var = ...), not just direct dbase.<field> = <literal closure member> lines: the amendment's own
    two targets are each reached through an INTERMEDIATE local (AU_PI_AU_NONTRAD via
    `r26_piau = dbase.AU_PI_AU.data` -> `pinon = (r26_piau - ...)` -> `dbase.AU_PI_AU_NONTRAD =
    dseries(pinon, ...)`; res_AU_PQ_C via a similar `pcq`/`rhs_c` -> `resc` chain), so a same-line
    or same-dbase-write-only sweep MISSES both (measured: an earlier, narrower version of this
    function returned an empty evidence dict on this very tree). Plain local variables also
    entering the closure is HARMLESS for this method's purpose (find_external_readers only cares
    whether a NAME recurs in another block's source, and prices.m's own internal locals like
    `pinon`/`resc`/`r26_piau` are not going to collide with another block's identifiers)."""
    prices_m_path = os.path.join(dd, 'blocks', 'prices.m')
    if not os.path.isfile(prices_m_path):
        return set(SEED), {}
    prices_m = open(prices_m_path, encoding='utf-8', errors='replace').read()
    logical = _join_continuations(strip_line_comments(prices_m))
    closure = set(SEED)
    evidence = {}
    changed = True
    while changed:
        changed = False
        for i, line in enumerate(logical):
            m = ASSIGN_RE.match(line)
            if not m:
                continue
            lhs_raw, rhs = m.group(1), m.group(2)
            lhs = lhs_raw[len('dbase.'):] if lhs_raw.startswith('dbase.') else lhs_raw
            if lhs in closure:
                continue
            if any(re.search(r'\b%s\b' % re.escape(mem), rhs) for mem in closure):
                closure.add(lhs)
                evidence[lhs] = i + 1   # 1-indexed logical-line number, for disclosure
                changed = True
    return closure, evidence


# ---------------------------------------------------------------------------------------------- external readers (method item 3)
def find_external_readers(dd, closure):
    """grep every auspac source for a CODE (non-comment) reference to a closure member, excluding
    prices.mod/prices.m, simulation/estimation/prices/*, parity/auspac_baseline.m, probes/*, any
    generated Dynare `+namespace` directory (compiled-model artefacts, the apply_NL4E4a.py
    precedent for excluding them), and every `model/consumption_joint*.mod` (the COMPILED JOINT
    model, regenerated by build_joint.m from the cherrypicked blocks -- it necessarily references
    a live endogenous variable like AU_PI_AU in many equations by ordinary WIRING, which is a
    different question from "does another block's hand-written ESTIMATOR read this as a history
    input", the one this closure answers; that question can only be asked of hand-written `.m`
    estimator code, never of a generated `.mod` equation list, so `.mod` is excluded from this
    scan's file pattern entirely -- a hand-written `.mod` lives under blocks/, never model/, and
    blocks/prices.mod is already excluded by name above)."""
    pattern = re.compile(r'\b(%s)\b' % '|'.join(re.escape(m) for m in closure))
    excluded_files = {os.path.join('blocks', 'prices.mod'), os.path.join('blocks', 'prices.m')}
    excluded_dirs_prefix = (os.path.join('simulation', 'estimation', 'prices'),
                            os.path.join('parity', 'auspac_baseline.m'),
                            'probes' + os.sep)
    hits = {}
    for root, dirs, files in os.walk(dd):
        dirs[:] = [d for d in dirs if not d.startswith('+') and d != '.git']
        for f in files:
            if not (f.endswith('.m') or f.endswith('.inc')):
                continue
            p = os.path.join(root, f)
            rel = os.path.relpath(p, dd)
            if rel in excluded_files or rel == 'parity/auspac_baseline.m' or rel.startswith('probes' + os.sep) \
                    or rel.startswith(os.path.join('simulation', 'estimation', 'prices')):
                continue
            txt = open(p, encoding='utf-8', errors='replace').read()
            for ln_no, line in enumerate(strip_line_comments(txt).splitlines(), 1):
                m = pattern.search(line)
                if m:
                    hits.setdefault(rel, []).append((ln_no, m.group(1)))
    return hits


# ---------------------------------------------------------------------------------------------- admissible-block heuristic (method item 2, DISCLOSED, not the gate)
def admissible_blocks(dd, closure):
    admissible = {}
    est_dir = os.path.join(dd, 'simulation', 'estimation')
    if not os.path.isdir(est_dir):
        return admissible
    for host in sorted(os.listdir(est_dir)):
        bm = os.path.join(dd, 'blocks', host + '.m')
        if not os.path.isfile(bm):
            continue
        lines = strip_line_comments(open(bm, encoding='utf-8', errors='replace').read()).splitlines()
        call_lines = [i for i, ln in enumerate(lines) if ESTIMATOR_CALL_RE.search(ln)]
        for ci in call_lines:
            window = lines[max(0, ci - PROXIMITY_WINDOW):ci + PROXIMITY_WINDOW]
            for mem in closure:
                if any(re.search(r'\b%s\b' % re.escape(mem), ln) for ln in window):
                    admissible.setdefault(host, set()).add(mem)
    return admissible


# ---------------------------------------------------------------------------------------------- the enforcement gate (method items 3-4): byte-identity, everywhere
def check_inc_files(dd, pre, out):
    est = os.path.join(dd, 'simulation', 'estimation')
    blocks = sorted(b for b in os.listdir(est) if os.path.isdir(os.path.join(est, b)))
    pre_blocks = sorted(f[:-4] for f in os.listdir(pre) if f.endswith('.inc') and not f.endswith('.parameters.inc'))
    stop = []
    for b in sorted(set(pre_blocks) - set(blocks)):
        stop.append('%s: present in the pre snapshot, MISSING from the tree (a deleted block)' % b)
    for b in sorted(set(blocks) - set(pre_blocks)):
        stop.append('%s: present in the tree, MISSING from the pre snapshot' % b)
    for b in blocks:
        if b not in pre_blocks:
            continue
        for fname, suffix in (('parameter-values.inc', '.inc'), ('parameters.inc', '.parameters.inc')):
            new_f = os.path.join(est, b, fname)
            old_f = os.path.join(pre, b + suffix)
            new_exists, old_exists = os.path.isfile(new_f), os.path.isfile(old_f)
            if not old_exists and not new_exists:
                continue
            if old_exists != new_exists:
                stop.append('%s/%s: existence changed (pre=%s post=%s)' % (b, fname, old_exists, new_exists))
                continue
            nb, ob = open(new_f, 'rb').read(), open(old_f, 'rb').read()
            if nb == ob:
                out('  %-14s %-22s byte-identical' % (b, fname))
                continue
            o, n = params(old_f), params(new_f)
            added, removed = sorted(set(n) - set(o)), sorted(set(o) - set(n))
            moved = sorted(k for k in set(o) & set(n) if o[k] != n[k])
            stop.append('%s/%s: NOT byte-identical (added %s, removed %s, moved %s) -- allowed parameter '
                        'moves = EMPTY EVERYWHERE for this row (F7)' % (b, fname, added, removed, moved[:12]))
    return stop


# ---------------------------------------------------------------------------------------------- the dbase diff (method item 5)
def read_dseries_mat(path):
    """v5 dseries .mat: NAMES__ (n,1) object array of length-1 string arrays, DATA__ (T,n) float64
    (the apply_NL4E3.py NAMES__/DATA__ precedent). Returns {name: 1-D float array}."""
    d = sio.loadmat(path)
    names = [n[0] for n in d['NAMES__'][:, 0]]
    data = d['DATA__']
    return {nm: data[:, j] for j, nm in enumerate(names)}


def diff_dbase(pre_mat, post_mat, out):
    pre = read_dseries_mat(pre_mat)
    post = read_dseries_mat(post_mat)
    common = set(pre) & set(post)
    added = sorted(set(post) - set(pre))
    removed = sorted(set(pre) - set(post))
    moved = []
    for nm in sorted(common):
        a, b = pre[nm], post[nm]
        if a.shape != b.shape:
            moved.append(nm)
            continue
        fin_a, fin_b = np.isfinite(a), np.isfinite(b)
        if not np.array_equal(fin_a, fin_b):
            moved.append(nm)
            continue
        if not np.array_equal(a[fin_a], b[fin_b]):
            moved.append(nm)
    out('  dbase diff: %d series moved, %d added, %d removed' % (len(moved), len(added), len(removed)))
    out('    moved:   %s' % moved)
    out('    added:   %s' % added)
    out('    removed: %s' % removed)
    out('    P4 expected moved: %s' % sorted(EXPECTED_MOVED))
    out('    P4 expected added: %s' % sorted(EXPECTED_ADDED))
    unexpected_moved = set(moved) - EXPECTED_MOVED
    unexpected_added = set(added) - EXPECTED_ADDED
    stop = []
    if removed:
        stop.append('dbase diff: series REMOVED (unexpected): %s' % removed)
    if unexpected_moved:
        stop.append('dbase diff: series moved OUTSIDE P4''s expected set: %s' % sorted(unexpected_moved))
    if unexpected_added:
        stop.append('dbase diff: series added OUTSIDE P4''s expected set: %s' % sorted(unexpected_added))
    missing_moved = EXPECTED_MOVED - set(moved)
    missing_added = EXPECTED_ADDED - set(added)
    if missing_moved:
        out('    DISCLOSURE (prediction miss, not a STOP): expected-moved series NOT moved: %s' % sorted(missing_moved))
    if missing_added:
        stop.append('dbase diff: expected-added series NOT added (an R law was not written): %s' % sorted(missing_added))
    return stop, moved, added, removed


# ---------------------------------------------------------------------------------------------- top-level check
def check(dd, pre, pre_mat=None, post_mat=None, out=print):
    closure, evidence = derive_closure(dd)
    out('C-PV (E4b, F7): closure = %s (evidence: %s)' % (sorted(closure), evidence))
    hits = find_external_readers(dd, closure)
    stop = []
    if hits:
        stop.append('external readers of the closure found (falsifies the F7 empty-admissible-set '
                    'premise -- re-derive, do not silently widen): %s' % hits)
    else:
        out('  0 external readers of the closure found outside prices.mod/prices.m/'
            'simulation/estimation/prices/auspac_baseline.m/probes (the F7 premise holds)')
    adm = admissible_blocks(dd, closure)
    out('  admissible-block heuristic (disclosed, NOT the gate): %s' % (adm if adm else '{} (none -- matches F7)'))

    stop += check_inc_files(dd, pre, out)

    if pre_mat and post_mat:
        dstop, moved, added, removed = diff_dbase(pre_mat, post_mat, out)
        stop += dstop

    for s in stop:
        out('  STOP ' + s)
    out('C-PV (E4b): %s' % ('PASS' if not stop else 'STOP'))
    return not stop


# ---------------------------------------------------------------------------------------------- --selftest
def _write_pre_snapshot(dd, pre):
    """Build a pre/ snapshot dir from the CURRENT tree's own files (params + parameters), so every
    selftest case starts from a synthetic-but-correct 'nothing moved' baseline and isolates the ONE
    injected defect."""
    est = os.path.join(dd, 'simulation', 'estimation')
    for b in os.listdir(est):
        pv = os.path.join(est, b, 'parameter-values.inc')
        pp = os.path.join(est, b, 'parameters.inc')
        if os.path.isfile(pv):
            shutil.copy(pv, os.path.join(pre, b + '.inc'))
        if os.path.isfile(pp):
            shutil.copy(pp, os.path.join(pre, b + '.parameters.inc'))


def selftest(dd, pre):
    ok = True
    cases = ('untouched_move', 'prices_extra', 'hpac_move', 'wages_closed_move', 'deleted_block',
              'au_pc_lvl0_move', 'dbase_diff_negative')
    for case in cases:
        tmp = tempfile.mkdtemp()
        try:
            shutil.copytree(os.path.join(dd, 'simulation'), os.path.join(tmp, 'simulation'))
            shutil.copytree(os.path.join(dd, 'blocks'), os.path.join(tmp, 'blocks'))
            est = os.path.join(tmp, 'simulation', 'estimation')

            if case == 'untouched_move':
                tgt = os.path.join(est, 'employment', 'parameter-values.inc')
                s = open(tgt).read()
                m = re.search(r'(?m)^(\w+)\s*=\s*([-+0-9.eE]+);', s)
                assert m, 'selftest: employment has no numeric parameter to move'
                s2 = s.replace(m.group(0), '%s = %s;' % (m.group(1), float(m.group(2)) + 0.001), 1)
                assert s2 != s
                open(tgt, 'w').write(s2)
                fired = not check(tmp, pre, out=lambda *a: None)
            elif case == 'prices_extra':
                tgt = os.path.join(est, 'prices', 'parameter-values.inc')
                with open(tgt, 'a') as f:
                    f.write('zz_selftest_param = 1;\n')
                fired = not check(tmp, pre, out=lambda *a: None)
            elif case == 'hpac_move':
                tgt = os.path.join(est, 'prices', 'parameter-values.inc')
                s = open(tgt).read()
                s2 = re.sub(r'(?m)^(h_pac_pq_component1_constant\s*=\s*)([^;]+);',
                             lambda m: '%s%.10f;' % (m.group(1), float(m.group(2)) + 0.01), s)
                assert s2 != s, 'selftest: h_pac_pq_component1_constant not found'
                open(tgt, 'w').write(s2)
                fired = not check(tmp, pre, out=lambda *a: None)
            elif case == 'wages_closed_move':
                tgt = os.path.join(est, 'wages', 'parameter-values.inc')
                s = open(tgt).read()
                s2 = re.sub(r'(?m)^(au_ecm_pac_w\s*=\s*)([^;]+);', r'\g<1>0.0825;', s)
                assert s2 != s, 'selftest: au_ecm_pac_w not found'
                open(tgt, 'w').write(s2)
                fired = not check(tmp, pre, out=lambda *a: None)
            elif case == 'deleted_block':
                shutil.rmtree(os.path.join(est, 'wages'))
                fired = not check(tmp, pre, out=lambda *a: None)
            elif case == 'au_pc_lvl0_move':
                tgt = os.path.join(est, 'prices', 'parameter-values.inc')
                s = open(tgt).read()
                s2 = re.sub(r'(?m)^(au_pc_lvl0\s*=\s*)([^;]+);',
                             lambda m: '%s%.10f;' % (m.group(1), float(m.group(2)) + 0.01), s)
                assert s2 != s, 'selftest: au_pc_lvl0 not found'
                open(tgt, 'w').write(s2)
                fired = not check(tmp, pre, out=lambda *a: None)
            else:   # dbase_diff_negative -- an injected AU_PI_GAP move must be LISTED as unexpected
                pre_mat = os.path.join(tmp, 'pre.mat')
                post_mat = os.path.join(tmp, 'post.mat')
                names = np.empty((3, 1), dtype=object)
                names[0, 0] = np.array(['AU_PI_AU'])
                names[1, 0] = np.array(['AU_PI_GAP'])
                names[2, 0] = np.array(['AU_Y_GAP'])
                # rows = time (T=2), cols = series (AU_PI_AU, AU_PI_GAP, AU_Y_GAP)
                data_pre = np.array([[1.0, 2.0, 3.0], [1.1, 2.1, 3.1]])
                data_post = np.array([[1.5, 2.0, 3.0], [1.1, 9.9, 3.1]])   # AU_PI_AU expected move, AU_PI_GAP injected (unexpected)
                sio.savemat(pre_mat, {'NAMES__': names, 'DATA__': data_pre})
                sio.savemat(post_mat, {'NAMES__': names, 'DATA__': data_post})
                moved = []
                out = lambda *a: moved.append(a[0]) if a else None
                dstop, mv, ad, rm = diff_dbase(pre_mat, post_mat, lambda *a: None)
                fired = 'AU_PI_GAP' in mv and any('AU_PI_GAP' in s for s in dstop)
        finally:
            shutil.rmtree(tmp)
        print('  NEGATIVE CONTROL %-22s -> STOP fires : %s' % (case, fired))
        ok &= fired
    return ok


if __name__ == '__main__':
    if '--selftest' in sys.argv:
        a = [x for x in sys.argv[1:] if x != '--selftest']
        sys.exit(0 if selftest(a[0], a[1]) else 1)
    args = sys.argv[1:]
    dd_, pre_ = args[0], args[1]
    pre_mat_ = args[2] if len(args) > 2 else None
    post_mat_ = args[3] if len(args) > 3 else None
    sys.exit(0 if check(dd_, pre_, pre_mat_, post_mat_) else 1)
