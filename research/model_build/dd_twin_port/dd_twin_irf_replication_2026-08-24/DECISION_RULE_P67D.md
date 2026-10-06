# DECISION RULE P67D — production's Fisher coefficient is a **STATIC IDENTITY**; the twin put it inside an **AR(1)**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: c18a663544fa (post-P67C) | repo-head: 03ec7b67 | flags: REGIME=0 | written: 2026-08-25, BEFORE any P67D edit or run -->

**PRE-REGISTERED.** Named as the successor in `DECISION_RULE_P67C.md` §6 **before P67C ran**, with
the overshoot factor predicted at **1.295**; P67C then measured **1.364** and **1.313** from two
different drivers. This rule cashes that prediction.

## §1 THE OBJECT, BOTH SIDES

**PRODUCTION.** `uc_k` (`au_pac.mod:2772`) is a **static identity**: `uc_k = (wacc − pibar_au) + …`.
The anchor's coefficient is **exactly 1** and there is **no own-lag**. All persistence lives in
`rKB_hat` (`:2153`), whose loading is *derived* —
`a_rKB_uc = 100*(1 − rho_rKB_aux)/uc_k_ss` (`:4004`) — precisely so the long-run gain is
`1/uc_k_ss` **independently of `rho_rKB_aux`**. Production normalises the AR out. `[stated]`

**THE TWIN.** `AU_RKB_GAP` (`blocks/financial.mod:185`) carries its own AR at
`au_rkb_ar_L1 = 0.2278`, and P67B set `au_rkb_fisher = 1.0` on the grounds that *"production's
coefficient inside `uc_k` is EXACTLY 1, a Jorgenson identity"* (§1.-158(3)). **That is true of
`uc_k` and false of `AU_RKB_GAP`**: a coefficient of 1 inside an AR(1) has long-run gain
`1/(1 − 0.2278) = 1.295`, not 1. ⭑ **P67B committed the driver §2 trap itself** — it matched the
VALUE without checking that the twin object carries an own-lag production's does not.

## §2 THE CHANGE — one line, and it is an identity, not an estimate

`au_rkb_fisher = 1 − au_rkb_ar_L1` (**≈ 0.7722**), so the anchor's LONG-RUN effect on the twin's
user cost is **exactly −1 %/q per +1 %/q**, matching production's identity.

⚠ **It must be set AFTER the OLS that estimates `au_rkb_ar_L1`.** `financial.m:129` currently sets
the Fisher term at line 129 while `au_rkb_ar_L1` is estimated at `financial.m:169`; setting it
before would pin the gain to the .mod's placeholder AR of 0.50 rather than the estimated one. The
value is **computed from the live estimate, never typed**.

⭑ The impact response is deliberately NOT matched: production is −1 on impact, the twin −0.7722
rising to −1. The AR is the twin's reduced form for `wacc`'s own persistence (spreads, `i_10y`),
which production carries structurally and the twin does not. **Long-run gain is the portable
object; the impact path is not.** Disclosed, not hidden.

## §3 SCOPE-OUT, NAMED — the I10Y leg is NOT touched

`au_rkb_i10y = 0.7327` has LR gain `0.7327/0.7722 = 0.949` against production's WACC long-rate
weight `w_COE(1−ω_coe) + w_LB(1−ω_lb) + w_BBB(1−ω_bbb) = 0.74936` — **1.27× hot, the same class**.
It is **deliberately left alone** because it is an **ESTIMATED** coefficient (`financial.m:169`)
on a *different object pair* (the nominal 10y gap driving a real user-cost gap), where the anchor
coefficient is a pure identity. Changing it is a claim about an estimate and needs its own reading
(CLAUDE.md: *never impose a stylised fact against a significant estimate*). **That is P67E.**

⭑ Scoping it out is what makes §4's prediction DISCRIMINATING: the anchor drives `eps_pibar_au`,
the 10y drives `eps_i`, so **one leg should move and the other should not.**

## §4 PREDICTIONS

- **P-D1.** `eps_pibar_au`/`business_investment_pct`: **+6.9847 → ≈ +5.39** (× 0.7722) against cert
  **+5.1220** — from 1.364× hot to **≈ 1.05×**. Band **+4.8 … +6.0**.
- **P-D2.** `eps_i`/`business_investment_pct` is **ESSENTIALLY UNCHANGED** — within **10%** of
  −2.8316. It stays hot (cert −2.1568); that residue is P67E's, and predicting it *stays* is the
  test that this step is aimed at the anchor and not a general dimmer.
- **P-D3.** The `eps_pibar_au` cluster's sign fixes from P67C **all HOLD** — gdp, consumption,
  imports, unemployment, policy rate stay production-signed.
- **P-D4.** Check Z DEFECT **≤ 24**, and TIER-1 structural misses **≤ 11**.

## §5 ⛔ FALSIFICATION CLAUSE

**FALSIFIED if `eps_pibar_au`/`business_investment_pct` does NOT fall to within +4.8 … +6.0**, or if
**`eps_i`/`business_investment_pct` moves by more than 10%**. Either outcome means the 1.295 AR-gain
attribution in `FINDINGS_P67C.md` §6 is wrong and it is **withdrawn**, not re-explained.

⚠ **A GREEN TOKEN SET IS NOT EVIDENCE** (§1.-160). Bit-identical `eps_pibar_au` legs = INERT = KILL.

## §6 KILL CLAUSES

- **K1** — any wall GREEN on the P67C tree turns RED (T7 excepted, §1.-157; RB3A is already
  non-solving on the P67C tree and its further behaviour is **not** a K1 — recorded, §4 of FINDINGS_P67C).
- **K2** — pilot aborts, or Check S / Check X / Check V fail.
- **K4** — §5 fires.
- **K6** — the change needs a coefficient production does not carry. `[assumed-absent]`: it needs
  only `au_rkb_ar_L1`, already live and estimated in this block.

On a kill: revert, preserve under `p67d_killed/` with the reverted diff, record as fully as a landing.
