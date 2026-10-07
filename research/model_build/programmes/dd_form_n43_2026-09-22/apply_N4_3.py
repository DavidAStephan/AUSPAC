#!/usr/bin/env python3
"""apply_N4_3.py -- ROW N4.3 (research/model_build/programmes/dd_form_n43_2026-09-22/ROW_N4_3_SPEC.md): MCE's employment target reads the OUTPUT GAP, as every other
regime has since N1.13. Only the OBJECT changes; ROW 10.2r's referencing machinery is kept and its column 2 re-pointed. Anchors asserted once.
Run from the repo root (or pass the root)."""
import os, sys
R = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.getcwd()
def edit(rel, pairs):
    p = os.path.join(R, rel); s = open(p, encoding='utf-8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old[:70], s.count(old))
        s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s); print('edited', rel)

# ---- 1. the MCE builder: the object, and the exogenous's name
edit('auspac/model/build_joint_mce.m', [
 ("    % ROW N1.12: the BASE now carries production's DEMAND leg (apply_live_n_target 'demand'); the MCE form REPLACES it with the REFERENCED two-leg\n"
  "    % form, exactly as it replaced the proxy before. Either base anchor is accepted, so a base built before N1.12 still generates.\n",
  "    % ROW N1.12: the BASE now carries production's DEMAND leg (apply_live_n_target 'demand'); the MCE form REPLACES it with the REFERENCED two-leg\n"
  "    % form, exactly as it replaced the proxy before. Either base anchor is accepted, so a base built before N1.12 still generates.\n"
  "    % ⭐⭐ ROW N4.3 (2026-09-22, register 1.-519): THE OBJECT IS THE OUTPUT GAP, as in the base since N1.13. [superseded] mceform read\n"
  "    % (AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)/au_w_qn_nm -- written for N1.12's demand leg and NEVER UPDATED when N1.13 moved the base to AU_Y_GAP:\n"
  "    % this builder learned to RECOGNISE the new base anchors (ancY/ancYR below) and went on substituting the OLD object, so the MCE column ran\n"
  "    % N1.12's target while R0, HY and PF ran N1.13's. MEASURED on the arm that exposed it (eps_wdr permanent, Q200, L114A's own LR report):\n"
  "    % AU_Y_GAP +0.069 but AU_YHAT_NM_DEM -0.130 -- OPPOSITE SIGNS -- so MCE employment fell 0.117 %% into a POSITIVE output gap and the class\n"
  "    % sign on unemployment was lost (1.-518). One defect, three symptoms (the third: 1.-516's MCE u-gap closed with its output gap at +0.15).\n"
  "    % ⚠ The /au_w_qn_nm divisor goes WITH the old object (N1.12 folded the market-share divisor into the accumulator; a gap needs none).\n"
  "    % The referencing (ROW 10.2r) is KEPT and only re-pointed: in a forward solve it makes the leg exactly zero at the terminal by\n"
  "    % construction. The reference is now ~0 (the rebased no-shock output gap), so it is nearly a numerical no-op -- which is the disclosure:\n"
  "    % the OBJECT was the defect, not the referencing.\n"),
 ("    mceform = 'au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)/au_w_qn_nm*au_n_hat_y+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';",
  "    mceform = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_n_hat_y+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';   % ROW N4.3"),
 ("        txt2 = regexprep(txt2, '^varexo\\n', ['varexo' newline sprintf('\\tX_AU_DEMREF\\n\\tX_AU_RWREF\\n')], 'once', 'lineanchors');",
  "        txt2 = regexprep(txt2, '^varexo\\n', ['varexo' newline sprintf('\\tX_AU_YGAPREF\\n\\tX_AU_RWREF\\n')], 'once', 'lineanchors');   % ROW N4.3: was X_AU_DEMREF"),
])
# ---- 2. the reference producer: column 2 is the output gap
edit('auspac/model/pf_uref_auspac.m', [
 ("% ROW 10.2m: three columns -- AU_U_GAP, AU_YHAT_NM_DEM and AU_RW_L on the drive-OFF path (both drives off).",
  "% ROW 10.2m: three columns -- AU_U_GAP, AU_Y_GAP and AU_RW_L on the drive-OFF path (both drives off).\n"
  "% ⭐ ROW N4.3 (2026-09-22, register 1.-519): column 2 is AU_Y_GAP. [superseded] AU_YHAT_NM_DEM -- the employment target's object moved to the\n"
  "% output gap in the BASE at N1.13 and this reference (and build_joint_mce's mceform) were the last two places still on the demand accumulator."),
 ("% Columns 2-3 (the employment target's demand and real-wage references) are still read.",
  "% Columns 2-3 (the employment target's output-gap and real-wage references) are still read."),
 ("idm = find(strcmp(M_.endo_names, 'AU_YHAT_NM_DEM'), 1); irw = find(strcmp(M_.endo_names, 'AU_RW_L'), 1); u = [u, ooR.endo_simul(idm, a.mlP + (1:N)).', ooR.endo_simul(irw, a.mlP + (1:N)).'];",
  "idm = find(strcmp(M_.endo_names, 'AU_Y_GAP'), 1); irw = find(strcmp(M_.endo_names, 'AU_RW_L'), 1);   % ROW N4.3: column 2 was AU_YHAT_NM_DEM\n"
  "assert(~isempty(idm) && ~isempty(irw), 'pf_uref_auspac ROW N4.3: AU_Y_GAP / AU_RW_L not in the compiled model');\n"
  "u = [u, ooR.endo_simul(idm, a.mlP + (1:N)).', ooR.endo_simul(irw, a.mlP + (1:N)).'];"),
 ("fprintf('pf_uref_auspac: reference AU_U_GAP over %d quarters, relres %.2e, Q1 %+.4f Q50 %+.4f Q%d %+.4f\\n', N, dR.relres, u(1,1), u(min(50,N),1), N, u(N,1));",
  "fprintf('pf_uref_auspac: reference AU_U_GAP over %d quarters, relres %.2e, Q1 %+.4f Q50 %+.4f Q%d %+.4f; ROW N4.3 reference AU_Y_GAP Q1 %+.6f Q%d %+.6f (near zero on a rebased baseline, as intended)\\n', ...\n"
  "        N, dR.relres, u(1,1), u(min(50,N),1), N, u(N,1), u(1,2), N, u(N,2));"),
])
# ---- 3. the forward solver: the exogenous's name and the endogenous it seeds the lag from
edit('auspac/model/pf_solve_auspac.m', [
 ("    idr = find(strcmp(M_.exo_names, 'X_AU_DEMREF'), 1);\n    if ~isempty(idr)\n"
  "        % X_AU_DEMREF is read CONTEMPORANEOUSLY against AU_YHAT_NM_DEM(-1): column t carries the reference at t-1 (t=1: the launch value).\n"
  "        idm0 = find(strcmp(M_.endo_names, 'AU_YHAT_NM_DEM'), 1); d0 = oo.endo_simul(idm0, a.mlP);",
  "    idr = find(strcmp(M_.exo_names, 'X_AU_YGAPREF'), 1);   % ROW N4.3: was X_AU_DEMREF\n    if ~isempty(idr)\n"
  "        % X_AU_YGAPREF is read CONTEMPORANEOUSLY against AU_Y_GAP(-1): column t carries the reference at t-1 (t=1: the launch value).\n"
  "        idm0 = find(strcmp(M_.endo_names, 'AU_Y_GAP'), 1); d0 = oo.endo_simul(idm0, a.mlP);"),
])
print('N4.3 applied')
