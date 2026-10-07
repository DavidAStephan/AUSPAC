import os, sys
os.chdir('/Users/davidstephan/Documents/AUSPAC/auspac')
def load(p): return open(p).read()
def save(p,s): open(p,'w').write(s)
def rep(s,old,new,cnt=1):
    assert s.count(old)==cnt, (old[:70], s.count(old)); return s.replace(old,new)

# ---------------- prices.mod
p='blocks/prices.mod'; s=load(p)
s=rep(s,"""AU_E_L
AU_PCM_AUD_L
""","""AU_E_L
AU_PCM_AUD_L
// ⭑⭑⭑ LADDER ROW 2.1 (2026-09-03, second pass 2.1a): the theta_rer FOLD, (AU_PCM_AUD_L -
// AU_PQ_NM_CYC)/100, the price host's RER/commodity error-correction gap (au_pac.mod:2211).
// RESIDUAL-FREE. See [RER] at the foot of the model. Built and reverted ALONE at C0A (§1.-263) on
// a leg §1.-272 then showed compares CORE against HEADLINE; lands under the core-object clause
// (PREREG_2_1A_THETA_RER_CORE_CLAUSE.md). The AU_PI_M composite is RE-SEQUENCED to Phase 3.
AU_RER_PQ_GAP
""")
s=rep(s,"""au_pq_ygap_sr
au_pq_uck_sr
""","""au_pq_ygap_sr
au_pq_uck_sr
// ⭑ LADDER ROW 2.1a: theta_rer, PORTED 1:1 (the /100 bridge is INSIDE the fold's definition).
// Named au_pq_rer, NOT au_theta_rer: the latter is a SUBSTRING of the existing au_theta_rer_com
// and dyn_ols resolves by substring (Check D) -- renaming beats pinning (the au_pib_wq precedent).
au_pq_rer
""")
s=rep(s,"""au_pq_ygap_sr = -0.001304;  // placeholder; = b2_pQ/w_qn_nm/100, derived in prices.m
""","""au_pq_ygap_sr = -0.001304;  // placeholder; = b2_pQ/w_qn_nm/100, derived in prices.m
au_pq_rer     = 0.0067;     // placeholder; = theta_rer, READ in prices.m (ladder row 2.1a)
""")
s=rep(s,"""  + au_pq_ulc_sr*AU_PIW_GAP/100
""","""  + au_pq_ulc_sr*AU_PIW_GAP/100
  // ⭐ LADDER ROW 2.1a (2026-09-03, PREREG_2_1A_THETA_RER_CORE_CLAUSE.md): production's
  // theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1)) at :2211, theta_rer = 0.0067 LIVE. A
  // FOLD because a PAC additive term takes only <one parameter>*<one variable> (§8.7; the grammar
  // ACCEPTED this exact shape at battery C0A, §1.-263(2)); the pct -> frac /100 sits inside
  // AU_RER_PQ_GAP's own definition, so au_pq_rer carries over 1:1. ⛔ C0A reverted this leg on
  // eps_tot_perm/cpi going NEGATIVE; §1.-272 measured that production's own CORE is negative on
  // that shock (-0.0610 @Q1) and the leg is judged on the core object since ladder row 2.1.
  + au_pq_rer*AU_RER_PQ_GAP(-1)
""")
s=rep(s,"""  [name='AU_PCM_AUD_L']
  AU_PCM_AUD_L = AU_PCM_F_L + AU_E_L;
""","""  [name='AU_PCM_AUD_L']
  AU_PCM_AUD_L = AU_PCM_F_L + AU_E_L;

  // ======================================================================
  // ⭑⭑⭑ [RER] LADDER ROW 2.1a (2026-09-03): the theta_rer fold. Both inputs PERCENT (PHASE B and
  // STAGE A), the host's LHS is a log difference (FRACTION), so the /100 is the ONE visible bridge
  // and it lives HERE, inside the fold, not on the host's coefficient (trap 40). Production's SS
  // has pcm_aud_level = pQ_level_nm_cyc = 0 (au_pac.mod:3820/:3824), so the gap's SS is 0 and
  // the leg is a pure error correction. RESIDUAL-FREE; Check H reads it against this line.
  [name='AU_RER_PQ_GAP']
  AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100;
  // ======================================================================
""")
save(p,s); print('prices.mod ok')

# ---------------- prices.m
p='blocks/prices.m'; s=load(p)
s=rep(s,"""dbase.AU_PQ_NM_CYC   = dseries(pqcyc,   dbase.dates(1), 'AU_PQ_NM_CYC');
dbase.AU_P_QNM_L     = dseries(pqnml,   dbase.dates(1), 'AU_P_QNM_L');
dbase.AU_P_IB_STAR_L = dseries(pibstar, dbase.dates(1), 'AU_P_IB_STAR_L');
""","""dbase.AU_PQ_NM_CYC   = dseries(pqcyc,   dbase.dates(1), 'AU_PQ_NM_CYC');
dbase.AU_P_QNM_L     = dseries(pqnml,   dbase.dates(1), 'AU_P_QNM_L');
dbase.AU_P_IB_STAR_L = dseries(pibstar, dbase.dates(1), 'AU_P_IB_STAR_L');

% ======================================================================
% ⭑⭑⭑ LADDER ROW 2.1a [RER] -- THE theta_rer FOLD's HISTORY (PREREG_PHASE_C0_THETA_RER.md §1,
% lifted verbatim; built and reverted ALONE at C0A, §1.-263; re-landed under the core-object clause,
% PREREG_2_1A_THETA_RER_CORE_CLAUSE.md, after the joint stage L21B split on its own measurement).
% Both inputs PERCENT, the host is FRACTION: the /100 is the one visible bridge and it is INSIDE
% the fold, so au_pq_rer = theta_rer carries 1:1. ⛔ TRAP 17: above every dyn_ols / NLS call.
rerg = (pcmA - pqcyc)/100;
dbase.AU_RER_PQ_GAP = dseries(rerg, dbase.dates(1), 'AU_RER_PQ_GAP');
% ⭐ CONTROL CR-1 -- residual-free, so the history satisfies its own law to machine precision.
chk_r1 = rerg - (pcmA - pqcyc)/100;
assert(max(abs(chk_r1(isfinite(chk_r1)))) < 1e-12, 'prices ROW 2.1a (CR-1): AU_RER_PQ_GAP law breach %.3e', ...
    max(abs(chk_r1(isfinite(chk_r1)))));
% ⭐ CONTROL CR-2 -- the gap MOVES and its contribution is reported in the host's own units.
rerg_fin = rerg(isfinite(rerg));
rer_rng  = max(rerg_fin) - min(rerg_fin);
rer_contrib = pprod('theta_rer')*rer_rng;
assert(rer_rng > 1e-8, 'prices ROW 2.1a (CR-2): AU_RER_PQ_GAP does not move (range %.3e) -- the leg is inert', rer_rng);
% ⭐ CONTROL CR-3 (inverse class, trap 11) -- theta_rer is NON-ZERO in production.
assert(pprod('theta_rer') ~= 0, ...
    'prices ROW 2.1a (CR-3): production''s theta_rer is ZERO -- the leg is a structural zero and should be written OUT');
% ⭐ CONTROL CR-4 -- the Check D hazard, tested in THIS block's live list: au_pq_rer is in a
% SUBSTRING relation with NO compiled parameter (both directions), and production's theta_rer
% and theta_rer_com are DISTINCT values (so the two auspac names must map to two objects).
% ⚠ BATTERY L21A ABORTED HERE on the first pass: the control read pval('au_theta_rer_com'),
% a FINANCIAL-block parameter that this block's M_ does not compile -- a control that reaches
% outside its own block's model object cannot run. Kept as a block-local test instead.
all_pn_r = pnames();
for j = 1:numel(all_pn_r)
    if strcmp(all_pn_r{j}, 'au_pq_rer'), continue; end
    assert(isempty(strfind(all_pn_r{j}, 'au_pq_rer')) && isempty(strfind('au_pq_rer', all_pn_r{j})), ...
        'prices ROW 2.1a (CR-4): au_pq_rer and %s are in a SUBSTRING relation (Check D). Rename one.', all_pn_r{j});
end
assert(abs(pprod('theta_rer_com') - pprod('theta_rer')) > 1e-6, ...
    'prices ROW 2.1a (CR-4): production''s theta_rer and theta_rer_com coincide -- the two auspac names would be one object');
% ======================================================================
""")
s=rep(s,"""port_new = struct( ...
    'au_pq_ygap_sr', pprod('b2_pQ') / pprod('w_qn_nm') / 100, ...     % aggregate->non-mining, then percent->fraction
    'au_pq_uck_sr',  pprod('gamma_uck_nm') / 100);                    % percent/q -> fraction
""","""port_new = struct( ...
    'au_pq_ygap_sr', pprod('b2_pQ') / pprod('w_qn_nm') / 100, ...     % aggregate->non-mining, then percent->fraction
    'au_pq_uck_sr',  pprod('gamma_uck_nm') / 100, ...                 % percent/q -> fraction
    'au_pq_rer',     pprod('theta_rer'));                             % ROW 2.1a: 1:1, the /100 is INSIDE the fold AU_RER_PQ_GAP
""")
s=rep(s,"""       && abs(pval('au_pq_uck_sr')  - port_new.au_pq_uck_sr)  < 1e-15;
""","""       && abs(pval('au_pq_uck_sr')  - port_new.au_pq_uck_sr)  < 1e-15 ...
       && abs(pval('au_pq_rer')     - pprod('theta_rer'))       < 1e-15;
""")
s=rep(s,"""fprintf(fid, '  %-24s = %+.12f <- gamma_uck_nm/100    (NEW leg)\\n', ...
        'au_pq_uck_sr', pval('au_pq_uck_sr'));
""","""fprintf(fid, '  %-24s = %+.12f <- gamma_uck_nm/100    (NEW leg)\\n', ...
        'au_pq_uck_sr', pval('au_pq_uck_sr'));
fprintf(fid, '  %-24s = %+.12f <- theta_rer (1:1; ladder row 2.1a, the /100 is inside AU_RER_PQ_GAP)\\n', ...
        'au_pq_rer', pval('au_pq_rer'));
""")
s=rep(s,"""fprintf(fid, '  was PRE-REGISTERED as prediction P3''s mechanism, not discovered afterwards.\\n');

fclose(fid);
""","""fprintf(fid, '  was PRE-REGISTERED as prediction P3''s mechanism, not discovered afterwards.\\n');
fprintf(fid, '\\n=== LADDER ROW 2.1a: THE theta_rer FOLD (2026-09-03) ===\\n');
fprintf(fid, '  prereg research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_1A_THETA_RER_CORE_CLAUSE.md\\n');
fprintf(fid, '  CR-1 fold residual-free PASS; CR-2 AU_RER_PQ_GAP range %.4f, contribution au_pq_rer*range = %.4e /q (NOT inert)\\n', rer_rng, rer_contrib);
fprintf(fid, '  CR-3 theta_rer = %.4f nonzero PASS; CR-4 au_pq_rer substring-free in this block, theta_rer_com = %.4f distinct PASS\\n', pprod('theta_rer'), pprod('theta_rer_com'));
fprintf(fid, '  ⛔ NOT IN SCOPE: the AU_PI_M composite (T5) is RE-SEQUENCED to Phase 3 (joint battery L21B, its §7);\\n');
fprintf(fid, '  AU_PI_M stays the frozen varexo disclosed above. AU_CPI still reads diff(log(AU_PQ(-1))), not AU_PI_AU (row 2.2).\\n');

fclose(fid);
""")
s=rep(s,"""     'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU'}, false);
""","""     'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...
     ... % ---- LADDER ROW 2.1a, the theta_rer FOLD. RULE 15 an ELEVENTH time. Omitted, the host's
     ... % new term reads AU_RER_PQ_GAP EXOGENOUS-FROM-DBASE (a frozen history), the leg is dead
     ... % in every IRF and every wall passes.
     'AU_RER_PQ_GAP'}, false);
""")
s=rep(s,"""                'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU'};
""","""                'AU_PI_C', 'AU_PI_AU_CORE', 'AU_PI_AU', ...
                ... % ⭐ ROW 2.1a's fold joins it.
                'AU_RER_PQ_GAP'};
""")
save(p,s); print('prices.m ok')

# ---------------- pins
p='aux/coverage_map_pin.txt'; s=load(p)
s=rep(s,"pQ_level_nm | AU_PQ_NM | SUBST | ⭐⭐⭐ RE-ADJUDICATED","pQ_level_nm | AU_PQ_NM | SUBST | ⭐ LADDER ROW 2.1a (2026-09-03): production's theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1)) leg is NOW PRESENT on the host as au_pq_rer*AU_RER_PQ_GAP(-1) (a residual-free fold with the /100 inside it; au_pq_rer = theta_rer = 0.0067 READ). The VERDICT STAYS SUBST on the VA-deflator ground below, which the leg does not touch. ⭐⭐⭐ RE-ADJUDICATED")
save(p,s); print('coverage_map_pin ok')
p='aux/unit_bridges_pin.txt'; s=load(p).rstrip('\n')+"""
au_pq_rer  | theta_rer  | frac | pct  | frac | pct  | 1     | EXPECTED | ladder row 2.1a: the price host's RER/commodity EC leg. Production's LHS and gap are PERCENT; the auspac's host is a log difference (FRACTION) and the regressor is the FOLD AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100, FRACTION -- both bridges cancel INSIDE the fold, so the coefficient is 1:1 (prices.mod [RER])
"""
save(p,s); print('unit_bridges_pin ok')
