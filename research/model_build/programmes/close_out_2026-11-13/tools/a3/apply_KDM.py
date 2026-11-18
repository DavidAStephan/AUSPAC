#!/usr/bin/env python3
"""apply_KDM.py --root <tree> -- programme A3, audit 3 finding 6 (spec specs/a3/PR.md section F6; ruling R448).

*** NOT LANDED (2026-11-18): finding 6 is CLOSED BY MEASUREMENT. The market forms fail their pre-registered rules in the dev tier at both
coefficients (specs/PROGRAMME_A3.md, "third dev-tier round"): at 1/sigma year-ended CPI after the efficiency, population and trend-unemployment
rises changes sign and the real wage on the global efficiency arm leaves tolerance (1.063); at 1 the same real-wage row fails (1.055). The script
is kept as the record of the landing form that was designed; it has not been run in MATLAB. ***

ROW KDM. Row KD (register 1.-1173) made the market value-added price target subtract capital deepening, measured as WHOLE-economy potential per
efficiency unit of labour (AU_YSTAR_L - AU_ELS_L: the CES on all capital, dwellings 39 %, mining and farm 16 %) at a coefficient of 1. The labour
first-order condition of the model's own CES (the dual price frontier; FR-BDF wp736 eq. 38) gives
    p* = c0 + w - a - (1/sigma)*(y - e),   (y - e) the MARKET sector's output per efficiency unit of labour,
so the row re-points the term: AU_KDEEP becomes the CES term of market potential AU_QN_NM_L (copied from the live line: non-mining capital over
efficiency labour with the market-heads leg; no world-demand capacity add-on), less the SAME reference X_AU_KDREF, now filled with that term
(realised on history, the all-terms-off no-shock path on the projection), and the target reads it at au_kd_c = 1/au_ces_sigma (a DERIVED value).
The whole-economy term is replaced, not kept. All fraction class (log levels). AUSPAC_KDM=ported keeps row KD's form (the object and the unit
coefficient): apply_review_rows.m then skips the row, and auspac_baseline.m sees no au_kd_c and fills the old object."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import a3_gap_row as g
root = g.root_arg('apply_KDM.py')

row = r"""% ---- ROW KDM (programme A3, audit 3 finding 6; ruling R448). Row KD's capital-deepening term read WHOLE-economy potential per efficiency unit of
% labour (dwellings and mining capital in it) at a coefficient of 1. The dual of the model's own CES prices MARKET output per efficiency unit of
% labour at 1/sigma (FR-BDF wp736 eq. 38). AU_KDEEP becomes the CES term of market potential less the same reference X_AU_KDREF (filled with that
% term below and in auspac_baseline.m), at au_kd_c = 1/au_ces_sigma. AUSPAC_KDM=ported keeps row KD's form.
if ~strcmp(getenv('AUSPAC_KDM'), 'ported')
    kmq = regexp(txt, '\n\tAU_QN_NM_L =  [^\n]*;', 'match'); assert(numel(kmq) == 1, 'apply_review_rows ROW KDM: the AU_QN_NM_L line occurs %d times', numel(kmq)); kmq = kmq{1};
    kmh = 'au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-'; kmt = '-au_ces_kl0_nm)))';
    km0 = strfind(kmq, kmh); assert(numel(km0) == 1, 'apply_review_rows ROW KDM: AU_QN_NM_L no longer carries one CES term');
    km1 = strfind(kmq(km0:end), kmt); assert(~isempty(km1), 'apply_review_rows ROW KDM: the CES term''s tail not found'); kmc = kmq(km0:km0 + km1(1) + numel(kmt) - 2);
    assert(sum(kmc == '(') == sum(kmc == ')') && startsWith(kmq(km0 + numel(kmc):end), '+au_kappa_xq*('), 'apply_review_rows ROW KDM: AU_QN_NM_L is not CES term + world-demand add-on');
    kma = 'AU_KDEEP =  AU_YSTAR_L-AU_ELS_L-X_AU_KDREF;'; assert(numel(strfind(txt, kma)) == 1, 'apply_review_rows ROW KDM: row KD''s AU_KDEEP equation');
    txt = strrep(txt, kma, ['AU_KDEEP =  ' kmc '-X_AU_KDREF;']);
    kmb = '-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1);'; assert(numel(strfind(txt, kmb)) == 1, 'apply_review_rows ROW KDM: row KD''s target term');
    txt = strrep(txt, kmb, '-AU_PROD_LAB-au_kd_on*au_kd_c*AU_KDEEP(-1);');
    n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_kd_c\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_kd_c not declared');
    n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_kd_c = 1/au_ces_sigma;   // ROW KDM: DERIVED, the CES dual''s coefficient on market output per efficiency unit of labour (1: row KD''s coefficient)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_kd_c not assigned');
end
"""
hist = ("    if ~strcmp(getenv('AUSPAC_KDM'), 'ported')   % ROW KDM (programme A3): the reference is the market CES term on history, so the deviation stays zero there\n"
        "        assert(all(ismember({'AU_KB_NM', 'AU_ELS_L', 'AU_NSTAR_MKT_L', 'AU_NSTAR_L', 'X_AU_NMSREF'}, db.name)), 'apply_review_rows ROW KDM: dbase_updated lacks a leg of the market CES term');\n"
        "        kmv = @(n) str2double(regexp(txt, ['(?m)^' n '\\s*=\\s*([-+0-9.eE]+)\\s*;'], 'tokens', 'once')); kms = kmv('au_ces_sigma'); kml = kmv('au_ces_alpha'); kmk = kmv('au_ces_kl0_nm'); kmg = kmv('au_gm_on');\n"
        "        assert(numel([kms kml kmk kmg]) == 4 && all(isfinite([kms kml kmk kmg])), 'apply_review_rows ROW KDM: a CES parameter or au_gm_on is not a literal in the joint');\n"
        "        kme = db.AU_ELS_L.data + kmg*([NaN; db.AU_NSTAR_MKT_L.data(1:end-1)] - [NaN; db.AU_NSTAR_L.data(1:end-1)] - db.X_AU_NMSREF.data);\n"
        "        kmx = kms/(kms-1)*log(1 - kml + kml*exp((kms-1)/kms*(log(db.AU_KB_NM.data) - kme - kmk))); kmx(~isfinite(kmx)) = 0;\n"
        "        db.X_AU_KDREF = dseries(kmx, db.dates(1), 'X_AU_KDREF');\n"
        "        fprintf('apply_review_rows ROW KDM: reference history re-pointed to the market CES term (last %.6f)\\n', kmx(end));\n"
        "    end\n")
gate = "    jkm = ~isempty(jkd) && any(strcmp(M_.param_names, 'au_kd_c'));   % ROW KDM (programme A3): the deepening term reads MARKET capital (its gate is row KD's au_kd_on)\n"
fill = ("        if jkm   % ROW KDM (programme A3): the reference re-pointed to the CES term of market potential, the same quarter. The market-heads leg inside it is\n"
        "            % the lagged share less X_AU_NMSREF, which IS that lagged share on this path (row GM's fill below), so the leg is zero and efficiency labour stands alone.\n"
        "            kmp = @(n) M_.params(strcmp(M_.param_names, n)); kms = kmp('au_ces_sigma'); kml = kmp('au_ces_alpha'); kmk = kmp('au_ces_kl0_nm'); assert(numel([kms kml kmk]) == 3, 'auspac_baseline ROW KDM: a CES parameter not found');\n"
        "            kkq = log(sref.AU_KB_NM.data) - sref.AU_ELS_L.data - kmk; kkq = kms/(kms-1)*log(1 - kml + kml*exp((kms-1)/kms*kkq)); X0(:, jkd) = kkq(ilast + (1:T));\n"
        "            fprintf('auspac_baseline ROW KDM: X_AU_KDREF re-pointed to the market CES term on the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jkd), T, X0(T, jkd));\n"
        "        end\n")
g.apply(root, 'KDM', 'au_kd_c', row, hist, gate, fill)
