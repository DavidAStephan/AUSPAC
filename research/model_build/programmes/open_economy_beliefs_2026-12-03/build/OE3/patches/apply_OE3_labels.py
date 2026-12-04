#!/usr/bin/env python3
"""apply_OE3_labels.py -- programme OB, row OE3, LANDING ONLY (specs/OE3_SPEC.md sections 2 E1/E2 and 10; register 1.-1238). Run by the main
session in batch OE's landing, never by a coder. No coefficient value changes; labels only. The comment edits alter the joint's text (hence its hash)
only when the pilot rebuilds it, so they ride batch OE's landing battery.

  python3 apply_OE3_labels.py --stage labels [--root <tree>] [--evidence <OE3_P.txt>]
      (1) auspac/model/apply_review_rows.m, ROW UF's au_pcib_theta assignment (the sprintf at :807 on the record): the comment keeps
          CALIBRATED (R479) as its FIRST provenance word and gains the estimate's citation, read from evidence/OE3_P.txt (refused unless the
          probe's token is there and its E1 clause (1) reads PASS: a DOLS |t| against the anchor of 1.96 or more is FOR THE PRINCIPAL);
      (2) the same file, ROW UF's au_fr_rho comment (:840): 'ESTIMATED persistence (financial block)' -> 'PORTED persistence (...; native 0.866)';
          the value 0.775 is the reference's rho_s (auspac/blocks/financial_block_report.txt:37, native fit :62), not an estimate;
      (3) auspac/aux/provenance_pin.txt gains ONE line 'PORTED   au_s_tot   # ...' (E2: the bridged port of beta_s_tot, unidentified on history).
  python3 apply_OE3_labels.py --stage pin [--root <tree>]
      (4) only after (3): runs make_provenance_table.py --check --out <a temporary folder under build/OE3/tmp/> (NEVER without --check: the generator rewrites the
          shrink-only pin otherwise), and edits auspac/aux/provenance_table_pin.txt 'UNCLASSIFIED = 35' -> '= 34' only when the check reports 34 with
          au_s_tot classed PORTED. Needs a FRESH model object (the generator asserts it), i.e. before the landing pilot or after its export leg.
Every anchor is asserted exactly once; a second application is refused; plain string replacement only (no regex edits).
--root defaults to the live repo; a dry run passes a COPY of the files (same relative paths) as --root."""
import os, re, subprocess, sys, tempfile

LIVE = '/Users/davidstephan/Documents/AUSPAC'
PRG = os.path.join(LIVE, 'research', 'model_build', 'programmes', 'open_economy_beliefs_2026-12-03')
GEN = os.path.join(LIVE, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'tools', 'make_provenance_table.py')
MARK = 'ROW OE3'


def one(t, a, what):
    n = t.count(a)
    assert n == 1, f'apply_OE3_labels: {what}: anchor found {n} times (expected 1): {a[:90]!r}'


def probe_numbers(path):
    """the E1 citation's numbers, from the probe's own lines (never typed)"""
    t = open(path, encoding='utf-8', errors='replace').read()
    assert 'PROBE OE3-P: DONE' in t, f'apply_OE3_labels: {path} has no PROBE OE3-P: DONE token'
    m = re.search(r'OE3 PROBE: DONE S1-S3 PASS \| DOLS ([0-9.]+) \(t vs anchor ([-+][0-9.]+)\)', t)
    assert m, 'apply_OE3_labels: the OE3 PROBE: DONE summary line did not parse'
    e1 = re.search(r'E1 CLAUSE \(1\), full sample: DOLS t against the anchor ([-+][0-9.]+) -> (PASS|FOR THE PRINCIPAL)', t)
    assert e1 and e1.group(2) == 'PASS', f'apply_OE3_labels: E1 clause (1) is not PASS ({e1.group(0) if e1 else "absent"}): the value question is FOR THE PRINCIPAL; nothing applied'
    lv = re.search(r'  full\s+DOLS [^|]*\| levels OLS ([-+][0-9.]+) \(NW s\.e\. ([0-9.]+)', t)
    assert lv, 'apply_OE3_labels: the full-sample levels line did not parse'
    return {'dols': float(m.group(1)), 't': m.group(2), 'lev': float(lv.group(1)), 'levse': float(lv.group(2))}


def stage_labels(root, evf):
    E = probe_numbers(evf)
    A = os.path.join(root, 'auspac', 'model', 'apply_review_rows.m'); t = open(A).read()
    assert MARK not in t, f'apply_OE3_labels: {A} already carries {MARK} (applied twice?)'
    # (1) au_pcib_theta (a sprintf FORMAT string inside a MATLAB char literal: no % but the one placeholder, apostrophes doubled, no backslash)
    a1 = ("sprintf('au_pcib_theta = %.6g;   // ROW UF (R479): CALIBRATED on R0''s own internal balance (stages/S11.md); [superseded] 0 (ROW EM)   //', uf_pcib)")
    cite = (f" ROW OE3 (register 1.-1238): the long-run total with au_theta_rer_com, 0.3996, is not rejected by the levels regression of the real TWI on "
            f"the real commodity price ({E['lev']:.3f}, NW s.e. {E['levse']:.3f}; DOLS {E['dols']:.3f}, NW t against the total {E['t']}; programme OB "
            f"evidence/OE3_P.txt); the split between the two parts stays calibrated;")
    for bad in ("'", '%', '\\'):
        assert bad not in cite, f'apply_OE3_labels: the citation carries a {bad!r} (it sits inside a MATLAB sprintf format)'
    b1 = a1.replace("(stages/S11.md);", "(stages/S11.md);" + cite, 1)
    one(t, a1, 'au_pcib_theta (ROW UF sprintf)'); t = t.replace(a1, b1)
    # (2) au_fr_rho (a plain MATLAB char literal: apostrophes doubled)
    a2 = "'au_fr_rho = au_s_rho;   // ROW UF (R478): PARTIAL ADJUSTMENT at the gap law''s ESTIMATED persistence (financial block); "
    b2 = ("'au_fr_rho = au_s_rho;   // ROW UF (R478): PARTIAL ADJUSTMENT at the gap law''s PORTED persistence (the reference''s rho_s, "
          "financial_block_report.txt; native fit 0.866; label corrected by ROW OE3, register 1.-1238); ")
    one(t, a2, 'au_fr_rho (ROW UF)'); t = t.replace(a2, b2)
    # MC1's own assertion on the au_pcib_theta line must still hold: the assignment still OPENS with 'au_pcib_theta = 0.185552;   //' in the joint
    assert "assert(numel(regexp(txt, '(?m)^au_pcib_theta = 0\\.185552;   //')) == 1" in t, 'apply_OE3_labels: ROW MC1 assertion not found'
    assert t.count(MARK) == 2, f'apply_OE3_labels: {MARK} occurs {t.count(MARK)} times after the edit (expected 2)'
    # (3) provenance_pin.txt: one PORTED line for au_s_tot
    PV = os.path.join(root, 'auspac', 'aux', 'provenance_pin.txt'); p = open(PV).read()
    assert not re.search(r'(?m)^\s*\w+\s+au_s_tot\b', p), f'apply_OE3_labels: {PV} already carries a verdict for au_s_tot'
    assert p.endswith('\n'), f'apply_OE3_labels: {PV} does not end with a newline'
    line = ("PORTED   au_s_tot     # ROW OE3 (register 1.-1238): the bridged port of the reference's beta_s_tot (CLAUDE.md closed list), x100 x100 on "
            "(AU_PCOM_L - AU_PCOM_BAR), financial_block_report.txt:47; UNIDENTIFIED on history, the regressor is identically zero there "
            "(programme OB evidence/OE3_P.txt P4); disclosed\n")
    assert re.match(r'^(ESTIMATED|IMPOSED|PORTED|DERIVED|MINTED|OPEN)\s+([A-Za-z]\w*)\s*(?:#\s*(.*))?$', line.strip()), 'apply_OE3_labels: the pin line does not parse as Check V reads it'
    p2 = p + '\n# --- ROW OE3 (programme OB, 2026-12-03): au_s_tot, unclassified until now (specs/OE3_SPEC.md E2)\n' + line
    open(A, 'w').write(t); open(PV, 'w').write(p2)
    print(f'apply_OE3_labels --stage labels: 3 edits applied under {root} (au_pcib_theta citation: DOLS {E["dols"]:.3f}, t {E["t"]}; au_fr_rho PORTED; au_s_tot PORTED pin line)')


def stage_pin(root):
    PV = os.path.join(root, 'auspac', 'aux', 'provenance_pin.txt')
    assert re.search(r'(?m)^PORTED\s+au_s_tot\b', open(PV).read()), 'apply_OE3_labels --stage pin: run --stage labels first (no PORTED au_s_tot line)'
    TP = os.path.join(root, 'auspac', 'aux', 'provenance_table_pin.txt'); tp = open(TP).read()
    a = 'UNCLASSIFIED = 35\n'
    one(tp, a, 'provenance_table_pin.txt')
    gen = GEN if os.path.realpath(root) == os.path.realpath(LIVE) else os.environ.get('OE3_GEN_TEST', '')
    assert gen and os.path.isfile(gen), 'apply_OE3_labels --stage pin: on a copy, OE3_GEN_TEST must name a generator copy that reads that copy'
    tdir = os.path.join(PRG, 'build', 'OE3', 'tmp'); os.makedirs(tdir, exist_ok=True)   # the programme's tmp/, never the system temp directory (fixer pass 2)
    with tempfile.TemporaryDirectory(dir=tdir) as td:
        r = subprocess.run([sys.executable, gen, '--check', '--out', td], capture_output=True, text=True)
        print(r.stdout.strip()[:400]); print(r.stderr.strip()[:400]) if r.stderr.strip() else None
        tsv = os.path.join(td, 'provenance.tsv')
        assert os.path.isfile(tsv), 'apply_OE3_labels --stage pin: the generator wrote no table (stale model object? read its message above)'
        rows = [l.rstrip('\n').split('\t') for l in open(tsv) if not l.startswith('#')][1:]
    nunc = sum(1 for x in rows if len(x) > 2 and x[2] == 'UNCLASSIFIED')
    cls = next((x[2] for x in rows if x and x[0] == 'au_s_tot'), 'ABSENT')
    assert nunc == 34 and cls == 'PORTED', f'apply_OE3_labels --stage pin: the check reports UNCLASSIFIED {nunc} and au_s_tot {cls} (expected 34, PORTED); pin NOT edited'
    open(TP, 'w').write(tp.replace(a, 'UNCLASSIFIED = 34\n'))
    print(f'apply_OE3_labels --stage pin: {TP}: UNCLASSIFIED = 35 -> 34 (au_s_tot PORTED)')


def main(argv):
    opt = {argv[i]: argv[i + 1] for i in range(0, len(argv) - 1) if argv[i].startswith('--')}
    stage, root = opt.get('--stage'), os.path.abspath(opt.get('--root', LIVE))
    evf = opt.get('--evidence', os.path.join(PRG, 'evidence', 'OE3_P.txt'))
    if stage == 'labels':
        stage_labels(root, evf)
    elif stage == 'pin':
        stage_pin(root)
    else:
        print(__doc__); return 2
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
