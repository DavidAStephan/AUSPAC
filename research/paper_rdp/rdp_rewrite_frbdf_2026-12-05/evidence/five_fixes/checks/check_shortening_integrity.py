#!/usr/bin/env python3
"""check_shortening_integrity.py -- five fixes (programme RW, 2026-12-08), item 1 integrity check.

Compares the paper at git HEAD with the working tree and asserts that the shortening of the body lost nothing:

  L  every \\label defined anywhere in the paper at HEAD is defined exactly once in the paper now
     (and no label is defined twice now);
  E  every displayed equation (equation, align, gather, multline, eqnarray, flalign, alignat, starred forms, \\[..\\])
     that was in a paper file at HEAD exists now, with an identical body after comments are stripped and whitespace removed;
  T  every table (table/table* float, longtable, and every tabular body) at HEAD exists now with an identical body;
  F  every \\includegraphics and every \\input of a generated table at HEAD is still made somewhere (information);
  R  every \\ref/\\eqref/\\autoref/\\cref target in the paper now is a defined label.

"The paper" = every file reachable from documentation/rdp/main_rw.tex by \\input/\\include (incl. \\IfFileExists branches).
For an equation or table that has no exact match, the closest candidate now (same label first, then difflib ratio) is
printed with the numeric tokens that differ, so a changed number is visible.

Usage (from the repo root):  python3 research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/five_fixes/checks/check_shortening_integrity.py
Exit 0 and the token 'INTEGRITY: PASS' when L, E, T and R hold; 'INTEGRITY: FAIL' otherwise.
"""
import difflib
import os
import re
import subprocess
import sys
from collections import Counter, defaultdict

ROOT = subprocess.run(['git', 'rev-parse', '--show-toplevel'], capture_output=True, text=True, check=True).stdout.strip()
RDP = 'documentation/rdp'
MAIN = f'{RDP}/main_rw.tex'


def read_head(path):
    r = subprocess.run(['git', 'show', f'HEAD:{path}'], capture_output=True, text=True, cwd=ROOT)
    return r.stdout if r.returncode == 0 else None


def read_work(path):
    p = os.path.join(ROOT, path)
    if not os.path.isfile(p):
        return None
    with open(p, encoding='utf-8', errors='replace') as fh:
        return fh.read()


def strip_comments(tex):
    out = []
    for line in tex.splitlines():
        # remove an unescaped % and everything after it
        m = re.search(r'(?<!\\)%', line)
        out.append(line[:m.start()] if m else line)
    return '\n'.join(out)


INPUT_RE = re.compile(r'\\(?:input|include)\{([^}]+)\}')


def tree(reader):
    """All paper files reachable from main_rw.tex, in order; {path: text}."""
    files, seen, stack = {}, set(), [MAIN]
    while stack:
        path = stack.pop(0)
        if path in seen:
            continue
        seen.add(path)
        txt = reader(path)
        if txt is None:
            continue
        files[path] = txt
        for m in INPUT_RE.finditer(strip_comments(txt)):
            tgt = m.group(1)
            if not tgt.endswith('.tex'):
                tgt += '.tex'
            stack.append(f'{RDP}/{tgt}')
    return files


EQ_ENVS = ['equation', 'align', 'gather', 'multline', 'eqnarray', 'flalign', 'alignat', 'displaymath']
TAB_ENVS = ['table', 'longtable', 'tabular', 'tabularx', 'tabular*', 'sidewaystable']


def envs(tex, names):
    """(env, body) for every environment in names (starred forms included); bodies exclude \\begin/\\end."""
    out = []
    for name in names:
        for star in ('', r'\*'):
            pat = re.compile(r'\\begin\{' + re.escape(name).replace(r'\*', '') + star + r'\}(.*?)\\end\{' +
                             re.escape(name).replace(r'\*', '') + star + r'\}', re.S)
            if name.endswith('*'):
                pat = re.compile(r'\\begin\{' + re.escape(name) + r'\}(.*?)\\end\{' + re.escape(name) + r'\}', re.S)
            for m in pat.finditer(tex):
                out.append((name + ('*' if star else ''), m.group(1), m.start()))
            if name.endswith('*'):
                break
    return out


def displays(tex):
    # \[ .. \] displays; a table row end '\\[2pt]' is not a display, so the opening \[ must not follow a backslash
    return [('\\[\\]', m.group(1), m.start()) for m in re.finditer(r'(?<!\\)\\\[(.*?)\\\]', tex, re.S)]


def norm(body):
    return re.sub(r'\s+', '', body)


def labels_in(tex):
    # a macro parameter (\label{#2} inside a \newcommand) is not a label of the paper
    return [l for l in re.findall(r'\\label\{([^}]+)\}', tex) if '#' not in l]


NUM_RE = re.compile(r'(?<![A-Za-z_])[-+]?\d+(?:\.\d+)?')


def numbers(s):
    return NUM_RE.findall(s)


def collect(files):
    eqs, tabs, labs, graphics, inputs, refs = [], [], [], [], [], []
    for path, raw in files.items():
        tex = strip_comments(raw)
        for env, body, pos in envs(tex, EQ_ENVS) + displays(tex):
            eqs.append(dict(path=path, env=env, body=body, n=norm(body), labels=labels_in(body),
                            line=tex[:pos].count('\n') + 1))
        for env, body, pos in envs(tex, TAB_ENVS):
            tabs.append(dict(path=path, env=env, body=body, n=norm(body), labels=labels_in(body),
                             line=tex[:pos].count('\n') + 1))
        labs += [(l, path) for l in labels_in(tex)]
        graphics += [(g, path) for g in re.findall(r'\\includegraphics(?:\[[^\]]*\])?\{([^}]+)\}', tex)]
        inputs += [(i, path) for i in INPUT_RE.findall(tex)]
        for m in re.finditer(r'\\(?:ref|eqref|autoref|cref|Cref|pageref|nameref)\{([^}]+)\}', tex):
            refs += [(r.strip(), path) for r in m.group(1).split(',')]
    return eqs, tabs, labs, graphics, inputs, refs


def closest(item, pool):
    cands = [p for p in pool if set(item['labels']) & set(p['labels'])] if item['labels'] else []
    if not cands:
        cands = pool
    best, br = None, -1.0
    for p in cands:
        r = difflib.SequenceMatcher(None, item['n'], p['n'], autojunk=False).quick_ratio()
        if r > br - 0.05:
            r = difflib.SequenceMatcher(None, item['n'], p['n'], autojunk=False).ratio()
        if r > br:
            best, br = p, r
    return best, br


def main():
    head, work = tree(read_head), tree(read_work)
    h_eq, h_tab, h_lab, h_gr, h_in, _ = collect(head)
    w_eq, w_tab, w_lab, w_gr, w_in, w_ref = collect(work)
    fail = False
    print(f'paper files: HEAD {len(head)}, now {len(work)}')
    gone = sorted(set(head) - set(work))
    if gone:
        print('  files in the paper at HEAD but not now:', ', '.join(gone))

    # L: labels
    w_count = Counter(l for l, _ in w_lab)
    w_where = defaultdict(list)
    for l, p in w_lab:
        w_where[l].append(p)
    h_set = sorted(set(l for l, _ in h_lab))
    missing = [l for l in h_set if w_count[l] == 0]
    dup = sorted(l for l, c in w_count.items() if c > 1)
    print(f'\n[L] labels: HEAD {len(h_set)} distinct ({len(h_lab)} definitions), now {len(w_count)} distinct ({len(w_lab)} definitions)')
    print(f'    missing now: {len(missing)}; defined more than once now: {len(dup)}; new labels: {len(set(w_count) - set(h_set))}')
    for l in missing:
        print(f'    MISSING {l} (HEAD in {[p for x, p in h_lab if x == l]})')
    for l in dup:
        print(f'    DUPLICATE {l} x{w_count[l]} in {w_where[l]}')
    fail |= bool(missing or dup)

    # E / T: equations and tables
    for tag, hp, wp in (('E', h_eq, w_eq), ('T', h_tab, w_tab)):
        w_norms = Counter(x['n'] for x in wp)
        h_norms = Counter(x['n'] for x in hp)
        miss = [x for x in hp if w_norms[x['n']] == 0]
        # multiplicity: an object present k times at HEAD should be present >= k times now
        short = [(n, h_norms[n], w_norms[n]) for n in h_norms if 0 < w_norms[n] < h_norms[n]]
        body = sum(1 for x in hp if '/sections_rw/' in x['path'])
        moved = sum(1 for x in hp if '/sections_rw/' in x['path'] and w_norms[x['n']] and
                    not any(y['n'] == x['n'] and '/sections_rw/' in y['path'] for y in wp))
        what = 'equations' if tag == 'E' else 'tables/tabulars'
        print(f'\n[{tag}] {what}: HEAD {len(hp)} ({body} in body files), now {len(wp)}; '
              f'body objects now only in an appendix: {moved}; no exact match now: {len(miss)}; fewer copies now: {len(short)}')
        for x in miss:
            best, r = closest(x, wp)
            hn, bn = numbers(x['body']), numbers(best['body']) if best else []
            nd = [t for t in difflib.ndiff(hn, bn) if t[0] in '+-']
            print(f"    NO MATCH {x['path']}:{x['line']} {x['env']} labels={x['labels']}")
            if best:
                print(f"      closest now {best['path']}:{best['line']} {best['env']} labels={best['labels']} ratio {r:.3f}")
                print(f"      numeric tokens differing: {nd if nd else 'none'}")
                sm = difflib.SequenceMatcher(None, x['n'], best['n'], autojunk=False)
                for op, a1, a2, b1, b2 in sm.get_opcodes():
                    if op != 'equal':
                        print(f"      {op}: HEAD[{x['n'][max(0,a1-25):a2+25]!r}] now[{best['n'][max(0,b1-25):b2+25]!r}]")
        for n, hc, wc in short:
            print(f'    FEWER COPIES ({hc} at HEAD, {wc} now): {n[:120]}')
        fail |= bool(miss or short)

    # F: graphics and generated inputs (information; not part of the verdict unless lost)
    w_g = set(g for g, _ in w_gr)
    lost_g = sorted(set(g for g, _ in h_gr) - w_g)
    w_i = set(i for i, _ in w_in)
    lost_i = sorted(set(i for i, _ in h_in) - w_i)
    print(f'\n[F] graphics: HEAD {len(set(g for g, _ in h_gr))}, now {len(w_g)}, lost {len(lost_g)}; '
          f'inputs: HEAD {len(set(i for i, _ in h_in))}, now {len(w_i)}, lost {len(lost_i)}')
    for g in lost_g:
        print(f'    LOST GRAPHIC {g} (HEAD in {[p for x, p in h_gr if x == g]})')
    for i in lost_i:
        print(f'    LOST INPUT {i} (HEAD in {[p for x, p in h_in if x == i]})')
    fail |= bool(lost_g or lost_i)

    # C: '%' provenance comments of the HEAD body files (information: a pure repetition may legitimately go with its comment)
    def comment_lines(files, only_body):
        out = []
        for path, raw in files.items():
            if only_body and '/sections_rw/' not in path:
                continue
            for ln, line in enumerate(raw.splitlines(), 1):
                m = re.search(r'(?<!\\)%', line)
                if m:
                    c = line[m.start():].strip()
                    if len(c.strip('% ')) >= 8:
                        out.append((c, path, ln))
        return out
    w_comments = set(norm(c) for c, _, _ in comment_lines(work, False))
    h_body_c = comment_lines(head, True)
    lost_c = [(c, p, ln) for c, p, ln in h_body_c if norm(c) not in w_comments]
    print(f'\n[C] (information) comment lines in HEAD body files: {len(h_body_c)}; not found verbatim anywhere in the paper now: {len(lost_c)}')
    for c, p, ln in lost_c:
        print(f'    {p}:{ln}: {c[:160]}')

    # R: references resolve
    undefined = sorted(set((r, p) for r, p in w_ref if w_count[r] == 0 and '#' not in r))
    print(f'\n[R] references now: {len(w_ref)}; to undefined labels: {len(undefined)}')
    for r, p in undefined:
        print(f'    UNDEFINED {r} (in {p})')
    fail |= bool(undefined)

    print('\nINTEGRITY: ' + ('FAIL' if fail else 'PASS'))
    return 1 if fail else 0


if __name__ == '__main__':
    sys.exit(main())
