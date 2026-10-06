#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_11_14b.py -- LEDGER ROW 11.14, SECOND PASS (the one adjudicated fix; runs AFTER apply_11_14.py).

WHAT L75A MEASURED (research/model_build/dd_twin_port/lean/ROW_11.14.md, ROW_11_14/p1114_fwd_report.txt): backward R0 improved (D2 +1, W3e
PASS) but the forward regimes failed ON THE SOLVER ROUTE, NOT ON BOUNDEDNESS -- HY's no-shock ramp dies at rung 100
while pf_solve_pereq reaches relres 1.6e-12 on a BOUNDED path; PF eps_i is bounded and production-like but Newton
stalls at 1.31e-10. The cause is the LAUNCH STATE: AU_PQ_NM_CYC is on the launch-zero base of 1993Q1 and has
drifted to -5.94 by 2025Q4 (-13.0 in 2020), so the new EC gap starts the forward regimes ~6 % out of equilibrium.
Production never meets this -- its IRFs start at steady state. The ULC-level target had an ESTIMATED markup
constant exactly to centre its gap; the new target needs the same device for the same reason.

THE FIX: an ESTIMATED intercept au_pq_cyc_const in AU_PQ_O, set so the host's EC disequilibrium
    AU_PQ_TARGET(-1) - log AU_PQ_NM(-1) = au_pq_cyc_const + (100*au_pq_hat_tw*AU_PQ_HAT(-1) - AU_PQ_NM_CYC(-1))/100
has MEAN ZERO over the block's own rangeOLS (sample: mean(CYC - HAT) = -7.45, last -6.29 => launch gap 1.16 %, not 6.29 %).
A constant: C-1114b's growth identity is untouched, every IRF difference is untouched, production's slope is untouched.
NEW NAME, deliberately not au_price_tar_const: apply_11_14.py retires that name and re-running it must stay a NOOP.
DRY RUN by default; --apply writes. Idempotent both nesting directions. Every anchor asserted exactly once.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
PMOD = os.path.join(REPO, 'dd_twin', 'blocks', 'prices.mod')
PM   = os.path.join(REPO, 'dd_twin', 'blocks', 'prices.m')
APPLY = '--apply' in sys.argv


def sub(s, old, new, label):
    if old in new:
        done = new in s
    elif new in old:
        done = old not in s
    else:
        done = (new in s) and (old not in s)
    if done:
        print(f'  NOOP(already applied) {label}')
        return s
    n = s.count(old)
    assert n == 1, f'{label}: anchor found {n} times, expected exactly once: {old[:90]!r}'
    print(f'  OK {label}')
    return s.replace(old, new)


pmod = open(PMOD, encoding='utf-8').read()
pm   = open(PM, encoding='utf-8').read()
assert 'AU_PQ_NM_CYC/100 + res_AU_PQ_O' in pmod, 'apply_11_14.py has not been applied -- run it first'

# B1 anchors on au_pq_uck_sr's declaration, NOT on apply_11_14.py's M1 replacement text: inserting inside M1's
# replacement made a later re-run of apply_11_14.py assert (measured in the scratch, 2026-09-13).
pmod = sub(pmod, "\nau_pq_uck_sr\n", "\nau_pq_uck_sr\nau_pq_cyc_const\n", 'B1 declare au_pq_cyc_const')
pmod = sub(pmod, "// target's trend half is production's de-drifted price path (AU_PRICE_TARGET below).\n",
                 "// target's trend half is production's de-drifted price path (AU_PRICE_TARGET below).\n"
                 "au_pq_cyc_const = 0.0;   // ROW 11.14b: placeholder; ESTIMATED in prices.m (EC gap mean-zero over rangeOLS)\n",
           'B2 placeholder value')
pmod = sub(pmod, "  AU_PQ_tmp = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O;\n",
                 "  // ⭐ ROW 11.14b (the one adjudicated fix, L75A): + au_pq_cyc_const, an ESTIMATED intercept centring the EC gap\n"
                 "  // over rangeOLS. AU_PQ_NM_CYC sits on the 1993Q1 launch-zero base and drifted to -5.94 by 2025Q4, so without it\n"
                 "  // the forward regimes launch ~6 % out of equilibrium (HY ramp death, PF Newton stall). Production starts at\n"
                 "  // steady state and needs none; the ULC target's markup constant played exactly this role.\n"
                 "  AU_PQ_tmp = au_pq_cyc_const + log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O;\n",
           'B3 intercept in the target')

pm = sub(pm, "r1114_o   = r1114_lp - r1114_cyc/100;\n",
    "% ⭐ ROW 11.14b: the intercept, ESTIMATED as the value that makes the host's EC disequilibrium\n"
    "% au_pq_cyc_const + (100*au_pq_hat_tw*AU_PQ_HAT(-1) - AU_PQ_NM_CYC(-1))/100 mean-zero over rangeOLS, lagged exactly\n"
    "% as the host reads it. AU_PQ_HAT's history exists (built above, :229).\n"
    "r1114_hat = dbase.AU_PQ_HAT.data;\n"
    "r1114_i0  = find(dbase.dates == rangeOLS(1)); r1114_i1 = find(dbase.dates == rangeOLS(end));\n"
    "assert(numel(r1114_i0) == 1 && numel(r1114_i1) == 1 && r1114_i0 > 1, 'prices ROW 11.14b: rangeOLS not located in dbase');\n"
    "r1114_lg  = (r1114_i0:r1114_i1) - 1;\n"
    "r1114_eg  = (r1114_cyc(r1114_lg) - 100*pval('au_pq_hat_tw')*r1114_hat(r1114_lg))/100;\n"
    "assert(all(isfinite(r1114_eg)), 'prices ROW 11.14b: the EC-gap inputs are not finite over rangeOLS(-1) (%d NaN)', sum(~isfinite(r1114_eg)));\n"
    "set_param_value('au_pq_cyc_const', mean(r1114_eg));\n"
    "r1114_o   = pval('au_pq_cyc_const') + r1114_lp - r1114_cyc/100;\n",
    'B4 estimate the intercept')
pm = sub(pm,
    "fprintf('prices ROW 11.14: AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 built residual-free; C-1114a finite over rangeOLS; C-1114b max|diff - au_piss_au/100| = %.3e\\n', r1114_dev);\n",
    "fprintf('prices ROW 11.14: AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 built residual-free; C-1114a finite over rangeOLS; C-1114b max|diff - au_piss_au/100| = %.3e\\n', r1114_dev);\n"
    "% C-1114c (a control that CAN fail): recompute the host's EC disequilibrium INDEPENDENTLY from the written AU_PQ_O\n"
    "% series and assert its rangeOLS mean is zero; print the launch-quarter value the forward regimes start from.\n"
    "r1114_gap = r1114_o + pval('au_pq_hat_tw')*r1114_hat - r1114_lp;            % AU_PQ_TARGET - log AU_PQ_NM, contemporaneous\n"
    "r1114_gm  = mean(r1114_gap(r1114_lg));\n"
    "assert(abs(r1114_gm) < 1e-12, 'prices ROW 11.14b (C-1114c): EC disequilibrium mean over rangeOLS(-1) = %.3e, not 0', r1114_gm);\n"
    "r1114_last = r1114_gap(find(isfinite(r1114_gap), 1, 'last'));\n"
    "fprintf('prices ROW 11.14b: au_pq_cyc_const = %+.6f ; C-1114c EC-gap mean over rangeOLS %.2e ; launch-quarter EC gap %+.6f (log)\\n', pval('au_pq_cyc_const'), r1114_gm, r1114_last);\n",
    'B5 control C-1114c')
pm = sub(pm,
    "fprintf(fid, '  C-1114b: max|diff(AU_PQ_O) - au_piss_au/100| on history = %.3e\\n', r1114_dev);\n",
    "fprintf(fid, '  C-1114b: max|diff(AU_PQ_O) - au_piss_au/100| on history = %.3e\\n', r1114_dev);\n"
    "fprintf(fid, '\\nestimated (ROW 11.14b -- the EC gap''s base; mean-zero over rangeOLS, C-1114c %.2e):\\n', r1114_gm);\n"
    "fprintf(fid, '  %-24s = %+.10f\\n', 'au_pq_cyc_const', pval('au_pq_cyc_const'));\n"
    "fprintf(fid, '  launch-quarter EC gap (log) %+.6f -- the state the forward regimes start from\\n', r1114_last);\n",
    'B6 report')

print('[prices.mod] [prices.m] all anchors OK')
if APPLY:
    open(PMOD, 'w', encoding='utf-8').write(pmod)
    open(PM, 'w', encoding='utf-8').write(pm)
    print('WRITTEN', PMOD, PM)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
