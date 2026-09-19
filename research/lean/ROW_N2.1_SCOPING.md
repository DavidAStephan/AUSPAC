# ROW N2.1 — SCOPING: what the mandated reading and the reference graph say BEFORE an attempt is spent
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8b761e73 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod, REGIME=0) — the form CLAUDE.md's investigation
     protocol item 5 asks for. THIS DOCUMENT'S CLAIMS ARE AGAINST THE dd-form TWIN:
     dd_twin/model/consumption_joint.mod 92d3165b07fa. Both are recorded so neither is mistaken for the other. -->

<!-- workflow §3 Phase N2 row N2.1. TWO ATTEMPTS ONLY — this document is spent on neither.
     model of record: consumption_joint.mod 92d3165b07fa. No model change. MATLAB-free. -->

## 1. The two fences, both checked against the object rather than the topic

**(a) `kappa_nfa = 0` is a CLOSED item in CLAUDE.md's hard rules.** The licence is real, and I verified it rather
than taking the workflow's word: charter **§11 item 4** (the workflow's "§11.4" — an item, not a section, which is
why my first grep for a §11.4 heading found nothing) says verbatim:

> ⚠ `kappa_nfa = 0` cannot survive LR3 as it stands: the NFA block needs a live loading.

and §11's rule for the numerical closed items is that they are *"re-derived under the new specification and the old
ruling is **cited, not re-litigated**"*. So N2.1 does not reopen the production ruling; it re-derives a parameter
under a specification production does not have. ✅ Licence confirmed.

**(b) 3.7's "R32's ONE ATTEMPT IS SPENT" park is scoped to PHASE 3, not to the object** (§1.-396, verbatim:
"PHASE 3 RE-PARKS and 3.2c IS NOT BUILT"). And 3.7 was a **different object**: it ported production's `nfa_gdp`
*reporting* block plus a FEER leg onto the twin's existing `AU_NFA_BAR`, and left `kappa_nfa` untouched. N2.1 builds
an accumulating **stock**. ✅ No fence.

## 2. Two of the three things that killed attempt 3 are already gone

Row 8.1 attempt 3 (`L70A`, §1.-414) met **P1, P2, P3, P4 and P6** — the port itself worked. It died on:

| what killed it | status today |
|---|---|
| clause 3′: two `eps_pQ_nm/RER` sign flips, **all four numbers below 0.01 %** — a knife-edge between rounding errors. Filed as row 11.8 rather than self-granted | ✅ **row 11.8 LANDED** (`L77I`, §1.-423): clause 3′ got the negligibility rule `clause3_scan.py` had carried since KE2 |
| P5: row 8.1 **had no class exit to meet** — `class_bands.txt` carries no `eps_ustar`, no `eps_pop_bar`, and none of `eps_wdr`'s banded legs is the RER. Filed as row 11.9 | ✅ **row 11.9 RULED** (§1.-423) |
| the `fx_phase_pin` sat at **exactly 0.000000** on a model that had no FEER leg, so adding one necessarily breached it | ⚠ **still true** — this is N2.1's `fx_phase_pin` kill clause, and it is stale *by construction*. Needs the R25 licence or a disclosure, pre-registered |

## 3. ⭐⭐ THE STRUCTURAL FINDING — and I had to correct myself twice getting to it

The charter's LR3 rationale (`prompt.md:182-184`) is explicit about the mechanism:

> A temporary shock changes the current account for a while; unless something brings NFA back (**an RER response to
> the NFA gap**, a consumption response to net foreign income), NFA/GDP shifts permanently

**That story runs through the trade balance. The twin's current account has no trade term.** Measured:

```
AU_B_ROW = -(AU_B_N + AU_B_H + AU_B_G + AU_B_F)                         (:2631)
AU_B_F   = -au_w_ib*(dln AU_IB - g) - AU_TAU_F_GAP + au_w_F_ss*AU_I_F_GAP/100      (:2598)
AU_B_G   = ... fiscal gaps ...                                                      (:2601)
AU_B_H   = au_w_c*(AU_Y_GAP - (AU_DLN_C - g)) - au_w_ih*(dln AU_IH - g) + ...       (:2604)
AU_B_N   = au_w_N_ss*AU_I_N_GAP/100                                                 (:2607)
```

⛔ **No export or import term appears anywhere in the sectoral-balance block.** Nor does the export target reach it:
`AU_X_O → AU_B_ROW` is **NOT REACHED**, and neither `AU_S_GAP` nor `AU_S_BAR` reaches `AU_X` or `AU_M`.

⚠ **My first two readings of this were wrong and I am recording both, because the correction is the content.**
(i) I first called it "`AU_S_BAR` cannot reach trade at all" — too strong: it *does* reach the export **target**
`AU_X_O` (`AU_S_BAR → AU_E_L → AU_PCM_AUD_L → AU_RER_PQ_GAP → AU_X_O`), which is how a PAC model transmits.
(ii) I then called the missing trade→CA link a broken channel. **It is not broken — it is a different, legitimate
representation.** `AU_B_ROW` is the current account on the **saving–investment side** (S − I ≡ CA), not the trade
side. Both are the same object by accounting identity.

**What genuinely follows, and it is still decisive for the design:** the RER reaches the current account **only**
through domestic demand and interest gaps —

```
AU_S_GAP -> AU_X_RES_USE -> AU_Q_NM_DEM_L -> AU_YHAT_NM_DEM -> ... -> AU_DLN_C -> AU_B_H -> AU_B_ROW
AU_S_BAR -> AU_E_L -> AU_P_FUEL_AUD_L -> AU_PI_M_E -> AU_PI_M -> AU_PV_I -> AU_I10Y_GAP -> AU_I_*_GAP -> AU_B_* -> AU_B_ROW
```

— so **the sign and strength of the `AU_S_BAR → AU_B_ROW` loop cannot be asserted from the textbook argument.** An
appreciation that cools demand raises household saving, which moves `AU_B_ROW` the *opposite* way from the
trade-balance story. Whether `au_kappa_nfa > 0` stabilises or **destabilises** the stock is an empirical question
about this model's reduced-form gap equations.

## 4. ⛔ Why I am NOT building yet — and what I recommend instead

N2.1 has **two attempts**. Its predecessor spent three. Setting the sign of `au_kappa_nfa` from a textbook argument
that this model's accounting does not implement is how a fourth gets spent.

**Recommended: one MATLAB-free-to-cheap DIAGNOSTIC first, spending neither attempt.** Build `AU_NFA` as a pure
**reporting** accumulator — `AU_NFA = AU_NFA(-1)·(1+(au_i_ss+au_tp_ss)/100)/(1+(AU_G_QNM+au_pi_ss)/100) + AU_B_ROW`,
read by nothing, `au_kappa_nfa` absent — and measure two things on a scratch clone with the mini battery:

1. **Is the stock a unit root?** `(1+1.3491/100)/(1+(0.75+0.625)/100) = 0.99974` per quarter — a half-life of ~2700
   quarters, i.e. numerically a unit root. If so, **no LR3 pass is possible without a live stabiliser**, which is
   the charter's point, quantified.
2. **What is the SIGN of `∂AU_B_ROW/∂AU_S_BAR`?** Perturb `AU_S_BAR` by a known amount on a scratch clone and read
   `AU_B_ROW`'s response. That fixes `au_kappa_nfa`'s sign from the model rather than from the textbook.

Only then is the attempt spent, with the sign pre-registered from a measurement and the ~24-arm reach list written
against a loop whose direction is known.

## 5. What this note does not decide

- Whether the answer is instead to **give `AU_B_ROW` a trade term** — note Phase F row **F.2** lists `tb_gap`,
  `ca_gap`, `inc_out_gap` as *"delivered by N2.1"*, which reads as though the workflow expects exactly that. If the
  trade balance enters the current account explicitly, the charter's mechanism exists and the sign follows from
  theory. **That is a materially larger row than the one N2.1 describes** and is a principal question.
- The `fx_phase_pin` disclosure (§2, row 3): stale at 0.000000 by construction on a model with no FEER leg.

---

# ⭐⭐⭐ THE MEASURE STEP ANSWERED ITSELF BY READING, AND IT RETIRES BOTH BLOCKERS

Instructed to **measure first, then widen**. The measurement turned out to be unnecessary — not because it was
skipped, but because reading production's form and the **already-built 8.1 artefact** showed the design does not
contain the object I was worried about. Recorded in full because a planned measurement that becomes moot is a
finding, not an omission.

## What production actually does (`au_pac.mod:2934-2945`)

```
tb_gap      = 100*(-w_x*x_gap + w_m*(w_m_ne*m_ne_gap + w_m_e*m_e_gap)) + w_x_res*w_x*pcom_gap
inc_out_gap = phi_fo*w_qn_m*(pcom_level + 100*q_m_gap) - chi_nfa_i*((i_ss+tp_ss)/100)*nfa_gdp(-1)
nfa_gdp     = nfa_gdp(-1) - theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) + tb_gap - inc_out_gap + nfa_reval*(100*(s_gap-s_gap(-1)))
ca_gap      = tb_gap - inc_out_gap
```

**Production does not accumulate `b_row` at all.** It builds the trade balance explicitly and accumulates
`tb_gap − inc_out_gap`. And its own comment names the stationarity mechanism: *"−theta_nfa·(nfa_gdp(-1)−ss)
stock-EC → NIIP/GDP mean-reverts (stationary)"*.

## The 8.1 port already built exactly this, in twin naming (`snap_8.1_L70A/consumption_joint.mod`)

```
AU_TB_GAP      = 100*((-au_w_x)*AU_X_GAP + au_w_m*(AU_M_O - log(AU_M))) + (AU_PCOM_L-AU_PCOM_BAR)*100*au_w_x*au_w_x_res + res_AU_TB_GAP
AU_INC_OUT_GAP = au_phi_fo*au_wqn_m*(100*(AU_PCOM_L-au_pcom_norm) + 100*AU_QM_GAP) - AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100 + res_AU_INC_OUT_GAP
AU_NFA_GDP     = AU_TB_GAP + AU_NFA_GDP(-1) - AU_NFA_GDP(-1)*au_theta_nfa - AU_INC_OUT_GAP + au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1)) + res_AU_NFA_GDP
AU_S_GAP       = ... - au_s_nfa*100*AU_NFA_GDP(-1) + au_s_nfa*100*AU_NFA_BAR(-1) + res_AU_S_GAP
```

The import leg uses the twin's **one aggregate** gap `AU_M_O − log(AU_M)` (`au_w_m_ne + au_w_m_e = 1`), which is why
`AU_M_NE_GAP`/`AU_M_E_GAP` being absent does not block it. `AU_NFA_BAR` becomes **the target**, answering the
workflow's "retired or made the target".

## ⇒ THE WORKFLOW's N2.1 SPEC IS WRONG IN THREE PLACES, AND BOTH MY BLOCKERS DISSOLVE

| workflow §3 N2.1 says | production and the built port say |
|---|---|
| `AU_NFA` accumulates **`AU_B_ROW`** | accumulate **`AU_TB_GAP − AU_INC_OUT_GAP`**; `AU_B_ROW` is not used at all |
| stationarity from **`au_kappa_nfa > 0`** on `AU_S_BAR` | stationarity from the **`theta_nfa` stock-EC** (`au_theta_nfa = 0.025` already in the twin, half-life ≈ 27 q) |
| the RER leg loads on **`AU_S_BAR`** | the FEER leg loads on **`AU_S_GAP`**, via `au_s_nfa` |

1. ⛔ **`kappa_nfa = 0` NEVER NEEDS REOPENING.** The CLAUDE.md closed item stands untouched. Verifying the charter
   §11 item 4 licence was still right — but the licence is **not needed**, which is a better outcome than using it.
2. ⛔ **My `∂AU_B_ROW/∂AU_S_BAR` sign worry is MOOT** — `AU_B_ROW` is not in the design. The probe I recommended
   would have measured a loop the row does not use. Stated plainly: **the measurement I proposed was unnecessary,
   and reading the artefact is what showed it.**
3. The unit-root worry is also moot: `theta_nfa = 0.025` gives a half-life of ~27 quarters, comfortably inside
   T = 200. The `0.99974` factor I computed applies to the workflow's `AU_B_ROW` form, which is not the form.

## ⚠ WHAT DOES NOT CARRY: the 8.1 apply script CANNOT BE REPLAYED

`AU_S_GAP` — the FEER leg's host — **has changed since 8.1**:

```
8.1   : ... - AU_I10Y_GAP*au_s_uip     - au_s_tot*(...) ...
today : ... - au_s_uip*100*AU_PV_I_UIP - au_s_tot*(...) ...
```

The UIP term moved from the realised 10-y gap to the forward PV object. 8.1's anchor will not match, and a script
that *did* match would be wrong about the specification. The port is **re-derived against today's equations**, not
replayed. `au_nfa_reval` and `au_s_nfa` are also absent from today's parameter set and must be re-declared.

## The widened N2.1, as it will actually be built

Four new endogenous (`AU_TB_GAP`, `AU_INC_OUT_GAP`, `AU_NFA_GDP`, `AU_CA_GAP`), three residual varexo, two
parameters (`au_nfa_reval`, `au_s_nfa`), and one term added to today's `AU_S_GAP`. `AU_NFA_BAR` becomes the target.
⭐ This also **delivers Phase F row F.2** (`tb_gap`, `ca_gap`, `nfa_gdp`, `inc_out_gap`), exactly as the workflow's
F.2 line predicted — which is corroboration that the widened form is the intended one.
