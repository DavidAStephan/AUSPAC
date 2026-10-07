#!/usr/bin/env python3
"""ROW N1.0b OPTION (A) / PRINCIPAL RULING R69 (register §1.-464) — point EVERY assigner of the
seven typed growth constants `au_g_c/g/ib/ih/m/x/y` at the AUSPAC's own derived BGP rate
(`auspac/blocks/auspac_bgp_rate.m`) instead of production's `g_*`, and re-base the faithfulness
asserts that currently pin them to production.

⭐ WHY THE EARLIER 8-ANCHOR ATTEMPT (apply_N1_0b_wire.py) WAS INCOMPLETE. `aggregate()` refuses a
parameter two cherrypicked blocks assign DIFFERENT values, and it named `au_g_ih` in fiscal vs
exports. The true assigner set is not a list of direct calls: four of the twelve sites are BULK
LOOPS over cell arrays of production parameter names (`supply.m` m5names, `fiscal.m` e7map/f7map/
f5names), so a grep for `pprod('g_ih')` cannot see them.

⛔ THE AUTHORITATIVE SITE SET IS WHAT `aggregate()` READS, NOT WHAT A BUILDER ASSIGNS.
`auspac/model/build_joint.m` feeds it `auspac/simulation/estimation/<block>/parameter-values.inc`,
so only a block that CHERRYPICKS one of the seven can collide. Measured 2026-09-19:

    business_inv  au_g_ib
    exports       au_g_c au_g_g au_g_ib au_g_ih au_g_x
    fiscal        au_g_g au_g_ih au_g_y
    imports       au_g_m
    supply        au_g_c au_g_g au_g_ib au_g_ih au_g_m au_g_x au_g_y

`mining/parameter-values.inc` contains NONE of the seven — `mining.m:30` assigns `au_g_y` but
`mining.mod` reads it in no equation (its chain runs on `au_g_km`, BGP2), so it is not cherrypicked
and cannot reach the joint model. `mining.mod:127` reserves it deliberately ("au_g_y itself stays
for any production-relative use"), so this script LEAVES IT, and says so rather than silently
skipping it.

⛔ DELIBERATELY NOT TOUCHED — these READ production on purpose (they are HISTORY seams or
production-relative comparisons, not auspac constants):
    supply.m:110-113   the AU_G_IAD history == production g_y/100 paired seam
    supply.m:126       `gjall`, the one-rate premise over production's own rates
    imports.m:117-119  `g_iad_val`, the derived Sum_i w_iad_i*g_i seam check
    wages.m:97         `g_y_prod`, a production-relative comparison
    belief_core_dbase.m:40

THE IDIOM. `auspac_bgp_rate` gains a second output field `det.names` — the seven PRODUCTION-side
names R69 governs — so the set lives in ONE place and cannot drift between the twelve sites. Each
bulk loop then branches on membership and asserts against the source it was supposed to land,
which keeps the worst-diff control meaningful instead of weakening it to a tolerance.

    python3 research/model_build/programmes/n10b_optionA_2026-09-19/apply_N1_0b_A.py --root . [--revert]

Every anchor is asserted to match EXACTLY ONCE; the script refuses otherwise, and --revert
round-trips byte-exactly.
"""
import argparse, sys, pathlib

# --------------------------------------------------------------------------------------
# 0. auspac_bgp_rate — the name set, so the twelve sites share one copy.
# --------------------------------------------------------------------------------------
EDITS = [
 ('auspac/blocks/auspac_bgp_rate.m',
  """det = struct();
det.g_LSUP = drift('AU_LSUP_L');""",
  """det = struct();
% ⭐ R69's SCOPE, IN ONE PLACE. The PRODUCTION-side parameter names whose auspac counterparts
% (au_<name>) take this derived rate instead of production's value. The ~12 seam sites that
% assign them read THIS list rather than each keeping a copy, so the set cannot drift between
% them — which is how `fiscal` came to assign `au_g_ih` from a site a 7-site map had missed.
% ⛔ NOT here, and each for its own reason: `g_pop` (a different object, from supply_calib),
% `g_km` (mining/wages' own BGP2 rate), `g_world`/`g_qnm`/`g_iad` (retired to varexos, S1/S2/S10).
det.names  = {'g_y', 'g_c', 'g_ib', 'g_ih', 'g_g', 'g_x', 'g_m'};
det.g_LSUP = drift('AU_LSUP_L');"""),

# --------------------------------------------------------------------------------------
# 1. business_inv — a direct call plus a faithfulness assert naming production by name.
# --------------------------------------------------------------------------------------
 ('auspac/blocks/business_inv.m',
  """set_param_value('au_g_ib', pprod('g_ib'));
assert(abs(pval('au_g_ib') - pprod('g_ib')) < 1e-12, ...
    'business_inv STEP L1: au_g_ib did not land production''s g_ib.');""",
  """% ⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): au_g_ib is the AUSPAC's own balanced-growth
% rate, not production's g_ib. Production's g_y = g_prod + g_pop = 0.75 is a DIFFERENT economy's
% number; the auspac projects on the RBA's long-run productivity assumption plus its own derived
% labour supply (~0.5526 %/q), and AU_IB_STAR_L's history below is rebuilt FROM this parameter, so
% the .mod law and the history stay paired whichever value it takes. DERIVED, NEVER TYPED.
g_bgp_n10b = auspac_bgp_rate();
set_param_value('au_g_ib', g_bgp_n10b);
assert(abs(pval('au_g_ib') - g_bgp_n10b) < 1e-12, ...
    'business_inv STEP L1: au_g_ib did not land the auspac''s derived BGP rate (ROW N1.0b / R69).');"""),

# --------------------------------------------------------------------------------------
# 2. exports — five of the seven, in one port struct.
# --------------------------------------------------------------------------------------
 ('auspac/blocks/exports.m',
  """port_x = struct( ...
    'au_ecm_pac_x', pprod('b0_x'), ...""",
  """% ⭐ ROW N1.0b / R69 (register §1.-464): the five growth constants below take the AUSPAC's own
% derived BGP rate, not production's g_*. Everything else in port_x stays production's and the
% port_ok control below is unchanged in meaning — it still checks each field landed its source.
g_bgp_n10b = auspac_bgp_rate();
port_x = struct( ...
    'au_ecm_pac_x', pprod('b0_x'), ..."""),
 ('auspac/blocks/exports.m',
  """    'au_g_x',       pprod('g_x'), ...""",
  """    'au_g_x',       g_bgp_n10b, ...        % ROW N1.0b / R69: the auspac's own BGP, not production's g_x"""),
 ('auspac/blocks/exports.m',
  """    'au_g_c',       pprod('g_c'), ...
    'au_g_ib',      pprod('g_ib'), ...
    'au_g_ih',      pprod('g_ih'), ...
    'au_g_g',       pprod('g_g'), ...""",
  """    'au_g_c',       g_bgp_n10b, ...        % ROW N1.0b / R69 (these four too)
    'au_g_ib',      g_bgp_n10b, ...
    'au_g_ih',      g_bgp_n10b, ...
    'au_g_g',       g_bgp_n10b, ..."""),

# --------------------------------------------------------------------------------------
# 3. imports — au_g_m, in port_m.
# --------------------------------------------------------------------------------------
 ('auspac/blocks/imports.m',
  """port_m = struct( ...
    'au_ecm_pac_m', pprod('b0_m_ne'), ...""",
  """% ⭐ ROW N1.0b / R69 (register §1.-464): au_g_m takes the AUSPAC's own derived BGP rate. ⛔ The
% g_iad_val seam below is NOT touched — it re-derives Sum_i w_iad_i*g_i against the AU_G_IAD
% HISTORY, which is production's g_y/100 by the S2 paired-seam ruling and stays so.
g_bgp_n10b = auspac_bgp_rate();
port_m = struct( ...
    'au_ecm_pac_m', pprod('b0_m_ne'), ..."""),
 ('auspac/blocks/imports.m',
  """    'au_g_m',       pprod('g_m'), ...""",
  """    'au_g_m',       g_bgp_n10b, ...        % ROW N1.0b / R69: the auspac's own BGP, not production's g_m"""),

# --------------------------------------------------------------------------------------
# 4. fiscal — SIX sites: e7map, f7map, b1map, d8map, port_g, f5names.
#    The derivation is done once, beside pprod_e, and every site below is in the same script.
# --------------------------------------------------------------------------------------
 ('auspac/blocks/fiscal.m',
  """pprod_e = @(nm) PJe.param(find(strcmp({PJe.param.name}, nm), 1)).value;""",
  """pprod_e = @(nm) PJe.param(find(strcmp({PJe.param.name}, nm), 1)).value;
% ⭐⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): the seven growth constants
% au_g_c/g/ib/ih/m/x/y are the AUSPAC's own balanced-growth rate, never production's g_*. This file
% assigns five of them from SIX different sites — e7map, f7map, b1map, d8map, port_g and f5names —
% four of which are bulk loops over cell arrays, which is why a 7-site map missed them and
% aggregate() refused the build with "More than one assigment for parameter au_g_ih". The name set
% lives in auspac_bgp_rate's `det.names`, so it cannot drift between the sites. DERIVED, NEVER TYPED.
[g_bgp_n10b, bgp_n10b] = auspac_bgp_rate();"""),
 # ---- fiscal T4: the ONLY site where a hand-built history de-drifts by the au_g_* CONSTANTS
 #      while the .mod equation de-drifts by the AU_G_QNM VAREXO. Found by the pilot, which
 #      aborted here: "dbase AU_G_QNM/100 does not equal the g_j constants". ⭐ The assert was
 #      standing in for a construction — its own comment says the recursion is bit-identical to
 #      the series "ONLY while the one-rate premise holds". R69 retires the coincidence it rested
 #      on, so the recursion now READS THE SERIES the equation reads, and the seam holds at any
 #      value of au_g_*. ⛔ `ero` is NOT touched: AU_W_G_GAP/AU_W_G_RES discount by the PARAMETER
 #      exp(-(au_g_y+au_pi_ss)/100) in the .mod, so that leg must follow au_g_y, and does.
 ('auspac/blocks/fiscal.m',
  """gg  = pval('au_g_g')/100; gc = pval('au_g_c')/100;
gib = pval('au_g_ib')/100; gih = pval('au_g_ih')/100;
% ---- T4 (PREREG_T4_FISCAL_DEDRIFT.md): the B_F/B_G/B_H equations now read the varexo
% AU_G_QNM in their flow de-drifts. ⛔ THE EQUATIONS AND THIS HISTORY RECURSION MUST AGREE:
% the recursion below keeps the constants (gg/gc/gib/gih), which is bit-identical to the
% series ONLY while the one-rate premise holds — seam-asserted here, not assumed (the
% supply.m pattern; a divergence means production split its rates and the port must stop).
gqh = dbase.AU_G_QNM.data;
gqh = gqh(isfinite(gqh));
assert(all(abs(gqh/100 - gg) < 1e-12) && abs(gc-gg) < 1e-15 && abs(gib-gg) < 1e-15 ...
       && abs(gih-gg) < 1e-15, ...
       'fiscal: dbase AU_G_QNM/100 does not equal the g_j constants — the T4 paired seam broke');
fprintf('fiscal: AU_G_QNM history = %.6f %%/q (= the g_j constants, seam-asserted; T4)\\n', gqh(1));""",
  """% ---- T4 (PREREG_T4_FISCAL_DEDRIFT.md): the B_F/B_G/B_H equations read the varexo AU_G_QNM in
% their flow de-drifts. ⛔ THE EQUATIONS AND THIS HISTORY RECURSION MUST AGREE.
% ⭐⭐ ROW N1.0b / R69 (register §1.-464) CHANGED HOW THAT IS SECURED. This recursion used to keep
% the au_g_* CONSTANTS and ASSERT they equalled the AU_G_QNM series — a seam that held only
% because both happened to carry production's 0.75, which its own comment said out loud. R69
% retires that coincidence: au_g_* are now the auspac's OWN balanced-growth rate (~0.5526 %/q) while
% AU_G_QNM's HISTORY stays production's g_qnm under the S10 paired-seam ruling, because ONE
% CONSTANT CANNOT SERVE A 0.75-HISTORY AND A ~0.556 PROJECTION (supply.mod:262, imports.mod:62).
% ⇒ the recursion now READS THE SERIES THE EQUATION READS, so the seam holds BY CONSTRUCTION at
% any value of au_g_*, and what is asserted is the thing that is actually assumed: that the
% AU_G_QNM history is a single rate. Measured 2026-09-19: the pilot aborted here on the old form.
gqh = dbase.AU_G_QNM.data;
gqh = gqh(isfinite(gqh));
assert(~isempty(gqh) && max(abs(gqh - gqh(1))) < 1e-12, ...
       ['fiscal: the AU_G_QNM history is not a single constant (spread %.3e) — the T4 flow ' ...
        'de-drift has no ONE rate to read and this recursion cannot be written in closed form'], ...
       max(abs(gqh - gqh(1))));
gg = gqh(1)/100; gc = gg; gib = gg; gih = gg;
fprintf('fiscal: AU_G_QNM history = %.6f %%/q (T4 flow de-drift, READ from the series)\\n', gqh(1));"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(e7map, 1)
    set_param_value(e7map{k,2}, pprod_e(e7map{k,1}));
    d = abs(pval(e7map{k,2}) - pprod_e(e7map{k,1}));""",
  """for k = 1:size(e7map, 1)
    % ROW N1.0b / R69: the growth constants take the auspac's derived BGP; every other name lands
    % production's value. The worst-diff assert below is UNCHANGED IN MEANING — it still checks
    % each parameter landed the source it was supposed to, which is what made this map a control.
    if ismember(e7map{k,1}, bgp_n10b.names), e7src = g_bgp_n10b; else, e7src = pprod_e(e7map{k,1}); end
    set_param_value(e7map{k,2}, e7src);
    d = abs(pval(e7map{k,2}) - e7src);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(f7map, 1)
    set_param_value(f7map{k,2}, pprod_e(f7map{k,1}));
    d = abs(pval(f7map{k,2}) - pprod_e(f7map{k,1}));""",
  """for k = 1:size(f7map, 1)
    % ROW N1.0b / R69: g_ih -> au_g_ih takes the auspac's derived BGP; the rest stay production's.
    if ismember(f7map{k,1}, bgp_n10b.names), f7src = g_bgp_n10b; else, f7src = pprod_e(f7map{k,1}); end
    set_param_value(f7map{k,2}, f7src);
    d = abs(pval(f7map{k,2}) - f7src);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(b1map, 1)
    set_param_value(b1map{k,2}, pprod_e(b1map{k,1}));
    d = abs(pval(b1map{k,2}) - pprod_e(b1map{k,1}));""",
  """for k = 1:size(b1map, 1)
    % ROW N1.0b / R69: g_y and g_g take the auspac's derived BGP; rho_nt stays production's.
    % ⭐ AU_POT_TREND's history below is rebuilt from pval('au_g_y'), so the .mod law and the
    % hand-built history stay paired at whatever value this lands (Check H's question).
    if ismember(b1map{k,1}, bgp_n10b.names), b1src = g_bgp_n10b; else, b1src = pprod_e(b1map{k,1}); end
    set_param_value(b1map{k,2}, b1src);
    d = abs(pval(b1map{k,2}) - b1src);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(d8map, 1)
    set_param_value(d8map{k,2}, pprod_e(d8map{k,1}));
    d = abs(pval(d8map{k,2}) - pprod_e(d8map{k,1}));""",
  """for k = 1:size(d8map, 1)
    % ROW N1.0b / R69: g_y takes the auspac's derived BGP; the five others stay production's.
    if ismember(d8map{k,1}, bgp_n10b.names), d8src = g_bgp_n10b; else, d8src = pprod_e(d8map{k,1}); end
    set_param_value(d8map{k,2}, d8src);
    d = abs(pval(d8map{k,2}) - d8src);"""),
 ('auspac/blocks/fiscal.m',
  """port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', pprod('g_g'));""",
  """% ROW N1.0b / R69: au_g_g is the auspac's own BGP; the two ECM speeds stay production's.
port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', g_bgp_n10b);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:numel(f5names)
    tw = ['au_' f5names{k}];
    set_param_value(tw, pprod(f5names{k}));
    d = abs(pval(tw) - pprod(f5names{k}));""",
  """for k = 1:numel(f5names)
    tw = ['au_' f5names{k}];
    % ROW N1.0b / R69: g_y takes the auspac's derived BGP; the ten others stay production's.
    if ismember(f5names{k}, bgp_n10b.names), f5src = g_bgp_n10b; else, f5src = pprod(f5names{k}); end
    set_param_value(tw, f5src);
    d = abs(pval(tw) - f5src);"""),

# --------------------------------------------------------------------------------------
# 5. supply — TWO sites: m5names (all seven, inside a 60-name bulk loop) and l2map.
# --------------------------------------------------------------------------------------
 ('auspac/blocks/supply.m',
  """m5worst = 0; m5worstname = '';
for k = 1:numel(m5names)
    tw = ['au_' m5names{k}];
    assignp(tw, pprod(m5names{k}));
    d = abs(pval(tw) - pprod(m5names{k}));""",
  """% ⭐⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): SEVEN of the fifty-one names below are
% the growth constants g_y/g_c/g_ib/g_ih/g_g/g_x/g_m, and they take the AUSPAC's own derived
% balanced-growth rate (~0.5526 %/q) rather than production's 0.75. They sit inside this cell array
% rather than in a direct call, which is why the first wiring pass missed them and aggregate()
% refused the build. The name set is auspac_bgp_rate's own `det.names`, shared with the five other
% builders so it cannot drift. DERIVED, NEVER TYPED — typing 0.556 re-creates the defect at the
% next window revision. ⛔ The AU_G_IAD and AU_G_QNM history seams below are NOT touched: those are
% varexos whose HISTORY is production's constant by the S2/S10 rulings, and they still read pprod.
[g_bgp_n10b, bgp_n10b] = auspac_bgp_rate();
m5worst = 0; m5worstname = '';
for k = 1:numel(m5names)
    tw = ['au_' m5names{k}];
    if ismember(m5names{k}, bgp_n10b.names), m5src = g_bgp_n10b; else, m5src = pprod(m5names{k}); end
    assignp(tw, m5src);
    d = abs(pval(tw) - m5src);"""),
 ('auspac/blocks/supply.m',
  """for k = 1:size(l2map,1)
    set_param_value(l2map{k,2}, pprod(l2map{k,1}));
    d = abs(pval(l2map{k,2}) - pprod(l2map{k,1}));
    if d > l2worst, l2worst = d; l2worstname = l2map{k,2}; end
end
% ⭐ CONTROL L2-C2 -- the three coefficients are production's, READ not typed.""",
  """for k = 1:size(l2map,1)
    % ROW N1.0b / R69: g_y and g_ib take the auspac's derived BGP; delta_k stays production's.
    if ismember(l2map{k,1}, bgp_n10b.names), l2src = g_bgp_n10b; else, l2src = pprod(l2map{k,1}); end
    set_param_value(l2map{k,2}, l2src);
    d = abs(pval(l2map{k,2}) - l2src);
    if d > l2worst, l2worst = d; l2worstname = l2map{k,2}; end
end
% ⭐ CONTROL L2-C2 -- each of the three landed its OWN source, READ not typed: au_delta_k
% production's, au_g_y and au_g_ib the auspac's derived BGP (ROW N1.0b / R69)."""),

# --------------------------------------------------------------------------------------
# 6. auspac_baseline — the guard that makes R69 hold BY CONSTRUCTION rather than by coincidence.
# --------------------------------------------------------------------------------------
 ('auspac/parity/auspac_baseline.m',
  """        gder.(TRENDS{k}) = g;
        X0(:, j) = Xterm(last).data(j) + g * (1:T)';
    end
    if strcmp(wdrded, 'bgp')""",
  """        gder.(TRENDS{k}) = g;
        X0(:, j) = Xterm(last).data(j) + g * (1:T)';
    end
    % ⭐⭐⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464) — BUILD TIME AND BASELINE TIME
    % CANNOT DIVERGE, AND NOTHING USED TO CHECK IT. The compiled `au_g_*` are set by the block
    % builders from `auspac_bgp_rate`; the projection extends the trends from `gder` just above.
    % Those are two encodings of the SAME rate, they never met, and for seven weeks the constant
    % sat at production's 0.75 while the extrapolation ran at ~0.556. `AU_K_DW_G`'s fixed point is
    % `growth(AU_IH) - au_g_ih/100`, so the disagreement parked it at -0.0019 and that CONSTANT
    % entered the accumulating `AU_Q_NM_DEM_L` every quarter — a linear drift by construction, and
    % the whole of the baseline's non-closure (ROW_N1.5.md / N1.6).
    % ⚠ It reads the dbase THIS function derived from, so the two cannot differ by sample. The
    % `terminal` regime has no auspac_bgp_rate counterpart and is skipped rather than approximated.
    if any(strcmp(effreg, {'rba', 'full'}))
        if strcmp(effreg, 'rba'), r69reg = 'rba'; else, r69reg = 'derived'; end
        r69proj = 100 * (gder.AU_EFF_L + gder.AU_LSUP_L);
        r69rate = auspac_bgp_rate(dbase_full, r69reg);
        assert(abs(r69rate - r69proj) < 1e-12, ...
               ['auspac_baseline (ROW N1.0b / R69): auspac_bgp_rate returns %.9f %%/q but this ' ...
                'projection extends the trends at %.9f %%/q. They must be the same routine''s ' ...
                'answer — see auspac/blocks/auspac_bgp_rate.m, which exists to reproduce THIS ' ...
                'recipe exactly.'], r69rate, r69proj);
        r69par = M_.params(strcmp(M_.param_names, 'au_g_y'));
        assert(abs(r69par - r69proj) < 1e-10, ...
               ['auspac_baseline (ROW N1.0b / R69): the COMPILED au_g_y is %.9f %%/q but this ' ...
                'projection extends the trends at %.9f %%/q. THAT DISAGREEMENT IS THE DEFECT ' ...
                'R69 RULES OUT — it parks AU_K_DW_G at growth(AU_IH) - au_g_ih/100 and puts a ' ...
                'linear drift into the accumulating AU_Q_NM_DEM_L. The constants are set at ' ...
                'BUILD time by the block builders, so re-run the pilot rather than patching ' ...
                'M_.params here: a runtime mutation is wiped by the next dynare() call.'], ...
               r69par, r69proj);
    end
    if strcmp(wdrded, 'bgp')"""),
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', required=True)
    ap.add_argument('--revert', action='store_true')
    a = ap.parse_args()
    touched = {}
    pairs = [(f, b, x) for f, x, b in EDITS] if a.revert else EDITS
    for i, (rel, old, new) in enumerate(pairs, 1):
        p = pathlib.Path(a.root) / rel
        s = touched.get(p, p.read_text())
        n = s.count(old)
        if n != 1:
            sys.exit(f'apply_N1_0b_A: anchor {i} ({rel}) matched {n} times (expected 1) — REFUSING, '
                     f'nothing written.')
        touched[p] = s.replace(old, new)
    for p, s in touched.items():
        p.write_text(s)
    print(f'apply_N1_0b_A: {"REVERTED" if a.revert else "APPLIED"} {len(EDITS)}/{len(EDITS)} '
          f'anchors across {len(touched)} files')


if __name__ == '__main__':
    main()
