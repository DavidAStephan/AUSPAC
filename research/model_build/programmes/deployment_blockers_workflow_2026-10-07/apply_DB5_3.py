#!/usr/bin/env python3
"""apply_DB5_3.py -- ROW DB5.3 (R202, register §1.-772): installs auspac/model/apply_import_income_gap.m (staged/, copied verbatim), calls it in
build_joint.m and build_joint_pf.m right after apply_tg_income, and adds the reference fill to auspac/parity/auspac_baseline.m (after the launch
STATE shifts, before the resolved description). Every anchor asserted exactly once; a sentinel refuses a second run.
Usage: apply_DB5_3.py [--root <auspac dir>] [--dry]"""
import sys, os, shutil
here = os.path.dirname(os.path.abspath(__file__))
root = os.path.join(here, '..', '..', '..', '..', 'auspac')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
src = os.path.join(here, 'staged', 'apply_import_income_gap.m'); dst = os.path.join(root, 'model', 'apply_import_income_gap.m')
assert os.path.isfile(src) and not os.path.exists(dst), 'apply_DB5_3: staged file missing or target exists (second run refused)'
edits = []
for f, mod in (('build_joint.m', 'consumption_joint.mod'), ('build_joint_pf.m', 'consumption_joint_pf.mod')):
    p = os.path.join(root, 'model', f); s = open(p).read()
    a = "apply_tg_income(fullfile(root, 'model', '%s'), root);" % mod
    assert 'apply_import_income_gap' not in s and s.count(a) == 1, 'apply_DB5_3: anchor/sentinel in %s' % f
    i = s.find(a); eol = s.find('\n', i)
    edits.append((p, s[:eol] + "\napply_import_income_gap(fullfile(root, 'model', '%s'), root);   %% ROW DB5.3 (R202, register §1.-772): the import-income term in GAP form" % mod + s[eol:]))
p = os.path.join(root, 'parity', 'auspac_baseline.m'); s = open(p).read()
a = "\n% THE RESOLVED DESCRIPTION (§1.-119)."
assert 'X_AU_RPREF' not in s and s.count(a) == 1, 'apply_DB5_3: baseline anchor/sentinel'
fill = """
% ⭐ ROW DB5.3 (R202, register §1.-772): THE IMPORT-INCOME TERM's REFERENCE. X_AU_RPREF(t) is the reference log import-to-consumer relative price
% of quarter t-1 (apply_import_income_gap.m). On the projection it is THIS baseline's own no-shock path, read from one backward simulation with
% the term switched OFF (au_tgm_on = 0): with the reference equal to that path the term is exactly zero along it, so the term-ON no-shock path
% IS that path (C-Q1 = 0 by construction) and a scenario that leaves this column alone reads only its own relative-price deviation. A forward
% model loaded in M_ cannot be simulated backward: the column then keeps the launch value and the caller is told (diagnostic probes only;
% pf_exhibit_setup and fwd_setup call this function on the base model).
jrp = find(strcmp(exon, 'X_AU_RPREF'), 1);
if ~isempty(jrp)
    ign = find(strcmp(M_.param_names, 'au_tgm_on'), 1); assert(~isempty(ign), 'auspac_baseline ROW DB5.3: X_AU_RPREF without au_tgm_on');
    if M_.maximum_lead == 0
        p0g = M_.params(ign); M_.params(ign) = 0;
        try
            sref = auspac_simul_bw(init, T, innov0);
        catch errref
            M_.params(ign) = p0g; rethrow(errref);
        end
        M_.params(ign) = p0g;
        rpp = (sref.AU_P_M_L.data - sref.AU_P_C_L.data)/100;
        ilast = find(sref.dates == last, 1); assert(~isempty(ilast), 'auspac_baseline ROW DB5.3: the reference simulation does not carry the launch quarter');
        X0(:, jrp) = rpp(ilast + (0:T-1));                 % X(t) = RP_noshock(t-1), t = 1..T; X(1) = the realised launch value
        innov0 = dseries(X0, last+1, exon);
        fprintf('auspac_baseline ROW DB5.3: X_AU_RPREF filled from the term-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jrp), T, X0(T, jrp));
    else
        fprintf('auspac_baseline ROW DB5.3: a forward model is loaded -- X_AU_RPREF held at its launch value %.6f (no backward reference simulation)\\n', X0(1, jrp));
    end
end
"""
edits.append((p, s.replace(a, fill + a)))
if dry: print('apply_DB5_3: DRY RUN -- 3 anchors found exactly once; nothing written'); sys.exit(0)
shutil.copyfile(src, dst)
for p, s in edits: open(p, 'w').write(s)
print('apply_DB5_3: wrote %s, 2 builder call sites and the auspac_baseline reference fill' % dst)
