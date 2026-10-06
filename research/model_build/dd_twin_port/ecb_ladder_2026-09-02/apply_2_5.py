# -*- coding: utf-8 -*-
# apply_2_5.py -- LADDER ROW 2.5 (2026-09-03): T15, the LIVE business-investment target's user-cost loading becomes
# production's CES fixed-point value -theta_kq/uc_k_ss (= sigma_nm_w/(1-alpha_nm)); the belief form keeps sigma_nm_w.
# Prereg PREREG_2_5_T15_LR_USER_COST.md. Every anchor asserted once before any write; dry run without --apply.
import io, os, sys
os.chdir('/Users/davidstephan/Documents/AUSPAC/dd_twin')
APPLY = '--apply' in sys.argv
def load(p): return io.open(p, encoding='utf-8').read()
def save(p, s): io.open(p, 'w', encoding='utf-8').write(s)
edits = {}
def rep(p, old, new):
    s = edits.get(p) or load(p)
    assert s.count(old) == 1, (p, old[:80], s.count(old)); edits[p] = s.replace(old, new)
BM = 'blocks/business_inv.mod'
rep(BM, "au_binv_scale\nsigma_nm_w\n", """au_binv_scale
sigma_nm_w
// ⭑ LADDER ROW 2.5 (2026-09-03, PREREG_2_5_T15_LR_USER_COST.md; T15): the LIVE target's user-cost loading at production's CES
// FIXED-POINT value, -theta_kq/uc_k_ss = sigma_nm_w/(1 - alpha_nm). SET by business_inv.m from three READ constants; DERIVED.
au_binv_uc_lr
""")
rep(BM, "sigma_nm_w    = -0.216903781;   // = -sigma_nm/uc_k_ss; SET by business_inv.m from model_object.json\n",
"""sigma_nm_w    = -0.216903781;   // = -sigma_nm/uc_k_ss; SET by business_inv.m from model_object.json
au_binv_uc_lr = -0.333698125;   // = -theta_kq/uc_k_ss = sigma_nm_w/(1-alpha_nm); SET by business_inv.m (ladder row 2.5, T15)
""")
rep(BM, "  [name='AU_IB_NM_TARGET_LIVE', rename='AU_IB_NM_TARGET_tmp->AU_IB_NM_TARGET']\n  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP;\n",
"""  // ⭑⭑⭑ LADDER ROW 2.5 (2026-09-03, T15, PREREG_2_5_T15_LR_USER_COST.md): THE LIVE LOADING IS PRODUCTION'S CES FIXED POINT.
  // Production's ib_hat scales on the CAPITAL-INCLUSIVE potential ln_QN_nm_cyc (:2147, :2482), so its long-run desired
  // capital solves k* = alpha*k* + (1-alpha)*l - sigma*r, i.e. k* = l - sigma_nm/(1-alpha_nm)*r = l - theta_kq*r (:1571) --
  // the SAME elasticity the q-leg below carries. This target scales on the EXOGENOUS labour trend (AU_IB_NM_O, and it must:
  // the capital-inclusive driver was MEASURED to diverge, §1.-77(4), the stock-flow closure being the principal's), so with
  // sigma_nm_w its own long-run elasticity was only -sigma_nm and the model's k* a speed-weighted blend of the target's and the
  // q-leg's (audit A D6: ~77 % of production's). au_binv_uc_lr = -theta_kq/uc_k_ss = sigma_nm_w/(1-alpha_nm) imposes the
  // fixed point's long-run value here; the deepening DYNAMICS (the target moving with alpha*k_t) are NOT reproduced -- the
  // closure debt, disclosed, unchanged. ⛔ The BELIEF form (AU_IB_NM_HAT above) KEEPS sigma_nm_w: production's companion loads
  // -sigma_nm*rKB_hat and the mint reconciles to production's literals (WALL 5/5b, Check B). [superseded] sigma_nm_w here.
  [name='AU_IB_NM_TARGET_LIVE', rename='AU_IB_NM_TARGET_tmp->AU_IB_NM_TARGET']
  AU_IB_NM_TARGET_tmp = AU_IB_NM_O + au_binv_uc_lr*AU_RKB_GAP;
""")
rep(BM, "  // ⛔ THE LIVE TARGET, unchanged from what this block has always shipped. The rename IS\n",
        "  // ⛔ THE LIVE TARGET [its user-cost loading changed at ladder row 2.5, see below]. The rename IS\n")
BI = 'blocks/business_inv.m'
rep(BI, "set_param_value('sigma_nm_w',     -pprod('sigma_nm')/pprod('uc_k_ss'));\n",
"""set_param_value('sigma_nm_w',     -pprod('sigma_nm')/pprod('uc_k_ss'));
% ⭑ LADDER ROW 2.5 (2026-09-03, T15): the LIVE target's loading at production's CES fixed-point value. Three READ constants;
% the fixed-point algebra itself is what is asserted (C1): -theta_kq/uc_k_ss == sigma_nm_w/(1 - alpha_nm) to 1e-12.
set_param_value('au_binv_uc_lr', -pprod('theta_kq')/pprod('uc_k_ss'));
assert(abs(pval('au_binv_uc_lr') - pval('sigma_nm_w')/(1 - pprod('alpha_nm'))) < 1e-12, ...
    'ROW 2.5 (C1): au_binv_uc_lr is not sigma_nm_w/(1 - alpha_nm) -- theta_kq is no longer sigma_nm/(1 - alpha_nm) in production');
assert(abs(pval('au_binv_uc_lr') + pprod('theta_kq')/pprod('uc_k_ss')) < 1e-12, 'ROW 2.5 (C1): au_binv_uc_lr did not land');
r25_hits = sum(~cellfun('isempty', strfind(M_.param_names, 'au_binv_uc_lr')));
assert(r25_hits == 1, 'ROW 2.5 (C3): au_binv_uc_lr is a substring of %d parameter names', r25_hits);
for r25_p = M_.param_names'
    assert(strcmp(r25_p{1}, 'au_binv_uc_lr') || isempty(strfind('au_binv_uc_lr', r25_p{1})), ...
        'ROW 2.5 (C3): existing parameter %s is a substring of au_binv_uc_lr', r25_p{1});
end
fprintf('ROW 2.5 (C1): au_binv_uc_lr %+.10f = -theta_kq/uc_k_ss = sigma_nm_w/(1-alpha_nm) (x %.6f on the live user-cost half)\\n', ...
        pval('au_binv_uc_lr'), 1/(1 - pprod('alpha_nm')));
""")
rep(BI, "fprintf(fid, '                              place. P67C: it was /100, understating this by 40.42x)\\n');\n",
"""fprintf(fid, '                              place. P67C: it was /100, understating this by 40.42x)\\n');
fprintf(fid, '\\n=== LADDER ROW 2.5 (T15, 2026-09-03): THE LIVE TARGET''S USER-COST LOADING AT PRODUCTION''S CES FIXED POINT (derived) ====\\n');
fprintf(fid, '  %-24s = %+.10f   <- DERIVED: = -theta_kq/uc_k_ss = sigma_nm_w/(1 - alpha_nm), production''s long-run\\n', 'au_binv_uc_lr', pval('au_binv_uc_lr'));
fprintf(fid, '                              user-cost elasticity of non-mining capital (k* = l - theta_kq*r, au_pac.mod:1571/:2147), on the\\n');
fprintf(fid, '                              LIVE target only (x %.6f on the user-cost half); the BELIEF form keeps sigma_nm_w. The deepening\\n', 1/(1 - pprod('alpha_nm')));
fprintf(fid, '                              DYNAMICS (the target moving with alpha*k_t) are NOT reproduced: the stock-flow closure debt (§1.-77(4)).\\n');
""")
MI = 'parity/monetary_irf.m'
rep(MI, "frep('%+.4f) -> the target (sigma_nm_w = %+.6f) is LIVE at every link, and the user-cost\\n', ...\n     pval('au_rkb_i10y'), pval('sigma_nm_w'));\n",
"""frep('%+.4f) -> the target (au_binv_uc_lr = %+.6f on the LIVE target since ladder row 2.5; the belief form''s sigma_nm_w = %+.6f) is LIVE at every link, and the user-cost\\n', ...
     pval('au_rkb_i10y'), pval('au_binv_uc_lr'), pval('sigma_nm_w'));
""")
print('every anchor matched exactly once in', len(edits), 'files:', sorted(edits))
if APPLY:
    for p, s in edits.items(): save(p, s)
    print('APPLIED')
else:
    print('DRY RUN -- nothing written')
