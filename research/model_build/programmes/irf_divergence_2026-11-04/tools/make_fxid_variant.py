#!/usr/bin/env python3
"""make_fxid_variant.py -- programme IRD, row IRD1 Tier 0 (register §1.-1130): write auspac/model/consumption_joint_fxid.mod, a DIAGNOSIS-ONLY copy
of the live joint (R0D_MOD convention, r0_supply_diag.m:20: never scoreable, deleted after the Tier 0) in which the nominal exchange rate obeys the
real-exchange-rate IDENTITY instead of the PPP error-correction law:
    record   AU_E_L = AU_E_L(-1) + res + d(AU_S_GAP) + d(AU_S_BAR) - au_lambda_ppp*(AU_PCM_AUD_L(-1) - AU_PQ_NM_CYC(-1) - AU_S_BAR(-1))
    variant  AU_E_L = AU_S_GAP + AU_S_BAR + AU_PQ_NM_CYC - AU_PCM_F_L + res_AU_E_L
so the PPP real rate AU_PCM_AUD_L - AU_PQ_NM_CYC (= AU_E_L + AU_PCM_F_L - AU_PQ_NM_CYC) equals AU_S_GAP + AU_S_BAR + res by construction: the latent
gap the trade, commodity-price (R368) and NFA equations read IS the real rate. All objects PERCENT (prices.mod:1425-1428). On history res_AU_E_L is
the identity's own residual (calibrated by the baseline). Usage: python3 make_fxid_variant.py [--remove]"""
import pathlib, sys
M = pathlib.Path(__file__).resolve().parents[5]/'auspac'/'model'; src, dst = M/'consumption_joint.mod', M/'consumption_joint_fxid.mod'
if '--remove' in sys.argv:
    for p in M.glob('consumption_joint_fxid*'):
        if p.is_file(): p.unlink()
    import shutil
    for d in [M/'consumption_joint_fxid', M/'+consumption_joint_fxid']:
        if d.exists(): shutil.rmtree(d)
    print('make_fxid_variant: removed'); sys.exit()
t = src.read_text()
old = "\tAU_E_L =  AU_E_L(-1)+res_AU_E_L+AU_S_GAP-AU_S_GAP(-1)+AU_S_BAR-AU_S_BAR(-1)-au_lambda_ppp*(AU_PCM_AUD_L(-1)-AU_PQ_NM_CYC(-1)-AU_S_BAR(-1));"
new = "\tAU_E_L =  AU_S_GAP+AU_S_BAR+AU_PQ_NM_CYC-AU_PCM_F_L+res_AU_E_L;   // IRD1 Tier 0 VARIANT: the real-rate identity (make_fxid_variant.py)"
assert t.count(old) == 1, 'make_fxid_variant: the record AU_E_L law is not found exactly once'
dst.write_text(t.replace(old, new)); print('make_fxid_variant: wrote', dst)
