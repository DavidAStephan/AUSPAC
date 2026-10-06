# ROW N2.1 — THE NFA STOCK-FLOW CLOSURE (widened form). PREREG, attempt 1 of 2.

<!-- workflow §3 Phase N2 row N2.1, as re-specified by ROW_N2.1_SCOPING.md (production's form, not the
     workflow's AU_B_ROW form). model of record: consumption_joint.mod 92d3165b07fa.
     Written BEFORE the build. Two attempts; this is the first. -->

**Scoping first:** see `research/model_build/dd_twin_port/lean/ROW_N2.1_SCOPING.md`. It established that the workflow's §3 text is wrong in
three places, that `kappa_nfa` never needs reopening, that `AU_B_ROW` is not in the design, and that the 8.1 apply
script **cannot be replayed** because `AU_S_GAP`'s UIP term has changed.

---

## 1. The form (production `au_pac.mod:2934-2945`, in twin naming and twin units)

```
AU_TB_GAP      = 100*(-au_w_x*AU_X_GAP + au_w_m*(AU_M_O - log(AU_M)))
                 + (AU_PCOM_L - AU_PCOM_BAR)*100*au_w_x*au_w_x_res + res_AU_TB_GAP
AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_L - au_pcom_norm) + 100*AU_QM_GAP)
                 - AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss + au_tp_ss)/100 + res_AU_INC_OUT_GAP
AU_NFA_GDP     = AU_TB_GAP - AU_INC_OUT_GAP + AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1)
                 + au_nfa_reval*(AU_S_GAP - AU_S_GAP(-1)) + res_AU_NFA_GDP
AU_CA_GAP      = AU_TB_GAP - AU_INC_OUT_GAP
AU_S_GAP      += - au_s_nfa*100*AU_NFA_GDP(-1) + au_s_nfa*100*AU_NFA_BAR(-1)
```

New: 4 endogenous, 3 residual varexo, 2 parameters (`au_nfa_reval`, `au_s_nfa = 1.899e-4`). `AU_NFA_BAR` becomes
**the target** (it had zero readers — N2.1b, §1.-471 — so this retires that finding rather than leaving it dead).
⚠ The `AU_S_GAP` term is added to **today's** equation (`:2175`, `-au_s_uip*100*AU_PV_I_UIP`), not 8.1's.

## 2. ⭐ THE SIGN DERIVATION — done from the model, because the gap convention inverts the naive reading

`AU_X_GAP = AU_X_O - log(AU_X)` (`:2517`) — **target minus actual**, so `AU_X_GAP > 0` means exports are *below*
target. The import leg `AU_M_O - log(AU_M)` has the same form. Therefore in `AU_TB_GAP`:

| term | when it is positive | effect on `AU_TB_GAP` | reading |
|---|---|---|---|
| `-au_w_x*AU_X_GAP` | exports **below** target | **falls** | net exports lower ✅ |
| `+au_w_m*(AU_M_O - log AU_M)` | imports **below** target | **rises** | net exports higher ✅ |

⇒ **`AU_TB_GAP` is a trade SURPLUS (net-exports) gap**, not a deficit. ⚠ I read it as a deficit first; the
`target − actual` convention flips it. Hence `AU_NFA_GDP` accumulating `TB − INC_OUT` is **net foreign ASSETS**,
which its name asserts and two independent checks confirm: `AU_INC_OUT_GAP` carries
`- AU_NFA_GDP(-1)*au_chi_nfa_i*(...)`, i.e. **more assets ⇒ smaller income outflow**; and it is subtracted in the
stock recursion, i.e. an outflow reduces assets.

**The FEER leg is therefore `- au_s_nfa*100*(AU_NFA_GDP(-1) - AU_NFA_BAR(-1))`:** NFA **above** trend ⇒ `AU_S_GAP`
**falls** ⇒ **appreciation** (`s_gap < 0` is appreciation, `monetary_irf.m:357`). That is the textbook sign — a net
creditor has a stronger equilibrium real rate — and it **closes the loop with negative feedback**:

```
NFA ↑  →  appreciation  →  exports ↓ (au_x_fx*AU_S_GAP/100, :2511) and imports ↑ (RPM gaps, :2532)
       →  AU_TB_GAP ↓  →  NFA ↓        ⇒ STABILISING
```

⭐ And stationarity does **not depend on that loop**: `- au_theta_nfa*AU_NFA_GDP(-1)` with `au_theta_nfa = 0.025`
is a stock error-correction with a **half-life of 27 quarters**, comfortably inside T = 200, exactly as production's
own comment says ("stock-EC → NIIP/GDP mean-reverts (stationary)"). The RER leg is an *additional* channel, not the
closure. **This is why `kappa_nfa` is not touched.**

## 3. REACH — every arm, measured not assumed (workflow: "N2.1 reaches everything; say so")

The new READ is `AU_S_GAP ← AU_NFA_GDP(-1)`. Forward reachability from each arm's exogenous to the new block's
drivers (`AU_X_GAP`, `AU_M`, `AU_M_O`, `AU_PCOM_L`, `AU_QM_GAP`), min depth in parentheses:

| arm | wall | reaches | predicted sign of the NFA leg's contribution to `AU_S_GAP` |
|---|---|---|---|
| `eps_pop_bar_B` | LR1 | X_GAP(3) M(3) M_O(3) | **+ (depreciation)** — supply expansion lifts imports more than exports; **3.7 MEASURED this**: RER +0.02615 with the leg |
| `eps_part_bar` | LR2 | X_GAP(3) M(5) M_O(4) | + (same mechanism) |
| `eps_hours_bar` | LR2 | X_GAP(3) M(5) M_O(4) | + (same) |
| `eps_ustar_A` | LR2 | X_GAP(4) M(6) M_O(5) | **+ — 3.7 MEASURED** RER +0.02676 → +0.04561, the leg 49.9 % of production's certificate |
| `eps_eff_bar` | LR2 | X_GAP(3) M(5) M_O(4) | + (same) |
| `eps_c` | LR3 | M(3) M_O(3) X_GAP(5) | **+** — consumption ↑ ⇒ imports ↑ ⇒ TB ↓ ⇒ NFA ↓ ⇒ depreciation |
| `eps_i` | LR3 | M(5) M_O(5) X_GAP(6) | **− (appreciation)** — tightening cuts demand ⇒ imports ↓ ⇒ NFA ↑; **reinforces** the existing tightening appreciation |
| `eps_g` | LR3 | M(3) M_O(3) X_GAP(4) | **+** — same as `eps_c` |
| `eps_s` | LR3 | X_GAP(3) M(4) M_O(4) | **damping** — an appreciation shock cuts NFA, which feeds back as depreciation; the leg **opposes** the shock |
| `eps_pibar_au` | LR3 | M(5) M_O(4) X_GAP(5) | + (demand-led) |
| `eps_ustar_B` | LR3 | X_GAP(4) M(6) M_O(5) | + (as arm A) |
| `eps_tp` | LR3 | M(7) M_O(7) X_GAP(8) | **− (small)** — deepest reach of any arm; expect the smallest payload |
| `eps_pQ_nm` | LR3 | M(5) M_O(4) X_GAP(5) | **sign NOT derived** — competitiveness and demand pull opposite ways. ⚠ Declared undetermined **in advance**; this is the cell that killed attempt 3 |
| `eps_pibar_perm` | LR4 | M(5) M_O(4) X_GAP(5) | + (demand-led) |
| `eps_wdr` | class | **X_GAP(2)** M(5) M_O(4) | **− (appreciation)** — world demand ↑ ⇒ exports ↑ ⇒ TB ↑ ⇒ NFA ↑. **3.7 MEASURED** RER +0.0204 |
| `eps_tot_perm` | class | **PCOM_L(2) QM_GAP(2)** X_GAP(4) M(5) | **− (appreciation)**, and the only arm reaching the commodity legs of *both* `AU_TB_GAP` and `AU_INC_OUT_GAP`, which pull opposite ways |

⛔ **ALL SIXTEEN ARMS REACH THE NEW BLOCK.** There is no arm this change does not touch.

## 4. PREDICTIONS

- **P1 — the loop sign.** On `eps_c` (demand ↑), `AU_NFA_GDP` at Q200 is **negative** and `AU_S_GAP`'s NFA
  contribution **positive** (depreciation). This is the single proposition §2's derivation stands or falls on.
- **P2 — stationarity.** `AU_NFA_GDP` returns to within LR3's floor on every temporary arm **in R0 at T = 200**, and
  is **SETTLED** (R70). Ground: `theta_nfa = 0.025`, half-life 27 q ⇒ ~7.4 half-lives over the horizon.
  ⚠ **MCE/HY may lag and I say so before the run**, per the workflow's own "MCE may wait on N2.2".
- **P3 — `cum_B_ROW` is NOT expected to heal.** It is the *proxy* N2.1b kept, built from `AU_B_ROW`, which this row
  does not touch. ⭐ **Once `AU_NFA_GDP` exists and passes, `cum_B_ROW` is demoted to REPORT in the same change** —
  the swap N2.1b pre-registered. Until then LR3's NFA test is the proxy.
- **P4 — RER moves ≤ 0.3 % on the monetary arm** (workflow's stated bound).
- **P5 — D2 FX cells stay inside their bands in all three regimes** (the 8.4 landing).
- **P6 — `fx_phase_pin` WILL be breached.** It sits at exactly `0.000000`, set on a model with no FEER leg, so any
  FEER leg breaches it. ⚠ **Declared before the run, not after.** Disclosure under R49, not a kill; if the harness
  gates on it, that is the R25 licence question and it is filed, not self-granted.

## 5. KILL CLAUSES (workflow §3 N2.1, verbatim)

a lost D3 sign · HY no-shock baseline fails to solve · `fx_phase_pin`/`fx_q1_pos_pin` move **without** the R25
licence · W3 walls · any NEW D0 failure **outside LR3's own rows**.
⚠ Plus: any edit reaching `dynare/`; and the row is REVERTED from `research/model_build/dd_twin_port/lean/snap_N2.1/` if any fires.

## 6. What this row cannot do

- It cannot make MCE's `AU_W_G_GAP` pass (that is N2.3) or shorten the slow forward mode (N2.2).
- It cannot be scored as D0: the mini battery is a diagnostic (R71). A full battery is owed before any landing.

---

# ADJUDICATION — attempt 1, 2026-09-19 (mini battery `N21a`, T = 200, 4 arms × 3 regimes)

**Verdict: the build STANDS, and the landing is PENDING A FULL BATTERY.** No kill clause fired on anything the mini
battery can see. ⚠ But **P2 — the row's own pre-registered acceptance — is NOT MET**, and I am not calling that a
pass.

Solve: R0 22 s · MCE 197 s · HY 241 s. Pilot gate **ALL PASS**, `0 of 136 legs moved`, `NFA gap on history = 0`.

## Prediction vs measured

| # | prediction | measured | verdict |
|---|---|---|---|
| **P1** loop sign: NFA falls on a demand expansion | `eps_pop_bar_B` / `eps_eff_bar`, `AU_NFA_GDP` @Q200: **R0 −0.042 / −0.038**, **HY −0.086 / −0.049** — negative, as derived. ⛔ **MCE +0.180 / +0.186 — OPPOSITE SIGN** | **MET in R0 and HY; NOT MET in MCE** |
| **P2** `AU_NFA_GDP` inside LR3's floor **in R0 at T=200**, settled | R0 −0.1200 → −0.0438 → **−0.0200** against tol **0.010**. Returning in all three regimes (MCE −0.167→−0.038, HY −0.111→−0.019) but **2× outside the floor and still moving**: `FAIL MOVING HDEP` | ⛔ **NOT MET** |
| **P3** `cum_B_ROW` demoted, swap count-neutral | executed. `eps_s`/R0 wall rows **23 before, 23 after** | **MET** |
| **P4/P5/P6** RER on the monetary arm, D2 FX cells, `fx_phase_pin` | **NOT MEASURED** — none is in a mini run (R71). `[unverified]` until the full battery | — |

## ⭐ What the row actually bought, stated against what it replaced

The LR3 NFA wall went from the **proxy** to the **stock**:

| | object | @Q200 | behaviour |
|---|---|---|---|
| before | `cum_B_ROW` (cumulated flow) | **+1.4527 %GDPq** | **parked** (+1.4549 @Q160) — a permanent shift |
| after | `AU_NFA_GDP` (the stock) | **−0.0200 %GDP** | **returning** (−0.1200 → −0.0438 → −0.0200) |

⭐ **This vindicates N2.1b's ruling directly.** The flow integral said "permanent NFA shift"; the properly discounted,
error-corrected stock says "returning". The proxy was wrong about the economics, which is precisely why N2.1b swapped
the object. Same wall count, ~70× closer to zero, and qualitatively different.

## Zero new failures; one healed

Diffed verdict-by-verdict against the pre-N2.1 4-arm run over rows present in both:

- **NEW failures: 0.**
- **HEALED: 1** — `LR3 / eps_s / MCE / AU_K`, **FAIL → PASS**.
- ⭐ `MCE / eps_pibar_perm / AU_Y_GAP` improved from `FAIL MOVING HDEP` (+0.0832) to **`MOVING HDEP`** (+0.0304) —
  it moved *into* its band. **This is the FIRST BARE `MOVING` VERDICT IN THE PROGRAMME**: a row inside its band at
  Q200 that would have scored **PASS** before R70, and fails only because `|x(200) − x(160)| = 0.074 > 0.050`. W0.1's
  settled clause has now changed a verdict for the first time, on exactly the case R70 was written for.

⚠ The −6 total wall rows against that baseline is **N2.1b's** disclosed 4→2 demotion, not N2.1's. N2.1's own swap is
count-neutral (23 = 23), verified directly.

## ⛔ Why P2's miss is NOT fixed by tuning

The cause is arithmetic, not specification: `au_theta_nfa = 0.025` is a 27-quarter nominal half-life (~39 measured,
the FEER feedback lengthening it). From the arm's peak, 200 quarters is not enough half-lives to clear a 0.010 floor.
**Raising `theta_nfa` to clear the wall would be tuning to the wall against production's own calibrated value** — the
charter forbids it ("never impose a stylised fact against a significant estimate"), and N2.2's kill clause names
exactly this shape ("a change that only passes by widening a floor"). So `AU_NFA_GDP` is filed as a **standing OPEN
LR3 row with a measured cause**, owned by **N2.2** (the slow-mode row) — which is the phase structure R68 built.

## ⛔ The MCE sign flip is a finding for N2.2, recorded not chased

On both supply arms `AU_NFA_GDP` is **negative in R0 and HY and positive in MCE** (−0.042/−0.086 vs **+0.180**). The
loop derived in §2 is a backward/demand-side one; the forward regime prices the FEER leg differently. This row does
not chase it — it is one more instance of the forward-regime divergence N2.2 owns.

## Status

Attempt **1 of 2** used for the build; **no kill fired**, so attempt 2 remains. The row is **not LANDED in the
ledger** — R71 forbids claiming what a mini run cannot see, and D3 sign, the HY baseline, `fx_phase_pin`/`fx_q1_pos_pin`
and W3 are all full-battery objects. Revert snapshot: `research/model_build/dd_twin_port/lean/snap_N2.1/` (financial.mod, financial.m,
lr_probe.m, consumption_joint.mod).
