#!/usr/bin/env python3
"""Independent dimensional verification for REVIEW_dimensions (round 2, 2026-08-04).

Every parameter value below was read from `python3 dynare/aux/model_facts.py <name>`
(compiled model, sha1 83f4a59f..., REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0).
No MATLAB/Dynare is run; no file outside this folder is written.
"""

# ---- compiled parameters [stated, model_facts] -------------------------------
mu_c, mu_ib, mu_ih, mu_g, mu_x = 0.193, 0.276, 0.161, 0.106, 0.337      # w_iad_ne_*
me_c, me_ib, me_ih, me_g, me_x = 0.027, 0.007, 0.001, 0.009, 0.014      # w_iad_e_*
w_c, w_ib, w_ih, w_gc, w_gi, w_x, w_m = 0.55, 0.13, 0.06, 0.20, 0.04, 0.25, 0.23
w_m_ne, w_m_e = 0.95, 0.05
w_ib_m, omega_m_imp = 0.21, 0.174
mu_ig_fr = 0.205        # wp1044 Eq (106) IG coefficient, per audit sec 1.1
# AU I-O contents used by the audit's T1b column
au_c, au_gfcf, au_g, au_x_re, au_ig = 0.1708, 0.2263, 0.0557, 0.1611, 0.1968

def hdr(s): print("\n" + "=" * 78 + "\n" + s + "\n" + "=" * 78)

# ---- 1. status-quo uniform-shock elasticities ---------------------------------
hdr("1. status-quo uniform +1% elasticities")
iad_sq   = mu_c + mu_ib*(1-w_ib_m) + mu_ih + mu_g + mu_x + omega_m_imp*w_ib_m
iad_e_sq = me_c + me_ib*(1-w_ib_m) + me_ih + me_g + me_x
agg_sq   = w_m_ne*iad_sq + w_m_e*iad_e_sq
print(f"  sum w_iad_ne (raw, no mining recomb) = {sum([mu_c,mu_ib,mu_ih,mu_g,mu_x]):.6f}")
print(f"  iad   (recombined) = {iad_sq:.6f}      [audit 1.051580]")
print(f"  iad_e (recombined) = {iad_e_sq:.6f}      [audit 0.056530]  -> 1/x = {1/iad_e_sq:.2f}x")
print(f"  dln_m aggregate    = {agg_sq:.6f}      [audit 1.001828]")
print(f"  NE-only fix        = {w_m_ne*1.0 + w_m_e*iad_e_sq:.6f}  [audit 0.952826]")

# ---- 2. GDP-E uniform-shock closure (NEW: not in the audit) -------------------
hdr("2. GDP-E identity closure under a uniform +1% in every demand leg")
sum_w = w_c + w_ib + w_ih + w_gc + w_gi + w_x
print(f"  sum_j w_j = {sum_w:.4f} ; sum_j w_j - w_m = {sum_w - w_m:.6f}  (must be 1)")
for lbl, e in [("status quo", agg_sq), ("NE-only fix", w_m_ne + w_m_e*iad_e_sq),
               ("both twins fixed", 1.0),
               ("kappa = mu*w/w_m (content normaliser)", None)]:
    if e is None:
        N = mu_c*w_c + ((mu_ib - w_ib_m*omega_m_imp)/(1-w_ib_m))*w_ib*(1-w_ib_m) \
            + omega_m_imp*w_ib*w_ib_m + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x
        e = N / w_m
    print(f"  {lbl:38s}: import elast {e:.6f} -> dln_Q_E = {sum_w - w_m*e:+.6f}"
          f"  (identity error {100*(sum_w - w_m*e - 1):+.3f}%)")

# ---- 3. T1a kappa vector ------------------------------------------------------
hdr("3. T1a linearisation (wp1044 mu, model w) - reproduce the audit's vector")
mu_ib_nm = (mu_ib - w_ib_m*omega_m_imp)/(1-w_ib_m)
N = mu_c*w_c + mu_ib_nm*w_ib*(1-w_ib_m) + omega_m_imp*w_ib*w_ib_m + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x
k = dict(c=mu_c*w_c/N, ib=mu_ib_nm*w_ib/N, ih=mu_ih*w_ih/N, g=mu_g*w_gc/N,
         x=mu_x*w_x/N, ibm=omega_m_imp*w_ib/N)
print(f"  mu_ib_nm = {mu_ib_nm:.10f}  [audit 0.3031139]")
print(f"  N_iad_ne = {N:.10f}  [audit 0.2571400000]")
for nm, v, ref in [("c",k['c'],0.412810),("ib",k['ib'],0.153243),("ih",k['ih'],0.037567),
                   ("g",k['g'],0.082445),("x",k['x'],0.327643),("ibm",k['ibm'],0.087968)]:
    print(f"    kappa_{nm:3s} = {v:.6f}   [audit {ref:.6f}]  diff {v-ref:+.2e}")
recomb = k['c'] + k['ib']*(1-w_ib_m) + k['ibm']*w_ib_m + k['ih'] + k['g'] + k['x']
print(f"  recombined sum = {recomb:.12f}  (must be 1)")

# ---- 4. energy counterpart: the mu_ib restatement inconsistency ----------------------
hdr("4. energy counterpart - two possible N_iad_e")
N_e_audit = me_c*w_c + me_ib*w_ib*(1-w_ib_m) + me_ih*w_ih + me_g*w_gc + me_x*w_x
me_ib_nm  = (me_ib - w_ib_m*0.0)/(1-w_ib_m)          # energy content of mining capex = 0 (model's choice)
N_e_cons  = me_c*w_c + me_ib_nm*w_ib*(1-w_ib_m) + me_ih*w_ih + me_g*w_gc + me_x*w_x
print(f"  audit's N_iad_e (mu_e_ib UNRESTATED) = {N_e_audit:.10f}  [audit 0.0209289000]")
print(f"  restated-consistent N_iad_e          = {N_e_cons:.10f}")
print(f"  ratio = {N_e_cons/N_e_audit:.6f}  -> every energy kappa differs by {100*(N_e_audit/N_e_cons-1):+.3f}%")
print(f"  energy content of I_B preserved?  audit: {me_ib*(1-w_ib_m):.6f} vs source mu_e_ib {me_ib:.6f}"
      f"  -> {100*(me_ib*(1-w_ib_m)/me_ib - 1):+.1f}%")
ke_audit = dict(c=me_c*w_c/N_e_audit, ib=me_ib*w_ib/N_e_audit, ih=me_ih*w_ih/N_e_audit,
                g=me_g*w_gc/N_e_audit, x=me_x*w_x/N_e_audit)
print("  audit energy kappa:", {a: round(b,6) for a,b in ke_audit.items()},
      "[audit c 0.709545 ib 0.043481 ih 0.002867 g 0.086005 x 0.167233]")

# ---- 5. leakage inside w_m*dln_m, against the content-accounting target -------
hdr("5. leakage inside w_m*dln_m (pp of GDP per +1% of the leg's own volume)")
ke = ke_audit
def leak(kne, kel):  return w_m*(w_m_ne*kne + w_m_e*kel)
# T1b (AU contents, audit's numbers)
au_ib_nm = (au_gfcf - w_ib_m*omega_m_imp)/(1-w_ib_m)
N_b = au_c*w_c + au_ib_nm*w_ib*(1-w_ib_m) + omega_m_imp*w_ib*w_ib_m + au_gfcf*w_ih + au_g*w_gc + au_x_re*w_x
kb = dict(c=au_c*w_c/N_b, ib=au_ib_nm*w_ib/N_b, ih=au_gfcf*w_ih/N_b, g=au_g*w_gc/N_b,
          x=au_x_re*w_x/N_b, ibm=omega_m_imp*w_ib/N_b)
print(f"  N_iad_ne(T1b) = {N_b:.6f}  [audit 0.188352]   kappa_c(T1b) = {kb['c']:.6f} [audit 0.4987]")
rows = [("c",   mu_c, me_c, k['c'], ke['c'], kb['c'], w_c,  au_c),
        ("ib_nm",mu_ib_nm, me_ib, k['ib'], ke['ib'], kb['ib'], w_ib*(1-w_ib_m), au_ib_nm),
        ("ib_m", omega_m_imp, 0.0, k['ibm'], 0.0, kb['ibm'], w_ib*w_ib_m, omega_m_imp),
        ("ih",  mu_ih, me_ih, k['ih'], ke['ih'], kb['ih'], w_ih, au_gfcf),
        ("g",   mu_g,  me_g,  k['g'],  ke['g'],  kb['g'],  w_gc, au_g),
        ("x",   mu_x,  me_x,  k['x'],  ke['x'],  kb['x'],  w_x,  au_x_re)]
print(f"  {'leg':6s} {'status quo':>11s} {'T1a':>11s} {'T1b':>11s} | {'FR content':>11s} {'AU content':>11s}"
      f" | {'T1a/FRc':>8s} {'T1b/AUc':>8s}")
tot = [0.0]*5
for nm, m_ne, m_e, kn, kel, kbb, wj, muau in rows:
    # bracket factor: the coefficient the equation puts on the leg's OWN dln
    bf = (1-w_ib_m) if nm == "ib_nm" else (w_ib_m if nm == "ib_m" else 1.0)
    if   nm == "ib_nm": sq_l = leak(mu_ib, me_ib) * bf
    elif nm == "ib_m":  sq_l = leak(omega_m_imp, 0.0) * bf
    else:               sq_l = leak(m_ne, m_e)
    t1a_l = leak(kn, kel) * bf
    t1b_l = leak(kbb, kel) * bf
    fr_t  = (m_ne + m_e) * wj          # accounting target: mu_j*w_j, FR contents
    au_t  = muau * wj                  # accounting target: mu_j*w_j, AU contents
    for i, v in enumerate([sq_l, t1a_l, t1b_l, fr_t, au_t]): tot[i] += v
    print(f"  {nm:6s} {sq_l:11.6f} {t1a_l:11.6f} {t1b_l:11.6f} | {fr_t:11.6f} {au_t:11.6f}"
          f" | {t1a_l/fr_t:8.3f} {t1b_l/au_t:8.3f}")
print(f"  {'TOTAL':6s} {tot[0]:11.6f} {tot[1]:11.6f} {tot[2]:11.6f} | {tot[3]:11.6f} {tot[4]:11.6f}"
      f"   <- T1a total = w_m = {w_m}")
print(f"\n  systematic level factor  w_m*w_m_ne/N_iad_ne = {w_m*w_m_ne/N:.6f}   (non-energy legs)")
print(f"  systematic level factor  w_m*w_m_e /N_iad_e  = {w_m*w_m_e/N_e_audit:.6f}   (energy legs)")
print(f"  T1b non-energy factor    w_m*w_m_ne/N_b      = {w_m*w_m_ne/N_b:.6f}")

# ---- 6. what the IG leg does to the T1a vector --------------------------------
hdr("6. Tier 1a' (add the IG leg) - effect on the Tier 1a numbers")
N_ig = N + mu_ig_fr*w_gi
print(f"  N with IG = {N_ig:.10f}   (was {N:.10f})  -> every kappa scales by {N/N_ig:.6f}"
      f"  ({100*(N/N_ig-1):+.3f}%)")
print(f"  kappa_c: {k['c']:.6f} -> {mu_c*w_c/N_ig:.6f} ;  consumption leakage "
      f"{leak(k['c'],ke['c']):.6f} -> {leak(mu_c*w_c/N_ig, ke['c']):.6f}")
print(f"  kappa_ig = {mu_ig_fr*w_gi/N_ig:.6f}  (new leg; currently 0)")

# ---- 7. consumption-correction accounting -------------------------------------
hdr("7. how much of the consumption correction each step delivers")
sq_c  = leak(mu_c, me_c); t1a_c = leak(k['c'], ke['c']); t1b_c = leak(kb['c'], ke['c'])
ne_only_c = leak(k['c'], me_c)
print(f"  status quo {sq_c:.6f} | NE-only {ne_only_c:.6f} | T1a {t1a_c:.6f} | T1b {t1b_c:.6f}")
print(f"  T1a/sq = {t1a_c/sq_c:.3f}x   [audit 2.32x]")
print(f"  audit's '74.8% of the total correction' = {(t1a_c-sq_c)/(t1b_c-sq_c)*100:.1f}%")
print(f"  NE-only delivers {(ne_only_c-sq_c)/(t1a_c-sq_c)*100:.1f}% of T1a's consumption correction")
print(f"  FR-content target {(mu_c+me_c)*w_c:.6f}: sq {sq_c/((mu_c+me_c)*w_c)*100:.1f}%,"
       f" T1a {t1a_c/((mu_c+me_c)*w_c)*100:.1f}%")
print(f"  AU-content target {au_c*w_c:.6f}: T1b {t1b_c/(au_c*w_c)*100:.1f}%")

# ---- 8. mining leg implied import content -------------------------------------
hdr("8. mining-capex implied import content (vs omega_m_imp = 0.174, load-bearing at :1727)")
for lbl, kk in [("status quo", omega_m_imp), ("T1a", k['ibm']), ("T1b", kb['ibm'])]:
    gdp_leak = w_m*w_m_ne*kk*w_ib_m
    print(f"  {lbl:10s}: leakage {gdp_leak:.6f} pp of GDP per +1% dln_ib_m"
          f" -> implied content {gdp_leak/(w_ib*w_ib_m):.4f}")
