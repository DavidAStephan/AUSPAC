# FINDINGS — stage 3, session 2: the `ih` (dwelling) state port — **PASSES THE FULL K-LADDER, P-A REFUTED**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 9e749a35 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-96. Stage 3's rollout under R-B2 (§1.-89), the §1.-90 kill having been lifted at
§1.-95. Rule pre-registered in `DECISION_RULE.md` (this folder) before any change and not edited
after. Production untouched; R6 holds; nothing committed by the delegate.

**Session verdict: the port lands, on the first attempt, with every K-rung green — and the
prediction it was expected to move is REFUTED, for a structural reason that is itself the
session's most useful output.**

---

## §1 — The precondition decided the scope, and it decided it very differently from consumption

Read from the compiled model (`au_pac.mod:2192`), the live `ih_hat` carries **`a_ih_i = a_ih_pi =
a_ih_u = 0`**. The three rate/inflation/slack legs a block like consumption loads are all **dead
here**, and its live content is entirely housing-specific. A composite built by analogy with
consumption would have declared exactly the wrong states — which is why the ruling makes the read
mandatory **per block**, not per family. Of the four live legs:

| leg | loading | outcome |
|---|---|---|
| `a_ih_y` on `ln_Leff_cyc` | 0.301 = 1 − `rho_ih_aux` | already ported (§1.-77) |
| `a_ih_uc` on `uc_h_gap` | −0.4966 | already ported as an `AU_I_GAP` proxy |
| **`a_ih_hd` on `hd_gap`** | **0.301** | **THE PORT** — newly constructible |
| `a_ih_ph` / `a_ih_pnew` | 0.0434 / 0.1736 | **not constructible** — no house-price index and no IH deflator anywhere in `data/` (all three quarterly files checked). Disclosed absences, unchanged |

So this port is **one component**, and it is tied with the income loading as the largest live
gap coefficient in the target.

⚠ **It enters RAW and LAGGED, with no forward PV anchor** — read from the compiled model, not
assumed. Consumption's live target carries `a_c_yh*pv_yh` (`:2140`); dwelling's carries
`a_ih_hd*hd_gap(-1)`. **Inventing a PV anchor here would have been the exact mirror of §1.-90's
error.** The compiled model is authoritative in both directions.

## §2 — What made it constructible, and it was two other sessions' work

* `dln_k_dw` → **`AU_KH`**, the twin's own PIM dwelling stock (§1.-76), walled by WALL 7 and
  settled at δ_h+g to −0.37 % (§1.-84). It is **endogenous**, so `hd_gap` is a genuine in-model
  state and the port closes a real stock-flow loop rather than adding a filtered series.
* `dln_pop_bar` → **`AU_POP_L`** (new), population = labour force / participation rate, exact from
  the two columns `build_dbase.m` already divides.

New machinery: `AU_POP_L` + `AU_HD_GAP` in the bridge; the **realized** law in `supply.mod` (where
`AU_KH` lives) at production's ported `rho_hd` = 0.714; the **perceived** AR(1) in `dwelling.mod`
for the companion, *deliberately not cherrypicked* — the twin's established perceived/realized
convention, the same one `AU_I_GAP` already follows.

⚠ **Units, and this is where the block could have acquired a silent 100×**: `a_ih_hd_w` = 0.301
with **no bridge** (both sides FRACTION class), sitting three lines from `a_ih_uc_w` = −0.004966
which **does** carry a `/100` because `AU_I_GAP` is PERCENT. Two ll components, two unit classes,
each bridge visible at its own weight.

## §3 — The K-ladder: **all green, first attempt**

| rung | result |
|---|---|
| **K0** new WALL 12 (the identity) | `max\|res_AU_HD_GAP\|` = **0.000e+00** — exact machine zero; negative control fires at **2e+04×** the wall |
| **K1** compile / aggregate | pass |
| **K2** mint | pass (`DESIGN II MINT: ALL PASS`, `STEP 5: ALL PASS`) |
| **K3** host NLS | non-degenerate: `au_ecm_pac_ih` 0.0797 → **0.0790**, `au_ih_pac_L1` 0.3014, `au_ih_dy` 0.7402 |
| **K4** WALL 6 | the new component is **MATERIALLY loaded** — contribution **1.627e-04**, ratio **1.882**, *larger* than the incumbent user-cost component's 1.731 |
| **K5** pilot gate | **`PILOT GATE: ALL PASS`** |
| **K6** `tot_parking` | **`ALL WALLS PASS`**, `T_shk` = **346**, `T_valid` = **520**, T2 = 7.760e-09, T3 = `theta_ibm` exactly |
| **K7** PF battery | **`PF PHASE-2: PASS`**, LEG C **1.176e-04** under the unwidened 1e-3; **§6.3 `ALL WALLS PASS`** |

**Kill clauses: none fired.** In particular **downstream contamination is ZERO** — every
non-dwelling, non-supply block report is content-identical except run stamps (consumption,
employment, mining, prices, wages, exports, imports, fiscal, financial, policy, and all six Design
II mints). `fx_ok` and all eight parity-1 signs hold; the §11.1 property holds
(`cutover_package: ALL WALLS PASS`).

**P-B and P-C both confirmed**: `T_valid` did not fall (520, unchanged), and the two-lag break kept
the backward Newton well-posed — K6 was never at risk in the way §1.-90's contemporaneous income
loop was.

## §4 — ⚠ P-A IS REFUTED, and the reason is the finding

The rule predicted parity 1's dwelling leg would move toward certified. Measured:
**31.24 % → 31.47 %** of certified (peak −0.282775 → **−0.284938** % @Q11; relative miss 0.6876 →
0.6853). A **0.23 pp** move — essentially nothing, against consumption's 71.55 → 84.79 %.

**And the component is not weakly loaded** — WALL 6 says it carries *more* weight than the
incumbent one. So the refutation is structural, not a wiring failure:

> Under a **monetary** shock scarcity moves only second-hand, and with the wrong sign for
> amplification. A tightening cuts building → the stock grows more slowly → scarcity **rises** →
> the target **rises** → investment is partly **offset**. The channel is a slow negative feedback
> (the stock moves at δ_h ≈ 0.7 %/q), so the monetary IRF is simply the wrong instrument for it.

Reading "the port bought nothing" off parity 1 would be the §1.-77 error — a wall failing for a
reason that has nothing to do with what it tests. Per the pre-registered rule, **a failed P-A does
not kill**: this is production's own live loading at production's own value, and retuning it to
make an IRF move would be tuning a ported spec.

## §5 — What the port actually bought, measured on the right shock

New `dd_twin/probes/hd_channel_probe.m` — a permanent **+1 % population level** shock, the shock
`hd_gap` exists to transmit. `HD CHANNEL PROBE: PASS`.

| | Q4 | Q20 | Q60 | Q120 |
|---|---|---|---|---|
| `AU_HD_GAP` | +0.00359 | 0.00000 | +0.00001 | 0.00000 |
| `dlog AU_IH` % — **with** the channel | **+0.12282** | +0.03389 | +0.00028 | +0.00030 |
| `dlog AU_IH` % — `a_ih_hd_w` = 0 (the component's own counterfactual) | **0.00000** | 0.00000 | 0.00000 | 0.00000 |

**LEG 2 reads exactly zero at every quarter**, which measures rather than asserts the claim: before
this port `AU_POP_L` reached the model through *nothing*, so the transmission was not weak — it was
**absent**. WALL H1 (scarcity rises, production's sign) and WALL H2 (direction only) both hold.

**Two disclosures written into the probe's own report**, because an artefact that omits them is
misleading:

* ⚠ **The twin now carries population TWICE.** `AU_POP_L` and the population inside
  `AU_NSUP_L`/`AU_LSUP_L` are built from the *same* labour-survey columns but are separate
  exogenous states; production has one `pop_bar` feeding both `ln_Leff_cyc` and `hd_gap`. So the
  probe's shock is **scarcity-only** — more people per dwelling, no extra labour supply — and is a
  **lower bound** on a coherent population shock. Wiring them together re-baselines every gate, so
  it is **not** done here (§1.-78). **NAMED DEBT.**
* ⚠ **The response is transient BY CONSTRUCTION, and that is production's design.** `hd_gap`
  accumulates a *growth* differential, so a permanent *level* shift in population is a one-quarter
  spike that decays: `AU_HD_GAP` @Q4 = 0.00359 = 0.01·`rho_hd`³ to three figures. The permanent
  level effect of population on housing runs through the **scale anchor**, not through `hd_gap`.
  Reading the decay as a weak channel would be reading the wrong object.

## §6 — Two further named items, recorded not taken

* **A better dwelling-stock anchor exists and was not taken.** `AU_KH` is anchored on the nonfarm
  capital stock × a dwelling share, while `data/dwelling_data_quarterly.csv` carries
  `K_dw_cvm_annual_june`, a **direct** dwelling benchmark. One change at a time (§1.-78).
* **The perceived and realized persistences of the scarcity gap differ a lot, and the gap is
  reported rather than assumed away**: `au_hd_gap_ar_L1` = **0.9870** (perceived, estimated — the
  data say the gap is nearly a random walk) against `au_rho_hd` = **0.714** (realized, ported from
  `au_pac.mod:2533`). They are different objects — a companion's perceived law and a structural
  persistence — so this is a **comparator, not a conflict**, and no estimate is imposed against.
  It does mean the minted h-vector prices a more persistent scarcity than the economy generates;
  whether that wedge should narrow is a stage-4 estimation question, not this session's.
