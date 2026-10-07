#!/usr/bin/env python3
"""apply_11_1.py -- ROW 11.1 (re-scoped by measurement, 2026-09-14): the employment target's LIVE law.

MEASURED (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_1/p111_ugap_report.txt): on eps_g the auspac's unemployment gap is -0.130 against production's
-0.385 because its employment TARGET moves 3.9x less (AU_N_HAT +0.0884 @Q4 vs n_hat +0.3455 @Q6) while the demand gap that drives it is
similar (+0.24 vs +0.30). Cause: the auspac's live model reads the BELIEF law (satellite var_n: a_n_y*yhat_nm(-1), aux_employment_nm.mod:200)
where production's LIVE n_hat reads a_n_y*(yhat_nm_dem(-1)/w_qn_nm) (au_pac.mod:2199). employment.mod's own comment -- "production's belief and
live employment targets agree on every leg this port carries, so a rename would be decoration" -- is FALSE on the gap object and its 1/w_qn_nm
conversion. This is the weak Taylor-rule input that makes every FX row die on eps_g exports (row 11.17).

WHAT. The dwelling precedent (AU_IH_TARGET / AU_IH_TARGET_LIVE, Check H ZIMIC): the mint keeps the BELIEF AU_N_HAT and AU_N_TARGET unchanged; the
joint model gets a LIVE state and a LIVE target via the Zimic rename:
    AU_N_HAT_LIVE   = au_n_hat_rho*AU_N_HAT_LIVE(-1) + au_n_hat_y*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm) + au_n_hat_pop*AU_DPOP_BAR(-1) + res_AU_N_HAT_LIVE
    AU_N_TARGET_tmp = AU_N_O + au_n_hat_w*AU_N_HAT_LIVE     [name='AU_N_TARGET_LIVE', rename='AU_N_TARGET_tmp->AU_N_TARGET']
au_w_qn_nm READ (pprod('w_qn_nm') = 0.583). Units: AU_YHAT_NM_DEM FRACTION = yhat_nm_dem FRACTION; the /au_w_qn_nm is production's own conversion
between two production objects, visible. ⚠ NOT PORTED, disclosed: a_n_rw*(ln_rw_level(-1)/100) = -0.0159*AU_RW_L(-1) -- AU_RW_L's history is built
in wages.m, which runs AFTER this block; the block's own measurement puts the leg at ~1.6e-4 per 1 % real-wage gap.
Usage: python3 apply_11_1.py [--apply]   (every anchor asserted once; applied => NOOP)
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
MOD = os.path.join(REPO, 'auspac', 'blocks', 'employment.mod')
M   = os.path.join(REPO, 'auspac', 'blocks', 'employment.m')

EMOD = [
("AU_N_tmp\nAU_N_TARGET\n", "AU_N_tmp\nAU_N_TARGET\n// ROW 11.1: the LIVE target state and the Zimic rename target (dwelling's AU_IH_TARGET_LIVE precedent)\nAU_N_TARGET_tmp\nAU_N_HAT_LIVE\n"),
("res_b_nhat\nres_b_dpopbar\n;\n", "res_b_nhat\nres_b_dpopbar\nres_AU_N_HAT_LIVE   // ROW 11.1\n;\n"),
("au_n_hat_w\nau_n_dpop_rho\n", "au_n_hat_w\nau_w_qn_nm     // ROW 11.1: production w_qn_nm, READ in employment.m\nau_n_dpop_rho\n"),
("au_n_hat_w       = 1.0;\n", "au_n_hat_w       = 1.0;\nau_w_qn_nm       = 0.583;    // ROW 11.1 placeholder = w_qn_nm, SET from model_object.json by employment.m\n"),
("  [name='AU_N_TARGET']\n  AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT;\n",
 """  [name='AU_N_TARGET']
  AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT;

  // ⭐⭐ ROW 11.1 (2026-09-14): THE LIVE TARGET. [superseded] the paragraph above AU_N_TARGET said "there is NO _LIVE auspac: production's belief and
  // live employment targets agree on every leg this port carries". FALSE on the GAP: production's LIVE n_hat (au_pac.mod:2199) reads
  // a_n_y*(yhat_nm_dem(-1)/w_qn_nm) -- the VA-weighted DEMAND contribution converted to the gap -- while the SATELLITE var_n the mint sees reads
  // a_n_y*yhat_nm(-1). MEASURED (ROW_11_1/p111_ugap_report.txt): on eps_g the auspac's target moved 3.9x less than production's and its
  // unemployment gap 3x less, which starved the Taylor rule (row 11.17). The mint keeps AU_N_HAT/AU_N_TARGET (belief); the joint model
  // compiles the LIVE pair below via the Zimic rename, exactly as dwelling does. ⚠ a_n_rw (live-only, on ln_rw_level) is NOT ported: AU_RW_L's
  // history is built in wages.m, after this block; ~1.6e-4 per 1 % real-wage gap by this block's own measurement. Disclosed.
  [name='AU_N_HAT_LIVE']
  AU_N_HAT_LIVE = au_n_hat_rho*AU_N_HAT_LIVE(-1) + au_n_hat_y*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm)
                + au_n_hat_pop*AU_DPOP_BAR(-1) + res_AU_N_HAT_LIVE;

  [name='AU_N_TARGET_LIVE', rename='AU_N_TARGET_tmp->AU_N_TARGET']
  AU_N_TARGET_tmp = AU_N_O + au_n_hat_w*AU_N_HAT_LIVE;
"""),
]
EM = [
("dbase.AU_N_HAT = dseries(nh, dbase.dates(1), 'AU_N_HAT');\nassert(std(dbase.AU_N_HAT.data(isfinite(dbase.AU_N_HAT.data))) > 0, 'AU_N_HAT has no variation');\n",
 """dbase.AU_N_HAT = dseries(nh, dbase.dates(1), 'AU_N_HAT');
assert(std(dbase.AU_N_HAT.data(isfinite(dbase.AU_N_HAT.data))) > 0, 'AU_N_HAT has no variation');

% ⭐⭐ ROW 11.1: the LIVE target state's history -- production's LIVE law (au_pac.mod:2199) run on observed forcing, seed 0 (the AU_N_HAT idiom).
% w_qn_nm READ; control C-111a asserts it is production's VA share (0 < w < 1), C-111b that the history is the law's (residual 0 by construction).
set_param_value('au_w_qn_nm', pprod('w_qn_nm'));
assert(pval('au_w_qn_nm') > 0 && pval('au_w_qn_nm') < 1, 'employment ROW 11.1 C-111a: au_w_qn_nm = %.6f is not a VA share', pval('au_w_qn_nm'));
fyd = dbase.AU_YHAT_NM_DEM.data;
nhl = nan(size(fyd));
i0l = find(isfinite(fyd) & isfinite(fp), 1);
nhl(1:i0l) = 0;
for t = i0l+1:numel(fyd)
    if isfinite(fyd(t-1)) && isfinite(fp(t-1))
        nhl(t) = rho_nh*nhl(t-1) + a_nhy*(fyd(t-1)/pval('au_w_qn_nm')) + a_nhp*fp(t-1);
    else
        nhl(t) = nhl(t-1);
    end
end
dbase.AU_N_HAT_LIVE = dseries(nhl, dbase.dates(1), 'AU_N_HAT_LIVE');
dbase.res_AU_N_HAT_LIVE = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'res_AU_N_HAT_LIVE');
assert(std(nhl(isfinite(nhl))) > 0, 'employment ROW 11.1 C-111b: AU_N_HAT_LIVE has no variation');
fprintf('employment ROW 11.1: live target history built; sd(AU_N_HAT_LIVE) %.4e vs sd(AU_N_HAT) %.4e (ratio %.3f)\\n', ...
        std(nhl(isfinite(nhl))), std(nh(isfinite(nh))), std(nhl(isfinite(nhl)))/std(nh(isfinite(nh))));
"""),
("    {'AU_EMP_PAC', 'AU_EMP_TARGET', 'AU_N_TARGET', 'AU_DLN_N1', 'AU_DLN_N2', 'AU_DLN_N3', ...\n     'AU_N_HAT', 'AU_DPOP_BAR'}, false);\n",
 "    {'AU_EMP_PAC', 'AU_EMP_TARGET', 'AU_N_TARGET_LIVE', 'AU_DLN_N1', 'AU_DLN_N2', 'AU_DLN_N3', ...\n     'AU_N_HAT', 'AU_DPOP_BAR', 'AU_N_HAT_LIVE'}, false);   % ROW 11.1: the LIVE target (Zimic rename) + its state\n"),
("for nm = {'AU_N_HAT', 'AU_DPOP_BAR'}\n", "for nm = {'AU_N_HAT', 'AU_DPOP_BAR', 'AU_N_HAT_LIVE'}   % ROW 11.1\n"),
]

def run(path, edits, apply):
    s = open(path, encoding='utf-8').read(); n = 0
    for a, b in edits:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:60])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if apply: open(path, 'w', encoding='utf-8').write(s)
    return n
ap = '--apply' in sys.argv
n = run(MOD, EMOD, ap) + run(M, EM, ap)
print('%s %d' % ('APPLIED' if ap else 'DRY RUN', n))
