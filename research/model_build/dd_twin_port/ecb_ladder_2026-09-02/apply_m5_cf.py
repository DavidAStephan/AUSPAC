#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_m5_cf.py -- LADDER ROW M5, ARM CF (the counterfactual). Adds production's absent CPI-
level ECM leg (au_pac.mod:3063's b_ECM_pc term) to the TWIN's AU_PI_C, as its own residual-free
identity AU_P_C_STAR_L (au_pac.mod:2306 term for term). Applies ONLY to $SCR/dd_twin/blocks/
prices.mod and prices.m -- E1-E8 exactly as STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md Sec1 PART(b)'s
own edit table gives them, plus EX1/EX2 (see below). Every anchor asserted to occur EXACTLY ONCE;
DRY RUN by default, --apply to write. Prereg: PREREG_M5_TWIN_CPI_PERMANENT.md.

⚠ RUN ONLY AGAINST A SCRATCH ($SCR/dd_twin/blocks/{prices.mod,prices.m}), NEVER the real repo's
dd_twin/. The coder's own dry-run check (this file's __main__ guard, invoked with --check-real)
runs read-only against the REAL repo purely to demonstrate the eight anchors count 1 each there
too (spec's ladder-build discipline, item 5) -- it NEVER writes, regardless of --apply, when
pointed at the real repo path (see the REFUSE_REAL_WRITE guard below).

⚠ EX1/EX2 -- TWO EDITS BEYOND THE SPEC'S OWN E1-E8 TABLE, DISCLOSED HERE BECAUSE THE TABLE OMITS
THEM AND THE MODEL DOES NOT COMPILE WITHOUT THEM. au_pc_ecm is a NEW parameter (E1's equation and
E4's port_pc struct both read/assign it) but nowhere in E1-E8 is it DECLARED in prices.mod's
`parameters` block or given a placeholder VALUE -- Dynare would abort at parse time with "unknown
symbol au_pc_ecm". Per this build's own governing instructions ("a new parameter is declared,
valued and commented with its provenance ... in the same script"), EX1 declares it beside its four
port_pc siblings (au_pc_rho/omega/w_nm/w_nmk/gst) and EX2 gives it the PLACEHOLDER value 0.0300 --
production's own b_ECM_pc (au_pac.mod:3953, CALIBRATED-DISCLOSED) -- commented PORT, overwritten
at runtime by prices.m's existing PQ1-E assert-then-apply loop (`for fn = fieldnames(port_pc)'`,
prices.m:1936-1942) from `pprod('b_ECM_pc')`, exactly as au_pc_gst already is. Every anchor below
is asserted EXACTLY ONCE, same discipline as E1-E8.
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))   # $SCR when invoked via the symlinked
                                                          # research/ path (see m4_scratch_build.sh's
                                                          # own PATH-RESOLUTION FINDING) -- purely
                                                          # syntactic os.path.abspath, never realpath
PM   = os.path.join(REPO, 'dd_twin', 'blocks', 'prices.mod')
PY   = os.path.join(REPO, 'dd_twin', 'blocks', 'prices.m')
APPLY = '--apply' in sys.argv
CHECK_REAL = '--check-real' in sys.argv
REAL_REPO = '/Users/davidstephan/Documents/AUSPAC'

if CHECK_REAL:
    # Read-only anchor census against the REAL repo's shipped blocks -- NEVER writes, regardless
    # of --apply, because REPO is overridden below and no open(..., 'w') is reachable this path.
    REPO = REAL_REPO
    PM = os.path.join(REPO, 'dd_twin', 'blocks', 'prices.mod')
    PY = os.path.join(REPO, 'dd_twin', 'blocks', 'prices.m')
    APPLY = False

def sub(s, old, new, count_only=False):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    if count_only:
        return s
    return s.replace(old, new)

pm = open(PM, encoding='utf-8').read()
py = open(PY, encoding='utf-8').read()

# ================================================================================================
# EX1/EX2 (declared above __main__ docstring): the two edits the spec's own E-table omits, without
# which the model cannot compile. Applied FIRST so E1/E4 land on a tree that already declares and
# values au_pc_ecm.
# ================================================================================================
pm = sub(pm,
"au_pc_gst\n// ⭑ STAGE 1",
"au_pc_gst\n"
"// ⭐ LADDER ROW M5 ARM CF (2026-09-06, STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md Sec1 PART(b), EX1):\n"
"// the CPI-level ECM leg's own coefficient, PORT of production's b_ECM_pc (au_pac.mod:3953).\n"
"// Declared beside its four port_pc siblings so prices.m's existing PQ1-E loop\n"
"// (`for fn = fieldnames(port_pc)'`) picks it up with NO new machinery.\n"
"au_pc_ecm\n"
"// ⭑ STAGE 1")
pm = sub(pm,
"au_pc_gst     = 0.05;",
"au_pc_gst     = 0.05;\n"
"// ⭐ LADDER ROW M5 ARM CF (EX2): PLACEHOLDER = production's b_ECM_pc (au_pac.mod:3953,\n"
"// CALIBRATED-DISCLOSED), overwritten by prices.m's PQ1-E set_param_value loop from\n"
"// pprod('b_ECM_pc') and asserted <1e-3 relative against this literal -- same convention as\n"
"// the four lines immediately above. PORT, never re-estimated (STAGE_SPEC §0 I).\n"
"au_pc_ecm     = 0.0300;")

# ================================================================================================
# E1 -- the new equation term (blocks/prices.mod)
# ================================================================================================
pm = sub(pm,
"          + au_pc_gst*AU_TAU_GST_GAP",
"          + au_pc_gst*AU_TAU_GST_GAP\n"
"          + au_pc_ecm*(AU_P_C_STAR_L(-1) - AU_P_C_L(-1))")

# ================================================================================================
# E2 -- the new AU_P_C_STAR_L identity, inserted ABOVE [name='AU_PI_C'] (blocks/prices.mod)
# ================================================================================================
pm = sub(pm,
"  [name='AU_PI_C']",
"  // ⭐ LADDER ROW M5 ARM CF (E2): au_pac.mod:2306's p_C_star_level, term for term.\n"
"  // Residual-free (production's def_p_C_star_level carries no shock either); every term\n"
"  // PERCENT, no bridge (asserted structurally by C-M6, a regexp over this block, not by the\n"
"  // number it produces).\n"
"  [name='AU_P_C_STAR_L']\n"
"  AU_P_C_STAR_L = (1 - au_pc_omega)*AU_P_QNM_L + au_pc_omega*AU_P_M_NE_L;\n\n"
"  [name='AU_PI_C']")

# ================================================================================================
# E3 -- var declaration (blocks/prices.mod)
# ================================================================================================
pm = sub(pm,
"AU_PI_C\nAU_PI_AU_CORE\nAU_PI_AU",
"AU_PI_C\nAU_P_C_STAR_L\nAU_PI_AU_CORE\nAU_PI_AU")

# ================================================================================================
# E4 -- prices.m: port_pc struct gains au_pc_ecm, READ never typed
# ================================================================================================
py = sub(py,
"    'au_pc_gst',    pprod('alpha_GST'));",
"    'au_pc_gst',    pprod('alpha_GST'), ...\n"
"    'au_pc_ecm',    pprod('b_ECM_pc'));")

# ================================================================================================
# E5 -- RULE 15: the new endogenous name in the SAME edit as its equation (blocks/prices.m)
# ================================================================================================
py = sub(py,
"     'AU_PI_IH', 'AU_P_IH_L', 'AU_P_IH_STAR_L', 'AU_P_C_L', ...",
"     'AU_PI_IH', 'AU_P_IH_L', 'AU_P_IH_STAR_L', 'AU_P_C_L', 'AU_P_C_STAR_L', ...")

# ================================================================================================
# E6 + E7 -- ONE atomic substitution (blocks/prices.m). Applied as a single block, not three
# independent line patches, because pic and pcl become a JOINT recursion (pic reads pcl(-1) via
# the new ECM term, pcl reads pic) -- splicing that across separate anchors risks a malformed
# `if/else/end` shape that cannot be verified without running MATLAB (this build's own
# constraint). The REPLACED text is the whole `pic(1:i0ag)=Bq(i0ag); ... for t=i0ag+1:... end`
# block (unique, asserted below); the net effect is exactly E6 ("pcstar from its own law on
# pqnml/pmnel [already full series, built earlier in this file -- lines ~380/~614], seed
# pcl(i0ag) = pcstar(i0ag)") + E7 ("the ECM term; advance pcl inside the SAME loop").
# ================================================================================================
py = sub(py,
"""pic(1:i0ag) = Bq(i0ag);                 % a PERCENT rate with SS = pibar_au; seeding at 0 would
                                        % inject a spurious -0.63 %/q the AR would carry for years
pig = dbase.AU_PI_G.data; pim = dbase.AU_PI_M.data; gst = dbase.AU_TAU_GST_GAP.data;
nag = 0;
for t = i0ag+1:numel(Bq)
    if finag(t)
        pic(t) = pval('au_pc_rho')*pic(t-1) ...
               + (1 - pval('au_pc_rho'))*( (1 - pval('au_pc_omega'))*( pval('au_pc_w_nm')*dpqnm_pct(t) ...
                                           + pval('au_pc_w_nmk')*pig(t) ) ...
                                           + pval('au_pc_omega')*pim(t) ) ...
               + pval('au_pc_gst')*gst(t);
    else
        pic(t) = pic(t-1); nag = nag + 1;
    end
end""",
"""pic(1:i0ag) = Bq(i0ag);                 % a PERCENT rate with SS = pibar_au; seeding at 0 would
                                        % inject a spurious -0.63 %/q the AR would carry for years
pig = dbase.AU_PI_G.data; pim = dbase.AU_PI_M.data; gst = dbase.AU_TAU_GST_GAP.data;
nag = 0;
% ⭐ LADDER ROW M5 ARM CF (E6): au_pac.mod:2306's p_C_star_level, VECTORIZED -- pqnml/pmnel are
% ALREADY full-series levels built earlier in this file, so no new eligibility mask is needed;
% NaN propagates through the arithmetic exactly where either input is NaN (§8.4, never flat-filled).
pcstar = (1 - pval('au_pc_omega'))*pqnml + pval('au_pc_omega')*pmnel;
% ⭐ LADDER ROW M5 ARM CF (E6 cont.): pcl SEEDED TO pcstar at the launch quarter i0ag, so the ECM
% GAP -- not the level -- is exactly zero there (C-M5; the prices.mod:1466-1469 cure for
% AU_P_M_NE_L, restated here for AU_P_C_L/AU_P_C_STAR_L).
pcl = nan(size(Bq)); pcl(i0ag) = pcstar(i0ag);
for t = i0ag+1:numel(Bq)
    if finag(t)
        pic(t) = pval('au_pc_rho')*pic(t-1) ...
               + (1 - pval('au_pc_rho'))*( (1 - pval('au_pc_omega'))*( pval('au_pc_w_nm')*dpqnm_pct(t) ...
                                           + pval('au_pc_w_nmk')*pig(t) ) ...
                                           + pval('au_pc_omega')*pim(t) ) ...
               + pval('au_pc_gst')*gst(t) ...
               + pval('au_pc_ecm')*(pcstar(t-1) - pcl(t-1));   % ⭐ E1/E7's ECM term, history-side
    else
        pic(t) = pic(t-1); nag = nag + 1;
    end
    % ⭐ LADDER ROW M5 ARM CF (E7): pcl advanced INSIDE THE SAME LOOP -- a JOINT recursion (pic
    % reads pcl(-1) above; pcl reads pic here), production's def_p_C_level term for term.
    if isfinite(pic(t)) && isfinite(Bq(t)) && isfinite(pcl(t-1))
        pcl(t) = pcl(t-1) + (pic(t) - Bq(t)) + port_pib.au_piss_au;
    else
        pcl(t) = NaN;
    end
end""")

# ================================================================================================
# E8 -- the now-duplicate flat pcl(i0pc)=0 construction is DELETED (pcl is built jointly with pic
# above); i0pc is KEPT (as i0ag) because the chk_pc law-assert immediately below still indexes
# from it (E8's own instruction: "keep the existing chk_pc law-assert ... as the check that E7's
# recursion is right"). (blocks/prices.m)
# ================================================================================================
py = sub(py,
"""i0pc = find(isfinite(pic) & isfinite(Bq), 1);
pcl  = nan(size(Bq)); pcl(i0pc) = 0;
for t = i0pc+1:numel(Bq)
    if isfinite(pic(t)) && isfinite(Bq(t)) && isfinite(pcl(t-1))
        pcl(t) = pcl(t-1) + (pic(t) - Bq(t)) + port_pib.au_piss_au;
    else
        pcl(t) = NaN;
    end
end""",
"""% ⭐ LADDER ROW M5 ARM CF (E8): [superseded here -- pcl is now built JOINTLY with pic in the loop
% above (E6/E7), not in a separate post-hoc loop]. i0pc is kept, as i0ag, purely because the
% chk_pc law-assert immediately below still indexes from it.
i0pc = i0ag;""")

# ================================================================================================
# dbase write for the new residual-free identity AU_P_C_STAR_L (same convention as AU_P_C_L
# immediately above it -- no residual dseries, since neither .mod equation carries a shock).
# ================================================================================================
py = sub(py,
"dbase.AU_P_C_L = dseries(pcl, dbase.dates(1), 'AU_P_C_L');",
"dbase.AU_P_C_L = dseries(pcl, dbase.dates(1), 'AU_P_C_L');\n"
"dbase.AU_P_C_STAR_L = dseries(pcstar, dbase.dates(1), 'AU_P_C_STAR_L');   % LADDER ROW M5 ARM CF")


# ---- EX3 (orchestrator, after the CF pilot's first run, 2026-09-06): prices.m's own AG-C1 control
# re-evaluates AU_PI_C's law from the history WITHOUT the new ECM leg and aborted the CF pilot at
# 5.883e-02. The law check must carry the leg too. One anchor: the AG-C1 block's closing lines
# (unique -- E7's own gst line is followed by the ECM term, not by `end/end/ag1 = ...`).
py = sub(py,
"               + pval('au_pc_gst')*gst(t) );\n    end\nend\nag1 = ag1(isfinite(ag1));",
"               + pval('au_pc_gst')*gst(t) ...\n               + pval('au_pc_ecm')*(pcstar(t-1) - pcl(t-1)) );   % LADDER ROW M5 ARM CF (EX3): the law check carries the ECM leg too\n    end\nend\nag1 = ag1(isfinite(ag1));")
print('[EX3] 1 anchor (AG-C1 law check carries the ECM leg; orchestrator, after CF pilot run 1)')
print('[EX1/EX2] 2 anchors (declaration + placeholder value, beyond spec E-table, load-bearing)')
print('[E1] 1 anchor; [E2] 1 anchor; [E3] 1 anchor; [E4] 1 anchor; [E5] 1 anchor; [E6] 2 anchors; [E7] 1 anchor')
if APPLY:
    open(PM, 'w', encoding='utf-8').write(pm)
    open(PY, 'w', encoding='utf-8').write(py)
    print('WRITTEN', PM, PY)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
