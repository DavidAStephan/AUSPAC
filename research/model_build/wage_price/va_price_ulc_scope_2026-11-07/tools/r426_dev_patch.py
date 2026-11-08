# r426_dev_patch.py -- ruling R426 (register §1.-1157): Tier D only, on the GENERATED joint. The two deflator laws Check RP and deflator_t0.m
# found non-homogeneous in the market price level after row WP3 (base drift), written so a market-level shift passes one for one:
#  (1) dwellings: the VA price law in the RELATIVE price, AU_PI_Q_DW - m = rho*(AU_PI_Q_DW(-1) - m(-1)) + phi*AU_PIW_GAP + res, m = diff(AU_PQ_NM_CYC)
#      (the market's detrended inflation, the same detrending as AU_PI_Q_DW); rho stays at the record's 0.820 here (Tier D does not re-estimate);
#  (2) government: the (1 - rho - alpha) share reads market VA inflation 100*diff(log(AU_PQ_NM)), not the target path.
import sys
p = sys.argv[1]; t = open(p).read()
E = [('AU_PI_Q_DW =  au_rho_pdw*AU_PI_Q_DW(-1)+au_phi_w_pdw*AU_PIW_GAP+res_AU_PI_Q_DW;',
      'AU_PI_Q_DW =  diff(AU_PQ_NM_CYC)+au_rho_pdw*(AU_PI_Q_DW(-1)-diff(AU_PQ_NM_CYC(-1)))+au_phi_w_pdw*AU_PIW_GAP+res_AU_PI_Q_DW;'),
     ('+(au_piss_au+AU_PITAR_DEV)*(1-au_rho_pg-au_alpha_pg)+res_AU_PI_G;',
      '+100*diff(log(AU_PQ_NM))*(1-au_rho_pg-au_alpha_pg)+res_AU_PI_G;')]
for old, new in E:
    assert t.count(old) == 1, 'R426 patch: anchor found %d times: %r' % (t.count(old), old[:60]); t = t.replace(old, new)
open(p, 'w').write(t); print('R426 patch: dwelling VA price law relative to the market; government deflator anchor on market VA inflation')
