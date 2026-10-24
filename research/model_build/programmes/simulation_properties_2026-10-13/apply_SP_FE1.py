#!/usr/bin/env python3
"""apply_SP_FE1.py -- ROW SP.FE1 (R330's forecast re-run, register §1.-997): CUT-AWARENESS for walls the SP rows added after the 10-01 harness made the
early-origin builds cut-aware (E1). Under AUSPAC_DATA_END a truncated build aborted at: SP.P3's and SP.P6's '> 100 panel quarters' floors (now
auspac_min_obs(100), the E1 helper: unchanged when the variable is unset) and SP.M8's fixed June-2025 capital anchor (now the June quarter of the LATEST
benchmark year the panel holds -- 2025 on the full data, so inert on the record; under a cut, the benchmark a real-time build would have seen).
Inert on the record (C1: the 2026Q2 launch reproduces bit-identically). Usage: apply_SP_FE1.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_FE1: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD = 'data/build_dbase.m'
rep(BD, "assert(sum(isfinite(AU_PQ_NM)) > 100, 'build_dbase ROW SP.P3:", "assert(sum(isfinite(AU_PQ_NM)) > auspac_min_obs(100), 'build_dbase ROW SP.P3:")
rep(BD, "assert(sum(isfinite(twi)) > 100, 'build_dbase ROW SP.P6:", "assert(sum(isfinite(twi)) > auspac_min_obs(100), 'build_dbase ROW SP.P6:")
rep(BD, "m8_a = find(mk == 2025*4 + 1, 1);   % 2025Q2, the June 2025 benchmark\n"
        "assert(~isempty(m8_a) && any(m8_C.year == 2025), 'build_dbase ROW SP.M8: no 2025Q2 panel quarter or no 2025 sector stock');\n"
        "m8_v = @(col) m8_C.(col)(m8_C.year == 2025) / M_PER_BN;\n",
        "% ROW SP.FE1 (register §1.-997): the anchor is the June quarter of the LATEST benchmark year the panel holds (2025 on the full data -- unchanged;\n"
        "% under AUSPAC_DATA_END the benchmark a real-time build would have seen, never a later one).\n"
        "m8_Y = max(m8_C.year(ismember(m8_C.year*4 + 1, mk)));\n"
        "m8_a = find(mk == m8_Y*4 + 1, 1);   % the June benchmark quarter (2025Q2 on the record)\n"
        "assert(~isempty(m8_a), 'build_dbase ROW SP.M8: no benchmark-year June quarter inside the panel');\n"
        "m8_v = @(col) m8_C.(col)(m8_C.year == m8_Y) / M_PER_BN;\n")
rep(BD, "assert(sum(h5_ok) >= 100 && h5_c < 1e-12, 'build_dbase ROW SP.H5: the A$ commodity identity misses its history by %.3e', h5_c);",
        "assert(sum(h5_ok) >= auspac_min_obs(100) && h5_c < 1e-12, 'build_dbase ROW SP.H5: the A$ commodity identity misses its history by %.3e (or covers %d quarters)', h5_c, sum(h5_ok));   % SP.FE1: cut-aware floor")
rep(BD, "assert(sum(h7_ok) >= 100 && h7_c < 1e-12,", "assert(sum(h7_ok) >= auspac_min_obs(100) && h7_c < 1e-12,")   # SP.FE1: cut-aware floor
rep(BD, "assert(sum(spc1_ok) >= 100 && all(", "assert(sum(spc1_ok) >= auspac_min_obs(100) && all(")   # SP.FE1: cut-aware floor
rep('blocks/consumption.m', "assert(abs(mean(wb_net(wb_ok))) < 1e-3, 'P53 K6: the netted wage-bill object is not mean-zero on the dbase.');",
        "[fe1_k0, ~] = auspac_data_end();   % SP.FE1 (register §1.-997): a full-sample construction property; under AUSPAC_DATA_END a sub-sample mean is REPORTED, not walled\n"
        "assert(isfinite(fe1_k0) || abs(mean(wb_net(wb_ok))) < 1e-3, 'P53 K6: the netted wage-bill object is not mean-zero on the dbase.');")
rep('blocks/h2b2_mining_scale.m', "E.T = numel(ya); assert(E.T >= 20, 'h2b2_mining_scale: only %d complete financial years', E.T);",
        "E.T = numel(ya); fe1_fy = max(10, 20 - floor((100 - auspac_min_obs(100))/4));   % SP.FE1: 20 on the record; shifted by the years a cut removes, floor 10\n"
        "assert(E.T >= fe1_fy, 'h2b2_mining_scale: only %d complete financial years (need %d)', E.T, fe1_fy);")
for rel, n in (('parity/tot_parking.m', 6), ('parity/govt_shock.m', 2), ('parity/cutover_package.m', 4)):   # SP.FE1: the pilot's parity exercises on R180's route
    s0 = E.get(rel) or (root / rel).read_text(encoding='utf-8'); k = s0.count('simul_backward_model(')
    assert k == n, 'apply_SP_FE1: %s has %d bare calls, expected %d' % (rel, k, n)
    E[rel] = s0.replace('simul_backward_model(', 'auspac_simul_bw(') + '\n% SP.FE1 (register §1.-997): every simulation here goes through auspac_simul_bw (R180, the production backward route).\n'
if DRY: print('apply_SP_FE1: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_FE1: edited', root / rel)
