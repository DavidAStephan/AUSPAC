#!/usr/bin/env python3
"""apply_DB3_2.py -- ROW DB3.2 (register §1.-742): the SCRATCH ULC-markup price target, as the class writes it (FR-BDF wp736 eq. 38: a markup
over trend unit labour cost), built in a CLONE ONLY for the R-DB7 comparison. Measurement, not a candidate row: no recalibration, no
mini, no battery. Edits (each anchor asserted once; sentinel ROW DB3.2):
  prices.mod   the live target identity  AU_PQ_tmp = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res  ->  log(AU_W) - AU_PROD_LAB + au_pq_markup_c + res
               (AU_PROD_LAB = the supply block's trend labour productivity, the dd block's own ULC concept, prices.mod:867); the new
               parameter au_pq_markup_c declared beside au_pq_o_drift
  prices.m     the data construction of the target (dbase.AU_PQ_tmp) follows, with the markup constant = the sample mean of
               log(AU_PQ_NM) - (log(AU_W) - AU_PROD_LAB) over the finite observations (normalised on the data, printed); set on M_ after dynare()
  simulation/estimation/prices/model.inc  the cherrypicked identity, kept consistent with the block
The companion law of AU_PQ_O (drift au_piss_au/100, AR 0) is unchanged: trend ULC grows at pi_ss on the BGP as the price-level path does.
Usage: apply_DB3_2.py --root <auspac dir> [--dry]"""
import sys, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'auspac')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
def edit(rel, pairs):
    p = os.path.join(root, rel); s = open(p).read(); assert 'ROW DB3.2' not in s, f'sentinel in {rel}'
    for a, b in pairs:
        n = s.count(a); assert n == 1, f'{rel}: anchor found {n} times: {a[:60]}'
        s = s.replace(a, b)
    if not dry: open(p, 'w').write(s)
edit('blocks/prices.mod', [
    ("  AU_PQ_tmp = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O;\n",
     "  AU_PQ_tmp = log(AU_W) - AU_PROD_LAB + au_pq_markup_c + res_AU_PQ_O;   // ROW DB3.2 (SCRATCH, register §1.-742): the class's ULC-markup target (FR-BDF eq. 38 form)\n"),
    ("au_pq_o_drift\nau_pq_o_ar_L1\n", "au_pq_o_drift\nau_pq_o_ar_L1\nau_pq_markup_c\n"),
    ("au_pq_o_ar_L1      = 0.0;       // ROW 11.14: IMPOSED = 0, same identity\n",
     "au_pq_o_ar_L1      = 0.0;       // ROW 11.14: IMPOSED = 0, same identity\nau_pq_markup_c     = 0.0;       // ROW DB3.2 (SCRATCH): the log markup over trend ULC, set in prices.m from the sample mean\n"),
])
edit('blocks/prices.m', [
    ("dbase.AU_PQ_tmp = log(dbase.AU_PQ_NM);   % the O-target block is written in logs\n",
     "c_markup = mean(log(dbase.AU_PQ_NM.data(isfinite(dbase.AU_PQ_NM.data) & isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PROD_LAB.data))) - (log(dbase.AU_W.data(isfinite(dbase.AU_PQ_NM.data) & isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PROD_LAB.data))) - dbase.AU_PROD_LAB.data(isfinite(dbase.AU_PQ_NM.data) & isfinite(dbase.AU_W.data) & isfinite(dbase.AU_PROD_LAB.data))));   % ROW DB3.2 (SCRATCH): the sample-mean log markup\n"
     "dbase.AU_PQ_tmp = log(dbase.AU_W) - dbase.AU_PROD_LAB + c_markup;   % ROW DB3.2 (SCRATCH): the ULC-markup target in the data; was log(dbase.AU_PQ_NM)\n"
     "fprintf('ROW DB3.2 SCRATCH: au_pq_markup_c = %.10f (sample-mean log markup over trend ULC)\\n', c_markup);\n"),
    ("set_param_value('au_pq_o_ar_L1', 0);\n", "set_param_value('au_pq_o_ar_L1', 0);\nset_param_value('au_pq_markup_c', c_markup);   % ROW DB3.2 (SCRATCH)\n"),
])
edit('simulation/estimation/prices/model.inc', [("AU_PQ_O = res_AU_PQ_O+log(AU_PQ_NM)-AU_PQ_NM_CYC/100;", "AU_PQ_O = res_AU_PQ_O+log(AU_W)-AU_PROD_LAB+au_pq_markup_c;   // ROW DB3.2 (SCRATCH)")])
print(f'apply_DB3_2: {"DRY RUN -- " if dry else ""}3 files edited under {root}')
