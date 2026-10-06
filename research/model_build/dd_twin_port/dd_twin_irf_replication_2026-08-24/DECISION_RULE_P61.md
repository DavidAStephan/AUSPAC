# DECISION RULE P61 — STEP 5 under REORDER_RULE_R3: the DWELLING-INVESTMENT host speeds and legs

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P60 ran; §0 finalised from P60's result BEFORE the P61 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2.

## §0 BASELINE = THE P60 TREE — see `FINDINGS_P60.md` §1 (written before this run)

## §1 THE OBJECT — `au_pac.mod:2186` (host) and `:2192` (target), `model_facts.py`

```
diff(ln_ih_level) = b0_ih*(ih_hat(-1) - ln_ih_level(-1)) + b1_ih*diff(ln_ih_level(-1)) + b2_ih*diff(ln_ih_level(-2))
                  + pac_expectation + b3_ih*(yhat_au - yhat_au(-1)) + b_ph_ih*(...) + c_eg*dln_ph(-1) + kappa_ih_pop*dln_pop_bar
ih_hat = rho_ih_aux*ih_hat(-1) + a_ih_y*ln_Leff_cyc(-1) + a_ih_uc*uc_h_gap(-1) + a_ih_hd*hd_gap(-1)
       + a_ih_ph*ph_gap(-1) - a_ih_pnew*(...)         [a_ih_i = a_ih_pi = a_ih_u = 0]
```

| production | value | twin | port | derivation |
|---|---|---|---|---|
| `b0_ih` | 0.5397 | `au_ecm_pac_ih` | **0.5397** | 1:1 |
| `b1_ih` | 0.291 | `au_ih_pac_L1` | **0.291** | 1:1 |
| `b2_ih` | 0 | — | nothing | dead |
| `b3_ih` | 0.2179 | `au_ih_ygap_sr` (NEW) on `diff(AU_Y_GAP)` | **0.2179** | aggregate gap change, both fraction; replaces the twin's `au_ih_dy` on GDP growth (retired = 0) |
| `kappa_ih_pop` | 1 | `au_ih_pop` (NEW) on `diff(AU_POP_L)` | **1** | a HOST regressor (no companion component, so no §1.-99 kind-ll ceiling); ⚠ production reads TREND population growth `dln_pop_bar`, the twin has actual `diff(AU_POP_L)` — disclosed |
| `b_ph_ih` | 0 | — | nothing | dead |
| `c_eg` | 0.5481 on `dln_ph(-1)` | — | **S-3** | no house-price series in the twin (`UP-housing` names `a_ih_ph`/`a_ih_pnew`; the same absence) |
| `a_ih_uc`, `a_ih_hd` | | `a_ih_uc_w`, `a_ih_hd_w` | already ported (§1.-96) | — |
| `a_ih_y` | 0.301 = 1−ρ | (inside `AU_IH_O`'s scale on `AU_ELS_L`) | already structural | the O-target's unit elasticity on effective labour |
| `a_ih_ph`, `a_ih_pnew` | | — | **S-3** | house price / IH deflator — no series |
| `rho_ih_aux` | 0.699 | — | **S-3(a)** | target AR; the pQ/employment class |

Re-mint after the port. `au_ih_dy` retired at 0 (Check X S4 pin: EXPECTED).

## §2 PREDICTIONS

- **P61-A** chain walls PASS; `DWELLING BLOCK: PORTED`; WALL 6 `dwelling` rows rise with the re-mint (EC 0.079 → 0.5397, ≈7×), verdict identical.
- **P61-B** PF PHASE-2 PASS (no number).
- **P61-C** Check Z: the four pinned dwelling sign DEFECTs (`eps_s`, `eps_pibar_au`, `eps_g`, `eps_tot_perm` / dwelling) are **house-price-leg content** (`a_ih_ph`/`a_ih_pnew`: production's IH FALLS on an appreciation through them) and are NOT predicted to retire from speeds alone; `housing` count falls; every DEFECT names an unlanded block or the S-3 house-price legs (recorded).
- **P61-D** dims +1 endo (`diff(AU_Y_GAP)` aux; `diff(AU_POP_L)` already exists via `AU_HD_GAP`), +2 params.

## §3 KILL CLAUSES (R3 §2): K1, K2, K4, K6 (`AU_POP_L` growth mean on the panel reported; not mean-zero by construction — a growth rate, like `au_w_prod_sr`'s regressor — no cold-init kick since it is not a level).

## §4 AMENDMENT — written after pass 1 (K1 on PARITY 2 T5a/T5b) and BEFORE pass 2

Pass 1 kept every other wall (PF PHASE-2 3.872e-14) and failed **T5a** (`|dlog IH(1) − au_ih_dy·dlog Y(1)|`
= the impact coupling through the OLD GDP-growth leg, now retired at 0) and **T5b** (the exact
identity solution built on that same leg). Both are walls written against the dwelling host's
pre-P61 specification — the T4/T6 class (`tot_parking.m`'s own precedent at P52 and §1.-76): a wall
that encodes a spec keeps passing vacuously, or fails by construction, once the spec changes.
**Restated, not widened**: the impact object is now `au_ih_ygap_sr·(dlogY(1) − dY*(1))` (the
population leg is zero on a ToT shock; `au_ih_dy` stays in the formula at 0 so the old reading is
recoverable), same 1e-9 wall. Pass 2 re-runs the whole step on the same code otherwise. Pass 1's
reports are preserved in `p61_step/pass1/`.
