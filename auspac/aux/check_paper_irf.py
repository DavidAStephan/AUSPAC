#!/usr/bin/env python3
"""check_paper_irf.py -- Check P: the paper's IRF claims vs CURRENT_IRF_PINS.txt.

Motivation (register 1.-56, 2026-08-18). Section 11.1 of the RDP asserted a regime ordering
("full MCE is the deepest regime") that the model had stopped delivering, and
tab_s11_regime_comparison.tex carried a full table of monetary IRF numbers from a superseded
vintage -- output-gap troughs -0.535/-0.489/-0.527 against a live -0.336/-0.325/-0.342. The
table's own note claimed "every row is read from CURRENT_IRF_PINS.txt"; no row was, because
nothing checked. The headline REGIME=0 block (eq:monetary_headline and its table) had drifted
the same way.

That is the documented failure mode of this repo -- a hardcoded baseline silently decoupling --
and the existing guards could not see it: Check F reads the pin file's own provenance, Check G
reads PARAMETER values, Check I reads DIMENSION claims. None reads an IRF number in prose.
This is that guard.

Authority: auspac/ported/CURRENT_IRF_PINS.txt, the frozen copy of archive/pins/CURRENT_IRF_PINS.txt (Check FZ holds them equal).
The claim registry below is EXPLICIT rather than inferred from prose: each entry names the tex
file, a regex capturing the claimed number, and the pin-file quantity it must equal. That keeps
false positives at zero and makes an unguarded claim a visible omission rather than a silent one.

Tolerance is half a unit in the last published digit, so a paper rounding 0.3361 to -0.336 passes
and a genuinely moved number fails.

Exit 0 = PASS, 1 = FAIL.

Run: python3 auspac/aux/check_paper_irf.py   (from the repository root)
"""
import os, re, sys

ROOT = os.getcwd()
PINS = os.path.join(ROOT, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt')
S11 = os.path.join(ROOT, 'documentation', 'rdp', 'sections', 'S11_properties.tex')
TAB = os.path.join(ROOT, 'documentation', 'rdp', 'tables', 'tab_s11_regime_comparison.tex')

NUM = r'[-+]?\d+\.?\d*'


# ----------------------------------------------------------------------------- pin file
def load_pins():
    """Parse CURRENT_IRF_PINS.txt into {(regime, var): (value, quarter)} plus components."""
    if not os.path.exists(PINS):
        sys.exit('check_paper_irf: FATAL missing %s' % PINS)
    txt = open(PINS).read()
    pins, regime = {}, 'R0'
    sec = {'REGIME=0': 'R0', 'full-MCE (REGIME=1)': 'R1', 'HYBRID (REGIME=2)': 'R2'}
    for line in txt.splitlines():
        for key, tag in sec.items():
            if line.startswith('==') and key in line:
                regime = tag
        if '100bp eps_i' not in line:
            continue
        # "yhat_au peak -0.336% @Q7"  /  "ln_Q deep trough -0.3757% @Q7 ; yhat_au trough -0.3419% @Q7"
        for m in re.finditer(r'([A-Za-z_0-9]+)\s+(?:deep\s+)?(?:peak|trough)\s+(%s)\s*%%?\s*(?:pp\s*)?@Q(\d+)' % NUM, line):
            pins[(regime, m.group(1))] = (float(m.group(2)), int(m.group(3)))
    # component + long-rate block emitted by repin_irf's section-11.1 invariant
    for m in re.finditer(r'^\s{4}(VAR|MCE|HYBRID)\s+(%s)\s+(%s)\s+(%s)\s+(%s)\s*$' % (NUM, NUM, NUM, NUM),
                         txt, re.M):
        tag = {'VAR': 'R0', 'MCE': 'R1', 'HYBRID': 'R2'}[m.group(1)]
        for j, v in enumerate(['ln_C', 'ln_IB', 'ln_IH', 'i_10y_ann'], start=2):
            pins[(tag, v)] = (float(m.group(j)), None)
    return pins


# ------------------------------------------------------------------- the claim registry
# (label, tex path, regex with ONE capturing group for the number, pin key, check_quarter)
def registry():
    T, S = TAB, S11
    R = []
    # -- tab_s11_regime_comparison.tex: one row per variable, three regimes across the row
    rows = [
        (r'Output gap \$\\gap\{y\}\^\{au\}\$ \(\\%\)',        'yhat_au'),
        (r'Real GDP \$\\ln Q\$ \(\\%\)',                      'ln_Q'),
        (r'Unemployment gap \$u\^\{gap\}\$ \(pp\)',           'u_gap'),
        (r'Report-only \$u\^\{meas\}_\{rep\}\$ \(pp\)',       'u_meas_rep'),
        (r'Exchange rate \$s\^\{gap\}\$ \(\\%\)',             's_gap'),
        (r'Consumption \$\\ln C\$ \(\\%\)',                   'ln_C'),
        (r'Business investment \$\\ln IB\$ \(\\%\)',          'ln_IB'),
        (r'Dwelling investment \$\\ln IH\$ \(\\%\)',          'ln_IH'),
    ]
    for pat, var in rows:
        for i, reg in enumerate(['R0', 'R1', 'R2']):
            # capture the i-th "& value & @Qn" cell on the line following the row label
            R.append(('tab %s [%s]' % (var, reg), T, pat, var, reg, i))
    # ten-year rate row is in annualised pp, matching repin_irf's component block
    for i, reg in enumerate(['R0', 'R1', 'R2']):
        R.append(('tab i_10y ann [%s]' % reg, T,
                  r'Ten-year rate \$i\^\{10y\}\$ \(pp ann\.\)', 'i_10y_ann', reg, i))
    return R


def row_cells(path, label_pat):
    """Return the numeric cells of the table row whose label matches label_pat."""
    lines = open(path).read().splitlines()
    for i, ln in enumerate(lines):
        if re.search(label_pat, ln):
            blob = ln
            if '\\\\' not in blob and i + 1 < len(lines):
                blob += ' ' + lines[i + 1]
            return [float(x) for x in re.findall(r'&\s*\{?(%s)\}?\s*&' % NUM, blob)]
    return None


def close(a, b):
    """Equal to half a unit in the last published digit of the PAPER's value."""
    s = ('%r' % a)
    dec = len(s.split('.')[1]) if '.' in s else 0
    return abs(a - b) <= 0.5 * 10 ** (-dec) + 1e-12


def main():
    pins = load_pins()
    fails, checked, missing = [], 0, []
    for label, path, pat, var, reg, idx in registry():
        cells = row_cells(path, pat)
        if cells is None or idx >= len(cells):
            missing.append(label)
            continue
        key = (reg, var)
        if key not in pins:
            missing.append('%s (no pin for %s)' % (label, key))
            continue
        paper, (pin, _) = cells[idx], pins[key]
        checked += 1
        if not close(paper, pin):
            fails.append('  %-28s paper %+9.4f  vs  pin %+9.4f' % (label, paper, pin))

    # -- headline REGIME=0 block: eq:monetary_headline
    s11 = open(S11).read()
    head = [(r'\\gap\{y\}\^\{au\}\s*\\;(%s)\\%%' % NUM, 'yhat_au'),
            (r'\\ln Q\s*\\;(%s)\\%%' % NUM, 'ln_Q'),
            (r's\^\{gap\}\s*\\;(%s)\\%%' % NUM, 's_gap')]
    for pat, var in head:
        m = re.search(pat, s11)
        if not m:
            missing.append('eq:monetary_headline %s' % var)
            continue
        paper, (pin, _) = float(m.group(1)), pins[('R0', var)]
        checked += 1
        if not close(paper, pin):
            fails.append('  %-28s paper %+9.4f  vs  pin %+9.4f' % ('headline ' + var, paper, pin))

    print('[paper-irf] Check P: %d claims checked against CURRENT_IRF_PINS.txt' % checked)
    if missing:
        print('  NOTE: %d registry entr(ies) found no claim to check (registry drift?):' % len(missing))
        for m in missing[:8]:
            print('    - %s' % m)
    if fails:
        print('\nPAPER IRF CLAIMS STALE -- %d mismatch(es):' % len(fails))
        print('\n'.join(fails))
        print('\n  The pin file is authoritative. Re-run archive/pins/repin_irf.m, then update the')
        print('  paper -- or, if you are deliberately quoting a superseded vintage, move the number')
        print('  into a [superseded] sentence rather than the live table.')
        return 1
    print('[paper-irf] Check P PASS.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
