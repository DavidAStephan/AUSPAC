#!/usr/bin/env python3
"""apply_DW1.py -- ROW DW1 (register §1.-784; PREREG_DW1.md, candidate VE): the dwelling real rates read EXPECTED inflation in gap form.
(1) installs auspac/model/apply_dwelling_expected_inflation.m from staged/; (2) wires it into build_joint.m and build_joint_pf.m right after
apply_import_income_gap; (3) GENERALISES auspac_baseline's DB5.3 reference fill: ONE backward simulation with EVERY gap-form term switched
off (au_tgm_on, au_dwei_on) fills X_AU_RPREF, X_AU_PIWEDGE and X_AU_PIWEDGE_L, so each reference is read from the same all-off path, which
is the all-on no-shock path by construction (two separate fills would each read a path carrying the other term). Anchors asserted once.
Usage: python3 apply_DW1.py [--root <auspac dir>]"""
import sys, pathlib, shutil
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
def rep(rel, old, new):
    p = root / rel; s = p.read_text(encoding='utf-8'); assert s.count(old) == 1, (rel, old[:90]); p.write_text(s.replace(old, new), encoding='utf-8'); print('edited', p)
shutil.copy(HERE / 'staged' / 'apply_dwelling_expected_inflation.m', root / 'model' / 'apply_dwelling_expected_inflation.m'); print('installed apply_dwelling_expected_inflation.m')
rep('model/build_joint.m',
    "apply_import_income_gap(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW DB5.3 (R202, register §1.-772): the import-income term in GAP form\n",
    "apply_import_income_gap(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW DB5.3 (R202, register §1.-772): the import-income term in GAP form\n"
    "apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint.mod'), root);   % ROW DW1 (register §1.-784): dwelling real rates on expected inflation, gap form\n")
rep('model/build_joint_pf.m',
    "apply_import_income_gap(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW DB5.3 (R202, register §1.-772): the import-income term in GAP form\n",
    "apply_import_income_gap(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW DB5.3 (R202, register §1.-772): the import-income term in GAP form\n"
    "apply_dwelling_expected_inflation(fullfile(root, 'model', 'consumption_joint_pf.mod'), root);   % ROW DW1 (register §1.-784)\n")
B = 'parity/auspac_baseline.m'
s = (root / B).read_text(encoding='utf-8')
a = s.index("jrp = find(strcmp(exon, 'X_AU_RPREF'), 1);")
z = s.index("% THE RESOLVED DESCRIPTION (§1.-119).")
old = s[a:z]
assert old.count("fprintf('auspac_baseline ROW DB5.3: a forward model is loaded") == 1
new = """% ⭐ ROW DW1 (register §1.-784) GENERALISES THE FILL: every gap-form term's reference is read from ONE simulation with EVERY such term off
% (au_tgm_on and au_dwei_on): that all-off path is the all-on no-shock path by construction. Separate fills would each read a path that
% still carries the other term (C-Q1 would then fail by the other term's effect). X_AU_PIWEDGE(t) = AU_PI_GAP - AU_BS_PI_GAP of quarter t,
% X_AU_PIWEDGE_L(t) the same of t-1 (apply_dwelling_expected_inflation.m).
jrp = find(strcmp(exon, 'X_AU_RPREF'), 1); jpw = find(strcmp(exon, 'X_AU_PIWEDGE'), 1); jpl = find(strcmp(exon, 'X_AU_PIWEDGE_L'), 1);
if ~isempty(jrp) || ~isempty(jpw)
    gnm = {}; if ~isempty(jrp), gnm{end+1} = 'au_tgm_on'; end; if ~isempty(jpw), gnm{end+1} = 'au_dwei_on'; assert(~isempty(jpl), 'auspac_baseline ROW DW1: X_AU_PIWEDGE without X_AU_PIWEDGE_L'); end
    ign = zeros(1, numel(gnm));
    for g = 1:numel(gnm), ii = find(strcmp(M_.param_names, gnm{g}), 1); assert(~isempty(ii), 'auspac_baseline ROW DB5.3/DW1: reference column without its gate %s', gnm{g}); ign(g) = ii; end
    if M_.maximum_lead == 0
        p0g = M_.params(ign); M_.params(ign) = 0;
        try
            sref = auspac_simul_bw(init, T, innov0);
        catch errref
            M_.params(ign) = p0g; rethrow(errref);
        end
        M_.params(ign) = p0g;
        ilast = find(sref.dates == last, 1); assert(~isempty(ilast), 'auspac_baseline ROW DB5.3: the reference simulation does not carry the launch quarter');
        if ~isempty(jrp)
            rpp = (sref.AU_P_M_L.data - sref.AU_P_C_L.data)/100;
            X0(:, jrp) = rpp(ilast + (0:T-1));                 % X(t) = RP_noshock(t-1), t = 1..T; X(1) = the realised launch value
            fprintf('auspac_baseline ROW DB5.3: X_AU_RPREF filled from the term-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jrp), T, X0(T, jrp));
        end
        if ~isempty(jpw)
            wd = sref.AU_PI_GAP.data - sref.AU_BS_PI_GAP.data;
            X0(:, jpw) = wd(ilast + (1:T)); X0(:, jpl) = wd(ilast + (0:T-1));
            fprintf('auspac_baseline ROW DW1: X_AU_PIWEDGE(_L) filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jpw), T, X0(T, jpw));
        end
        innov0 = dseries(X0, last+1, exon);
    else
        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded -- X_AU_RPREF held at its launch value %.6f (no backward reference simulation)\\n', X0(1, jrp)); end
        if ~isempty(jpw), fprintf('auspac_baseline ROW DW1: a forward model is loaded -- X_AU_PIWEDGE(_L) held at their launch values (no backward reference simulation)\\n'); end
    end
end

"""
s = s[:a] + new + s[z:]
(root / B).write_text(s, encoding='utf-8'); print('edited', root / B, '(the reference fill generalised)')
