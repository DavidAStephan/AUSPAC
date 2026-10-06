"""pin_write_census.py -- ROW PP2 (§1.-399): WHICH SCRIPTS WRITE A LIVE dd_twin/aux/*_pin.txt, repo-wide.

⛔ WHY THIS EXISTS AS A FILE RATHER THAN A SENTENCE. FOUR successive censuses in this row were WRONG,
the first three in prose with nothing re-runnable behind it, the fourth in this script:
  v1  a heuristic over dd_twin/ only -> reported `writers~0` for ALL 20 pins, including fx_q1_pos_pin.txt and
      fx_phase_pin.txt which repin_hy_row.m demonstrably writes (control C1, seen to fail);
  v2  line-by-line inspection of THREE candidates, still dd_twin/-scoped -> missed apply_0_7.py, which lives
      in research/ and writes the Check Z pin (control C2, caught by the verifier, not by me);
  v3  repo-wide but idiom-blind -> missed apply_2_3a.py, which os.chdir()s into dd_twin and writes two live
      pins through a save()/edits dict, and understated the legitimate-writer bucket by eleven pairs;
  v4  THIS FILE's first version -> missed IDIOM 5 below (so the two functions that actually write the live FX
      pins were absent) and counted a FIXTURE-ONLY writer as a live one (repin_hy_row_control.m). Caught by
      the verifier. Both are fixed here, and both fixes are IN THE INSTRUMENT, not in the prose around it.
A census that cannot be re-run is a claim, not a measurement. This is the measurement.

IDIOMS COVERED (each was missed by an earlier version):
  i1  a literal pin path inside open/fopen in write or append mode;
  i2  a variable bound to the pin path, then written;
  i3  the chdir-relative save(path, text) / edits[path] patcher idiom;
  i4  sed -i;
  i5  ⭐ A PIN PATH BOUND AT THE CALL SITE AND WRITTEN THROUGH A PARAMETER -- v4's miss. A function whose
      pin path ARRIVES AS AN ARGUMENT (repin_hy_row.m:175 and repin_ruled_row.m:171, both `fopen(pinfile,'w')`)
      writes whatever its callers hand it, and the pin name need never appear in its own body. Resolved by
      finding the call sites and the binding there: monetary_irf.m:398/:437, hyb_monetary_irf.m:552/:590/:621
      and :633/:695, pf_monetary_irf.m:304/:339. ⚠ ATTRIBUTED TO THE CALLEE -- the function that performs the
      write. The callers are counted in their own right, by i1/i2, because they also write the pins directly
      (first-write and append branches), so nothing is double-counted.

FIXTURE EXCLUSION -- v4's FALSE POSITIVE, and it applies to EVERY idiom, not just i5. A write whose path is
built under tempname/tempdir is a TEST FIXTURE, not a live pin. repin_hy_row_control.m and
repin_ruled_row_control.m both drive the REAL repin functions against temp copies NAMED `fx_q1_pos_pin.txt`
(repin_hy_row_control.m:27, :38-40), and v4 reported the first of those as a writer of the live FX pin --
which mattered, because the row's prose then named a control script as one of the writers of a live ratchet.
⚠ That v4 caught one control and not the other was an ACCIDENT of variable case (`fopen(p,...)` matching the
caller's lowercase `p`, while repin_ruled_row_control.m binds an uppercase `P`) -- a reminder that the two
were never distinguished on purpose.

SCOPE: every tracked .py/.m/.sh outside .git, +dirs, and snap_*/snapshot_pre_* copies (which are not live
paths). Run from the repo root. Prints the census, tagged by the idiom that found each pair, and exits 0.
"""
import os, re, sys

PINDIR = os.path.join('dd_twin', 'aux')
pins = sorted(f for f in os.listdir(PINDIR) if f.endswith('_pin.txt'))
# ⚠ THIS FILE IS EXCLUDED FROM ITS OWN SWEEP, and the exclusion is one line and stated. It quotes pin
# names and a `tmpd` fixture binding in the comments above, so it matched its own fixture-disclosure
# test; it writes no pin (nothing in it opens one in write mode), so no count changes. An instrument
# that reports itself is noise.
SELF = os.path.relpath(os.path.abspath(__file__)).lstrip('./')

# ---- the source set -------------------------------------------------------------
SRC = {}
for root, dirs, files in os.walk('.'):
    dirs[:] = [d for d in dirs if d != '.git' and not d.startswith('+')]
    if 'snap_' in root or 'snapshot_pre_' in root:
        continue
    for fn in files:
        if not fn.endswith(('.py', '.m', '.sh')):
            continue
        p = os.path.join(root, fn).lstrip('./')
        if p == SELF:
            continue
        try:
            SRC[p] = open(p, encoding='utf-8', errors='ignore').read()
        except OSError:
            continue

FIXTURE = re.compile(r'\btempname\b|\btempdir\b|\bmkdtemp\b|TemporaryDirectory')


def fixture_vars(t):
    """Variable names bound to a temp-directory expression (e.g. `tmpd = tempname`)."""
    return {m.group(1) for m in re.finditer(r'(\w+)\s*=\s*([^\n;]*)', t) if FIXTURE.search(m.group(2))}


def bind_map(t):
    """pin -> {variable names bound to a path containing it}, FIXTURE paths excluded."""
    fx = fixture_vars(t)
    out = {}
    for q in pins:
        if q not in t:
            continue
        got = set()
        for m in re.finditer(r'(\w+)\s*=\s*([^\n]*%s[^\n]*)' % re.escape(q), t):
            rhs = m.group(2)
            if FIXTURE.search(rhs) or any(re.search(r'\b%s\b' % re.escape(f), rhs) for f in fx):
                continue          # a fixture copy that merely SHARES the pin's filename
            got.add(m.group(1))
        if got:
            out[q] = got
    return out


BINDS = {p: bind_map(t) for p, t in SRC.items()}
rows = {}                                     # (script, pin) -> {idiom tags}


def add(p, q, idiom):
    rows.setdefault((p, q), set()).add(idiom)


# ---- i1..i4: the write happens in the same file that names the pin ---------------
for p, t in SRC.items():
    for q in pins:
        if q not in t:
            continue
        qe = re.escape(q)
        for m in re.finditer(r"(open|fopen)\s*\(\s*[^)]*%s[^)]*['\"][wa]\+?['\"]" % qe, t):
            if not FIXTURE.search(m.group(0)):
                add(p, q, 'i1')
        for v in BINDS[p].get(q, ()):
            ve = re.escape(v)
            if re.search(r"(open|fopen)\s*\(\s*%s\b[^)]*['\"][wa]\+?['\"]" % ve, t) \
                    or re.search(r"save\s*\(\s*%s\b" % ve, t):
                add(p, q, 'i2')
        if re.search(r"save\s*\(\s*['\"][^'\"]*%s['\"]" % qe, t) \
                or re.search(r"edits\[\s*['\"][^'\"]*%s['\"]" % qe, t):
            add(p, q, 'i3')
        if re.search(r"sed -i[^\n]*%s" % qe, t):
            add(p, q, 'i4')

# ---- i5: the pin path is bound at the CALL SITE and written through a parameter ---
# Step 1: every MATLAB function that writes one of its own PARAMETERS.
param_writers = []                            # (file, function name, arg index, param name)
for p, t in SRC.items():
    if not p.endswith('.m'):
        continue
    for m in re.finditer(r'^\s*function\b[^\n]*?(\w+)\s*\(([^)]*)\)', t, re.M):
        name = m.group(1)
        params = [a.strip() for a in m.group(2).split(',') if a.strip()]
        for i, a in enumerate(params):
            ae = re.escape(a)
            if re.search(r"fopen\s*\(\s*%s\s*,\s*['\"][wa]\+?['\"]" % ae, t) \
                    or re.search(r"save\s*\(\s*%s\b" % ae, t):
                param_writers.append((p, name, i, a))

# Step 2: every call site, and what the pin-carrying argument is bound to THERE.
i5_sites = []
for cp, ct in SRC.items():
    for (wp, name, idx, pname) in param_writers:
        for cm in re.finditer(r'\b%s\s*\(([^)]*)\)' % re.escape(name), ct):
            line = ct[ct.rfind('\n', 0, cm.start()) + 1:cm.end()]
            if re.match(r'\s*function\b', line):
                continue                      # the declaration is not a call
            args = [a.strip() for a in cm.group(1).split(',')]
            if idx >= len(args):
                continue
            arg = args[idx]
            for q, vs in BINDS[cp].items():
                if arg in vs or q in arg:
                    add(wp, q, 'i5')
                    i5_sites.append((wp, q, cp, ct[:cm.start()].count('\n') + 1, arg))

# ---- report ---------------------------------------------------------------------
keys = sorted(rows)
patch = [k for k in keys if os.path.basename(k[0]).startswith('apply_')]
other = [k for k in keys if k not in patch]
print('PIN-WRITE CENSUS: %d write pair(s) across %d script(s)' % (len(keys), len({p for p, _ in keys})))
print('\nONE-SHOT apply_* PATCHERS (no provenance stamp): %d pair(s) / %d script(s)'
      % (len(patch), len({p for p, _ in patch})))
for p, q in patch:
    print('  %-54s -> %-26s [%s]' % (p, q, ','.join(sorted(rows[(p, q)]))))
print('\nOTHER WRITERS (guards writing their own pin; the parity exhibits\' first-write/append branches;'
      '\nthe two stamped re-pin verbs, reached through i5): %d pair(s) / %d script(s)'
      % (len(other), len({p for p, _ in other})))
for p, q in other:
    print('  %-54s -> %-26s [%s]' % (p, q, ','.join(sorted(rows[(p, q)]))))

print('\nIDIOM 5 CALL SITES (the writer is the CALLEE; the pin is resolved at the caller):')
for wp, q, cp, ln, arg in sorted(set(i5_sites)):
    print('  %-26s <- %-30s :%-5d arg `%s` -> %s' % (os.path.basename(wp), cp, ln, arg, q))

# ⚠ THIS SECTION'S OWN FIRST VERSION UNDER-REPORTED, and the fix is the same shape as i5's. It tested
# per FILE ("does this file have NO clean binding for the pin?"), so a control that ALSO binds the pin's
# bare name for a comparison was hidden -- repin_ruled_row_control.m, which has `F = 'fx_q1_pos_pin.txt'`
# beside its `P = fullfile(tmpd, 'fx_q1_pos_pin.txt')` fixture. The COUNTS were unaffected (neither
# control is a live writer, and neither appears above), but a disclosure that hides half of what it
# excludes is this row's own subject matter. The test is now per BINDING.
print('\nFIXTURE-ONLY writes EXCLUDED (a temp copy sharing a pin\'s filename is not a live pin):')
excl = set()
for p, t in sorted(SRC.items()):
    fx = fixture_vars(t)
    if not fx:
        continue
    for q in pins:
        if q not in t:
            continue
        for m in re.finditer(r'(\w+)\s*=\s*([^\n]*%s[^\n]*)' % re.escape(q), t):
            rhs = m.group(2)
            if FIXTURE.search(rhs) or any(re.search(r'\b%s\b' % re.escape(f), rhs) for f in fx):
                # DEDUPED on (file, pin, variable): a control that builds the same fixture once per
                # case matched eight times, which buries the one fact this section carries.
                excl.add((p, q, m.group(1), ','.join(sorted(fx))))
for p, q, v, fx in sorted(excl):
    print('  %-54s -> %-26s [fixture `%s` via %s]' % (p, q, v, fx))

print('\n⚠ SCOPE LIMIT, stated: a writer reaching a pin through a path these FIVE idioms do not spell'
      '\n  would still be missed -- four earlier versions each missed one, which is why the limit is printed.'
      '\n  i5 resolves an argument only when the CALLER binds it to a literal pin name in one assignment;'
      '\n  a path threaded through two hops, a struct field, or a cell array would not resolve.'
      '\n  ⭐ A SIXTH IDIOM IS NAMED BUT NOT SPELLED: a WHOLESALE COPY (shell `cp`, MATLAB `copyfile`,'
      '\n  shutil) can land a pin file without ever opening one by name. Not mechanised here because the'
      '\n  destination is usually a variable directory, so the sweep would report the copy and not the pin.'
      '\n  Today\'s two instances were cleared BY HAND (row PP2\'s verifier read): m4_scratch_build.sh:85'
      '\n  copies into a caller-supplied $SCR it refuses to run against an existing path, and'
      '\n  freeze_parity_record.py copies a RECORD list carrying no *_pin.txt. Neither writes a live pin.')
sys.exit(0)
