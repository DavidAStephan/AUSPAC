# PRE-REGISTRATION — BGP COHERENCE, STEP BGP1 (Ruling 1, parts 1a + 1b-i)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 3e2c4d50 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31, BEFORE any edit -->

**The principal's ruling (2026-08-31):** *"ok, implement as you recommend"* on the decision memo:
one BGP rate `g_y*` in the twin's projection; heads track hours; mining capex grows at `g_y*`
with the de-drift aligned; charter: *"to the degree possible, replicate production however, we
should not be afraid of making changes where we think there are technical or economic reasons."*

**Evidence base:** `probes/bgp_split_probe_report.txt` (2026-08-31, controls held);
`research/model_build/numerics_bgp/bgp_audit_2026-08-31/FINDINGS_BGP_TRENDS.md` incl. MEASUREMENT UPDATE; register
§1.-221/-222/-223.

## ⭐⭐⭐ THE 1b DIAGNOSIS SHARPENED DURING SCOPING — IT IS A PORTING SEAM, NOT A DEVIATION

§1.-223(2) attributed the flat capex to the exact `±0.1269` cancellation. Scoping found the
SPEC for the fix **in production's own equation**: `au_pac.mod:2396` (REGIME=0
`pac_expectation_pac_ib_m`) feeds the `-b0` slot
`theta_ibm_cf*(1-s_rent_m)*pcom_level(-1)/100` — **"the COMMODITY COMPONENT of the target
(what the companion actually forecasts), NOT the full ib_m_hat"** — and its F1b comment names
the failure verbatim: *"Feeding it the FULL target would cancel the EC completely and so ZERO
the long-run effect of every target driver the companion does not carry — above all
ln_Leff_cyc."* The twin's cherrypick Zimic rename (`AU_IB_M_tmp->AU_IB_M_O`) collapses
belief-law and live-law into one symbol, so the joint feeds the h literal the FULL trending
target — exactly the case production's comment forbids. Algebra: with the full target in the
`-b0` slot the host reduces to `dln y = -b0*y(-1) + stationary terms` ⇒ **no balanced growth
path exists; y parks at a constant** — which is the measured `g(dln AU_IB_M) = +0.0000`.
⇒ **1b-i copies production's own F1b form into the twin. Fidelity repair.**

## THE EDITS (all four, one battery)

1. **1a** `parity/twin_baseline.m`: new `opts.nsup_mode`, DEFAULT `'bgp'` — the projection
   extends `AU_NSUP_L` at `gder.AU_LSUP_L` (heads track hours; constant participation and
   hours-per-head in the long run). `'sample'` keeps the old full-sample-mean derivation as the
   sensitivity mode. TRENDS list reordered so `AU_LSUP_L` derives first (asserted). `desc`
   extended with the resolved mode (§1.-119 doctrine — a returned description, never a typed
   one). Sole joint-model consumer of `AU_NSUP_L` is `AU_NSTAR_L` (`consumption_joint.mod:2343`),
   verified pre-edit.
2. **1b-i** `blocks/mining.m`: post-cherrypick guarded patch of
   `simulation/estimation/mining/model.inc` — the h own-target term
   `h_pac_mining_var_AU_IB_M_O_lag_1*AU_IB_M_O(-1)` becomes
   `h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*AU_PCOM_L(-1))`
   — the commodity component of the twin's own target, production's F1b form in the twin's
   namespace (`theta_ibm` deliberately does not reach the joint, §1.-201-era S7L1; the bridge
   `au_ibm_cf_load*(1-au_s_rent_m) = 0.9949 = theta_ibm` is asserted numerically at patch time).
   Pre-image count == 1 asserted before, post-image asserted after; documented in the block
   report BEFORE its final token.
3. `aux/check_twin_irf.py`: `nsup_mode` joins the S2 DEFAULTS registry (the §1.-107 rule — a
   new option with a default is guarded in the same edit).
4. `probes/bgp_split_probe.m`: measures the shipped mode; **C1 inertness control** — under
   `nsup_mode='sample'` the derived `g_NSUP` must read back the pre-change value 0.4485 %/q.

**NOT in this step (BGP2, separately pre-registered after BGP1 adjudicates):** aligning the
mining capacity de-drift constant (`au_g_y` inside `AU_DLN_KM`/`AU_KM_L`) to the twin's `g_y*`
+ the consistent `build_dbase` history rebuild. P4 below prices the residual drift this leaves.

## PREDICTIONS — written before any edit ran

| # | prediction | kill clause |
|---|---|---|
| P1 | late `g(AU_NSTAR_L)` = `g_LSUP` = **+0.381 ± 0.01 %/q** (was 0.4485) | ≠ ⇒ the mode did not reach the projection — abort |
| P2 | late `g(AU_PROD_TR)` = **+0.163 ± 0.02 %/q** (= g_YSTAR 0.544 − g_LSUP 0.381; NOT the full 0.175 — the CES/K settling gap of ~0.012 is real and disclosed) | < 0.14 or > 0.19 ⇒ investigate before shipping |
| P3 | late `g(dln AU_IB_M)` = `g_ELS` = **+0.556 ± 0.06 %/q** (was exactly 0) | \|g\| < 0.06 ⇒ **the patch failed its purpose — REVERT 1b-i** |
| P4 | late `g(AU_QNM_CYC)` = `au_kappa_qk_m*(g_ibm − 0.75)` ≈ **−0.10 ± 0.03 %/q** (was −0.382; the remainder is the two-BGP-rates inconsistency BGP2 exists to close) | sign ≠ − or magnitude > 0.15 ⇒ arithmetic wrong — stop |
| P5 | **0 of 136 deviation legs change verdict**; value moves at solver-floor scale only (the patched h leg differs from the old one by `dev(res_AU_IB_M_O)` and `dev(AU_ELS_L)` — the second is exogenous ≡ 0, the first is unshocked in the standard battery) | any Tier-1 structural wall breaks ⇒ **REVERT** |
| P6 | ratchets `TOTALGAP`/`INSIDE`/Check Z **unmoved** (deviation-based; §1.-221(3)) | moved ⇒ P5 was wrong — re-diagnose before accepting |

**Controls:** C1 (above, must reproduce 0.4485); C2 patch count==1 pre and post + bridge
identity < 1e-12 (a failed assert aborts the block, nothing half-patched); NC1/NC2 in
`bgp_split_probe` re-fire (trend detector sees `AU_QM_TREND`'s ramp; exact 0 on a held-flat
exogenous). Battery `BGP1` judged by report tokens, never exit codes; wait on
`dd_twin/BGP1.done` (trap 25).

**G7:** nothing re-pinned in either direction. **`dynare/` READ-ONLY** — production cited, only read.

---

# RESULTS — battery `BGP1`, adjudicated 2026-08-31 (token fresh, 0 ABORTS)

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | g(NSTAR) = 0.381 ± 0.01 | **+0.3810** (= g_LSUP exactly) | **HELD** |
| P2 | g(PROD_TR) = 0.163 ± 0.02 | **+0.1820** (YSTAR at 0.563 — capital deepening from the now-growing mining capex lifted potential ABOVE ELS, so per-head productivity landed +0.007 above the RBA's 0.175, not −0.012 below) | **HELD at the edge** — the settling-gap sign was wrong, disclosed |
| P3 | g(dln IB_M) = 0.556 ± 0.06 | **+0.5560** (= g_ELS EXACTLY; was 0.0000) | **HELD dead-on — the block has a BGP** |
| P4 | g(QNM_CYC) = −0.10 ± 0.03 | **−0.0988** (predicted −0.0989 from the measured g_ibm) | **HELD** — the residual is exactly the au_g_y-vs-g_y* seam (BGP2) |
| P5 | 0 verdict changes | **REFUTED, favourably**: 115 legs moved in value, **5 verdict transitions, 1 SIGN FLIP — `eps_pop_bar/exports_pct` −0.0024 → +0.2571 @Q200 vs cert +0.6123 @Q200 (sign AND peak quarter now match, dq = 0), DEFECT → ATTRIBUTED** — production's F1b comment names this exact leg class ("ln_Leff_cyc … 100 % of ib_m_hat under eps_pop_bar"). My "dev(ELS) = 0 always" reasoning missed that the population shock moves the trend paths themselves. T1 misses 14 → **13**; pop-GDP multiplier 0.678 → **0.714** vs cert 0.963. No wall broke — the revert clause did not fire. |
| P6 | ratchets unmoved | **REFUTED, favourably: BOTH REGRESSED RATCHETS RECOVERED TO PIN** — TOTALGAP 100 → **99 (= pin)**, INSIDE 11 → **12 (= pin)**, Check Z 39 → 36. The c_hat-era disclosed regressions are healed without any re-pin — the G7 discipline paid. |

Controls: P3 identity 8.9e-16; NC1 +0.75 fires; NC2 exact 0; **C1b 'sample' derives 0.4485** —
the sensitivity mode untouched. Check B extended (the F1b bracketed-slot form recognised by
parameter name, `check_belief_fidelity.py`); mining now **100 % REPRODUCED / ratio 1.00** on the
own-target slot, MEAN(LIVE) 67.5 → **100.0 %**.

**Post-BGP1 state of the Ruling-2 objects:** the §2A park is **LARGER** — demand deviation parks
at ≈3.3e-03 (was 1.5e-03), potential absorbs ~5 % — coherent: the F1b repair opened the
commodity→capacity→exports→demand channel and nothing on the supply side absorbs it (the
specification gap Ruling 2 addresses). T7's no-shock mean gap −0.0906 → **−0.0769** (still 7.7×
its wall, still by-design). W3e unchanged (AU_PQ 0.977, AU_IB_NM 0.135 — the §3C nominal-chain
items). New Check Z finding disclosed, not chased: `unported:consumption-remainder` 1 → 2
(attribution reshuffle under the 115-leg move).

**BGP2 (scoped, NOT implemented):** killing the last −0.099 %/q of QNM_CYC drift means aligning
`au_g_y` inside `AU_DLN_KM`/`AU_KM_L` (blocks/mining.mod:329/:408) to the twin's g_y* — and
`AU_DLN_KM` is residual-free, so the `.mod` change REQUIRES the paired `build_dbase.m:854`
history rebuild (history QNM_CYC drift then rises +0.234 → ≈+0.255, the au_g_world class:
one constant cannot serve a 1.05 %/q history and a 0.55 %/q projection). Alternative: disclose
the −0.099 as the two-rates residual. Decision returned to the principal with these numbers.
