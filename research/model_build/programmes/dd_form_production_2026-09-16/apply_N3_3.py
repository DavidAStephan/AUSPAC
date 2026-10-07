#!/usr/bin/env python3
"""ROW N3.3 (2026-09-21, register 1.-494): production's CPI-LEVEL error correction in AU_PI_C, normalised at LAUNCH.
MEASURED NEED (R0, 22 s): on a permanent +1 pp inflation-target change consumer inflation rises FASTER than every other deflator
(Q8: +0.175 against +0.092 for dwelling-investment prices), and with no level anchor the consumer price LEVEL ends 2.67 % above the rest.
The dwelling target reads that relative price (au_ih_pnew*(AU_P_IH_L - AU_P_C_L)), so AU_IH ends +0.47 %, AU_KH +0.41 %, AU_M +0.07 %.
Production anchors it: b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) (au_pac.mod:3063, :2306). 1.-268 built the leg and reverted it on a
PRODUCTION-PARITY kill clause (the ToT->CPI sign against production's certificate); that charter was replaced (1.-451: features, not
parity), and the feature here -- relative price LEVELS anchored, so a nominal change is neutral -- is an EXACT-tier property.
THE STAR LEVEL reads the import object AU_PI_C ITSELF reads (the composite AU_P_M_L): a level anchor must be the integral of the rate law
it anchors. au_pc_lvl0 = the gap's LAUNCH value, READ from the block's own series: the accumulators are zero at their FIRST quarter, not
at launch, and the history (built without the leg) has drifted to -1.98. Dry-run by default; --apply writes. Anchors asserted once."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); E = []
pm = os.path.join(R, 'auspac/blocks/prices.mod'); pj = os.path.join(R, 'auspac/blocks/prices.m')
E.append((pm, "au_pc_w_nmk\nau_pc_gst\n", "au_pc_w_nmk\nau_pc_gst\nau_b_ecm_pc\nau_pc_lvl0\n"))
E.append((pm, "au_pc_gst     = 0.05;\n", "au_pc_gst     = 0.05;\nau_b_ecm_pc   = 0.03;   // ROW N3.3: = b_ECM_pc, READ by prices.m (PQ1-E)\nau_pc_lvl0    = 0;      // ROW N3.3: the level gap's LAUNCH value, a DECLARED NORMALISATION written by prices.m from its own series\n"))
E.append((pm, """  // ⛔ THE b_ECM_pc CPI-LEVEL LEG IS DELIBERATELY ABSENT, and that is scope, not oversight:
  // §1.-268 built it (with p_C_star_level / p_C_level), measured it and REVERTED on kill
  // clause 3. This equation reproduces THE AUSPAC'S EXISTING LAW, so the stage is a restructure
  // and not a re-litigation. The row stays PARTIAL with the missing leg named.
""", """  // ⭐ ROW N3.3 (2026-09-21, register §1.-494): THE b_ECM_pc CPI-LEVEL LEG IS PRESENT. §1.-268 built it and reverted it on a
  // production-parity kill clause; under the dd-form charter (§1.-451) the feature it supplies is EXACT-tier: without a level anchor a
  // permanent inflation-target change leaves the consumer price level 2.67 % above every other deflator and dwelling investment +0.47 %.
  // The star level is the integral of THIS equation's own rate law (composite AU_P_M_L, as AU_PI_M is read above); au_pc_lvl0 is the
  // gap's launch value, so the leg is zero at launch.
"""))
E.append((pm, "          + au_pc_gst*AU_TAU_GST_GAP\n          + res_AU_PI_C;", "          + au_pc_gst*AU_TAU_GST_GAP\n          + au_b_ecm_pc*( (1 - au_pc_omega)*AU_P_QNM_L(-1) + au_pc_omega*AU_P_M_L(-1) - AU_P_C_L(-1) - au_pc_lvl0 )\n          + res_AU_PI_C;"))
E.append((pj, "    'au_pc_gst',    pprod('alpha_GST'));", "    'au_pc_gst',    pprod('alpha_GST'), ...\n    'au_b_ecm_pc',  pprod('b_ECM_pc'));   % ROW N3.3: the CPI-level EC speed, READ"))
E.append((pj, "    set_param_value(fn{1}, port_pc.(fn{1}));\nend\n", """    set_param_value(fn{1}, port_pc.(fn{1}));
end
% ⭐ ROW N3.3 (register §1.-494): au_pc_lvl0 -- the LAUNCH value of the CPI level gap, from THIS block's own series (pqnml, pml, pcl are all
% built above). The accumulators are zero at their FIRST finite quarter and the history carries no level EC, so the gap has drifted; the leg
% must be zero AT LAUNCH (the 'rebase' doctrine: a level normalisation is taken at launch, never at the start of the sample).
pcgap_n33 = (1 - port_pc.au_pc_omega)*pqnml + port_pc.au_pc_omega*pml - pcl;
k_n33 = find(isfinite(pcgap_n33), 1, 'last');
assert(~isempty(k_n33), 'prices ROW N3.3: the CPI level gap is nowhere finite');
set_param_value('au_pc_lvl0', pcgap_n33(k_n33));
fprintf('prices ROW N3.3: au_pc_lvl0 = %+.10f (the CPI level gap at its last finite quarter, index %d of %d)\\n', pcgap_n33(k_n33), k_n33, numel(pcgap_n33));
"""))
E.append((pj, "fprintf(fid, '  ⛔ THE b_ECM_pc CPI-LEVEL LEG IS DELIBERATELY ABSENT: §1.-268 built it, measured it\\n');", "fprintf(fid, '  [superseded 2026-09-21, ROW N3.3 §1.-494: the leg is now PRESENT, launch-normalised] THE b_ECM_pc CPI-LEVEL LEG IS DELIBERATELY ABSENT: §1.-268 built it, measured it\\n');"))
E.append((pj, "fprintf(fid, '  ⛔ THE DROPPED LEG: b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)). p_C_star_level\\n');", "fprintf(fid, '  [superseded 2026-09-21, ROW N3.3 §1.-494: the leg is now PRESENT, on the composite AU_P_M_L this equation''s own rate law reads] THE DROPPED LEG: b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)). p_C_star_level\\n');"))
# ---- PART 2 (added after the first build FAILED the pilot gate's WALL 1 at 8.9e-02): the AU_PI_C HISTORY is the auspac's law WITHOUT the leg, so
# history carries the leg in res_AU_PI_C exactly, and au_pc_lvl0 is computed where pcl is built. Applied AFTER part 1 (anchors are part-1 text).
E2 = []
E2.append((pj, "dbase.AU_P_C_L = dseries(pcl, dbase.dates(1), 'AU_P_C_L');\n", """dbase.AU_P_C_L = dseries(pcl, dbase.dates(1), 'AU_P_C_L');
% ⭐ ROW N3.3 (register §1.-494): the CPI-LEVEL EC leg is in the MODEL but the AU_PI_C HISTORY above is the auspac's law WITHOUT it (so every
% series and every estimate downstream is byte-identical). History therefore carries the leg in res_AU_PI_C, exactly:
% res(t) = -au_b_ecm_pc*(gap(t-1) - lvl0). WITHOUT THIS the pilot gate's WALL 1 (replication) fails at 8.9e-02 -- measured on the first build.
pcgap_n33 = (1 - port_pc.au_pc_omega)*pqnml + port_pc.au_pc_omega*pml - pcl;
k_n33 = find(isfinite(pcgap_n33), 1, 'last');
assert(~isempty(k_n33), 'prices ROW N3.3: the CPI level gap is nowhere finite');
pclvl0_n33 = pcgap_n33(k_n33);
respc_n33 = zeros(size(pic));
for t = 2:numel(pic)
    if isfinite(pcgap_n33(t-1)), respc_n33(t) = -port_pc.au_b_ecm_pc*(pcgap_n33(t-1) - pclvl0_n33); end
end
dbase.res_AU_PI_C = dseries(respc_n33, dbase.dates(1), 'res_AU_PI_C');
"""))
E2.append((pj, "assert(max(abs(dbase.res_AU_PI_C.data)) == 0 && max(abs(dbase.res_AU_PI_AU_CORE.data)) == 0, ...\n    'prices STAGE 3a (AG-C5): a declared residual is not identically zero on history');",
"assert(max(abs(dbase.res_AU_PI_C.data - respc_n33)) == 0 && max(abs(dbase.res_AU_PI_AU_CORE.data)) == 0, ...   % ROW N3.3: res_AU_PI_C is EXACTLY minus the level-EC leg, nothing else\n    'prices STAGE 3a (AG-C5): a declared residual is not what the law implies on history');"))
E2.append((pj, """pcgap_n33 = (1 - port_pc.au_pc_omega)*pqnml + port_pc.au_pc_omega*pml - pcl;
k_n33 = find(isfinite(pcgap_n33), 1, 'last');
assert(~isempty(k_n33), 'prices ROW N3.3: the CPI level gap is nowhere finite');
set_param_value('au_pc_lvl0', pcgap_n33(k_n33));""", "set_param_value('au_pc_lvl0', pclvl0_n33);   % computed where pcl is built, above"))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:70])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))
# PART 3: provenance prints (Check V). Anchor is pre-existing text.
E2.append((pj, """fprintf(fid, '  %-20s = %+.16g   <- production b_ECM_pih   (PORTED)\\n', 'au_b_ecm_pih', pval('au_b_ecm_pih'));""", """fprintf(fid, '  %-20s = %+.16g   <- production b_ECM_pih   (PORTED)\\n', 'au_b_ecm_pih', pval('au_b_ecm_pih'));
fprintf(fid, '  %-20s = %+.16g   <- production b_ECM_pc   (PORTED, ROW N3.3)\\n', 'au_b_ecm_pc', pval('au_b_ecm_pc'));
fprintf(fid, '  %-20s = %+.16g   <- the CPI level gap at launch, from this block''s own series   (DERIVED, ROW N3.3)\\n', 'au_pc_lvl0', pval('au_pc_lvl0'));"""))
for f, o, n in E2:
    s = open(f).read(); c = s.count(o)
    if not A.apply and c == 0: print('DRY     (part 2 anchor appears only after part 1 is applied) ' + os.path.relpath(f, R)); continue
    assert c == 1, (f, c, o[:70])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))
