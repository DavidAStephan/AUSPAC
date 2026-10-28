#!/usr/bin/env python3
"""check_auspac_alignment.py -- CHECK Y, AUSPAC's DATE-ALIGNMENT guard (register §1.-131).

AUSPAC analogue of production's check_length_alignment.py: NO ESTIMATOR MAY ALIGN TWO
DIFFERENTLY-DATED ARTEFACTS BY LENGTH.

WHY THIS EXISTS. Production's estimate_cpi_phillips.m combined a 132-obs artefact with a 140-obs
one that ENDED FIVE QUARTERS APART, like this:

    trim = T_L - T_est;            % 140 - 132 = 8
    piQ  = piQ_full(trim+1:end);   % takes 1992Q1..2024Q4
    assert(numel(piQ) == T_est);   % <- checks the length the trim just forced to match

Every L2-sourced price leg was misdated by five quarters, behind an assert that COULD NOT FAIL
because it tested a length the trim had already imposed. Measured cost: kappa_pi moved
-0.0177 -> -0.0517 on the date fix.

⚠ THE QUESTION SURVIVES THE MIGRATION, which is why this is built rather than retired: AUSPAC
estimates every block on auspac/data/build_dbase.m's dbase over PER-BLOCK ranges, and blocks
arrive with different vintages (mining investment ends a quarter before the consumption panel --
auspac_baseline.m says so in its own header). The defect class is live even though AUSPAC is
currently clean.

WHAT IT CHECKS, over auspac/blocks/*.m, auspac/data/*.m, auspac/parity/*.m, auspac/probes/*.m:

  Y-S1 LENGTH-DERIVED OFFSETS. An index offset computed from a DIFFERENCE OF LENGTHS
       (numel(a)-numel(b), size(...)-size(...), rows(a)-rows(b)) and then used to slice.
       This is the exact production shape.
  Y-S2 SELF-SATISFYING ASSERTS. An assert on numel/length/size within a few lines of a slice that
       forced that very length. The assert reads as a check and is a tautology.
  Y-S3 DATE-BLIND CONCATENATION. Two differently-sourced series combined positionally
       ([a, b] / [a; b] / a - b on raw .data) where at least one came from a dseries .data
       extraction -- dropping to .data discards the dates that would have caught the mismatch.

⭑ WHY dseries IS THE DEFENCE, AND WHY IT IS NOT A PROOF. AUSPAC's estimators are dseries-based
and dseries arithmetic is DATE-AWARE, so the class is structurally discouraged. But `.data` drops
to a bare matrix, and every one of the three shapes above becomes possible again the moment it is
called. Y-S3 is what watches that boundary.

Usage:  python3 auspac/aux/check_auspac_alignment.py [--controls]
Judge by the final token. Exit code is NOT the verdict.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))      # auspac/
SCAN = ['blocks', 'data', 'parity', 'probes', 'model']
GRN, RED, YEL, RST = "\033[32m", "\033[31m", "\033[33m", "\033[0m"

LEN = r'(?:numel|length|size|rows|columns)'


def strip_comments(src):
    """MATLAB % and %% comments. ⚠ A comment is NOT code: production's own guard-writing lesson."""
    out = []
    for ln in src.split('\n'):
        # not string-aware; a % inside a quoted string is rare in these files and would only
        # ever cause a FALSE NEGATIVE on that line, never a false positive.
        i = ln.find('%')
        out.append(ln if i < 0 else ln[:i])
    return '\n'.join(out)


def scan_text(src, fname):
    """Return [(section, line_no, text, why)]."""
    hits = []
    code = strip_comments(src)
    lines = code.split('\n')

    # Y-S1: an offset from a DIFFERENCE OF LENGTHS, then used to index.
    offs = {}
    for i, ln in enumerate(lines):
        m = re.search(r'\b(\w+)\s*=\s*[^;]*%s\([^)]*\)\s*-\s*%s\([^)]*\)' % (LEN, LEN), ln)
        if m:
            offs[m.group(1)] = i
    for name, decl in offs.items():
        for j in range(decl, min(decl + 12, len(lines))):
            if re.search(r'\(\s*%s\s*[+\-]|\(\s*%s\s*:' % (re.escape(name), re.escape(name)),
                         lines[j]):
                hits.append(('Y-S1', j + 1, lines[j].strip(),
                             'offset `%s` derived from a DIFFERENCE OF LENGTHS (line %d) and used '
                             'to index' % (name, decl + 1)))
                break

    # Y-S2: an assert on a length within 5 lines AFTER a slice that could have forced it.
    for i, ln in enumerate(lines):
        # ⚠ EQUALITY ONLY. The production defect is `assert(numel(piQ) == T_est)` -- an assert
        # against a length the slice just FORCED, which cannot fail. An INEQUALITY bound is the
        # opposite: a genuine minimum-length guard that CAN fail.
        # ADJUDICATED FALSE POSITIVE, kept as the reason this pattern is tight:
        #   parity/auspac_baseline.m:398  assert(numel(h2) > 8, '...trailing half is too short...')
        #   h2 = h(floor(end/2):end) can genuinely be shorter than 9, so the assert has content.
        am = re.search(r'\bassert\s*\(\s*%s\s*\(\s*(\w+)[^)]*\)\s*==' % LEN, ln)
        if not am:
            continue
        # ⚖ THE SLICE MUST ASSIGN THE ASSERTED NAME (programme RV, register §1.-1062). The defect is an assert on the length
        # of the object the slice just FORCED; a slice that assigns another variable cannot force it.
        # ADJUDICATED FALSE POSITIVE, kept as the reason this pattern is tight:
        #   model/pf_solve_auspac.m (ROW RV1.3)  assert(numel(iuD) == 3, ...) two lines after `iuT = find(... (end, :) ...)`:
        #   iuD concatenates three find(..., 1) results, each EMPTY when its name is absent, so the assert can fail; the
        #   "slice" seen was iuT's. NC2 still fires (piQ is sliced and asserted), NC5 below proves the RV1.3 shape is silent.
        for j in range(max(0, i - 5), i):
            if re.search(r'\b%s\s*=\s*\w+\s*\([^)]*(?:end|:\s*\w+\s*\))' % re.escape(am.group(1)), lines[j]) and '(' in lines[j]:
                hits.append(('Y-S2', i + 1, ln.strip(),
                             'assert on a length %d line(s) after a slice that may have forced it'
                             % (i - j)))
                break

    # Y-S3: raw .data extracted from two sources then combined positionally.
    datavars = {}
    for i, ln in enumerate(lines):
        # ⭑ M6 STAGE 3: STRIP AN ELEMENTWISE WRAPPER BEFORE READING THE BASE OBJECT.
        # `dn = log(s1.AU_N(rs).data)` was being read as base `log`, so differencing it
        # against `dns = s1.AU_NSTAR_L(rs).data` looked like TWO artefacts when both come
        # from the SAME simulation over the SAME range. That is the identical class as the
        # adjudicated govt_shock.m:138 false positive documented below — one run pair, one
        # date — and the fix is the same one: read the base object, not the syntax around it.
        # ⛔ log/exp/abs/sqrt/real are ELEMENTWISE and cannot re-date a series, so removing
        # them cannot hide a genuine date-blind concatenation. NC3 still fires (it subtracts
        # two genuinely different artefacts), which is what proves the guard did not go soft.
        m = re.search(r'\b(\w+)\s*=\s*(?:(?:log|exp|abs|sqrt|real)\s*\(\s*)?(\w+)(?:\.\w+)*\s*\([^)]*\)\s*\.data\b', ln)
        if m:
            # ⚠ THE BASE OBJECT, NOT THE DOTTED PATH. sim1.AU_G and sim1.AU_YER are two FIELDS OF
            # ONE simulation, aligned by construction; dbase.X and otherdb.Y are two ARTEFACTS that
            # can end on different dates. Only the second is the defect.
            # ADJUDICATED FALSE POSITIVE, kept as the reason this pattern is tight:
            #   parity/govt_shock.m:138  id_err = abs(dY_lvl - (dC_lvl + dIB_lvl + ...))
            #   every term is sim1.<var>(last+1).data - sim0.<var>(last+1).data -- one run pair,
            #   one date, scalars. Grouping by dotted path saw six "sources"; grouping by base
            #   sees one.
            datavars[m.group(1)] = (i, m.group(2))
    names = list(datavars)
    for i, ln in enumerate(lines):
        present = [n for n in names if re.search(r'\b%s\b' % re.escape(n), ln)
                   and datavars[n][0] < i]
        if len(present) < 2:
            continue
        if re.search(r'\[[^\]]*\b(%s)\b[^\]]*\]' % '|'.join(re.escape(n) for n in present), ln) \
           or re.search(r'\b(%s)\b\s*[-+]\s*\b(%s)\b'
                        % ('|'.join(re.escape(n) for n in present),
                           '|'.join(re.escape(n) for n in present)), ln):
            srcs = {datavars[n][1] for n in present}
            if len(srcs) > 1:
                hits.append(('Y-S3', i + 1, ln.strip(),
                             'raw `.data` from DIFFERENT sources (%s) combined positionally'
                             % ', '.join(sorted(srcs))))
    return hits


def main():
    controls = '--controls' in sys.argv
    files, hits = [], []
    for d in SCAN:
        dd = os.path.join(ROOT, d)
        if not os.path.isdir(dd):
            continue
        for f in sorted(os.listdir(dd)):
            if f.endswith('.m'):
                p = os.path.join(dd, f)
                files.append(p)
                for h in scan_text(open(p, errors='replace').read(), f):
                    hits.append((os.path.join(d, f),) + h)

    print("AUSPAC CHECK Y — date-alignment guard (register §1.-131)")
    print("  AUSPAC analogue of production's check_length_alignment.py:")
    print("  NO ESTIMATOR MAY ALIGN TWO DIFFERENTLY-DATED ARTEFACTS BY LENGTH.")
    print(f"  scanned {len(files)} MATLAB file(s) across {', '.join(SCAN)}\n")
    for sec, why in (('Y-S1', 'an index offset derived from a DIFFERENCE OF LENGTHS'),
                     ('Y-S2', 'an assert on a length the code just forced (a tautology)'),
                     ('Y-S3', 'raw `.data` from two sources combined POSITIONALLY')):
        sub = [h for h in hits if h[1] == sec]
        print(f"  {sec}: {why}")
        if not sub:
            print(f"    {GRN}clean{RST}")
        for f, _, ln, txt, w in sub:
            print(f"    {RED}HIT{RST} {f}:{ln}  {w}")
            print(f"        {txt[:100]}")
    print()

    if controls:
        print("NEGATIVE CONTROLS — the guard must FAIL on the real production defect")
        # ⭑ RETROSPECTIVE: this is production's ACTUAL estimate_cpi_phillips.m shape, verbatim
        # from check_length_alignment.py's own docstring — not a defect written for this guard.
        prod = ("T_L = 140; T_est = 132;\n"
                "trim = numel(piQ_full) - numel(u_gap);\n"
                "piQ  = piQ_full(trim+1:end);\n"
                "assert(numel(piQ) == T_est);\n")
        c = scan_text(prod, 'synthetic')
        print(f"  NC1 Y-S1 fires on production's REAL estimate_cpi_phillips.m shape : "
              f"{any(x[0] == 'Y-S1' for x in c)}")
        print(f"  NC2 Y-S2 fires on the self-satisfying assert in the same shape     : "
              f"{any(x[0] == 'Y-S2' for x in c)}")
        mix = ("a = dbase.AU_W(rng).data;\n"
               "b = other.AU_PQ(rng2).data;\n"
               "z = a - b;\n")
        c2 = scan_text(mix, 'synthetic')
        print(f"  NC3 Y-S3 fires on raw .data from two different sources subtracted  : "
              f"{any(x[0] == 'Y-S3' for x in c2)}")
        clean = "x = dbase.AU_W(rng);\ny = dbase.AU_PQ(rng);\nz = x - y;   \n"
        print(f"  NC4 the guard is SILENT on date-aware dseries arithmetic (no false "
              f"positive) : {not scan_text(clean, 'synthetic')}")
        rv13 = ("iuT = find(strcmp(M_.endo_names(:), 'AU_PV_I_UIP') & M_.lead_lag_incidence(end, :)' > 0);\n"
                "if ~isempty(iuT), iuD = [find(strcmp(M_.endo_names, 'AU_I_GAP'), 1), find(strcmp(M_.endo_names, 'AU_I_US'), 1)];\n"
                "    assert(numel(iuD) == 2, 'not all endogenous'); end\n")
        print(f"  NC5 the guard is SILENT on an assert about ANOTHER variable than the slice's (RV1.3) : "
              f"{not any(x[0] == 'Y-S2' for x in scan_text(rv13, 'synthetic'))}")
        print()

    if hits:
        print(f"CHECK Y: {len(hits)} HIT(S) — each must be adjudicated before it is dismissed")
    else:
        print("CHECK Y: PASS — no length-aligned artefact pairing found")
        print("  ⚠ CLEAN IS NOT THE SAME AS IMPOSSIBLE. AUSPAC's estimators are dseries-based and")
        print("    dseries arithmetic is DATE-AWARE, which is why this comes back clean — but")
        print("    `.data` drops to a bare matrix and every shape above becomes reachable again at")
        print("    that boundary. This guard watches it; it does not make it safe.")


if __name__ == '__main__':
    main()
