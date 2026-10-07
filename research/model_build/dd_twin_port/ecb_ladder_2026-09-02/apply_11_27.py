#!/usr/bin/env python3
"""apply_11_27.py -- ROW 11.27: NORMALISE the non-mining sector CES at the aggregate CES's own base quarter (row 11.25 M5, §1.-441).

The aggregate CES IS normalised [stated, data/build_dbase.m]: au_ces_gamma = AU_YER(ibase)/AU_K(ibase) and effective labour is inverted from it,
so at ibase log AU_K = log(effective labour) and the capital elasticity equals alpha_nm (production's normalised CES, au_pac.mod:2482).
The SECTOR CES reuses that gamma with SECTOR capital AU_KB_NM, so its capital-labour argument sits at x0 = log(AU_KB_NM/AU_K)(ibase) = -0.709
and its capital elasticity is 0.498, not alpha = 0.35 (measured, W3d9 and pces). That 1.4x elasticity raises the capital -> potential ->
demand-gap gain, which row 11.1m's live employment target turns into a divergent loop.
Fix: subtract the DECLARED base-quarter sector capital share au_ces_kl0_nm = log(AU_KB_NM(ibase)/AU_K(ibase)) inside the CES argument, in
the history (build_dbase.m) and the model (supply.mod) alike. No free choice: ibase is the aggregate CES's own normalisation quarter. The
level shift is absorbed by au_yhat_nmdem_const, which build_dbase already re-derives by fixed point (a declared normalisation).
Instruments that recompute the sector CES are repointed in the same edit (supply.m's KILL-3 check, the PF gate's W3d9 attribution).
Usage: python3 apply_11_27.py --root <repo-root> [--apply]"""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); J = lambda *p: os.path.join(R, 'auspac', *p)
EDITS = {
 J('data', 'build_dbase.m'): [
  ("xi_nm        = (sigma_nm - 1)/sigma_nm;\nAU_QN_NM_L   = log(au_ces_gamma) + AU_ELS_L ...\n"
   "             + (1/xi_nm)*log( alpha_nm*exp(xi_nm*(log(AU_KB_NM) - AU_ELS_L)) ...",
   "xi_nm        = (sigma_nm - 1)/sigma_nm;\n"
   "% ⭐ ROW 11.27 (2026-09-15): NORMALISED at the aggregate CES's own base quarter ibase, where log AU_K = log(effective labour). The sector's\n"
   "% argument is shifted by the DECLARED base-quarter sector capital share, so its capital elasticity at ibase is alpha_nm, as production's is.\n"
   "% [superseded] 'NO NEW LEVEL CONSTANT ... declining to make [a normalisation choice]': the un-normalised form put x0 = -0.709 and the\n"
   "% elasticity at 0.498 (§1.-441). ibase is not a new choice; it is the aggregate CES's.\n"
   "au_ces_kl0_nm = log(AU_KB_NM(ibase)) - log(AU_K(ibase));\n"
   "assert(isfinite(au_ces_kl0_nm), 'build_dbase ROW 11.27: AU_KB_NM or AU_K missing at the CES base quarter');\n"
   "AU_QN_NM_L   = log(au_ces_gamma) + AU_ELS_L ...\n"
   "             + (1/xi_nm)*log( alpha_nm*exp(xi_nm*(log(AU_KB_NM) - AU_ELS_L - au_ces_kl0_nm)) ..."),
  ("save(fullfile(root, 'supply_calib.mat'), 'delta_k', 'delta_h', 'sigma_nm', 'alpha_nm', ...\n     'au_ces_gamma_l',",
   "save(fullfile(root, 'supply_calib.mat'), 'delta_k', 'delta_h', 'sigma_nm', 'alpha_nm', ...\n     'au_ces_gamma_l', 'au_ces_kl0_nm',"),
 ],
 J('blocks', 'supply.mod'): [
  ("au_ces_gamma_l\n", "au_ces_gamma_l\nau_ces_kl0_nm   // ROW 11.27: the sector CES's declared base-quarter capital share (build_dbase.m)\n"),
  ("au_ces_gamma_l = 4.5;", "au_ces_gamma_l = 4.5;\nau_ces_kl0_nm  = -0.7;   // ROW 11.27: placeholder; supply.m assigns it from supply_calib.mat"),
  ("               * log( au_ces_alpha*exp(((au_ces_sigma - 1)/au_ces_sigma)*(log(AU_KB_NM) - AU_ELS_L))",
   "               * log( au_ces_alpha*exp(((au_ces_sigma - 1)/au_ces_sigma)*(log(AU_KB_NM) - AU_ELS_L - au_ces_kl0_nm))   // ROW 11.27: normalised"),
 ],
 J('blocks', 'supply.m'): [
  ("assignp('au_ces_gamma_l', C.au_ces_gamma_l);",
   "assignp('au_ces_gamma_l', C.au_ces_gamma_l);\nassignp('au_ces_kl0_nm',  C.au_ces_kl0_nm);   % ROW 11.27: the SAME source the history was built with"),
  ("fprintf(fid, '  CES identity re-derived on data before the model ran: max|diff| = %.3e\\n\\n', ces_resid);",
   "fprintf(fid, '  CES identity re-derived on data before the model ran: max|diff| = %.3e\\n\\n', ces_resid);\n"
   "fprintf(fid, 'derived (ROW 11.27, the sector CES normalisation, from data/supply_calib.mat):\\n');\n"
   "fprintf(fid, '  %-24s = %+.10f   DERIVED: log(AU_KB_NM/AU_K) at the aggregate CES base quarter ibase\\n\\n', 'au_ces_kl0_nm', pval('au_ces_kl0_nm'));"),
  ("qnm_chk = C.au_ces_gamma_l + elsl + (1/xi)*log(C.alpha_nm*exp(xi*(log(kknm) - elsl)) + (1 - C.alpha_nm)) ...",
   "qnm_chk = C.au_ces_gamma_l + elsl + (1/xi)*log(C.alpha_nm*exp(xi*(log(kknm) - elsl - C.au_ces_kl0_nm)) + (1 - C.alpha_nm)) ...   % ROW 11.27"),
 ],
 J('gates', 'pf_gates_auspac.m'): [
  ("kx_ = pv_('au_kappa_xq');  cw_ = pv_('au_chi_wdrcap');",
   "kx_ = pv_('au_kappa_xq');  cw_ = pv_('au_chi_wdrcap');\nk0_ = 0; if any(strcmp(M_.param_names, 'au_ces_kl0_nm')), k0_ = pv_('au_ces_kl0_nm'); end   % ROW 11.27: the normalised sector CES"),
  ("ces9 = @(e,k,wd,wc) e + (sg_/(sg_-1))*log( al_*exp(((sg_-1)/sg_)*(k - e)) + (1-al_) ) ...",
   "ces9 = @(e,k,wd,wc) e + (sg_/(sg_-1))*log( al_*exp(((sg_-1)/sg_)*(k - e - k0_)) + (1-al_) ) ..."),
 ],
}
n = 0
for path, subs in EDITS.items():
    s = open(path, encoding='utf-8').read()
    for a, b in subs:
        if s.count(b) == 1: print('NOOP', os.path.basename(path)); continue
        assert s.count(a) == 1, '%s: anchor count %d: %r' % (os.path.basename(path), s.count(a), a[:70])
        s = s.replace(a, b); n += 1; print('OK  ', os.path.basename(path))
    if A.apply: open(path, 'w', encoding='utf-8').write(s)
print('%s %d' % ('APPLIED' if A.apply else 'DRY RUN', n))
