#!/usr/bin/env python3
"""apply_co8_e1.py <ROOT> [--allow-real] -- programme CO, row CO8 step E1 (owners' income on the nominal layer; gate au_own_on,
reference X_AU_OWNREF; the pilot-built form with the reference varexo, NOT the Tier D literal variant).

Edits ONLY two files under <ROOT> (a workspace copy of the repo; NEVER resolved from __file__):
  <ROOT>/auspac/model/apply_review_rows.m   (joint block after ROW TB, history block, closing fprintf)
  <ROOT>/auspac/parity/auspac_baseline.m    (gate name after the jtb line, reference fill after the TB fill)
Text is the verbatim MATLAB of research/model_build/programmes/close_out_2026-11-13/specs/CO8_SPEC.md section 3, E1 Edits 1-3.
Every anchor is asserted to occur exactly once; the script refuses if 'au_own_on' is already in either file; both files are computed
in memory first and written only if every anchor held. Guard Check CA (E5), the probe and pins are OWED AT LANDING.
"""
import argparse, sys
from pathlib import Path

ARR = 'auspac/model/apply_review_rows.m'
BAS = 'auspac/parity/auspac_baseline.m'
GATE = 'au_own_on'

JOINT_BLOCK = r"""% ---- ROW CO8.E1 (research/model_build/programmes/close_out_2026-11-13/specs/CO8_SPEC.md; finding A6, review row 1.3 proper). The foreign owners'
% income read a fixed weight (au_phi_fo*au_wqn_m) times the A$ commodity price at the equilibrium real rate, the bulk wedge and the mining output
% gap, gross of tax. It now moves with the sector layer's mining surplus: the foreign share of AU_GOS_M net of company tax and royalties, booked
% on the objects and timing AU_REV_RES_GAP uses, so the foreign, government and resident claims on a mining surplus sum to it. Gap form
% (X_AU_OWNREF: the realised difference on history; the all-terms-off no-shock path on the projection; gate au_own_on): no residual, history or
% no-shock path moves. Reopens SP.H5R's equilibrium-rate owners' leg (R288/R289) under R435, carrying its LR3 eps_pibar_au NFA test.
aow = 'AU_INC_OUT_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP)';
aoe = '-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP;';
arv = 'AU_REV_RES_GAP =  100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-au_gosm_y0)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0);';
assert(numel(strfind(txt, [aow aoe])) == 1, 'apply_review_rows ROW CO8.E1: the AU_INC_OUT_GAP equation');
assert(numel(strfind(txt, arv)) == 1 && numel(strfind(txt, 'AU_GOS_M =  AU_VN_M - AU_COE_M;')) == 1, 'apply_review_rows ROW CO8.E1: the resource-revenue law or the mining surplus moved (the shares must book the same objects)');
txt = strrep(txt, [aow aoe], ['AU_INC_OUT_GAP =  AU_OWN_GAP+au_own_on*(AU_OWN_N-AU_OWN_GAP-X_AU_OWNREF)' aoe newline newline ...
      sprintf('\t[blockname='''',name=''AU_OWN_GAP'']') newline ...
      sprintf('\tAU_OWN_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP);') newline newline ...
      sprintf('\t[blockname='''',name=''AU_OWN_N'']') newline ...
      sprintf('\tAU_OWN_N =  100*au_phi_fo*((1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_OWN_GAP\n\tAU_OWN_N\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_OWN_GAP / AU_OWN_N not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_own_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_own_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_OWNREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_OWNREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_own_on = 1;   // ROW CO8.E1: the owners'' income on the nominal layer, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_own_on not assigned');
"""

HIST_BLOCK = r"""    assert(all(ismember({'AU_GOS_M', 'AU_VN_M', 'AU_YEN', 'AU_PCOM_AUD_EQ', 'AU_QM_GAP'}, db.name)), 'apply_review_rows ROW CO8.E1: dbase_updated lacks a mining-surplus or owners'' history');
    pv = @(n) str2double(regexp(txt, ['(?<![A-Za-z0-9_])' n '\s*=\s*([-0-9.eE+]+)\s*;'], 'tokens', 'once'));
    pp = cellfun(pv, {'au_phi_fo', 'au_wqn_m', 'au_pcom_aud_norm', 'au_chi_cit_gos', 'au_chi_roy_vn'}); assert(all(isfinite(pp)), 'apply_review_rows ROW CO8.E1: an owners'' parameter is not a numeric literal in the joint');
    og = pp(1)*pp(2)*(100*(db.AU_PCOM_AUD_EQ.data - pp(3)) + 100*db.AU_QM_GAP.data);   % AU_PBW_DEV is zero on history (ROW BW)
    vy = db.AU_VN_M.data./db.AU_YEN.data; on = 100*pp(1)*((1 - pp(4))*db.AU_GOS_M.data./db.AU_YEN.data - pp(5)*[NaN; vy(1:end-1)]);
    ox = on - og; ox(~isfinite(ox)) = 0;   % ROW CO8.E1: X_AU_OWNREF is the realised difference, so the term is zero on history
    db.AU_OWN_GAP = dseries(og, db.dates(1), 'AU_OWN_GAP'); db.AU_OWN_N = dseries(on, db.dates(1), 'AU_OWN_N'); db.X_AU_OWNREF = dseries(ox, db.dates(1), 'X_AU_OWNREF');
    fprintf('apply_review_rows ROW CO8.E1: owners'' histories written (gap object last %.4f, nominal layer last %.4f, reference last %.4f)\n', og(end), on(end), ox(end));
"""

BAS_GATE = "    jow = find(strcmp(exon, 'X_AU_OWNREF'), 1); if ~isempty(jow), gnm{end+1} = 'au_own_on'; end   % ROW CO8.E1: off on the reference pass\n"

BAS_FILL = r"""        if ~isempty(jow)   % ROW CO8.E1: the owners' income on the nominal layer less the gap object, the same quarter
            oq = sref.AU_OWN_N.data - sref.AU_OWN_GAP.data; X0(:, jow) = oq(ilast + (1:T));
            fprintf('auspac_baseline ROW CO8.E1: X_AU_OWNREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\n', X0(1, jow), T, X0(T, jow));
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
    m = [l for l in text.split('\n') if l.startswith(startswith)]
    if len(m) != 1:
        sys.exit('STOP: %s: %d lines start with %r (expected 1)' % (what, len(m), startswith))
    return m[0]


def edit_arr(t):
    # 1. joint block: after the ROW TB block's au_tbn_on assignment line, before ROW KD
    a = "assert(numel(txt) > n0, 'apply_review_rows: au_tbn_on not assigned');\n"
    t = insert_after(t, a, JOINT_BLOCK, 'ROW TB tail (au_tbn_on not assigned)')
    print('EDIT apply_review_rows.m: ROW CO8.E1 joint block inserted after the ROW TB block (before ROW KD)')
    # 2. history block: before the db.AU_ABS_L / db.save line, inside `if nargin >= 2 && ~isempty(root)`
    hl = line_anchor(t, '    db.AU_ABS_L = dseries(', 'db.AU_ABS_L line')
    t = insert_before(t, hl + '\n', HIST_BLOCK, 'db.AU_ABS_L line')
    print('EDIT apply_review_rows.m: ROW CO8.E1 history block inserted before the db.AU_ABS_L / db.save line')
    # 3. closing fprintf
    cl = line_anchor(t, "fprintf('apply_review_rows: %s -- rows ", 'closing fprintf')
    tail = " applied\\n', modpath);"
    if cl.count(tail) != 1:
        sys.exit('STOP: closing fprintf does not end with the expected text')
    t = t.replace(cl, cl.replace(tail, ', CO8.E1' + tail))
    print('EDIT apply_review_rows.m: closing fprintf names CO8.E1')
    return t


def edit_bas(t):
    jtb = line_anchor(t, "    jtb = find(strcmp(exon, 'X_AU_TBNREF'), 1); if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end", 'jtb line')
    t = insert_after(t, jtb + '\n', BAS_GATE, 'jtb line')
    print('EDIT auspac_baseline.m: jow gate line inserted after the jtb line')
    tf = line_anchor(t, "            fprintf('auspac_baseline REVIEW ROW TB: X_AU_TBNREF filled", 'TB fill fprintf')
    t = insert_after(t, tf + '\n        end\n', BAS_FILL, 'TB fill fprintf + end')
    print('EDIT auspac_baseline.m: X_AU_OWNREF fill inserted after the TB fill block')
    return t


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('root', help='workspace root containing auspac/ (REQUIRED)')
    ap.add_argument('--allow-real', action='store_true', help='permit ROOT to be the repo this script lives in')
    a = ap.parse_args()
    root = Path(a.root).resolve()
    here_repo = Path(__file__).resolve().parents[5]
    if root == here_repo and not a.allow_real:
        sys.exit('STOP: ROOT is the real repo containing this script (%s); pass --allow-real only for the landing apply' % root)
    p_arr, p_bas = root / ARR, root / BAS
    for p in (p_arr, p_bas):
        if not p.is_file():
            sys.exit('STOP: missing %s' % p)
    ta, tb = p_arr.read_text(encoding='utf-8'), p_bas.read_text(encoding='utf-8')
    if GATE in ta or GATE in tb:
        sys.exit('STOP: %s already present in %s or %s -- row CO8.E1 is already applied (refusing)' % (GATE, p_arr, p_bas))
    na, nb = edit_arr(ta), edit_bas(tb)
    if not all(x.isascii() for x in (JOINT_BLOCK, HIST_BLOCK, BAS_GATE, BAS_FILL)):
        sys.exit('STOP: inserted text carries non-ASCII characters')
    p_arr.write_text(na, encoding='utf-8'); p_bas.write_text(nb, encoding='utf-8')
    print('WROTE %s' % p_arr); print('WROTE %s' % p_bas)
    print('OWED AT LANDING (not applied here): ca_account_probe.m + run_sector_probe.sh call, check_ca_account.py (Check CA, E5; draft in tools/check_ca_draft.py), pins/registrations for Check CA, Check V/I/DICT/DD-DESC/DD-APP/TT for +2 endo +1 param +1 exo, system_roots_probe read, restated NFA LR acceptance clause (spec 7.3) before Tier D')


if __name__ == '__main__':
    main()
