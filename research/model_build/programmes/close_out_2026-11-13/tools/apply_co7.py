#!/usr/bin/env python3
"""apply_co7.py <ROOT> --cx <CX> --delta <DELTA> [--allow-real] -- programme CO, row CO7 (farm harvest in an in-transit stock).

Edits ONLY two files under <ROOT> (a workspace copy of the repo; NEVER resolved from __file__):
  <ROOT>/auspac/model/apply_review_rows.m   (joint block after ROW KD, history block, closing fprintf)
  <ROOT>/auspac/parity/auspac_baseline.m    (gate name after the jkd line, reference fill after the KD fill)
Text is the verbatim MATLAB of research/model_build/programmes/close_out_2026-11-13/specs/CO7_SPEC.md sections 3.2 and 3.3.
Every anchor is asserted to occur exactly once; the script refuses if 'au_ags_on' is already in either file; both files are
computed in memory first and written only if every anchor held. Nothing else is touched (guards, probes, pins are OWED AT LANDING).

--cx and --delta have NO default (the spec leaves <CX> and <DELTA> to be read from Check IOA's alpha_xag on the live dump and from
tools/co7_t0.py); they are written into apply_review_rows.m as numeric literals.
"""
import argparse, os, re, sys
from pathlib import Path

ARR = 'auspac/model/apply_review_rows.m'
BAS = 'auspac/parity/auspac_baseline.m'
GATE = 'au_ags_on'

JOINT_BLOCK = r"""% ---- ROW CO7 (programme CO, register 1.-NNNN; the farm-harvest finding of 1.-1173). Farm output is a supply process, the farm export
% host ships a harvest with a lag (R414: impact au_xag_a, EC au_ecm_xag) and farm-held inventories are exogenous (R414), so the part of a
% harvest not yet shipped landed in residual MARKET output (-0.35 % at Q1 for a 10 % harvest; Check SEC S6 -0.82 per $ of farm VA). In
% the ABS data it sits in TOTAL inventories on impact -- 0.56 per $ (t 2.49), mostly NON-FARM (0.46; farm-held 0.10), which FS2 did not
% read (farm-held only). AU_S_AGS is that in-transit stock: farm output less the farm VA content of farm exports (au_ags_cx, Check IOA's
% alpha_xag), net of its reference ratio scaled by trend efficiency, drawn down at au_ags_d; its change AU_IV_AGS enters inventories.
% Farm exports do NOT read it (FS2: the stock term is wrong-signed). Gap form (X_AU_AGSREF: the realised ratio on history; the
% all-terms-off no-shock path on the projection; gate au_ags_on), so no history, estimate or no-shock path moves.
cx_co7 = @@CX@@; d_co7 = @@DELTA@@;   % cx_co7: Check IOA alpha_xag on the live dump (CO7 spec 3.1); d_co7: tools/co7_t0.py (evidence/co7_t0.txt)
aco7 = 'AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM;';
assert(numel(strfind(txt, aco7)) == 1, 'apply_review_rows ROW CO7: the AU_IV_L equation');
txt = strrep(txt, aco7, ['AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM+AU_IV_AGS;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_S_AGS'']') newline sprintf('\tAU_S_AGS =  (1-au_ags_d)*AU_S_AGS(-1)+au_ags_on*(AU_Q_AG-au_ags_cx*AU_X_AG-exp(AU_ELS_L)*X_AU_AGSREF);') newline newline ...
      sprintf('\t[blockname='''',name=''AU_IV_AGS'']') newline sprintf('\tAU_IV_AGS =  AU_S_AGS-AU_S_AGS(-1);')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_S_AGS\n\tAU_IV_AGS\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_S_AGS / AU_IV_AGS not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ags_on\n\tau_ags_d\n\tau_ags_cx\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ags_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_AGSREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_AGSREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ags_on = 1;   // REVIEW ROW CO7: the unshipped harvest goes to an in-transit stock, gap form (auspac_baseline sets 0 for one no-shock pass)\n') ...
      sprintf('au_ags_d = %.16g;   // REVIEW ROW CO7: the stock''s draw-down speed, CALIBRATED at the diagonal-weight fit with omega = 1 imposed; weakly identified, 0.48 to 0.81 by procedure (tools/co7_t0.py)\n', d_co7) ...
      sprintf('au_ags_cx = %.16g;   // REVIEW ROW CO7: farm VA per $ of farm exports = Check IOA alpha_xag (asserted there, S6)\n', cx_co7) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ags_* not assigned');
"""

HIST_BLOCK = r"""    assert(all(ismember({'AU_Q_AG', 'AU_X_AG', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW CO7: dbase_updated lacks AU_Q_AG, AU_X_AG or AU_ELS_L');
    agx = (db.AU_Q_AG.data - cx_co7*db.AU_X_AG.data) ./ exp(db.AU_ELS_L.data); agx(~isfinite(agx)) = 0;   % REVIEW ROW CO7: the realised ratio, so the stock is zero on history
    db.AU_S_AGS = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_S_AGS'); db.AU_IV_AGS = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_IV_AGS');
    db.X_AU_AGSREF = dseries(agx, db.dates(1), 'X_AU_AGSREF'); fprintf('apply_review_rows ROW CO7: X_AU_AGSREF history written (last %.6f)\n', agx(end));
"""

BAS_GATE = "    jag = find(strcmp(exon, 'X_AU_AGSREF'), 1); if ~isempty(jag), gnm{end+1} = 'au_ags_on'; end   % REVIEW ROW CO7: the in-transit farm stock is off on the reference pass\n"

BAS_FILL = r"""        if ~isempty(jag)   % REVIEW ROW CO7: farm output less the farm content of farm exports, over trend efficiency, the same quarter
            cxa = M_.params(strcmp(M_.param_names, 'au_ags_cx')); assert(numel(cxa) == 1, 'auspac_baseline ROW CO7: au_ags_cx not found');
            aq = (sref.AU_Q_AG.data - cxa*sref.AU_X_AG.data) ./ exp(sref.AU_ELS_L.data); X0(:, jag) = aq(ilast + (1:T));
            fprintf('auspac_baseline REVIEW ROW CO7: X_AU_AGSREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jag), T, X0(T, jag));
        end
"""


def once(text, anchor, what):
    n = text.count(anchor)
    if n != 1:
        sys.exit('STOP: anchor for %s occurs %d times (expected exactly 1): %r' % (what, n, anchor[:100]))
    return text.index(anchor)


def insert_after(text, anchor, block, what):
    i = once(text, anchor, what) + len(anchor)
    return text[:i] + block + text[i:]


def insert_before(text, anchor, block, what):
    i = once(text, anchor, what)
    return text[:i] + block + text[i:]


def line_anchor(text, startswith, what):
    """the full text of the unique line that starts with `startswith` (no newline)"""
    m = [l for l in text.split('\n') if l.startswith(startswith)]
    if len(m) != 1:
        sys.exit('STOP: %s: %d lines start with %r (expected 1)' % (what, len(m), startswith))
    return m[0]


def edit_arr(t, cx, d):
    # 1. joint block: after the ROW KD block's last statement, before the (unique, in this position) history `if`
    # (2026-11-13: ROW CO2 now sits between ROW KD and the history `if`, so the anchor is the KD tail line alone)
    a = "assert(numel(txt) > n0, 'apply_review_rows: au_kd_on not assigned');\n"
    blk = JOINT_BLOCK.replace('@@CX@@', cx).replace('@@DELTA@@', d)
    i = once(t, a, 'ROW KD tail') + len(a)
    t = t[:i] + blk + t[i:]
    print('EDIT apply_review_rows.m: ROW CO7 joint block inserted after the ROW KD block (cx %s, delta %s)' % (cx, d))
    # 2. history block: after the unique 'ROWS 4.1/BW/KD/TB: reference histories written' fprintf line, before the db.AU_ABS_L / db.save line
    fl = line_anchor(t, "    fprintf('apply_review_rows ROWS 4.1/BW/KD/TB: reference histories written", 'history fprintf')
    t = insert_after(t, fl + '\n', HIST_BLOCK, 'history fprintf line')
    print('EDIT apply_review_rows.m: ROW CO7 history block inserted after the ROWS 4.1/BW/KD/TB fprintf (before db.save)')
    # 3. closing fprintf
    cl = line_anchor(t, "fprintf('apply_review_rows: %s -- rows ", 'closing fprintf')
    tail = " applied\\n', modpath);"
    if cl.count(tail) != 1:
        sys.exit('STOP: closing fprintf does not end with the expected text')
    new = cl.replace(tail, ', CO7' + tail)
    t = t.replace(cl, new)
    print('EDIT apply_review_rows.m: closing fprintf names CO7')
    return t


def edit_bas(t):
    jkd = line_anchor(t, "    jkd = find(strcmp(exon, 'X_AU_KDREF'), 1); if ~isempty(jkd), gnm{end+1} = 'au_kd_on'; end", 'jkd line')
    t = insert_after(t, jkd + '\n', BAS_GATE, 'jkd line')
    print('EDIT auspac_baseline.m: jag gate line inserted after the jkd line')
    kf = line_anchor(t, "            fprintf('auspac_baseline REVIEW ROW KD: X_AU_KDREF filled", 'KD fill fprintf')
    anc = kf + '\n        end\n'
    t = insert_after(t, anc, BAS_FILL, 'KD fill fprintf + end')
    print('EDIT auspac_baseline.m: X_AU_AGSREF fill inserted after the KD fill block')
    return t


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('root', help='workspace root containing auspac/ (REQUIRED)')
    ap.add_argument('--cx', required=True, help='au_ags_cx literal (Check IOA alpha_xag)')
    ap.add_argument('--delta', required=True, help='au_ags_d literal (tools/co7_t0.py)')
    ap.add_argument('--allow-real', action='store_true', help='permit ROOT to be the repo this script lives in')
    a = ap.parse_args()
    root = Path(a.root).resolve()
    for k, v in (('cx', a.cx), ('delta', a.delta)):
        if not re.fullmatch(r'[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)?', v):
            sys.exit('STOP: --%s must be a plain positive decimal literal, got %r' % (k, v))
    if not (0 < float(a.delta) <= 1) or not float(a.cx) > 0:
        sys.exit('STOP: need 0 < delta <= 1 and cx > 0')
    here_repo = Path(__file__).resolve().parents[5]
    if root == here_repo and not a.allow_real:
        sys.exit('STOP: ROOT is the real repo containing this script (%s); pass --allow-real only for the landing apply' % root)
    p_arr, p_bas = root / ARR, root / BAS
    for p in (p_arr, p_bas):
        if not p.is_file():
            sys.exit('STOP: missing %s' % p)
    ta, tb = p_arr.read_text(encoding='utf-8'), p_bas.read_text(encoding='utf-8')
    if GATE in ta or GATE in tb:
        sys.exit('STOP: %s already present in %s or %s -- row CO7 is already applied (refusing)' % (GATE, p_arr, p_bas))
    na, nb = edit_arr(ta, a.cx, a.delta), edit_bas(tb)
    if not all(x.isascii() for x in (JOINT_BLOCK, HIST_BLOCK, BAS_GATE, BAS_FILL)):
        sys.exit('STOP: inserted text carries non-ASCII characters')
    p_arr.write_text(na, encoding='utf-8'); p_bas.write_text(nb, encoding='utf-8')
    print('WROTE %s' % p_arr); print('WROTE %s' % p_bas)
    print('OWED AT LANDING (not applied here): check_io_account.py edits + new S6, io_account_probe.m V, extra_arms_probe.m RAW, sector_leak_pin.txt re-pin, Check V/I/DICT/DD-DESC/DD-APP/TT, KNOWN_LIMITATIONS disclosure 52, system-roots probe, Glance; register number replaces 1.-NNNN in the ROW CO7 comment')


if __name__ == '__main__':
    main()
