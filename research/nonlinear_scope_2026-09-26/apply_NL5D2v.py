#!/usr/bin/env python3
"""apply_NL5D2v.py -- ROW NL5-D2v: the fiscal spending legs of AU_B_G in VOLUMES (specs/SPEC_NL5-D.md,
the R104 section at the END, which overrides the D2 §1 text). AU_B_G's two nominal spending legs
(-w_gc*(dln G - g) - w_gi*(dln IG - g)) are replaced by the EXACT volume-share level
-au_she_gx0*((AU_G+AU_IG)/AU_YER/au_rs0 - 1): the REAL (chain-volume) spending share, launch-zero
at au_rs0 = (AU_G+AU_IG)/AU_YER at e7t1, scaled by au_she_gx0 (the LAUNCH NOMINAL spending share) --
R104's option (a), "D2 in volumes at launch relative prices". The nominal relative-price cost of
spending stays a DISCLOSED OMISSION (R104). NOTHING ELSE IN AU_B_G MOVES. D1/D3 (debt dilution,
resource revenue) are NOT built here -- they wait on R105's PORT relabel (SPEC_NL5-D.md, tail).
The pre-fiscal layer pass (SPEC_NL5-D.md, "Pilot") also moves from D2 to D1 under R104's
consequence note, because D2v reads only AU_G, AU_IG, AU_YER -- all already in dbase history --
so it is NOT built by this script either.

au_rs0 is the real launch volume share, read directly from AU_G/AU_IG/AU_YER at e7t1 (already in
E). au_she_gx0 is the LAUNCH NOMINAL spending share (AU_EN_G+AU_EN_IG)/AU_YEN at e7t1 -- the same
scalar build_sector_layer.m reports as AU_SHE_G(e7t1)+AU_SHE_IG(e7t1). It is NOT read from dbase:
build_sector_layer.m writes AU_SHE_G/AU_SHE_IG/AU_YEN, but run_pilot.m runs that file AFTER fiscal
(step 6z; fiscal is 7g, the LAST §4 block) on a dbase_updated.mat rebuilt COLD every pilot
(consumption.m:45/:1263), so those series do not exist when fiscal.m runs. fiscal.m instead
DUPLICATES build_sector_layer.m's own STAGE M2 nominal identity (:50-99 there), evaluated at ONE
index (e7t1) rather than as a full series, from inputs that DO exist by fiscal time: prices.mod's
price LEVELS (built at PILOT step 7c, before fiscal at 7g: AU_P_C_L, AU_P_IB_L, AU_P_IH_L,
AU_P_QG_L, AU_P_X_L, AU_P_M_L, AU_P_STAR_L) and the raw ABS panel data/sector_va_panel.csv, read
directly exactly as ROW NL2-A3's supply.m already reads it for the same build-order reason. The
duplicate is LOCKED to build_sector_layer's own (AU_SHE_G+AU_SHE_IG)(e7t1) by a new CONTROL C-SHE
there (build_sector_layer runs LAST, so it is the one file that can see both numbers), to < 1e-10 --
build_sector_layer recomputes fiscal's OWN e7t1 index independently (same e7in list, same lag
rule, SPEC_NL5-D.md C2) since it has no access to fiscal.m's workspace.

RE-ANCHORED ON HEAD (NL2-A3 was REVERTED, register 1.-628): the varexo-list anchor below matches HEAD's (was A3's edited)
text (fiscal.mod's AU_Q_NMK_DEM_L comment), and none of this row's other anchors fall inside any
text A3 touches (checked against apply_NL2A3.py's own anchor list).
Usage: python3 apply_NL5D2v.py [--root <dd_twin dir>]"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL5-D2v'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_NL5D2v: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_NL5D2v: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_NL5D2v: edited {rel} ({len(pairs)} anchors)')

# ---- E1-E3 dd_twin/blocks/fiscal.mod: varexo foreign read, declared normalisations, AU_B_G spending legs ----------------------------
edit('blocks/fiscal.mod', [
    ("AU_Q_NMK_DEM_L         // supply.mod:723, production's ln_Q_nmk_dem (au_pac.mod:3185)\n;\n",
     "AU_Q_NMK_DEM_L         // supply.mod:723, production's ln_Q_nmk_dem (au_pac.mod:3185)\n"
     "AU_YER                 // " + SENT + " (R104): real GDP, foreign read -- built by data/build_dbase.m, already in dbase at fiscal.m time (unlike AU_YEN)\n;\n",
     1, 'AU_YER foreign read (varexo list)'),
    ("au_kappa_fw au_kappa_nfa\nau_prop_launch\n;\n",
     "au_kappa_fw au_kappa_nfa\nau_prop_launch\n"
     "au_she_gx0 au_rs0   // " + SENT + " (R104): declared normalisations for D2 built IN VOLUMES at launch relative prices, set by fiscal.m\n;\n",
     1, 'au_she_gx0/au_rs0 parameter declaration'),
    ("au_prop_launch = 0;   // ROW IG7c2 (register 1.-575): placeholder, set by fiscal.m to the launch value (re-centring). rho_prop, alpha_prop_y/ph/i/com RETIRED\n",
     "au_prop_launch = 0;   // ROW IG7c2 (register 1.-575): placeholder, set by fiscal.m to the launch value (re-centring). rho_prop, alpha_prop_y/ph/i/com RETIRED\n"
     "au_she_gx0 = 0;   // " + SENT + " (R104): DECLARED NORMALISATION placeholder (launch NOMINAL spending share (AU_EN_G+AU_EN_IG)/AU_YEN at e7t1), set by fiscal.m; DERIVED, never typed\n"
     "au_rs0 = 0;   // " + SENT + " (R104): DECLARED NORMALISATION placeholder (launch REAL volume share (AU_G+AU_IG)/AU_YER at e7t1), set by fiscal.m; DERIVED, never typed\n",
     1, 'au_she_gx0/au_rs0 placeholder'),
    ("  AU_B_G = - au_w_gc*(diff(log(AU_G)) - AU_G_QNM/100)\n"
     "           - au_w_gi*(diff(log(AU_IG)) - AU_G_QNM/100)\n",
     "  // " + SENT + " (R104, \"D2 in VOLUMES at launch relative prices\"): the two nominal-growth spending legs\n"
     "  // above [superseded: - au_w_gc*(diff(log(AU_G)) - AU_G_QNM/100) - au_w_gi*(diff(log(AU_IG)) - AU_G_QNM/100)]\n"
     "  // are replaced by the EXACT volume-share level, launch-zero at au_rs0. AU_G_QNM's spending-leg read is\n"
     "  // dropped (it is still read below at [S9]/[S10] and by AU_QN_G_L -- Check X S2 stays 0). The NOMINAL\n"
     "  // relative-price cost of government spending (the G-vs-IG deflator drifting from AU_YER's own deflator)\n"
     "  // stays a DISCLOSED OMISSION (R104): au_she_gx0 fixes the launch SCALE at the nominal share, but the\n"
     "  // running term tracks the REAL volume ratio only.\n"
     "  AU_B_G = - au_she_gx0*((AU_G + AU_IG)/AU_YER/au_rs0 - 1)\n",
     1, 'AU_B_G spending legs'),
])

# ---- E4-E7 dd_twin/blocks/fiscal.m: E.AU_YER load, au_rs0/au_she_gx0 derivation, SCC loop spending legs, report tag ------------------
D2V_BLOCK = """% ⭐⭐⭐ """ + SENT + """ (R104, "D2 in VOLUMES at launch relative prices"): au_rs0 (the REAL launch
% volume share) and au_she_gx0 (the LAUNCH NOMINAL spending share, used only as the coefficient's
% SCALE) -- both DERIVED here, never typed.
assert(all(isfinite(E.AU_YER(e7t0:e7t1))), 'fiscal """ + SENT + """: AU_YER is not finite over the fiscal window');
au_rs0 = (E.AU_G(e7t1) + E.AU_IG(e7t1)) / E.AU_YER(e7t1);
set_param_value('au_rs0', au_rs0);
assert(abs(pval('au_rs0') - au_rs0) < 1e-12, 'fiscal """ + SENT + """: au_rs0 did not land');
% au_she_gx0 = (AU_EN_G+AU_EN_IG)/AU_YEN at e7t1 -- the NOMINAL launch share build_sector_layer.m
% reports as AU_SHE_G(e7t1)+AU_SHE_IG(e7t1). NOT read from dbase: build_sector_layer runs AFTER
% fiscal (run_pilot.m step 6z) on a dbase rebuilt COLD every pilot, so AU_SHE_G/AU_SHE_IG/AU_YEN do
% not exist yet. DUPLICATED here from build_sector_layer.m's own STAGE M2 nominal identity
% (:50-99), evaluated at ONE index (e7t1) rather than the whole series, from inputs that DO exist
% by fiscal time: prices.mod's price LEVELS (step 7c, before fiscal at 7g) and the raw ABS panel
% (data/sector_va_panel.csv, ROW NL2-A3's own precedent for reading it directly here). LOCKED
% against build_sector_layer's own (AU_SHE_G+AU_SHE_IG)(e7t1) by CONTROL C-SHE there (this file
% cannot see it -- it runs first).
if isempty(which('get_series')), addpath(fullfile('..', '..', 'data')); end
d2v_P  = readtable(fullfile('..', '..', 'data', 'sector_va_panel.csv'), 'TextType', 'string');
d2v_pd = datetime(d2v_P.date, 'InputFormat', 'yyyy-MM-dd');
d2v_dq = strings(nT, 1); for d2v_i = 1:nT, d2v_dq(d2v_i) = string(strtrim(char(dbase.dates(d2v_i)))); end
d2v_gp = abs(d2v_P.q_gdp - d2v_P.q_gva - d2v_P.q_tls - d2v_P.q_sd) ./ d2v_P.q_gdp;
d2v_best = Inf; d2v_ry = NaN;
for d2v_y = 2015:year(d2v_pd(end))
    d2v_w = (d2v_pd >= datetime(d2v_y-1, 7, 1)) & (d2v_pd <= datetime(d2v_y, 6, 30));
    if sum(d2v_w) == 4 && all(isfinite(d2v_gp(d2v_w))) && mean(d2v_gp(d2v_w)) < d2v_best, d2v_best = mean(d2v_gp(d2v_w)); d2v_ry = d2v_y; end
end
assert(isfinite(d2v_ry), 'fiscal """ + SENT + """: no complete July-June reference year found in the panel');
d2v_wf   = (d2v_pd >= datetime(d2v_ry-1, 7, 1)) & (d2v_pd <= datetime(d2v_ry, 6, 30));
d2v_refq = string(year(d2v_pd(d2v_wf))) + "Q" + string(quarter(d2v_pd(d2v_wf)));
d2v_rw   = ismember(d2v_dq, d2v_refq);
assert(sum(d2v_rw) == 4, 'fiscal """ + SENT + """: the reference year is not inside dbase');
d2v_star = dbase.AU_P_STAR_L.data;
d2v_PL = struct('C', dbase.AU_P_C_L.data + d2v_star, 'IB', dbase.AU_P_IB_L.data + d2v_star, ...
                 'IH', dbase.AU_P_IH_L.data + d2v_star, 'NMK', dbase.AU_P_QG_L.data + d2v_star, ...
                 'X', dbase.AU_P_X_L.data + d2v_star, 'IMP', dbase.AU_P_M_L.data + d2v_star);
d2v_fn = fieldnames(d2v_PL); d2v_PA = struct();
for d2v_k = 1:numel(d2v_fn)
    d2v_m = mean(d2v_PL.(d2v_fn{d2v_k})(d2v_rw));
    assert(isfinite(d2v_m), 'fiscal """ + SENT + """: price level %s not finite over the reference year', d2v_fn{d2v_k});
    d2v_PA.(d2v_fn{d2v_k}) = -d2v_m;
end
% AU_PADJ_C is TIME-VARYING in build_sector_layer (ROW IG7a-D, the ABS HFCE IPD A2303940R), not
% the reference-year mean above -- reproduced here at e7t1 ONLY, with the same boundary-carry rule.
[d2v_hd, d2v_hv] = get_series('A2303940R'); d2v_hk = year(d2v_hd)*4 + quarter(d2v_hd) - 1;
d2v_dk = zeros(nT, 1); for d2v_i = 1:nT, d2v_dk(d2v_i) = str2double(extractBefore(d2v_dq(d2v_i), 'Q'))*4 + str2double(extractAfter(d2v_dq(d2v_i), 'Q')) - 1; end
d2v_ipd = nan(nT, 1); [d2v_tf, d2v_lo] = ismember(d2v_dk, d2v_hk); d2v_ipd(d2v_tf) = d2v_hv(d2v_lo(d2v_tf));
d2v_paC = 100*log(d2v_ipd/100) - d2v_PL.C;
d2v_f1 = find(isfinite(d2v_paC), 1); d2v_f2 = find(isfinite(d2v_paC), 1, 'last');
assert(~isempty(d2v_f1) && d2v_f2 - d2v_f1 > 100, 'fiscal """ + SENT + """: the HFCE IPD and the consumption price overlap in too few quarters');
if e7t1 < d2v_f1, d2v_paC_t1 = d2v_paC(d2v_f1); elseif e7t1 > d2v_f2, d2v_paC_t1 = d2v_paC(d2v_f2); else, d2v_paC_t1 = d2v_paC(e7t1); end
d2v_px = @(f, pa) exp((d2v_PL.(f)(e7t1) + pa)/100);
d2v_enC  = dbase.AU_HH_COR.data(e7t1) * d2v_px('C', d2v_paC_t1);
d2v_enIB = dbase.AU_IB.data(e7t1)     * d2v_px('IB', d2v_PA.IB);
d2v_enIH = dbase.AU_IH.data(e7t1)     * d2v_px('IH', d2v_PA.IH);
d2v_enG  = dbase.AU_G.data(e7t1)      * d2v_px('NMK', d2v_PA.NMK);
d2v_enIG = dbase.AU_IG.data(e7t1)     * d2v_px('NMK', d2v_PA.NMK);
d2v_enX  = dbase.AU_X.data(e7t1)      * d2v_px('X', d2v_PA.X);
d2v_enM  = dbase.AU_M.data(e7t1)      * d2v_px('IMP', d2v_PA.IMP);
d2v_idn  = d2v_enC + d2v_enIB + d2v_enIH + d2v_enG + d2v_enIG + d2v_enX - d2v_enM;
d2v_idr  = dbase.AU_HH_COR.data(e7t1) + dbase.AU_IB.data(e7t1) + dbase.AU_IH.data(e7t1) ...
         + dbase.AU_G.data(e7t1) + dbase.AU_IG.data(e7t1) + dbase.AU_X.data(e7t1) - dbase.AU_M.data(e7t1);
d2v_yen  = d2v_idn * dbase.AU_YER.data(e7t1) / d2v_idr;
au_she_gx0 = (d2v_enG + d2v_enIG) / d2v_yen;
set_param_value('au_she_gx0', au_she_gx0);
assert(abs(pval('au_she_gx0') - au_she_gx0) < 1e-12, 'fiscal """ + SENT + """: au_she_gx0 did not land');
% CONTROL C-SHE: both launch shares plausible for AU government spending (~0.20-0.24 of GDP)
assert(au_she_gx0 > 0.15 && au_she_gx0 < 0.40, 'fiscal """ + SENT + """ (C-SHE): au_she_gx0 %.6f outside (0.15,0.40)', au_she_gx0);
assert(au_rs0 > 0.15 && au_rs0 < 0.40, 'fiscal """ + SENT + """ (C-SHE): au_rs0 %.6f outside (0.15,0.40)', au_rs0);
fprintf('fiscal """ + SENT + """ (C-SHE): au_she_gx0 = %.6f (nominal launch share), au_rs0 = %.6f (real launch share), diff %.4f\\n', au_she_gx0, au_rs0, au_she_gx0-au_rs0);
% CONTROL C4 (D2v): the spending leg is 0 at e7t1 EXACTLY, by construction (RS(e7t1) = au_rs0)
c4_spend_t1 = - pval('au_she_gx0')*((E.AU_G(e7t1) + E.AU_IG(e7t1))/E.AU_YER(e7t1)/pval('au_rs0') - 1);
assert(abs(c4_spend_t1) < 1e-12, 'fiscal """ + SENT + """ (C4): spending leg at e7t1 is %.3e, not 0', c4_spend_t1);
"""
edit('blocks/fiscal.m', [
    ("E.AU_DLN_C = dbase.AU_DLN_C.data;\n",
     "E.AU_DLN_C = dbase.AU_DLN_C.data;\n"
     "E.AU_YER = dbase.AU_YER.data;   % " + SENT + " (R104): loaded AFTER e7ok, on the AU_DLN_C precedent -- AU_YER is not one of e7in's window-defining series\n",
     1, 'E.AU_YER load'),
    ("assert(~isempty(e7t0) && e7t1 > e7t0 + 8, 'fiscal STEP E: no usable window for the accounts');\n",
     "assert(~isempty(e7t0) && e7t1 > e7t0 + 8, 'fiscal STEP E: no usable window for the accounts');\n" + D2V_BLOCK,
     1, 'au_rs0/au_she_gx0 derivation block'),
    ("    X = - pval('au_w_gc')*(dlnG  - gg) ...   % STEP G4: x100 removed, see fiscal.mod [S7]\n"
     "        - pval('au_w_gi')*(dlnIG - gg) ...\n",
     "    X = - pval('au_she_gx0')*((E.AU_G(t) + E.AU_IG(t))/E.AU_YER(t)/pval('au_rs0') - 1) ...   % "
     + SENT + " (R104): exact volume-share level, launch-zero at au_rs0 (nominal relative-price cost DISCLOSED OMISSION)\n",
     1, 'SCC loop spending legs'),
    ("fprintf(fid, '  %-24s = %+.16g   <- the launch value of log(AU_PROP_HR) - (NSTAR + PROD_LAB), a re-centring\\n', 'au_prop_launch', pval('au_prop_launch'));   % ROW IG7c2 (register 1.-575)\n",
     "fprintf(fid, '  %-24s = %+.16g   <- the launch value of log(AU_PROP_HR) - (NSTAR + PROD_LAB), a re-centring\\n', 'au_prop_launch', pval('au_prop_launch'));   % ROW IG7c2 (register 1.-575)\n"
     "fprintf(fid, '  %-24s = %+.16g   <- DERIVED, " + SENT + " (R104): the launch NOMINAL spending share (AU_EN_G+AU_EN_IG)/AU_YEN\\n', 'au_she_gx0', pval('au_she_gx0'));\n"
     "fprintf(fid, '    at e7t1, duplicating build_sector_layer.m''s STAGE M2 nominal identity at one index (fiscal runs before that\\n');\n"
     "fprintf(fid, '    file); LOCKED there by CONTROL C-SHE. Check V.\\n');\n"
     "fprintf(fid, '  %-24s = %+.16g   <- DERIVED, " + SENT + " (R104): the launch REAL volume share (AU_G+AU_IG)/AU_YER at e7t1\\n', 'au_rs0', pval('au_rs0'));\n",
     1, 'report tag beside au_prop_launch'),
])

# ---- E8: dd_twin/data/build_sector_layer.m: CONTROL C-SHE, the lockstep against fiscal.m's au_she_gx0 ----------------------------------
edit('data/build_sector_layer.m', [
    ("for k = 1:7, dbase.(she{k}) = dseries(SHE(:, k), d0, she{k}); end\n",
     "for k = 1:7, dbase.(she{k}) = dseries(SHE(:, k), d0, she{k}); end\n"
     "% ⭐⭐ CONTROL C-SHE (" + SENT + ", R104): fiscal.m's au_she_gx0 is a launch-time DERIVATION duplicating\n"
     "% THIS file's own STAGE M2 nominal identity (fiscal runs BEFORE this file, so it cannot read AU_SHE_G/AU_SHE_IG\n"
     "% directly). Recompute fiscal's OWN e7t1 here from the SAME e7in list and lag rule (SPEC_NL5-D.md C2) -- this\n"
     "% file has no access to fiscal.m's workspace -- and assert the two independent computations agree to 1e-10.\n"
     "c_she_ein = {'AU_I10Y_GAP','AU_Y_GAP','AU_TAU_GST_GAP','AU_TAU_PAYG_GAP','AU_PCOM_L','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG'};\n"
     "c_she_ok = true(n, 1);\n"
     "for c_she_k = 1:numel(c_she_ein), c_she_ok = c_she_ok & isfinite(g(c_she_ein{c_she_k})); end\n"
     "c_she_ok(2:end) = c_she_ok(2:end) & c_she_ok(1:end-1); c_she_ok(1) = false;\n"
     "c_she_t1 = find(c_she_ok, 1, 'last');\n"
     "assert(~isempty(c_she_t1), 'build_sector_layer C-SHE: no finite fiscal window recomputed');\n"
     "c_she_fis = regexp(fileread(fullfile(root, 'simulation', 'estimation', 'fiscal', 'parameter-values.inc')), 'au_she_gx0 = ([-+0-9.eE]+);', 'tokens', 'once');\n"
     "assert(~isempty(c_she_fis), 'build_sector_layer C-SHE: au_she_gx0 not found in the fiscal block''s parameter-values.inc');\n"
     "c_she_val = str2double(c_she_fis{1});\n"
     "c_she_id = dbase.AU_SHE_G.data(c_she_t1) + dbase.AU_SHE_IG.data(c_she_t1);\n"
     "assert(abs(c_she_val - c_she_id) < 1e-10, ...\n"
     "    'build_sector_layer C-SHE (" + SENT + "): fiscal.m''s au_she_gx0 (%.12f) does not equal (AU_SHE_G+AU_SHE_IG) at its own e7t1 (%s, %.12f)', ...\n"
     "    c_she_val, char(dbase.dates(c_she_t1)), c_she_id);\n"
     "fprintf('build_sector_layer C-SHE (" + SENT + "): au_she_gx0 %.12f == SHE_G+SHE_IG(%s) %.12f (diff %.3e)\\n', c_she_val, char(dbase.dates(c_she_t1)), c_she_id, abs(c_she_val-c_she_id));\n",
     1, 'C-SHE lockstep control'),
])

print('apply_NL5D2v: done')
print('apply_NL5D2v: NOT BUILT HERE (R104 consequence note): D1 (debt dilution, the pre-fiscal layer')
print('  pass) and D3 (resource revenue) -- both wait on R105''s PORT relabel. Row order: D2v -> mini ->')
print('  D1 (with the layer pass) -> mini -> D3 -> mini -> the NL5 battery.')
