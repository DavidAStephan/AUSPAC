#!/usr/bin/env python3
"""apply_FT.py -- ROW FT (ruling R515, register 1.-1257, the principal 2026-12-18: "land theta = 0.50 with the light battery").
au_theta_feer, the FEER leg's coefficient in AU_S_BAR, 0.5895 -> 0.50, re-based as a CALIBRATION TO LONG-RUN INTERNAL BALANCE: the value at which
the permanent world-demand arm (LR5 eps_wdr_perm) and the home supply arms (eps_pop_bar_B, eps_eff_bar) return the R0 output gap and the policy
rate to neutral at Q200 (Tier D sweep 0 / 0.30 / 0.50 / 0.5895 / 0.6748, linear; zero at about 0.50 and 0.53). Net foreign assets are left to
settle (ECB-BASE practice, G. Mueller, 2026-12-17). Clone screen LR5T050 PASS (pilot gate, Check RC, all PF walls, W3e).
Edits, each anchor asserted exactly once:
  auspac/blocks/feer_theta.m         the Marshall-Lerner value is kept in parts.theta_ml; theta returns the calibration
  auspac/model/apply_review_rows.m   ROW RV4's assert and joint tag re-pointed to 0.50 / ROW FT
Usage: python3 apply_FT.py --root <repo or clone root>
"""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()

def edit(rel, pairs):
    p = root / rel; t = p.read_text()
    for old, new in pairs:
        n = t.count(old); assert n == 1, f'{rel}: anchor found {n} times: {old[:80]!r}'
        t = t.replace(old, new)
    p.write_text(t); print(f'APPLY {rel}: {len(pairs)} edit(s)')

edit('auspac/blocks/feer_theta.m', [
    ("%   pp : a lookup handle",
     "%   ⚖ ROW FT (ruling R515, register 1.-1257, 2026-12-18): theta is now CALIBRATED TO LONG-RUN INTERNAL BALANCE at 0.50 -- the value at which the\n"
     "%   permanent world-demand arm and the home supply arms return the R0 output gap and the policy rate to neutral at Q200 (Tier D sweep, linear in\n"
     "%   theta; research/model_build/programmes/feer_theta_2026-12-18/). At the Marshall-Lerner value below (0.5895) LR5 left an output gap of -0.0175 %\n"
     "%   and a policy rate below neutral. Net foreign assets are left to settle (ECB-BASE practice). The Marshall-Lerner value is kept in parts.theta_ml.\n"
     "%   pp : a lookup handle"),
    ("theta = pp('w_x')*x_wdr_eff/den;\nassert(theta > 0.1 && theta < 3, 'feer_theta: theta = %.4f is outside (0.1, 3); re-derive before building', theta);\n",
     "theta_ml = pp('w_x')*x_wdr_eff/den;\nassert(theta_ml > 0.1 && theta_ml < 3, 'feer_theta: theta = %.4f is outside (0.1, 3); re-derive before building', theta_ml);\n"
     "theta = 0.50;   % ROW FT (R515): CALIBRATED to long-run internal balance (see the header); theta_ml is the Marshall-Lerner value, reported only\n"),
    ("'den', den);", "'den', den, 'theta_ml', theta_ml);"),
])
edit('auspac/model/apply_review_rows.m', [
    ("assert(abs(rv4_p('au_theta_feer') - 0.5894640047284505) < 1e-9, 'apply_review_rows ROW RV4: au_theta_feer is %.10f, not the calibrated 0.5894640047 -- a change",
     "assert(abs(rv4_p('au_theta_feer') - 0.50) < 1e-9, 'apply_review_rows ROW RV4/FT: au_theta_feer is %.10f, not the calibrated 0.50 (ROW FT, R515) -- a change"),
    ("// ROW RV4 (register 1.-1236): CALIBRATED, Marshall-Lerner at the frozen reference''s trade elasticities (blocks/feer_theta.m); the live elasticities give 0.6748, read and not adopted (D4)",
     "// ROW FT (register 1.-1257, R515): CALIBRATED to long-run internal balance (blocks/feer_theta.m); Marshall-Lerner at the frozen reference''s elasticities gave 0.5895 (RV4), the live ones 0.6748 (D4)"),
])
print('APPLY FT: DONE')
