# SCOPING — P72, the `s_bar` trade-price object (driver `NEXT_SESSION_dd_twin_TRADE_PRICE.md` §3.2)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->
<!-- twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 -->

**Verdict: the object is REAL, exactly identified, a PORT rather than a substitution, needs NO new
data — and it is a KNOWABLY WRONG-SIGNED HALF-PORT on four legs, so it does NOT land alone. Scoped,
measured, not run. No `DECISION_RULE_P72` is pre-registered.**

Reached under §3.2 after STEP 1's measurement (`FINDINGS_TRADE_PRICE.md`, token
`TRADE PRICE PROBE: MEASURED`).

## §1 §3.2's PRECONDITION, ANSWERED — one question CLEARS, one is DISSOLVED, one does NOT

§3.2 licenses a rule *"only if STEP 1 clears BOTH object questions"*.

| §3.1 question | answer |
|---|---|
| **(2) is a de-drifted domestic price buildable from `AU_PQ`?** | ⛔ **DOES NOT CLEAR.** Mechanically yes — `cumsum(100·Δlog AU_PQ − au_pi_ss)` mirrors `pQ_level_nm_cyc` (`au_pac.mod:2220`) in one line. But `AU_PQ` is **`au_cpi`** (`build_dbase.m:180`) and production's `pQ_level_nm` is a **non-mining VA deflator**, with the mismatch already disclosed at `build_dbase.m:57`. That is a **second** object substitution stacked on a disclosed one — the P69 class (§1.-166(10)) — and it stays `UP-pQ`'s named blocker. |
| **(3) is a foreign price in AUD reachable at all?** | ⭑ **THE QUESTION IS DISSOLVED, not answered.** Under `PPPANCHOR = 1` (the default, `au_pac.mod:38-39`) production's competitiveness object **error-corrects to `s_bar`**, so its long run needs no foreign price and no domestic deflator. **No new data. No DATA SCOPING task. P69's routing does not apply.** |
| **(1) what does the twin's price channel carry?** | measured; see `FINDINGS_TRADE_PRICE.md` §3-§4. |

⇒ **The precondition is NOT met for the full object**, and by §3.2's own instruction the session
**stops at the measurement**. What follows is why stopping is also the right call on the merits.

## §2 THE OBJECT, FOUND AND NAMED `[stated]`

```
au_pac.mod:2381   s_bar = -theta_rer_com*pcom_bar        theta_rer_com = 0.214  (:1297, LITERAL)
au_pac.mod:2374   pcom_bar = pcom_bar(-1) + eps_tot_perm
TWIN  :845        AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR      <-- the same object, exogenous
```

**The port is one line and one parameter**: `AU_S_BAR = −theta_rer_com·100·AU_PCOM_BAR = −21.4·AU_PCOM_BAR`
(the ×100 is the FRACTION→PERCENT bridge `financial.mod:143` already documents for the commodity gap),
entering `AU_X_O` at `gamma_x_w` and `AU_M_O` at `gamma_m_w·(1−beta0_pm)`. Production's own rationale
names the three destinations — *"the I(1) export/import LEVEL targets (`ln_x_eq`/`ln_m_*_eq`) +
`e_level` ONLY"* — and **the twin has none of the three.**

⭑ **§2(A) CHECK PERFORMED AND RECORDED — does a coefficient cancel a visible `/100`?** **No.**
`theta_rer_com`, `gamma_x`, `gamma_m_pne` and `beta0_pm` are all literals. Run because the driver
requires it either way, not because it fired.

⭑ **What makes this port unusually clean, and why it was still refused:** it imposes nothing against
an estimate, it needs no new series, it is **shock-scoped** (`AU_PCOM_BAR` moves on `eps_tot_perm`
alone, so every other certified shock is byte-identical), and its long-run size is confirmed by
production's own certificate to 0.33 %. **None of that is a licence to land it.**

## §3 ⛔ WHY IT CANNOT LAND ALONE — THE PRICE, ON THE RULED BAND AND THE CURRENT LEDGER

Best configuration measured (**CFG6**: `s_bar` in both trade targets, scaled by `(1−beta0_pm)` in the
import target only, `gamma_m_w` untouched):

| what it BUYS | what it COSTS |
|---|---|
| `eps_tot_perm`/exports `lr +0.369 → +0.0021` — **INSIDE** | `eps_tot_perm`/dwelling **flips to the wrong sign** (`UP-housing` licenses 23) → **NEW DEFECT** |
| `eps_tot_perm`/RER `lr −3.086 → −0.0019` — **INSIDE** (leg map permitting) | `eps_tot_perm`/cpi_inflation **flips** (`UP-pQ` licenses 23) → **NEW DEFECT** |
| `eps_tot_perm`/unemployment_gap: **tiers 1 AND 3 PAID**, `lr −0.0565` | `eps_tot_perm`/policy_rate_ann **flips** (`UP-policy` licenses 3) → **NEW DEFECT** |
| `eps_tot_perm`/unemployment_rate + /consumption: **tier 1 PAID** | `eps_tot_perm`/policy_rate_qtr **flips** → **NEW DEFECT** |
| `eps_tot_perm`/imports `lr −1.541 → −0.104`; /business investment `dq −38 → −4` | `eps_tot_perm`/gdp magnitude `lr −0.690 → −0.781` (phase `dq −57 → 0`) |

**TOTALGAP 99 → 101. `equivalence_pin.txt`'s DEFECT ratchet is at ZERO.**
⭑ **The decision is made by the ratchet, not by a judgement call**, which is what the ratchet is for.

## §4 THE CAUSE, MEASURED — AND IT IS §1.-77 IN ITS PUREST FORM

Production's permanent ToT shock has **two opposing channels**, a real-income/mining EXPANSION and a
Dutch-disease CONTRACTION, and its expansion dominates: GDP **+0.753**, CPI **+0.197**, policy rate
**+0.144**, all positive. **The twin has part of the expansion and none of the contraction.** Adding
the contraction alone tips the nominal block negative — a disinflation, an easing, and four flipped
signs. The residual sits where the ledger already says it does:

| component | CERT | CFG6 | short by | owner |
|---|---|---|---|---|
| business investment | +2.670 | +2.033 | **0.637** | `UP-ib_nm` / mining |
| dwelling | −0.477 | +0.046 | **0.523**, wrong sign | **P69** — blocked on the dwelling deflator |
| govt consumption | +0.767 | +0.365 | **0.402** | `UP-fiscal` |
| consumption | +0.274 | +0.100 | **0.174** | `UP-consumption-remainder` (P70) + `UP-belief` |

⭑ **This is §1.-167(5)'s P69 ruling generalised, and this time the wrong-signed consequence is
MEASURED rather than inferred from a coefficient ratio.** P69 was refused because `a_ih_pnew` is
4.0× `a_ih_ph` and enters with a minus, so a half-port would be *knowably* wrong-signed. Here four
legs are *measurably* wrong-signed. **The consistent ruling is the same one.**

## §5 ⚠ A CORRECTION MADE BEFORE PUBLICATION, NOT AFTER

Under **CFG3** (`s_bar` at the twin's uncorrected import coefficient) consumption lands at +0.253
against a certified +0.274 — a **0.021 pp** gap that P70's **+0.023 pp** would close entirely. That
reading would have **overturned §1.-168(7)'s scope-out of P70**, and it was drafted.

**It is withdrawn.** Under the faithful configuration CFG6 consumption is **+0.100** and P70 closes
**13 %**, not 100 %. The difference is that CFG3's consumption was bought by a **larger wrong-signed
policy easing** (−0.330 against CFG6's −0.058). ⭑ **A leg that improves because another leg went
wrong is not an improvement** — §1.-168(1)'s lesson applied to my own draft.
**§1.-168(7)'s P70 scope-out STANDS**, restated: 3.6 % of the shipped gap, 13 % of the CFG6 gap.

## §6 ⚖ WHAT IS ROUTED TO THE PRINCIPAL — three items, none taken

1. ⭑⭑⭑ **Does `s_bar` land as ONE BUNDLE with the ToT expansion side, or not at all?** The bundle's
   members are named and sized in §4. Two of them (P69's dwelling deflator, `UP-ib_nm`/mining) are
   already the principal's or blocked on data. **This is a multi-step commitment, not a step**, and
   `DECISION_RULE_P72` is deliberately not written against it.
2. **Does the RER leg map become `AU_S_GAP + AU_S_BAR`?** The certified column IS `100·s_gap + s_bar`
   (`make_shock_csvs.m:128`), so today's map is one term short **of the column's own definition** —
   but changing a scored leg's twin-side object is *"changing what a tier SCORES on"* and is outside
   standing authority. ⚠ Note it is separable: the reporting fix alone takes `eps_tot_perm`/RER from
   `lr −3.086` to inside the band **without touching the model**, at the cost of reporting an object
   the twin does not carry — which is why it is routed rather than taken.
3. ⛔⭑⭑⭑ **§1.-168(5)'s routing of `eps_tot_perm`/unemployment is INCOMPLETE, measured.** It routed
   both INVERTED unemployment legs to the aggregate-for-non-mining substitution (`UP-yhat_nm` /
   `PD-1`) and to the principal, on the reading that *"a magnitude bound does not bound a sign"*.
   **Restoring `s_bar` — a fourth difference that entry did not name — flips both legs to
   production's sign and puts `unemployment_gap` INSIDE the 7 % magnitude band.** §1.-168 did not
   over-claim (its §7.4 said which difference dominates was unsettled), but its **routing** rested on
   an incomplete list and the record should say so. **Whether the ledger needs a sign-consequence
   class remains the principal's; whether these two legs belong to it no longer looks settled.**

## §7 ⚠ WHAT IS *NOT* CLAIMED
- That the `eps_tot_perm` trade legs are unpayable — only that **this object does not pay them alone**.
- That the four flipped signs would survive the bundle. **Not measured**; only `eps_tot_perm` moves.
- That `s_bar` explains any leg on any other shock. It is **byte-identical** to SHIPPED everywhere
  else, including on `eps_pibar_au`/exports — the driver's own headline leg, which §3.1(1) predicted
  and which is **REFUTED**: that leg is the `pQ_level_nm_cyc` half, i.e. `UP-pQ`'s blocker.
- Which of the twin's three unported `s_gap` legs carries the `eps_i` / `eps_pibar_au` RER deficiency
  (`FINDINGS_TRADE_PRICE.md` §6). **Unsettled and not asserted.**

## §8 THE IMPLEMENTATION NOTE A LATER RULE WILL NEED
⚠ `shock_base_of.m`'s `lr_AU_WDR_L` case (the `eps_wdr` normalisation base) **nets
`pval('gamma_x_w')*dSG` out of `AU_X_O`**. If `AU_S_BAR` ever enters `AU_X_O`, that base is
contaminated on `eps_wdr` unless the new term is netted there too. Found by reading, not by a
failure; recorded so the next rule does not rediscover it as a bug.
