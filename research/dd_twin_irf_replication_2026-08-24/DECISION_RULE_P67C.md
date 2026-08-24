# DECISION RULE P67C — the user-cost bridge divides by **100** where production divides by **`uc_k_ss`**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: d62d3438fb2543d6c96641193643d1b24b9fa592 (P67B tree) | repo-head: 03ec7b67 | flags: REGIME=0 | written: 2026-08-25, BEFORE any P67C edit or run -->

**PRE-REGISTERED. Driver `NEXT_SESSION_dd_twin_IRF_FINISH.md` §3 STEP 1.** Protocol R3 §2:
object derived from the compiled model, predictions, falsification clause, kill clauses K1/K2/K4/K6.

---

## §1 THE DRIVER'S HYPOTHESIS IS WRONG, AND THE MEASUREMENT SAYS SO

The driver, §1.-158(4) and §1.-162 all attribute P67B's residual **28× magnitude shortfall** on
`eps_pibar_au`/`business_investment_pct` to production's `uc_k` being a **full Jorgenson WACC**
(corporate spreads, the smoothed `cg_k`, `rp_k`, `alpha_CIT*tau_CIT_gap`) where the twin has a real
10y gap plus P67B's Fisher term. **That cannot be the cause, and the reason is arithmetic, not
opinion:** the anchor enters `uc_k` (`au_pac.mod:2772`) **exactly once, with coefficient −1**.
Spreads, `cg_k`, `rp_k` and the CIT term are *additional drivers*; none of them multiplies the
anchor's own coefficient. Adding them cannot scale the anchor leg by 28×. `[stated]`

## §2 THE OBJECT, READ OFF BOTH SIDES (the §2 rule of the driver)

**PRODUCTION** — three lines, and the third is the one every prior rule dropped:

```
au_pac.mod:2772   uc_k     = (wacc − pibar_au) + 100*delta_k − (1−delta_k)*cg_k + …     [%/q]
au_pac.mod:2783   uc_k_gap = uc_k − uc_k_ss                                             [%/q]
au_pac.mod:2153   rKB_hat  = rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100)      [FRACTION, :287]
au_pac.mod:4004   a_rKB_uc = 100*(1 − rho_rKB_aux)/uc_k_ss   = 33.8735   (DERIVED)
```

The `100` in `a_rKB_uc`'s numerator **cancels the visible `/100`**, so the long-run gain is

> **`rKB_hat` = `uc_k_gap` / `uc_k_ss` = `uc_k_gap` / 2.4739  →  0.40422 per %/q.**

`rKB_hat` is a **proportional** user-cost gap, i.e. `d ln(uc_k)`. That is the only object a
dimensionless CES elasticity may multiply, and production multiplies it by exactly two such
elasticities: `sigma_nm` = 0.5366 in `ib_hat` (`:2147`) and `theta_kq` = 0.8255 in the Tobin-q
accelerator (`:2231`). Neither carries a `/100`. `[stated]`

**THE TWIN** — `AU_RKB_GAP` is **PERCENT PER QUARTER** (`data/build_dbase.m:29,145`: the real 10y
rate, demeaned), i.e. it is the analogue of production's **`uc_k_gap`**, not of `rKB_hat`. But both
CES sites bridge it with `/100`:

```
blocks/business_inv.mod:103  sigma_nm_w  = −0.005366           ( = −sigma_nm/100 )
blocks/business_inv.mod:148  AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP
blocks/business_inv.mod:220  AU_Q_GAP = AU_ELS_L − au_theta_kq*AU_RKB_GAP/100 − log(AU_KB) − …
blocks/business_inv.m:32     q_raw    = … − theta_kq*dbase.AU_RKB_GAP/100 − …     (the SAME bridge, on the dbase)
```

⭑ **THE DEFECT, NAMED:** `uc_k_gap/100` is not `d ln(uc_k)`. A percentage-point deviation of a rate
is a proportional deviation only when divided by that rate's own steady state — here **2.4739 %/q**,
not 100. The twin's bridge understates every CES user-cost loading by **`100/uc_k_ss` = 40.42×**.

⚠ **THE CLAIM THAT HID IT, IN THREE PLACES, ALL FALSIFIED HERE.**
`build_dbase.m:32` — *"the analogue of production's rKB_hat, which sigma_nm = 0.5366 loads"*;
`business_inv.m:102` — *"AU_RKB_GAP/100 stands for rKB_hat (the block's own bridge, sigma_nm_w)"*;
and **`PROBE_P67A.md` §3 itself**, which quotes `rKB_hat = uc_k_gap/100 (:2149)` — **dropping
`a_rKB_uc` from the line it was quoting.** ⭑⭑⭑ **This is the FOURTH model-state claim of §1.-158's
class**, after ledger C-3, `pv_i_uip`, and `b_pibar_au` — and Check R could not catch it, because
every name in it EXISTS; only the *object* is wrong. Check R's stated limit, live.

⚠ **WHY THE `/100` BRIDGES ELSEWHERE ARE CORRECT AND MUST NOT MOVE.** `a_c_i` (`:2140`) and
`a_ih_i` (`:2192`) multiply `(i_gap(-1)/100)` — **production writes that `/100` itself**, so the
twin's `a_c_i`/`a_ih_uc_w` ports copy a visible bridge and are faithful. The user-cost sites are the
only ones where production's bridge is *hidden inside a derived coefficient*. `[stated]`

## §3 THE MEASUREMENT AGREES, AND DISCRIMINATES

| | source | value |
|---|---|---|
| production LR `d(ib target)/d(pibar_au)` | `(−1)·(1/uc_k_ss)·(−sigma_nm)` | **+0.21690** |
| twin LR, as shipped | `(−au_rkb_fisher/(1−au_rkb_ar_L1))·sigma_nm_w` | **+0.006949** |
| **analytic ratio** | | **31.2×** |
| **measured IRF ratio** | `equivalence_legs.csv` 5.122021/0.184294 | **27.8×** |

⭑ The analytic ratio was derived from the equations *before* the measured ratio was looked up, and
they agree to 12%. **The residual 1.295× is itself predicted**: production's Fisher coefficient sits
in a **static identity** (LR gain exactly 1), while P67B put `au_rkb_fisher = 1` inside an **AR(1)**
with `au_rkb_ar_L1 = 0.2278`, giving LR gain `1/(1−0.2278) = 1.295`. That is a *separate* defect and
is **deliberately NOT fixed in this step**, so the prediction below is a sharp test. `[stated]`

**AND IT EXPLAINS THE WHOLE PATTERN, not just one leg.** From `equivalence_legs.csv`:

- `eps_pibar_au`/`business_investment_pct` **27.8× short** — the anchor moves the user cost and
  almost nothing else, so this shock **isolates** the CES channel. ⭐ the clean read.
- `eps_i`/`business_investment_pct` **6.6× short** (−2.157 vs −0.325) — the user cost *and* the
  accelerator both fire; `rkb_channel_probe_report.txt` §6 measures the rate channel at **13.6%** of
  the twin's response and the accelerator at **87.0%**, so only ~1/7 of this leg is mis-scaled.
- `eps_c` (+0.615 vs +0.814), `eps_ustar` (+1.226 vs +1.756), `eps_pop_bar` (+1.140 vs +1.673) —
  **pure accelerator, twin if anything HOT.** A globally-broken bridge would have shrunk these too.
  It did not, which is what makes the diagnosis a *channel* result rather than a scale error.

This is §1.-79's **D2 weak-rate-channel debt** with its cause finally named. `[stated]`

## §4 THE CHANGE — the bridge only; no coefficient is invented

Replace the `/100` bridge with `/uc_k_ss` at the **two CES sites, and only those**:

1. `sigma_nm_w` = `−sigma_nm/uc_k_ss` = **−0.216903781** (was −0.005366), set in `business_inv.m`
   from `model_object.json` via `pprod`, **never typed** (the P62 pattern).
2. `AU_Q_GAP`: `au_theta_kq*AU_RKB_GAP/au_uc_k_ss`, new parameter `au_uc_k_ss` = `pprod('uc_k_ss')`.
   ⚠ **The same bridge is built TWICE** — `business_inv.mod:220` and `business_inv.m:32`'s `q_raw`
   on the dbase. **Both change together** or the launch constant and `au_binv_kacc` decouple
   (driver §6's `AU_YSTAR_L` dual-build trap, this block's instance).

Nothing else moves. `au_pq_uck_sr` = `gamma_uck_nm/100` is **CORRECT and untouched**: production's
price equation (`:2211`) multiplies `dln_uc_k` = `uc_k − uc_k(-1)` in **%/q with no normalisation**,
and the twin's `/100` there bridges its own **fraction-class** `diff(log(AU_PQ))` LHS. `[stated]`

⭑ **Design II keeps the belief layer valid.** `sigma_nm_w` is the composite target's **member
weight** and appears twice by construction — in `AU_IB_NM_TARGET` and as the host's PAC weight on
`pe_rkb` (`consumption_joint.mod:906`). The frozen h-vector is minted in the member's **own units**
(`AU_RKB_GAP`), so changing the *weight* needs **no re-mint** (§1.-71). The mint runs anyway and the
pilot gate's `{{'component2','AU_RKB_GAP','sigma_nm_w'}}` row (`gates/pilot_gate.m:288`) re-asserts it.

## §5 PREDICTIONS — stated before the run

- **P-C1 (the headline).** `eps_pibar_au`/`business_investment_pct` rises from **+0.1843 @Q13**
  toward cert **+5.1220 @Q13**. Partial-equilibrium gain is 40.42×; general equilibrium damps it
  (investment → GDP → Taylor → rates pushes back), so predict the **range +3.7 … +8.3**, with the
  **AR-gain overshoot of 1.295× making the upper half more likely** — point estimate **≈ +7.4**.
- **P-C2.** **Sign and phase are PRESERVED** — peak quarter stays in **Q11–Q15** (P67B's `dq = +0`
  is the finding that proved the reading right; a bridge rescale is a pure gain change and must not
  move the phase).
- **P-C3.** `eps_i`/`business_investment_pct` improves from −0.3246 toward cert −2.1568, but by
  **much less than 40×** — the rate channel carries only 13.6% of that leg. Predict **−0.6 … −1.4**.
- **P-C4.** The **accelerator-only** legs barely move: `eps_c`, `eps_ustar`, `eps_pop_bar`
  business-investment change by **< 25%** in absolute value.
- **P-C5.** Check Z **DEFECT falls below 27**, driven by the `eps_pibar_au` cluster
  (gdp → unemployment → policy legs, which inherit it).

## §6 ⛔ FALSIFICATION CLAUSE (mandatory — the clause that caught P68)

**The rule is FALSIFIED, and the diagnosis in §2 withdrawn, if `eps_pibar_au`/`business_investment_pct`
moves by a factor of LESS THAN 10× (i.e. stays below +1.84).** A bridge rescale of 40.42× that does
not multiply the isolated leg by at least an order of magnitude means `AU_RKB_GAP` is not reaching
the target the way §2 says it does, and the reading is wrong regardless of any wall that passes.

⚠ **A GREEN TOKEN SET IS NOT EVIDENCE** (§1.-160). If every wall passes and P-C1 lands inside its
range, the step landed. If every wall passes and the leg is **bit-identical or near it**, the step is
**INERT and is a KILL**, not a pass — check Check S and the cherrypick before anything else.

**If P-C1 OVERSHOOTS above +8.3**, the step is NOT killed: it is recorded, and the named successor is
**P67D**, `au_rkb_fisher = 1 − au_rkb_ar_L1` = 0.7722, which restores production's static-identity
LR gain of exactly 1. The overshoot factor is predicted **now** to be ≈1.295.

## §7 KILL CLAUSES

- **K1** — any chain/PF wall that is GREEN on the P67B tree turns RED (excluding the `T7`
  baseline-level wall, which reads −0.01630 since P66 and is ruled NOT a K1, §1.-157).
- **K2** — the pilot gate aborts, or `check_cherrypick.py` (S) / `check_twin_structure.py` (X) fail.
- **K4** — the §6 falsification clause fires (the leg does not move ≥10×).
- **K6** — the change requires inventing a coefficient production does not carry, or re-minting a
  frozen h-vector. Both are `[assumed-absent]` at write time and asserted in §4.

On a kill: **revert, preserve evidence under `p67c_killed/` with the reverted diff, and record the
kill as fully as a landing** (driver §9).

## §8 SCOPE-OUTS, NAMED (driver §0 authority (d))

- **The rest of the WACC** — corporate spreads (`s_LB_firms`, `s_BBB`, `lev_nfc_gap`), the smoothed
  capital-gains term `cg_k`, `rp_k`, `alpha_CIT*tau_CIT_gap`. **NOT ported.** Reason: §1 — they are
  additional *drivers*, not a scale on the anchor, so they cannot pay the 28×. They remain the
  `ib_nm` ledger row's disclosed residue and are a candidate successor **P67E**, unchanged by this step.
- **`rho_ib_aux`** (the target AR, LR 3.27× impact) — S-3, already disclosed in `business_inv.m:103`.
- **`au_rkb_fisher`'s AR gain** — deliberately held back as **P67D** so §5's prediction discriminates.
