#!/usr/bin/env python3
"""apply_IOC2.py -- row IOC2 (R397, PREREG_IOC2.md): nominal closure. --root <auspac dir>; every anchor asserted once."""
import os, re, shutil, sys
root = sys.argv[sys.argv.index('--root') + 1]; HERE = os.path.dirname(os.path.abspath(__file__))
def sub(rel, a, b):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read(); assert s.count(a) == 1, (rel, a[:60], s.count(a)); open(f, 'w', encoding='utf-8').write(s.replace(a, b))
sub('simulation/identities/model.inc', "[name='AU_VN_NM', type='longrun']\nAU_VN_NM = AU_Q_NM*exp((AU_P_QNM_L + AU_PADJ_NM)/100);   // market nominal VA (AU_P_QNM_L is already absolute)",
    "[name='AU_VN_NM_H', type='longrun']\nAU_VN_NM_H = AU_Q_NM*exp((AU_P_QNM_L + AU_PADJ_NM)/100);   // market nominal VA at the host price (AU_P_QNM_L is already absolute)\n\n[name='AU_VN_NM', type='longrun']\nAU_VN_NM = AU_YEN*(1 - AU_SDN_S) - AU_VN_M - AU_VN_NMK - AU_VN_DW - AU_VN_AG - AU_TLS_N;   // ROW IOC2 (R397): nominal market VA is the residual of nominal GDP, as AU_Q_NM is of real GDP (P-8); the timing gap between VA and expenditure prices lands on the market margin\n\n[name='AU_MARGIN_NM', type='longrun']\nAU_MARGIN_NM = 100*(AU_VN_NM/AU_VN_NM_H - 1);   // ROW IOC2: the market margin, % of market VA at the host price; 0 on the no-shock path")
sub('simulation/identities/model.inc', "AU_SD_N = AU_YEN - AU_GVAN - AU_TLS_N;   // the NOMINAL discrepancy. REPORT, never a wall: it closes only if the VA deflators and the expenditure deflators are IO-consistent, which is the price side (PEER-A pg to pst, row IG8), not this module",
    "AU_SD_N = AU_YEN - AU_GVAN - AU_TLS_N;   // the NOMINAL discrepancy. ROW IOC2 (R397): = AU_SDN_S*AU_YEN by construction, so a shock cannot move its share (Check IOA S5); history keeps the data")
sub('simulation/identities/endogenous.inc', "var\n", "var\n\tAU_VN_NM_H\n\tAU_MARGIN_NM\n")
sub('simulation/identities/exogenous.inc', "varexo\n", "varexo\n\tAU_SDN_S\n")
sub('data/build_sector_layer.m', "dbase.AU_TLS_N = dseries(tlsn, d0, 'AU_TLS_N'); dbase.AU_SD_N = dseries(yen - gvan - tlsn, d0, 'AU_SD_N');",
    "dbase.AU_TLS_N = dseries(tlsn, d0, 'AU_TLS_N'); dbase.AU_SD_N = dseries(yen - gvan - tlsn, d0, 'AU_SD_N');\n% ROW IOC2 (R397, register §1.-1101): on history the share IS the data discrepancy, so AU_VN_NM's residual form returns the data and the margin is 0.\ndbase.AU_SDN_S = dseries((yen - gvan - tlsn) ./ yen, d0, 'AU_SDN_S'); dbase.AU_VN_NM_H = dseries(VN(:, 2), d0, 'AU_VN_NM_H'); dbase.AU_MARGIN_NM = dseries(zeros(size(yen)), d0, 'AU_MARGIN_NM');")
sub('parity/auspac_baseline.m', "\ninnov0 = dseries(X0, last+1, exon);",
    """
% ROW IOC2 (R397, register §1.-1101): the nominal discrepancy SHARE on the projection, READ from sdn_share_path.txt (the no-shock fixed point, sdn_share_path.m) when that file is on this
% model and this launch; otherwise the launch share is held and the line below says so (Check RC guards the file; a held share leaves a no-shock margin, a differenced experiment is unmoved).
jsn = find(strcmp(exon, 'AU_SDN_S'), 1);
if ~isempty(jsn)
    sl = dbase_full{'AU_SDN_S'}(last).data; assert(isfinite(sl), 'auspac_baseline ROW IOC2: no finite launch AU_SDN_S');
    X0(:, jsn) = sl; spf = fullfile(root, 'parity', 'sdn_share_path.txt'); srcS = 'launch share HELD: no path file';
    if isfile(spf)
        st = fileread(spf); tm = regexp(st, 'model_md5=([0-9a-f]{32})', 'tokens', 'once'); tl = regexp(st, 'launch=(\\S+)', 'tokens', 'once');
        mdB = java.security.MessageDigest.getInstance('MD5'); fB = fopen(fullfile(root, 'model', 'consumption_joint.mod'), 'r'); mdB.update(fread(fB, Inf, '*uint8')); fclose(fB);
        if strcmp(tm{1}, sprintf('%02x', typecast(mdB.digest(), 'uint8'))) && strcmp(tl{1}, char(last))
            tv = regexp(st, '(?m)^S=(\\S+)$', 'tokens'); sv = cellfun(@(c) str2double(c{1}), tv); n3 = min(numel(sv), size(X0, 1));
            X0(1:n3, jsn) = sv(1:n3); X0(n3+1:end, jsn) = sv(n3); srcS = 'sdn_share_path.txt';
        else, srcS = 'launch share HELD: the path file is on another model or launch'; end
    end
    fprintf('auspac_baseline ROW IOC2: AU_SDN_S from %s (launch %.5f)\\n', srcS, sl);
end

innov0 = dseries(X0, last+1, exon);""")
sub('run_unconditional.sh', 'echo "== 1. calibrating on the backward model (T=$T) =="',
    """# ROW IOC2 (R397, register §1.-1101): the no-shock discrepancy share, before the calibration and again on its scalars.
sdn_path() { $M -batch "addpath('$DYN'); dynare_config; r=fullfile(pwd,'auspac'); addpath(r); addpath([r '/parity']); addpath([r '/probes']); cd([r '/model']); sdn_share_path" > auspac/ledger/logs/SDN_path.log 2>&1
  grep -q "SDN SHARE PATH: DONE" auspac/parity/sdn_share_path.txt 2>/dev/null || { echo "⛔ no share path -- read auspac/ledger/logs/SDN_path.log"; [ -s "$KEEP" ] && cp "$KEEP" "$REP"; exit 1; }; }
sdn_path
echo "== 1. calibrating on the backward model (T=$T) =="
""".rstrip('\n'))
sub('run_unconditional.sh', 'echo ""; echo "== 2. the no-shock path in R0 / MCE / HY', 'sdn_path\necho ""; echo "== 2. the no-shock path in R0 / MCE / HY')
sub('aux/check_rebase_calibration.py', "# ROW IG2 (register 1.-539): S5 -- a model whose market GVA is the demand residual",
    """# ROW IOC2 (R397, register §1.-1101): S6 -- a model with the exogenous discrepancy share carries a CONVERGED no-shock path on THIS model.
_spf = os.path.join(ROOT, 'auspac', 'parity', 'sdn_share_path.txt')
if re.search(r'^\\s*AU_SDN_S\\s*$', open(mod, encoding='utf-8').read(), re.M):
    _st = open(_spf, encoding='utf-8').read() if os.path.isfile(_spf) else ''
    _m = re.search(r'^model_md5=([0-9a-f]{32})$', _st, re.M)
    if 'SDN SHARE PATH: DONE' not in _st or not _m or _m.group(1) != hashlib.md5(open(mod, 'rb').read()).hexdigest():
        print('CHECK RC: FAIL (1 finding(s)) -- S6 the share path auspac/parity/sdn_share_path.txt is missing or on another model; run zsh auspac/run_unconditional.sh 200'); sys.exit(1)
# ROW IG2 (register 1.-539): S5 -- a model whose market GVA is the demand residual""")
sub('probes/io_account_probe.m', "'AU_IAD_L','AU_YHAT_DW_GAP','AU_C_RDEV'};", "'AU_IAD_L','AU_YHAT_DW_GAP','AU_C_RDEV','AU_SD_N','AU_YEN','AU_MARGIN_NM'};")
sub('aux/check_io_account.py', "  S4  negative control: a 1 % error planted in one non-market coefficient must fail S1\n",
    "  S4  negative control: a 1 % error planted in one non-market coefficient must fail S1\n  S5  ROW IOC2: no arm moves the nominal discrepancy SHARE from the no-shock path (wall 1e-10, a fraction of nominal GDP); the market margin takes the timing gap and is printed\n")
sub('aux/check_io_account.py', "    plant = dict(p); plant['au_n_cnr']",
    """    shr = lambda arm: [D[arm][q]['AU_SD_N']/D[arm][q]['AU_YEN'] - D['base'][q]['AU_SD_N']/D['base'][q]['AU_YEN'] for q in sorted(D[arm])]
    S5 = max(abs(v) for a in arms for v in shr(a))
    if S5 > 1e-10: F.append('S5 a shock moved the nominal discrepancy share by %.3e' % S5)
    plant = dict(p); plant['au_n_cnr']""")
sub('aux/check_io_account.py', "        print('\\n'.join(L))\n", "        L += ['', 'market margin, %% of market VA at the host price, RMS Q1-40, deviation from no-shock: ' + '  '.join('%s %.3f' % (a, math.sqrt(sum((D[a][q]['AU_MARGIN_NM'] - D['base'][q]['AU_MARGIN_NM'])**2 for q in range(1, 41))/40)) for a in arms)]\n        print('\\n'.join(L))\n")
shutil.copy(os.path.join(HERE, 'sdn_share_path.m'), os.path.join(root, 'probes', 'sdn_share_path.m'))
print('apply_IOC2: applied')
