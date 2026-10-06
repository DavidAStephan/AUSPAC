# PRE-REGISTRATION — M6 STAGE 7 STEP F: THE HOUSEHOLD INCOME / WEALTH CHAIN (23 rows)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 247 (aux 62) / exo 83 / param 575 | mod_sha1 fb6ae4358852 | repo-head: 6928a6c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Driver `research/sessions_archive/NEXT_SESSION_PROMPT.md` §3.1 (the STEP E driver). **Written BEFORE any edit.**
Successor to STEP E (§1.-198). Production READ-ONLY.

---

## §1 SCOPE AND HOMES — 23 rows across four blocks, and the split is a BUILD-ORDER fact

⭐ **17 of the 23 are ONE contiguous production block with the sector accounts already ported**
(`au_pac.mod:3354–:3443`), so they go to `fiscal.{mod,m}` — faithful to production's own
organisation, **and** required by build order: they read `tau_G`/`tau_G_res`/`tr_H_fisc`, which
`fiscal.m` creates at PILOT step **7f**, the last block.

| home | step | rows |
|---|---|---|
| `fiscal` | 7f | `to_gap` `d2y_gap` `DSR_gap` `dep_inc_gap` `wt_H_real_gap` `tr_H_real_gap` `prop_H_real_gap` `fwstock_gap` `wealth_gap` `s_H_gap` `yh_inc_agg` `yh_dis_rep` `BLR_hat` `MAPI_hat` `MAPU_hat` `dy_bar_gap` `i_dep` (17) |
| `business_inv` | 6 | `dln_ib_star_bar` `dln_ib_1` (2) |
| `dwelling` | 7a | `dln_ih_1` `pi_Q_dw` `p_Qdw_level` (3) |
| `financial` | 4b | `s_COE` (1) |

⭑ Every read of the 6 outliers resolves at or before its own step (`AU_IB`, `AU_IH`,
`AU_PIW_GAP` are all `build_dbase` series). Checked, not assumed.

⛔ **`dln_ih_star_bar` is NOT in scope and the reason is now SHARPER than the driver's.** It is
`kappa_ih_inc*(pv_yh − pv_yh(-1)) − lambda_hyst*kappa_mort*(…) + lambda_hyst*kappa_ph_hyst*ph_gap(-1)`
and **`lambda_hyst = 0`** (CLOSED, register §5) ⇒ **two of its three legs are dead and it reduces
EXACTLY to one `pv_yh` term.** `pv_yh` is STAGE 8a. ⇒ blocked on a single leg, not three.

---

## §2 ⭐ TRAP 25 APPLIED FIRST: STEP F IS **ALSO** A DYNAMIC SINK

**Measured before building** (the check trap 25 now mandates): all 23 names are new twin-side and
**no existing twin equation reads any of them**. Production's one route from this chain into the
live twin is `ph_eq`'s `beta_phy*(wt_H + tr_H + prop_H)` — and **`beta_phy = 0` exactly**
(§1.-196), which `dwelling.mod:81` already records.

⇒ **`TOTALGAP` cannot move at STEP F either, and the 136 legs should again be bit-identical.**
⭐ **STEP G (the `c_hat` re-mint) is what makes BOTH steps live** — it is the one step in STAGE 7
that moves Check B.

---

## §3 UNITS — three seams, all of the `AU_PCOM_L` class, all handled by the same idiom

**The rule, unchanged from STEP E:** each regressor is bridged into **production's own class**,
then production's coefficient applied **verbatim** (unit-covariant).

| production read | class | twin object | bridge |
|---|---|---|---|
| `yhat_au`, `u_gap`, `tau_*_gap` | FRACTION | `AU_Y_GAP`, `AU_U_GAP`, `AU_TAU_*` | **none** |
| `i_gap`/100, `pcom_level`/100 | production's OWN visible /100 | `AU_I_GAP`, `AU_PCOM_L` | production's `/100`, **plus** `×100` and `au_pcom_norm` on `AU_PCOM_L` (STEP E's normalisation, reused) |
| `i_lh`, `i_au`, `i_10y`, `i_dep` | PERCENT | `AU_I_LH`, `AU_I_AU`, `AU_I10Y_GAP` | deviation form; anchors are production's own SS expressions |
| ⭐ **`ln_c_level`** | **STATIONARY, SS = 0, `100·log`** | `AU_HH_COR` is a **RAW trending $bn level** | ⭐ **`100*(log(AU_HH_COR) − AU_HH_OCOR_L)`** |
| ⭐ **`ln_ih_level`** | **STATIONARY, SS = 0, `100·log`** | `AU_IH` is a **RAW trending $bn level** | ⭐ **`100*(log(AU_IH) − AU_IH_O)`** |

⛔⛔ **THE TWO STARRED ROWS ARE THE `AU_PCOM_L` 400× CLASS AGAIN, AND WORSE — THEY WOULD ALSO PUT
AN I(1) OBJECT INTO A GAP.** Production's own `wealth_gap` comment forbids exactly that: *"the true
`ln_K_dw` is I(1)/trending and must not enter a gap (never-route-I(1) ruling)."* The twin's
stationary counterpart is the **EC gap against the block's own O-target** — `AU_HH_OCOR_L` and
`AU_IH_O`, which are what `log(AU_HH_COR)` and `log(AU_IH)` error-correct to. That is a MODEL
object, not a normalisation constant, so it is preferred to the `au_pcom_norm` device.

---

## §4 ⭐ FOUR MORE STRUCTURAL ZEROS, AND ONE RULE THEY FORCE

| object | zero | consequence |
|---|---|---|
| `lambda_hyst = 0` (CLOSED) | `dln_ib_star_bar = lambda_hyst*kappa_ib_y*yhat_au` | ⭐ **identically zero** — port, assert |
| `alpha_wtH_u = 0` | `wt_H_real_gap`'s `u_gap` leg | dead leg, written out |
| `kappa_nfa = 0` (CLOSED) | `wealth_gap`'s `nfa_gdp` leg | ⭐ **this is what moves `wealth_gap` out of STAGE 6** |
| `omega_lh = 1` | `(1−omega_lh)*tp_ss` in `BLR_hat`/`DSR_gap` anchors | anchor = `i_ss + spread_lh`, derived not typed |

### ⭐⭐⭐ THE RULE STEP E's §4 FORCES ME TO STATE EXPLICITLY, BECAUSE IT DECIDES 2 OF 23 ROWS

**`PARTIAL` propagates to a reader ONLY when the upstream difference is NON-ZERO.**
`AU_I_LH` is adjudicated `PARTIAL`, but its difference from production's `i_lh` is **EXACTLY
ZERO** (`omega_lh = 1`, so the dropped `i_10y` leg has coefficient 0). ⇒ its readers `BLR_hat` and
`DSR_gap` are **`PORT`, not `PARTIAL`**. Contrast `i_dep`, which reads `i_10y` at
`(1−omega_dep) = 0.3` — a **genuinely** non-zero loading on an object the twin approximates ⇒
`PARTIAL`, and it propagates to `dep_inc_gap`.

---

## §5 PREDICTIONS — falsifiable, with kill clauses

| # | prediction | kill clause |
|---|---|---|
| **P1** | **COVERAGE 80 → 91 (+11)**. `PORT` (11): `MAPU_hat` `wt_H_real_gap` `dy_bar_gap` `dln_ib_star_bar` `dln_ib_1` `dln_ih_1` `s_COE` `pi_Q_dw` `p_Qdw_level` `BLR_hat` `DSR_gap`. `PARTIAL` (12): `i_dep` `dep_inc_gap` `MAPI_hat` `to_gap` `d2y_gap` `tr_H_real_gap` `prop_H_real_gap` `s_H_gap` `fwstock_gap` `yh_inc_agg` `yh_dis_rep` `wealth_gap`. | `PORT` gain outside **8–14** ⭑ (band widened deliberately: STEP E's P1 died on a ±2 band and the cause was a classification rule I had not yet stated — §4 now states it) |
| **P2** | **Check B UNCHANGED** — 100.0 % / 99.9 % / 33-33 / missing 0. No belief-core state is added; the re-mint is STEP G. | any movement |
| **P3** | ⭐ **`TOTALGAP` 100 and `INSIDE` 11 unchanged, and the 136 legs BIT-IDENTICAL** — §2's sink finding, second instance. | any leg moves ⇒ something live was wired; STOP and attribute |
| **P4** | `pilot_gate` ALL PASS; `endo` **247 → 270**; joint solves | any gate token regression |
| **P5** | `AU_DLN_IB_STAR_BAR` **< 1e-12 at every date** | non-zero ⇒ `lambda_hyst` leaked |

### ⭐ CONTROLS, EACH REQUIRED TO **FAIL** IF THE PORT IS INERT (trap 21)

- **C1** `std(AU_WT_H_REAL_GAP) > 0` — it reads `AU_Y_GAP` and `AU_TAU_PAYG_GAP`, both of which move.
- **C2** `std(AU_WEALTH_GAP) > 0` — the deepest row in the chain (wave 4); a zero means the whole
  4-wave recursion collapsed.
- ⭐ **C3, the one that tests §3's hardest decision:** `AU_IH`'s de-trended level must be
  **STATIONARY where the raw log level is NOT** — assert on the DATA, before the model runs, that
  `log(AU_IH)` drifts and `log(AU_IH) − AU_IH_O` does not. **If the de-trending is wrong, C3 fires
  rather than an I(1) object silently entering `wealth_gap`.** (The `AU_PH_GAP` C2 precedent.)

## §6 WHAT THIS STEP DOES **NOT** DO
⛔ No `c_hat` re-mint — that is STEP G and it is a belief-core change with its own pre-registration.
⛔ No re-estimation (G5), no ratchet re-pinned (G7), no production file touched, no substitution.
⛔ G20/G21 not adjudicated. ⛔ `dln_ih_star_bar` not attempted (STAGE 8a).
