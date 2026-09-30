#!/usr/bin/env python3
"""check_appendix_b.py -- coverage + naming bijection for Appendix B (the hand-written
"Full Equation Listing") against the COMPILED model's equation list.

Motivation (register §1.-12 / §1.-14, 2026-08-06): Appendix B claims to list "every equation
in archive/au_pac.mod in closed mathematical form", is hand-written, and was found wrong in 5
of the ~6 equations opened during the Stage P/R prose pass -- including the model's central
consumption PAC equation being ABSENT. Appendices C/D are machine-checked (§5.41); B was not
checked at all. This is the defensible intermediate the 2026-08-07 handoff names: a checker
that verifies COVERAGE and NAMING (every compiled equation has exactly one appendix entry,
no entry names a dead equation), while the maths itself stays hand-written and hand-audited.

Authority: archive/au_pac/model/json/modfile.json -- the Dynare preprocessor's own equation
list (lhs, rhs, [name=...] tags), i.e. the COMPILED model under the default build flags, not
a grep of the .mod. Every authored equation carries a [name=...] tag (373 under REGIME=0
defaults); Dynare-generated AUX_* equations are excluded (they are not authored equations).
Staleness is guarded exactly as check_appendix_tables.py 4.7 does: the au_pac.mod git hash
must match model_object.json's stamp, so a stale compile cannot silently vouch.

Appendix side: documentation/rdp/appendix/B_parts/*.tex. An ENTRY is an equation environment
(equation/multline/align/gather) whose nearest preceding \textit{...} header names the model
variable in its FIRST \texttt{...}. Two authored header styles exist (B00-B02 use the older
untagged style); both are parsed. The entry key is the \texttt name with \_ unescaped; a
diff(...) wrapper is stripped for matching (the PAC short-run equations are tagged by their
level variable, e.g. [name='ln_c_level'] on diff(ln_c_level) = ...).

Ratchet: the known-missing set is pinned in
documentation/rdp/_inventory/appendix_b_backlog.txt (same pattern as undescribed_backlog.txt
/ check 4.5): B3 FAILS only on NEW missing names, so the backlog can be worked down without
the check blocking, while any newly-added-but-undocumented equation fails the very next run.
--repin rewrites the pin to the currently measured missing set (report before you repin).

Exit 0 = PASS, 2 = WARN, 1 = FAIL (matches check_appendix_tables.py / check_provenance.sh).

Run:    python3 archive/aux/check_appendix_b.py
Repin:  python3 archive/aux/check_appendix_b.py --repin
"""
import json, re, os, sys, glob, subprocess, collections

ROOT = os.getcwd()
def rp(*a): return os.path.join(ROOT, *a)

MODEL_OBJ = rp('archive', 'aux', 'model_object.json')
MOD_FILE = rp('archive', 'au_pac.mod')
DYNARE_JSON = rp('archive', 'au_pac', 'model', 'json', 'modfile.json')
B_PARTS_DIR = rp('documentation', 'rdp', 'appendix', 'B_parts')
BACKLOG = rp('documentation', 'rdp', '_inventory', 'appendix_b_backlog.txt')

ENV_RE = re.compile(r'\\begin\{(equation|multline|align|gather)\*?\}')
TEXTTT_RE = re.compile(r'\\texttt\{([^}]*)\}')
DIFF_RE = re.compile(r'^diff\((.+)\)$')
IDENT_RE = re.compile(r'^[A-Za-z_]\w*$')


class Result:
    def __init__(self):
        self.items = []
    def add(self, cid, ok, msg, warn=False):
        status = 'PASS' if ok else ('WARN' if warn else 'FAIL')
        self.items.append((cid, status, msg))
    def worst(self):
        if any(s == 'FAIL' for _, s, _ in self.items):
            return 1
        if any(s == 'WARN' for _, s, _ in self.items):
            return 2
        return 0
    def report(self):
        for cid, status, msg in self.items:
            print(f"[{status}] {cid}: {msg}")


def parse_b_parts(b_dir):
    """Return (entries, headerless). entries = list of dicts
    {frag, raw (texttt content, unescaped), base (diff() stripped), diff_form, envline}.
    headerless = equation envs with no resolvable \\textit/\\texttt header (frag, line)."""
    entries, headerless = [], []
    for path in sorted(glob.glob(os.path.join(b_dir, '*.tex'))):
        frag = os.path.basename(path)
        text = open(path).read()
        envs = list(ENV_RE.finditer(text))
        prev_end = 0
        for m in envs:
            region = text[prev_end:m.start()]
            # nearest preceding header block in the gap since the last equation env
            h = region.rfind('\\textit{')
            name = None
            if h >= 0:
                tm = TEXTTT_RE.search(region[h:])
                if tm:
                    name = tm.group(1).replace('\\_', '_').strip()
            line = text[:m.start()].count('\n') + 1
            if name is None and entries and entries[-1]['frag'] == frag \
                    and re.sub(r'%[^\n]*', '', region).strip() == '':
                # a second equation env directly after the previous one with nothing but
                # whitespace/comments between: a regime-conditional continuation of the
                # SAME entry (e.g. s_gap / pv_i_uip carry a REGIME=0 and a REGIME=1/2 form
                # under one header). Counts toward the previous entry, not as headerless.
                continue
            if name is None:
                headerless.append((frag, line))
            else:
                dm = DIFF_RE.match(name)
                entries.append({
                    'frag': frag, 'raw': name,
                    'base': dm.group(1).strip() if dm else name,
                    'diff_form': bool(dm), 'line': line,
                })
            # advance past this environment's \end so the next gap excludes its body
            endm = re.search(r'\\end\{' + m.group(1) + r'\*?\}', text[m.end():])
            prev_end = m.end() + (endm.end() if endm else 0)
    return entries, headerless


def load_backlog(path):
    if not os.path.exists(path):
        return set()
    return set(l.strip() for l in open(path)
               if l.strip() and not l.startswith('#'))


def run_checks(model_obj_path=MODEL_OBJ, dynare_json_path=DYNARE_JSON,
               mod_path=MOD_FILE, b_dir=B_PARTS_DIR, backlog_path=BACKLOG):
    R = Result()
    if not os.path.exists(model_obj_path) or not os.path.exists(dynare_json_path):
        R.add('B0-precondition', False,
              f"missing {model_obj_path if not os.path.exists(model_obj_path) else dynare_json_path}"
              " -- run export_model_object.m first")
        return R, None
    mo = json.load(open(model_obj_path))
    dj = json.load(open(dynare_json_path))

    # ---- B1: authored-equation extraction self-check ----
    eqs = dj['model']
    tagged = [e for e in eqs if e.get('tags', {}).get('name')]
    names = [e['tags']['name'] for e in tagged]
    dup_tags = [n for n, c in collections.Counter(names).items() if c > 1]
    ok = (len(eqs) == mo['counts']['endo']
          and len(tagged) == dj['orig_endo_nbr'] == mo['counts']['orig_endo']
          and not dup_tags)
    R.add('B1', ok,
          f"compiled eqs={len(eqs)} (expect endo={mo['counts']['endo']}); authored/tagged="
          f"{len(tagged)} (expect orig_endo={mo['counts']['orig_endo']}); dup tags={dup_tags or 'none'}")

    # ---- B2: staleness (same convention as check_appendix_tables 4.7) ----
    proc = subprocess.run(['git', 'hash-object', mod_path], capture_output=True, text=True)
    current_sha1 = proc.stdout.strip()
    stamped_sha1 = mo['stamp']['mod_sha1']
    R.add('B2', current_sha1 == stamped_sha1,
          f"stamped={stamped_sha1} current={current_sha1}"
          + ('' if current_sha1 == stamped_sha1 else ' -- re-run export_model_object before trusting this check'))

    # acceptable keys per authored equation: the [name=...] tag, plus the lhs variable when
    # the lhs is a plain identifier differing from the tag (the def_* wrappers, iad_ne->iad)
    key_to_eq = {}
    for e in tagged:
        tag = e['tags']['name']
        keys = {tag}
        if IDENT_RE.match(e['lhs']) and e['lhs'] != tag:
            keys.add(e['lhs'])
        for k in keys:
            key_to_eq.setdefault(k, tag)

    entries, headerless = parse_b_parts(b_dir)

    # ---- B3: every appendix equation env has a name header ----
    R.add('B3', not headerless,
          f"{len(entries)} named entries; {len(headerless)} equation env(s) with no "
          f"\\texttt header: {headerless[:10] if headerless else ''}")

    # match entries to equations
    matched = collections.defaultdict(list)   # eq tag -> [entry, ...]
    orphans = []
    for en in entries:
        tag = key_to_eq.get(en['base'])
        if tag is None:
            orphans.append(en)
        else:
            matched[tag].append(en)

    # ---- B4: orphans (entry names no compiled equation -- rename/deletion rot) ----
    R.add('B4', not orphans,
          f"{len(orphans)} orphan entr{'y' if len(orphans)==1 else 'ies'} naming no compiled "
          f"equation: {[(o['frag'], o['raw']) for o in orphans][:15]}")

    # ---- B5: duplicates (two entries for one equation, beyond a level+diff pair) ----
    dups = []
    for tag, ens in matched.items():
        if len(ens) < 2:
            continue
        raws = [e['raw'] for e in ens]
        if len(ens) == 2 and len({e['diff_form'] for e in ens}) == 2:
            continue  # level accumulator + diff() short-run pair: deliberate presentation
        dups.append((tag, raws))
    R.add('B5', not dups, f"{len(dups)} duplicated equation(s): {dups[:10]}")

    # ---- B6: coverage vs the pinned backlog (ratchet) ----
    authored = set(names)
    covered = set(matched.keys())
    missing = authored - covered
    backlog = load_backlog(backlog_path)
    new_missing = missing - backlog
    resolved = backlog - missing
    msg = (f"authored={len(authored)} covered={len(covered)} missing={len(missing)} "
           f"pinned={len(backlog)} NEW(not in pin)={sorted(new_missing)[:15]}")
    if resolved:
        msg += f"; {len(resolved)} pinned name(s) now covered -- tighten with --repin"
    R.add('B6', not new_missing, msg)

    return R, {'missing': missing, 'orphans': orphans, 'dups': dups,
               'entries': entries, 'authored': authored, 'matched': matched}


def repin(missing):
    os.makedirs(os.path.dirname(BACKLOG), exist_ok=True)
    with open(BACKLOG, 'w') as f:
        f.write("# appendix_b_backlog.txt -- pinned known-missing Appendix B equations\n"
                "# (check_appendix_b.py B6 ratchet; regenerate with --repin, report first).\n"
                "# One [name=...] equation tag per line. Work these DOWN by writing the\n"
                "# entry in B_parts/ -- never pin a NEW equation to dodge the check.\n")
        for n in sorted(missing):
            f.write(n + '\n')
    print(f"repinned {len(missing)} names -> {BACKLOG}")


def main():
    R, detail = run_checks()
    R.report()
    if detail and '--repin' in sys.argv:
        repin(detail['missing'])
    if detail and '--list-missing' in sys.argv:
        for n in sorted(detail['missing']):
            print('MISSING', n)
    return R.worst()


if __name__ == '__main__':
    sys.exit(main())
