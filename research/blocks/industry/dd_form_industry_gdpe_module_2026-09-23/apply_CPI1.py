#!/usr/bin/env python3
"""apply_CPI1.py -- ROW CPI1 (ROW_CPI1_SPEC.md, built-as section). Anchors asserted once; a sentinel.
Built as: the anchor catch-up on HEADLINE CPI as a whole (the core-only form of the spec left -1.09 % at Q200: food, energy and rent read
the anchor too)."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
SENT = 'ROW CPI1 (register 1.-558)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_CPI1: {rel} already carries the sentinel')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1: sys.exit(f'apply_CPI1: {rel}: anchor for {what} found {n} times')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_CPI1: edited {rel}')


LAW_COMMENT = ("  // " + SENT + ": headline CPI carries the inflation anchor catch-up (target - AU_PIBAR) that every convention price level carries,\n"
               "  // so its level moves with the VA deflator and the level-anchored consumer price on a permanent target shift (it was 4.9 % below\n"
               "  // at Q200 -- the principal ruling, register 1.-557). Applied to the WHOLE headline: core, food, energy and rent all read the anchor.\n")
edit('blocks/prices.mod', [('  diff(log(AU_PQ)) = AU_PI_AU/100\n  + res_AU_PQ_C;\n',
                            LAW_COMMENT + '  diff(log(AU_PQ)) = (AU_PI_AU + AU_PITAR_DEV + au_piss_au - AU_PIBAR)/100\n  + res_AU_PQ_C;\n', 'the headline CPI level law')])
edit('blocks/prices.m', [("rhs_c = dbase.AU_PI_AU.data/100;\n",
                          "rhs_c = (dbase.AU_PI_AU.data + pval('au_piss_au') - Bq)/100;   % " + SENT + ": + the anchor catch-up (AU_PITAR_DEV = 0 on history); law = history\n", 'rhs_c')])
lr = R / 'probes/lr_probe.m'
if "case 'cpi_rel_va'" not in lr.read_text():
    edit('probes/lr_probe.m', [
        ("                'AU_W_G_GAP','AU_NFA_GDP','AU_SD_GDP'}, NaN, NaN, 'report');   % ⭐ ROW W0.1/N2.1\n  otherwise   % LR3",
         "                'AU_W_G_GAP','AU_NFA_GDP','AU_SD_GDP','cpi_rel_va'}, NaN, NaN, 'report');   % ⭐ ROW W0.1/N2.1; cpi_rel_va ROW CPI1\n  otherwise   % LR3", 'LR4 report list'),
        ("  case 'real_wage'                                                                % 100*dlog(W/PQ_NM)\n",
         "  case 'cpi_rel_va'   % " + SENT + ": headline CPI against the VA deflator, 100*dlog(PQ/PQ_NM) -- REPORT on the LR4 arm\n"
         "    unit = '%';  ok = has('AU_PQ','AU_PQ_NM'); if ok, x = dl('AU_PQ') - dl('AU_PQ_NM'); end\n"
         "  case 'real_wage'                                                                % 100*dlog(W/PQ_NM)\n", 'lr_obj case')])
print('apply_CPI1: done')
