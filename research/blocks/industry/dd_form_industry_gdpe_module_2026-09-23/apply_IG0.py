#!/usr/bin/env python3
"""apply_IG0.py -- ROW IG0 (register 1.-529): the discrepancy account, the income-side scaffolding, the WALL-IN-WAITING and the leak report.
Spec: ROW_IG0_SPEC.md beside this file. Edits the dd_twin tree ONCE; every anchor is asserted to occur exactly once, and the script
REFUSES to run on a tree that already carries its sentinel (register 1.-522: an apply script re-run on an edited tree put ten duplicate
declarations into imports.mod). Usage:  python3 apply_IG0.py [--root <AUSPAC repo root>]   (never with stderr suppressed)."""
import os, sys

root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..'))
if '--root' in sys.argv: root = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
DD = os.path.join(root, 'dd_twin')
SENT = 'ROW IG0 (register 1.-529)'

def edit(rel, pairs, sent=True):
    # sent=False: the var/varexo lists, which aggregate() parses itself and which therefore carry no comment; their
    # re-run guard is the new NAME already being present
    p = os.path.join(DD, rel); s = open(p, encoding='utf-8').read()
    assert SENT not in s and 'AU_XR_TLS' not in s and 'AU_GDPI_N' not in s, '%s already carries IG0 -- refusing to re-apply' % rel
    for old, new in pairs:
        n = s.count(old)
        assert n == 1, '%s: anchor found %d times (expected 1): %r' % (rel, n, old[:80])
        s = s.replace(old, new)
    assert (not sent) or SENT in s, '%s: the edit did not carry the sentinel' % rel
    open(p, 'w', encoding='utf-8').write(s); print('apply_IG0: edited', rel)

# ---------------------------------------------------------------- 1. the identities block
edit('simulation/identities/exogenous.inc', [('\tAU_PADJ_IMP;', '\tAU_PADJ_IMP\n\tAU_XR_TLS;')], sent=False)
NEWV = ['AU_TLS', 'AU_SD', 'AU_SD_GDP', 'AU_TLS_N', 'AU_SD_N', 'AU_COE_M', 'AU_COE_NMK', 'AU_COE_AG', 'AU_COE_MKT',
        'AU_GOS_M', 'AU_GOS_NM', 'AU_GOS_NMK', 'AU_GOS_AG', 'AU_GDPI_N']
edit('simulation/identities/endogenous.inc', [('\tAU_TBN_GDP;', '\tAU_TBN_GDP\n' + '\n'.join('\t' + v for v in NEWV) + ';')], sent=False)
EQ = """
[name='AU_TLS', type='longrun']
AU_TLS = AU_XR_TLS*(au_tlsp_c*AU_HH_COR + au_tlsp_ibx*AU_IB + au_tlsp_ih*AU_IH + au_tlsp_gc*AU_G + au_tlsp_gi*AU_IG + au_tlsp_x*AU_X + au_tlsp_inv*AU_IV_L);   // ROW IG0 (register 1.-529): TAXES LESS SUBSIDIES ON PRODUCTS, IO-weighted on final demand (PEER-A gits = xrgits*egits). au_tlsp_* are PURCHASERS'-price net product-tax contents per $ of each leg, DERIVED from ABS 5209 by data/build_io_bridge.m (direct taxes on the final product + taxes on intermediates in its chain; the seven legs add to GDP - GVA exactly) and written into this block's parameter files by build_sector_layer.m from tls_weights.m. NOT the basic-price tax_* rows, which omit GST. AU_XR_TLS is exogenous: history carries ABS 5206 taxes less subsidies (chain volume) exactly, the projection holds it at launch. AU_REST_DEM carries no tax content (not an I-O final-demand category).

[name='AU_SD', type='longrun']
AU_SD = AU_Q_WEDGE - AU_TLS;   // the STATISTICAL DISCREPANCY (plus chain-volume non-additivity away from the reference year): GDP(E) - sum GVA - TLS. History = ABS data. THE PRINCIPAL'S INVARIANT (register 1.-527) is AU_SD = 0 in any simulation; on this model it is NOT met and the sector probe's DISCREPANCY WALL prints FAIL, not yet enforced, until row IG2 makes market GVA the demand residual

[name='AU_SD_GDP', type='longrun']
AU_SD_GDP = 100*AU_SD/AU_YER;   // the discrepancy in PERCENT of GDP: the fraction AU_SD/AU_YER bridged by a VISIBLE *100. Read by lr_probe as a REPORT row in all three regimes

[name='AU_TLS_N', type='longrun']
AU_TLS_N = AU_XR_TLS*(au_tlsp_c*AU_EN_C + au_tlsp_ibx*AU_EN_IB + au_tlsp_ih*AU_EN_IH + au_tlsp_gc*AU_EN_G + au_tlsp_gi*AU_EN_IG + au_tlsp_x*AU_EN_X + au_tlsp_inv*AU_IV_L*AU_PGDP);   // NOMINAL taxes less subsidies, the same weights on nominal expenditure (inventories at the GDP deflator, as AU_YEN values them)

[name='AU_SD_N', type='longrun']
AU_SD_N = AU_YEN - AU_GVAN - AU_TLS_N;   // the NOMINAL discrepancy. REPORT, never a wall: it closes only if the VA deflators and the expenditure deflators are IO-consistent, which is the price side (PEER-A pg to pst, row IG8), not this module

[name='AU_COE_M', type='longrun']
AU_COE_M = AU_W*AU_N_M;   // THE INCOME SIDE: compensation of employees by sector at the AGGREGATE wage -- no sector wage LEVEL exists in the twin (disclosed). Dwellings employ nobody (ownership of dwellings, goal G7), so there is no AU_COE_DW

[name='AU_COE_NMK', type='longrun']
AU_COE_NMK = AU_W*AU_N_NMK;

[name='AU_COE_AG', type='longrun']
AU_COE_AG = AU_W*AU_N_AG;

[name='AU_COE_MKT', type='longrun']
AU_COE_MKT = AU_W*AU_N_MKT;   // the four add to AU_W*AU_N exactly, because market employment is the residual

[name='AU_GOS_M', type='longrun']
AU_GOS_M = AU_VN_M - AU_COE_M;   // gross operating surplus + mixed income + net other taxes on production, by sector: basic-price VA less compensation

[name='AU_GOS_NM', type='longrun']
AU_GOS_NM = AU_VN_NM - AU_COE_MKT;

[name='AU_GOS_NMK', type='longrun']
AU_GOS_NMK = AU_VN_NMK - AU_COE_NMK;

[name='AU_GOS_AG', type='longrun']
AU_GOS_AG = AU_VN_AG - AU_COE_AG;

[name='AU_GDPI_N', type='longrun']
AU_GDPI_N = AU_COE_M + AU_COE_NMK + AU_COE_AG + AU_COE_MKT + AU_GOS_M + AU_GOS_NM + AU_GOS_NMK + AU_VN_DW + AU_GOS_AG + AU_TLS_N;   // NOMINAL GDP(I): every dollar of VA assigned to labour or capital, plus product taxes. AU_VN_DW enters whole: dwellings VA is all operating surplus. GDP(I) = GDP(E) - AU_SD_N by construction; the sector probe checks that identity. Its behavioural consumers are row IG7's
"""
p = os.path.join(DD, 'simulation/identities/model.inc'); s = open(p, encoding='utf-8').read()
assert SENT not in s, 'model.inc already carries the IG0 sentinel -- refusing to re-apply'
assert s.count("[name='AU_TBN_GDP', type='longrun']") == 1 and s.rstrip().endswith('A SINK.'), 'model.inc: the last equation is not AU_TBN_GDP -- the anchor moved'
assert '[' not in EQ.replace("[name='", '').replace("', type='longrun']", ''), 'IG0: a square bracket outside an equation tag (aggregate() would read it as a tag)'
open(p, 'w', encoding='utf-8').write(s.rstrip('\n') + '\n' + EQ); print('apply_IG0: edited simulation/identities/model.inc (+%d equations)' % EQ.count("[name='"))

# ---------------------------------------------------------------- 2. the history: build_sector_layer.m
HIST = r"""% ===================================================================================== ROW IG0 (register 1.-529): THE DISCREPANCY ACCOUNT
% (a) the identities block's PARAMETER FILES, GENERATED from the bridge (never typed): aggregate() reads simulation/identities/parameters.inc
%     and parameter-values.inc like any cherrypicked block's. pilot_gate WALL 13 asserts the compiled values equal tls_weights().
tw = tls_weights();
TP = {'au_tlsp_c', tw.c; 'au_tlsp_ibx', tw.ibx; 'au_tlsp_ih', tw.ih; 'au_tlsp_gc', tw.gc; 'au_tlsp_gi', tw.gi; 'au_tlsp_x', tw.x; 'au_tlsp_inv', tw.inv};
idd = fullfile(root, 'simulation', 'identities');
fp = fopen(fullfile(idd, 'parameters.inc'), 'w'); fprintf(fp, 'parameters %s ;\n', strjoin(TP(:, 1)', ' ')); fclose(fp);
fv = fopen(fullfile(idd, 'parameter-values.inc'), 'w'); for k = 1:size(TP, 1), fprintf(fv, '%s = %.16g;\n', TP{k, 1}, TP{k, 2}); end; fclose(fv);
% (b) the histories, by the SAME formulas as simulation/identities/model.inc (all residual-free; law = history, trap 2)
ivl = g('AU_IV_L'); ygdp = g('AU_YER');
dem = tw.c*g('AU_HH_COR') + tw.ibx*g('AU_IB') + tw.ih*g('AU_IH') + tw.gc*g('AU_G') + tw.gi*g('AU_IG') + tw.x*g('AU_X') + tw.inv*ivl;
qtls = col('q_tls'); xr = qtls ./ dem;
dbase.AU_XR_TLS = dseries(xr, d0, 'AU_XR_TLS');
tls = xr .* dem; sd = wedge - tls;
dbase.AU_TLS = dseries(tls, d0, 'AU_TLS'); dbase.AU_SD = dseries(sd, d0, 'AU_SD'); dbase.AU_SD_GDP = dseries(100*sd ./ ygdp, d0, 'AU_SD_GDP');
tlsn = xr .* (tw.c*EN(:, 1) + tw.ibx*EN(:, 2) + tw.ih*EN(:, 3) + tw.gc*EN(:, 4) + tw.gi*EN(:, 5) + tw.x*EN(:, 6) + tw.inv*ivl .* (yen ./ ygdp));
dbase.AU_TLS_N = dseries(tlsn, d0, 'AU_TLS_N'); dbase.AU_SD_N = dseries(yen - gvan - tlsn, d0, 'AU_SD_N');
wg = g('AU_W'); cm = wg .* dbase.AU_N_M.data; cn = wg .* dbase.AU_N_NMK.data; ca = wg .* dbase.AU_N_AG.data; ck = wg .* nmkt;
dbase.AU_COE_M = dseries(cm, d0, 'AU_COE_M'); dbase.AU_COE_NMK = dseries(cn, d0, 'AU_COE_NMK'); dbase.AU_COE_AG = dseries(ca, d0, 'AU_COE_AG'); dbase.AU_COE_MKT = dseries(ck, d0, 'AU_COE_MKT');
gm = VN(:, 1) - cm; gnm = VN(:, 2) - ck; gnk = VN(:, 3) - cn; gag = VN(:, 5) - ca;
dbase.AU_GOS_M = dseries(gm, d0, 'AU_GOS_M'); dbase.AU_GOS_NM = dseries(gnm, d0, 'AU_GOS_NM'); dbase.AU_GOS_NMK = dseries(gnk, d0, 'AU_GOS_NMK'); dbase.AU_GOS_AG = dseries(gag, d0, 'AU_GOS_AG');
gdpi = cm + cn + ca + ck + gm + gnm + gnk + VN(:, 4) + gag + tlsn; dbase.AU_GDPI_N = dseries(gdpi, d0, 'AU_GDPI_N');
iT = find(isfinite(sd) & isfinite(tlsn), 1, 'last'); okT = isfinite(tls) & isfinite(ygdp);
assert(sum(okT) >= 100, 'build_sector_layer IG0: only %d finite quarters of AU_TLS', sum(okT));
assert(all(tls(okT) ./ ygdp(okT) > 0.03 & tls(okT) ./ ygdp(okT) < 0.10), 'build_sector_layer IG0: taxes less subsidies outside 3..10 %% of GDP somewhere -- units or the wrong column');
assert(max(abs(tls(okT) - qtls(okT))) < 1e-9*max(qtls(okT)), 'build_sector_layer IG0: the AU_TLS law does not reproduce the ABS series it was inverted from');
assert(max(abs(yen(iT) - gdpi(iT) - (yen(iT) - gvan(iT) - tlsn(iT)))) < 1e-9*yen(iT), 'build_sector_layer IG0: GDP(I) + SD_N ~= GDP(E) -- the income account does not close');
fprintf(['build_sector_layer IG0 at %s: TLS %.3f %% of GDP (tax ratio AU_XR_TLS %.4f; IO weights c %.4f ibx %.4f ih %.4f gc %.4f gi %.4f x %.4f inv %.4f)\n' ...
         '  discrepancy AU_SD %.3f $bn = %.3f %% of GDP (history range %.2f .. %.2f %%); nominal SD_N %.3f %% of GDP(E); GOS share of nominal GVA %.3f\n'], ...
        char(dbase.dates(iT)), 100*tls(iT)/ygdp(iT), xr(iT), tw.c, tw.ibx, tw.ih, tw.gc, tw.gi, tw.x, tw.inv, sd(iT), 100*sd(iT)/ygdp(iT), ...
        100*min(sd(okT)./ygdp(okT)), 100*max(sd(okT)./ygdp(okT)), 100*(yen(iT) - gvan(iT) - tlsn(iT))/yen(iT), (gm(iT) + gnm(iT) + gnk(iT) + VN(iT, 4) + gag(iT))/gvan(iT));
"""
edit('data/build_sector_layer.m', [("dbase.save(fullfile(here, 'dbase_updated'), 'mat');", HIST + "dbase.save(fullfile(here, 'dbase_updated'), 'mat');")])

# ---------------------------------------------------------------- 3. the leak report: sector_layer_probe.m (R0, seconds)
PROBE = r"""% ---- (D) ROW IG0 (register 1.-529): THE DISCREPANCY WALL-IN-WAITING AND THE LEAK REPORT
if has('AU_SD')
    sd0 = G(sim0,'AU_SD'); tl0 = G(sim0,'AU_TLS');
    fprintf(fid,'\n=== (D) ROW IG0: THE STATISTICAL DISCREPANCY AU_SD = GDP(E) - sum GVA - IO-weighted TLS (the principal''s invariant: 0 in any simulation) ===\n');
    fprintf(fid,'no-shock, %% of GDP at Q1 / Q20 / Q100 / Q%d:  TLS %8.3f %8.3f %8.3f %8.3f | SD %8.4f %8.4f %8.4f %8.4f\n', T, 100*tl0(DQ)./yer(DQ), 100*sd0(DQ)./yer(DQ));
    wsd = max(abs(sd0./yer));
    fprintf(fid,'DISCREPANCY WALL (row IG2''s exit; NOT YET ENFORCED): max |AU_SD|/AU_YER on the no-shock path = %.3e against 1e-12 : %s\n', wsd, ternary(wsd < 1e-12, 'PASS', 'FAIL'));
    fprintf(fid,'DISCREPANCY DRIFT: the SD share moves %+.4f pp of GDP from Q1 to Q%d (the wedge share moves %+.4f; TLS takes the rest)\n', 100*(sd0(T)/yer(T) - sd0(1)/yer(1)), T, 100*(w(T)/yer(T) - w(1)/yer(1)));
    if has('AU_GDPI_N') && has('AU_SD_N')
        gi0 = G(sim0,'AU_GDPI_N'); yn0 = G(sim0,'AU_YEN'); sn0 = G(sim0,'AU_SD_N');
        fprintf(fid,'INCOME ACCOUNT (identity by construction): max |AU_YEN - AU_GDPI_N - AU_SD_N| = %.3e $bn; nominal SD_N at Q1 / Q%d = %.3f / %.3f %% of GDP(E) (REPORT: a price-side object)\n', ...
                max(abs(yn0 - gi0 - sn0)), T, 100*sn0(1)/yn0(1), 100*sn0(T)/yn0(T));
    end
    fprintf(fid,'LEAK REPORT: a +1 %% TEMPORARY sector gap (one-quarter +0.01 on its residual). Per $ of the shocked sector''s GVA change dQ:\n');
    fprintf(fid,'  delivered to GDP dY/dQ | into the discrepancy dSD/dQ | into taxes dTLS/dQ | other sectors dQo/dQ   and the u-gap change (pp)\n');
    ARM = {'res_AU_YHAT_AG_GAP','AU_Q_AG','farm'; 'res_AU_YHAT_DW_GAP','AU_Q_DW','dwellings'; 'res_AU_YHAT_NMK_GAP','AU_Q_NMK','non-market'};
    for k = 1:size(ARM,1)
        j = find(strcmp(exonB, ARM{k,1}), 1);
        if isempty(j), fprintf(fid,'LEAK %-11s ABSENT (%s is not an exogenous)\n', ARM{k,3}, ARM{k,1}); continue, end
        X3 = innov0B.data; X3(1,j) = X3(1,j) + 0.01; s3 = simul_backward_model(initB, T, dseries(X3, lastB+1, exonB));
        dq = G(s3,ARM{k,2}) - G(sim0,ARM{k,2}); dy = G(s3,'AU_YER') - yer; dsd = G(s3,'AU_SD') - sd0; dtl = G(s3,'AU_TLS') - tl0;
        dall = zeros(T,1); for kk = 1:size(SEC,1), dall = dall + G(s3,SEC{kk,1}) - G(sim0,SEC{kk,1}); end
        du = G(s3,'AU_U_GAP') - G(sim0,'AU_U_GAP');
        for q = [1 4 20]
            if abs(dq(q)) > 1e-9, r = [dy(q) dsd(q) dtl(q) dall(q)-dq(q)]/dq(q); else, r = NaN(1,4); end
            fprintf(fid,'LEAK %-11s Q%-2d dQ %+9.5f $bn | GDP %+8.4f | SD %+8.4f | TLS %+8.4f | other %+8.4f | u-gap %+8.5f\n', ARM{k,3}, q, dq(q), r, du(q));
        end
        fprintf(fid,'LEAK %-11s max |dSD|/AU_YER over the path = %.3e (the wall on this arm, not yet enforced)\n', ARM{k,3}, max(abs(dsd./yer)));
    end
    fprintf(fid,'  mining is NOT an arm here: the mining gap AU_QM_GAP has no own residual (it is driven by commodity prices); row IG3 builds its delivery and its arm\n');
end
"""
edit('probes/sector_layer_probe.m', [("fprintf(fid,'\\nSECTOR LAYER PROBE: DONE\\n');", PROBE + "fprintf(fid,'\\nSECTOR LAYER PROBE: DONE\\n');")])
p = os.path.join(DD, 'probes/sector_layer_probe.m'); s = open(p, encoding='utf-8').read()
if 'function s = ternary' not in s:
    s = s.rstrip('\n') + "\n\nfunction s = ternary(c, a, b)\nif c, s = a; else, s = b; end\nend\n"; open(p, 'w', encoding='utf-8').write(s)

# ---------------------------------------------------------------- 4. lr_probe: the discrepancy as a REPORT row in all three regimes
edit('probes/lr_probe.m', [
    ("'AU_W_G_GAP','AU_NFA_GDP','AU_TB_GAP','AU_INC_OUT_GAP'};", "'AU_W_G_GAP','AU_NFA_GDP','AU_TB_GAP','AU_INC_OUT_GAP', ...\n        'AU_SD_GDP'};   % ROW IG0 (register 1.-529): the statistical discrepancy, % of GDP -- a REPORT row on every arm, never a wall until row IG2"),
    ("  case 'AU_NFA_GDP'   % ⭐ ROW N2.1: the NFA stock.", "  case 'AU_SD_GDP'     % ROW IG0: ALREADY PERCENT of GDP (a visible *100 in its identity); pp deviation, REPORT only\n    unit = 'pp'; ok = has(key); if ok, x = dv(key); end\n  case 'AU_NFA_GDP'   % ⭐ ROW N2.1: the NFA stock."),
    ("       'AU_W_G_GAP','AU_NFA_GDP'};   % ⭐ ROW W0.1/N2.1: the stock ratios, REPORTED.", "       'AU_W_G_GAP','AU_NFA_GDP','AU_SD_GDP'};   % ⭐ ROW W0.1/N2.1: the stock ratios, REPORTED. (+ AU_SD_GDP, ROW IG0)"),
    ("'AU_TB_GAP','AU_INC_OUT_GAP'}], NaN, NaN, 'report');", "'AU_TB_GAP','AU_INC_OUT_GAP','AU_SD_GDP'}], NaN, NaN, 'report');"),
    ("                'AU_W_G_GAP','AU_NFA_GDP'}, NaN, NaN, 'report');   % ⭐ ROW W0.1/N2.1", "                'AU_W_G_GAP','AU_NFA_GDP','AU_SD_GDP'}, NaN, NaN, 'report');   % ⭐ ROW W0.1/N2.1"),
    ("'cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','cum_B_ROW','AU_TB_GAP','AU_INC_OUT_GAP'}, NaN, NaN, 'report');", "'cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','cum_B_ROW','AU_TB_GAP','AU_INC_OUT_GAP','AU_SD_GDP'}, NaN, NaN, 'report');"),
])

# ---------------------------------------------------------------- 5. pilot_gate: WALL 1 replication + WALL 13 (the generated parameters)
W13 = r"""
% --- WALL 13, ROW IG0 (register 1.-529): THE IDENTITIES BLOCK'S GENERATED PARAMETERS ARE THE BRIDGE'S. build_sector_layer.m writes
% simulation/identities/parameter-values.inc from tls_weights() on every pilot; this wall reads the COMPILED joint model and asserts the
% seven au_tlsp_* equal a fresh tls_weights() call, so a stale generated file (or a hand edit of it) cannot reach a battery.
% ⚠ The printed csv carries 6 decimals, so equality is to %.16g of the SAME parsed number, not to the Table 4/5 arithmetic.
frep('\nWALL 13 the identities block''s au_tlsp_* are the bridge''s tlsp_* rows (ROW IG0):\n');
tw13 = tls_weights(); f13 = {'c','ibx','ih','gc','gi','x','inv'}; ok13 = true;
for k13 = 1:numel(f13)
    pn = ['au_tlsp_' f13{k13}]; i13 = find(strcmp(M_.param_names, pn), 1);
    if isempty(i13), frep('        %-12s ABSENT from the compiled model\n', pn); ok13 = false; continue, end
    d13 = abs(M_.params(i13) - tw13.(f13{k13}));
    frep('        %-12s compiled %.10f  bridge %.10f  |diff| %.1e\n', pn, M_.params(i13), tw13.(f13{k13}), d13);
    if ~(d13 < 1e-12), ok13 = false; end
end
frep('WALL 13 the seven purchasers''-price tax contents reached the compiled model unchanged : %s\n', string(ok13));
if ~ok13, allpass = false; end

"""
edit('gates/pilot_gate.m', [
    ("           'AU_TAU_GST_GAP', false};", "           'AU_TAU_GST_GAP', false; ...\n           ... % ROW IG0 (register 1.-529): the discrepancy account's RESIDUAL-FREE identities -- their histories are generated by their own laws\n           'AU_TLS', true; 'AU_SD', false; 'AU_GDPI_N', true};"),
    ("\nfrep('\\n');\nif allpass\n    frep('PILOT GATE: ALL PASS\\n');", W13 + "\nfrep('\\n');\nif allpass\n    frep('PILOT GATE: ALL PASS\\n');"),
])
print('apply_IG0: done -- now rebuild (run_pilot), then run_sector_probe.sh, then the guard sweep')
