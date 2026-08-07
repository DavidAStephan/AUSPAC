#!/usr/bin/env python3
"""check_paper_dims.py -- Check I: the paper's DIMENSION claims vs the compiled model.

Motivation (register §1.-14(D), 2026-08-06): the paper carried "410 endogenous / 642
parameters" in five places including the abstract for a week after the counts became
421/700, because Check F reads IRF pins and Check G reads parameter VALUES, and neither
reads a dimension. A same-day sweep (2026-08-07) then found FIVE MORE stale sites the
hand sweep had missed (C_variables 410, S11 410/642, S07 410/93/642, D_parameters
507/642, S01 "359 equations"). A claim class with no guard rots; this is its guard.

Authority: dynare/aux/model_object.json (counts + param names). Derived quantities:
  endo 421 = declared 373 + auxiliaries 48 (35 endogenous-lag + 13 diff-operator);
  param 700 = 565 non-h-vector (Appendix D Table 1) + 135 h_pac_* weights (Table 2);
  authored equations = declared endo count (one tagged equation per declared variable).

Scans documentation/rdp .tex prose (main.tex, sections/, appendix/ top level; NOT
appendix/gen -- generated, guarded by check_appendix_tables -- and NOT appendix/B_parts
-- equation maths, guarded by check_appendix_b). LaTeX comments are stripped; a line
containing [superseded] is exempt (Check G's convention for deliberate historical
quotes), and "then-<n>" constructions are exempt as self-declared history.

Exit 0 = PASS, 1 = FAIL, 2 = WARN (stale model object -- claims checked against a
stamp that predates the current au_pac.mod).

Run: python3 dynare/aux/check_paper_dims.py
"""
import json, re, os, sys, glob, subprocess

ROOT = os.getcwd()
def rp(*a): return os.path.join(ROOT, *a)

MODEL_OBJ = rp('dynare', 'aux', 'model_object.json')
MOD_FILE = rp('dynare', 'au_pac.mod')
RDP = rp('documentation', 'rdp')


def tex_files():
    out = [os.path.join(RDP, 'main.tex')]
    out += sorted(glob.glob(os.path.join(RDP, 'sections', '*.tex')))
    out += sorted(glob.glob(os.path.join(RDP, 'appendix', '*.tex')))
    return [f for f in out if os.path.exists(f)]


def normalize(line):
    # strip comments (unescaped %), unwrap emphasis, tie ~, drop math dollars
    line = re.sub(r'(?<!\\)%.*$', '', line)
    line = re.sub(r'\\(?:textbf|mathbf|emph|textit|textsc)\{([^{}]*)\}', r'\1', line)
    return line.replace('~', ' ').replace('$', '')


def build_rules(mo):
    counts = mo['counts']
    hvec = sum(1 for p in mo['param'] if p['name'].startswith('h_pac_'))
    endo, orig, aux, exo, param = (counts['endo'], counts['orig_endo'], counts['aux'],
                                   counts['exo'], counts['param'])
    aux_diff = sum(1 for a in mo['aux'] if a['type'] in (8, 9))
    aux_lag = aux - aux_diff
    N = r'(?<![\d.])(\d+)'   # standalone integer: not a decimal fragment
    return [
        # (rule name, regex with ONE capturing group, allowed values)
        ('endogenous', re.compile(N + r'\s+(?:compiled\s+)?endogenous\b(?!-lag)'),
         {endo, orig}),
        ('declared', re.compile(N + r'(?:\s+are)?\s+declared\s+(?:endogenous|in\b)'), {orig}),
        ('auxiliaries', re.compile(N + r'(?:\s+\w+){0,2}\s+auxiliar'), {aux}),
        ('aux-lag', re.compile(N + r'\s+(?:for\s+)?endogenous[- ]lag'), {aux_lag}),
        ('aux-diff', re.compile(N + r'\s+(?:for\s+)?(?:\\texttt\{)?diff'), {aux_diff}),
        ('exogenous', re.compile(N + r'\s+exogenous'), {exo}),
        ('shocks', re.compile(N + r'\s+(?:exogenous\s+)?shocks'), {exo}),
        ('parameters', re.compile(N + r'\s+(?:\\texttt\{[^}]*\}\s+)?parameters'),
         {param, param - hvec, hvec}),
        ('h-vector weights', re.compile(N + r'\s+belief-VAR\s+.?h.?-vector'), {hvec}),
        ('equations', re.compile(N + r'\s+(?:authored\s+)?equations'), {orig}),
        ('dims-triple', re.compile(N + r'/(\d+)/(\d+)\s+dimensions'),
         {(endo, exo, param)}),
    ]


def main():
    if not os.path.exists(MODEL_OBJ):
        print(f"[FAIL] Check I: {MODEL_OBJ} missing -- run export_model_object.m")
        return 1
    mo = json.load(open(MODEL_OBJ))
    rules = build_rules(mo)

    stale = False
    proc = subprocess.run(['git', 'hash-object', MOD_FILE], capture_output=True, text=True)
    if proc.stdout.strip() != mo['stamp']['mod_sha1']:
        stale = True

    failures = []
    checked = 0
    for path in tex_files():
        rel = os.path.relpath(path, ROOT)
        for i, raw in enumerate(open(path).read().split('\n'), 1):
            if '[superseded]' in raw:
                continue
            line = normalize(raw)
            line = re.sub(r'then-\d+', 'then-', line)  # self-declared historical count
            for name, rx, allowed in rules:
                for m in rx.finditer(line):
                    checked += 1
                    got = tuple(int(g) for g in m.groups()) if len(m.groups()) > 1 \
                        else int(m.group(1))
                    if got not in allowed:
                        failures.append((rel, i, name, got, sorted(allowed, key=str),
                                         raw.strip()[:100]))
    for rel, i, name, got, allowed, ctx in failures:
        print(f"[FAIL] Check I: {rel}:{i} claims {got} {name}; live {allowed}\n"
              f"       | {ctx}")
    if failures:
        return 1
    if stale:
        print(f"[WARN] Check I: {checked} dimension claims consistent, but model_object.json "
              "is STALE vs au_pac.mod -- re-run export_model_object and re-check")
        return 2
    print(f"[PASS] Check I: {checked} dimension claims checked against model_object.json, "
          "all consistent")
    return 0


if __name__ == '__main__':
    sys.exit(main())
