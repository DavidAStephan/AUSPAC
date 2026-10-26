#!/usr/bin/env python3
"""apply_SP_DN8.py -- ROW SP.DN8 (R349, register §1.-1038; PREREG_SP_D.md; SCOPE_SP_D_N3_N8.md N8): AU_PCOM_GAP's history is the live identity on the data,
AU_PCOM_L - AU_PCOM_BAR (zero under the bar = level convention, build_dbase.m), not the AR(0.90) proxy run on AU_DPCOM (R272: history = actual data).
Edits blocks/mining.m ONLY, behind a switch (AUSPAC_DN8_PCOM_GAP, default ON; '0' reproduces the record -- control C0). Nothing in any .mod changes.
Controls added in the block: P1 (the stored series equals L - BAR over the WHOLE series, max 0.0, none NaN where an input is finite), P2 (the minted
h_pac_mining_* vector equals the PRIOR run's mining_block_report.txt to 1e-15 -- scope fact 2, the mint does not read data), P3a (pe_eval_names lists
AU_PCOM_GAP before pac_expectation_pac_mining -- scope fact 1, the joint model's evaluated history is the identity; the numeric half of P3, the baseline's
evaluated AU_PCOM_GAP and res_AU_IB_M against the BEFORE run, is a DIGEST read). The anchor edits restate, never delete, the superseded comment.
Hand act at landing (not done here): retire the CONVENTION | AU_PCOM_GAP row of aux/identity_history_pin.txt (it will read 0.0 against its 4.826e-01 ceiling).
Independent of every other SP.D script (mining.m anchors disjoint from SP.DN3's). Usage: apply_SP_DN8.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_DN8: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
MM = 'blocks/mining.m'
sm = (root / MM).read_text(encoding='utf-8')
assert 'ROW SP.DN8' not in sm, 'apply_SP_DN8: sentinel present'
rep(MM, "dbase.AU_PCOM_GAP = dseries(g, dbase.dates(1), 'AU_PCOM_GAP');\n"
        "assert(std(dbase.AU_PCOM_GAP.data(isfinite(dbase.AU_PCOM_GAP.data))) > 0, ...\n"
        "    'AU_PCOM_GAP has no variation -- it would mint a loading of exactly zero');\n",
        "% ⭐ ROW SP.DN8 (R349, register §1.-1038; PREREG_SP_D.md): THE HISTORY IS THE LIVE IDENTITY ON THE DATA. [superseded 2026-10-27, row SP.DN8] the AR(0.90) proxy above\n"
        "% (the lines from `rho_pg` to `g - mean(g)`) and its \"mints a loading of exactly zero\" rationale: (1) the joint model already uses the identity -- pe_eval_names lists\n"
        "% AU_PCOM_GAP (\"DEFINITIONAL in the joint model\") ahead of pac_expectation_pac_mining, so the baseline inversion, the launch state and res_AU_IB_M are computed on the zero\n"
        "% gap (control P3a below); (2) the mint reads the companion's parameters, not data (control P2 below); the AR history fed only the NLS native fit, a comparator whose speeds are\n"
        "% ported over it unconditionally. Check H's CONVENTION row (identity_history_pin.txt) recorded this tension. AUSPAC_DN8_PCOM_GAP=0 keeps the proxy (control C0).\n"
        "dn8_on = ~strcmp(getenv('AUSPAC_DN8_PCOM_GAP'), '0');\n"
        "if dn8_on\n"
        "    g = dbase.AU_PCOM_L.data - dbase.AU_PCOM_BAR.data;   % the identity on the data (build_dbase.m: BAR = L, so exactly zero where both are finite)\n"
        "end\n"
        "dbase.AU_PCOM_GAP = dseries(g, dbase.dates(1), 'AU_PCOM_GAP');\n"
        "if dn8_on\n"
        "    % ⭐ CONTROL SP.DN8-P1 -- the WHOLE stored series equals the identity (not only the indices the lines above wrote), to 0.0, and no NaN where both inputs are finite.\n"
        "    dn8_L = dbase.AU_PCOM_L.data; dn8_B = dbase.AU_PCOM_BAR.data; dn8_S = dbase.AU_PCOM_GAP.data; dn8_f = isfinite(dn8_L) & isfinite(dn8_B);\n"
        "    assert(any(dn8_f) && all(isfinite(dn8_S(dn8_f))) && all(isnan(dn8_S(~dn8_f))), 'mining ROW SP.DN8 (P1): AU_PCOM_GAP is not finite exactly where AU_PCOM_L and AU_PCOM_BAR are both finite');\n"
        "    assert(max(abs(dn8_S(dn8_f) - (dn8_L(dn8_f) - dn8_B(dn8_f)))) == 0, 'mining ROW SP.DN8 (P1): AU_PCOM_GAP is not AU_PCOM_L - AU_PCOM_BAR');\n"
        "    % ⭐ CONTROL SP.DN8-P3a -- scope fact 1: the joint model's evaluated history is the identity because pe_eval_names puts AU_PCOM_GAP BEFORE the mining expectation.\n"
        "    if isempty(which('pe_eval_names')), addpath(fullfile(fileparts(mfilename('fullpath')), '..')); end\n"
        "    dn8_pe = pe_eval_names(); dn8_ia = find(strcmp(dn8_pe, 'AU_PCOM_GAP')); dn8_ib = find(strcmp(dn8_pe, 'pac_expectation_pac_mining'));\n"
        "    assert(isscalar(dn8_ia) && isscalar(dn8_ib) && dn8_ia < dn8_ib, 'mining ROW SP.DN8 (P3a): pe_eval_names no longer evaluates AU_PCOM_GAP before pac_expectation_pac_mining -- fact 1 fails, STOP');\n"
        "    fprintf('mining ROW SP.DN8: AU_PCOM_GAP history = AU_PCOM_L - AU_PCOM_BAR (max |gap| %.1e over %d quarters; the proxy had sd %.4f); P1 and P3a pass\\n', max(abs(dn8_S(dn8_f))), nnz(dn8_f), std(g(dn8_f)));\n"
        "else\n"
        "    assert(std(dbase.AU_PCOM_GAP.data(isfinite(dbase.AU_PCOM_GAP.data))) > 0, ...\n"
        "        'AU_PCOM_GAP has no variation -- it would mint a loading of exactly zero');\n"
        "end\n")
# P2: the minted vector against the PRIOR run's report, read BEFORE it is rewritten.
rep(MM, "fid = fopen('mining_block_report.txt', 'w');\n",
        "% ⭐ CONTROL SP.DN8-P2 (R349) -- scope fact 2: the PAC mint does not read data, so the minted h_pac_mining_* vector must equal the PRIOR run's report (read here, before it is\n"
        "% rewritten below) to 1e-15 (the report prints %+.16f). A failure means the h-vector DID depend on the AU_PCOM_GAP history: STOP. Retire this control when a later row legitimately re-mints.\n"
        "if isfile('mining_block_report.txt')\n"
        "    dn8_txt = fileread('mining_block_report.txt'); dn8_w = 0; dn8_n = 0;\n"
        "    for i = 1:numel(M_.param_names)\n"
        "        nm = M_.param_names{i};\n"
        "        if startsWith(nm, 'h_pac_mining')\n"
        "            dn8_t = regexp(dn8_txt, ['\\n\\s*' nm '\\s*=\\s*([-+0-9.eE]+)'], 'tokens', 'once');\n"
        "            assert(~isempty(dn8_t), 'mining ROW SP.DN8 (P2): the prior report carries no %s', nm);\n"
        "            dn8_w = max(dn8_w, abs(M_.params(i) - str2double(dn8_t{1}))); dn8_n = dn8_n + 1;\n"
        "        end\n"
        "    end\n"
        "    assert(dn8_n >= 5 && dn8_w < 1e-15, 'mining ROW SP.DN8 (P2): the minted h_pac_mining vector moved by %.3e over %d names against the prior report -- the mint READS the gap history, STOP', dn8_w, dn8_n);\n"
        "    fprintf('mining ROW SP.DN8 (P2): minted h_pac_mining_* (%d names) equal the prior report, max |diff| %.1e\\n', dn8_n, dn8_w);\n"
        "end\n"
        "fid = fopen('mining_block_report.txt', 'w');\n")
if DRY: print('apply_SP_DN8: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_DN8: edited', root / rel)
