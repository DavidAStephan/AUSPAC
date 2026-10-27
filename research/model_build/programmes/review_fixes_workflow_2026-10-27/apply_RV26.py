#!/usr/bin/env python3
"""apply_RV26.py -- PROGRAMME RV row RV2.6 (R360 provisional, register §1.-1052+): dead objects and stale claims, DYNAMICS-NEUTRAL.
  (1) wages.m cherrypicks the wage block's equations into the joint model; its list included 'AU_W_O', the block's DIFFERENCE law for the wage
      target, which the joint model drops in favour of the level identity AU_WAGE_TARGET (both have LHS AU_W_O) -- so its two coefficients
      au_w_o_drift / au_w_o_ar_L1 shipped declared, valued and read by no equation (Check UP's two pinned names). The tag leaves the cherrypick
      list; the block keeps its own law (it estimates and reports it).
  (2) apply_live_n_target.m writes two comment strings INTO the generated model that are wrong for the default 'ygap_rw' form.
  (3) stale claims in block comments: dwelling.mod's "uc_h_gap is a LIVE channel" (SP.L2 removed the user-cost leg from the target; AU_UC_H_GAP is
      read by no equation); prices.mod's placeholder au_pq_hat_u (100x the compiled value's scale, overwritten by prices.m); REPORTING-ONLY notes on
      AU_PI_W_M, AU_PI_AU_TRAD, AU_NAIRU_REP and AU_PI_IB's latent alpha weight. Block comments do not reach the joint model.
Proof owed (PREREG_RV26.md): after the pilot the joint model differs from the record ONLY by the two parameters' declaration and assignment
lines and the two comment strings; the compiled equation set is identical.
Usage: apply_RV26.py --root <...>/auspac [--dry]."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RV26: --root <...>/auspac is required'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old)
    assert n == 1, 'apply_RV26: %s anchor found %dx: %r' % (rel, n, old[:90]); E[rel] = s.replace(old, new)
rep('blocks/wages.m', "           {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_W_O', 'AU_PV_U'}, false);",
    "           {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_PV_U'}, false);   % ROW RV2.6 (R360): 'AU_W_O' (the block's difference law) removed --\n"
    "           % the joint model keeps the level identity AU_WAGE_TARGET for AU_W_O, so the difference law and its two coefficients reached no equation")
rep('model/apply_live_n_target.m', "               'au_n_mkt_w = %.16g;   // share_n_nm - share_n_nmk - share_n_ag, READ: ' ...\n               'production''s n_hat drives the MARKET employment clone only\\n' ...",
    "               'au_n_mkt_w = %.16g;   // the MARKET weight on the live employment target (1 under the default ygap_rw form; ' ...\n               'share_n_nm - share_n_nmk - share_n_ag under the retired demand form)\\n' ...")
rep('model/apply_live_n_target.m', "               'au_n_rw = %.16g;   // production a_n_rw, READ\\n'], n_mkt_w, a_n_rw);",
    "               'au_n_rw = %.16g;   // the real-wage loading (production a_n_rw, READ; under ygap_rw the CES-derived value, set below)\\n'], n_mkt_w, a_n_rw);")
rep('blocks/dwelling.mod', "// the parameter was turned on afterwards. uc_h_gap is a LIVE channel and is ported as one.",
    "// the parameter was turned on afterwards. uc_h_gap is a LIVE channel and is ported as one. ⚪ [superseded 2026-10-27, RV2.6: since ROW SP.L2\n"
    "// (R263-R266, §1.-880..-884) the live target is AU_IH_O + AU_IH_HAT and reads NO user-cost, house-price or new-dwelling-price leg; AU_UC_H_GAP is\n"
    "// built and read by no equation of the joint model, and au_ih_uc / au_ih_ph / au_ih_pnew / a_ih_hd_w below are block-only reference values.]")
rep('blocks/prices.mod', "au_pq_hat_pi  = 0.007;  au_pq_hat_u = -0.00021;  au_pq_hat_w = 0.4367;",
    "au_pq_hat_pi  = 0.007;  au_pq_hat_u = -0.021;  au_pq_hat_w = 0.4367;   // RV2.6: placeholder set to the reference's a_pQ_u (prices.m overwrites it); it read -0.00021, 100x off")
rep('blocks/prices.mod', "  [name='AU_PI_W_M']\n",
    "  // ⚠ RV2.6 (§1.-1052+): REPORTING-ONLY (read by no equation). Its mining bracket is NOT de-drifted the way the wage Phillips curve's is\n"
    "  // (wages.mod: diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM), so it carries a constant +au_theta_wm*au_g_km (~+0.0007 pp/q); disclosed, not fixed.\n"
    "  [name='AU_PI_W_M']\n")
rep('blocks/prices.mod', "  [name='AU_PI_AU_TRAD']\n",
    "  // ⚠ RV2.6: REPORTING-ONLY (read only by AU_PI_AU_NONTRAD, which nothing reads). Inherited verbatim: au_delta_trad_s*AU_S_GAP is a LEVEL inside an\n"
    "  // inflation rate, so a sustained exchange-rate gap raises tradables inflation indefinitely; disclosed, not fixed.\n"
    "  [name='AU_PI_AU_TRAD']\n")
rep('blocks/prices.mod', "  [name='AU_PI_IB']\n",
    "  // ⚠ RV2.6: au_alpha_pib sits in the PIBAR weight below with no matching 100*diff(log(AU_PQ_NM)) leg (cf. AU_PI_IH): harmless at the compiled 0,\n"
    "  // but a non-zero value would break nominal homogeneity -- add the leg before ever setting it.\n"
    "  [name='AU_PI_IB']\n")
rep('blocks/supply.mod', "  [name='AU_NAIRU_REP']\n",
    "  // ⚠ RV2.6: REPORTING-ONLY. It adds the gap to the reference's CONSTANT au_u_star_ss (4.5), while the model runs on AU_UBAR_EFF = AU_USTAR_GAP +\n"
    "  // AU_UBAR (a 40-quarter trailing mean): the two differ by AU_UBAR - 4.5. Read AU_UBAR_EFF for the NAIRU the model uses.\n"
    "  [name='AU_NAIRU_REP']\n")
if DRY:
    for k in E: print('would write', k)
else:
    for k, v in E.items(): (root / k).write_text(v, encoding='utf-8'); print('apply_RV26: wrote', k)
