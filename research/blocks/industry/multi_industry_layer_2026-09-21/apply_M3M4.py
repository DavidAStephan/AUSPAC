#!/usr/bin/env python3
"""⚠ SUPERSEDED IN PART, KEPT AS THE RECORD OF THE FIRST DESIGN (register 1.-512). This script put the three leaves and the four-sector gap in
simulation/identities; the build DIED on "Unknown symbol: au_n_q_m" because aggregate() carries into the joint model only the parameters a
CHERRYPICKED equation uses. The four equations were then moved into the supply block by hand (supply.mod, supply.m's cherrypick list and its
cold-build placeholders), and au_nsec's default went 0 -> 1 after the R0 measurements. THE FAITHFUL RECORD OF THE FINAL STATE is
research/blocks/industry/multi_industry_layer_2026-09-21/M1_M4_final.patch (git diff of every tracked file the layer touched) plus the two new files it
lists. Do not re-apply this script to a tree that already carries the layer.
STAGES M3 + M4 (register 1.-512): SECTOR EMPLOYMENT. Production's employment gap is a FOUR-SECTOR composite (au_pac.mod:2196): the market
PAC clone at weight share_n_nm - share_n_nmk - share_n_ag = 0.644, plus three Leontief leaves -- mining (:2446), non-market (:2501), farm (:2516).
The auspac has ONE employment host, read as the aggregate.
  M3 (reporting)   AU_NLEAF_i = n_q_i*(log(AU_Q_i) - AU_ELS_L) [+ a3_nem*(log(AU_IB_M) - AU_KM_L) for mining] + AU_NADJ_i
                   -- the leaf in LEVELS: sector output against effective labour supply, so a productivity or population shock leaves it at 0
                   in the long run (production nets the same labour-supply trend growth by growth). AU_NADJ_i centres it on the launch window.
                   AU_N_i = share_i*exp(AU_NSTAR_L + AU_NLEAF_i); market employment AU_N_MKT is the RESIDUAL of AU_N, so adding-up is exact.
  M4 (behavioural) AU_N_LEVEL_AGG = share_mkt*AU_N_LEVEL + sum_i share_i*AU_NLEAF_i, and the unemployment gap reads
                   (1-au_nsec)*AU_N_LEVEL + au_nsec*AU_N_LEVEL_AGG. ⚖ au_nsec is a VISIBLE SWITCH: 0 = the host alone (byte-for-byte the old
                   response), 1 = production's composite. It ships at 0 here so this build is INERT; its default is decided on measurements.
Applied AFTER apply_M2.py. Dry-run by default; --apply writes."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); I = os.path.join(R, 'auspac/simulation/identities'); E = []
ENDO = ['AU_NLEAF_M','AU_NLEAF_NMK','AU_NLEAF_AG','AU_N_M','AU_N_NMK','AU_N_AG','AU_N_MKT','AU_N_LEVEL_AGG']
EXO = ['AU_NADJ_M','AU_NADJ_NMK','AU_NADJ_AG']
E.append((os.path.join(I, 'endogenous.inc'), "\tAU_SHE_REST;", "\tAU_SHE_REST\n" + "\n".join("\t" + v for v in ENDO) + ";"))
E.append((os.path.join(I, 'exogenous.inc'), "\tAU_PADJ_IMP;", "\tAU_PADJ_IMP\n" + "\n".join("\t" + v for v in EXO) + ";"))
EQ = [
 ("AU_NLEAF_M",   "au_n_q_m*(log(AU_Q_M) - AU_ELS_L) + au_a3_nem*(log(AU_IB_M) - AU_KM_L) + AU_NADJ_M", "STAGE M3 (2026-09-21, register 1.-512): the MINING employment leaf, production :2446 in LEVELS -- sector output against effective labour supply (a productivity or population shock leaves it at 0) + the build-phase leg on the investment-to-capital ratio"),
 ("AU_NLEAF_NMK", "au_n_q_nmk*(log(AU_Q_NMK) - AU_ELS_L) + AU_NADJ_NMK", "the NON-MARKET employment leaf, production :2501"),
 ("AU_NLEAF_AG",  "au_n_q_ag*(log(AU_Q_AG) - AU_ELS_L) + AU_NADJ_AG", "the FARM employment leaf, production :2516"),
 ("AU_N_M",   "au_share_n_m*exp(AU_NSTAR_L + AU_NLEAF_M)", "sector employment LEVELS (millions, AU_N's units): the sector's share of trend employment, moved by its leaf"),
 ("AU_N_NMK", "au_share_n_nmk*exp(AU_NSTAR_L + AU_NLEAF_NMK)", ""),
 ("AU_N_AG",  "au_share_n_ag*exp(AU_NSTAR_L + AU_NLEAF_AG)", ""),
 ("AU_N_MKT", "AU_N - AU_N_M - AU_N_NMK - AU_N_AG", "MARKET employment is the RESIDUAL of the aggregate the auspac's one host determines: adding-up is exact"),
 ("AU_N_LEVEL_AGG", "au_share_n_mkt*AU_N_LEVEL + au_share_n_nmk*AU_NLEAF_NMK + au_share_n_m*AU_NLEAF_M + au_share_n_ag*AU_NLEAF_AG", "STAGE M4: production's FOUR-SECTOR employment gap (:2196) -- the host's gap at the market weight + the three leaves. Read by AU_U_GAP through the switch au_nsec"),
]
txt = "".join("\n[name='%s', type='longrun']\n%s = %s;%s\n" % (n, n, r, ("   // " + c) if c else "") for n, r, c in EQ)
pm = os.path.join(I, 'model.inc'); s0 = open(pm).read(); anchor = "AU_SHE_REST = 1 - AU_SHE_C"
i = s0.index(anchor); j = s0.index("\n", i)
E.append((pm, s0[i:j + 1], s0[i:j + 1] + txt))
# ---- supply block: nine parameters, one varexo, the switch in AU_U_GAP
sm = os.path.join(R, 'auspac/blocks/supply.mod'); sj = os.path.join(R, 'auspac/blocks/supply.m')
E.append((sm, "// M6 STAGE 8b TRANCHE 1 -- READ from production's kappa_qh by supply.m\nau_kappa_qh\n",
 "// M6 STAGE 8b TRANCHE 1 -- READ from production's kappa_qh by supply.m\nau_kappa_qh\n// STAGES M3/M4 (register 1.-512): production's four-sector employment composite. All READ by supply.m; au_nsec is the VISIBLE SWITCH.\nau_share_n_m au_share_n_nmk au_share_n_ag au_share_n_mkt au_n_q_m au_n_q_nmk au_n_q_ag au_a3_nem au_nsec\n"))
E.append((sm, "au_kappa_qh = 0.95;   // placeholder; supply.m READS production's kappa_qh\n",
 "au_kappa_qh = 0.95;   // placeholder; supply.m READS production's kappa_qh\nau_share_n_m = 0.02; au_share_n_nmk = 0.31; au_share_n_ag = 0.026; au_share_n_mkt = 0.644; au_n_q_m = 0.2414; au_n_q_nmk = 0.2538; au_n_q_ag = 0.25; au_a3_nem = 0.1762;   // placeholders; supply.m READS and asserts every one\nau_nsec = 0;   // STAGE M4 SWITCH: 0 = the unemployment gap reads the ONE host's gap (the pre-M4 model, exactly); 1 = production's four-sector composite AU_N_LEVEL_AGG\n"))
E.append((sm, "varexo\nAU_QM_TREND   //", "varexo\nAU_N_LEVEL_AGG   // STAGE M4: the four-sector employment gap (identities), foreign read\nAU_QM_TREND   //"))
E.append((sm, "  AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ) + res_AU_U_GAP;",
 "  // STAGE M4 (register 1.-512): the employment gap inside the unemployment gap is the host's alone (au_nsec = 0) or production's four-sector\n  // composite (au_nsec = 1). At 0 this line is algebraically the old one.\n  AU_U_GAP = 100*( -((1 - au_nsec)*AU_N_LEVEL + au_nsec*AU_N_LEVEL_AGG) + au_phi_lfp*AU_LFP_GAP ) + res_AU_U_GAP;"))
E.append((sj, "set_param_value('au_kappa_qh', pprod('kappa_qh'));\n",
 """set_param_value('au_kappa_qh', pprod('kappa_qh'));
% STAGES M3/M4 (register 1.-512): production's sector employment constants, READ and asserted. au_share_n_mkt is production's own market weight
% share_n_nm - share_n_nmk - share_n_ag (au_pac.mod:2196). au_nsec is NOT read from anywhere: it is the auspac's visible switch and keeps its .mod value.
m34 = struct('au_share_n_m', pprod('share_n_m'), 'au_share_n_nmk', pprod('share_n_nmk'), 'au_share_n_ag', pprod('share_n_ag'), ...
             'au_share_n_mkt', pprod('share_n_nm') - pprod('share_n_nmk') - pprod('share_n_ag'), ...
             'au_n_q_m', pprod('n_q_m'), 'au_n_q_nmk', pprod('n_q_nmk'), 'au_n_q_ag', pprod('n_q_ag'), 'au_a3_nem', pprod('a3_nem'));
for fn34 = fieldnames(m34)'
    assert(abs(pval(fn34{1}) - m34.(fn34{1})) <= 1e-3*max(abs(m34.(fn34{1})), eps), 'supply M3/M4: the .mod placeholder %s = %.10g is not production''s %.10g -- a typo', fn34{1}, pval(fn34{1}), m34.(fn34{1}));
    set_param_value(fn34{1}, m34.(fn34{1}));
end
assert(abs(m34.au_share_n_mkt + m34.au_share_n_nmk + m34.au_share_n_m + m34.au_share_n_ag - 1) < 1e-12, 'supply M3/M4: production''s four employment weights no longer sum to 1');
"""))
E.append((sj, "fprintf(fid, '  %-24s = %+.10f   (production kappa_qh, au_pac.mod -- the dwelling-services\\n', 'au_kappa_qh', pval('au_kappa_qh'));\n",
 """fprintf(fid, '  %-24s = %+.10f   (production kappa_qh, au_pac.mod -- the dwelling-services\\n', 'au_kappa_qh', pval('au_kappa_qh'));
for r34 = {'au_share_n_m','share_n_m'; 'au_share_n_nmk','share_n_nmk'; 'au_share_n_ag','share_n_ag'; 'au_share_n_mkt','share_n_nm - share_n_nmk - share_n_ag'; 'au_n_q_m','n_q_m'; 'au_n_q_nmk','n_q_nmk'; 'au_n_q_ag','n_q_ag'; 'au_a3_nem','a3_nem'}'
    fprintf(fid, '  %-24s = %+.10f   <- production %s   (PORTED, STAGES M3/M4: the four-sector employment composite, au_pac.mod:2196/2446/2501/2516)\\n', r34{1}, pval(r34{1}), r34{2});
end
fprintf(fid, '  %-24s = %+.10f   (IMPOSED, STAGE M4: the auspac''s VISIBLE SWITCH -- 0 = the host''s gap alone, 1 = production''s four-sector composite)\\n', 'au_nsec', pval('au_nsec'));
"""))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:70])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))
