#!/usr/bin/env python3
"""apply_known_corrections.py -- idempotent overlay of the 5 hand-reviewed param_glossary.tsv
corrections this pass made (REQUIREMENTS item 3 of the implementer brief: alpha_s_uip,
kappa_w, lambda_rw_lvl, alpha_s_nfa, beta_s_tot). seed_side_files.py is a from-scratch
bootstrap that OVERWRITES param_glossary.tsv/var_glossary.tsv on every run (by design, see its
own docstring) -- these 5 rows would otherwise need re-typing by hand after every re-seed.
Run this AFTER seed_side_files.py, BEFORE make_appendix_tables.py, whenever the seeder is
re-run from scratch. (Not needed for ordinary re-runs of make_appendix_tables.py alone --
those read the side-files as-is and do not touch them.)

Each row here is the FINAL, reviewed content -- see the row's own 'note' column for the
sourcing (au_pac.mod line numbers, research/*.md citations). This script does not invent new
corrections; it is a record of the ones already made and verified in this pass.
"""
import os

ROOT = os.getcwd()
PARAM_GLOSS = os.path.join(ROOT, 'documentation', 'rdp', '_inventory', 'param_glossary.tsv')

# name -> (group, symbol_tex, description, status, fmt, note)
CORRECTIONS = {
    'alpha_s_uip': (
        'FX and commodity', '',
        'UIP loading on s\\_gap (interest-rate-differential FX strength; cures non-monetary blow-up)',
        'Cal', '',
        "CORRECTED 2026-07-27 (C_appendix_generators.md item 10): parameters_db.md/old D:349 "
        "carried status Est and value 0.150, both stale. Live M_.params value is 0.0185 "
        "(re-pinned; single-source re-pin, NEXT_STEPS Sec 1). Status corrected Est->Cal: "
        "research/model_build/expectations_pac/EXPECTATIONS_MCE_INVESTIGATION_2026-06-22.md and "
        "research/model_build/ll_production/COUPLING_RESCALE_DECISION_2026-06-11.md both describe this coefficient as "
        "calibrated to the ratified UIP/monetary s_gap IRF, never estimated by OLS/regression "
        "on AU data; au_pac.mod:1401 comment gives no estimation statistic either.",
    ),
    'kappa_w': (
        'Labour market', '',
        'Wage-Phillips slack slope on the present-value of the unemployment gap (\\texttt{pv\\_u\\_gap})',
        'Cal-D', '',
        "CORRECTED 2026-07-27 (C_appendix_generators.md item 11): parameters_db.md/old D:184 "
        "carried a STALE 17.0/Est row (retired 2026-06 AENA-switch vintage) that this seed had "
        "picked up; the LIVE row is old D:235 (351.7, Cal-D), sourced verbatim from "
        "au_pac.mod:1235 assignment comment: \"CLASSIFICATION: CALIBRATED-DISCLOSED (was "
        "mislabelled ESTIMATED/ESAT-BVAR; corrected 2026-07-26, W1 wage-anchor-provenance "
        "investigation, research/sessions_archive/session_2026-07-26/W1_wage_anchor_provenance.md)\". Group "
        "corrected Wages-and-prices->Labour market to match D:235's own section, not D:184's "
        "(D:184 is deleted, see design doc §5.3).",
    ),
    'lambda_rw_lvl': (
        'Wages and prices', '',
        'Real-wage-level error-correction (EC) speed toward its trend/target level (NOT an AR persistence coefficient)',
        'Cal', '',
        "CORRECTED 2026-07-27 (C_appendix_generators.md item 12): parameters_db.md/old D:187 "
        "described this as an \"AR\" at value 0.850, both wrong. Live M_.params value is 0.055 "
        "(au_pac.mod:1339); it enters the model as an error-correction speed, consistent with "
        "the surrounding au_pac.mod:1335-1341 comment block (\"the wage-side EC is the sole "
        "anchor by data, not just by design\").",
    ),
    'alpha_s_nfa': (
        'FX and commodity', '',
        'FX competitiveness stabiliser: -alpha\\_s\\_nfa*nfa\\_gdp(-1) on s\\_gap (worse NFA -> '
        'weaker AUD -> stronger exports -> NFA recovers). Calibrated small; unidentified on AU '
        'data (like gamma\\_x); reversion-neutral.',
        'Cal', '',
        "DISCLOSURE, not a resolution (per this pass's hard rule): alpha_s_nfa=0.002 and "
        "theta_nfa=0.05 are UNDECIDED and must be decided together (au_pac.mod:1470-1471 "
        "comment: \"Do not read the paired value as ratified; it has never been swept or "
        "estimated, only inherited\"). This row PUBLISHES the live value (previously absent "
        "from Appendix D entirely, item 13) without deciding the open question. Group "
        "corrected from P4 placeholder \"Miscellaneous and I-O\" to FX and commodity (matches "
        "nfa_reval/theta_nfa/rho_s siblings, au_pac.mod:1440-1476).",
    ),
    'beta_s_tot': (
        'FX and commodity', '',
        'Transitory commodity-price -> FX loading (on pcom\\_gap). Small by design: the direct '
        'term is only ~21\\% of the cumulative Q13 appreciation; most of the eventual response '
        'is carried by the endogenous NFA/FEER stabiliser (alpha\\_s\\_nfa), not the '
        'UIP/monetary-reaction channel (au\\_pac.mod:1406-1409, sweep\\_beta\\_sgap.m).',
        'Cal', '',
        "Description completed by hand from the full multi-line au_pac.mod:1406-1409 comment "
        "block (the mechanical P4 harvester only captures the SAME-LINE trailing comment and "
        "had truncated mid-sentence at \"...only ~21% of\"; see design doc §7 trap 3, "
        "shared/continued comments are never auto-harvested past line 1). Group corrected from "
        "P4 placeholder to FX and commodity.",
    ),
}

def main():
    lines = open(PARAM_GLOSS).readlines()
    out = []
    applied = set()
    for line in lines:
        stripped = line.rstrip('\n')
        name = stripped.split('\t')[0] if stripped and not stripped.startswith('#') else None
        if name in CORRECTIONS:
            group, sym, desc, status, fmt, note = CORRECTIONS[name]
            out.append(f"{name}\t{group}\t{sym}\t{desc}\t{status}\t{fmt}\t{note}\n")
            applied.add(name)
        else:
            out.append(line)
    missing = set(CORRECTIONS) - applied
    if missing:
        raise SystemExit(f"apply_known_corrections: name(s) not found in {PARAM_GLOSS}, nothing to overlay: {sorted(missing)}")
    with open(PARAM_GLOSS, 'w') as f:
        f.writelines(out)
    print(f"apply_known_corrections: overlaid {len(applied)} rows in {PARAM_GLOSS}")

if __name__ == '__main__':
    main()
