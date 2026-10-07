import os
os.chdir('/Users/davidstephan/Documents/AUSPAC/auspac')  # apply_2_2R.py: apply_2_2.py re-cut for the POST-2.1 layout (2026-09-03); anchors re-verified against snapshot_pre_2_2R/
def load(p): return open(p).read()
def save(p,s): open(p,'w').write(s)
def rep(s,old,new,cnt=1):
    assert s.count(old)==cnt, (old[:70], s.count(old)); return s.replace(old,new)

# ---------------- prices.mod : the one line
p='blocks/prices.mod'; s=load(p)
s=rep(s,"""  [name='AU_CPI']
  diff(log(AU_PQ)) = au_pc_rho*diff(log(AU_PQ(-1)))
  + (1 - au_pc_rho)*( (1 - au_pc_omega)*( au_pc_w_nm*diff(log(AU_PQ_NM))
                                        + au_pc_w_nmk*AU_PI_G/100 )
                      + au_pc_omega*AU_PI_M/100 )
  + au_pc_gst*AU_TAU_GST_GAP/100
  + res_AU_PQ_C;
""","""  // ⭑⭑⭑ LADDER ROW 2.2 / STAGE 3b (2026-09-03, PREREG_2_2_STAGE_3B_AU_PQ_REPOINT.md): THE AUSPAC's CPI
  // IS PRODUCTION's HEADLINE pi_au (au_pac.mod:2293), the object the certified cpi_inflation_* legs
  // measure (§1.-272). AU_PI_AU is PERCENT (STAGE 3a), so /100 is the ONE visible bridge and the only
  // term. TWO repairs land in this line: the AGGREGATE (food, energy, rent join the core) and the AR
  // OBJECT (AU_PI_C carries au_pc_rho*AU_PI_C(-1), lagged CORE, where the law below carried lagged
  // HEADLINE). ⛔ OBJECT REPAIR, MAGNITUDE NOT PROMISED. [superseded 2026-09-03, before this line ever
  // landed: the L22A archive read 'the core still routes 21.62 % of its weight through the FROZEN
  // AU_PI_M until T5 lands with Phase 3 (§1.-285)' -- row 2.1 LANDED first under R8 (§1.-289), so the
  // core's import leg reads the LIVE composite here.]
  [name='AU_CPI']
  diff(log(AU_PQ)) = AU_PI_AU/100
  + res_AU_PQ_C;
  // [superseded 2026-09-03, STAGE 3b] the pi_c-SHAPED law that stood here from PQ1 (§1.-256) to STAGE 3a:
  //   diff(log(AU_PQ)) = au_pc_rho*diff(log(AU_PQ(-1)))
  //   + (1 - au_pc_rho)*( (1 - au_pc_omega)*( au_pc_w_nm*diff(log(AU_PQ_NM)) + au_pc_w_nmk*AU_PI_G/100 )
  //                       + au_pc_omega*AU_PI_M/100 )
  //   + au_pc_gst*AU_TAU_GST_GAP/100 + res_AU_PQ_C;
  // It lives on, in production's own PERCENT units and with the lagged-CORE AR term, as AU_PI_C below.
""")
save(p,s); print('prices.mod ok')

# ---------------- prices.m : AG-C9 inverts; PQ1 refits against the new law; report lines restated
p='blocks/prices.m'; s=load(p)
s=rep(s,"""assert(~isempty(strfind(ag_cpi, 'diff(log(AU_PQ(-1)))')) && isempty(strfind(ag_cpi, 'AU_PI_AU')), ...
    ['prices STAGE 3a (AG-C9): AU_CPI has already been repointed. This stage is meant to be ' ...
     'ADDITIVE and INERT; if AU_CPI reads AU_PI_AU then this is STAGE 3b and its prediction ' ...
     'of 0 legs moved is FALSE.']);
""","""% ⭑ LADDER ROW 2.2 / STAGE 3b (2026-09-03): AG-C9 INVERTS. From STAGE 3a to row 2.1 it asserted AU_CPI
% does NOT read AU_PI_AU (the inertness claim); from STAGE 3b it asserts AU_CPI DOES, and no longer reads
% the lagged HEADLINE. Either direction can be seen to fail (CONTROL 3b-C1).
assert(~isempty(strfind(ag_cpi, 'AU_PI_AU')) && isempty(strfind(ag_cpi, 'diff(log(AU_PQ(-1)))')), ...
    ['prices STAGE 3b (3b-C1 / AG-C9''): AU_CPI does not read AU_PI_AU, or still reads the lagged headline ' ...
     'diff(log(AU_PQ(-1))). The repoint did not take in prices.mod.']);
""")
s=rep(s,"""pcq   = [NaN; diff(log(dbase.AU_PQ.data))];       % CPI inflation, FRACTION per quarter
pnmq  = [NaN; diff(log(dbase.AU_PQ_NM.data))];    % VA-deflator inflation, FRACTION per quarter
rhs_c = pval('au_pc_rho')*[NaN; pcq(1:end-1)] ...
      + (1 - pval('au_pc_rho'))*( (1 - pval('au_pc_omega'))*( pval('au_pc_w_nm')*pnmq ...
                                  + pval('au_pc_w_nmk')*dbase.AU_PI_G.data/100 ) ...
                                  + pval('au_pc_omega')*dbase.AU_PI_M.data/100 ) ...
      + pval('au_pc_gst')*dbase.AU_TAU_GST_GAP.data/100;
resc  = pcq - rhs_c;
""","""pcq   = [NaN; diff(log(dbase.AU_PQ.data))];       % CPI inflation, FRACTION per quarter
% ⭑⭑⭑ LADDER ROW 2.2 / STAGE 3b (2026-09-03): the law is diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C,
% so the residual is the CPI's log difference minus production's HEADLINE aggregate (PERCENT -> /100).
% [superseded] rhs_c was the pi_c-shaped RHS (au_pc_rho on the lagged headline, the VA/govt/import
% legs and the GST leg, each /100); that law lives on as AU_PI_C, built above, whose residual is zero
% on history by construction -- so res_AU_PQ_C now carries ONLY the wedge between the data CPI and
% the ported aggregate (food, energy, rent components included).
rhs_c = dbase.AU_PI_AU.data/100;
resc  = pcq - rhs_c;
""")
s=rep(s,"""fprintf(['PQ1 prices: res_AU_PQ_C built from the law (FRACTION units). mean %+.8f = %+.6f %%/q ' ...
         '(PREREG P4 predicted +0.0232 +/- 0.010 %%/q), sd %+.6f %%/q, long-run CPI-inflation ' ...
         'equivalent %+.6f %%/q; reconstruction %.3e\\n'], mean_c, 100*mean_c, 100*std_c, ...
         100*mean_c/(1 - pval('au_pc_rho')), chk_c);
""","""fprintf(['PQ1 prices: res_AU_PQ_C built from the law (FRACTION units). mean %+.8f = %+.6f %%/q ' ...
         '(STAGE 3b: the wedge data-CPI minus AU_PI_AU/100; [superseded] PREREG P4''s +0.0232 +/- 0.010 %%/q ' ...
         'was the pi_c-shaped law''s residual), sd %+.6f %%/q; reconstruction %.3e\\n'], mean_c, 100*mean_c, ...
         100*std_c, chk_c);
""")
save(p,s); print('prices.m ok')

# ---------------- shock_legs.m : the comment that said "until row 2.2 repoints it"
p='parity/shock_legs.m'; s=load(p)
s=rep(s,"""% certified cpi_inflation_* columns are production's HEADLINE pi_au (make_shock_csvs.m:22); the
% auspac's AU_PQ law is pi_c-SHAPED (CORE) until row 2.2 repoints it to AU_PI_AU. §1.-272 measured
""","""% certified cpi_inflation_* columns are production's HEADLINE pi_au (make_shock_csvs.m:22); the
% auspac's AU_PQ law WAS pi_c-SHAPED (CORE) until row 2.2 / STAGE 3b (2026-09-03) repointed it to
% AU_PI_AU -- from then on the scored leg is the HEADLINE and this shadow is the CORE beside it,
% which is what makes the two readable apart. §1.-272 measured
""")
save(p,s); print('shock_legs ok')
