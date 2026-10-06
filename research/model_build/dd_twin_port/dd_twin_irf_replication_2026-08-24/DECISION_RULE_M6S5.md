# DECISION RULE — M6 STAGE 5: THE FOREIGN BLOCK, AND THE LEDGER ROW IT EXISTS TO PAY

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): 495911a6b44d | repo-head: be22c2a9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

Pre-registered under `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md` §3.3 and P3.a, **before any
edit**. Follows §1.-193 (`be22c2a9`). Production READ-ONLY. Gates **G1–G14 at their defaults**.

---

## §1 ⭑⭑⭑ WHY THIS STAGE, AND WHAT IT PAYS

`dd_twin/aux/equivalence_ledger.txt:65` carries **`UP-financial-null | PORT | 123 legs`** with the
ground *"the whole shock is a NULL PORT until the UIP foreign leg ports (ex PD-8)"*. Row
`UP-financial` (23 legs) names the remaining items individually, and **(c) is the foreign block**:
`pibar_us`, `ibar_us`, `ustp_gap`, `pi_us`, `cp_gap`.

**The foreign block is seven self-contained equations and every one is portable today** `[stated]`:

| production | law | what it needs |
|---|---|---|
| `:2338` `pibar_us` | AR(0.93) toward `pi_ss_us` | nothing |
| `:2329` `ibar` | AR(0.985) toward `i_ss` | nothing |
| `:3336` `ibar_us` | AR(0.985) toward `i_ss_us` | nothing |
| `:3342` `ustp_gap` | AR(0.9) on `eps_ustp` | nothing |
| `:2326` `pi_us_gap` | `lambda_pi_us*lag + kappa_pi_us*yhat_us(-1)` | `AU_YHAT_US` ✅ |
| `:2271` `pi_us` | `pi_us_gap + pibar_us` | the two above |
| `:3339` `i_us` | `ibar_us + alpha_i_us*pi_us_gap(-1) + beta_i_us*yhat_us(-1)` | the above |

⛔⛔ **BUT PORTING THEM ALONE BUYS NOTHING, AND THE SCOPE RULE SAYS SO.** Reader closure `[stated]`:
`ibar` → `i_au` (blocked); `i_us` → `pv_i_uip` (a belief-VAR literal the twin does not carry);
`ustp_gap` → `tp` (blocked by a **closed ruling**, §3); `pibar_us` → `pcm_f_level` (spine-tainted).
**Their ONLY live twin reader is `AU_S_GAP`, and only through the two `s_gap` legs the twin does not
yet carry.** ⇒ **THE FOREIGN BLOCK AND THE TWO `s_gap` LEGS ARE ONE STEP.** Neither is worth landing
without the other — the M5 STEP B+C precedent, for the same reason: no smaller unit closes.

---

## §2 ⭑ THE TWO LEGS, AND WHY P65's REFUSAL DOES NOT BIND THE FIRST ONE

Production's FX equation (`au_pac.mod:2877`), and the twin carries three of its five legs:

    s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap - pi_us_gap)
          - beta_s_tot*pcom_gap
          - alpha_s_rlong*( ((i_10y_eh(-1) - cp_gap(-1) - i_ss - tp_ss) - (pi_c(-1) - pi_ss_au))
                          - ((ibar_us(-1) - i_ss_us + ustp_gap(-1)) - (pi_us(-1) - pi_ss_us)) )
          - (1 - rho_s)*alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1)) + eps_s

**`financial.mod`'s own header states the refusal being revisited:** *"`alpha_s_rlong` 0.02 → ⛔ NOT
PORTED (S-3) … P65 pass 2 PRICED the error — imposing it on the AU half alone drove the free
contemporaneous rate coefficient to −2.74 at t = −3.34, i.e. **the data rejects the imposition**."*

### 2.1 ⭐ `alpha_s_pi` — the refusal never applied to it, and now the differential is EXACT

`alpha_s_pi*(pi_au_gap - pi_us_gap)`, `alpha_s_pi = 0.01` `[stated]`. `pi_au_gap = pi_au - pibar_au`
(`:2265`) and the twin's `AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR` is that shape term for term.
Once `pi_us_gap` lands, **BOTH HALVES OF THE DIFFERENTIAL ARE PRODUCTION'S OWN OBJECTS** — no
substitution anywhere in the leg. ⭑ **This is a clean port, not an imposition on half a
differential, and P65's measurement was about the other leg.** Both terms PERCENT; no bridge.

### 2.2 ⚠⚠ `alpha_s_rlong` — HALF-REFUTED BEFORE I ACT ON IT, AND I SAY SO NOW

I expected the foreign block to unblock this leg. **It does not, and checking before acting is why
that is in the rule rather than in the findings.** The US half becomes **exact**
(`ibar_us`, `ustp_gap`, `pi_us` all land here). **The AU half does not:**

* `i_10y_eh` (`:2833`) — ⛔ **A CLOSED RULING.** R-B3 (§1.-89) and the RB3A probe **KILLED at K6**
  (§1.-101): the model-consistent EH long rate *was built*, anticipated correctly, and failed LEG C
  at 1.510e-03; **option (b) — the perceived-AR sum — is the recorded PERMANENT stance, not an
  interim.** ⛔ Porting `i_10y_eh` re-opens it, and §7 forbids that.
* `cp_gap` (`:3459`) — the sovereign premium, driven by `w_G`/`b_G`: **STAGE 7**.
* `pi_c` — **spine-blocked** (§1.-193).

⇒ The AU half can only be written as `AU_I10Y_GAP - AU_PI_GAP`, i.e. **`i_10y_eh - i_ss - tp_ss`
substituted by the twin's long-rate gap, `cp_gap` omitted, and `pi_c - pi_ss_au` substituted by the
CPI inflation gap.** ⭑ **That is still an imposition against a rejected estimate — on a DIFFERENT
regressor.** P65's `t = −3.34` was measured on the AU half **alone**; a genuine differential with an
exact US half is not the same regressor and that statistic does not bound it.

⇒ ⭑ **`alpha_s_rlong` IS RE-TESTED, NOT ASSUMED EITHER WAY, and the test is pre-registered in §4.**
⛔ **It is NOT landed in this step.** The refusal stands until the measurement says otherwise, and
landing it would confound the foreign block's own effect.

---

## §3 ⛔ WHAT STAGE 5 DOES NOT TOUCH, EACH WITH ITS REASON

| rows | reason |
|---|---|
| `tp`, `pv_i`, `i_10y_eh` | ⛔ **CLOSED RULING** §1.-89 / §1.-101, R-B3 option (b) is permanent. Not re-litigated |
| `e_level`, `de_level`, `pcm_aud_level`, `p_oil_aud_level`, `p_fuel_aud_level` | ⛔ **spine-tainted** (§1.-193): `e_level` error-corrects to `pQ_level_nm_cyc` at `lambda_ppp = 0.0937` |
| `i_au`, `lev_nfc_gap`, `s_COE`, `s_LB_firms`, `s_BBB`, `i_COE`, `i_LB_firms`, `i_BBB`, `wacc` | the credit chain is internally closed but its only external reader is `uc_k` (**STAGE 7**), and `i_COE`/`i_LB_firms`/`i_BBB` read `i_10y` — a **LEVEL** where the twin has only a gap. **Inert twice over** |
| `i_lh` | every reader is STAGE 7 |
| `p_oil_usd_level`, `p_fuel_usd_level`, `pcm_f_level`, `cn_gap` | portable, but each one's only reader is spine-tainted ⇒ **RE-SEQUENCED** with the spine, the `s_COE` treatment |
| `s_bar` | ⭑ **HELD FOR ITS OWN STEP (S5.2).** §1.-169 measured it takes `eps_tot_perm`/RER from lr −3.086 to **−0.0019, INSIDE** — and that it moves `TOTALGAP` the wrong way. Landing it here would **confound** the foreign block's effect with it |
| `rw_gap` | ⭑ **ADJUDICATED, not ported** — see §5 |

---

## §4 ⚖ PREDICTIONS

**P1** The seven foreign equations land with every constant at |diff| `0.000e+00` from
`model_object.json`. ⚠ **`kappa_pi_us` and `beta_i_us` take a VISIBLE `/100`**: they multiply
`yhat_us`, which is production's **FRACTION** state, and `AU_YHAT_US` is the twin's **PERCENT** copy
— the belief core's own comment says so. **A leg without that bridge is a 100× error.**

**P2 ⭑ THE INFORMATIVE ONE.** With `alpha_s_pi` live, `AU_S_GAP` gains a leg it never had.
**Predict: the `real_exchange_rate_pct` legs MOVE on at least 4 of the 8 shocks, and the FX
sign/phase gate legs (`fx_ok`) all still PASS.** ⛔ `fx_ok` is a **gate wall**, not a comparator —
`s_gap < 0` on a monetary tightening in all three regimes. A break there is **KILL-1**.

**P3** `alpha_s_pi = 0.01` is small against `au_s_uip = 0.34` and `au_s_tot = 3`, so the FX response
changes by **less than 10 %** on the monetary shock. *A larger move means the leg is wired wrong,
not that the port is powerful.*

**P4** Check B **unchanged** (98.4 / 98.3, sign 32-32): this is the LIVE layer, and none of the seven
new states is a companion member.

**P5** COVERAGE **57 → 64** (+7). `UNADJUDICATED` falls by 8 (the seven plus `rw_gap`'s SUBST).

**P6** ⚠ **`endo` is NOT predicted.** Trap 12.

---

## §5 ⭑ ONE FREE ADJUDICATION, VERIFIED BEFORE CLAIMING IT

`rw_gap` (`:3192`) `= pi_w - piQ_dom - dln_prod`, and `ln_rw_level = ln_rw_level(-1) + rw_gap`
(`:3195`). The twin carries `AU_RW_L = log(AU_W) - log(AU_PQ) - AU_PROD_TR - au_wage_tar_const`
(`wages.mod`), whose difference is **wage inflation less CPI inflation less trend-productivity
growth** — production's shape with `piQ_dom` substituted by the CPI and `dln_prod` by
`diff(AU_PROD_TR)`. ⇒ **`SUBST` against `AU_RW_L`**, not `PORT`: two of its three terms are
substituted objects. ⛔ **NOT `DDFORM`** — DDFORM requires the twin to reproduce the QUANTITY, and
with two substituted terms it does not.

---

## §6 ⛔ KILL CLAUSES
* **KILL-1** the `fx_ok` sign/phase legs break, or any `pilot_gate` wall, BK or PF failure
  ⇒ revert the `alpha_s_pi` leg **within the stage**, keep the seven foreign equations (they are
  inert without it), and record the refusal with its number.
* **KILL-2** P1's bridge check fails — a foreign constant lands without its `/100` and the
  `pi_us_gap` response to `AU_YHAT_US` comes out ~100× production's. **Asserted on data, before the
  model runs.**
* ⛔ **NOT kills:** a worse leg, a sign flip on a non-gate leg, `TOTALGAP` rising. G6/G7.

## §7 ⭑ THE CONTROL, AND IT MUST FAIL
> **C1 — THE FOREIGN BLOCK IS INERT WITHOUT THE `alpha_s_pi` LEG, AND THAT IS MEASURED, NOT ASSUMED.**
> Build **twice**: once with the seven equations and `alpha_s_pi = 0`, once at production's `0.01`.
> **The first MUST leave all 136 legs IDENTICAL** — if it does not, something reads the new states
> that should not, and §1's whole justification for landing them together is wrong. **The second
> MUST move the RER legs.** ⭑ One construction, opposite outcomes on the two arms: the STAGE-4
> control-C1 shape, applied to a channel instead of to a grep.

## §8 ORDER
Snapshot legs → `financial.mod`/`financial.m` (7 equations + the leg) → **arm A (`alpha_s_pi = 0`)
full battery** → `diff_legs.py` (must be IDENTICAL) → **arm B (0.01)** full battery → `diff_legs.py`
(must move) → adjudicate → guards → `FINDINGS_M6_STAGE5.md` → ledger. Tree left dirty.
