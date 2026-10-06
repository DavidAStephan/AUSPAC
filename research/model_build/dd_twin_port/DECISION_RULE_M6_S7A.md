# ⚖ DECISION RULE — M6 STAGE 7 STEP A: THE HOUSE-PRICE / USER-COST CHAIN

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 219 (aux 62) / exo 81 / param 547 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

<!-- written BEFORE any edit (P3.a). repo-head: 0f2cb37b (+ STEP s_bar, uncommitted) | REGIME=0 COMFX=0 OPS=0 | 2026-08-28 -->
Driver `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md` §3.1. Scoping: `research/model_build/dd_twin_port/dd_twin_m6_2026-08-28/STAGE7_SCOPING.md`.

## §1 READING — asserted mechanically. ⛔ A FALSE SCAN VOIDS THE RUN.

| # | claim | status |
|---|---|---|
| R1 | `i_au` (`:2260`) `= i_gap + ibar` — a pure identity; **both inputs are already in the twin** (`AU_I_GAP`; `AU_IBAR` ported at STAGE 5) | verified |
| R2 | `i_lh` (`:3199`) has **`omega_lh = 1`**, so its `i_10y` leg is multiplied by **EXACTLY ZERO** | verified |
| R3 | `i_10y` **IS** `i_10y_eh` exactly (`chi_i10y_u = chi_i10y_pv = 0`), and `i_10y_eh` is the **CLOSED R-B3 ruling** ⇒ the twin cannot carry it, ever | verified |
| R4 | ⭐ **`beta_phy = beta_phuc = beta_rent_ph = 0`** ⇒ `ph_eq` (`:3435`) reduces **EXACTLY** to `−theta_uc*uc_trend(-1) − theta_stamp*tau_stamp_gap(-1)`, `theta_uc = 4`, `theta_stamp = 2` | verified |
| R5 | ⇒ `ph_eq` reads **NEITHER** `wt_H_real_gap`/`tr_H_real_gap`/`prop_H_real_gap` **NOR** `uc_h_gap` **NOR** `p_Qdw_level` — **the housing block's entire dependency on the fiscal sector accounts VANISHES** | verified |
| R6 | ⛔⛔ **`a_ih_uc = −0.4966`, NOT ZERO** (`au_pac.mod:2027`, comment *"XM-H1, **LIVE**"*) | verified |
| R7 | `alpha_ph_y = 0` — and `yhat_au`/`AU_Y_GAP` **both exist**, so trap 11 applies: **write the leg out and assert the zero** | verified |
| R8 | live loadings: `rho_ph = 0.5114`, `alpha_ph_r = −0.8253`, `lambda_ph = 0.184`, `alpha_ph_hd = 0.8547`, `c_eg_h = 0.5481`, `rho_uc_tr = 0.95`, `rho_tau_prop = 0.9`, `rho_tau_stamp = 0.95`, `rho_lh = 0.7917`, `spread_lh = 0.6183` | verified |
| R9 | ⭐ production's SS: **`dln_ph = 0`** (*"zero real housing price growth at SS"*, `:3615`) and **`ph_gap = 0`** (*"housing prices at trend at SS"*, `:3616`); `i_lh_ss = i_ss + (1−omega_lh)*tp_ss + spread_lh` (`:3614`); `ph_eq`/`uc_trend`/`uc_h_gap`/`tau_prop_gap` all **0** | verified |
| R10 | the twin's **LIVE** dwelling target is `AU_IH_TARGET_tmp = AU_IH_O + a_ih_uc_w*AU_I_GAP + a_ih_hd_w*AU_HD_GAP` — i.e. it **SUBSTITUTES `AU_I_GAP` for production's `uc_h_gap`** and carries **no `a_ih_ph*ph_gap` leg at all** | verified |
| R11 | `AU_HD_GAP` exists in the twin and is FRACTION (accumulated log differences, `build_dbase.m:617`); `AU_PI_GAP` is PERCENT (`:286`, %/q) | verified |
| R12 | P69's data is real: `data/house_price_spliced_ext.csv`, **267 obs 1959Q3–2026Q1, zero blanks**, a **NOMINAL index** (3.13 → 222.87) | verified |

⛔⛔ **R6 CONTRADICTS BOTH CLAUDE.md AND THE DRIVER, AND THE DRIVER'S INSTRUCTION IS UNSAFE.**
Driver §3.1: *"`uc_h_gap` was built and then multiplied by `a_ih_uc = 0` (Check J's founding case):
port it zero-weighted **with a live assertion that it is still zero**."* ⭑ **That assertion would
FAIL on the compiled model.** CLAUDE.md's sentence is a true record of Check J's **founding case**;
the parameter has since been turned on and tagged `XM-H1, LIVE`. ⇒ **`uc_h_gap` is a LIVE channel
worth `−0.4966` in `ih_hat`, and it is ported live-weighted.** *Read the value, not the comment* —
§6 trap 6, and this time the stale comment is in **CLAUDE.md itself**.

## §2 THE UNIT, AND WHY IT IS EXACTLY THESE NINE

R5 collapses what the SCC scan called a 5-row simultaneous block into a **chain**. The unit is
closed under "what does it read", and it has a **LIVE twin-side reader** (R10), which is what
trap 16 demands:

```
i_au ─→ i_lh ─→ uc_h_gap ──────────────┐
                    ↑                   ├─→ (STEP B) the twin's LIVE dwelling target
tau_prop_gap ───────┘                   │
uc_trend ─→ ph_eq ←─ tau_stamp_gap      │
              ↓                         │
           dln_ph ⇄ ph_gap ─────────────┘
```
Nine equations: `i_au` · `i_lh` · `tau_prop_gap` · `tau_stamp_gap` · `uc_trend` · `ph_eq` ·
`dln_ph` · `ph_gap` · `uc_h_gap`.

⛔ **`i_10y`'s leg in `i_lh` is DROPPED, NOT WRITTEN OUT.** Trap 11 says a structural zero is
written out and asserted **only when BOTH its objects exist** — production's `i_10y` LEVEL does
**not** exist in the twin and cannot (R3, a closed ruling). So it is dropped **with
`au_omega_lh == 1` asserted live**, which breaks loudly if production ever moves it.
⭐ `alpha_ph_y = 0` is the **opposite** case — `AU_Y_GAP` exists — so that leg **is** written out
and asserted zero (R7).

**TWO ARMS, for the same reason STEP `s_bar` had two.** **ARM 1** lands the nine **inert**;
**ARM 2** (a separate pass) repoints the live dwelling target. Arm 1's inertness is what makes
Arm 2's IRF movement attributable.

## §3 ⚠ THE ONE CONSTRUCTION QUESTION, SETTLED FROM PRODUCTION'S OWN STEADY STATE

The data is a **nominal index with a strong trend**: real house-price growth averages **≈ +0.8 %/q**
since 1993, so a raw accumulation of it is **not** a stationary gap and cannot be `ph_gap`.
⭐ **R9 settles what the object is, and it is not a compromise**: production's own SS block says
`ph_gap = 0` — *"housing prices at trend at SS"* — and `dln_ph = 0` — *"zero real housing price
growth at SS"*. **`ph_gap` IS the deviation from trend, by production's own definition.** ⇒ the
faithful history is the **de-trended** log real house price, and `AU_DLN_PH ≡ diff(AU_PH_GAP)` so
the residual-free accumulator identity holds to machine precision.

⭑ **DECLARED NORMALISATION** (the M5 STEP A idiom): the trend removed is a measurement choice and
is disclosed, not hidden in a coefficient.
⚠ **AND ITS COST IS PRE-REGISTERED AS A MEASUREMENT, NOT A KILL**: the twin's de-trended
house-price gap has decade-long swings while production's `dln_ph` law has effective AR root
`1 − lambda_ph = 0.816` (half-life ≈ 3.4q). **`res_AU_DLN_PH` will therefore be LARGE, and its
share of the variance is REPORTED.** A ported law that explains little of the twin's house-price
history is an honest finding about the object, not a failed port — and `dln_ph` carries `eps_ph` in
production precisely because production does not explain it either.

## §4 PREDICTIONS

| # | prediction |
|---|---|
| **P1** | 9 new endo ⇒ `endo` 210 → **219** *plus any preprocessor auxiliaries*; ⚠ **`aux` is NOT predicted unchanged** (§6 trap 12). `exo` 76 → **81** (5 residuals: `i_lh`, `tau_prop_gap`, `tau_stamp_gap`, `uc_trend`, `dln_ph`; `i_au`/`ph_eq`/`ph_gap`/`uc_h_gap` are **identities, residual-free**). `param` 530 → **545**. |
| **P2** | ⭐ **ARM 1 IS INERT: `diff_legs.py` reports 0 verdict changes and 0 sign flips.** Nothing outside the nine reads any of them until ARM 2. |
| **P3** | WALL 1 on every new state **< 1e-6**; the two pure identities (`i_au`, `ph_gap`) at **machine precision**. |
| **P4** | Check B **unmoved** (98.4 / 98.3, sign 32-32) — a LIVE-layer addition touching no companion. |
| **P5** | COVERAGE 65 → **74**/377; UNADJUDICATED 259 → **250**. |
| **P6** | ⚠ **DISCLOSED, NOT GATED**: `sd(res_AU_DLN_PH)` is reported as a share of `sd(AU_DLN_PH)`. **No threshold** — §3 says why. |

## §5 KILL CLAUSES

- **K1** a gate wall (stop-list 1): `pilot_gate` loses a wall; WALL 1 > 1e-6; SANE magnitude; nominal bounds; FX sign/phase; BK/PF fails.
- **K2** ⭐ **P2 FAILS** — a leg moves while nothing should read the new states. Then one of them reaches the model by a path this rule did not scope, and the step **stops until it is named**.
- **K3** the de-trended `AU_PH_GAP` is **not** materially less trended than the raw accumulation — asserted **on data, before the model runs** (control C2). That would mean the normalisation did nothing.
- ⛔ **NOT KILLS:** a large `res_AU_DLN_PH` (§3); a worse `TOTALGAP` (**G6**); ⛔ **G7 — nothing re-pinned, either direction.**

## §6 CONTROLS

- **C1 (inertness is real)** — grep the compiled joint model: every new state's occurrences must be accounted for **within the nine**; **no reader outside the set**. ⛔ Void if the grep cannot distinguish a leaf from a read state — checked against `AU_S_GAP` (22 occurrences) as the positive control, as at STEP `s_bar`.
- **C2 (the de-trend is load-bearing) — MUST FAIL for the raw series** — assert **on data before the model runs** that the RAW accumulated real house price has a large per-quarter drift and the DE-TRENDED one does not. If both look stationary the normalisation is a no-op and K3 fires.
- **C3 (freshness)** — the after-image's mtime newer than the snapshot before **any** diff is believed (§4 rule 2).
- **C4 (`omega_lh` really is 1)** — asserted against `model_object.json` at build time, because the whole justification for dropping the `i_10y` leg rests on it.

---

## §7 ⭐ STEP B, PRE-SCOPED HERE SO THE 100× IS NOT DISCOVERED DURING THE EDIT

STEP B repoints the twin's **LIVE** dwelling target from its `AU_I_GAP` substitute onto the real
object, and adds the house-price leg production carries and the twin does not:

```
  AU_IH_TARGET_tmp = AU_IH_O + a_ih_uc_w*AU_I_GAP     + a_ih_hd_w*AU_HD_GAP;                    % now
  AU_IH_TARGET_tmp = AU_IH_O + au_ih_uc *AU_UC_H_GAP  + a_ih_hd_w*AU_HD_GAP + au_ih_ph*AU_PH_GAP;  % STEP B
```

⛔⛔ **THE COEFFICIENT AND THE OBJECT MUST CHANGE TOGETHER, AND THIS IS THE COMPENSATING-PAIR
HAZARD IN ITS PUREST FORM.** `a_ih_uc_w` is a **hardcoded literal `-0.004966` in `dwelling.mod:217`**
and it is `a_ih_uc/100` — the `/100` exists **only** because it multiplies `AU_I_GAP`, which is
PERCENT. Production's `a_ih_uc = -0.4966` multiplies `uc_h_gap`, which is **FRACTION**. ⇒

| combination | result |
|---|---|
| `a_ih_uc_w` on `AU_UC_H_GAP` | ⛔ **100× UNDER-weighted** |
| `a_ih_uc` on `AU_I_GAP` | ⛔ **100× OVER-weighted** |
| ⭐ `a_ih_uc` on `AU_UC_H_GAP` | ✅ correct — **both change, or neither** |

⚠ **Nothing in the guard set would catch either error**: the magnitude stays sane, the sign is
unchanged, and it is not a belief object. The twin's own `dwelling.m:72` assert
(`a_ih_uc_w == au_ih_hat_i`) **must be re-read at STEP B** — it ties the substitute's scaling to the
satellite's `a_ih_i`, and it is a statement about the OLD object.

⭑ `a_ih_ph = 0.043390402075227` takes **NO bridge** — production's `ph_gap` and the twin's
`AU_PH_GAP` are both FRACTION, exactly as `a_ih_hd_w = a_ih_hd = 0.301` already is.
⛔ `a_ih_pnew*((p_IH_level − p_C_level)/100)` **stays ABSENT and disclosed**: it is the dwelling
DEFLATOR, which is **P69's own open question** and is not the house-price index — the driver warns
against conflating them, and both `p_IH_level` and `p_C_level` are among the seven deflator levels
measured absent from the twin.
