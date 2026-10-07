# -*- coding: utf-8 -*-
# apply_2_4b_fix.py -- LADDER ROW 2.4b, ADDENDUM A1 (2026-09-03): battery L25A ABORTED in the stage's own
# control C3 ("AU_RP_K is not 0 at its launch quarter") before any model ran. Diagnosis (L25A_pilot.log:4086):
# AU_P_IB_L is on the ECM-ZERO-AT-LAUNCH base (§8.3's third convention, pibl(i0n) = pibstar(i0n)) and
# AU_P_QNM_L on the launch-zero base a quarter earlier, so the raw difference carries the base offset
# -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n) that production's rp_k (SS 0) does not. Fix = the named
# re-centring constant au_rpk_launch (the AU_Q_GAP / au_q_gap_launch idiom, P57 class), its algebra asserted.
# Applied ON TOP of apply_2_4b.py's state. Dry run without --apply.
import io, os, sys
os.chdir('/Users/davidstephan/Documents/AUSPAC/auspac')
APPLY = '--apply' in sys.argv
def load(p): return io.open(p, encoding='utf-8').read()
def save(p, s): io.open(p, 'w', encoding='utf-8').write(s)
edits = {}
def rep(p, old, new):
    s = edits.get(p) or load(p)
    assert s.count(old) == 1, (p, old[:80], s.count(old)); edits[p] = s.replace(old, new)

FM = 'blocks/financial.mod'
rep(FM, "au_rkb_rpk\nau_rkb_cit\n// ---- M6 STAGE 5: production's foreign block + the alpha_s_pi leg. Placeholders only --\n",
"""au_rkb_rpk
au_rkb_cit
// ROW 2.4b ADDENDUM A1: the re-centring constant of AU_RP_K (the family's two levels sit on DIFFERENT bases;
// SET from the data in financial.m and its algebra asserted there; the au_q_gap_launch / P57 idiom).
au_rpk_launch
// ---- M6 STAGE 5: production's foreign block + the alpha_s_pi leg. Placeholders only --
""")
rep(FM, "au_rkb_cit    = 2.71;     // = (1 - au_rkb_ar_L1)*alpha_CIT\n",
"""au_rkb_cit    = 2.71;     // = (1 - au_rkb_ar_L1)*alpha_CIT
au_rpk_launch = 0.0;      // SET by financial.m: (AU_P_IB_L - AU_P_QNM_L) at the family's launch quarter (ADDENDUM A1)
""")
rep(FM, "  // au_pac.mod:2777  rp_k = p_IB_level - pQ_level_nm. PORT; residual-free; both levels PERCENT on the family's\n  // launch base (prices [A2a]/[A2b], CONTROL A-C2: 0 at the launch date, which is production's SS rp_k = 0).\n  [name='AU_RP_K']\n  AU_RP_K = AU_P_IB_L - AU_P_QNM_L;\n",
"""  // au_pac.mod:2777  rp_k = p_IB_level - pQ_level_nm. PORT; residual-free; both levels PERCENT.
  // ⛔ ADDENDUM A1 (2026-09-03; battery L25A aborted on control C3 -- the prereg's premise "both levels are 0 at
  // launch" was FALSE): AU_P_IB_L is on the ECM-ZERO-AT-LAUNCH base (§8.3, pibl(i0n) = pibstar(i0n) =
  // omega_pib*AU_P_QNM_L(i0n) + (1-omega_pib)*AU_P_M_L(i0n)) and AU_P_QNM_L on the launch-zero base one quarter
  // EARLIER (i0c = 1 vs i0n = 2), so the raw difference carries a BASE OFFSET of -(1-omega_pib)*(AU_P_QNM_L -
  // AU_P_M_L)(i0n) that production's rp_k (SS 0, both levels 0) does not. The object production's leg reads is
  // the DEVIATION from that steady state, so the auspac's AU_RP_K is the raw difference MINUS its launch value,
  // carried as the NAMED constant au_rpk_launch (a constant, no economics -- the AU_Q_GAP / au_q_gap_launch
  // P57 idiom; cg_k, which reads the CHANGE, is untouched). financial.m asserts the offset's algebra (C3).
  [name='AU_RP_K']
  AU_RP_K = AU_P_IB_L - AU_P_QNM_L - au_rpk_launch;
""")

FF = 'blocks/financial.m'
rep(FF, "h24b_rpk = dbase.AU_P_IB_L.data - dbase.AU_P_QNM_L.data;\ndbase.AU_RP_K = dseries(h24b_rpk, dbase.dates(1), 'AU_RP_K');\n",
"""% ⛔ ADDENDUM A1 (2026-09-03; L25A ABORTED HERE on C3, L25A_pilot.log:4086): AU_P_IB_L is on the ECM-ZERO-AT-LAUNCH
% base (§8.3's third convention: pibl(i0n) = pibstar(i0n) = omega_pib*AU_P_QNM_L(i0n) + (1-omega_pib)*AU_P_M_L(i0n))
% and AU_P_QNM_L on the launch-zero base one quarter EARLIER (i0c = 1 vs i0n = 2), so the raw difference carries a
% BASE OFFSET -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n) that production's rp_k (SS 0 with both levels 0) does
% not. The prereg's §0 claimed both levels launch-zero; C3 refuted it before any model ran. The deviation from
% production's steady state is the raw difference MINUS its launch value, carried as the NAMED re-centring constant
% au_rpk_launch (the AU_Q_GAP / au_q_gap_launch idiom, P57 class: a constant, no economics; cg_k reads the CHANGE
% and is untouched). The offset's ALGEBRA is asserted below (C3), so a base change in either level fails loudly.
h24b_raw = dbase.AU_P_IB_L.data - dbase.AU_P_QNM_L.data;
for h24b_nm = {'AU_P_IB_STAR_L', 'AU_P_M_L'}
    assert(any(strcmp(dbase.name, h24b_nm{1})), 'financial ROW 2.4b: %s is not on the dbase (prices must have run)', h24b_nm{1});
end
h24b_i0 = find(isfinite(dbase.AU_P_IB_STAR_L.data), 1, 'first');        % the family's launch quarter i0n
assert(~isempty(h24b_i0) && abs(dbase.AU_P_IB_L.data(h24b_i0) - dbase.AU_P_IB_STAR_L.data(h24b_i0)) < 1e-12, ...
    'financial ROW 2.4b: AU_P_IB_L is not ECM-zero at the family launch (prices A-C2, read from this side)');
h24b_off = h24b_raw(h24b_i0);
h24b_rpk = h24b_raw - h24b_off;
dbase.AU_RP_K = dseries(h24b_rpk, dbase.dates(1), 'AU_RP_K');
""")
rep(FF, "h24b_i0 = find(isfinite(h24b_rpk), 1, 'first');\nassert(~isempty(h24b_i0) && abs(h24b_rpk(h24b_i0)) < 1e-12, ...\n    'ROW 2.4b (C3): AU_RP_K is not 0 at its launch quarter -- the two levels are on different bases (§8.2)');\n",
"""% C3 (ADDENDUM A1 form): the launch offset IS the base algebra -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n), to 1e-10
% (omega_pib READ from model_object.json), and the re-centred series is 0 there = production's SS rp_k = 0.
h24b_PJ = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
h24b_omega = h24b_PJ.param(find(strcmp({h24b_PJ.param.name}, 'omega_pib'), 1)).value;
h24b_off_alg = -(1 - h24b_omega) * (dbase.AU_P_QNM_L.data(h24b_i0) - dbase.AU_P_M_L.data(h24b_i0));
assert(abs(h24b_off - h24b_off_alg) < 1e-10, ...
    'ROW 2.4b (C3): the launch offset %.6e is not -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L)(i0n) = %.6e -- a level changed base (§8.2/§8.3)', ...
    h24b_off, h24b_off_alg);
assert(abs(h24b_rpk(h24b_i0)) < 1e-12, 'ROW 2.4b (C3): the re-centred AU_RP_K is not 0 at the family launch');
fprintf('financial ROW 2.4b (C3): AU_RP_K launch offset %+.6e = -(1-omega_pib)*(pqnml - pml)(i0n) %+.6e; re-centred to 0 at %s\\n', ...
        h24b_off, h24b_off_alg, char(dbase.dates(h24b_i0)));
""")
rep(FF, "dynare('financial', 'nopreprocessoroutput', 'notime')\n",
"""dynare('financial', 'nopreprocessoroutput', 'notime')
% ROW 2.4b ADDENDUM A1: the re-centring constant, SET from the data (computed above, before the model existed).
set_param_value('au_rpk_launch', h24b_off);
assert(abs(pval('au_rpk_launch') - h24b_off) < 1e-12, 'ROW 2.4b: au_rpk_launch did not land');
""")
rep(FF, "fprintf(fid, '  AU_RP_K = AU_P_IB_L - AU_P_QNM_L (au_pac.mod:2777, PORT, residual-free): launch %s value %.2e; sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION).\\n', char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);\n",
"""fprintf(fid, '  %-16s = %+.10f   <- DERIVED from the data (ADDENDUM A1): (AU_P_IB_L - AU_P_QNM_L) at the family launch %s,\\n', 'au_rpk_launch', pval('au_rpk_launch'), char(dbase.dates(h24b_i0)));
fprintf(fid, '                     = -(1-omega_pib)*(AU_P_QNM_L - AU_P_M_L) there (%+.10f, asserted to 1e-10): the two levels sit on\\n', h24b_off_alg);
fprintf(fid, '                     different bases (ECM-zero-at-launch vs launch-zero, §8.3) and production''s rp_k has SS 0, so the\\n');
fprintf(fid, '                     user cost reads the DEVIATION; a re-centring constant, no economics (the au_q_gap_launch / P57 idiom).\\n');
fprintf(fid, '  AU_RP_K = AU_P_IB_L - AU_P_QNM_L - au_rpk_launch (au_pac.mod:2777, PORT, residual-free): 0 at launch %s (%.2e); sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION).\\n', char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);
""")
print('every anchor matched exactly once in', len(edits), 'files:', sorted(edits))
if APPLY:
    for p, s in edits.items(): save(p, s)
    print('APPLIED')
else:
    print('DRY RUN -- nothing written')
