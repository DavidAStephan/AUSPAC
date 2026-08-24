# FINDINGS P67C — ✅ LANDED. The user-cost bridge divided by **100** where production divides by **`uc_k_ss`**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: c18a663544fa (post-P67C) | repo-head: 03ec7b67 (tree DIRTY, nothing committed) | flags: REGIME=0 | written: 2026-08-25 -->

Rule: `DECISION_RULE_P67C.md` (pre-registered before any edit). Evidence: `p67c_step/`.
Twin `d62d3438fb25` → **`c18a663544fa`**; param 299 → **300** (`au_uc_k_ss`).

## §1 HEADLINE — Check Z **DEFECT 27 → 24**, TIER-1 structural misses **17 → 11**

| | P67B tree | P67C | |
|---|---|---|---|
| Check Z DEFECT | 27 | **24** | ✅ |
| shock battery TIER-1 structural miss | 17 legs | **11** | ✅ |
| shock battery UNATTRIBUTED | 28 | **23** | ✅ |
| equivalence INSIDE / NEAR | 11 / 23 | **12 / 27** | ✅ |
| `ib_nm` attributed-unported | 10 | **7** | ✅ |
| TIER-2 phase miss | 63 | 66 | ⚠ worse |

**Eight of the nine `eps_pibar_au` DEFECTs the driver named as the biggest cluster are SIGN-FIXED**
— gdp, consumption, dwelling investment, imports, unemployment (rate + gap), policy rate (ann + qtr):

```
eps_pibar_au gdp_pct               cert +0.5729   -0.0326 -> +0.6557   SIGN FIXED
eps_pibar_au consumption_pct       cert +0.3905   -0.0986 -> +0.3325   SIGN FIXED
eps_pibar_au imports_pct           cert +1.0704   -0.0442 -> +1.9460   SIGN FIXED
eps_pibar_au unemployment_rate_pp  cert -0.1580   +0.0140 -> -0.2808   SIGN FIXED
eps_pibar_au policy_rate_ann_pp    cert +0.1505   -0.0507 -> +0.3085   SIGN FIXED
```

That is the mechanism the rule predicted: the IB leg drives gdp → unemployment (Okun) → the Taylor
inputs, so one bridge pays a whole cluster.

## §2 THE PREDICTIONS, SCORED HONESTLY — 2 of 5 true, and the two failures are informative

- ✅ **P-C1 (headline).** Predicted **+3.7 … +8.3, point ≈ +7.4**. Measured
  **+0.1843 → +6.9847** against cert +5.1220. Inside the range, **6% off the point estimate**;
  realised factor **37.9×** against the 40.42× partial-equilibrium bridge gain. The analytic model
  of §2 is confirmed.
- ⛔ **P-C2 (phase preserved, Q11–Q15) — FALSE.** Peak moved **Q13 → Q10**, `dq = −3`.
  **Why I was wrong:** I argued "a bridge rescale is a pure gain change and must not move the
  phase". The leg is a **sum of two channels with different timing** (user cost and accelerator);
  changing their relative weight necessarily moves the peak. The premise was wrong, not the
  measurement. ⭑ TIER-2 phase miss rising 63 → 66 is the same effect, and it is the price of §1.
- ⛔ **P-C3 (`eps_i` improves to −0.6…−1.4) — FALSE, it overshot to −2.8316** (cert −2.1568).
  **Why I was wrong:** I scaled the prediction by `rkb_channel_probe`'s measured 13.6% rate-channel
  share. **That share was measured AT THE OLD BRIDGE.** Multiplying the rate channel by 40× makes it
  dominant, so "only 1/7 of the leg is mis-scaled" was a linear reading of a reweighting. ⚠ The
  probe's number was not stale — my use of it was.
- ~ **P-C4 (accelerator-only legs move < 25%)** — `eps_c` −3.2% ✅, `eps_pop_bar` +24.8% ✅,
  **`eps_ustar` +25.2%** — marginally OUTSIDE the stated bound. Recorded as a near-miss, **not
  softened**. Cause is real: `AU_Q_GAP`'s `theta_kq` bridge changed too, so the Tobin-q accelerator
  now carries a 40× larger user-cost component on any shock that moves rates at all.
- ✅ **P-C5.** DEFECT below 27: **24**.

**⛔ THE §6 FALSIFICATION CLAUSE DID NOT FIRE.** It required ≥10×; the leg moved **37.9×**. The step
is not inert — contrast P68 pass 3, which was fully green and bit-identical.

## §3 ⚠ WHAT GOT WORSE — reported as prominently as what improved (driver §9)

**FOUR legs flipped to the WRONG sign:**

```
eps_s        business_investment_pct  cert -2.1201   -1.3994 -> +1.7838   ⛔
eps_wdr      business_investment_pct  cert +0.1454   +0.1280 -> -0.2491   ⛔
eps_pibar_au exports_pct              cert +0.5423   +0.0057 -> -0.0469   (both ~0 vs cert 0.54)
eps_pibar_au real_exchange_rate_pct   cert +0.9186   +0.0088 -> -0.0528   (both ~0 vs cert 0.92)
```

**Twelve legs moved materially further** from the certificate — `eps_tot_perm` (gdp, business
investment, govt consumption, imports), `eps_wdr` (gdp, imports), `eps_g`/business investment,
`eps_ustar`/`eps_pop_bar` business investment and imports, `eps_s`/imports, `eps_pibar_au`/CPI.

⭑ **THE READING, and it is the driver's own doctrine.** `eps_s` and `eps_wdr` business investment
did not break *because* the bridge is wrong — they broke because the user-cost channel is now
**strong enough to dominate**, which exposes a rate response that was already wrong-signed and was
being **hidden by a 40× attenuation**. Driver §0: *"an attribution that excuses a leg on grounds
that no longer hold does not make the twin match — it hides a live IRF gap. Make the measurement
STRICTER and the gap VISIBLE."* Two magnitude excuses became visible sign defects. That is the
port working, and the successor work is now correctly aimed. `[inferred]` — the attribution to a
wrong-signed rate response is not yet measured; **`rb3a_probe_report.txt`'s standing
`the 10y RISES on a tightening : false` is the candidate object** and is P67E's first read.

## §4 ⚠ A REAL REGRESSION IN A PROBE — RB3A no longer solves

`probes/rb3a_probe_report.txt` reached **`KILL at K0`** cleanly on P65, P66, P67B and P68R. Under
P67C it produces **NaN across the whole E3 ladder**, `Failed to solve perfect foresight model`
(`err. = 1138.26`, max iterations), then dies on `fprintf` of a `<missing>` string
(`rb3a_probe.m:295`) and MATLAB segfaults at teardown (the §1.-66 pattern).

**NOT a K1, and the reason is stated rather than assumed:** K1 is *a wall GREEN on the P67B tree
turning RED*. RB3A's verdict was already **KILL** — R-B3(a) (the model-consistent EH 10y) is a
permanently rejected variant, option (b) is the recorded stance (§1.-101/-108), and it is a probe,
not a battery wall. **Every live PF wall still passes** (`pf_phase0`, `pf_phase2` with correctness
relres **3.342e-15** against a 1e-10 wall, `pf_e2_e3`, `cutover_package`, `step5_belief_layer`,
PARITY 1 and 3 tokens byte-identical to P68R's).

**What it means `[stated]`:** the already-rejected RB3A variant is non-solving at the corrected
channel strength. **What it does NOT mean `[inferred]`:** nothing about the shipped twin, which
solves. ⭑ Two things are nonetheless OWED: `rb3a_probe.m:295` should not crash on a NaN leg — a
probe that cannot report its own failure is the "a gate report is not proof the gate ran" class —
and the non-solve is a finding about that variant worth a line in its record.

## §5 WHAT THIS SETTLES ABOUT THE DRIVER'S OWN PLAN

⛔ **The driver's STEP 1 hypothesis is REFUTED and should not be re-chased.** The driver, §1.-158(4)
and §1.-162 all attribute the 28× to production's `uc_k` being a **full Jorgenson WACC** where the
twin has a 10y gap plus a Fisher term. **It never could have been:** the anchor enters `uc_k`
(`au_pac.mod:2772`) exactly once at coefficient −1, so spreads, `cg_k`, `rp_k` and `alpha_CIT` are
additional *drivers* and cannot scale the anchor's own coefficient. The whole 28× was one divisor.
**The rest of the WACC remains unported and is still worth doing (P67E) — but it owes nothing to
this cluster.** `[stated]`

⭑⭑⭑ **AND IT IS THE FOURTH MODEL-STATE CLAIM OF THE §1.-158 CLASS**, after ledger C-3,
`pv_i_uip` and `b_pibar_au`. It was written in three places — `data/build_dbase.m:29`,
`blocks/business_inv.m:102`, and **`PROBE_P67A.md` §3 itself**, which quotes
`rKB_hat = uc_k_gap/100 (:2149)` while **dropping `a_rKB_uc` from the line it was quoting**.
⚠ **Check R cannot catch this class:** every name in the claim EXISTS; only the *object* is wrong.
That is Check R's stated limit, live for the second time (P65's `pv_i_uip` was the first).
All three sites are corrected in place with `[superseded]`, dated, not deleted.

## §6 THE NAMED SUCCESSOR — P67D, with its prediction already falsifiable

Both surviving overshoots are **ONE cause**: production's `uc_k` is a **static identity**, but the
twin's `AU_RKB_GAP` is an **AR(1)** at `au_rkb_ar_L1 = 0.2278`, which amplifies **every** driver by
`1/(1−0.2278) = 1.295`. Production removes exactly this by *deriving*
`a_rKB_uc = 100*(1−rho_rKB_aux)/uc_k_ss`, which normalises the long-run gain to `1/uc_k_ss` and makes
it **independent of the AR**. The twin has no such normalisation.

Measured overshoots against the predicted 1.295: `eps_pibar_au` **6.9847/5.1220 = 1.364**;
`eps_i` **2.8316/2.1568 = 1.313**. ⭑ Both within 5% of 1.295, from two different drivers.

**P67D's pre-registered prediction:** dividing the AR gain out lands
`eps_pibar_au` at **≈ +5.39** (cert 5.122, 1.05×) and `eps_i` at **≈ −2.19** (cert −2.157, 1.01×).
