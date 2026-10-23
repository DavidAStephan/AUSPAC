#!/usr/bin/env python3
"""apply_SP_H2aR2.py -- ROW SP.H2aR2 (RULING R323, register §1.-979; PREREG_SP_H2aR2.md): apply_SP_H2a-R re-based on the SPM8L1 record (ONE anchor moved:
the financial.mod varexo list, where SP.H5 added AU_PCOM_AUD_BAR/EQ); everything else verbatim. The original: ROW SP.H2a-R (R272 "trends", PREREG_SP_H2aR.md; register §1.-919): the business-investment and import deflator histories on ABS data
(the SP.H2a overlays for families IB and M, via apply_SP_H2a.py --overlay-only), WITH the relative prices those histories feed taken net of their
deterministic trends, so estimation sees relative-price cycles rather than the data's secular drifts (equipment cheaper, imports cheaper against the
domestic VA price). Three exogenous trend terms, each the OLS linear trend of its relative price on history, ZERO at the series' first finite quarter
(so financial.m's control C3, AU_RP_K = 0 at the family launch, still holds) and held at their launch values forward (as every exogenous level):
  AU_RPK_TR     -- in AU_RP_K (financial.mod; the user cost reads AU_RP_K and the capital-gain law its change), PERCENT;
  AU_RPM_NE_TR, AU_RPM_E_TR -- in AU_RPM_NE_GAP / AU_RPM_E_GAP (imports.mod; the import target reads them), FRACTION.
No comment or square bracket on any new varexo line. Usage: apply_SP_H2aR.py [--root <auspac>] [--dry]."""
import sys, pathlib, subprocess
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
IBO = '--ib-only' in sys.argv   # R282: business investment alone (its overlay and AU_RPK_TR); imports stay on the law
FAMS = 'IB' if IBO else 'IB,M'
TRA = sys.argv[sys.argv.index('--trend') + 1] if '--trend' in sys.argv else 'first'   # SP.H2aR3 (Addendum C): diagnostic trend anchor first|launch|none
assert TRA in ('first', 'launch', 'none')
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H2aR: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
FM, FD, IM, ID = 'blocks/financial.m', 'blocks/financial.mod', 'blocks/imports.m', 'blocks/imports.mod'
assert 'ROW SP.H2a-R' not in (root / FM).read_text(encoding='utf-8'), 'apply_SP_H2aR: sentinel present'

rep(FM, "h24b_rpk = h24b_raw - h24b_off;\n",
        "h24b_rpk = h24b_raw - h24b_off;\n"
        "% ⭐ ROW SP.H2a-R (R272 trends, register §1.-919): on the ACTUAL business-investment deflator the relative price of capital trends down (equipment\n"
        "% prices fall against the VA price, about -0.38 %/q); the user cost must read its CYCLE, not the secular drift, or the OLS bends the long-rate leg to\n"
        "% absorb the trend (au_rkb_i10y 0.70 -> 0.16 and W3e failed, PREREG_SP_H2a Addendum C). AU_RPK_TR = the OLS linear trend of the re-centred relative\n"
        "% price, ZERO at the family launch h24b_i0 (so C3 below still holds), held at its launch value forward (an exogenous level).\n"
        "h2r_t = (1:numel(h24b_rpk))'; h2r_f = isfinite(h24b_rpk);\n"
        "h2r_b = [ones(nnz(h2r_f), 1) h2r_t(h2r_f)] \\ h24b_rpk(h2r_f);\n"
        + {"first": "h2r_tr = h2r_b(2)*(h2r_t - h24b_i0);\n", "launch": "h2r_tr = h2r_b(2)*(h2r_t - find(isfinite(h24b_rpk), 1, 'last'));   % SP.H2aR3 S3: zero at the LAUNCH\n", "none": "h2r_tr = zeros(size(h2r_t));   % SP.H2aR3 S4: no trend term\n"}[TRA] +
        "h24b_rpk = h24b_rpk - h2r_tr;\n"
        "dbase.AU_RPK_TR = dseries(h2r_tr, dbase.dates(1), 'AU_RPK_TR');\n"
        "fprintf('financial ROW SP.H2a-R: relative price of capital trend %+.4f %%/q removed (AU_RPK_TR, %+.2f at launch)\\n', h2r_b(2), h2r_tr(end));\n")
rep(FD, "AU_PCOM_AUD_EQ\nAU_WDR_DD   //", "AU_PCOM_AUD_EQ\nAU_RPK_TR\nAU_WDR_DD   //")   # SP.H2aR2: the varexo list grew AU_PCOM_AUD_BAR/EQ at SP.H5
rep(FD, "  AU_RP_K = AU_P_IB_L + AU_P_STAR_L - AU_P_QNM_L - au_rpk_launch;\n",
        "  // ROW SP.H2a-R (register §1.-919): net of the relative price's deterministic trend AU_RPK_TR (exogenous, financial.m)\n"
        "  AU_RP_K = AU_P_IB_L + AU_P_STAR_L - AU_P_QNM_L - au_rpk_launch - AU_RPK_TR;\n")

if not IBO: rep(IM, "assert(sum(isfinite(dbase.AU_RPM_NE_GAP.data)) > 40 && sum(isfinite(dbase.AU_RPM_E_GAP.data)) > 40, ...\n",
        "% ⭐ ROW SP.H2a-R (R272 trends, register §1.-919): on the ACTUAL import deflators the relative import prices trend down against the VA price;\n"
        "% the target must read their CYCLES (the trend left the re-fitted constant centring a drifting series and the launch far from it: the terminal\n"
        "% add-factor YUP -0.035 -> -0.113, PREREG_SP_H2a Addendum E). Each gap net of its OLS linear trend, zero at its first finite quarter, held forward.\n"
        "for h2r_nm = {'NE', 'E'}\n"
        "    h2r_x = dbase.(['AU_RPM_' h2r_nm{1} '_GAP']).data; h2r_f = isfinite(h2r_x); h2r_t = (1:numel(h2r_x))'; h2r_i0 = find(h2r_f, 1);\n"
        "    h2r_b = [ones(nnz(h2r_f), 1) h2r_t(h2r_f)] \\ h2r_x(h2r_f); h2r_tr = h2r_b(2)*(h2r_t - h2r_i0);\n"
        "    dbase.(['AU_RPM_' h2r_nm{1} '_TR']) = dseries(h2r_tr, dbase.dates(1), ['AU_RPM_' h2r_nm{1} '_TR']);\n"
        "    dbase.(['AU_RPM_' h2r_nm{1} '_GAP']) = dseries(h2r_x - h2r_tr, dbase.dates(1), ['AU_RPM_' h2r_nm{1} '_GAP']);\n"
        "    fprintf('imports ROW SP.H2a-R: AU_RPM_%s_GAP trend %+.6f /q removed (%+.4f at launch)\\n', h2r_nm{1}, h2r_b(2), h2r_tr(end));\n"
        "end\n"
        "assert(sum(isfinite(dbase.AU_RPM_NE_GAP.data)) > 40 && sum(isfinite(dbase.AU_RPM_E_GAP.data)) > 40, ...\n")
if not IBO: rep(ID, "varexo\n", "varexo\nAU_RPM_NE_TR\nAU_RPM_E_TR\n")
if not IBO: rep(ID, "  AU_RPM_NE_GAP = (AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L)/100;\n",
        "  AU_RPM_NE_GAP = (AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L)/100 - AU_RPM_NE_TR;   // ROW SP.H2a-R: net of its deterministic trend\n")
if not IBO: rep(ID, "  AU_RPM_E_GAP = (AU_P_M_E_L + AU_P_STAR_L - AU_P_QNM_L)/100;\n",
        "  AU_RPM_E_GAP = (AU_P_M_E_L + AU_P_STAR_L - AU_P_QNM_L)/100 - AU_RPM_E_TR;   // ROW SP.H2a-R\n")

if DRY:
    print('apply_SP_H2aR: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
    r = subprocess.run([sys.executable, str(HERE / 'apply_SP_H2a.py'), '--root', str(root), '--overlay-only', '--families', FAMS, '--dry'], capture_output=True, text=True)
    print(r.stdout.strip() or r.stderr.strip()); sys.exit(r.returncode)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H2aR: edited', root / rel)
r = subprocess.run([sys.executable, str(HERE / 'apply_SP_H2a.py'), '--root', str(root), '--overlay-only', '--families', FAMS], capture_output=True, text=True)
print(r.stdout.strip()); assert r.returncode == 0, r.stderr
