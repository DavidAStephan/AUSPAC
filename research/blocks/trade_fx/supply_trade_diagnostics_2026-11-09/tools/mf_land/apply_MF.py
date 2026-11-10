# apply_MF.py --root <repo> -- ROW MF (the principal, 2026-11-10: "land the fix", on Tier D variant feer_out, FINDINGS.md "Mining follow-up"):
# the mining PAC expectation's own-target slot (mining.m BGP1 patch, R369) reads AU_S_BAR NET OF ITS FEER PART, i.e. the A$ conversion the
# companion actually forecasts (mining.m:150: S_GAP + the commodity part -theta_rer_com*(PCOM_BAR - norm)). AU_S_BAR's other part,
# -100*au_theta_feer*AU_FEER_L (R429), is a target driver the companion does not carry; fed to the slot at h = -ecm it cancelled the EC and
# zeroed its long-run effect on R0 mining investment (BGP1's named failure). It now reaches mining through the EC in full, as AU_ELS_L and
# AU_XUSD_W do. FEER_L is exactly 0 on the data-launched no-shock path, so the baseline is unchanged. The companion and h are untouched.
import sys, os
root = sys.argv[sys.argv.index('--root') + 1]
def edit(rel, pairs):
    p = os.path.join(root, rel); t = open(p).read()
    for o, n in pairs:
        assert t.count(o) == 1, f'apply_MF: {rel}: anchor found {t.count(o)} times: {o[:70]!r}'; t = t.replace(o, n)
    open(p, 'w').write(t); print(f'apply_MF: {rel}: {len(pairs)} edit(s)')
edit('auspac/blocks/mining.m', [
 ("newterm = 'h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100))';   % R369: the A$ component (TOTAL real rate) net of the exogenous wedge",
  "newterm = 'h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+au_theta_feer*AU_FEER_L(-1)))';   % R369: the A$ component (TOTAL real rate) net of the exogenous wedge\n"
  "% ⭐ ROW MF (2026-11-10, the principal on FINDINGS.md 'Mining follow-up'): ... and NET OF AU_S_BAR's FEER PART (+au_theta_feer*AU_FEER_L, i.e.\n"
  "% -(-100*au_theta_feer*AU_FEER_L)/100). The companion (line 150) carries AU_S_BAR's commodity part only; the FEER part (R429) is a target driver\n"
  "% it does not carry, so feeding it here at h = -ecm cancelled the EC and zeroed its long-run effect on R0 mining (this block's BGP1 failure,\n"
  "% measured: home-only supply R0 +1.00 vs target +1.59). It now reaches mining through the EC, as AU_ELS_L and AU_XUSD_W do."),
 ("fprintf(fid, '  count==1, post-image count==1, bridge identity < 1e-12.\\n');\n",
  "fprintf(fid, '  count==1, post-image count==1, bridge identity < 1e-12.\\n');\n"
  "fprintf(fid, '  ROW MF (2026-11-10): the slot reads AU_S_BAR NET OF its FEER part (+au_theta_feer*AU_FEER_L(-1)),\\n');\n"
  "fprintf(fid, '  the A$ conversion the companion forecasts; FEER_L reaches mining through the EC.\\n');\n"),
])
