#!/usr/bin/env python3
"""apply_SP_E.py -- ROW SP.E (R226, PREREG_SP_E.md §2; register §1.-827): the consumption target in the FR-BDF aggregate form -- the four
income-composition legs leave AU_HH_TARGET_LIVE. blocks/consumption.mod (the legs; five varexo states) and blocks/consumption.m (control C2
inverted; a report note). The four parameters stay declared in the block as reference values. Usage: apply_SP_E.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_E: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
D, M = 'blocks/consumption.mod', 'blocks/consumption.m'
assert 'ROW SP.E' not in (root / D).read_text(encoding='utf-8'), 'apply_SP_E: sentinel present'
rep(D, """               + beta_cl*AU_WT_H_REAL_GAP(-1)   - beta_cl*AU_YH_INC_AGG(-1)
               + beta_ct*AU_TR_H_REAL_GAP(-1)   - beta_ct*AU_TR_H_FISC(-1)
                                                - beta_ct*AU_YH_INC_AGG(-1)
               + beta_cp*AU_PROP_H_REAL_GAP(-1) - beta_cp*AU_YH_INC_AGG(-1)
               + au_c_w *AU_WEALTH_GAP(-1)      - au_c_w *AU_YH_INC_AGG(-1);""",
"""  // ⭐ ROW SP.E (R226/R227, register §1.-827/-828): the three income-composition tilts (beta_cl, beta_ct, beta_cp) are REMOVED; the
  // WEALTH term stays (R227: it is the house-price -> consumption channel; ECB-BASE keeps wealth, eta_D 0.078). Australian data are
  // indifferent (SP.E T0: the aggregate target fits as well, BIC -1169.30 vs -1169.13; FR-BDF fn 45). The three parameters stay declared
  // below as reference values; the joint no longer carries them.
               + au_c_w *AU_WEALTH_GAP(-1)      - au_c_w *AU_YH_INC_AGG(-1);""")
rep(D, "AU_WT_H_REAL_GAP\nAU_TR_H_REAL_GAP\nAU_PROP_H_REAL_GAP\nAU_YH_INC_AGG\nAU_TR_H_FISC\nAU_WEALTH_GAP\n",
       "AU_TR_H_REAL_GAP\nAU_YH_INC_AGG\nAU_WEALTH_GAP   // ROW SP.E: AU_WT_H_REAL_GAP, AU_PROP_H_REAL_GAP, AU_TR_H_FISC left with their legs (an unused varexo is a strict-preprocessing error)\n")
rep(M, """g7_need = {'AU_WT_H_REAL_GAP','AU_TR_H_REAL_GAP','AU_PROP_H_REAL_GAP', ...
           'AU_YH_INC_AGG','AU_TR_H_FISC','AU_WEALTH_GAP'};
for k = 1:numel(g7_need)
    assert(contains(g7_inc, g7_need{k}), ...
        ['STEP G C2: %s is absent from the cherrypicked consumption/model.inc -- the live ' ...
         'target legs did not reach the joint model.'], g7_need{k});
end
fprintf('STEP G C2 wiring: all 6 household states present in cherrypicked consumption/model.inc\\n');""",
"""% ⭐ ROW SP.E (R226, register §1.-827): C2 INVERTED -- the composition legs left the live target, so their four parameters must be ABSENT
% from the cherrypicked consumption/model.inc (a pass here is evidence the removal landed).
g7_gone = {'beta_cl','beta_ct','beta_cp'};   % R227: au_c_w (wealth) STAYS -- asserted present below
for k = 1:numel(g7_gone)
    assert(isempty(regexp(g7_inc, ['(?<![A-Za-z0-9_])' g7_gone{k} '(?![A-Za-z0-9_])'], 'once')), ...
        'ROW SP.E C2: %s is still in the cherrypicked consumption/model.inc -- the composition legs did not leave.', g7_gone{k});
end
assert(~isempty(regexp(g7_inc, '(?<![A-Za-z0-9_])au_c_w(?![A-Za-z0-9_])', 'once')), 'ROW SP.E C2: the wealth term au_c_w must stay in the live target (R227).');
fprintf('ROW SP.E C2: beta_cl/beta_ct/beta_cp absent and the wealth term au_c_w present in the cherrypicked consumption/model.inc\\n');""")
rep(M, "fprintf(fid, '\\n=== M6 STAGE 7 STEP G — the LIVE c_hat income-composition tilts (au_pac.mod:2140) ===\\n');",
       "fprintf(fid, '\\n=== M6 STAGE 7 STEP G — the c_hat income-composition tilts (au_pac.mod:2140) ===\\n');\n"
       "fprintf(fid, 'ROW SP.E (R226/R227): beta_cl/beta_ct/beta_cp NOT IN THE LIVE TARGET since 2026-10-14 (reference values only); au_c_w (wealth) LIVE.\\n');")
if DRY: print('apply_SP_E: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_E: edited', root / rel)
