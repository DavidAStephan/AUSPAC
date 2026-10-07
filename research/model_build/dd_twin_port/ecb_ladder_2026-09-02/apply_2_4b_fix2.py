# -*- coding: utf-8 -*-
# apply_2_4b_fix2.py -- LADDER ROW 2.4b, ADDENDUM A2 (2026-09-03): battery L25B ABORTED in the stage's own control
# C4 ("AU_RP_K is not finite over the whole OLS range"). Measured on the aborted run's database: AU_P_IB_L /
# AU_P_QNM_L / AU_P_M_L end at 2025Q4 (the composite's inputs) and AU_TAU_CIT_GAP's window ends 2025Q4, while the
# block's `ok` range reaches 2026Q1. The user-cost OLS runs on rangeRKB (cut to the last quarter every regressor
# exists, ONE quarter shorter, this equation only) and the sample effect is measured against the previous auspac
# export. Applied on top of apply_2_4b.py + apply_2_4b_fix.py. Dry run without --apply.
import io, os, sys
os.chdir('/Users/davidstephan/Documents/AUSPAC/auspac')
APPLY = '--apply' in sys.argv
def load(p): return io.open(p, encoding='utf-8').read()
def save(p, s): io.open(p, 'w', encoding='utf-8').write(s)
edits = {}
def rep(p, old, new):
    s = edits.get(p) or load(p)
    assert s.count(old) == 1, (p, old[:80], s.count(old)); edits[p] = s.replace(old, new)
FF = 'blocks/financial.m'
rep(FF, "for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L'}\n    h24b_x = dbase.(h24b_nm{1})(rangeOLS).data;\n    assert(all(isfinite(h24b_x)), 'ROW 2.4b (C4): %s is not finite over the whole OLS range', h24b_nm{1});\nend\nassert(rangeOLS(1) == dates('1995Q1'), 'ROW 2.4b (C4): the OLS range no longer starts at 1995Q1');\n",
"""% ⛔ ADDENDUM A2 (2026-09-03; L25B ABORTED HERE on C4): AU_P_IB_L / AU_P_QNM_L / AU_P_M_L end at 2025Q4 (the composite's
% inputs) and so does AU_TAU_CIT_GAP (fiscal's STEP E window), while `ok` reaches 2026Q1 -- the equation cannot be
% estimated at a quarter where its regressors do not exist, and a fabricated quarter is forbidden (§8.4). The AU_RKB_GAP
% OLS therefore runs on rangeRKB, the OLS range cut to the LAST quarter every regressor exists -- ONE quarter shorter --
% for THIS equation only (rangeOLS is unchanged for AU_S_GAP and the 10-y comparator). The sample effect is MEASURED,
% not assumed: pass 0 below (new terms at 0) on rangeRKB is compared with the previous auspac export's estimates.
h24b_fin  = isfinite(dbase.AU_RP_K.data) & isfinite(dbase.AU_TAU_CIT_GAP.data) ...
          & isfinite(dbase.AU_P_IB_L.data) & isfinite(dbase.AU_P_QNM_L.data);
h24b_last = find(h24b_fin, 1, 'last');
rangeRKB  = rangeOLS(1):min(rangeOLS(end), dbase.dates(h24b_last));
assert(rangeRKB(1) == dates('1995Q1'), 'ROW 2.4b (C4): the user-cost OLS range no longer starts at 1995Q1');
assert(numel(rangeOLS) - numel(rangeRKB) <= 1, ...
    'ROW 2.4b (C4): the user-cost OLS range is %d quarters short of the block range, not at most 1', numel(rangeOLS) - numel(rangeRKB));
for h24b_nm = {'AU_RP_K', 'AU_TAU_CIT_GAP', 'AU_P_IB_L', 'AU_P_QNM_L', 'AU_I10Y_GAP', 'AU_RKB_GAP', 'AU_PIBAR'}
    h24b_x = dbase.(h24b_nm{1})(rangeRKB).data;
    assert(all(isfinite(h24b_x)), 'ROW 2.4b (C4): %s is not finite over the user-cost OLS range', h24b_nm{1});
end
""")
rep(FF, "fprintf('financial ROW 2.4b: OLS range %s..%s; AU_RP_K launch %s = %.2e, sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION)\\n', ...\n        char(rangeOLS(1)), char(rangeOLS(end)), char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);\n",
"""fprintf('financial ROW 2.4b: block OLS range %s..%s, user-cost OLS range %s..%s (A2); AU_RP_K launch %s = %.2e, sd %.4f (PERCENT); AU_TAU_CIT_GAP sd %.5f (FRACTION)\\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangeRKB(1)), char(rangeRKB(end)), char(dbase.dates(h24b_i0)), h24b_rpk(h24b_i0), h24b_sd_rpk, h24b_sd_cit);
""")
rep(FF, "dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeOLS);\nr24b_i10y_pre = pval('au_rkb_i10y');  r24b_ar_pre = pval('au_rkb_ar_L1');\nfprintf('ROW 2.4b pass 0 (pre-stage reproduction, new terms at 0): au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f\\n', r24b_i10y_pre, r24b_ar_pre);\n",
"""dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeRKB);
r24b_i10y_pre = pval('au_rkb_i10y');  r24b_ar_pre = pval('au_rkb_ar_L1');
% ADDENDUM A2: the previous auspac export's estimates (READ, never typed) against pass 0 on the one-quarter-shorter
% rangeRKB = the SAMPLE effect of the cut, separated from the effect of conditioning on the new terms.
h24b_TJ = jsondecode(fileread(fullfile('..', 'aux', 'auspac_model_object.json')));
h24b_tp = @(nm) h24b_TJ.param(find(strcmp({h24b_TJ.param.name}, nm), 1)).value;
r24b_i10y_prev = h24b_tp('au_rkb_i10y');  r24b_ar_prev = h24b_tp('au_rkb_ar_L1');  r24b_prev_stamp = h24b_TJ.stamp.generated;
fprintf('ROW 2.4b pass 0 (new terms at 0, on rangeRKB %s..%s): au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f; previous export (%s) %+.10f / %+.10f -> sample effect %+.3e / %+.3e\\n', ...
        char(rangeRKB(1)), char(rangeRKB(end)), r24b_i10y_pre, r24b_ar_pre, r24b_prev_stamp, r24b_i10y_prev, r24b_ar_prev, r24b_i10y_pre - r24b_i10y_prev, r24b_ar_pre - r24b_ar_prev);
""")
rep(FF, "    dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeOLS);\n    r24b_it = r24b_k;\n",
"""    dyn_ols(dbase, {}, {'AU_RKB_GAP'}, {}, {{'au_rkb_i10y', 'au_rkb_ar_L1'}}, rangeRKB);
    r24b_it = r24b_k;
""")
rep(FF, "fprintf(fid, '  OLS fixed point on ar: %d pass(es). Pass 0 (pre-stage reproduction, new terms at 0, Fisher at the .mod placeholder):\\n', r24b_it);\n",
"""fprintf(fid, '  ADDENDUM A2: the user-cost OLS runs on %s..%s, ONE quarter short of the block range %s..%s -- AU_P_IB_L / AU_P_QNM_L / AU_TAU_CIT_GAP end at 2025Q4\\n', char(rangeRKB(1)), char(rangeRKB(end)), char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, '    (the composite''s inputs; fiscal''s window), and a fabricated quarter is forbidden (§8.4). SAMPLE EFFECT, measured: pass 0 minus the previous\\n');
fprintf(fid, '    auspac export (%s: au_rkb_i10y %+.10f, au_rkb_ar_L1 %+.10f) = %+.3e / %+.3e.\\n', r24b_prev_stamp, r24b_i10y_prev, r24b_ar_prev, r24b_i10y_pre - r24b_i10y_prev, r24b_ar_pre - r24b_ar_prev);
fprintf(fid, '  OLS fixed point on ar: %d pass(es). Pass 0 (pre-stage reproduction on rangeRKB, new terms at 0, Fisher at the .mod placeholder):\\n', r24b_it);
""")
print('every anchor matched exactly once in', len(edits), 'files:', sorted(edits))
if APPLY:
    for p, s in edits.items(): save(p, s)
    print('APPLIED')
else:
    print('DRY RUN -- nothing written')
