#!/usr/bin/env python3
"""apply_SP_DN6.py -- ROW SP.DN6 (R349, register §1.-1038; PREREG_SP_D.md; SCOPE_SP_D_N4_N6.md N6): the CPI aggregate's core and rent legs on CPI component data.
  * NEW identity (prices.mod): AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT   (var +AU_PI_AU_RENT, varexo +res_AU_PI_AU_RENT); AU_PI_AU reads au_cpi_w_rent*AU_PI_AU_RENT
    (the dwellings VA deflator AU_PI_Q_DW cannot be overwritten with CPI rents: it is also the ownership-of-dwellings deflator). With the residual at 0 this IS the old equation, so the
    default 'rebase' no-shock path and every IRF are unchanged by construction (control B2: identical to 1e-8; failure = something reads these histories that the scope did not find).
  * History (prices.m): rent leg = 100*dlog ABS CPI Rents (INDEX 30014, ABS:CPI(2.0.0), REGION 50, original); core = CORE_IMPL = (100*dlog AU_PQ - w_food*FOOD - w_en*EN - w_rent*RENTS)/w_core,
    the CPI excluding the model's three legs at the model's weights, so the CPI identity holds on data and res_AU_PQ_C == 0 on history; res_AU_PI_AU_CORE = CORE_IMPL - AU_PI_C (AU_PI_C stays the HFCE IPD
    law, SP.H2c); res_AU_PI_AU_RENT = CPI rents growth - (AU_PIBAR + AU_PI_Q_DW). The trimmed mean (CPI_Q 999902) is NOT built (scope: a comparator/reporting series only, if the principal wants it).
  * Cherrypick (RULE 15): 'AU_PI_AU_RENT' goes into BOTH prices.m name lists (the cherrypick list and the stageA_names two-way guard) in this same script.
  * Controls restated: AG-C2 (core = AU_PI_C + res), AG-C3 (rent term incl. its residual), AG-C5 (res_AU_PI_AU_CORE = the data gap, res_AU_PI_C unchanged), PQ1-G (a zero-variance res_AU_PQ_C is now the
    DESIGN, not a bug), new SP.DN6-C1 (res_AU_PQ_C <= 1e-12 on history, the rent residual = rents - (AU_PIBAR + AU_PI_Q_DW) exactly, B1 sd of res_AU_PI_AU_CORE 1995Q1+); R26-C2 holds automatically.
DATA (--data only): data/abs_rba/abs_6401_cpi_v2_core_rents_q_raw.csv (ABS:CPI(2.0.0) SDMX download 2026-10-27, copied from evidence/sp_d_t0/raw_abs/abs_cpi_2.0.0_core_rents_q_raw.csv) and the builder
data/build_cpi_rents_q.py -> data/abs_cpi_rents_q.csv (date; rents = 30014, rents_sub = 115522). The existing builder build_cpi_components_q.py and abs_cpi_components_q.csv are NOT touched.
Landing hand acts it implies (NOT done here): Check T / structure pin (+1 endogenous, +1 varexo), DICT (data dictionary), DD-DESC / DD-APP (equation description, appendix), model-object export, the
cherrypick pin, the model-facts counts, the MCE/HY regeneration (build_joint_mce.m reads the new joint); the 'hosts' res-carry mode would carry res_AU_PQ_C (trailing mean to ~0): disclose.
Independent of the other SP.D scripts (prices.m anchors disjoint from SP.DN4/DN5; reads dbase.AU_PI_Q_DW, built by dwelling_deflator.m). Usage: apply_SP_DN6.py [--root <auspac>] [--dry] [--data]."""
import sys, pathlib, shutil, subprocess
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; DATA = '--data' in sys.argv; E = {}
data_root = root.parent / 'data'
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_DN6: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
PM, PD = 'blocks/prices.m', 'blocks/prices.mod'
for rel in (PM, PD): assert 'ROW SP.DN6' not in (root / rel).read_text(encoding='utf-8'), 'apply_SP_DN6: sentinel present in ' + rel
# ---------------- prices.mod: the new identity (var, varexo, equation, AU_PI_AU repoint) ----------------
rep(PD, "AU_PI_AU_CORE\nAU_PI_AU\n// ---- T9 TRANCHE 2",
        "AU_PI_AU_CORE\nAU_PI_AU\nAU_PI_AU_RENT   // ROW SP.DN6 (R349, register 1.-1038): the CPI rent leg as a named object, PERCENT\n// ---- T9 TRANCHE 2")
rep(PD, "res_AU_PI_C\nres_AU_PI_AU_CORE\nres_AU_PI_M_NE\n",
        "res_AU_PI_C\nres_AU_PI_AU_CORE\nres_AU_PI_AU_RENT   // ROW SP.DN6 (R349): the rent leg's data gap -- zero in projection, CPI rents minus (AU_PIBAR + AU_PI_Q_DW) on history\nres_AU_PI_M_NE\n")
rep(PD, "           + au_cpi_w_rent*(AU_PIBAR + AU_PI_Q_DW)\n"
        "           + (1 - au_cpi_w_food - au_cpi_w_en - au_cpi_w_rent)*AU_PI_AU_CORE;\n",
        "           + au_cpi_w_rent*AU_PI_AU_RENT   // ROW SP.DN6 (R349): [superseded 2026-10-27] au_cpi_w_rent*(AU_PIBAR + AU_PI_Q_DW), now the named object AU_PI_AU_RENT below\n"
        "           + (1 - au_cpi_w_food - au_cpi_w_en - au_cpi_w_rent)*AU_PI_AU_CORE;\n"
        "  // ROW SP.DN6 (R349, register 1.-1038): the rent leg, PERCENT on PERCENT (no bridge). With the residual at zero (all projection) this is the old rent term exactly; on history the residual\n"
        "  // carries CPI rents growth minus the dwellings VA deflator leg. AU_PI_Q_DW is also the ownership-of-dwellings deflator, so it is not overwritten with CPI rents.\n"
        "  [name='AU_PI_AU_RENT']\n"
        "  AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT;\n")
# ---------------- prices.m: cherrypick (RULE 15) in BOTH lists ----------------
rep(PM, "     'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...\n     ... % ---- LADDER ROW 2.1, the theta_rer FOLD.",
        "     'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...\n     ... % ---- ROW SP.DN6 (R349): the CPI rent leg. RULE 15 -- the name goes in THIS list in the SAME EDIT as the equation (A-C7 two-way guard below).\n     'AU_PI_AU_RENT', ...\n     ... % ---- LADDER ROW 2.1, the theta_rer FOLD.")
rep(PM, "                'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...\n                ... % ⭐ ROW 2.1's fold joins it",
        "                'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...\n                ... % ⭐ ROW SP.DN6 (R349): AU_PI_AU_RENT joins the same two-way guard (CONTROL A-C7).\n                'AU_PI_AU_RENT', ...\n                ... % ⭐ ROW 2.1's fold joins it")
# ---------------- prices.m: the history overlay (core + rent legs) ----------------
rep(PM, "dbase.res_AU_PI_C       = dseries(zeros(size(pic)), dbase.dates(1), 'res_AU_PI_C');\n"
        "dbase.res_AU_PI_AU_CORE = dseries(zeros(size(pic)), dbase.dates(1), 'res_AU_PI_AU_CORE');\n",
        "dbase.res_AU_PI_C       = dseries(zeros(size(pic)), dbase.dates(1), 'res_AU_PI_C');\n"
        "% ⭐ ROW SP.DN6 (R349, register §1.-1038; PREREG_SP_D.md): THE CORE AND RENT LEGS OF THE CPI AGGREGATE ON CPI COMPONENT DATA (AUSPAC_DN6_CPI=0 restores the record, control C0).\n"
        "%   rent = 100*dlog ABS CPI Rents (30014; data/build_cpi_rents_q.py), core = CORE_IMPL = (100*dlog AU_PQ - w_food*FOOD - w_en*EN - w_rent*RENTS)/w_core -- the CPI excluding the model's three legs\n"
        "%   at the model's weights, so the aggregation identity holds on data (res_AU_PQ_C == 0). res_AU_PI_AU_CORE = CORE_IMPL - AU_PI_C; res_AU_PI_AU_RENT = rents - (AU_PIBAR + AU_PI_Q_DW).\n"
        "%   [superseded 2026-10-27, row SP.DN6] core = AU_PI_C with res_AU_PI_AU_CORE == 0 and the rent leg = the dwellings VA deflator (above). CORE_IMPL is original (not SA) and fixed-weight; disclosed.\n"
        "dn6_res_core = zeros(size(pic)); dn6_res_rent = zeros(size(pic)); dn6_m = false(size(pic));\n"
        "if ~strcmp(getenv('AUSPAC_DN6_CPI'), '0')\n"
        "    dn6_T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'abs_cpi_rents_q.csv'), 'TextType', 'string'), 'abs_cpi_rents_q.csv');\n"
        "    dn6_k = str2double(extractBefore(dn6_T.date, 'Q'))*4 + str2double(extractAfter(dn6_T.date, 'Q')) - 1;\n"
        "    dn6_r   = [NaN; 100*diff(log(arrayfun(@(k) h2a_pick(dn6_T.rents, dn6_k, k), h2a_kr)))];\n"
        "    dn6_cpi = [NaN; 100*diff(log(dbase.AU_PQ.data))];\n"
        "    dn6_core = (dn6_cpi - port_ag.au_cpi_w_food*pifd - port_ag.au_cpi_w_en*pien - port_ag.au_cpi_w_rent*dn6_r)/ag_core_w;\n"
        "    dn6_m = isfinite(dn6_core) & isfinite(dn6_r) & isfinite(pic) & isfinite(Bq) & isfinite(dbase.AU_PI_Q_DW.data);\n"
        "    assert(nnz(dn6_m) > auspac_min_obs(100), 'prices ROW SP.DN6: the CPI core/rent overlay covers only %d quarters', nnz(dn6_m));\n"
        "    dn6_res_core(dn6_m) = dn6_core(dn6_m) - pic(dn6_m);\n"
        "    dn6_res_rent(dn6_m) = dn6_r(dn6_m) - (Bq(dn6_m) + dbase.AU_PI_Q_DW.data(dn6_m));\n"
        "    picore = pic + dn6_res_core;\n"
        "    piau   = port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...\n"
        "           + port_ag.au_cpi_w_rent*(Bq + dbase.AU_PI_Q_DW.data + dn6_res_rent) + ag_core_w*picore;\n"
        "    dbase.AU_PI_AU_CORE = dseries(picore, dbase.dates(1), 'AU_PI_AU_CORE'); dbase.AU_PI_AU = dseries(piau, dbase.dates(1), 'AU_PI_AU');\n"
        "    dn6_i95 = find(dbase.dates == dates('1995Q1'), 1); dn6_s = dn6_res_core(dn6_i95:end); dn6_s = dn6_s(dn6_m(dn6_i95:end));\n"
        "    fprintf('prices ROW SP.DN6: CPI core/rent legs on DATA over %d quarters -- res_AU_PI_AU_CORE 1995Q1+ mean %+.4f sd %.4f (B1: sd 0.441 +/- 0.01); res_AU_PI_AU_RENT mean %+.4f sd %.4f; rents launch %+.3f, core launch %+.3f %%/q\\n', ...\n"
        "        nnz(dn6_m), mean(dn6_s), std(dn6_s), mean(dn6_res_rent(dn6_m)), std(dn6_res_rent(dn6_m)), dn6_r(find(dn6_m, 1, 'last')), picore(find(dn6_m, 1, 'last')));\n"
        "end\n"
        "dbase.res_AU_PI_AU_CORE = dseries(dn6_res_core, dbase.dates(1), 'res_AU_PI_AU_CORE');   % ROW SP.DN6: the data gap ([superseded 2026-10-27] zeros)\n"
        "dbase.AU_PI_AU_RENT     = dseries(Bq + dbase.AU_PI_Q_DW.data + dn6_res_rent, dbase.dates(1), 'AU_PI_AU_RENT');\n"
        "dbase.res_AU_PI_AU_RENT = dseries(dn6_res_rent, dbase.dates(1), 'res_AU_PI_AU_RENT');\n")
# ---------------- prices.m: controls restated ----------------
rep(PM, "ag2 = picore - pic; ag2 = ag2(isfinite(ag2));\n",
        "ag2 = picore - pic - dn6_res_core; ag2 = ag2(isfinite(ag2));   % ROW SP.DN6: AU_PI_AU_CORE = AU_PI_C + res_AU_PI_AU_CORE ([superseded 2026-10-27] picore - pic)\n")
rep(PM, "ag3 = piau - (port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...\n"
        "      + port_ag.au_cpi_w_rent*(Bq + dbase.AU_PI_Q_DW.data) + ag_core_w*picore);\n",
        "ag3 = piau - (port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...\n"
        "      + port_ag.au_cpi_w_rent*dbase.AU_PI_AU_RENT.data + ag_core_w*picore);   % ROW SP.DN6: the rent term is AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT\n"
        "ag3r = dbase.AU_PI_AU_RENT.data - (Bq + dbase.AU_PI_Q_DW.data + dbase.res_AU_PI_AU_RENT.data); ag3r = ag3r(isfinite(ag3r));\n"
        "assert(isempty(ag3r) || max(abs(ag3r)) < 1e-12, 'prices ROW SP.DN6 (AG-C3b): AU_PI_AU_RENT does not satisfy its own identity (max %.3e)', max(abs(ag3r)));\n")
rep(PM, "== 0 && max(abs(dbase.res_AU_PI_AU_CORE.data)) == 0, ...",
        "== 0 && isequal(dbase.res_AU_PI_AU_CORE.data, dn6_res_core) && isequal(dbase.res_AU_PI_AU_RENT.data, dn6_res_rent) && (max(abs(dn6_res_core(~dn6_m))) == 0), ...   % ROW SP.DN6: [superseded 2026-10-27] res_AU_PI_AU_CORE identically zero; now exactly the data gap")
rep(PM, "assert(std_c > 0, 'prices PQ1-G FIRED: res_AU_PQ_C has zero variance — AU_CPI is an identity');\n",
        "% ROW SP.DN6 (R349): with the core leg on CPI data the aggregation identity HOLDS on history by construction, so a zero-variance res_AU_PQ_C is now the design (control SP.DN6-C1 below asserts it is <= 1e-12).\n"
        "assert(std_c > 0 || ~strcmp(getenv('AUSPAC_DN6_CPI'), '0'), 'prices PQ1-G FIRED: res_AU_PQ_C has zero variance — AU_CPI is an identity');\n"
        "% ⭐ CONTROL SP.DN6-C1 (R349, register §1.-1038): res_AU_PQ_C on history is 0 to 1e-12 on every quarter the CPI core/rent overlay covers, and the bridge is not an artefact of the finite mask.\n"
        "if ~strcmp(getenv('AUSPAC_DN6_CPI'), '0')\n"
        "    dn6_c1 = max(abs(resc(dn6_m & fin_c)));\n"
        "    assert(nnz(dn6_m & fin_c) == nnz(dn6_m) && dn6_c1 < 1e-12, 'prices ROW SP.DN6 (C1): res_AU_PQ_C is not zero on history (max %.3e over %d of %d overlay quarters)', dn6_c1, nnz(dn6_m & fin_c), nnz(dn6_m));\n"
        "    fprintf('prices ROW SP.DN6 (C1): res_AU_PQ_C == 0 on history, max |.| %.2e over %d quarters\\n', dn6_c1, nnz(dn6_m));\n"
        "end\n")
rep(PM, "fprintf(fid, '  CONTROL AG-C2 (AU_PI_AU_CORE == AU_PI_C to 1e-12): PASS\\n');\n",
        "fprintf(fid, '  CONTROL AG-C2 (AU_PI_AU_CORE == AU_PI_C + res_AU_PI_AU_CORE to 1e-12; ROW SP.DN6, [superseded 2026-10-27] AU_PI_AU_CORE == AU_PI_C): PASS\\n');\n")
BUILDER = r'''#!/usr/bin/env python3
"""build_cpi_rents_q.py -- ROW SP.DN6 (R349, register 1.-1038): the CPI RENT leg's data. ABS 6401 CPI, ABS:CPI(2.0.0) quarterly series of the complete monthly CPI, weighted average of the eight
capitals (REGION 50), original (TSEST 10): INDEX 30014 'Rents' (expenditure class) and 115522 'Rents' (sub-group); the codes are read from the ABS codelist CL_CPI_INDEX saved with the Tier 0
(evidence/sp_d_t0/raw_abs/abs_cpi_2.0.0_structure.xml), not typed from memory. RAW file only: data/abs_rba/abs_6401_cpi_v2_core_rents_q_raw.csv (SDMX download of 2026-10-27,
https://data.api.abs.gov.au/rest/data/ABS,CPI,2.0.0/1.10001+115522+30014+999902+999903+131197+20001+40055+40081+115524.10+20.50.Q?format=csvfile ; 999902/999903/131197 are not in the quarterly
dataflow). Writes data/abs_cpi_rents_q.csv (date YYYYQn; rents, rents_sub). CONTROLS: C1 the two Rents codes' q/q growth agree to 0.03 %/q (Tier 0: 0.023, rounding); C2 contiguous quarters
1972Q3..; C3 the dataflow's headline (10001) q/q growth agrees with data/abs_cpi_components_q.csv cpi (the series the model panel's AU_PQ is spliced from) to 0.15 %/q (re-referencing rounding; Tier 0 0.137).
Token 'CPI RENTS: DONE'. Run from anywhere."""
import csv, math, pathlib
HERE = pathlib.Path(__file__).resolve().parent
RAW = HERE / 'abs_rba' / 'abs_6401_cpi_v2_core_rents_q_raw.csv'
s = {}
for r in csv.DictReader(open(RAW)):
    if r['REGION'] == '50' and r['TSEST'] == '10' and r['FREQ'] == 'Q' and r['MEASURE'] == '1' and r['OBS_VALUE']:
        y, q = r['TIME_PERIOD'].split('-Q'); s.setdefault(r['INDEX'], {})[(int(y), int(q))] = float(r['OBS_VALUE'])
for c in ('30014', '115522', '10001'): assert c in s, 'CPI index %s missing from the raw file' % c
ks = sorted(s['30014']); idx = [y * 4 + q - 1 for y, q in ks]
assert all(b - a == 1 for a, b in zip(idx, idx[1:])) and set(s['115522']) == set(s['30014']), 'C2: gap in the quarters, or the two Rents codes cover different quarters'
gr = lambda c, i: 100 * math.log(s[c][ks[i]] / s[c][ks[i - 1]])
c1 = max(abs(gr('30014', i) - gr('115522', i)) for i in range(1, len(ks))); assert c1 < 0.03, 'C1: the two Rents codes differ by %.4f %%/q' % c1
comp = {}
for r in csv.DictReader(open(HERE / 'abs_cpi_components_q.csv')): y, q = r['date'].split('Q'); comp[(int(y), int(q))] = float(r['cpi'])
prev = lambda k: (k[0] - (k[1] == 1), (k[1] - 2) % 4 + 1)
d = [abs(100 * math.log(s['10001'][k] / s['10001'][prev(k)]) - 100 * math.log(comp[k] / comp[prev(k)])) for k in sorted(comp) if k in s['10001'] and prev(k) in s['10001'] and prev(k) in comp]
c3 = max(d); assert len(d) > 100 and c3 < 0.15, 'C3: headline growth differs from the components file by %.3f %%/q over %d q' % (c3, len(d))
with open(HERE / 'abs_cpi_rents_q.csv', 'w', newline='') as f:
    w = csv.writer(f); w.writerow(['date', 'rents', 'rents_sub'])
    for k in ks: w.writerow(['%dQ%d' % k, s['30014'][k], s['115522'][k]])
print('CPI RENTS | %dQ%d..%dQ%d (%d q); C1 two Rents codes max growth diff %.4f; C2 contiguous; C3 headline vs components file max %.3f over %d q' % (*ks[0], *ks[-1], len(ks), c1, c3, len(d)))
print('CPI RENTS: DONE')
'''
compile(BUILDER, 'build_cpi_rents_q.py', 'exec')
RAWSRC = HERE / 'evidence' / 'sp_d_t0' / 'raw_abs' / 'abs_cpi_2.0.0_core_rents_q_raw.csv'
assert RAWSRC.exists(), 'apply_SP_DN6: the raw ABS file is missing: %s' % RAWSRC
if DRY:
    print('apply_SP_DN6: DRY -- all anchors found once; %s%s' % (', '.join(sorted(E)), ('; --data would write data/abs_rba/abs_6401_cpi_v2_core_rents_q_raw.csv, data/build_cpi_rents_q.py, data/abs_cpi_rents_q.csv' if DATA else '')))
    sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_DN6: edited', root / rel)
if DATA:
    (data_root / 'abs_rba').mkdir(parents=True, exist_ok=True)
    shutil.copyfile(RAWSRC, data_root / 'abs_rba' / 'abs_6401_cpi_v2_core_rents_q_raw.csv')
    (data_root / 'build_cpi_rents_q.py').write_text(BUILDER, encoding='utf-8')
    print(subprocess.run([sys.executable, str(data_root / 'build_cpi_rents_q.py')], capture_output=True, text=True, check=True).stdout.strip())
else:
    print('apply_SP_DN6: data NOT built (run with --data, or copy the raw file and run data/build_cpi_rents_q.py); prices.m needs data/abs_cpi_rents_q.csv')
