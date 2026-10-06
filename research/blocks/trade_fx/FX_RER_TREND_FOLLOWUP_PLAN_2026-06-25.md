# Handoff plan — permanent-FX via a RER trend (Dutch disease)

**For:** a new session. **Date written:** 2026-06-25. **Status:** ✅ DONE / EXECUTED 2026-06-25 (see §8 below).
**One-line goal:** give a *permanent* commodity-price increase a *permanent* real-exchange-rate **appreciation** that
reaches non-resource exports/imports (Dutch disease) — **without** making the stationary `s_gap` I(1) (the mistake
that blew up the moments and was reverted).

---

## 0. Read first (context)

The commodity-price trend+cycle re-architecture (P1–P3) is DONE and moment-validated
(`research/blocks/trade_fx/COMMODITY_PRICE_TREND_ARCHITECTURE_SCOPING_2026-06-25.md` §§7–11). A permanent commodity price now reaches
mining capex/capacity, fiscal royalties, and foreign/household income. The **one deferred piece is FX**.

**Why the naive attempt failed (do not repeat):** routing the I(1) trend `pcom_bar` directly into the *stationary*
`s_gap` (`- beta_s_perm*pcom_bar`) made `s_gap` itself I(1) → its simulated variance blew up to a 49× ratio
(`check_moments`). **Lesson:** the permanent appreciation belongs in the **RER trend** that the cointegrating LEVEL
targets read — never in the stationary `s_gap` or any stationary growth equation.

## 1. Current state (objects already in place)

- `pcom_bar` — commodity-price TREND (I(1) RW, driven by `eps_tot_perm`, std **0.05**). [au_pac.mod ~2045]
- `s_gap` — **stationary** real-FX gap; reads only the transitory `- beta_s_tot*pcom_gap` (+ UIP, PPP, NFA legs). [~2617]
- `e_level` — nominal FX LEVEL (I(1)): `e_level = e_level(-1) + eps_e_perm + (s_gap - s_gap(-1))`. [~2371]
- **Export target** `ln_x_eq = (1-w_x_res)*beta_x*ln_wdr + w_x_res*ln_QN_m + gamma_x*s_gap` [~2680] — the I(1)
  cointegrating LEVEL target; `dln_x` error-corrects to it and *also* has an SR `+ b3_x*s_gap` term [~2688].
  Resource exports `dln_x_res = eta_xm*(dln_Q_m-g_qm) + b_xres*s_gap`, `b_xres=0` (resource volume is mining-capacity
  driven — already responds to the permanent commodity; do NOT give resource exports a Dutch-disease hit).
- **Import targets** `ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_ne*s_gap` [~2721]; `ln_m_e_eq = … + gamma_m_e*s_gap` [~2741].
- **Empirical elasticity:** cointegrating `ln_TWI ~ ln_pcom` levels elasticity = **0.107** (`data/pac_blocks/estimate_rer_commodity.m`).
- `beta_s_perm = 0.024` is **parked/unused** [~1209] — NOTE: that 0.024 was the AR(1)-adjusted value
  (`0.107*(1-rho_s)`) for the *failed* s_gap approach. The TREND approach below uses **0.107 directly** (a level
  relationship, no `1/(1-rho_s)` amplification). Retire/relabel `beta_s_perm`; use a new `theta_rer_com = 0.107`.

## 2. Design — RER trend `s_bar`, entering only the LEVEL targets

```
// RER TREND: the equilibrium real exchange rate appreciates with the permanent commodity price.
[name='s_bar']  s_bar = - theta_rer_com * pcom_bar;        // I(1), cointegrated with pcom_bar; SS=0. theta_rer_com=0.107
                                                            // (model sign: s up = DEPRECIATION, so appreciation = s_bar<0)
```
Then route the **observed real RER = s_bar + s_gap** into the **cointegrating LEVEL targets** (and ONLY there):
```
ln_x_eq    : gamma_x*s_gap     -> gamma_x*(s_bar + s_gap)       // non-resource export competitiveness gets the trend appreciation
ln_m_ne_eq : gamma_m_ne*s_gap  -> gamma_m_ne*(s_bar + s_gap)
ln_m_e_eq  : gamma_m_e*s_gap   -> gamma_m_e*(s_bar + s_gap)
```
**Leave stationary:** `s_gap` (unchanged), the SR growth `dln_x`'s `b3_x*s_gap` (stays the GAP), `dln_x_res`
(`b_xres=0`). The trend enters only I(1) LEVEL targets, so `x_gap = ln_x_eq − ln_x_level` and the growths stay
stationary → **no moment blow-up**.

**Nominal consistency:** make `e_level` carry the permanent appreciation so the nominal FX is consistent with the
real trend:
```
e_level = e_level(-1) + eps_e_perm + ((s_bar + s_gap) - (s_bar(-1) + s_gap(-1)));   // was (s_gap - s_gap(-1))
```
(Check: feeds `pcm_aud_level`/`p_oil_aud_level` and the import-deflator ECMs — confirm the permanent appreciation
lowers import prices sensibly and doesn't double-count with the `eps_tot_perm` deflator legs already in `pi_Q_m`/`p_oil_usd_level`.)

## 3. Economics to get right

- A permanent ToT rise → permanent real **appreciation** (`s_bar<0`) → **non-resource** exports permanently lower
  (Dutch disease), imports permanently higher. **Resource** exports rise (volume, via mining capacity — already wired).
- LR magnitude: a 1% permanent commodity → ~0.107% real appreciation (cointegrating). Cross-check vs the DSGE
  benchmark (~1.4% per 10%) and AU history (the 2003–13 boom appreciated the AUD strongly).
- `s_bar` is I(1) (cointegrated with `pcom_bar`) — exactly like `pcom_bar`/`ln_Leff_cyc`; BK-safe in principle.

## 4. Implementation steps

1. New param `theta_rer_com = 0.107`; declare + value. Retire/relabel the parked `beta_s_perm`.
2. New var `s_bar` + eq `s_bar = -theta_rer_com*pcom_bar`; SS init `s_bar = 0`.
3. Edit `ln_x_eq`, `ln_m_ne_eq`, `ln_m_e_eq`: `s_gap → (s_bar + s_gap)`. (Leave `dln_x` `b3_x*s_gap`, `dln_x_res`.)
4. Edit `e_level`: `(s_gap - s_gap(-1)) → ((s_bar+s_gap) - (s_bar(-1)+s_gap(-1)))`.
5. Check the import-price / RER-closure ECMs that read `s_gap`/`pcm_aud_level` (e.g. `pQ_level_nm` error-corrects to
   `pcm_aud_level`; `b_sr_pm`, `b_sr_pm_e` on `d(p_*_aud_level)`) — decide whether each should see the trend (most
   should, for consistency) or the gap. Document each.

## 5. Risks / gotchas (the bar this must clear)

- **Stationarity (the whole point):** after the change, `s_gap`, `dln_x`, `dln_x_res`, `dln_m_ne`, `dln_m_e`, `x_gap`
  must stay **stationary** (the trend lives only in the I(1) LEVEL targets). This is the test the failed attempt
  flunked.
- **No double-count:** `eps_tot_perm` already feeds the nominal deflators (`pi_Q_m`, `p_oil_usd_level`). Adding the
  real appreciation to `e_level`/import deflators must not double-count the permanent price.
- **`b_xres=0`** stays — resource exports must NOT get a Dutch-disease hit.
- **`eps_tot_perm` std (0.05)** governs the permanent-FX stochastic variance; re-check it's still moment-safe after FX is wired.

## 6. Verification (must all pass before merge)

1. **3-regime BK gates** (`check_bk_var`, `check_bk` REGIME=2/1) PASS; **monetary IRF bit-identical**
   (`eps_tot_perm`/`pcom_bar`=0 for monetary).
2. **`eps_tot_perm` IRF:** permanent real appreciation (`s_bar`→ ~−0.107) reaches **non-resource exports** (down,
   permanent) and **imports** (up); **`s_gap` stays stationary** (reverts to 0); **resource exports up** (volume);
   output gap reverts.
3. **`check_moments`:** `s_gap` back at its ~4× baseline; `dln_x`/`dln_m`/`dln_ib`/`yhat_au` stds **unchanged** vs
   current (the trend is in levels, not growths) — i.e. **no inflation**. This is the make-or-break check.
4. `check_belief_sync` 14/0 (unaffected — FX isn't a belief state).

## 7. Stretch (optional, later)

- Generalise `s_bar` to a full equilibrium-RER trend: + NFA/foreign-asset and productivity-differential legs
  (Balassa–Samuelson), not just commodity. Estimate the multi-driver cointegrating RER.
- Re-estimate `theta_rer_com` jointly with the export/import RER elasticities (`gamma_x`, `gamma_m`) so the
  reduced-form export response to a permanent ToT matches the data.

---

## 8. EXECUTION RESULTS (2026-06-25)

Implemented exactly as designed. Edits in `dynare/au_pac.mod`:
1. New param `theta_rer_com = 0.107`; `beta_s_perm = 0.024` relabelled RETIRED/UNUSED (kept declared).
2. New var `s_bar` + eq `s_bar = -theta_rer_com*pcom_bar` (placed in the commodity-trend block after `pcom_gap`); SS `s_bar = 0`.
3. `ln_x_eq`, `ln_m_ne_eq`, `ln_m_e_eq`: `gamma_*·s_gap → gamma_*·(s_bar + s_gap)`.
4. `e_level` (and reporting `de_level`): `(s_gap − s_gap(-1)) → ((s_bar+s_gap) − (s_bar(-1)+s_gap(-1)))`.
5. Step-5 ECMs: **no edits needed** — `pcm_aud_level`, `p_oil_aud_level`, `pi_Q_m`, `pQ_level_nm` (via `theta_rer`), and
   `pi_au_trad` all read **`e_level`** (not `s_gap`), so they pick up the permanent appreciation automatically through
   `e_level`. Two stay GAP by design and are documented inline: `nfa_gdp`'s `nfa_reval·Δs_gap` (report-only, keeps NIIP
   stationary) and `pi_au_trad`'s `delta_trad_s·s_gap` competitiveness leg (its trend channel already arrives via the
   `e_level` growth term). No double-count: in `pi_Q_m` the appreciation enters with the OPPOSITE sign to the explicit
   `+alpha_pQm·eps_tot_perm` USD-price lift (Dutch-disease cushion, not amplification).

**Verification (all pass):**
- **3-regime BK gates** PASS: `check_bk_var` (VAR), `check_bk` (HYBRID/REGIME=2), `check_bk -DREGIME=1` (full-MCE).
  **Monetary IRF bit-identical** (VAR yhat_au −0.3708%@Q7, s_gap −0.9950%@Q5 — unchanged; s_bar=0 for monetary).
- **`check_moments` (make-or-break) PASS**: `s_gap` ratio **4.08** (= baseline 4.08); every stationary std unchanged
  (`yhat_au` 1.8347 vs 1.8351, `dln_ib` 4.7873 identical, `dln_c` 1.812). The I(1) trend stayed OUT of the stationary block.
- **`eps_tot_perm` IRF (unit shock, REGIME=0, `dynare/irf_tot_perm.m`):** `s_bar`→**−0.107 permanent** (real appreciation);
  `e_level`→−0.0925 (nominal, consistent); non-resource exports permanently LOWER (`ln_x_level` −0.0305, cum non-res volume
  −0.068); imports permanently HIGHER (`ln_m_level` +0.027); resource exports UP via capacity (`ln_QN_m` +0.005,
  `dln_x_res`→0, no Dutch-disease hit); `s_gap` bounded/stationary (settles ~+0.014, a small NFA-composition offset, not
  I(1)); output gap `yhat_au` reverts to 0.
- **Belief-sync unaffected**: `s_bar`/`theta_rer_com`/the modified targets are referenced by NO aux/belief/PAC object
  (export/import targets are backward ECMs, not PAC) → no `h_pac` regen.

LR magnitude check: 1% permanent commodity → 0.107% real appreciation (cointegrating, by construction); within AU history.

---
**TL;DR for the new session:** add an I(1) RER trend `s_bar = −0.107·pcom_bar`, route `(s_bar+s_gap)` into the
export/import **LEVEL targets and `e_level` only** (never the gaps/growths), keep `s_gap` stationary, and gate on
`check_moments` showing the export/import-growth and `s_gap` stds **unchanged** while the export/import **levels**
appreciate permanently.
