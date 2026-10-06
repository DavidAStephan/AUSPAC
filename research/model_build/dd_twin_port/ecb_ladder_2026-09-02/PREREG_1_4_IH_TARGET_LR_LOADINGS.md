# PREREG — **LADDER ROW 1.4 (T2): THE DWELLING TARGET'S THREE GAP LOADINGS BECOME LONG-RUN LOADINGS, ÷(1 − ρ_ih).**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE: the L13A state (row 1.3 landed or reverted; this prereg is written while L13A runs) -->

## §0 THE DEFECT (SYNTHESIS §3 T2, verified)
Production's `ih_hat` (au_pac.mod:2192) is AR(`rho_ih_aux = 0.699`) with loadings `a_ih_uc = −0.4966`,
`a_ih_hd = 0.301`, `a_ih_ph = 0.04339` on the gap legs, so the LONG-RUN loading of each is
`a/(1 − 0.699) = 3.322·a`; production's own anchor writes that division explicitly
(`pac_expectation_pac_ih`, :2181, `[…]/(1-rho_ih_aux)`, and the comment at :2164 says the bracket
"is ×1/(1−ρ) = 3.32 in size"). The twin's `AU_IH_TARGET` (consumption_joint.mod:2115) is a STATIC
level target — the long-run object — carrying the three AR-form loadings RAW (dwelling.m:118-119;
`a_ih_hd_w` is a .mod literal at dwelling.mod:264). The income leg already carries unit long-run
elasticity (`au_dwl_scale = 1`, production `a_ih_y = 1 − ρ` exactly). ⇒ the three gap legs are
3.32× under-weighted in the twin's target.

## §1 THE CHANGE (dwelling.m and dwelling.mod only)
- `au_ih_uc = a_ih_uc/(1−ρ)`, `au_ih_ph = a_ih_ph/(1−ρ)`, `a_ih_hd_w = a_ih_hd/(1−ρ)` — all three READ
  from `model_object.json` in dwelling.m (the third stops being a .mod literal), with ρ READ as
  `rho_ih_aux` (already `au_ih_hat_rho`).
- dwelling.m:79's assert (`au_ih_uc/100 == au_ih_hat_i`, "the same object") is RESTATED to
  `au_ih_uc·(1−ρ)/100 == au_ih_hat_i`: the SATELLITE keeps the AR-form loading (its h-vector is
  minted from production's own AR companion and Check B guards it), the TARGET carries the
  long-run one. dwelling.m:131's raw-equality assert is restated the same way.
- Report texts and .mod comments that say "RAW" are restated (Check T/V read them).
- `unit_bridges_pin.txt` gains three EXPECTED rows with factor 1/(1−ρ) = 3.3222591362 (numeric;
  the note names it as DERIVED from `rho_ih_aux` and Check BR fires if production moves ρ).

## §2 PREDICTIONS (baseline: the post-1.3 report)
| # | prediction | kill |
|---|---|---|
| L14-P1 | dimension triple identical; `mod_sha1` changes; PILOT ALL PASS; BGP walls unchanged; Check **B PASS unchanged** (the satellite is not touched) | any wall / B failing ⇒ REVERT |
| L14-P2 | `dwelling_investment_pct` moves on EVERY shock (the user-cost, scarcity and house-price legs are 3.32× stronger); `eps_i`/IH −0.813 → deeper, toward the certified −0.905; IH/GDP composition toward 1.4 (D §2.1) | IH moving AWAY on `eps_i` ⇒ investigate |
| L14-P3 | ⭐ **`eps_tot_perm/dwelling_investment_pct` (+0.069 @Q200 vs cert −0.477 @Q8, a DEFECT sign miss) SHOULD TURN NEGATIVE** — the certified fall is the rate/user-cost leg; if it does NOT, the SYNTHESIS names the next stage (2.3: `a_ih_pnew` and `c_eg`'s price legs), not a retune | not a kill; the outcome is the finding |
| L14-P4 | 0 sign flips AWAY; DEFECT does not rise; INSIDE does not fall; TOTALGAP does not rise. Sign flips TOWARD cert on the dwelling DEFECT legs (`eps_g`, `eps_tot_perm`) are the hoped-for outcome and are allowed | any flip AWAY ⇒ REVERT |
| L14-P5 | Check BR PASS with three new EXPECTED rows; Check V tags match the live (divided) values | BR/V failing ⇒ STOP |

## §3 CONTROLS
- L14-C1 in dwelling.m: each of the three live values × (1−ρ) equals production's raw loading to 1e-12 (can be seen to fail).
- L14-C2 the belief satellite's `au_ih_hat_i` is UNCHANGED to 1e-12 (Check B is the mechanical form).
- L14-C3 `diff_legs.py` against `equivalence_legs_BEFORE_1_4.csv`.
## §4 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 verbatim. Battery `L14A`.
