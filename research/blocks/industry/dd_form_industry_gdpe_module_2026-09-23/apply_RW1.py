#!/usr/bin/env python3
"""apply_RW1.py -- ROW RW1 (ROW_RW1_SPEC.md): the real-wage level anchor joins the launch rebase. Anchors asserted once; a sentinel."""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
SENT = 'ROW RW1 (register 1.-559)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_RW1: {rel} already carries the sentinel')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1: sys.exit(f'apply_RW1: {rel}: anchor for {what} found {n} times')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_RW1: edited {rel}')
edit('blocks/wages.mod', [
    ('\nres_AU_W_O\n', '\nres_AU_W_O\nAU_RW_REB   // ' + SENT + ': the real-wage level rebase, 0 on history, the launch-window mean on the projection (auspac_baseline)\n', 'varexo'),
    ('  AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_LAB - au_wage_tar_const;   // ROW 11.26',
     '  AU_RW_L = log(AU_W) - log(AU_PQ_NM) - AU_PROD_LAB - au_wage_tar_const - AU_RW_REB;   // ' + SENT + ': - the launch rebase (0 on history). ROW 11.26', 'the identity'),
])
edit('blocks/wages.m', [("dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_LAB.data ...\n",
     "dbase.AU_RW_REB = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_RW_REB');   % " + SENT + ": 0 on history, so this history is unchanged\n"
     "dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_LAB.data ...\n", 'the RW_L history')])
edit('parity/auspac_baseline.m', [(
    "        fprintf('  %-14s D = %+8.4f  mode %s  add-factor = %+.6f on %s\\n', RB{k,2}, D, RB{k,4}, af, RB{k,1});\n    end\nend\n",
    "        fprintf('  %-14s D = %+8.4f  mode %s  add-factor = %+.6f on %s\\n', RB{k,2}, D, RB{k,4}, af, RB{k,1});\n    end\n"
    "    % " + SENT + " (the principal's ruling (1), register 1.-557): the REAL-WAGE LEVEL ANCHOR joins the rebase. AU_RW_REB (0 on history) takes the\n"
    "    % launch-window mean of the history AU_RW_L on the projection, so the wage ECM, the employment target's CES leg and MCE's referenced leg all\n"
    "    % read the gap against the LAUNCH real wage. Data check (ROW_RW1_SPEC.md): most of the +5.4 %% launch-window gap is the DFD stand-in\n"
    "    % deflator's drift against producer prices (GDP-deflated: -1.6 %%), not labour-cost excess to be corrected in a year.\n"
    "    jrw = find(strcmp(exon, 'AU_RW_REB'), 1);\n"
    "    if ~isempty(jrw)\n"
    "        Drw = mean(dbase_full{'AU_RW_L'}(wfirst:last).data);\n"
    "        assert(isfinite(Drw), 'auspac_baseline ROW RW1: no finite launch-window AU_RW_L');\n"
    "        X0(:, jrw) = Drw;\n"
    "        fprintf('  %-14s D = %+8.4f  the real-wage level rebase (ROW RW1) on AU_RW_REB\\n', 'AU_RW_L', Drw);\n"
    "    end\nend\n", 'the end of the rebase block')])
print('apply_RW1: done')
