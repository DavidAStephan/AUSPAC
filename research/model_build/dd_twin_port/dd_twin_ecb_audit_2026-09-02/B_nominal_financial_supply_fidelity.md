<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 9e5ba48a39e6 | written 2026-09-02 -->

# dd-twin fidelity audit — B: NOMINAL, FINANCIAL, POLICY and SUPPLY

Scope B of the 2026-09-02 audit. Production is `dynare/au_pac.mod` (4315 lines, compiled object
`dynare/aux/model_object.json`, `model_facts.py --check` = **FRESH**, `mod_sha1
81152876…`, build stamp `REGIME=0 BEVERIDGE=None COMFX=0 OPS=0`, **430 endo / 92 exo / 735
param**). The twin is `dd_twin/model/consumption_joint.mod` (2728 lines, 290 tagged equations,
`twin_model_object.json` counts **358 endo / 121 exo / 713 param**).

> ⚠ `CLAUDE.md` states the compiled object holds "740 params / 438 endo / 93 exo". The live
> stamp says **735 / 430 / 92**. `CLAUDE.md` itself says not to hand-maintain that count; this
> audit uses the live one.

## 0. Method and evidence grading

Every parameter value below was read from `dynare/aux/model_object.json` (production) or
`dd_twin/aux/twin_model_object.json` (twin) — **never from prose**, per the investigation
protocol. Equations were read line by line from both `.mod` files. `[stated]` = directly
supported by a code line or an artefact I read; `[inferred]` = a conclusion I drew from those.

Artefacts read rather than re-derived: `dd_twin/parity/monetary_irf_report.txt`,
`dd_twin/parity/equivalence_report.txt`, `dd_twin/blocks/{prices,financial,supply,wages,policy}.mod`
and their `*_block_report.txt`, `dd_twin/aux/coverage_map_pin.txt`,
`research/comparators/ecb_shock_comparison_2026-08-18/ECB_SHOCK_COMPARISON_2026-08-18.md`.
Family reference: `research/comparators/ECBMC_APPENDIX_E_F_REFERENCE.md`, `references/ecb-base.pdf`
(WP 2315), `references/wp736.pdf` (FR-BDF), `references/ecb-re-base.pdf` (WP 2965).

## 0.1 ⚠ "The family" is not one convention, and the split runs through this scope

Before any "close to ECB-BASE: yes/no" verdict is worth reading, one thing has to be said,
because it changes several of them. **On four of the five sub-blocks below, ECB-MC/ECB-BASE and
FR-BDF do different things, and both are canonical.** `ECBMC_APPENDIX_E_F_REFERENCE.md`
documents a *country block* of ECB-MC, not the closed model — it contains **no policy rule, no
FX equation and no value-added-deflator concept at all** (`U2_STN` and `U2_EXR` are exogenous
forcing variables at `:20-22`), so for policy, FX and anything named `piQ` it cannot be the
authority and the PDFs are used instead.

| | ECB-MC / ECB-BASE | FR-BDF (wp736) | AUSPAC production sits with |
|---|---|---|---|
| domestic price | Phillips curve, gap-form marginal cost, **no ECM, no target** (ECB-MC `:334`; ECB-BASE eq. 44) | **PAC host, ECM to a CES-frontier target** = efficient ULC level + MPK + markup `γ=1.31` (§4.4, eq. 44) | **FR-BDF** (a PAC host with a target) |
| CPI | ECM to `(1−ω)p_y + ω p_m`, ω from I-O tables (ECB-BASE eq. 46-47) | ECM to `(1−0.23)p_Q + 0.23 p_M`, `β3 = −0.05` (eq. 79-80) | **FR-BDF** — and near-identically calibrated (see A.3.2) |
| wage slack | **level/lagged unemployment gap** (ECB-MC `−0.0921` on `DE_G_R_LUN(-1)`; ECB-BASE `û_t`) | **PV of the expected unemployment gap** (eq. 52) | **FR-BDF** (`−kappa_w*pv_u_gap`) |
| wage long run | **ECM to a real-wage level target** = trend output per trend job + deflator wedge (ECB-MC `:320`) | **no wage-level ECM** — explicitly rejected, fn. 38 | **ECB-MC** (`lambda_rw_lvl = 0.055`) |
| potential | **Cobb-Douglas, aggregate, TOTAL capital** incl. govt + dwellings (ECB-MC `:243-245`; ECB-BASE eq. 41) | **CES, SECTORAL**, market-branch capital services ex agriculture/real estate; non-market HP-filtered; chained aggregation (§4.3.1/§4.3.3) | **FR-BDF** |
| WACC | corporate bond + bank loan + equity, weights from NFC liability structure | **0.5 COE + 0.3 LB + 0.2 BBB** (eq. 98) | **FR-BDF verbatim** — `w_COE 0.5 / w_LB_firms 0.3 / w_BBB 0.2` |
| long rate | 40-quarter arithmetic average + **behavioural** term premium (AR + expected output gap + US TP) | geometric infinite-maturity PV + **AR(1)** premium | mixed — see D.1 |

Two consequences are used below. First, several twin/production differences are **convention
switches between family members**, not errors — but a convention switch is still a fidelity gap
when the twin's job is to reproduce production. Second, a few AUSPAC choices are outside *every*
member, and those need an Australian defence rather than a family citation.

**Three headline framings before the detail.**

1. **"Built" has outrun "live."** In the last two sessions the twin gained the import-price pair,
   the mining VA deflator, the CPI food/energy components and the `pi_au` aggregate — and almost
   none of it is wired. Six objects in this scope have **zero consumers** (`AU_PI_AU`,
   `AU_P_QM_L`, `AU_TP_GAP`, `AU_I_COE_GAP`, `AU_S_LB_GAP`, `AU_S_BBB_GAP`, `AU_NFA_BAR`), and the
   two most important connectors are each **one identity** away. Some of that is a closed ruling
   (§G) and some is inert-by-design staging; the residue is the dominant defect class here. It is
   what `check_zero_loaded.py` (Check J) exists for — but Check J reads `model_object.json`, i.e.
   **production**, so nothing in the battery inspects the twin for it. The twin's own Check X
   (`check_zero_lock.py`) ratchets adjudicated *values*, not *wiring*.
2. **One found defect is a wrong number, not a missing object, and it survived two audits that
   looked straight at it** (D.2). It also exposes a third guard blind spot to set beside the two
   `CLAUDE.md` already records: **Check K / Check N S1 assert that a shared parameter name holds
   the same value on both sides — which is exactly what a missing unit-class bridge produces.**
   A bit-equal coefficient is the right test for a persistence and the wrong one for a scale
   coefficient whose left-hand side changed class.
3. **Five stated reasons in this scope have gone stale inside the artefact carrying them** — the
   §1.-270 pattern. Two of the five sit in a **guard pin** and a **parity instrument**
   (`frozen_states_pin.txt`, `shock_legs.m:19`), where by that same finding nothing sweeps them.
   There is currently **no guard of any kind** on twin-side prose, the way Check G guards
   production's.

---

# A. PRICES

## A.1 The VA-price PAC host — `pQ_level_nm` vs `AU_PQ_NM`

| | production | twin |
|---|---|---|
| host | `au_pac.mod:2210-2211` `pQ_level_nm` | `consumption_joint.mod:2186-2187` `AU_PQ_NM` |
| form | level accumulator, `+ pi_ss_au` drift | `diff(log(AU_PQ_NM))`, drift via the target |
| EC | `b0_pQ*(piQ_hat(-1) − pQ_level_nm_cyc(-1))` | `au_ecm_pac_pq*(AU_PQ_TARGET(-1) − log(AU_PQ_NM(-1)))` |
| EC speed | `b0_pQ = 0.2577` | `au_ecm_pac_pq = 0.2577` ✅ |
| SR lag | `b1_pQ = 0.3037` on Δ`pQ_level_nm_cyc` | `au_pq_pac_L1 = 0.3037` ✅ |
| demand | `(yhat_nm_dem/w_qn_nm)*b2_pQ`, `b2_pQ = −0.076` | `au_pq_ygap_sr*AU_YHAT_NM_DEM`, `−0.0013036` |
| ULC | `gamma_ulc_nm*(dln_ulc − pibar_au)`, `0.3488` | `au_pq_ulc_sr*diff(log(AU_COE/AU_YER)) − AU_PIBAR*au_pq_ulc_sr/100`, `0.3488` |
| user cost | `gamma_uck_nm*dln_uc_k`, `0.1878` | `au_pq_uck_sr*diff(AU_RKB_GAP)`, `0.001878` |
| RER | `theta_rer*(pcm_aud_level(-1) − pQ_level_nm_cyc(-1))`, `0.0067` | **absent** |
| cost index | `theta_cost*pcost_nm_rel(-1)`, `theta_cost = 0` | absent (correct: closed zero) |

**Bridges.** `−0.076 / w_qn_nm(0.583) / 100 = −0.0013036` — the twin folds both the VA-share
normalisation and the percent→fraction bridge into one coefficient. `0.1878/100 = 0.001878`
likewise. Both are arithmetically **right** but they are *implicit rescales*, the seam
`CLAUDE.md` names as the cause of repeated 100× errors. `[stated]`

### A.1.1 ⛔ THE ULC LEG CARRIES PRODUCTION'S COEFFICIENT ON A DIFFERENT REGRESSOR

Production's `dln_ulc` (`au_pac.mod:2678-2679`) is

```
dln_ulc = pi_w - dln_prod       and       dln_prod = dln_lambdaN      (au_pac.mod:2675-2676)
```

`dln_lambdaN` is the **labour-augmenting TREND** (`ln_lambdaN` at `:2669` is an AR toward a
driftless random walk, so `dln_prod` has SS = 0 and no cyclical content whatever). Production's
ULC leg is therefore *wage inflation net of TREND productivity*.

The twin's host reads `diff(log(AU_COE/AU_YER))` where `AU_COE = AU_W*AU_N`
(`consumption_joint.mod:2723-2724`) and `AU_YER` is the demand identity (`:2714-2715`). So the
twin's regressor is

```
Δlog(W) + Δlog(N) − Δlog(YER)   =   wage inflation − REALISED labour-productivity growth
```

which carries the cyclical labour share that production deliberately excludes. **A ported
coefficient (0.3488, `= gamma_ulc_nm` exactly) sits on an object production does not have.**
`[stated]`

This is not a hypothetical. `dd_twin/blocks/prices.mod:113-121` diagnoses precisely this
mechanism — *"With ACTUAL ULC there, a downturn raised the desired price level PERSISTENTLY,
because employment falls less than output (the twin's own estimated elasticity is 0.67),
measured productivity falls, and ULC = W − prod rises"* — and fixes it **in the TARGET**
(`AU_PQ_O` at `:2189-2190` uses `log(AU_W(-1)) − AU_PROD_TR(-1)`, trend ULC). The identical
perversity is still live **in the HOST**, at the largest non-PAC coefficient in the equation.

⛔ And the justification is wrong on its own terms: `prices.mod:92-93` and
`prices_block_report.txt:52` both assert *"dln_ulc = pi_w − dln_prod (au_pac.mod:2679) IS
nominal ULC growth"*. It is not — `dln_prod` is a trend, so production's object is nearer to the
twin's own `AU_PIW_GAP` than to `AU_COE/AU_YER`. **Decayed justification living in the
instrument.** `[stated]`

**The fix is one line and needs no new object.** The twin already carries production's leg
exactly: `AU_PIW_GAP` (`:2195-2196`) `= 100*(diff(log(AU_W)) − diff(AU_PROD_TR)) − AU_PIBAR`,
which is `(dln_ulc − pibar_au)` term for term. Replace the two `AU_COE/AU_YER` terms with
`au_pq_ulc_sr*AU_PIW_GAP/100`.

**Direction of the expected effect.** On a 100bp tightening the twin's realised productivity
falls, so this leg *raises* `diff(log(AU_PQ_NM))` for the whole transition. The measured price
leg is `−0.031399 %/q @Q15` against certified `−0.0748 %/q @Q5` (`monetary_irf_report.txt`,
WALL P10 = false, 10-quarter phase miss). A leg pushing the wrong way for ~10 quarters at 0.35
is the right order to carry a large part of both the magnitude and the phase miss. `[inferred]`

### A.1.2 The target

`AU_PQ_TARGET = AU_PQ_O + au_pq_hat_tw*AU_PQ_HAT` (`:2192-2193`), `au_pq_hat_tw = 0.01` (the
percent→fraction bridge, correct). `AU_PQ_HAT` (`:2198-2199`) is production's `piQ_hat`
(`:2120-2121`) term for term with **every coefficient identical**: `au_pq_hat_rho 0.334`,
`_y 0.043`, `_i −0.021`, `_pi 0.007`, `_u −0.021`, `_w 0.4367`, `_gst 0.05`, and `AU_U_GAP(-1)/100`
carries the visible fraction bridge. ✅

But `AU_PQ_O = au_price_tar_const + au_pq_ulc*(log(AU_W(-1)) − AU_PROD_TR(-1))`, `au_pq_ulc = 1`
— a **trend-ULC level anchor production does not have**. Production's ECM target is `piQ_hat`
alone. `prices.mod:108-127` states this is forced by the dd form (the target must carry a trend)
and is the §1.-75 fix. Disclosed and, on its own reasoning, correct. But it means the twin's
**long-run price level is pinned to unit labour cost**, and production's is pinned to nothing of
the kind — a real long-run difference, not a speed difference. `[stated]`

### A.1.3 `theta_rer`

`theta_rer = 0.0067` is live in production, absent in the twin. Register §1.-263/-266 record two
build-and-revert cycles (`theta_rer` alone flipped `eps_tot_perm/cpi_inflation_qtr_pp` away from
certified; §1.-266 measured that `theta_rer` and `pi_m` flip the *same* leg the *same* way, so
they must land together). The reason **still holds**: both inputs now exist
(`AU_PCM_AUD_L :2255`, `AU_PQ_NM_CYC :2243`), and §1.-266's ruling is that it is one stage with
`pi_m` — which is item **T2** below. `[stated]`

## A.2 The GDP deflator — `pQ_level` / `piQ` / `piQ_dom` have **no twin object at all**

Production carries a four-slice VA composite (`:2111-2115`), its inflation rate `piQ`
(`:2340-2345`) and the ex-mining renormalisation `piQ_dom` (`:2347-2350`). Grepping
`consumption_joint.mod` finds **no aggregate VA deflator variable**. `coverage_map_pin.txt:213`
adjudicates `pQ_level | AU_PQ | SUBST` and `:322-324` records `piQ`'s data blocker as the binding
constraint.

The consequence is systematic and worth stating once: **every production equation that reads
`piQ` reads a non-mining substitute in the twin** —

| production leg | reads | twin substitutes |
|---|---|---|
| `pi_m_ne :3042` | `alpha_pm_ne*piQ` | `au_pmne_alpha*100*diff(log(AU_PQ_NM))` |
| `pi_m_e :3052` | `alpha_pm_e*piQ` | `au_pme_alpha*100*diff(log(AU_PQ_NM))` |
| `pi_ib :3067` | `alpha_pib*piQ` | omitted — **and correctly**, `alpha_pib = 0` |
| `pi_x :3079` | `alpha_px*piQ` | no twin `pi_x` |
| `b_pi_au_gap :2103` | `alpha_pc_belief*(piQ(-1)−pibar_au(-1))` | belief core, unported |
| `rw_gap :3192` | `− piQ_dom` | `AU_RW_L` uses `log(AU_PQ_NM)` |
| `pi_au_trim :3326` | `delta_trim_piQ*piQ_dom` | no twin object |

### A.2.1 ⚠ PRODUCTION DEFECT — `piQ_dom`'s comment names three consumers it does not have

`au_pac.mod:2348-2349` reads: *"Consumed by food/trimmed-mean/pi_c SR; producer-side stays on
aggregate piQ."* Grepping the model, `piQ_dom` has exactly **two** live readers:
`rw_gap` (`:3192`) and `pi_au_trim` (`:3326`).

- `pi_c` (`:3063`) reads `w_c_nm_core*(pQ_level_nm − pQ_level_nm(-1)) + w_c_nmk_core*pi_g` — **not**
  `piQ_dom`.
- `p_food_star_level` (`:3291`) reads `pQ_level_nm + omega_food*(p_oil_aud_level − pQ_level_nm_cyc)`
  — **not** `piQ_dom`.

`[stated]`. This is a live comment/code contradiction. **Check E cannot see it**: Check E tests
"X feeds nothing live" claims transitively; a claim of the form "X is consumed by A, B, C" is
not in its grammar. It is also load-bearing for reading this block: §1.-272 corrects §1.-270
partly on the ground that "production routes the mining impulse AWAY from the CPI via
`piQ_dom`" — but `pi_c` never touches `piQ_dom`; the routing-away is done by `pi_c` reading
`pQ_level_nm` directly, which is a stronger statement, not the same one.

## A.3 The CPI chain — `pi_c` / `pi_au` vs `AU_CPI` / `AU_PI_C` / `AU_PI_AU`

Production, `:3062-3063`:

```
pi_c = rho_pc*pi_c(-1)
     + (1-rho_pc)*( (1-omega_pc)*( w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core*pi_g )
                    + omega_pc*pi_m_ne )
     + b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc
```

Twin `AU_PI_C` (`:2306-2307`), the Stage-3a extraction, is the same expression with **one leg
missing and one object substituted**:

| leg | production | twin | verdict |
|---|---|---|---|
| AR | `rho_pc = 0.6609` on `pi_c(-1)` | `au_pc_rho = 0.6609` on `AU_PI_C(-1)` | ✅ (and this is the §1.-274 repair — the live `AU_CPI` at `:2240-2241` still reads **lagged headline**) |
| domestic | `w_c_nm_core 0.8484`, `w_c_nmk_core 0.1516` | identical | ✅ |
| import | `omega_pc 0.2162` × **`pi_m_ne`** | `au_pc_omega 0.2162` × **`AU_PI_M`** (composite) | ⛔ SUBST — see A.4 |
| CPI level EC | `b_ECM_pc = 0.03` | **absent** | ⛔ dropped, ground now stale |
| GST | `alpha_GST 0.05` | `au_pc_gst 0.05` | ✅ |

`AU_PI_AU_CORE = AU_PI_C + res` (`:2309-2310`) = production `:3314-3316`. ✅
`AU_PI_AU` (`:2312-2313`) is production `:2293-2296` term for term, all four weights identical
(`0.17 / 0.07 / 0.065 / residual`), rent leg `(AU_PIBAR + AU_PI_Q_DW)`. ✅ **Exact port.**

Food and energy (`:2297-2304`, `:2288-2295`) are production `:3290-3312` term for term at
identical `rho / b_ECM / omega`, deliberately omitting `delta_food_pcom` and
`delta_energy_pcom` — both **structural zeros in production** ✅.

### A.3.1 ⛔ THE `b_ECM_pc` GROUND IS NOW STALE

`prices.mod:963-970` gives the reason the CPI-level EC is dropped:

> *"Production's anchor (au_pac.mod:2306) is (1-omega_pc)\*pQ_level_nm + omega_pc\*p_M_ne_level, and
> p_M_ne_level (:3059) accumulates the NON-ENERGY import price. The twin's AU_P_M_L is production's
> p_M_level (:2302), which accumulates the COMPOSITE pi_m — a DIFFERENT object. Substituting a
> composite into a LEVEL ANCHOR is the mining-pcom_gap error class."*

That reasoning was correct when written. **`AU_P_M_NE_L` now exists** — `consumption_joint.mod:2267-2268`,
built by Phase C1 on 2026-09-02, `= au_piss_au + AU_P_M_NE_L(-1) + AU_PI_M_NE − AU_PIBAR`, which is
production's `p_M_ne_level` (`:3059-3060`) exactly. And `AU_P_QNM_L` (`:2246-2247`) is production's
`pQ_level_nm`. **Both halves of `p_C_star_level` are in the model.** `[stated]`

`prices.mod:1456-1458` gives a *second*, still-valid ground — §1.-268 built the leg and reverted
it on a kill clause. That ground stands. But the two are now different claims and only the
second is true, so the block still records a constructibility blocker that has been paid.

## A.4 Import prices — ⛔⛔ THE BLOCK IS BUILT AND CONNECTED TO NOTHING

This is the largest single finding in scope B.

`AU_PI_M_NE` (`:2264-2265`) and `AU_PI_M_E` (`:2273-2274`) are **exact** ports of production's
`pi_m_ne` (`:3041-3042`) and `pi_m_e` (`:3051-3052`), five legs each, every coefficient
identical (`0.223 / 0.0568 / 0.5494 / 0.0255 / 0.44` and `0.10 / 0.05 / 0.80 / 0.10 / 0.80`),
with the `piQ → 100*diff(log(AU_PQ_NM))` substitution and correct level accumulators
`AU_P_M_NE_L` / `AU_P_M_E_L`.

**But `AU_PI_M` — the composite the rest of the twin reads — is a `varexo`.** It is declared at
`consumption_joint.mod:1736`, inside the `varexo` block that runs `:1727-:1849`. There is **no
`[name='AU_PI_M']` equation anywhere in the file.** `[stated]`

Production's `:3055-3056` supplies the missing line:

```
pi_m = w_m_ne*pi_m_ne + w_m_e*pi_m_e
```

and **both weights already exist in the twin**: `au_w_m_ne = 0.95`, `au_w_m_e = 0.05`, equal to
production's `w_m_ne` / `w_m_e` to the digit. `[stated]`

What is frozen behind that missing line:

| consumer of `AU_PI_M` | line | weight |
|---|---|---|
| `AU_PI_C` / `AU_CPI` import leg | `:2307`, `:2241` | `au_pc_omega = 0.2162` of core CPI |
| `AU_PI_IB` (business-investment deflator) | `:2208` | `au_beta_pib_m = 0.0927` |
| `AU_P_M_L` (import price level accumulator) | `:2214` | whole object |
| `AU_P_IB_STAR_L` (the `AU_PI_IB` ECM target) | `:2250` | `1 − au_pib_wq = 0.322` |
| six `h_pac_*` belief vectors | `:1860-2184` | `AU_PI_M(-1)` in each |

`prices.mod:975-980` pre-registers this as *"the single largest disclosed cost of this stage"*.
It is: **21.62 % of the CPI's core weight cannot move on any shock.** `research/sessions_archive/workflow_sep2.md`
§3.5 carries it as a **STANDING FIDELITY FINDING** and `:62-63` confirms `AU_PI_M` is still frozen.
`[stated]`

⚠ **This is NOT a free one-liner and I should not have to be told twice.** The register records
the flip built and reverted **twice** — §1.-265 (ordering; `PILOT GATE: FAIL`) and §1.-266 (three
legs sign-flipping *away* from certified, Check Z 28→32). What is now settled, and must be lifted
rather than re-derived:

- **Scoping is CLOSED.** §1.-265(2a): *"A live `AU_PI_M` does NOT breach belief insulation — it
  repairs it"* — there is no `b_pi_m` in production at all, and production's belief VAR reads
  three live outsiders (`piQ`, `pi_m`, `dln_pcom`), so **the frozen varexo was the deviation**.
  §1.-267 refuted the five-companion blocker: h-vectors are data-independent.
- **The equation's home is `imports.mod`, not `prices.mod`** (§1.-265(2b)) — `prices.mod` includes
  `belief_core_eqns.inc:149`'s `[name='AU_PI_M']`. `AU_PIBAR` is the precedent.
- **The ordering fix is PROVEN and liftable** (§1.-266(1)): `WALL 1` 2.941e-01 → **6.708e-09**.
- **§1.-266(5) rules `theta_rer` and `pi_m` are ONE stage, not a sequence.** So A.1.3 lands here
  or not at all.
- ⛔ **§1.-268(3): the "missing counterweight" hypothesis is REFUTED in all three forms and the
  joint STEP 2+3 instruction is WITHDRAWN.** Whatever lands must not be built on it.

So: the *object* is one identity with zero new parameters, and every scoping blocker is paid;
what is unpaid is a measured stage that has failed its own kill clause twice. It stays #1 because
it is the largest fidelity gap in scope B and because nothing else in the price block can be
judged while 21.6 % of the CPI is nailed down.

## A.5 The mining VA deflator — built, exact, and equally dead

`AU_PI_Q_M` (`:2279-2280`) vs production `pi_Q_m` (`:2453-2456`):

```
prod:  pi_Q_m = rho_pQm*pi_Q_m(-1) + alpha_pQm*(dln_pcom + e_level - e_level(-1) + eps_tot_perm)
                                   + alpha_pQm1*(dln_pcom(-1) + e_level(-1) - e_level(-2))
twin:  AU_PI_Q_M = au_pqm_rho*AU_PI_Q_M(-1)
                 + au_pqm_alpha0*(AU_E_L + 100*AU_DPCOM - AU_E_L(-1) + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1)))
                 + au_pqm_alpha1*(100*AU_DPCOM(-1) + AU_E_L(-1) - AU_E_L(-2))
```

`rho_pQm 0.2226`, `alpha_pQm 1.2194`, `alpha_pQm1 −0.0265` — all three identical. The
`eps_tot_perm → 100*(AU_PCOM_BAR − AU_PCOM_BAR(-1))` substitution is **exactly right**:
production's `pcom_bar` (`:2373-2374`) is `pcom_bar(-1) + eps_tot_perm`, so its first difference
*is* `eps_tot_perm`, and the `100*` bridges the twin's fraction `AU_PCOM_BAR` to production's
percent. The `100*AU_DPCOM` bridges likewise. ✅ **A clean, non-obvious port.** `[stated]`

⛔ `AU_P_QM_L` (`:2282-2283`) has **zero consumers** (three references: declaration `:188`, tag
`:2282`, own equation). In production, `p_Qm_level` is live through `pQ_level` → `piQ` at
`w_pq_m = 0.1166`. Because the twin has no GDP deflator (A.2), **the ToT impulse that §1.-270
identified as the missing mechanism still cannot reach any twin price.** Stage 1 was inert by
design; the consumer it needs does not exist and is data-blocked. `[stated]`

## A.6 Other nominal identities — all clean

| production | twin | verdict |
|---|---|---|
| `pi_ib :3065-3067` | `AU_PI_IB :2207-2208` | ✅ — the omitted `alpha_pib*piQ` leg is a **structural zero** (`alpha_pib = 0`) and `au_alpha_pib = 0` is retained in the `(1−ρ−α−β)` weight, so the weights still sum to 1 |
| `def_p_IB_star_level :2312-2313` | `AU_P_IB_STAR_L :2249-2250` | ✅ `omega_pib = au_pib_wq = 0.678`; `AU_P_QNM_L` for `pQ_level_nm` |
| `pi_g :3106-3107` | `AU_PI_G :2228-2229` | ✅ exact (`rho_pg 0`, `alpha_pg 0.54`, `prod_pub 0`) |
| `pi_w_nmk :2451-2452` | `AU_PI_W_NMK :2225-2226` | ✅ exact; `100*diff(log(AU_W))` for `pi_w` |
| `pi_w_m :2448-2449` | `AU_PI_W_M :2237-2238` | ✅ exact; reporting-only both sides |
| `p_Qg_level :2116-2117` | `AU_P_QG_L :2231-2232` | ✅ |
| `ln_P_star :2611-2612` | `AU_P_STAR_L :2216-2217` | ✅ |
| `pi_Q_dw :2538-2539` | `AU_PI_Q_DW :2144-2145` | ⚠ object — see B.3 |

**Level bases.** `AU_P_QNM_L` (`:2247`) is a launch-zero accumulator of `100*diff(log(AU_PQ_NM))`
(production's trending `pQ_level_nm`) and `AU_PQ_NM_CYC` (`:2244`) subtracts `au_piss_au`
(production's `pQ_level_nm_cyc`). Every star-level target in the block is written on the correct
one of the two — `AU_P_M_NE_STAR_L`, `AU_P_M_E_STAR_L`, `AU_P_EN_STAR_L`, `AU_P_FOOD_STAR_L`,
`AU_P_IB_STAR_L` all use `AU_P_QNM_L` for the anchor and `AU_PQ_NM_CYC` inside the relative-price
bracket, matching production's `pQ_level_nm` / `pQ_level_nm_cyc` split exactly. ✅ `prices.mod:1282-1290`
records that the level seeds are set so each ECM disequilibrium is zero at the launch date, which
is the right invariant (§1.-259's lesson). **No base error found in the price block.** `[stated]`

## A.7 Verdict — prices

**Close to ECB-BASE mechanics: partly — and closer to FR-BDF than to ECB-BASE.** A VA-deflator
PAC host with an ECM target is **FR-BDF's** convention (wp736 §4.4), not ECB-MC's or ECB-BASE's,
both of which run the domestic price as a Phillips curve with gap-form marginal cost and **no
target at all** (`ECBMC_APPENDIX_E_F_REFERENCE.md:334`; ECB-BASE eq. 44). Judged against FR-BDF,
three things line up strikingly well and two do not:

- ✅ **The CPI target is FR-BDF's, almost to the number.** FR-BDF's `p*_C = (1−0.23)p_Q + 0.23 p_M`
  with ECM speed `β3 = −0.05` (eq. 79-80); production's `p_C_star_level` (`:2306`) is
  `(1−0.2162)pQ_level_nm + 0.2162 p_M_ne_level` with `b_ECM_pc = 0.03`. Same object, same
  direction, weights 0.2162 vs 0.23. **The leg the twin drops (A.3.1) is precisely the one that
  makes production family-canonical here.**
- ✅ The two-way import split with an oil/fuel-in-AUD energy leg is FR-BDF §4.7.5's shape, and
  production *estimates* both legs where ECB-MC's energy import price is a **calibrated identity**
  (`80% oil + 20% commodity`, `:304`) — production is the more careful of the two.
- ✅ The food/energy/core/rent aggregation with a residual core weight is the ECB-BASE/ECB-MC
  two-stage HICP shape.
- ⛔ **Production's price TARGET is not FR-BDF's.** FR-BDF's is a **CES cost frontier** — efficient
  hourly labour cost, the HP-filtered marginal product of capital *"instead of its user cost"*,
  and a calibrated markup `γ = 1.31`. Production's `piQ_hat` (`:2120-2121`) is an AR(0.334) in
  **inflation gaps**. Curiously, the twin's dd-form `AU_PQ_O` (const + unit-elastic trend ULC) is
  **nearer to FR-BDF's target than production's own is** — the dd form pushed it back onto the
  family convention.
- ⚠ Production's food target carries an oil leg (`omega_food = 0.1171`); **ECB-MC's food target is
  the bare GDP deflator with no import leg at all** (`:148`). An Australian deviation, and a
  defensible one, but it should be defended on Australian grounds.

The one most important gap is **A.4: the composite import price is a frozen exogenous variable
while its two endogenous components sit beside it fully built**, which freezes 21.6 % of the CPI
and, by §1.-266(5), gates the `theta_rer` stage as well.

---

# B. WAGES

## B.1 The Phillips curve

Production `:2705-2708`:

```
pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap + (1-lambda_w-gamma_w)*pibar_au
     + (1-lambda_w)*dln_prod + kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m))
     - lambda_rw*rw_gap(-1) - lambda_rw_lvl*ln_rw_level(-1) + eps_w
```

Twin `:2315-2316`:

```
diff(log(AU_W)) = au_w_pac_L1*diff(log(AU_W(-1))) + au_w_anchor*AU_PIBAR/100
                + au_w_prod_sr*diff(AU_PROD_TR) + au_w_slack*AU_U_GAP(-1)
                - au_w_rw_gap*diff(AU_RW_L(-1)) - AU_RW_L(-1)*au_ecm_pac_w
                + au_wage_mspill*(diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM) + res_AU_W
```

| leg | prod | twin | verdict |
|---|---|---|---|
| own lag | `lambda_w 0.4979` | `au_w_pac_L1 0.4979` | ✅ |
| CPI indexation | `gamma_w = 0` | no leg | ✅ **correct** — dead in production |
| anchor | `(1−λ−γ) = 0.5021` | `au_w_anchor 0.5021` on `AU_PIBAR/100` | ✅ visible bridge |
| productivity | `(1−λ)*dln_prod = 0.5021` | `au_w_prod_sr 0.5021` on `diff(AU_PROD_TR)` | ⚠ object — see B.2 |
| slack | `−kappa_w*pv_u_gap`, `kappa_w = 289.8781` | `au_w_slack = −0.00183405663` on `AU_U_GAP(-1)` | ⚠ SUBST — see below |
| real-wage gap | `−lambda_rw*rw_gap(-1)`, `0.03` | `−au_w_rw_gap*diff(AU_RW_L(-1))`, `0.03` | ✅ 1:1, correct timing |
| real-wage level | `−lambda_rw_lvl*ln_rw_level(-1)`, `0.055` | `−AU_RW_L(-1)*au_ecm_pac_w`, `0.055` | ✅ percent/percent = fraction/fraction |
| mining spillover | `kappa_spill*share_n_m = 0.3908×0.02` | `au_wage_mspill = 0.007816` | ✅ exact, de-drift correct |

**The slack substitution is arithmetically exact on its own terms and I verified it.**
`pv_u_gap` (`:2686-2691`) loads `b_u_gap(-1)` at `+0.063269927274`. `−289.8781 × 0.0632699 / 100
= −0.183451` fraction-per-fraction; the twin's `au_w_slack × 100 = −0.183406`. Agreement to 4
significant figures. `[stated]` So the port takes the **single dominant term** of production's
14-term belief PV and discards the other thirteen — including `b_yhat_nm(-1)` at `−0.016876`
and `b_i_gap(-1)` at `+0.001151` — and swaps the *belief* state for the *realised* gap. On a
monetary shock those are exactly the terms that differ. Disclosed at `wages.mod:30-33` and
`coverage_map_pin.txt:141` (`pi_w | AU_W | PARTIAL`). `[stated]`

## B.2 ⛔ `AU_PROD_TR` is not `dln_prod`, and the difference creates a channel production has not got

`AU_PROD_TR = AU_YSTAR_L − AU_NSTAR_L` (`:2558-2559`). `wages.mod:26-28` asserts this ports
production's `dln_prod`, *"the labour-augmenting TREND (dln_lambdaN, :2676)"*.

But `AU_YSTAR_L` (`:2555-2556`) is a **CES over `log(AU_K)`**, and `AU_K = AU_KB + AU_KH`
(`:2546-2547`) where `AU_KB` accumulates `AU_IB_M + AU_IB_NM` and `AU_KH` accumulates `AU_IH`.
So `diff(AU_PROD_TR)` moves with **mining and dwelling investment**, whereas production's
`dln_lambdaN` is driven only by `eps_lambdaN_LR` / `eps_gprod` and is exogenous to every
investment decision in the model. `[stated]`

Consequence chain, all live: `AU_IH ↑ → AU_KH ↑ → AU_YSTAR_L ↑ → AU_PROD_TR ↑` →
(i) wage inflation ↑ at `0.5021` (`:2316`);
(ii) `AU_PIW_GAP ↓` at `−100` (`:2196`) → the price target `AU_PQ_HAT ↓` at `0.4367` (`:2199`)
and the rent deflator `AU_PI_Q_DW ↓` at `0.0967` (`:2145`);
(iii) `AU_PQ_O ↑` (`:2190`) through `−AU_PROD_TR(-1)`. `[inferred]`

⚖ **The OBJECT substitution is a closed ruling and I am not re-opening it.** §1.-200(5) dropped
`dln_lambdaN` / `ln_lambdaN_LR` from scope on exactly this measurement — the twin's `AU_PROD_TR`
is *"measured trend labour productivity"* against production's *"labour-augmenting technical
progress"* — because *"porting them would add SUBST, not COVERAGE, and re-litigate a settled
substitution."* `coverage_map_pin.txt:158` likewise records `ln_K | AU_K | SUBST`, downgraded
from PORT, with the reason **"the twin's `AU_K = AU_KB + AU_KH` adds the housing stock."**

**What is NOT adjudicated is the consequence.** Both rulings are about the *objects*; neither
says anything about the **feedback loop** the pair creates once `AU_PROD_TR` is read by an
estimated wage host and a price target. Production's `dln_prod` cannot be moved by any investment
decision in the model; the twin's can, by three of them. That loop is live at coefficient 0.5021
and it has never been measured. `[stated]` on the wiring, `[inferred]` on the size — and the
right next step is a measurement, not an edit.

⚠ **In family terms this is a convention switch, not an error.** ECB-MC's wage target is
`log(DE_T_YER) − log(DE_T_LNN)` (`ECBMC_APPENDIX_E_F_REFERENCE.md:320`) — trend output per trend
job, built on a Cobb-Douglas potential over **total** capital including dwellings and government
(`:243-245`). So the twin's construction is ECB-MC verbatim, and production's exogenous
labour-augmenting trend is FR-BDF's. Both are canonical. But the twin's job is to reproduce
production, and this switch is not disclosed as one anywhere the wage block can see.

## B.3 ⚠ `AU_PIW_GAP` is one name doing two production jobs

`AU_PIW_GAP` (`:2195-2196`) `= 100*(Δlog W − ΔPROD_TR) − AU_PIBAR`, i.e. `dln_ulc − pibar_au`.
Production's `pi_w_gap` (`:2267-2268`) is `pi_w − pibar_au` — **no productivity term**. Yet
`AU_PIW_GAP` is used wherever production reads `pi_w_gap`:

| production | reads | coefficient | twin reads |
|---|---|---|---|
| `piQ_hat :2121` | `pi_w_gap(-1)*a_pQ_w` | `0.4367` | `AU_PQ_HAT :2199` reads `AU_PIW_GAP(-1)` |
| `pi_Q_dw :2539` | `phi_w_pdw*pi_w_gap` | `0.0967` | `AU_PI_Q_DW :2145` reads `AU_PIW_GAP` |
| `piQ_phil_rep :3400ish` | `gamma_yed_w*pi_w_gap(-1)` | — | `AU_PIQ_PHIL_REP :2202` reads `AU_PIW_GAP(-1)` |

`prices.mod:764-768` discloses and justifies the construction on a mean argument (*"on the
twin's data the raw form parks at trend productivity (+0.288 %/q measured) … mean +0.025 ≈ 0,
corr 0.9988"*). The SS argument is sound. But `corr 0.9988` is a **history** statistic; the
dynamic wedge is `ΔAU_PROD_TR`, which by B.2 is capital-driven and therefore **moves on exactly
the shocks parity measures**. And because `AU_PI_Q_DW` is inside `AU_PI_AU` at `w_cpi_rent =
0.065`, it is live into the CPI aggregate. `[inferred]`

This is the `check_target_convention.py` (Check M) class — the register found production carried
"25 ECM targets across 7 conventions" against a grep's 10 — restated on the twin side, where
nothing checks it.

## B.4 `AU_RW_L` — code right, two artefacts wrong

`AU_RW_L = log(AU_W) − log(AU_PQ_NM) − AU_PROD_TR − au_wage_tar_const` (`:2318-2319`).
Production's `ln_rw_level` accumulates `rw_gap = pi_w − piQ_dom − dln_prod` (`:3191-3195`) — a
real **product** wage, deflated by a VA price. The code's `AU_PQ_NM` is the right object. ✅

⛔ Two artefacts say otherwise: `wages.mod:69` — *"AU_RW_L = log(AU_W) − log(AU_PQ) − AU_PROD_TR"*
— and `coverage_map_pin.txt:372` — *"its difference is wage inflation less **CPI** inflation less
trend-p…"*. Both predate the §1.-256 `AU_PQ` split and were not swept. `[stated]`
(Residual object gap: production deflates by `piQ_dom`, an ex-mining *four-sector* VA price; the
twin deflates by the *non-mining-market* VA price. Close, not identical.)

## B.5 Verdict — wages

**Close to ECB-BASE mechanics: yes — but production and the twin sit on DIFFERENT family
members, and the switch is undisclosed.**

| | ECB-MC / ECB-BASE | FR-BDF | production | twin |
|---|---|---|---|---|
| slack | **level/lagged u-gap** (`−0.0921` on `DE_G_R_LUN(-1)`, `:319`) | **PV of expected u-gap** (eq. 52) | **FR-BDF** (`−kappa_w*pv_u_gap`) | **ECB-MC** (`au_w_slack*AU_U_GAP(-1)`) |
| wage-level ECM | **yes**, to trend-output-per-trend-job + deflator wedge (`:320`) | **no** — rejected, fn. 38 | **ECB-MC** (`lambda_rw_lvl = 0.055`) | same |
| productivity | in the **level target** | in the **growth anchor** `[Δē + π̄]` | **FR-BDF** (`dln_prod` exogenous, in the growth term) | **ECB-MC** (`AU_PROD_TR` in `AU_PQ_O` and `AU_RW_L`) |
| price indexation | `DE_EHIC` + the **GDP-deflator** inflation gap (`:318`) | **lagged consumption deflator** `π_C,t−1` (eq. 52) | **neither — `gamma_w = 0`** | no leg (correct) |

So production is a **hybrid**: FR-BDF's slack object bolted onto ECB-MC's wage-level ECM. The twin
moves the slack object to ECB-MC's as well, which makes the twin *internally* more ECB-MC-shaped
than production is — a coherent choice, and a fidelity gap.

⚠ **A production finding falls out of that table.** `gamma_w = 0` (`au_pac.mod:1209`, *"CPI-indexation
weight (AENA: insignificant/wrong-signed -> 0; anchored to pibar in LR)"*) means production's wage
curve has **no consumer-price indexation leg of any kind** beyond the anchor. **All three family
members have one** — ECB-BASE says it plainly (*"Wages are indexed to the private consumption
deflator"*, §3.2.3), FR-BDF uses lagged `π_C`, ECB-MC uses `DE_EHIC` plus the deflator gap. This is
the `CLAUDE.md` rule *"never impose a stylised fact against a significant estimate"* working
correctly — the leg was estimated wrong-signed — but it is a genuine, currently undisclosed
divergence from every family member and belongs in the RDP. `[stated]`

The one most important gap is **B.2: `AU_PROD_TR` reads aggregate (business + housing) capital, so
three investment decisions feed trend productivity, wages and the price target through a loop
production has not got — unmeasured, and orthogonal to the closed §1.-200(5) object ruling.**

---

# C. POLICY AND THE INFLATION ANCHOR

## C.1 The rule

| | production `:2290-2291` | twin `:1901-1902` |
|---|---|---|
| form | `i_gap = λ_i·i_gap(-1) + (1−λ_i)(α·π_gap(-1) − β_u·100·u_gap(-1)) + eps_i` | `AU_I_GAP = ρ·AU_I_GAP(-1) + a_π·AU_PI_GAP(-1) + a_u·AU_U_GAP(-1) + res` |
| persistence | `lambda_i = 0.9576` | `au_taylor_rho = 0.9576` ✅ |
| inflation | `(1−0.9576)×0.3001 = 0.0127242` | `au_taylor_pi_r = 0.01272424` ✅ **exact** |
| activity | `−(1−0.9576)×0.644 = −0.0273056` | `au_taylor_u_r = −0.0273056` ✅ **exact** |
| unit bridge | `100*u_gap` (fraction→pp) | none — `AU_U_GAP` is already pp | ✅ correct, and `policy.mod:31-38` states why |

**An exact port.** ✅ `[stated]`

## C.2 The anchor

Production `:2331-2335`: `pibar_au = λ·pibar_au(-1) + (1−λ)·((1−ω)·pi_ss_au + ω·pi_au(-1))`,
`lambda_pibar = 0.93`, `omega_pibar = 0.3`.
Twin `:1907-1908`: identical form, `au_lambda_pibar = 0.93`, `au_omega_pibar = 0.3`,
`au_pi_ss = 0.625`. ✅ coefficients.

## C.3 ⛔ BUT BOTH THE RULE AND THE ANCHOR READ THE WRONG INFLATION OBJECT

Production's `pi_au_gap` (`:2264-2265`) is `pi_au − pibar_au`, and `pi_au` (`:2293-2296`) is the
**four-component headline aggregate**. The de-anchoring term in `pibar_au` reads `pi_au(-1)` —
headline.

The twin's `AU_PI_GAP` (`:1910-1911`) is `100*diff(log(AU_PQ)) − AU_PIBAR`, and `AU_PIBAR`
(`:1908`) reads `100*diff(log(AU_PQ(-1)))`. `AU_PQ`'s live law is `AU_CPI` (`:2240-2241`) — still
the `pi_c`-shaped **core** law. So:

- the Taylor rule reacts to a **core** inflation gap where production reacts to **headline**;
- the de-anchoring term is fed **core** where production feeds it **headline**.

§1.-272 identified exactly this and §1.-274 built `AU_PI_AU` (`:2312-2313`) to close it. That
object is now in the model, inert. **Stage 3b — repointing `diff(log(AU_PQ)) = AU_PI_AU/100 +
res_AU_PQ_C` — is one line** and closes both. `[stated]`

Quantitatively this is not cosmetic: §1.-272 measured the certified `pi_au` +0.1965 @Q1 spike on
`eps_tot_perm` as **food +0.1055 + energy +0.1335 against core −0.0424**. The twin's policy rule
currently cannot see any of the food/energy half.

## C.4 Verdict — policy

**Close to ECB-BASE mechanics: partly, and the twin ports production exactly.** The inertial rule
with an endogenously de-anchoring target is family form: ECB-BASE's `π̄_t` carries
`δ_π̄(π_{t−1} − π̄_{t−1})` (B.57) and (RE)BASE keeps it (eq. 11), so production's
`omega_pibar = 0.3` is the same mechanism. Note ECB-MC is **weaker** here — its target
`DE_A_YED_TAR` (`:338`) mean-reverts to the EA target with **no feedback from realised
inflation**; only the *expectation* `DE_EHIC` de-anchors. FR-BDF has none at all.

Two disclosed AUSPAC divergences from ECB-BASE proper: (i) ECB-BASE's rule reads the
**GDP-deflator** inflation gap and explicitly makes HICP a feedback-free satellite (*"HICP is in
turn modelled as a standalone object and does not add any feedback loop to the model"*, §3.2.3),
where production's rule reads headline CPI — though (RE)BASE moved toward CPI feedback
(*"The consumption deflator is now directly linked to HICP inflation"*), so this is a
vintage-dependent comparison; (ii) ECB-BASE reads **Δŷ_t**, the *change* in the output gap, where
production reads the **level** unemployment gap (MARTIN, disclosed at `au_pac.mod:2291`).

The one most important gap is **C.3: both the rule and the anchor read the twin's core CPI where
production reads headline — STAGE 3b, whose object is already built.**

---

# D. FINANCIAL AND FX

## D.1 The term structure — a static multiplier standing in for a 40-quarter PV

| | production | twin |
|---|---|---|
| | `i_10y_eh = pv_i + tp + cp_gap + eps_10y` (`:2832-2833`) | `AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y` (`:2039-2040`) |
| | `i_10y = i_10y_eh − chi_i10y_u*(100*u_gap(-1)) − chi_i10y_pv*(100*pv_u_gap)` (`:2834-2835`) | — |
| expectation | `pv_i` = belief-VAR PV literal over 12 belief states **+ `1.000000*ibar(-1)`** (`:2823`) | `au_i10y_i0 = 0.4854054` |
| second lag | — | **`au_i10y_i1 = 0`** |
| term premium | `tp` (`:2818-2819`), `rho_tp 0.8807`, `tp_ss 0.3`, `beta2_tp 0.3` | `AU_TP_GAP` (`:2084-2085`) exists — **zero consumers** |
| sovereign premium | `cp_gap` (`:3458`) | absent |
| anchor pass-through | `+1.0·ibar` (SS-exact) | absent (gap object) |

⛔ With `au_i10y_i1 = 0` the twin's "term structure" is a **static 0.4854× rescaling of the
contemporaneous policy gap** — no expectation horizon, no premium, no anchor. `financial.mod:23-30`
says the two weights are derived from the policy AR(2) law by `financial.m`; the second one has
come out zero, so what ships is one number. `[stated]`

⛔ `AU_TP_GAP` (`:2084-2085`) is fully specified — `au_rho_tp 0.8807`, `au_beta1_tp 0`,
`au_beta2_tp 0.3`, all equal to production — and has **exactly three references** in the joint
model (declaration `:227`, tag `:2084`, own equation `:2085`). **Zero consumers.** Same for
`AU_I_COE_GAP` (`:2090-2091`), `AU_S_LB_GAP` (`:2096-2097`), `AU_S_BBB_GAP` (`:2099-2100`) and
`AU_NFA_BAR` (`:2093-2094`). `[stated]`

`financial_block_report.txt:228-235` and `:264-270` disclose all five as sinks. The disclosure is
honest; the *consequence* is that **production's entire corporate-credit chain
(`lev_nfc_gap → s_LB/s_BBB/s_COE → i_LB/i_BBB/i_COE → wacc → uc_k → rKB_hat → ib_hat`) exists in
the twin as a set of disconnected AR(1)s.**

### D.1.1 The production term-premium sign question, as flagged

`ECB_SHOCK_COMPARISON_2026-08-18.md:120-129` raised it: the subtracting sign in
`i_10y = i_10y_eh − chi·(…)` contradicts WP2315 p.47, where premia *rise* when the expected
output gap falls. **In the compiled model the question no longer bites**: `chi_i10y_u = 0` and
`chi_i10y_pv = 0`, so `i_10y ≡ i_10y_eh` identically. `:379` of that document records
*"P2 RESOLVED — chi_i10y_pv retired to 0 (unidentified + band-rejected + family-contradicted);
the WP2315 miscitation on the i_10y equation fixed"*, and the live comment at `:2835` now says
so in its own words. `[stated]` **Answer: it does not still stand.** What remains is a dormant
convention on two zeroed parameters — a `check_zero_loaded` Section-2 pin entry, not a defect.

⚠ The *other* term-premium finding in that document is not closed: `:207-209` and `:457` record
that AUSPAC's term-premium shock is **9× ECB-BASE's relative potency on investment** (−5.31 vs
−0.60). That is a production-side comparator issue, outside my ability to re-measure here, and
it is not in my scope's ranked list except as a note.

## D.2 ⛔⛔ THE FX INFLATION-DIFFERENTIAL LEG IS 100× TOO WEAK — MISSING LHS BRIDGE

Production `:2876-2878` (`PVMODE_iuip == 0`, the production default):

```
s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap - pi_us_gap)
      - beta_s_tot*pcom_gap - alpha_s_rlong*(real long AU - real long US)
      - (1-rho_s)*alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1)) + eps_s
```

Twin `:2042-2043`:

```
AU_S_GAP = au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP - au_s_tot*(AU_PCOM_L - AU_PCOM_BAR)
         + au_s_pi*AU_PI_GAP - au_s_pi*AU_PI_US_GAP + res_AU_S_GAP
```

**Unit classes, established from the code, not from comments.** Production's `s_gap` is
FRACTION (`CLAUDE.md` conventions; corroborated at `au_pac.mod:2623`, which writes
`100*(s_gap − s_gap(-1))` inside a percent-class sum). The twin's `AU_S_GAP` is PERCENT
(corroborated three ways: `AU_X` at `:2325` divides it by 100; `AU_PV_YH` at `:1897` writes
`AU_S_GAP(-1)/100` against production's bare `b_s_gap(-1)`; `AU_E_L` at `:2253` adds it with no
`100*` where production writes one). ⇒ **every ported `s_gap` coefficient needs `×100`.**

`financial.mod:75-79` states exactly that rule for itself:

> *"production's `s_gap` is FRACTION (a log deviation) and the twin's AU_S_GAP is PERCENT
> (100\*log), so **every coefficient carries x100 on the s side**; a regressor that is itself
> 100x production's (the commodity gap) carries a SECOND x100. Two-class doctrine, no implicit
> rescales."*

The commodity leg obeys it: `financial.m:494-495,519` sets
`au_s_tot = pprod('beta_s_tot') * S_BRIDGE(100) * PCOM_BRIDGE(100) = 0.0003 × 100 × 100 = 3.00`,
and the compiled value is `3`. ✅

The inflation leg does **not**. `financial.m:131` sets

```matlab
'au_s_pi',            pprod('alpha_s_pi'));           % au_pac.mod:2877, the DIFFERENTIAL leg
```

with **no `S_BRIDGE`**, and the compiled value is `au_s_pi = 0.01 = alpha_s_pi`. `[stated]`

Both regressors (`AU_PI_GAP`, `AU_PI_US_GAP`) are PERCENT and equal production's
`pi_au_gap` / `pi_us_gap` — `financial.mod:335-339` is right that *they* need no bridge. But the
**LHS** does. In `AU_S_GAP` units production's contribution is `100 × 0.01 × Δπ = 1.00 × Δπ`;
the twin's is `0.01 × Δπ`. **The leg is 1/100 of production's strength.** `[stated]`

**The fix:** `'au_s_pi', pprod('alpha_s_pi') * S_BRIDGE` in `financial.m:131` → `au_s_pi = 1.00`.

⛔⛔ **The leg has been audited twice and passed both times, and the near-miss is instructive.**
§1.-194(4) ports it and certifies it as *"an exact differential with no substitution anywhere in
the leg"* — true of the **regressors**, silent on the LHS. §1.-261(1) then re-audits the FX row
and reports *"`rho_s` and `alpha_s_pi` are **bit-equal**"*, listing them side by side as jointly
correct. But `rho_s` is a **persistence** — unit-free, so bit-equality *is* the right test — while
`alpha_s_pi` is a **scale coefficient whose LHS changed unit class in the twin**, for which
bit-equality is not a pass, it is the symptom. The block's own `S_BRIDGE = 100` sits eleven lines
below the omission in the same file.

⚠ **And no guard on either side can see it.** Check K / Check N S1 assert that a shared parameter
name holds the *same value* in satellite and production — which is exactly what a missing LHS
bridge produces. Check J compares *relative* loadings within a vector, so a leg that is uniformly
1/100 of where it should be looks like a small coefficient, not a broken one. This is a **third
distinct blind spot**, alongside the two `CLAUDE.md` already records. `[stated]`

Materiality: on the certified 100bp shock `pi_au_gap` moves of order −0.1 to −0.3 pp, so
production's leg contributes roughly −0.1 to −0.3 % of `s_gap` against a certified peak of
−1.32 %; the twin contributes ~−0.002 pp against a measured peak of −0.127
(`monetary_irf_report.txt`, COMPARATOR P16 relative miss 0.9040). So this alone is order 10 % of
the FX gap. `[inferred]`

⚠ The sign leg is safe: WALL P15 `fx_ok` passes (`s_gap ≤ 0` throughout Q1–Q12), which is
production's own gate leg ported into the twin — good practice, given §1.-60's history.

## D.3 The other FX legs

| production leg | value | twin | ground |
|---|---|---|---|
| `rho_s` | `0.775` | `au_s_rho 0.775` | ✅ |
| `alpha_s_uip*pv_i_uip` | `0.0185` | `au_s_uip = 0.3400358` on `AU_I10Y_GAP` | **estimated, not ported** — `financial.mod:283-292` argues `pv_i_uip` is a 12-state belief PV, not a long rate, and P65 pass 1 loading `AU_I10Y_GAP` twice flipped the ruled 10y sign |
| `beta_s_tot*pcom_gap` | `0.0003` | `au_s_tot 3.00` | ✅ double bridge, correct |
| `alpha_s_pi*(π_AU − π_US)` | `0.01` | `au_s_pi 0.01` | ⛔ **D.2** |
| `alpha_s_rlong*(real long diff)` | `0.02` | **absent** | disclosed P65 §5: needs `i_10y_eh` (closed R-B3 ruling) + `cp_gap` + `pi_c`; imposing it on the AU half alone measured `t = −3.34` against |
| `alpha_s_nfa*(nfa_gdp − nfa_bar)` | `0.000844` | **absent** | disclosed S-3: no NFA stock — though `AU_NFA_BAR` (`:2093`) is built and dead |

⚠ `financial.mod:55-58` discloses a further object mismatch: the twin's `AU_S_GAP` is a
**nominal TWI** where production's `s_gap` is a **real** exchange-rate gap. That is stated but it
means the `alpha_s_pi` leg — an inflation *differential* driving a *nominal* rate — is doing
something different from production's, independent of D.2. `[inferred]`

`AU_S_BAR` (`:2072-2073`) `= −au_theta_rer_com*100*(AU_PCOM_BAR − au_pcom_norm)` ports
`s_bar = −theta_rer_com*pcom_bar` (`:2380-2381`) with the `100*` bridge and the `au_pcom_norm`
re-basing that §1.-262 landed. ✅ `AU_E_L` (`:2252-2253`) ports `e_level` (`:2622-2627`) including
the PPP anchor at `au_lambda_ppp = lambda_ppp = 0.0937`. ✅

## D.4 The user cost of capital

Production `uc_k` (`:2772-2774`) is a full Jorgenson cost:

```
uc_k = (wacc - pibar_au) + 100*delta_k - (1-delta_k)*cg_k + chi_rpk*(uc_k_ss/100)*rp_k
       + alpha_CIT*tau_CIT_gap
```

with `wacc = w_COE*i_COE + w_LB_firms*i_LB_firms + w_BBB*i_BBB` (`:2859-2860`), each of the three
a blend of `i_au` and `i_10y` plus a leverage-driven spread; `rp_k = p_IB_level − pQ_level_nm`
(`:2776-2777`) the relative price of investment goods; `cg_k` its smoothed capital gain
(`:2779-2780`, `rho_cg 0.85`); `alpha_CIT = 3.534`. Then
`rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100)` (`:2149-2153`), with
`a_rKB_uc = 33.8735 = 100*(1−rho_rKB_aux)/uc_k_ss`, so `rKB_hat = uc_k_gap/uc_k_ss` in the long
run — a **unit-free relative** user-cost gap.

Twin `AU_RKB_GAP` (`:2048-2049`):

```
AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1) - au_rkb_fisher*(AU_PIBAR - au_pi_ss)
```

`au_rkb_i10y 0.7209`, `au_rkb_ar_L1 0.2328`, `au_rkb_fisher 0.7672 = 1 − au_rkb_ar_L1`. The
Fisher long-run gain is exactly `−1`, matching production's `(wacc − pibar_au)` ✅ (`financial.mod:444-446`
derives the `1 − ar_L1` correction, a genuinely careful step). But the **level gain on the long
rate is `0.7209/(1−0.2328) = 0.9397`, standing in for the whole WACC**, and:

- **corporate spreads are gone** — `s_COE / s_LB_firms / s_BBB` exist as `AU_S_*_GAP` and feed
  nothing;
- **the capital-gains term is gone** — no twin `rp_k` / `cg_k`;
- **the CIT term is gone** — `AU_TAU_CIT_GAP` exists (`:2445`) but does not reach `AU_RKB_GAP`;
- **depreciation is gone** — no `100*delta_k`;
- **the object changes class** — production's `rKB_hat` is unit-free (`uc_k_gap/uc_k_ss`), the
  twin's `AU_RKB_GAP` is a `%/q` real rate; the twin bridges this at the *consumers*
  (`au_theta_kq/au_uc_k_ss` at `:2025`, `au_pq_uck_sr = gamma_uck_nm/100` at `:2187`).

`coverage_map_pin.txt:76` records `rKB_hat | AU_RKB_GAP | SUBST` and says the row was
**downgraded from PORT** at M6 Stage 8 for exactly this. `prices.mod:99-106` inherits the
disclosure. It is honest and it is the single largest structural simplification on the financial
side. `[stated]`

⚖ **The deadness of the credit chain is a CLOSED RULING, not a defect, and I am not proposing to
reverse it.** §1.-195(9) is the keystone: since `chi_i10y_u = chi_i10y_pv = 0`, `i_10y` **is**
`i_10y_eh` exactly, and `i_10y_eh` is the closed R-B3 ruling (§1.-89; the RB3A model-consistent
EH probe was **killed at K6**, §1.-101). It then measures each reader's exposure to that closed
object — `i_COE` **85 %**, `i_LB_firms` **48.12 %**, `i_BBB` **90 %**, and **`wacc`, hence
`uc_k`'s credit anchor, 74.94 %** — and concludes: *"The corporate credit chain can never be
`PORT`, permanently."* §1.-242(2) closes the one-hop frontier on the same ground. So the fix is
**not** to write a twin `wacc`.

What is **not** covered by that ruling, and is genuinely unadjudicated, is everything in `uc_k`
that is *not* the credit anchor: `100*delta_k` (depreciation), `chi_rpk*(uc_k_ss/100)*rp_k`
(the relative investment price, `chi_rpk = 1`), `(1−delta_k)*cg_k` (its smoothed capital gain,
`rho_cg = 0.85`) and `alpha_CIT*tau_CIT_gap` (`alpha_CIT = 3.534`). The coverage pin carries **no
row at all** for `uc_k`, `uc_k_gap` or `wacc`. Three of those four have twin ingredients already
in the model (`AU_P_IB_L :2210`, `AU_P_QNM_L :2246`, `AU_TAU_CIT_GAP :2445`), and none of them
touches `i_10y`. `[stated]`

⚠ §1.-195(9) also names why the tooling could not have surfaced this: *"the inventory cannot see
this — it lists `i_10y` as an `UPSTREAM:` blocker of `i_lh` while the coefficient is exactly
zero — **Check J's class inside Check C**."*

## D.5 The mortgage rate

Production `:3197-3199`: `i_lh = rho_lh*i_lh(-1) + (1−rho_lh)*(omega_lh*i_au + (1−omega_lh)*i_10y +
spread_lh) + eps_lh`. Twin `:2078-2079`: identical minus the `i_10y` leg.

**`omega_lh = 1.0`** (`au_pac.mod:1771`, *"@prov-exempt IMPOSED at 1 on institutional grounds (AU
mortgages are variable-rate)"*), so the dropped leg is **exactly zero** and the twin's omission is
exact. `financial_block_report.txt:143` and `coverage_map_pin.txt:375` both name it. ✅

⚠ **Family note, not a defect.** `omega_lh = 1` propagates: `(1 − omega_lh)*tp_ss` is a
multiply-by-zero at **six** further production sites (`:2763`, `:2765`, `:2770`, `:2813`,
`:3362`, `:3411`, `:3427`, `:3614`). So in production the mortgage rate, the DSR, the housing
user cost and the consumption real-rate anchor all carry **no term-structure content whatever**.
That is a documented Australian institutional choice and diverges from ECB-BASE, where lending
rates are anchored on the long rate. Worth disclosing in the paper rather than fixing. `[stated]`

## D.6 Verdict — financial and FX

**Close to ECB-BASE mechanics: production yes on rates, NO on FX; the twin no.**

- **Long rate — production is family, with one dead leg.** ECB-BASE eq. 51 specifies the term
  premium as `AR(1) + expected-output-gap path + US term premium`, and reports the two loadings
  are *"in absolute quantitative terms almost the same."* Production's `tp` (`:2818-2819`) has
  exactly that shape — but **`beta1_tp = 0` and `beta2_tp = 0.3`**, so the domestic leg ECB-BASE
  sizes equal to the US one is **switched off**. That is Check J's founding case (§1.-200(2)),
  pinned `EXPECTED`, and it is a real family divergence rather than a bookkeeping zero.
- **WACC — production ports FR-BDF exactly.** `w_COE 0.5 / w_LB_firms 0.3 / w_BBB 0.2`
  (`:2859-2860`) is FR-BDF eq. 98 to the digit. Production goes *beyond* FR-BDF by carrying a tax
  term (`alpha_CIT`), which FR-BDF flags as *"left for further research"* (fn. 48) and ECB-MC
  carries as `/(1 − DE_BU_S_DTN)`. ✅
- ⛔ **FX — production carries TWO legs no family member has.** This is the sharpest reference
  finding in the audit: across ECB-BASE (eqs. 34-37), WAPRO (B.59-B.60) and FR-BDF (eq. 105), the
  UIP/RER equation carries **the rate differential and the inflation differential and nothing
  else.** There is **no terms-of-trade leg and no NFA leg in any of them**; ECB-MC has no FX
  equation at all, and its NFA (`:215-220`) is a stock-flow accumulator feeding property income,
  never an FX driver. Production has both (`beta_s_tot = 0.0003`, `alpha_s_nfa = 0.000844`). For a
  commodity exporter the ToT leg may well be right — but it must be defended on **Australian**
  evidence, because there is no ECB or Banque de France precedent to cite, and the RDP should not
  present it as family convention. ⇒ Conversely, **the twin's refusal of `alpha_s_nfa` moves it
  TOWARD family convention, not away.**

The one most important gap is **D.2, the missing `×100` on `au_s_pi`** — because unlike everything
else on this side it is a *wrong number* rather than a *missing object*, it is a one-token fix in
`financial.m:131`, and it has survived two audits that looked directly at it.

---

# E. SUPPLY

## E.1 Potential output

Production builds potential as a **five-sector VA-weighted sum of linear growth rates**:

```
dln_y_star = w_qn_m*dln_y_star_m + w_qn_nm*dln_y_star_nm + w_qn_nmk*dln_y_star_nmk
           + w_qn_dw*dln_y_star_dw + w_qn_ag*dln_y_star_ag                (:2666-2667)
ln_QN      = ln_QN(-1) + dln_y_star                                        (:2368-2369)
```

with weights `0.118 / 0.583 / 0.1849 / 0.0928 / 0.0213`, and each sector its own technology —
mining a 13-quarter time-to-build capital chain (`:2426-2432`), non-market a Baumol/`kappa_qk_g`
rule (`:2436`), dwellings a land-plus-`kappa_qh` rule (`:2444`). The **non-mining market** sector
gets the CES (`ln_QN_nm`, `:2480-2482`), on `ln_K_nm` (`:2465-2466`, mining stripped at the
investment-flow weight) and effective labour `(ln_N_eff + ln_lambdaN)`, plus a world-demand
capacity leg `kappa_xq*(…)`, `kappa_xq = 0.24`, `chi_wdrcap = 1`.

The twin carries **two** CES objects with the same constants (`au_ces_alpha 0.35`,
`au_ces_sigma 0.5366 = alpha_nm / sigma_nm` ✅, shared `au_ces_gamma_l`):

| twin | line | capital | `kappa_xq` leg | production counterpart |
|---|---|---|---|---|
| `AU_QN_NM_L` | `:2579-2580` | `log(AU_KB_NM)` | **yes**, `au_kappa_xq 0.24` ✅ | `ln_QN_nm :2482` ✅ good port |
| `AU_YSTAR_L` | `:2555-2556` | `log(AU_K)` = `AU_KB + AU_KH` | **no** | `ln_QN :2369` ⛔ SUBST |

So the twin's **aggregate** potential applies the *non-mining-market* CES to *aggregate*
(business-plus-housing) capital and the *same* `AU_ELS_L` labour input. `coverage_map_pin.txt:274`
adjudicates `ln_QN | AU_YSTAR_L | SUBST` and gives the reason (production's is a five-way sum);
`supply.mod:495-498` rules it deliberate — *"AU_YSTAR_L … must keep AGGREGATE capital; swapping
its input for AU_KB_NM would be a category error dressed as a fidelity gain."* That defence is
right about `AU_KB_NM`; it does not address the *technology* substitution (one CES for five
sectoral rules) or the inclusion of dwelling capital. `[stated]`

`AU_YSTAR_L` drives `AU_Y_GAP` (`:2720-2721`), which is read by **19 equations**, and
`AU_PROD_TR` (B.2). So this is the twin's most widely-consumed supply object.

⚠ **Family note on production.** Putting `kappa_xq*(world demand)` at 0.24 *inside a CES
potential* is not standard ECB-BASE/FR-BDF, where potential is supply-side only and world demand
enters exports. It is disclosed in production's own comment (`:2482`) as an export-capacity leg.

## E.2 Capital

| production | twin |
|---|---|
| log-linearised PIM in growth rates: `dln_k = (1−δ−g/100)·dln_k(-1) + (δ+g/100)·(dln_ib − g_ib)` (`:2364-2366`) | levels PIM: `AU_KB = (1−au_delta_k)·AU_KB(-1) + AU_IB_M + AU_IB_NM + res` (`:2540-2541`) |
| `ln_K = ln_K(-1) + dln_k + g_y`, **reporting-only** (`:2610`) | `AU_K = AU_KB + AU_KH` (`:2546-2547`), **live into potential** |
| `dln_k_nm = (dln_k − w_ib_m·dln_k_m)/(1−w_ib_m)` (`:2422-2423`) | `AU_KB_NM` accumulated directly |

`au_delta_k = 0.0134 = delta_k` ✅. `AU_DLN_KAGG` (`:2672-2673`) ports production's `dln_k`
recursion and is **deliberately unwired** — `supply.mod:284-290` refuses to wire it because
`AU_KB_NM` already carries the object, and names the hazard of ending with two disagreeing
capital stocks. Good discipline. `supply_block_report.txt:691-693` records the measured wedge
between the two constructions (`corr +0.6904`, `mean|diff| 0.47168 %/q`) — non-trivial, and worth
knowing when reading any capital-driven result. `[stated]`

## E.3 Labour market — the cleanest sub-block in scope B

| production | twin | verdict |
|---|---|---|
| `u_gap = −ln_n_level + phi_lfp*lfp_gap` (`:2681-2684`) | `AU_U_GAP = 100*(au_phi_lfp*AU_LFP_GAP − AU_N_LEVEL)` (`:2561-2562`) | ✅ `phi_lfp 0.5`, ×100 bridge visible |
| `lfp_gap = rho_lfp*lag + alpha_lfp_u*u_gap(-1)` (`:2728-2732`) | `:2645-2646` with `AU_U_GAP(-1)/100` | ✅ `0.85 / −0.15`, bridge visible |
| `h_gap = rho_h*lag + alpha_h_y*yhat_au(-1) − lambda_h*(h_gap(-1) − h_star_gap(-1))` (`:2733-2736`) | `:2648-2649` | ✅ `0.7 / 0.5 / 0.1` |
| `u_star_gap = rho_ustar*lag + eps_ustar` (`:2713-2714`) | `AU_USTAR_GAP :2660-2661` | ✅ `0.97` |
| `nairu_rep = u_star_ss + u_star_gap` (`:2725-2726`) | `AU_NAIRU_REP :2666-2667` | ✅ `u_star_ss 4.5` |
| `dln_h_star`, `dln_lfp_star` (`:2719-2723`) | `AU_DLN_H_STAR :2657`, `AU_DLN_LFP_STAR :2669` | ✅ |
| `dln_emprate = −(u_star_gap − u_star_gap(-1))/(100 − u_star_ss)` (`:2716-2717`) | folded into `AU_UBAR_EFF` inside `AU_NSTAR_L`/`AU_ELS_L` (`:2549-2553`) | DDFORM, equivalent |
| `ln_N_eff` (`:2467-2468`) + `ln_lambdaN` (`:2669`) | `AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1−AU_UBAR_EFF/100)` (`:2552-2553`) | ✅ same content, `AU_EFF_L`/`AU_LSUP_L` exogenous |

Every parameter I checked matched to the digit. The unit convention (`AU_U_GAP` PERCENT vs
production's `u_gap` FRACTION) is applied consistently and every crossing carries a visible
`/100`. `[stated]`

⚠ **The NAIRU is a named debt on both sides.** Production makes `u_star_gap` an exogenous AR(0.97)
and calibrates it (`:2713`). `supply.mod:31-48` records that the twin tried two structural
constructions, both failed, and that *"an Okun-identified NAIRU is CIRCULAR because the NAIRU
re-enters potential output through the labour-supply term at CES weight 0.65"*, then notes
`supply_block_report.txt:173`: *"THE CIRCULARITY HALF OF D1 IS UNTOUCHED (production's defect as
much as the twin's)"*. Correct on both counts. This is the biggest *shared* supply-side weakness
relative to ECB-BASE.

## E.4 Verdict — supply

**Close to ECB-BASE mechanics: partly — production is FR-BDF-shaped, the twin is ECB-MC-shaped,
and both are canonical.**

| | production | twin | family |
|---|---|---|---|
| functional form | CES on the market branch, rules elsewhere | one CES | CES = **FR-BDF** (σ=0.53, α=0.26; chosen for *"a more plausible non-unitary elasticity"*); Cobb-Douglas = **ECB-MC/ECB-BASE** |
| aggregation | five-sector VA-weighted sum | single aggregate | sectoral + chained = **FR-BDF**; aggregate = **ECB-MC** |
| capital | `ln_K_nm`, mining stripped | `AU_KB + AU_KH`, all of it | market-branch **ex agriculture and real estate** = FR-BDF; **total incl. govt + dwellings** = ECB-MC `:245` |
| actual vs trend capital | actual | actual | **both** — FR-BDF fn. 32 and ECB-BASE eq. 41 |
| σ, α | `0.5366`, `0.35` | identical | FR-BDF `0.53`, `0.26` — σ essentially the same, α higher |

So the twin has not made an *error* here; it has moved from FR-BDF's convention to ECB-MC's, and
`coverage_map_pin.txt:274` records the SUBST. The two things that are **not** family-covered:

- ⛔ **`kappa_xq = 0.24` puts world demand inside a CES potential** (`ln_QN_nm :2482`). **No family
  member does this** — potential is supply-side in all three, and world demand enters exports. It
  is disclosed in production's own comment as an export-capacity leg, and it is a large
  coefficient. An Australian defence is needed, not a family citation. (Register §1.-245(8)
  attributes `eps_wdr/unemployment_rate_pp` to `AU_YSTAR_L`'s **absent** `kappa_xq` — so the gap is
  already carrying a measured cost.)
- ⚠ **The NAIRU is the weakest link on both sides, and both are at the ECB-MC end.** ECB-MC has it
  exogenous AR(1); **ECB-BASE estimates it as a WAPRO state** with a stochastic growth term
  (B.65-B.67); **FR-BDF Kalman-filters it outside the model** from a price Phillips curve, and
  names the missed opportunity of doing it from FR-BDF's own wage curve. Production calibrates an
  exogenous AR(0.97) and the twin HP-filters. `supply_block_report.txt:173` states the circularity
  is *"production's defect as much as the twin's"* — correct, and it is the one place where both
  models sit below the family's best practice rather than beside it.

The one most important gap is **E.1: the twin's aggregate potential is a single non-mining CES on
aggregate capital where production sums five sectoral potentials — and because `AU_YSTAR_L` feeds
`AU_PROD_TR`, that substitution propagates into wages and prices (B.2).**

---

# F. RANKED DEFECTS AND GAPS

Ranked by consequence for the twin's ability to reproduce production, then by cost of fix.
**Every item below was checked against `research/open project issues.md` §1.-274…§1.-195 and §5
before being listed.** Where the register has already ruled, the ruling is named and the item is
scoped to what the ruling does *not* cover — see §G.

| # | side | defect | proposed fix |
|---|---|---|---|
| **1** | TWIN | **`AU_PI_M` is a `varexo` (`consumption_joint.mod:1736`, `varexo` block `:1727-1849`) while `AU_PI_M_NE` (`:2264`) and `AU_PI_M_E` (`:2273`) are live exact ports.** Freezes 21.62 % of the CPI's core weight, `AU_P_M_L`, `AU_PI_IB`'s import leg, `AU_P_IB_STAR_L` at 0.322, and ten `pe_*` belief components. `au_w_m_ne 0.95` / `au_w_m_e 0.05` already exist. Driver §3.5 carries it as a **STANDING FIDELITY FINDING**; §1.-256(4) names it as the cause of a real `eps_pibar_au` regression (tiers 23→123). `[stated]` | Land production's `:3056` identity `AU_PI_M = au_w_m_ne*AU_PI_M_NE + au_w_m_e*AU_PI_M_E` **in `imports.mod`** (§1.-265(2b)), lifting §1.-266(1)'s proven ordering fix verbatim, **jointly with `theta_rer`** (§1.-266(5)). ⛔ Not on the refuted counterweight hypothesis (§1.-268(3)), and not alone (driver §3.5). Pre-register with a sign-flip kill clause — it has failed one twice. |
| **2** | TWIN | **`au_s_pi = 0.01` is missing the LHS `×100` bridge.** `financial.m:131` writes `pprod('alpha_s_pi')` with no `S_BRIDGE`, eleven lines above `:519`'s correct `pprod('beta_s_tot')*S_BRIDGE*PCOM_BRIDGE`. `AU_S_GAP` is PERCENT and `s_gap` FRACTION, so the FX inflation-differential leg runs at **1/100 of production's strength**. The block header (`financial.mod:75-79`) states the rule it breaks; §1.-194(4) and §1.-261(1) both audited the leg and passed it, the latter on the reasoning that *"`rho_s` and `alpha_s_pi` are bit-equal"* — the right test for a persistence, the wrong one for a scale coefficient whose LHS changed class. `[stated]` | `'au_s_pi', pprod('alpha_s_pi') * S_BRIDGE` ⇒ `au_s_pi = 1.00`. Re-run the FX legs; disclose the `fx_ok` and magnitude movement. Then extend the twin's Check X / `check_zero_lock.py` with a **class-bridge ratchet**: for every `pprod`-ported coefficient, pin whether a bridge was applied, so a bit-equal value on a class-changed LHS fails rather than passes. |
| **3** | TWIN | **The price host's ULC leg carries production's coefficient (`0.3488`) on a different regressor.** `:2187` uses `diff(log(AU_COE/AU_YER))` — wage inflation less **realised** productivity, since `AU_COE = AU_W*AU_N` (`:2724`) and `AU_YER` is the demand identity — where production's `dln_ulc` (`:2679`) nets **trend** productivity (`dln_prod = dln_lambdaN`, `:2676`). The cyclical labour-share term pushes twin inflation the wrong way through the transition; it is the same mechanism `prices.mod:113-121` diagnosed and fixed **in the target**. `[stated]` | Replace the two `AU_COE/AU_YER` terms with `au_pq_ulc_sr*AU_PIW_GAP/100` — `:2196` already carries production's object exactly. Correct `prices.mod:92-93` and `prices_block_report.txt:52`, which both mis-describe `dln_ulc` as *"nominal ULC growth"*. This is a live candidate for the §1.-270(6) Q1 residue and it is **not** covered by the closed §1.-200(5) `dln_lambdaN` ruling, which is about `AU_PROD_TR`, not about this regressor. |
| **4** | TWIN | **The Taylor rule and the inflation anchor read the twin's *core* CPI where production reads *headline*.** `AU_PI_GAP :1911` and `AU_PIBAR :1908` read `diff(log(AU_PQ))`, whose live law `AU_CPI :2241` is `pi_c`-shaped **and additionally reads lagged HEADLINE where production's `pi_c` reads lagged CORE** (§1.-274(4)). §1.-272 measured what is invisible to the rule: certified `pi_au` +0.1965 @Q1 = food +0.1055 + energy +0.1335 against core **−0.0424**. `[stated]` | Land STAGE 3b: `diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C`. ⛔ Per driver §3.2a, pre-register as an **OBJECT REPAIR** — it does not promise the magnitude, `eps_tot_perm/cpi_inflation_qtr_pp` is a measurement not a criterion, and `b_ECM_pc` is not re-opened here. ⚠ Sequence it **after item 1**: as specified, 3b routes 21.62 % of core weight through the frozen `AU_PI_M`. |
| **5** | TWIN | **`AU_RKB_GAP`'s non-credit user-cost terms are absent and UNADJUDICATED.** `:2049` reads `AU_I10Y_GAP` alone; production's `uc_k` (`:2774`) also carries `100*delta_k`, `chi_rpk*(uc_k_ss/100)*rp_k`, `(1−delta_k)*cg_k` and `alpha_CIT*tau_CIT_gap`. The coverage pin has **no row for `uc_k`, `uc_k_gap` or `wacc`**. Three of the four ingredients already exist in the twin (`AU_P_IB_L :2210`, `AU_P_QNM_L :2246`, `AU_TAU_CIT_GAP :2445`) and **none touches `i_10y`**. `[stated]` | Adjudicate the three constructible terms as their own rows and price them. ⚖ **Do NOT propose a twin `wacc`** — §1.-195(9) measures it 74.94 % on the closed `i_10y`-LEVEL ruling (R-B3 §1.-89, RB3A killed §1.-101) and rules *"the corporate credit chain can never be PORT, permanently."* The dead `AU_S_LB_GAP`/`AU_S_BBB_GAP`/`AU_I_COE_GAP`/`AU_TP_GAP` are that ruling's consequence, not a defect. |
| **6** | TWIN | **`AU_PROD_TR` reads aggregate (business + housing) capital, opening a wage/price loop production has not got.** `AU_PROD_TR = AU_YSTAR_L − AU_NSTAR_L` (`:2559`), `AU_YSTAR_L` is a CES on `AU_K = AU_KB + AU_KH` (`:2547`). So `AU_IH ↑` → `AU_PROD_TR ↑` → wages ↑ at `0.5021` (`:2316`), `AU_PIW_GAP ↓` at `−100` (`:2196`) → price target (`:2199`, `0.4367`) and rent deflator (`:2145`, `0.0967`). Production's `dln_prod` is exogenous to every investment decision. `[stated]` wiring / `[inferred]` size | ⚖ The **object** substitution is closed (§1.-200(5); `ln_K \| AU_K \| SUBST` at pin `:158`) — do not re-open it. The **loop** is not adjudicated anywhere. Run a zeroed-weight counterfactual on `au_w_prod_sr` and `au_pq_ulc` under `eps_ih` / `eps_ib_nm` and record the size, then decide. Note the construction is ECB-MC-canonical (`:320`), so this is a fidelity question, not a family one. |
| **7** | PROD | **`piQ_dom`'s comment names three consumers it does not have.** `:2348-2349` says *"Consumed by food/trimmed-mean/pi_c SR"*; the live readers are `rw_gap :3192` and `pi_au_trim :3326` only — `pi_c :3063` reads `pQ_level_nm` differences and `p_food_star_level :3291` reads `pQ_level_nm`. Check E's grammar covers *"feeds nothing live"*, not *"is consumed by A, B, C"*. It also over-states §1.-272's mechanism: `pi_c` never touches `piQ_dom`, so the mining slice is kept out of the CPI more directly than the register's phrasing implies. `[stated]` | Correct the comment to the two real readers; extend `check_structural_claims.py` to parse `Consumed by X/Y/Z` as a reader-set assertion (same closure machinery, new claim shape). ⭐ Note this connects to an unrecorded lead: the inventory gives `piQ_dom` (`:2350`) **`blocker = NONE, wave = 1`**, reading only `pQ_level` and `p_Qm_level`, and it has no coverage-pin row — `FINDINGS_MINING_VA_DEFLATOR.md:219` forward-references a "§A5" that does not exist. |
| **8** | BOTH | **⚠ `tau_GST_gap`'s unit class is OPEN and its two live readers disagree — one of them hides a 100.** §1.-195(10): `b_G`'s `w_c = 0.55` implies FRACTION; `pi_c`'s `alpha_GST = 0.05` (and `stderr 0.10`) imply PERCENT. *"One of `w_c`/`alpha_GST` is a DERIVED COEFFICIENT HIDING A 100."* The twin inherits both (`au_pc_gst = 0.05` at `:2307`, with the GST leg also in `AU_PQ_HAT :2199` at `au_pq_hat_gst = 0.05`). Same class as item 2 and still unresolved. `[stated]` | Resolve it on the estimator artefact — recover which of `w_c` / `alpha_GST` was fitted on which scale — then write the surviving one's class into the declaration and assert it. Until then neither the CPI's GST leg nor the fiscal one should be quoted as a magnitude. |
| **9** | TWIN | **`b_ECM_pc = 0.03` is dropped on two grounds, and one of them has gone stale.** `prices.mod:963-970` says the leg cannot be written because `AU_P_M_L` is the composite import price, a different object from production's `p_M_ne_level` — **`AU_P_M_NE_L` now exists at `:2267-2268` and is that object exactly**, with `AU_P_QNM_L :2247` as the other half. The *operative* ground (§1.-268 built it, measured it, reverted on kill clause 3; `prices.mod:1456-1458`) stands. `[stated]` | Strike the constructibility half of the note; leave only the measured-and-reverted ground so the debt reads honestly. ⚖ Per driver §3.2a and §1.-274(6), **3b is not the place to re-open the leg** — re-price it after item 1, when the import half of `p_C_star_level` can actually move. Family note: this is the leg that makes production's CPI FR-BDF-canonical (eq. 79-80). |
| **10** | BOTH | **Five artefacts in this scope describe objects the code no longer has.** (a) `wages.mod:69` and `coverage_map_pin.txt:372` say `AU_RW_L` deflates by `AU_PQ` / *"CPI inflation"*; `:2319` uses `log(AU_PQ_NM)` — the code is right. (b) `prices.mod:92-93` + `prices_block_report.txt:52` mis-describe `dln_ulc`. (c) `frozen_states_pin.txt`'s `AU_PI_M` row says *"the twin has no import-price block"* — false since §1.-264. (d) `dd_twin/parity/shock_legs.m:19` says *"piQ / p_Qm_level / pi_Q_m are all UNADJUDICATED"* — false since §1.-271 pinned two of them PORT. (e) `coverage_map_pin.txt:57` justifies the `AU_PIW_GAP` SUBST by *"the twin demeans wage growth by a SAMPLE MEAN"*; the live law at `:2196` demeans by `AU_PIBAR` and `AU_PROD_TR`, both endogenous. `[stated]` | (c) and (d) sit inside **guard pins and a parity instrument**, where §1.-270's lesson says nothing sweeps them — fix those two first. Then build the twin-side analogue of Check G: a MATLAB-free regex check over `dd_twin/blocks/*.mod`, `dd_twin/aux/*_pin.txt` and `dd_twin/parity/*.m` that re-derives each quoted claim about the joint model from the compiled joint model, and ratchets. There is currently **no guard of any kind** on twin-side prose. |

### Also noted, below the line

- **PROD**, `beta1_tp = 0` (`tp`, `:2818-2819`) — ECB-BASE eq. 51 gives the term premium an
  expected-output-gap leg *and* a US leg and reports the two loadings are *"almost the same"* in
  magnitude. Production has the US leg at `beta2_tp = 0.3` and the domestic one at **zero**. It is
  Check J's founding case and pinned `EXPECTED`, so it is disclosed — but it is a **family**
  divergence, not merely an unestimated parameter, and the ECB comparison should say so.
- **PROD**, `:2895` — the `PVMODE_iuip == 1` branch's COMFX comment says *"this branch carries no
  `rho_s*s_gap(-1)` term"*; the branch **does**, since the 2026-08-18 symmetric restore at `:2897`.
  `COMFX = 0` so the leg is preprocessed out; the comment is still false.
- **PROD**, `:2213-2217` — `pcost_nm_rel` and its two parameters (`beta_cost_imp 0.8725`,
  `beta_cost_qm 0.1275`) are entirely dead: one reader, `theta_cost*pcost_nm_rel(-1)` with
  `theta_cost = 0` (closed §5 ruling). A `check_zero_loaded` Section-2 entry, not a defect.
- **PROD**, `:2120-2121` — `piQ_hat` is *named* as an inflation rate and *functions* as a
  de-trended desired price **level** inside `b0_pQ*(piQ_hat(-1) − pQ_level_nm_cyc(-1))` (`:2211`).
  This is Check M's class, and it is why the twin needed a separate `AU_PQ_O` trend anchor — which
  landed nearer FR-BDF's actual CES-frontier target than production's own object is.
- **PROD**, `omega_lh = 1` (`:1771`) — multiplies out the `i_10y` content of the mortgage rate and
  of `(1−omega_lh)*tp_ss` at six further sites (`:2763`, `:2765`, `:2770`, `:2813`, `:3362`,
  `:3411`, `:3427`). Documented Australian institutional choice (variable-rate mortgages), and a
  real divergence from ECB-BASE/ECB-MC, where housing and lending rates are anchored on the long
  rate. Disclose in the RDP; do not fix. §1.-195(9) already measured it and used it to rule the
  housing block free.
- **TWIN**, absent entirely with no coverage-pin row: `pi_ih` (no `AU_PI_IH`), `pi_x`, `piQ`,
  `piQ_dom`, `uc_k`, `uc_k_gap`, `wacc`, `dln_prod`, `dln_ulc`, `ln_K_nm`, `dln_y_star_nm`. Driver
  §4 rules `pi_ih` a **full port, not a "dropped leg"** (`rho_pih 0.356`, `beta_pih_m −0.0318`
  **negative**, `omega_pih 0.9626`, `b_ECM_pih 0.07`) with the `piQ` substitution already ruled.
- **PROD/ECB**, term-premium shock potency: `ECB_SHOCK_COMPARISON_2026-08-18.md:207-209,457` records
  AUSPAC's `eps_tp` at **9× ECB-BASE's relative potency on investment** (−5.31 vs −0.60). Open;
  outside what this audit could re-measure.
- **The prompt's specific question — the production term-premium sign issue at
  `ECB_SHOCK_COMPARISON_2026-08-18.md §2.2` — DOES NOT STILL STAND.** `chi_i10y_pv = 0` and
  `chi_i10y_u = 0` in the compiled model, so `i_10y ≡ i_10y_eh` (`:2835`); `:379` records P2 as
  RESOLVED and the WP2315 miscitation as fixed, the live comment says so, and §1.-195(9) turns the
  identity into the keystone of the whole financial-coverage ruling. What remains is a dormant
  subtracting convention on two zeroed parameters.

# G. RULINGS CHECKED — what this audit is NOT proposing

Listed so the ranked table can be read without re-deriving its boundaries.
`CLAUDE.md` §5 closed items in scope (`theta_cost = 0`, `lambda_hyst = 0`, `kappa_nfa = 0`,
`beta_s_tot = 0.0003`, `lambda_rw_lvl = 0.055`, `alpha_c_r = 0` load-bearing) are **not touched**.
Beyond those:

| ruling | § | what it forecloses |
|---|---|---|
| the permanent VA-deflator substitution | §1.-245(7) | the twin will never carry a measured non-mining VA deflator; the substitute is `dfd_ipd`, **not a CPI**. So `pQ_level_nm \| AU_PQ_NM \| SUBST` stays SUBST even though the data blocker is paid |
| `i_10y_eh` / R-B3 | §1.-89, §1.-101, §1.-195(9), §1.-242(2) | no twin `wacc`, `i_LB_firms`, `i_BBB`; the corporate credit chain can never be PORT. The RB3A model-consistent EH probe is **killed**, not pending |
| `ln_Leff_cyc` refused | §1.-254(3), §1.-255(6) | permanently SUBST — two disagreeing labour aggregates is worse than a SUBST row |
| `dln_lambdaN` / `ln_lambdaN_LR` out of scope | §1.-200(5) | the `AU_PROD_TR` object substitution is settled; item 6 is about its consequence only |
| `theta_rer` standalone | §1.-263, §1.-266(5) | killed twice; it lands **inside** item 1's stage or not at all |
| the "missing counterweight" hypothesis | §1.-268(3) | refuted in all three forms; the joint STEP 2+3 instruction is **withdrawn** |
| the twin's LR import elasticity | §5.48 | `au_m_abs = 1.00` imposed by principal ruling; free estimate 1.641350 stays visible, do not "fix" the baseline by moving it |
| inflation-target Fisher wiring | §5.47 | `ibar` on `pibar_au` ruled not worth doing without a new use case |
| Check W's seal | §1.-257, §1.-264(9) | **referred up, principal's call — not to be unsealed on a subagent's initiative.** It is FAILING today by design |
| the `gdp_deflator` NULL leg and the `pi_c`-vs-`pi_au` scoring | §1.-270(7), §1.-272 | whether the battery should score these is a **ruling**, not a repair. Referred, not decided |

### What is right and should not be disturbed

Worth recording because most of this block *is* a good port: the Taylor rule (exact, including
the deliberate absence of the `100*`), the inflation anchor's coefficients, the labour-market
block in its entirety, `AU_PI_AU` and the food/energy components, `AU_PI_Q_M`'s
`eps_tot_perm → 100*Δ AU_PCOM_BAR` substitution, `AU_S_BAR`'s `au_pcom_norm` re-basing,
`AU_E_L`'s PPP anchor, the `AU_P_QNM_L` / `AU_PQ_NM_CYC` level-base discipline across five
star-level targets, the wage block's six exact legs and its refusal to wire a second capital
recursion, and the `fx_ok` sign wall ported the day the FX block existed rather than after a
wrong sign survived a re-pin cycle.
