#!/usr/bin/env python3
"""apply_SP_J.py -- ROW SP.J v2 (R238, PREREG_SP_J.md §2; register §1.-849/-850): the consumption target's HISTORY carries the residents'
terms-of-trade gains the joint model adds (apply_tg_income, ROW DH5.2). Creates model/apply_tg_history.m and calls it in run_pilot.m BEFORE the
fiscal block (v1 ran it in build_joint, AFTER fiscal.m had hand-built its saving/wealth identity histories from log C - AU_HH_OCOR_L, and the
pilot's WALL 1 replication failed on AU_IV_L). The step adds the lagged gains term, re-centred on its sample mean, to AU_HH_OCOR_L's history in
data/dbase_updated.mat, guarded (the history must still be the block's exact fit: OCOR - log YPOT(-1) constant). The .mod is unchanged.
Usage: apply_SP_J.py [--root <auspac dir>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv
R = root / 'run_pilot.m'; s = R.read_text(encoding='utf-8')
assert 'apply_tg_history' not in s, 'apply_SP_J: sentinel present'
a = "    fprintf('=== PILOT step 7g: fiscal block (§1.-75, the last §4 block) ===\\n');"
assert s.count(a) == 1, 'apply_SP_J: run_pilot anchor'
s = s.replace(a, "    fprintf('=== PILOT step 7f2: ROW SP.J (R238) -- the terms-of-trade gains in the consumption target''s history, BEFORE fiscal reads it ===\\n');\n"
                 "    addpath(fullfile(root, 'model')); apply_tg_history(root); rmpath(fullfile(root, 'model'));   % model/ is otherwise put on the path only at step 7\n" + a)
F = r"""function apply_tg_history(root)
% apply_tg_history -- ROW SP.J (R238, register §1.-849/-850; research/model_build/programmes/simulation_properties_2026-10-13/PREREG_SP_J.md).
% apply_tg_income (ROW DH5.2) adds the residents' real trading gain to the household income anchor at the JOINT level only, so AU_HH_OCOR_L's
% HISTORY (the consumption block's dyn_ols fit const + log YPOT(-1)) never carried it and the inverted residual res_AU_HH_OCOR cancelled it
% exactly (corr -0.99, §1.-821/-848). Run by run_pilot.m BEFORE the fiscal block (which hand-builds identity histories from log C - OCOR_L),
% this adds the lagged gains term, re-centred on its sample mean, to that history: the residual becomes the constant -mean, and the term is
% zero at the launch quarter by construction (au_tg_rp0 is the launch relative price), so the launch level is unchanged. The import-cost term
% (apply_import_income_gap) is zero on history by construction. Same formula and inputs as apply_tg_income: au_tg_res = 1 - phi_fo (READ from
% auspac/ported/model_object.json, as blocks/financial.m ports au_phi_fo), the launch row = the last finite AU_IB_M.
% GUARD: OCOR - log YPOT(-1) must be constant over the fitted rows (the block's exact fit) -- a second application fails.
PJ = jsondecode(fileread(fullfile(root, 'ported', 'model_object.json'))); phi = PJ.param(strcmp({PJ.param.name}, 'phi_fo')).value;
f = fullfile(root, 'data', 'dbase_updated.mat'); S = load(f); nm = cellstr(strtrim(string(S.NAMES__))); col = @(v) S.DATA__(:, strcmp(nm, v));
oc = col('AU_HH_OCOR_L'); yp = col('AU_HH_YPOT'); dfit = oc - log([NaN; yp(1:end-1)]); okf = isfinite(dfit);
assert(max(dfit(okf)) - min(dfit(okf)) < 1e-8, 'apply_tg_history: AU_HH_OCOR_L is not the block''s exact fit (range %.2e) -- already applied, or the block changed', max(dfit(okf)) - min(dfit(okf)));
pc = exp((col('AU_P_C_L') + col('AU_P_STAR_L') + col('AU_PADJ_C'))/100); rp = col('AU_VN_M')./(col('AU_Q_M').*pc);
k = find(isfinite(col('AU_IB_M')), 1, 'last'); rp0 = rp(k); assert(isfinite(rp0) && rp0 > 0, 'apply_tg_history: no launch relative price');
tg = log(1 + (1 - phi)*(col('AU_VN_M')./pc - rp0*col('AU_Q_M'))./yp); tgl = [NaN; tg(1:end-1)];
ok = okf & isfinite(tgl); m = mean(tgl(ok)); add = zeros(size(oc)); add(ok) = tgl(ok) - m;
S.DATA__(:, strcmp(nm, 'AU_HH_OCOR_L')) = oc + add;
save(f, '-struct', 'S');
fprintf('apply_tg_history: AU_HH_OCOR_L history + (TG(-1) - %.6f) on %d rows (phi_fo %.3f, launch rp0 %.6f); the history residual is now the constant %.6f\n', m, sum(ok), phi, rp0, -m);
end
"""
if DRY: print('apply_SP_J: DRY -- anchor found; will create model/apply_tg_history.m'); sys.exit(0)
R.write_text(s, encoding='utf-8'); (root / 'model' / 'apply_tg_history.m').write_text(F, encoding='utf-8')
print('apply_SP_J: edited', R, '; created', root / 'model' / 'apply_tg_history.m')
