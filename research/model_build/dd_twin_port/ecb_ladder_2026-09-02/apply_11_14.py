#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_11_14.py -- LEDGER ROW 11.14 (2026-09-13, register §1.-418; prereg research/model_build/dd_twin_port/lean/ROW_11.14.md).

THE PRICE PAC TARGET's TREND HALF BECOMES PRODUCTION's DE-DRIFTED PRICE PATH, NOT A NOMINAL ULC LEVEL.
  was: AU_PQ_O = au_price_tar_const + au_pq_ulc*(log(AU_W(-1)) - AU_PROD_TR(-1)) + res_AU_PQ_O   (§1.-73/-75)
  now: AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O
so the host's EC gap AU_PQ_TARGET(-1) - log AU_PQ_NM(-1) = (100*au_pq_hat_tw*AU_PQ_HAT(-1) - AU_PQ_NM_CYC(-1))/100,
which is production's b0_pQ*(piQ_hat(-1) - pQ_level_nm_cyc(-1)) (au_pac.mod:2211) term for term in the host's
FRACTION units (au_pq_hat_tw = 0.01 is the existing PERCENT->FRACTION bridge; the /100 on AU_PQ_NM_CYC is the
same bridge, visible). AU_PQ_NM_CYC is production's pQ_level_nm_cyc (:2220, de-drifted at the CONSTANT pi_ss_au).
GROUNDS (measured, ROW_11_13/): the ULC-level target's ECM leg has the OPPOSITE sign to production's on eps_i
(cum Q1-12 -0.322 vs +0.372); neither production (piQ_hat gap) nor ECB-MC (GDP deflator = Phillips curve on
stationary gaps, ecb-mc.pdf eq.36 p.45) puts a nominal cost LEVEL in the price target; §1.-75's premise "the only
trend available is unit labour cost" is FALSE since STAGE A built AU_PQ_NM_CYC (§1.-258). Mechanism probe (R0,
scratch): eps_i dlog PQ_NM Q4/Q8/Q12 -0.092/-0.166/-0.147 -> -0.068/-0.020/+0.041 (production -0.073/-0.013/+0.037).
CONSEQUENCES, each handled here:
  * diff(AU_PQ_O) = au_piss_au/100 EXACTLY (an identity of the CYC law), so the perceived AR(1) fit is SINGULAR:
    au_pq_o_drift = au_piss_au/100 and au_pq_o_ar_L1 = 0 are IMPOSED (the identity), asserted on history.
  * au_price_tar_const (the ULC markup) and au_pq_ulc (imposed ULC elasticity) are RETIRED -- no gate, block or runner
    reads them; FOUR HISTORICAL PROBES still call pval('au_pq_ulc') and will error if re-run standalone
    (m6_auspac_target_split_probe.m:176, p38_auspac_ugap_probe.m:258, t19_prod_loop_probe.m:112,
    pf_price_host_rate_probe.m:223) -- disclosed, not battery members.
  * pf_gates_auspac.m W3d3's identity CONTROL asserted the ULC form; restated to the new identity.
Nothing else moves: the host, the ll component AU_PQ_HAT, every ported speed and cost leg, the wage block.
DRY RUN by default; --apply writes. Idempotent. Every anchor asserted exactly once.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
PMOD = os.path.join(REPO, 'auspac', 'blocks', 'prices.mod')
PM   = os.path.join(REPO, 'auspac', 'blocks', 'prices.m')
PFG  = os.path.join(REPO, 'auspac', 'gates', 'pf_gates_auspac.m')
APPLY = '--apply' in sys.argv


def sub(s, old, new, label):
    # IDEMPOTENCY, BOTH NESTING DIRECTIONS (verifier read (a) STOP, 2026-09-13): a bare `new in s` skipped M2 on a
    # CLEAN file, because M2's replacement is a SUBSTRING of its own anchor. So:
    #   new CONTAINS old (M6, M8): applied  <=> new present;
    #   new INSIDE   old (M1, M2): applied  <=> old absent;
    #   otherwise              : applied  <=> new present and old absent.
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
pfg  = open(PFG, encoding='utf-8').read()
if 'au_pq_cyc_const + log(AU_PQ_NM) - AU_PQ_NM_CYC/100' in pmod:
    # apply_11_14b.py (the second pass) rewrites M7's output line, so this pass can no longer see itself. The
    # contract for a two-pass row: HEAD -> 11_14 -> 11_14b reproduces the tree; each pass is a NOOP on its own output.
    print('  NOOP: apply_11_14b.py is already applied on top of this pass -- nothing to do')
    sys.exit(0)

# ---------------------------------------------------------------- prices.mod
pmod = sub(pmod, "au_pq_hat_tw\nau_price_tar_const\n@#for el in pac_params\n",
                 "au_pq_hat_tw\n@#for el in pac_params\n", 'M1 retire au_price_tar_const decl')
pmod = sub(pmod, "\nau_pq_ulc\nau_pq_ygap_sr\n", "\nau_pq_ygap_sr\n", 'M2 retire au_pq_ulc decl')
pmod = sub(pmod, "au_pq_hat_tw = 0.01;\nau_price_tar_const = 0.0;\n",
                 "au_pq_hat_tw = 0.01;\n"
                 "// au_price_tar_const RETIRED (ledger row 11.14, 2026-09-13): the ULC markup has no reader once the\n"
                 "// target's trend half is production's de-drifted price path (AU_PRICE_TARGET below).\n",
           'M3 retire au_price_tar_const value')
pmod = sub(pmod, "au_pq_ulc = 1.0;\n",
                 "// au_pq_ulc RETIRED (ledger row 11.14, 2026-09-13) -- the imposed ULC elasticity of a target that no longer\n"
                 "// reads unit labour cost. [superseded] au_pq_ulc = 1.0; (long-run homogeneity in ULC, §1.-73)\n",
           'M4 retire au_pq_ulc value')
pmod = sub(pmod, "au_pq_o_drift      = 0.005;\nau_pq_o_ar_L1      = 0.30;\n",
                 "au_pq_o_drift      = 0.00625;   // ROW 11.14: IMPOSED = au_piss_au/100 in prices.m (the CYC identity)\n"
                 "au_pq_o_ar_L1      = 0.0;       // ROW 11.14: IMPOSED = 0, same identity\n",
           'M5 perceived-law placeholders')
pmod = sub(pmod, "  // Perceived law of the trending desired price level: AR(1) in growth.\n",
                 "  // Perceived law of the trending desired price level: AR(1) in growth.\n"
                 "  // ⭐ ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is\n"
                 "  // au_piss_au/100 EXACTLY (AU_PQ_NM_CYC's own law), so this law holds with drift = au_piss_au/100 and\n"
                 "  // AR = 0 and NO residual variance -- the two are IMPOSED in prices.m and the identity is asserted there.\n",
           'M6 perceived-law comment')
pmod = sub(pmod,
    "  // The O-target's structural equation: a markup over nominal unit labour cost, at\n"
    "  // imposed unit elasticity, read at a lag. Written on the dummy and renamed at\n"
    "  // cherrypick time. Same single-unary-op rule as the host above.\n"
    "  [name='AU_PRICE_TARGET', rename='AU_PQ_tmp->AU_PQ_O']\n"
    "  AU_PQ_tmp = au_price_tar_const + au_pq_ulc*(log(AU_W(-1)) - AU_PROD_TR(-1)) + res_AU_PQ_O;\n",
    "  // ⭐⭐⭐ LEDGER ROW 11.14 (2026-09-13, register §1.-418; research/model_build/dd_twin_port/lean/ROW_11.14.md): THE TARGET's TREND HALF\n"
    "  // IS PRODUCTION's DE-DRIFTED PRICE PATH. [superseded] \"a markup over nominal unit labour cost, at imposed\n"
    "  // unit elasticity, read at a lag\": AU_PQ_tmp = au_price_tar_const + au_pq_ulc*(log(AU_W(-1)) - AU_PROD_TR(-1)).\n"
    "  // WHY IT MOVED: §1.-75 put ULC in the target because \"the dd form REQUIRES the target to carry a trend. The\n"
    "  // only trend available is unit labour cost.\" STAGE A (§1.-258) has since built AU_PQ_NM_CYC, production's\n"
    "  // pQ_level_nm_cyc (au_pac.mod:2220), so log(AU_PQ_NM) - AU_PQ_NM_CYC/100 IS the de-drifted price path and the\n"
    "  // host's EC gap becomes (100*au_pq_hat_tw*AU_PQ_HAT(-1) - AU_PQ_NM_CYC(-1))/100 = production's\n"
    "  // b0_pQ*(piQ_hat(-1) - pQ_level_nm_cyc(-1)) (:2211) in FRACTION units. Measured cost of the old form\n"
    "  // (ROW_11_13/p1113_pq_*): on eps_i its ECM leg ran -0.322 against production's +0.372 (cum Q1-12), because a\n"
    "  // transitory rate shock lowers the NOMINAL wage level permanently. ECB-MC keeps nominal cost levels out of\n"
    "  // its price equation too (ecb-mc.pdf eq.36 p.45: a Phillips curve on stationary gaps). ULC still reaches\n"
    "  // prices through the host's short-run leg au_pq_ulc_sr*AU_PIW_GAP -- exactly where production puts it.\n"
    "  // /100 is the PERCENT -> LOG-LEVEL bridge on AU_PQ_NM_CYC, visible. RESIDUAL-FREE on history (prices.m).\n"
    "  [name='AU_PRICE_TARGET', rename='AU_PQ_tmp->AU_PQ_O']\n"
    "  AU_PQ_tmp = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res_AU_PQ_O;\n",
    'M7 the target equation')
pmod = sub(pmod, "//   AU_PQ_O = markup + 1.0*(log(AU_W(-1)) - AU_PROD_TR(-1))\n",
                 "//   AU_PQ_O = markup + 1.0*(log(AU_W(-1)) - AU_PROD_TR(-1))\n"
                 "// ⛔ [superseded 2026-09-13, ledger row 11.14] this paragraph's target form. AU_PQ_O is now\n"
                 "//   log(AU_PQ_NM) - AU_PQ_NM_CYC/100 (production's de-drifted price path); see AU_PRICE_TARGET.\n",
           'M8 header note')

# ---------------------------------------------------------------- prices.m
pm = sub(pm,
    "% Target: markup estimated, unit-labour-cost elasticity imposed at 1 (in the .mod).\n"
    "dbase = dyn_ols(dbase, {'AU_PRICE_TARGET', 'AU_PQ_O'}, {'AU_PRICE_TARGET'}, {}, ...\n"
    "                {{'au_price_tar_const'}}, rangeOLS);\n",
    "% ⭐⭐⭐ LEDGER ROW 11.14 (2026-09-13): the target's trend half is production's de-drifted price path,\n"
    "% AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 (prices.mod AU_PRICE_TARGET). NO parameter remains to estimate,\n"
    "% so dyn_ols is not called: the history IS the identity, residual-free. [superseded] the markup regression\n"
    "% dyn_ols(dbase, {'AU_PRICE_TARGET','AU_PQ_O'}, {'AU_PRICE_TARGET'}, {}, {{'au_price_tar_const'}}, rangeOLS).\n"
    "r1114_lp  = log(dbase.AU_PQ_NM.data);\n"
    "r1114_cyc = dbase.AU_PQ_NM_CYC.data;\n"
    "r1114_o   = r1114_lp - r1114_cyc/100;\n"
    "dbase.AU_PQ_O = dseries(r1114_o, dbase.dates(1), 'AU_PQ_O');\n"
    "r1114_res = NaN(size(r1114_o)); r1114_res(isfinite(r1114_o)) = 0;\n"
    "dbase.res_AU_PQ_O = dseries(r1114_res, dbase.dates(1), 'res_AU_PQ_O');\n"
    "% C-1114a (a control that CAN fail): the history is finite over the OLS range the block uses.\n"
    "r1114_rng = dbase.AU_PQ_O(rangeOLS).data;\n"
    "assert(all(isfinite(r1114_rng)), 'prices ROW 11.14 (C-1114a): AU_PQ_O is not finite over rangeOLS (%d NaN)', sum(~isfinite(r1114_rng)));\n"
    "% C-1114b: THE PREMISE THAT LICENSES IMPOSING THE PERCEIVED LAW -- diff(AU_PQ_O) == au_piss_au/100 on the whole\n"
    "% finite history, to rounding. If AU_PQ_NM_CYC's history were not built by its own law this fails loudly.\n"
    "r1114_d = diff(r1114_o); r1114_d = r1114_d(isfinite(r1114_d));\n"
    "r1114_dev = max(abs(r1114_d - pval('au_piss_au')/100));\n"
    "assert(r1114_dev < 1e-10, 'prices ROW 11.14 (C-1114b): diff(AU_PQ_O) deviates from au_piss_au/100 by %.3e -- the identity does not hold on history', r1114_dev);\n"
    "fprintf('prices ROW 11.14: AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 built residual-free; C-1114a finite over rangeOLS; C-1114b max|diff - au_piss_au/100| = %.3e\\n', r1114_dev);\n",
    'P1 target history replaces the markup OLS')
pm = sub(pm,
    "dyn_ols(dbase, {}, {'AU_PQ_O'},     {}, {{'au_pq_o_drift', 'au_pq_o_ar_L1'}}, rangeOLS);\n",
    "% ⭐ LEDGER ROW 11.14: the perceived law is IMPOSED, not fitted -- C-1114b above proves diff(AU_PQ_O) is the\n"
    "% constant au_piss_au/100, so an AR(1) regression of a constant on a constant is singular, and the law's true\n"
    "% coefficients are drift = au_piss_au/100, AR = 0, exactly. [superseded]\n"
    "% dyn_ols(dbase, {}, {'AU_PQ_O'}, {}, {{'au_pq_o_drift', 'au_pq_o_ar_L1'}}, rangeOLS);\n"
    "set_param_value('au_pq_o_drift', pval('au_piss_au')/100);\n"
    "set_param_value('au_pq_o_ar_L1', 0);\n"
    "assert(abs(pval('au_pq_o_drift') - pval('au_piss_au')/100) < 1e-15 && pval('au_pq_o_ar_L1') == 0, ...\n"
    "    'prices ROW 11.14: the imposed perceived law did not land on M_');\n",
    'P2 perceived law imposed')
pm = sub(pm,
    "fprintf(fid, '\\nestimated (the companion''s own AR laws and the target markup — the auspac''s own\\n');\n"
    "fprintf(fid, 'objects, which production has no counterpart to read):\\n');\n"
    "for nm = {'au_price_tar_const','au_pq_o_drift','au_pq_o_ar_L1'}\n"
    "    fprintf(fid, '  %-24s = %+.10f\\n', nm{1}, pval(nm{1}));\n"
    "end\n"
    "fprintf(fid, '\\nimposed (disclosed):\\n');\n"
    "fprintf(fid, '  %-24s = %+.10f   (long-run homogeneity of the desired price level in ULC)\\n', ...\n"
    "        'au_pq_ulc', pval('au_pq_ulc'));\n",
    "fprintf(fid, '\\nimposed (disclosed) -- LEDGER ROW 11.14: the target''s trend half is production''s de-drifted\\n');\n"
    "fprintf(fid, 'price path, AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is au_piss_au/100 exactly:\\n');\n"
    "for nm = {'au_pq_o_drift','au_pq_o_ar_L1'}\n"
    "    fprintf(fid, '  %-24s = %+.10f\\n', nm{1}, pval(nm{1}));\n"
    "end\n"
    "fprintf(fid, '  C-1114b: max|diff(AU_PQ_O) - au_piss_au/100| on history = %.3e\\n', r1114_dev);\n"
    "fprintf(fid, '  [superseded] au_price_tar_const (ULC markup, estimated) and au_pq_ulc (ULC elasticity, imposed 1)\\n');\n"
    "fprintf(fid, '  are RETIRED with the ULC-level target (§1.-73/-75 -> row 11.14).\\n');\n",
    'P3 report block')

# ---------------------------------------------------------------- pf_gates_auspac.m (W3d3's identity control)
pfg = sub(pfg,
    "    lhs = w3d3(end).v(2:end); rhs = w3d3(1).v(1:end-1) - w3d3(2).v(1:end-1);\n"
    "    idres = max(abs(lhs - rhs));\n"
    "    frep('    CONTROL (the identity itself): max |d(dAU_PQ_O) - [d(dlog AU_W) - d(dAU_PROD_TR)]|\\n');\n"
    "    frep('      = %.3e -- if this is not ~0, AU_PQ_O is not au_pq_ulc*(log AU_W - AU_PROD_TR)\\n', idres);\n",
    "    % ⭐ LEDGER ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose drift is the\n"
    "    % CONSTANT au_piss_au/100 in BOTH paths, so its drift DEVIATION is identically zero and the ULC factors below\n"
    "    % are reported for the wage law only. [superseded] the control asserted d(dAU_PQ_O) == d(dlog AU_W) -\n"
    "    % d(dAU_PROD_TR), the ULC form's identity.\n"
    "    idres = max(abs(w3d3(end).v));\n"
    "    frep('    CONTROL (row 11.14 identity): max |d(dAU_PQ_O)| = %.3e -- if this is not ~0, AU_PQ_O is not\\n', idres);\n"
    "    frep('      log(AU_PQ_NM) - AU_PQ_NM_CYC/100 (its drift is au_piss_au/100 in both paths)\\n');\n",
    'G1 W3d3 identity control')

print('[prices.mod] [prices.m] [pf_gates_auspac.m] all anchors OK')
if APPLY:
    open(PMOD, 'w', encoding='utf-8').write(pmod)
    open(PM, 'w', encoding='utf-8').write(pm)
    open(PFG, 'w', encoding='utf-8').write(pfg)
    print('WRITTEN', PMOD, PM, PFG)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
