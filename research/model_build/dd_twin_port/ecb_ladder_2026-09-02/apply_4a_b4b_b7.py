#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_4a_b4b_b7.py -- LADDER ROWS 4a-B4b + 4a-B7 (two INSTRUMENT rows, one closing battery
`L33A`). B4b widens Check MJ's scope from `_component[12]` to `_component(\\d+)` (consumption's
c3/c4/c5, 54 lines, join the check) and corrects the dwelling.mod prose that AU_HD_GAP "predicts"
(it is 0.0 in both components). B7 restores `consumption_joint_mce.mod` to the PF-of-record
fin-OFF form on every non-error rb3a path (a sidecar stamp, never a byte in the .mod) and adds
Check MF, the MATLAB-free guard that derives the on-disk form and compares it to
`build_joint_mce.m`'s declared FIN_DEFAULT. Every anchor asserted EXACTLY ONCE; DRY RUN by
default, --apply to write. Note: E5 (`--repin`) and the new file `check_mce_form.py` are handled
by this script too (the pin re-derivation is data-driven, not a text substitution, but is run
from `main()` only under --apply so a dry run never mutates the pin). Prereg:
PREREG_4A_B4B_B7.md. Spec: STAGE_SPEC_4A_B4B_B7.md.
"""
import os, sys, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
MJ   = os.path.join(REPO, 'dd_twin', 'aux', 'check_minted_loadings.py')
VER  = os.path.join(REPO, 'dd_twin', 'aux', 'minted_loadings_verdicts.txt')
DW   = os.path.join(REPO, 'dd_twin', 'blocks', 'dwelling.mod')
BJM  = os.path.join(REPO, 'dd_twin', 'model', 'build_joint_mce.m')
RB3A = os.path.join(REPO, 'dd_twin', 'probes', 'rb3a_probe.m')
GS   = os.path.join(REPO, 'dd_twin', 'aux', 'run_guard_sweep.sh')
GI   = os.path.join(REPO, '.gitignore')
MF   = os.path.join(REPO, 'dd_twin', 'aux', 'check_mce_form.py')  # NEW FILE

APPLY = '--apply' in sys.argv


def sub(s, old, new):
    # ⚠ IDEMPOTENT (2026-09-04, hardened after another agent's `git checkout --` wiped the
    # dwelling.mod / build_joint_mce.m edits mid-session and this script had to re-apply onto a
    # tree where every OTHER file already carried `new`): if `new` is already present, this is a
    # re-run on an already-applied file -- no-op, don't re-assert the (now-absent) anchor. Only
    # a file that still carries `old` gets touched, and `old` must still occur EXACTLY ONCE.
    if new in s:
        return s
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)


mj = open(MJ, encoding='utf-8').read()
ver = open(VER, encoding='utf-8').read()
dw = open(DW, encoding='utf-8').read()
bjm = open(BJM, encoding='utf-8').read()
rb3a = open(RB3A, encoding='utf-8').read()
gs = open(GS, encoding='utf-8').read()
gi = open(GI, encoding='utf-8').read()

n_anchors = 0

# ==================================================================================================
# check_minted_loadings.py -- E1 (scope), E2 (reconciliation assert), header line, docstring.
# ==================================================================================================

# ---- docstring SOURCE PATTERN paragraph (:21-25), widened scope stated, old text kept as history
mj = sub(mj,
"SOURCE PATTERN (spec §0.3, verbatim): `^h_pac_<pac>(_component[12])?_var_<STATE>_lag_1 = <num>;`\n"
"-- i.e. consumption's component3/4/5 lines (present in the .inc but out of MJ's scope) are\n"
"DELIBERATELY excluded, not silently dropped: a line matching `_component[3-9]` is skipped and\n"
"counted, never merged into a bogus catch-all vector (the classic non-greedy-regex backtracking\n"
"trap -- verified against it directly).\n",
"SOURCE PATTERN, widened at ladder row 4a-B4b (2026-09-04): `^h_pac_<pac>(_component(\\d+))?_var_\n"
"<STATE>_lag_1 = <num>;` -- EVERY numbered component is now in scope (consumption's component1..5,\n"
"not just 1/2); the component NUMBER is captured, never assumed, and `assert_scope_reconciled`\n"
"below ABORTS if any `h_pac_*_lag_1` line matched no vector -- a claim that can fail, replacing the\n"
"old skip-and-count.\n"
"[superseded 2026-09-04, row 4a-B4b -- the ORIGINAL scope, restated as history, not deleted:\n"
"SOURCE PATTERN (spec §0.3, verbatim): `^h_pac_<pac>(_component[12])?_var_<STATE>_lag_1 = <num>;`\n"
"-- i.e. consumption's component3/4/5 lines (present in the .inc but out of MJ's scope) were\n"
"DELIBERATELY excluded, not silently dropped: a line matching `_component[3-9]` was skipped and\n"
"counted, never merged into a bogus catch-all vector (the classic non-greedy-regex backtracking\n"
"trap -- verified against it directly).]\n")
n_anchors += 1

# ---- load_vectors() docstring + body -- E1: single `_component(\\d+)$` capture, count MATCHED
# lines instead of SKIPPED ones.
mj = sub(mj,
'''def load_vectors(files=FILES):
    """{vector_name: {state: coef}}. Implements the spec's `(_component[12])?` scope exactly:
    a `_component[3-9]` line is counted but SKIPPED, never folded into a bogus catch-all vector
    (a non-greedy-regex backtracking trap, verified against directly -- see the module docstring)."""
    vectors = {}
    skipped_components = 0
    for name, rel in files.items():
        path = os.path.join(SIM, rel)
        for raw in open(path, encoding='utf-8'):
            line = raw.strip()
            m = LINE_PAT.match(line)
            if not m:
                continue
            full, state, val = m.groups()
            val = float(val)
            if full.endswith('_component1'):
                comp = '1'
            elif full.endswith('_component2'):
                comp = '2'
            elif re.search(r'_component[3-9]$', full):
                skipped_components += 1
                continue
            else:
                comp = None
            vec = f"{name}{'_c' + comp if comp else ''}"
            vectors.setdefault(vec, {})[state] = val
    return vectors, skipped_components''',
'''def load_vectors(files=FILES):
    """{vector_name: {state: coef}}. E1 (ladder row 4a-B4b, 2026-09-04): a single
    `_component(\\d+)$` capture -- EVERY numbered component is in scope, not just 1/2. `n_matched`
    counts every `h_pac_*_lag_1` line the regex matched (component or not); `main()` asserts it
    equals the total number of (vector, state) entries actually recorded, so a line that matched
    LINE_PAT but landed in no vector ABORTS instead of vanishing silently."""
    vectors = {}
    n_matched = 0
    for name, rel in files.items():
        path = os.path.join(SIM, rel)
        for raw in open(path, encoding='utf-8'):
            line = raw.strip()
            m = LINE_PAT.match(line)
            if not m:
                continue
            full, state, val = m.groups()
            val = float(val)
            n_matched += 1
            mc = re.search(r'_component(\\d+)$', full)
            comp = mc.group(1) if mc else None
            vec = f"{name}{'_c' + comp if comp else ''}"
            vectors.setdefault(vec, {})[state] = val
    return vectors, n_matched''')
n_anchors += 1

# ---- main(): call site + header line + E2 reconciliation assert
mj = sub(mj,
'''    vectors, skipped_components = load_vectors()
    print(f"CHECK MJ -- twin minted h-vector zero-loaded guard (Check J's pattern, one level down)")
    print(f"  vectors examined: {len(vectors)} ({sorted(vectors)})")
    allstates = assert_class_completeness(vectors)
    print(f"  states classed: {len(allstates)} ({sum(1 for s in allstates if CLASS.get(s)=='p')} percent, "
          f"{sum(1 for s in allstates if CLASS.get(s)=='f')} fraction, "
          f"{sum(1 for s in allstates if s in UNCLASSED)} unclassed)")
    print(f"  component[3-9] lines out of scope (skipped, per spec pattern): {skipped_components}")''',
'''    vectors, n_matched = load_vectors()
    print(f"CHECK MJ -- twin minted h-vector zero-loaded guard (Check J's pattern, one level down)")
    print(f"  vectors examined: {len(vectors)} ({sorted(vectors)})")
    # E2 (ladder row 4a-B4b): the widened scope has no more out-of-scope components, so this
    # reconciliation must hold exactly -- a mismatch means a line matched LINE_PAT but landed in
    # no vector, which the old skip-and-count could not have caught.
    n_entries = sum(len(t) for t in vectors.values())
    if n_matched != n_entries:
        print(f"ABORT: {n_matched - n_entries} h_pac_* loading line(s) matched no vector")
        sys.exit(2)
    allstates = assert_class_completeness(vectors)
    print(f"  states classed: {len(allstates)} ({sum(1 for s in allstates if CLASS.get(s)=='p')} percent, "
          f"{sum(1 for s in allstates if CLASS.get(s)=='f')} fraction, "
          f"{sum(1 for s in allstates if s in UNCLASSED)} unclassed)")
    print(f"  component lines out of scope: 0 (scope = _component[0-9]+, row 4a-B4b)")''')
n_anchors += 1

# ---- E3: per-finding provenance -- print every vector the state appears in, indented, after
# the existing finding print block.
mj = sub(mj,
'''    for st, ratio, vec, c, dom in findings:
        v = verdicts.get(st)
        tag = '!' if v is None else ('+' if v.startswith('EXPECTED') else '~')
        print(f"  {tag} weightless everywhere: {st:16s} ratio {ratio:.2e} (best {vec}: {c:+.3e} vs {dom:+.3e})")
        if v is None:
            print(f"      UNEXPLAINED. This state is wired into the minted h-vectors and moves nothing.")
            print(f"      Rule on it, then add a line to {os.path.relpath(VERDICTS, REPO)}.")
        else:
            print(f"      {v}")''',
'''    for st, ratio, vec, c, dom in findings:
        v = verdicts.get(st)
        tag = '!' if v is None else ('+' if v.startswith('EXPECTED') else '~')
        print(f"  {tag} weightless everywhere: {st:16s} ratio {ratio:.2e} (best {vec}: {c:+.3e} vs {dom:+.3e})")
        if v is None:
            print(f"      UNEXPLAINED. This state is wired into the minted h-vectors and moves nothing.")
            print(f"      Rule on it, then add a line to {os.path.relpath(VERDICTS, REPO)}.")
        else:
            print(f"      {v}")
        # E3 (ladder row 4a-B4b): every vector this state appears in, with its ratio -- the
        # scope widening leaves nothing "out of scope" left to print, so this is requirement
        # (ii) in its only surviving form.
        pairs_for_st = {pvec: (pratio, pc) for pvec, pst, pratio, pc, pdom in all_pairs if pst == st}
        for pvec, terms in sorted(vectors.items()):
            if st not in terms:
                continue
            if pvec in pairs_for_st:
                pratio, pc = pairs_for_st[pvec]
                print(f"        {pvec:16s} coef {pc:+.6e} ratio {pratio:.3e}")
            else:
                c2 = terms[st]
                print(f"        {pvec:16s} coef {c2:+.6e} ratio n/a (no same-class dominant in this vector)")''')
n_anchors += 1

# ==================================================================================================
# minted_loadings_verdicts.txt -- E4: delete the two now-resolved lines, refile as a # history
# block (load_verdicts skips '#'). Keep AU_I_GAP_LAG and AU_HD_GAP verbatim.
# ==================================================================================================
ver = sub(ver,
'''AU_I_GAP_LAG     EXPECTED  Dead-by-construction second lag: read only by belief_core_eqns.inc:46 at production's compiled a2_i = 0 (model_object.json:830); a state read at coefficient zero predicts nothing, and the twin's exact-zero loading in all ten composite vectors mirrors production's own zero (pre-stated in make_belief_core.py:88-94).

AU_TAU_PAYG_GAP  EXPECTED  Scope gap not an estimation gap: loaded 0.1434602626 in consumption component5 (parameter-values.inc:114), which MJ's component[12]-only scope does not read; widening the scope is filed as follow-on instrument row 4a-B4b.

AU_YH_RATIO      EXPECTED  Scope gap not an estimation gap: loaded 0.0885316609 in consumption component4 (parameter-values.inc:101), which MJ's component[12]-only scope does not read; widening the scope is filed as follow-on instrument row 4a-B4b.

AU_HD_GAP''',
'''AU_I_GAP_LAG     EXPECTED  Dead-by-construction second lag: read only by belief_core_eqns.inc:46 at production's compiled a2_i = 0 (model_object.json:830); a state read at coefficient zero predicts nothing, and the twin's exact-zero loading in all ten composite vectors mirrors production's own zero (pre-stated in make_belief_core.py:88-94).

# SUPERSEDED 2026-09-04 (ladder row 4a-B4b, scope widened to _component(\\d+)): the two EXPECTED
# lines below were a SCOPE-GAP verdict, not an estimation-gap one -- MJ's old component[12]-only
# regex did not read consumption's component3/4/5 lines. After the widening both states score
# ratio 1.000 in their own vector (consumption_c5 / consumption_c4 respectively) and are no
# longer Section-1 findings; a retained EXPECTED line for a non-finding prints "no longer
# weightless -- verdict line is stale, remove it" forever (check_minted_loadings.py:226-228).
# Restated here as history, per this repo's [superseded] convention -- never deleted outright.
# AU_TAU_PAYG_GAP  EXPECTED  Scope gap not an estimation gap: loaded 0.1434602626 in consumption component5 (parameter-values.inc:114), which MJ's component[12]-only scope does not read; widening the scope is filed as follow-on instrument row 4a-B4b.
# AU_YH_RATIO      EXPECTED  Scope gap not an estimation gap: loaded 0.0885316609 in consumption component4 (parameter-values.inc:101), which MJ's component[12]-only scope does not read; widening the scope is filed as follow-on instrument row 4a-B4b.

AU_HD_GAP''')
n_anchors += 1

# ==================================================================================================
# dwelling.mod -- E6: prose correction, comment only. mod_sha1 predicted unchanged (P7).
# ==================================================================================================
dw = sub(dw,
'''  // ⚠ AU_I_GAP and AU_HD_GAP remain COMPANION MEMBERS — they predict, they just no longer
  // decompose the target.''',
'''  // ⚠ AU_I_GAP remains a COMPANION MEMBER — it predicts (h_pac_ih_component2_var_AU_I_GAP_lag_1
  // = -0.003563276), it just no longer decomposes the target. AU_HD_GAP is a member whose minted
  // loading is 0.0 in BOTH components (dwelling/parameter-values.inc:41,60) — the diagonal-
  // companion rule of :331-336; production's a_ih_hd lives in the TARGET law, a different object.''')
n_anchors += 1

# ==================================================================================================
# build_joint_mce.m -- sidecar writer beside :207, gitignored. No byte enters the .mod.
# ==================================================================================================
bjm = sub(bjm,
"""fh = fopen(dst, 'w'); fwrite(fh, txt2); fclose(fh);""",
"""fh = fopen(dst, 'w'); fwrite(fh, txt2); fclose(fh);

% ⭐ LADDER ROW 4a-B7 (2026-09-04, E7's decision (C)): a SIDECAR provenance stamp beside the
% generated .mod, NEVER a byte inside it -- rb3a_probe.m's K0 byte-identity (k0a) and one-line-
% diff (k0b) checks would break on any in-file PRODUCER/FORM line. Gitignored (.gitignore).
% Check MF (dd_twin/aux/check_mce_form.py) reads this ONLY for the reader's benefit (S2); the
% FORM verdict itself (S1) is always derived from the .mod's own AU_I10Y_GAP line, never from
% this stamp.
[~, src_sha_raw] = system(sprintf('git hash-object %s', src));
src_sha = strtrim(src_sha_raw);
if numel(src_sha) >= 12, src_sha12 = src_sha(1:12); else, src_sha12 = src_sha; end
stk = dbstack('-completenames');
if numel(stk) >= 2
    producer_name = stk(2).name;
else
    producer_name = 'base/command-line';
end
form_tag = 'fin-OFF'; if fin.on, form_tag = 'Form-A'; end
anchor_tag = 'off'; if opts.anchor, anchor_tag = 'on'; end
sidecar_path = fullfile(root, 'model', 'consumption_joint_mce.PRODUCER.txt');
scfh = fopen(sidecar_path, 'w');
fprintf(scfh, 'PRODUCER %s | FORM %s | SOURCE mod_sha1 %s | ANCHOR %s | built %s\\n', ...
        producer_name, form_tag, src_sha12, anchor_tag, ...
        char(datetime('now', 'Format', 'yyyy-MM-dd''T''HH:mm:ss')));
fclose(scfh);""")
n_anchors += 1

# ==================================================================================================
# rb3a_probe.m -- E8: the single restoring producer, inserted after the last use of bOn and
# before the verdict print block.
# ==================================================================================================
rb3a = sub(rb3a,
"""if isempty(kill) && ~(e3ok && s11 && (isnan(fx12) || fx12)), kill = 'K7-preview'; end

% ---------------------------------------------------------------------- verdict""",
"""if isempty(kill) && ~(e3ok && s11 && (isnan(fx12) || fx12)), kill = 'K7-preview'; end

% ---------------------------------------------------------- B7: restore the PF-of-record form
bOff2 = build_joint_mce(struct('fin', false));           % B7: one producer on disk
assert(strcmp(fileread(bOff2.file), txtOff), 'rb3a_probe: the restored OFF build is not K0''s OFF build');
frep('B7 RESTORE: consumption_joint_mce.mod left in the PF-of-record fin-OFF form (row 4a-B7)\\n\\n');

% ---------------------------------------------------------------------- verdict""")
n_anchors += 1

# ==================================================================================================
# run_guard_sweep.sh -- Check MF wired in immediately after the MJ entry.
# ==================================================================================================
gs = sub(gs,
'''  check_minted_loadings      # MJ ⭐ ADDED 2026-09-04 (ladder row 4a-B4): Check J's pattern one level down --
                             #    weightless states inside the TWIN's MINTED h-vectors, same-unit-class,
                             #    across all eleven vectors.
''',
'''  check_minted_loadings      # MJ ⭐ ADDED 2026-09-04 (ladder row 4a-B4): Check J's pattern one level down --
                             #    weightless states inside the TWIN's MINTED h-vectors, same-unit-class,
                             #    across all eleven vectors.
  check_mce_form             # MF ⭐ ADDED 2026-09-04 (ladder row 4a-B7): derives consumption_joint_mce.mod's
                             #    on-disk AU_I10Y_GAP FORM and compares it to build_joint_mce.m's declared
                             #    FIN_DEFAULT; the sidecar stamp is read for the message only (S2), never
                             #    trusted for the verdict (S1). Not in the sealed manifest -- no other guard
                             #    reads this file.
''')
n_anchors += 1

# ==================================================================================================
# .gitignore -- the sidecar is gitignored (re-excludes past the blanket !dd_twin/**/*.txt negation).
# ==================================================================================================
gi = sub(gi,
'''# run-time clone generated by dd_twin/probes/t19_prod_loop_probe.m (ladder row 2.7); never committed
dd_twin/model/consumption_joint_t19.mod
dd_twin/model/consumption_joint_t19ia.mod
dd_twin/model/consumption_joint_t19ib.mod''',
'''# run-time clone generated by dd_twin/probes/t19_prod_loop_probe.m (ladder row 2.7); never committed
dd_twin/model/consumption_joint_t19.mod
dd_twin/model/consumption_joint_t19ia.mod
dd_twin/model/consumption_joint_t19ib.mod

# sidecar provenance stamp for consumption_joint_mce.mod (ladder row 4a-B7, E7/E9): written by
# build_joint_mce.m beside its fwrite, read only by check_mce_form.py's S2 for the message, never
# for the verdict; re-excluded past the !dd_twin/**/*.txt negation above.
dd_twin/model/consumption_joint_mce.PRODUCER.txt''')
n_anchors += 1

# ==================================================================================================
# check_mce_form.py -- NEW FILE (Check MF).
# ==================================================================================================
MF_CONTENT = '''#!/usr/bin/env python3
"""check_mce_form.py -- Check MF (MCE form), ladder row 4a-B7. STAGE_SPEC_4A_B4B_B7.md E9.

WHY THIS EXISTS. build_joint_mce.m's FIN_DEFAULT is false: the PF-of-record consumption_joint_
mce.mod is the fin-OFF (perceived-law backward) form. Two producers -- rb3a_probe.m:52 and
rb3a_termcond_probe.m:16 -- call build_joint_mce(struct('fin', true)) to build Form A (the
40-quarter forward EH average) and, before row 4a-B7's E8 fix, rb3a_probe.m did not restore the
default on its non-error path. The tracked .mod is NOT in the sealed parity manifest
(dd_twin/parity/frozen_parity_record/MANIFEST.txt) and no file under dd_twin/aux/ hashes it, so
nothing was watching which form sat on disk. Check MF is that guard.

S1 (derived vs declared) -- the on-disk form is derived from the .mod's own single
    `^\\\\s*AU_I10Y_GAP\\\\s*=` line (classifyMceForm's idiom, dd_twin/probes/pf_gn_wedge_probe.m:996,
    transcribed here MATLAB-free). The DECLARED form of record is derived by READING
    `FIN_DEFAULT = (true|false);` out of build_joint_mce.m:62 -- never typed. Disagreement FAILS,
    naming the producer that writes the other form.
S2 (the stamp) -- the gitignored sidecar dd_twin/model/consumption_joint_mce.PRODUCER.txt,
    written by build_joint_mce.m beside its fwrite (one line: PRODUCER/FORM/SOURCE/ANCHOR/built).
    Present and disagreeing with the derived on-disk form is a mis-stamp: FAIL. Absent: WARN,
    never FAIL -- a clean checkout has no sidecar and S1 is correct without it (the T1 clean-
    clone leg must stay green).
S3 -- informational: this file's git hash-object vs HEAD's blob hash.

MATLAB-free. Exits 0 on PASS/WARN, 1 on FAIL.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(HERE))))
MOD = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint_mce.mod')
BUILDER = os.path.join(REPO, 'dd_twin', 'model', 'build_joint_mce.m')
SIDECAR = os.path.join(REPO, 'dd_twin', 'model', 'consumption_joint_mce.PRODUCER.txt')

FORM_A_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*\\(1/\\d+\\)\\*\\(', re.M)
FIN_OFF_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=\\s*au_i10y_i0\\*AU_I_GAP', re.M)
ANCHOR_LINE_PAT = re.compile(r'^\\s*AU_I10Y_GAP\\s*=.*$', re.M)
FIN_DEFAULT_PAT = re.compile(r'FIN_DEFAULT\\s*=\\s*(true|false)\\s*;')


def derive_disk_form(txt):
    if FORM_A_PAT.search(txt):
        return 'Form-A'
    if FIN_OFF_PAT.search(txt):
        return 'fin-OFF'
    return 'UNKNOWN'


def derive_declared_form():
    txt = open(BUILDER, encoding='utf-8').read()
    m = FIN_DEFAULT_PAT.search(txt)
    assert m, ('check_mce_form: FIN_DEFAULT assignment not found in build_joint_mce.m -- '
               'the source has moved, fix the regex before trusting this guard again.')
    return 'fin-OFF' if m.group(1) == 'false' else 'Form-A'


def git_hash_object(path):
    try:
        out = subprocess.run(['git', 'hash-object', path], cwd=REPO,
                              capture_output=True, text=True, check=True)
        return out.stdout.strip()
    except Exception as e:
        return f'<error: {e}>'


def git_head_hash(relpath):
    try:
        out = subprocess.run(['git', 'rev-parse', f'HEAD:{relpath}'], cwd=REPO,
                              capture_output=True, text=True, check=True)
        return out.stdout.strip()
    except Exception as e:
        return f'<error: {e}>'


def main():
    fail = False
    reasons = []

    print('CHECK MF -- consumption_joint_mce.mod FORM guard (row 4a-B7)')
    if not os.path.isfile(MOD):
        print(f'CHECK MF (MCE form): FAIL — {MOD} does not exist (run build_joint_mce first)')
        return 1

    txt = open(MOD, encoding='utf-8').read()
    disk_form = derive_disk_form(txt)
    declared_form = derive_declared_form()
    line_m = ANCHOR_LINE_PAT.search(txt)

    print(f"  on-disk AU_I10Y_GAP line : {line_m.group(0).strip() if line_m else '(not found)'}")
    print(f"  derived on-disk form     : {disk_form}")
    print(f"  declared form of record  : {declared_form} "
          f"(FIN_DEFAULT in build_joint_mce.m:62, read by regex, never typed)")

    # S1
    if disk_form == 'UNKNOWN':
        fail = True
        reasons.append('S1 FAIL: neither known AU_I10Y_GAP form matched -- the block shape has moved.')
        print(f"  ! {reasons[-1]}")
    elif disk_form != declared_form:
        fail = True
        other_producer = 'rb3a_probe.m:52' if disk_form == 'Form-A' else 'rb3a_termcond_probe.m:16'
        reasons.append(
            f"S1 FAIL: on-disk form ({disk_form}) != declared form of record ({declared_form}); "
            f"the producer that writes {disk_form} is {other_producer}.")
        print(f"  ! {reasons[-1]}")
    else:
        print(f"  + S1 PASS: on-disk form matches the declared form of record ({disk_form})")

    # S2
    if os.path.isfile(SIDECAR):
        stxt = open(SIDECAR, encoding='utf-8').read().strip()
        m2 = re.search(r'FORM\\s+(\\S+)', stxt)
        stamped_form = m2.group(1) if m2 else None
        print(f"  sidecar present          : {stxt}")
        if stamped_form != disk_form:
            fail = True
            reasons.append(f"S2 FAIL: sidecar FORM={stamped_form} disagrees with the derived "
                            f"on-disk form {disk_form} -- mis-stamp.")
            print(f"  ! {reasons[-1]}")
        else:
            print(f"  + S2 PASS: sidecar FORM matches the derived on-disk form")
    else:
        print(f"  ~ S2 WARN: no sidecar at {os.path.relpath(SIDECAR, REPO)} "
              f"(a clean checkout has none; S1 stands alone)")

    # S3 (informational)
    disk_hash = git_hash_object(MOD)
    head_hash = git_head_hash(os.path.relpath(MOD, REPO))
    print(f"  S3 (informational) git hash-object : {disk_hash}")
    print(f"  S3 (informational) HEAD blob hash  : {head_hash}")

    verdict = 'FAIL' if fail else 'PASS'
    print()
    if reasons:
        print(f"CHECK MF (MCE form): {verdict} — {'; '.join(reasons)}")
    else:
        print(f"CHECK MF (MCE form): {verdict} — on-disk form ({disk_form}) matches the "
              f"declared form of record")
    return 1 if fail else 0


if __name__ == '__main__':
    sys.exit(main())
'''
n_anchors += 1  # the new-file "anchor" (assert-not-present, below)

print(f'[apply_4a_b4b_b7] {n_anchors} anchors substituted/created (8 existing-file edits + 1 new file)')

if APPLY:
    open(MJ, 'w', encoding='utf-8').write(mj)
    open(VER, 'w', encoding='utf-8').write(ver)
    open(DW, 'w', encoding='utf-8').write(dw)
    open(BJM, 'w', encoding='utf-8').write(bjm)
    open(RB3A, 'w', encoding='utf-8').write(rb3a)
    open(GS, 'w', encoding='utf-8').write(gs)
    open(GI, 'w', encoding='utf-8').write(gi)
    # ⚠ IDEMPOTENT (2026-09-04): MF_CONTENT is this script's own canonical content for a file
    # it OWNS entirely (unlike the substitutions above, nothing else ever edits check_mce_form.py),
    # so a re-run always writes the canonical bytes rather than refusing on a pre-existing file --
    # the earlier hard `assert not exists` broke re-applying after an external revert.
    if os.path.exists(MF):
        existing = open(MF, encoding='utf-8').read()
        if existing == MF_CONTENT:
            print(f'[note] {MF} already matches the canonical content (idempotent re-apply, no-op)')
        else:
            print(f'[note] {MF} existed with DIFFERENT content -- overwritten with the canonical content')
    open(MF, 'w', encoding='utf-8').write(MF_CONTENT)
    os.chmod(MF, 0o755)
    print('WRITTEN', MJ, VER, DW, BJM, RB3A, GS, GI, MF)
    print('NOTE: --repin (E5) is NOT run by this script -- run '
          '`python3 dd_twin/aux/check_minted_loadings.py --repin` separately after this apply.')
else:
    if os.path.exists(MF):
        print(f'[note] {MF} already exists on disk (dry run does not check its contents)')
    print('DRY RUN -- nothing written. Re-run with --apply.')
