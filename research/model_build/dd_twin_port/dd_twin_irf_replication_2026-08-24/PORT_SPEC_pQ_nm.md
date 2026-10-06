# PORT SPEC — `pQ_nm` (the VA-price block) — STAGE 1 of `WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 | READ-ONLY stage: no MATLAB run, no file edited outside this one -->

Block: `pQ_nm`. Twin PAC host `AU_PQ` (`dd_twin/blocks/prices.mod:424`). Production PAC block
`pac_pQ_nm`, host `pQ_level_nm` (`dynare/au_pac.mod:2211`). Shared-core weight 66.2 %,
block-specific 33.8 %.

⛔ **The 33.8 % is NOT all `piQ_hat`.** The fan-out table names `piQ_hat` at 11.1 %; the other
block-specific state is **`pi_w_gap` at 17.8 %**, whose companion law is *also* unported and whose
parameters **do not exist in the compiled model at all**. This block therefore needs **TWO**
equation ports, not one. `[stated]` — weights computed below from `dynare/au_pac.mod:1033-1052,
1140, 1146, 1152`.

---

## 0. THE DIAGNOSIS THAT COMES FIRST (the brief's ⭑: five `scale` verdicts, one `SIGN`)

Check B run 2026-08-26, `pQ_nm` panel `[stated]`:

| twin state | production | twin EFF | production h | ratio | verdict |
|---|---|---|---|---|---|
| `AU_I_GAP` | `i_gap` | −0.000051 | −0.006684 | 0.0076 | scale |
| `AU_PIW_GAP` | `pi_w_gap` | 0.000004 | 0.053387 | 6.7e−5 | scale |
| `AU_PI_GAP` | `pi_au_gap` | 0.000001 | 0.020969 | 6.0e−5 | scale |
| `AU_U_GAP` | `u_gap` | −0.000044 | 0.024956 | −1.8e−3 | **SIGN** |
| `AU_Y_GAP` | `yhat_nm` | 0.000091 | 0.078815 | 1.2e−3 | scale |

**STATES PRESENT 61.8 % | REPRODUCED 0.0 % | SIGN 4/5.**

### 0.1 CAUSE 1 — an INSTRUMENT defect: Check B has no HOST-UNIT bridge, and `pQ_nm` is the only block that needs one

- Production's host is **`pQ_level_nm`, a PERCENT-class level**: `au_pac.mod:2211` writes
  `pQ_level_nm = pQ_level_nm(-1) + … + pac_expectation_pac_pQ_nm + … + pi_ss_au`, and `pi_ss_au`
  = 0.625 **%/q**. So `pac_expectation_pac_pQ_nm` is **percent per quarter**. `[stated]`
- The twin's host is `diff(log(AU_PQ)) = … + pac_expectation(pac_pq) + …`
  (`prices.mod:424`) — **fraction per quarter**. `[stated]`
- ⇒ every twin effective loading in this block is production's **divided by 100**, by
  construction and correctly.
- `check_belief_fidelity.py:78-79` carries `BRIDGE_CONST = {'u_gap': x100}` and
  `BRIDGE_PARAM = {'rKB_hat': x uc_k_ss}` — **and nothing keyed on the host**. `[stated]`
- The other five production hosts are log/fraction: `ln_c_level` (`c_hat` even writes explicit
  `/100` bridges for `i_gap`/`pi_au_gap`, `au_pac.mod:2140`), `diff(ln_ib_level_nm)` (:2229),
  `diff(ln_ih_level)` (:2186), `diff(ln_n_level_nm)` (:2257), `ln_ib_m_level`. **`pQ_nm` is the
  unique percent-class host of the six**, which is exactly why this defect has never bitten
  before. `[stated]`

**Arithmetic test of the hypothesis** (the brief's requirement — test the leading hypothesis
against the measured ratios, do not assert it):

| state | measured ratio | × 100 host bridge | residual factor |
|---|---|---|---|
| `i_gap` | 0.00763 | **0.763** | **1.31× — lands inside `RATIO_OK` (0.5, 2.0)** |
| `yhat_nm` | 1.158e−3 | 0.1158 | 8.6× |
| `u_gap` | −1.751e−3 | −0.1751 | 5.7×, still wrong sign |
| `pi_w_gap` | 6.66e−5 | 6.66e−3 | 150× |
| `pi_au_gap` | 6.01e−5 | 6.01e−3 | 166× |

⇒ the missing host bridge is **two of the two-to-four orders of magnitude**, it fully explains
`i_gap`, and it explains **none of the other four**. It is necessary and not sufficient. It also
**cannot** create or remove a sign disagreement (Check B's own stated limit 3: every bridge is
positive).

### 0.2 CAUSE 2 — a MODEL defect: the twin's companion is BLOCK-DIAGONAL

`dd_twin/model/consumption_joint.mod:970-986` `[stated]`: `pe_pq_component<j>` loads **only its
own state** — `component2` has `h_…_AU_PIW_GAP = 0.000814` and every other `h` exactly `0`;
`component3` only `AU_I_GAP = 0.2427`; `component4` only `AU_Y_GAP = 0.1238`; `component5` only
`AU_PI_GAP = 0.0180`; `component6` only `AU_U_GAP = 0.2080`. This is the §1.-97 / §1.-173(4)
diagonal-companion class. Each effective loading is therefore `w_S × h_SS` and nothing else.

Production's `h` collects **every route** a state has to `piQ_hat`. At the companion's own values
(`dynare/aux/aux_pQ_nm.mod`) the indirect routes dominate the direct ones:

**`yhat_nm`** (fraction), routes into `piQ_hat`:
```
direct                a_pQ_y                                          = +0.0430
via pi_au_gap→pi_w    kappa_pi*w_qn_nm * a_w_pi * a_pQ_w
                      = 5.1182*0.6043 * 0.35 * 0.4367                 = +0.4727   <-- 11x direct
via pi_au_gap direct  5.1182*0.6043 * a_pQ_pi                         = +0.0217
via u_gap→i_gap       okun*w_okun_nm * (-beta_u_belief) * a_pQ_i
                      = -0.1143*0.885216 * (-4.80) * (-0.021)         = -0.0102
via u_gap direct      -0.1143*0.885216 * a_pQ_u                       = +0.0021
                                                            TOTAL      ~ +0.529 = 12.3x direct
```
⇒ the measured 8.6× residual on `yhat_nm` is the diagonal companion. `[inferred, arithmetic shown]`

**`u_gap`** (fraction) — **this is the SIGN disagreement, and it is fully explained**:
```
via i_gap   (-beta_u_belief) * a_pQ_i = (-4.80)*(-0.021)  = +0.1008   <-- DOMINANT, POSITIVE
direct      a_pQ_u                                        = -0.0210
via pi_w    a_w_u * a_pQ_w = (-0.05)*(0.4367)             = -0.0218
                                                   TOTAL  = +0.0580   POSITIVE
```
Production's `h_pac_pQ_nm_var_u_gap_lag_1 = +0.0249558` is **positive** (`au_pac.mod:1047`)
`[stated]`. The twin has only the direct leg, so its loading is negative. **The sign
disagreement is caused by the missing `u_gap → i_gap` route, and the shared belief core
supplies exactly that route** (`belief_core_eqns.inc:37-39`,
`AU_I_GAP = … − bc_beta_u_belief*AU_U_GAP`, `bc_beta_u_belief = 0.048` on the twin's PERCENT
`AU_U_GAP` ≡ production's `4.80` on a FRACTION `u_gap` — identical, verified below).
**Prediction P4 below turns on this.** `[inferred, arithmetic shown]`

**`pi_w_gap`** — two compounding causes: (a) the diagonal companion strips the
`pi_au_gap`/`u_gap` forcing out of its law; (b) the twin's perceived AR speed was **estimated**
at `au_piw_ar_L1 = +0.0117101707` (`prices_block_report.txt:88`) against production's
`rho_pi_w_gap = 0.21`, and PAC's `h` is a power series in ρ with all-positive coefficients
(fitted from this block's own five minted `h` at five different ρ: h/ρ rises monotonically
0.0695 → 0.0861 → 0.169 → 0.226 → 0.248). A near-white state predicts nothing, so it mints
`h = 0.000814` — 22× below the `h ≈ 0.018` its own ρ = 0.21 would give. `[inferred]`

### 0.3 CAUSE 3 — the missing `rho_pQ_aux` partial adjustment

Design II's composite is **contemporaneous**: `AU_PQ_TARGET = AU_PQ_O + Σ w_j·S_j`
(`prices.mod:398`). Production's target **partially adjusts**: `piQ_hat = 0.334·piQ_hat(-1) + …`.
The twin's long-run target response to any forcing is therefore `1−ρ = 0.666` of production's,
i.e. **1.5015× too small** before discounting — the block's own S-3(a) disclosure
(`prices_block_report.txt:70-74`). This is the same defect M2 Amendment 3 fixed on `var_ib`
(§1.-173: *"adding the right TERM in the wrong STRUCTURE is not a port"*).

### 0.4 VERDICT

**A port that adds states without fixing the near-zero loadings will not move REPRODUCED off
0.0 %, and neither will fixing the loadings without the instrument's host bridge.** All three
causes must be paid: the target law as an EQUATION (0.3), the shared core to make the companion
non-diagonal (0.2), and a per-block host-unit bridge in Check B (0.1). Items 1–7 below specify
the first two; item 7's prerequisite `PRE-1` specifies the third.

---

## 1. THE TARGET LAW VERBATIM, WITH COMPILED VALUES

### 1.1 `var_piQ_hat` — `dynare/aux/aux_pQ_nm.mod:211-212`

```
    // piQ_hat auxiliary projection (the trend_component target for the PAC)
    [name = 'var_piQ_hat']
    piQ_hat = rho_pQ_aux*piQ_hat(-1) + a_pQ_y*yhat_nm(-1) + a_pQ_i*i_gap(-1)
            + a_pQ_pi*pi_au_gap(-1) + a_pQ_u*u_gap(-1) + a_pQ_w*pi_w_gap(-1)
            + a_pQ_GST*tau_GST_gap(-1) + eps_var_pQ;
```

Compiled values, from `python3 dynare/aux/model_facts.py <name>` (never grepped) `[stated]`:

| parameter | compiled value | assigned |
|---|---|---|
| `rho_pQ_aux` | **0.334** | `au_pac.mod:3957` |
| `a_pQ_y` | **0.043** | `au_pac.mod:3958` |
| `a_pQ_i` | **−0.021** | `au_pac.mod:3959` |
| `a_pQ_pi` | **0.007** | `au_pac.mod:3960` |
| `a_pQ_u` | **−0.021** | `au_pac.mod:3961` |
| `a_pQ_w` | **0.4367** | `au_pac.mod:3949` |
| `a_pQ_GST` | **0.05** | `au_pac.mod:985` |

**DEAD LEGS AT PRODUCTION'S OWN VALUES: NONE.** Every one of the seven coefficients is non-zero.
⚠ This is the opposite of dwelling, where `a_ih_i = a_ih_pi = a_ih_u = 0` and three legs must
*not* be written. Here **nothing may be dropped as decoration** — every omission below is a
blocker, and is named as one.

**LEGS READING OBJECTS THE TWIN DOES NOT CARRY:**

| leg | object | status | milestone that owns it |
|---|---|---|---|
| `a_pQ_GST*tau_GST_gap(-1)` | GST tax gap | **BLOCKER** | **DATA** — no GST or tax-rate series exists in `data/manual_data_quarterly.csv` or `dd_twin/data/build_dbase.m` (`prices.mod:29-31`, standing disclosure). Worth **4.84 %** of `|h_pac_pQ_nm|`. |

Every other leg's object exists: `AU_Y_GAP`, `AU_I_GAP`, `AU_PI_GAP`, `AU_U_GAP` come from the
shared core; `AU_PIW_GAP` is already a twin state (`build_dbase.m:198`).

⚠ **`yhat_nm` is a DISCLOSED SUBSTITUTION, not a port.** The twin has one activity gap,
`AU_Y_GAP = log(AU_YER) − AU_YSTAR_L` (`build_dbase.m:489`), the **aggregate** gap; production's
belief object is the **non-mining market** gap. `belief_core_decl.inc:19-20` already records this
substitution 1:1 with **no rescale**, and M3 replaces it. See §2.3 — this contradicts an existing
twin coefficient and the contradiction must be resolved in this port.

### 1.2 `var_pi_w_gap` — `dynare/aux/aux_pQ_nm.mod:203-204` — THE SECOND EQUATION PORT (17.8 %)

```
    // Wage inflation gap reduced form (agents' belief)
    [name = 'var_pi_w_gap']
    pi_w_gap = rho_pi_w_gap*pi_w_gap(-1) + a_w_pi*pi_au_gap(-1) + a_w_u*u_gap(-1) + eps_pi_w;
```
with, at `aux_pQ_nm.mod:96`:
```
rho_pi_w_gap    =  0.21;        a_w_pi          = 0.35;         a_w_u           = -0.05;
```

⛔⛔ **THESE THREE PARAMETERS ARE NOT IN THE COMPILED MODEL.**
`python3 dynare/aux/model_facts.py rho_pi_w_gap` → *"not a parameter, variable or shock in the
compiled model"*; same for `a_w_pi` and `a_w_u` `[stated]`. They are **companion-only** — the aux
file's own comment says so (*"agents' belief — no production override"*). `pi_w_gap` itself IS
compiled (`au_pac.mod:2268`, `pi_w_gap = pi_w − pibar_au`), but its **live** law is the wage
Phillips curve, not this reduced form. `grep -l pi_w_gap dynare/aux/aux_*.mod` returns
**`aux_pQ_nm.mod` only** `[stated]` — it is block-specific, correctly absent from the shared core,
and `make_belief_core.py` *could not* emit it (it errors rather than defaulting on a parameter
missing from `model_object.json`).

**Consequence for the implementer:** these three values must be **typed as literals with a
`file:line` citation**, which violates the twin's "never type a ported number" convention for the
only reason that permits it — the number is not in `model_object.json` to be read. It must
therefore be made **self-asserting** (see the exact guard in §5.4).

### 1.3 `var_tau_GST_gap` — `aux_pQ_nm.mod:207-208` — NOT PORTED

`tau_GST_gap = rho_tau_GST*tau_GST_gap(-1) + eps_tau_GST`, `rho_tau_GST = 0.90` **is** compiled
(`au_pac.mod:4079`). The blocker is the **series**, not the law. **DATA.** Do not substitute.

### 1.4 The full production companion, state by state, against twin availability

`h` shares are `|h| / Σ|h|` with `Σ|h| = 0.29927` over `au_pac.mod:1033-1052, 1140, 1146, 1152`.

| production state | `h` | share | twin object | status |
|---|---|---|---|---|
| `yhat_nm` | +0.0788148 | **26.34 %** | `AU_Y_GAP` (core) | PRESENT (substituted, disclosed) |
| `pi_w_gap` | +0.0533871 | **17.84 %** | `AU_PIW_GAP` | PRESENT — needs §1.2 law port |
| `piQ_hat` | +0.0332476 | **11.11 %** | `AU_PQ_HAT` (**new**) | PRESENT — needs §1.1 law port |
| `u_gap` | +0.0249558 | 8.34 % | `AU_U_GAP` (core) | PRESENT |
| `pi_au_gap` | +0.0209691 | 7.01 % | `AU_PI_GAP` (core) | PRESENT |
| `yhat_nmk_gap` | +0.0154527 | 5.16 % | — | **M3** (non-market public VA) |
| `tau_GST_gap` | +0.0144757 | 4.84 % | — | **DATA** |
| `yhat_dw_gap` | +0.0139809 | 4.67 % | — | **M3** (dwellings VA) |
| `q_m_gap` | +0.0134883 | 4.51 % | `AU_QM_GAP` (core) | **DEAD-ENDED — see §4.3** |
| `s_gap_lag` | −0.0103513 | 3.46 % | `AU_S_GAP_LAG` (core) | **DEAD-ENDED — M4** |
| `s_gap` | +0.0084855 | 2.84 % | `AU_S_GAP` (core) | **DEAD-ENDED — M4** |
| `i_gap` | −0.0066837 | 2.23 % | `AU_I_GAP` (core) | PRESENT |
| `yhat_us` | +0.0020844 | 0.70 % | `AU_YHAT_US` (core) | PRESENT |
| `g_gap` | +0.0019221 | 0.64 % | `AU_G_GAP` (core) | PRESENT |
| `pibar_au` | −0.0005546 | 0.19 % | `AU_PIBAR` (core) | **DEAD-ENDED — M4/DATA** |
| `pi_m` | +0.0003194 | 0.11 % | — | **M4** (import prices) |
| `dln_pcom` | +0.0000888 | 0.03 % | `AU_DPCOM` (core) | PRESENT (below Check B's `H_FLOOR`) |
| `i_gap_lag` | 0 | 0 | `AU_I_GAP_LAG` (core) | exactly 0 both sides (`a2_i = 0`) ✓ |
| `ibar`,`pibar_us`,`pi_us_gap` | 0 | 0 | — | exactly 0 — core's WEIGHTLESS exclusions, consistent |
| `piQ` | −0.0000054 | 0.002 % | — | **DATA** (below floor) |

**What the twin can reach: 74.24 %. Structurally blocked: 25.76 %** (M3 9.83 %, DATA 4.84 %,
M4 3.57 %, plus the 11.0 % dead-ended set of §4.3 which is M3/M4 in substance).

---

## 2. THE UNIT BRIDGE FOR EVERY TERM, DERIVED

### 2.1 The two class facts this block turns on

- **Production's `piQ_hat` is PERCENT class.** It is error-corrected against `pQ_level_nm_cyc`
  (`au_pac.mod:2211`), the de-drifted **percent** VA price level (`:2219`), and its forcing
  `a_pQ_w*pi_w_gap` uses `pi_w_gap` in **%/q**. `[stated]`
- **The twin's `AU_PQ_TARGET` is FRACTION class.** It is error-corrected against
  `log(AU_PQ(-1))` (`prices.mod:424`). `[stated]`

⇒ **one visible `×0.01` is required between `AU_PQ_HAT` and the composite target.** The
recommended encoding puts `AU_PQ_HAT` in **production's own PERCENT units** so the ported
equation reads verbatim, and carries the single class bridge at the composite weight
`au_pq_hat_w = 0.01`. Rationale: it minimises the number of bridges from five to two, and the
doctrine's requirement is that a cross-class coupling be **visible**, not that it be smeared.

⚠ **The rejected alternative, and why it is rejected — this matters because it scores better.**
Declaring `AU_PQ_HAT` directly in fraction units (all five forcing coefficients `/100`, composite
weight `1.0`) would make Check B's `AU_PQ_HAT → piQ_hat` row read `ratio ≈ 1.0` **with no
instrument fix at all**, because PAC's `h` on a component whose weight is 1 is the scale-free
operator `PAC-op(ρ)` and is therefore identical on both sides regardless of units. That is a
**better score obtained by hiding a real 100× class difference in the state's definition**, and
it would leave every *other* row still 100× small — i.e. a row that passes by construction rather
than by fidelity. Register §1.-164 is the ruling against tuning to a scoreboard. **Use the
percent encoding and fix the instrument.**

### 2.2 Term-by-term derivation, `AU_PQ_HAT` in PERCENT

| production term | twin term | bridge | derivation |
|---|---|---|---|
| `rho_pQ_aux*piQ_hat(-1)` | `au_pq_hat_rho*AU_PQ_HAT(-1)` = `0.334` | **none** | percent → percent, same object |
| `a_pQ_y*yhat_nm(-1)` | `au_pq_hat_y*AU_Y_GAP(-1)` = **`0.043`** | **none** | `yhat_nm` FRACTION, `AU_Y_GAP` FRACTION (`build_dbase.m:489`). Coefficient is percent-of-price-level per unit fraction; unchanged. ⚠ See §2.3 — **no `/w_qn_nm`.** |
| `a_pQ_i*i_gap(-1)` | `au_pq_hat_i*AU_I_GAP(-1)` = **`−0.021`** | **none** | production `i_gap` %/q; twin `AU_I_GAP` = `i_nom_q − AU_IBAR`, %/q (`build_dbase.m:279`). Same class. |
| `a_pQ_pi*pi_au_gap(-1)` | `au_pq_hat_pi*AU_PI_GAP(-1)` = **`0.007`** | **none** | both %/q (`build_dbase.m:280`) |
| `a_pQ_u*u_gap(-1)` | `au_pq_hat_u*AU_U_GAP(-1)` = **`−0.00021`** | **`/100`, VISIBLE** | production `u_gap` FRACTION (CLAUDE.md two-unit-classes); twin `AU_U_GAP = AU_U − AU_UBAR`, **pp** (`build_dbase.m:419`). `a_pQ_u·u_gap = a_pQ_u·(AU_U_GAP/100)` ⇒ `−0.021/100 = −2.1e−4`. |
| `a_pQ_w*pi_w_gap(-1)` | `au_pq_hat_piw*AU_PIW_GAP(-1)` = **`0.4367`** | **none** | production `pi_w_gap = pi_w − pibar_au`, %/q (`au_pac.mod:2268`); twin `AU_PIW_GAP` is `100*(dlog W − d PROD_TR) − AU_PIBAR`, %/q (`prices.mod:367`, `build_dbase.m:198`). Same class. |
| `a_pQ_GST*tau_GST_gap(-1)` | — | — | DATA blocker; not written. |
| — (composite entry) | `au_pq_hat_w*AU_PQ_HAT` = **`0.01`** | **`/100`, VISIBLE** | production `piQ_hat` PERCENT vs twin target FRACTION (§2.1). This is the **only** place the host/target class difference appears. |

`var_pi_w_gap` (§1.2), same treatment:

| production term | twin term | bridge | derivation |
|---|---|---|---|
| `rho_pi_w_gap*pi_w_gap(-1)` | `au_piw_rho*AU_PIW_GAP(-1)` = `0.21` | none | %/q both sides |
| `a_w_pi*pi_au_gap(-1)` | `au_piw_pi*AU_PI_GAP(-1)` = `0.35` | none | %/q both sides |
| `a_w_u*u_gap(-1)` | `au_piw_u*AU_U_GAP(-1)` = **`−0.0005`** | **`/100`, VISIBLE** | `a_w_u·u_gap = −0.05·(AU_U_GAP/100)` |

⚠ **`rKB_hat` does not appear anywhere in this block's belief layer.** `AU_RKB_GAP` enters only
the *host*, as `au_pq_uck_sr*diff(AU_RKB_GAP)` (`prices.mod:430`), which is not a companion
member and not a PAC component. The §1.-163 `×uc_k_ss`-never-`×100` trap therefore **does not
arise here**, and no `uc_k_ss` bridge may be introduced. `[stated]`

### 2.3 ⭑ A BRIDGE THE TWIN CURRENTLY CARRIES THAT THE BELIEF FORM DOES NOT LICENSE

`prices.m:47` sets `a_pQ_y_w = a_pQ_y / w_qn_nm / 100`, justified at `prices.mod:280-283` as
*"Production loads `a_pQ_y*(yhat_nm_dem/w_qn_nm)` … The `/w_qn_nm` converts the aggregate gap to
a non-mining one"*. Two things are wrong with that for **this** port:

1. **`yhat_nm_dem/w_qn_nm` is the LIVE form's object, not the belief form's.** The mint sees
   `aux_pQ_nm.mod:212`, which writes `a_pQ_y*yhat_nm(-1)` — **raw, no division**. `[stated]`
2. **`yhat_nm_dem` is already share-scaled.** `au_pac.mod:3156`:
   `yhat_nm_dem = ln_Q_nm_dem − w_qn_nm*ln_QN_nm − …`. Dividing by `w_qn_nm` *un-scales* it back
   to `yhat_nm`'s own units. It is a re-expression, **not** an aggregate→non-mining conversion.
   Applying it to the twin's own-units `AU_Y_GAP` multiplies the leg by `1/0.583 = 1.7153`.

`belief_core_decl.inc:19-20` states the core's own convention for exactly this substitution:
*"`b_yhat_nm -> AU_Y_GAP` … 1:1 … M3 replaces it"* — **no rescale**. `[stated]`

⇒ **the ported `au_pq_hat_y` is `a_pQ_y` RAW = 0.043**, and the `/w_qn_nm` is retired from the
belief layer with the components it belonged to. `[inferred, from both files]`

**SCOPED OUT, recorded, not fixed here:** the *host* leg `au_pq_ygap_sr = b2_pQ/w_qn_nm/100`
(`prices.m:60`) reads the same argument and is open to the same objection — but it is a HOST leg
(`au_pac.mod:2211`, `(yhat_nm_dem/w_qn_nm)*b2_pQ`), landed under rule P55, and this spec is a
belief-layer port. **Do not touch it in this step.** Recorded so it is not lost.

---

## 3. THE BELIEF-VS-LIVE SPLIT

### 3.1 `piQ_hat` — the two forms, compared line by line

| | form | file:line |
|---|---|---|
| BELIEF (what the MINT must see) | `piQ_hat = rho_pQ_aux*piQ_hat(-1) + a_pQ_y*`**`yhat_nm(-1)`**` + a_pQ_i*i_gap(-1) + a_pQ_pi*pi_au_gap(-1) + a_pQ_u*u_gap(-1) + a_pQ_w*pi_w_gap(-1) + a_pQ_GST*tau_GST_gap(-1) + eps_var_pQ` | `aux_pQ_nm.mod:211-212` |
| LIVE (what the JOINT model runs) | `piQ_hat = rho_pQ_aux*piQ_hat(-1) + `**`(yhat_nm_dem(-1)/w_qn_nm)`**`*a_pQ_y + i_gap(-1)*a_pQ_i + pi_au_gap(-1)*a_pQ_pi + u_gap(-1)*a_pQ_u + pi_w_gap(-1)*a_pQ_w + tau_GST_gap(-1)*a_pQ_GST + eps_var_pQ` | `au_pac.mod:2120-2121` |

**Every coefficient, the AR term, and the shock name are identical. The ONE difference is the
activity object: the belief-VAR state `yhat_nm` versus the demand-side gap `yhat_nm_dem/w_qn_nm`.
The twin has exactly one object, `AU_Y_GAP`, standing in for both** (§2.3, and
`belief_core_decl.inc:19`). `[stated, from both files]`

⇒ **in the twin's namespace the belief and live forms are IDENTICAL, and NO Zimic rename is
required for `AU_PQ_HAT` or for `AU_PQ_TARGET`.** Do not add one out of caution — the brief asks
for this to be proved from both files rather than defended, and the proof is the table above.
The disclosure that comes with it: the twin **cannot** represent production's belief/live wedge
on this object, and M3 (which builds `yhat_nm_dem`) is what would restore it.

⚠ **Consequence, stated so it is not discovered later:** because there is no rename,
`AU_PQ_HAT` must still reach the joint model, and it reaches it by **cherrypick** (§4.1), not by
rename. These are different mechanisms and dwelling's diff uses both — `AU_IH_HAT` was
cherrypicked plain, `AU_IH_TARGET_LIVE` was renamed (`CORE_proof/dwelling.m.ported:211`,
`dwelling.mod.ported:254`).

### 3.2 `pi_w_gap` — the split ALREADY EXISTS and must be PRESERVED EXACTLY

`prices.mod:357-367` already carries the P50 pair `[name='AU_PIW_GAP']` (perceived, seen by the
mint) and `[name='AU_PIW_LIVE', rename='AU_PIW_tmp->AU_PIW_GAP']` (realized, cherrypicked).
`[stated]` The §1.2 port **replaces the body of the perceived law only**:

```
  [name='AU_PIW_GAP']
  AU_PIW_GAP = au_piw_rho*AU_PIW_GAP(-1) + au_piw_pi*AU_PI_GAP(-1)
             + au_piw_u*AU_U_GAP(-1) + res_AU_PIW_GAP;
```
The `AU_PIW_LIVE` equation, its rename tag, and its place in the cherrypick list are **unchanged**.
This is the exact shape of production's own split: the companion's `var_pi_w_gap` reduced form
versus the live wage Phillips curve at `au_pac.mod:2268`.

### 3.3 The shared core — NONE of it may be cherrypicked

`belief_core_eqns.inc:23-27` states the rule and the reason (`au_pac.mod:2072`, the insulated
belief VAR; §1.-173's two reversals). The joint model must keep its live laws:
`AU_I_GAP`/`AU_I_GAP_LAG`/`AU_PI_GAP`/`AU_PIBAR` from `policy.m:251`; `AU_Y_GAP`/`AU_U_GAP` from
the supply block's identities; `AU_S_GAP`, `AU_QM_GAP`, `AU_YHAT_US`, `AU_DPCOM` from their own
blocks. `[stated]` P49's measurement (consumption +3.35 % @Q60 when a belief target leaked into
the live one, `consumption.mod:291-297`) is the cost of getting this backwards.

---

## 4. THE CHERRYPICK DECISION FOR EVERY NEW STATE

### 4.1 `AU_PQ_HAT` — **CHERRYPICK**

Its companion law is its **only** law: the twin has no live `piQ_hat` anywhere
(`grep -c "name='AU_PQ_HAT'" dd_twin/model/consumption_joint.mod` = 0 today, and nothing else
defines it). This is the `AU_IH_HAT` / `AU_YH_RATIO` case exactly. Left out, `aggregate()`
resolves it exogenous-from-dbase and the target — 11.11 % of production's weight plus the
partial-adjustment structure that carries the *other* legs — is dead while every wall stays green.

**Exact edit, `dd_twin/blocks/prices.m:399-400`:**
```matlab
cherrypick('prices', fullfile('..', 'simulation', 'estimation', 'prices'), ...
    {'AU_PRICE_PAC', 'AU_PRICE_TARGET', 'AU_PQ_TARGET', 'AU_PIW_LIVE', 'AU_PQ_HAT'}, false);
```
(`AU_PQ_HAT` appended; nothing removed. `AU_PIW_LIVE` stays — §3.2.)

### 4.2 `AU_PIW_GAP` — **DO NOT CHANGE** (already cherrypicked as `AU_PIW_LIVE`)

It has a live law (the renamed identity) which the joint model must keep. §3.2.

### 4.3 The twelve shared-core states — **DO NOT CHERRYPICK**, and **FOUR MUST NOT BE COMPANION MEMBERS EITHER**

⛔ **This is the finding the brief's "diagnose before proposing" instruction is for, and it is
derived, not assumed.** Trace every route from each core state to `AU_PQ_HAT` through
`belief_core_eqns.inc` + the two ported laws:

| core state | route to the target | verdict |
|---|---|---|
| `AU_Y_GAP` | direct `au_pq_hat_y`; via `AU_PI_GAP`, via `AU_U_GAP`→`AU_I_GAP` | **LIVE** |
| `AU_I_GAP` | direct `au_pq_hat_i`; via `AU_Y_GAP` (`−bc_sigma_q`) | **LIVE** |
| `AU_PI_GAP` | direct; via `AU_PIW_GAP` (`au_piw_pi`); via `AU_I_GAP`, `AU_Y_GAP` | **LIVE** |
| `AU_U_GAP` | direct; via `AU_I_GAP` (`−bc_beta_u_belief`); via `AU_PIW_GAP` (`au_piw_u`) | **LIVE** |
| `AU_G_GAP` | via `AU_Y_GAP` (`bc_phi_g_belief`) | **LIVE** |
| `AU_YHAT_US` | via `AU_Y_GAP` (`bc_delta`) | **LIVE** |
| `AU_DPCOM` | via `AU_PI_GAP` (`bc_gamma_oil_belief`) | **LIVE** (below Check B's floor) |
| `AU_I_GAP_LAG` | via `AU_I_GAP` at `bc_a2_i = 0` ⇒ none | inert, but production's `h` is **exactly 0** too — consistent, keep as a member |
| **`AU_QM_GAP`** | nothing loads it. Production's routes are `kappa_pi*w_qn_m*q_m_gap` and `okun_coeff*w_okun_m*q_m_gap`; the core's **aggregate substitution** collapses both four-sector combos onto `AU_Y_GAP` (`belief_core_eqns.inc:44-52, 54-56`) | **DEAD-ENDED — 4.51 %, M3** |
| **`AU_S_GAP`** | production's only route is `var_pi_m`'s `b_pm_s_belief*(s_gap(-1)−s_gap_lag(-1))` (`aux_pQ_nm.mod:197`); `pi_m` is not emitted (`belief_core_decl.inc:11`) | **DEAD-ENDED — 2.84 %, M4** |
| **`AU_S_GAP_LAG`** | same | **DEAD-ENDED — 3.46 %, M4** |
| **`AU_PIBAR`** | production's routes are `alpha_pc*(piQ−pibar_au)` and `beta_pc_m*(pi_m−pibar_au)`; the core drops both (`belief_core_eqns.inc:47-49`) | **DEAD-ENDED — 0.19 %, M4 + DATA** |

**Confirmed against the dwelling proof:** its README lists exactly six non-zero cross-state
loadings — `AU_Y_GAP`, `AU_I_GAP`, `AU_PI_GAP`, `AU_U_GAP`, `AU_G_GAP`, `AU_YHAT_US` — and
`AU_QM_GAP`, `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_DPCOM`, `AU_PIBAR` are absent from it. `[stated]`

⇒ **Declare the eleven live/consistent states as `var_model` members and OMIT the four
dead-ended ones.** Including them mints a column of exact zeros — the wired-and-weightless class
Check J and WALL 6 exist to catch, and the class Check B just found live in mining's belief layer.
Their weight is recorded as **MISSING with a named milestone**, which is the honest verdict, not
as **INERT**, which would read as a defect the twin created.

⚠ **This departs from the dwelling template, which listed all twelve.** The departure is
deliberate and its cost is stated: it lowers this block's `STATES PRESENT` by 11.0 pp (85.2 % →
74.2 %) in exchange for a clean `wrong-signed` count. **It also changes the ratchet arithmetic —
see P6 and RISK R4.** If the fan-out prefers template consistency over doctrine, the alternative
is spelled out in P6's variant, and it will fail the ratchet unless the ratchet learns to exclude
adjudicated `INERT(exp)` rows from its `disagree` count.

**Exact `var_model` edit, replacing `prices.mod:315`:**
```
var_model(model_name = esat_pq, structural, eqtags = [
    'AU_PQ_O', 'AU_PIW_GAP', 'AU_PQ_HAT',
    'AU_Y_GAP', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP',
    'AU_G_GAP', 'AU_YHAT_US', 'AU_DPCOM']);
```
⚠ **`structural` is NOT optional and the current line does not have it.** The core's laws are
contemporaneously triangular — `AU_U_GAP` loads `AU_Y_GAP` at time *t*
(`belief_core_eqns.inc:56`) and `AU_I_GAP` loads `AU_U_GAP` at time *t* (`:39`) — which is a
structural VAR (production's own `A0`, `aux_pQ_nm.mod:166,175`). The ported `var_model` in
`CORE_proof/dwelling.mod.ported:174` adds it for the same reason. Omitting it silently changes
what the mint solves. `[stated]`

---

## 5. DBASE HISTORY

Dynare's PAC NLS reads a series for **every** `var_model` member
(`pac.estimate.init` → `dynamic_set_auxiliary_series`); a member with no history dies with a bare
`dseries::subsref: Unknown public method` (`belief_core_dbase.m:5-8`). `[stated]`

| member | history today | action |
|---|---|---|
| `AU_PQ_O` | built by `dbase.AU_PQ_tmp = log(dbase.AU_PQ)` + `dyn_ols` (`prices.m:34,84`) | unchanged |
| `AU_PIW_GAP` | `build_dbase.m:198` | unchanged (the ported law changes the mint, not the series) |
| `AU_Y_GAP`,`AU_I_GAP`,`AU_PI_GAP`,`AU_U_GAP`,`AU_YHAT_US`,`AU_DPCOM` | `build_dbase.m` (`:489,279,280,419,312,640`) | unchanged |
| `AU_G_GAP` | **absent** from `build_dbase.m` | built by `belief_core_dbase.m:29-41` — **call it** (§5.2) |
| `AU_I_GAP_LAG` | built on the dbase by `consumption.m:155` / `policy.m:45` and saved | ⚠ **verify, §5.3** |
| **`AU_PQ_HAT`** | **does not exist** | **construct, §5.1** |

### 5.1 `AU_PQ_HAT` — run the state's OWN LAW on observed forcing

Modelled on `CORE_proof/dwelling.m.ported:44-58` (the `AU_IH_HAT` construction). Insert in
`prices.m` after `pprod` is defined and before the first `dyn_ols`:

```matlab
% ---- AU_PQ_HAT is a CONSTRUCTED companion state: PAC's NLS needs a history, and a zero
% series would mint a loading of exactly zero (belief_core_dbase.m's rule). Run production's
% own var_piQ_hat (aux_pQ_nm.mod:212) on the twin's observed forcing. PERCENT class, SS = 0.
rho_pqh = pprod('rho_pQ_aux');  ay_pqh = pprod('a_pQ_y');    ai_pqh = pprod('a_pQ_i');
api_pqh = pprod('a_pQ_pi');     au_pqh = pprod('a_pQ_u')/100;  aw_pqh = pprod('a_pQ_w');
Y  = dbase.AU_Y_GAP.data;   I  = dbase.AU_I_GAP.data;   P  = dbase.AU_PI_GAP.data;
U  = dbase.AU_U_GAP.data;   W  = dbase.AU_PIW_GAP.data;
fin = isfinite(Y) & isfinite(I) & isfinite(P) & isfinite(U) & isfinite(W);
x   = nan(size(Y));
i0  = find(fin, 1);
x(1:i0) = 0;                     % piQ_hat's SS is 0 (a de-trended price gap) — NOT the
                                 % dwelling seed f(i0), because that object has no zero SS
for t = i0+1:numel(Y)
    if fin(t-1)
        x(t) = rho_pqh*x(t-1) + ay_pqh*Y(t-1) + ai_pqh*I(t-1) + api_pqh*P(t-1) ...
             + au_pqh*U(t-1) + aw_pqh*W(t-1);
    else
        x(t) = rho_pqh*x(t-1);
    end
end
dbase.AU_PQ_HAT = dseries(x, dbase.dates(1), 'AU_PQ_HAT');
assert(std(dbase.AU_PQ_HAT.data(isfinite(dbase.AU_PQ_HAT.data))) > 0, ...
    'AU_PQ_HAT has no variation — it would mint a loading of exactly zero');
```
⚠ The `a_pQ_GST` leg is **absent from the construction as well as from the equation** — the
history must be generated by the law the model carries, not by a richer one, or the mint fits an
`h` to a series the model cannot reproduce.

### 5.2 The core call

Add, next to the core coefficient assertion (§5.4):
```matlab
dbase = belief_core_dbase(dbase, pprod);
```
This builds `AU_G_GAP` and asserts it varies. `AU_S_GAP_LAG` is also built there; harmless, and it
is not a member here (§4.3).

### 5.3 ⚠ `AU_I_GAP_LAG` — a run-order dependency, not a construction

It is put on the dbase by `consumption.m:155` and `policy.m:45` and persists through
`dbase.save`. `belief_core_dbase.m` does **not** build it. `[stated]` If `prices` is ever run
before `consumption`/`policy` on a fresh dbase, the block dies at NLS. **Add a precondition
assert** rather than a construction (the state has a live law elsewhere and must not be rebuilt
here):
```matlab
assert(ismember('AU_I_GAP_LAG', dbase.name), ...
    'prices: AU_I_GAP_LAG is not on the dbase — run consumption/policy first, or teach belief_core_dbase to build it');
```
Recommend the permanent fix go in `belief_core_dbase.m` (it is a shared-core member, and all five
fan-out blocks inherit the same exposure) — **but that is a shared-file edit, not this block's
call.** Recorded for the fan-out owner.

### 5.4 The self-asserting guards on the two coefficient sources

```matlab
% (a) the SHARED CORE's generated literals still match the compiled model (dwelling's pattern)
bc_ok = abs(pval('bc_a1_i') - pprod('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - pprod('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - pprod('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - pprod('okun_coeff')*(pprod('w_okun_m')+pprod('w_okun_nm')+pprod('w_okun_nmk'))*100) < 1e-12;
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled model — regenerate with make_belief_core.py');

% (b) var_pi_w_gap's three coefficients are COMPANION-ONLY (aux_pQ_nm.mod:96) and are NOT in
% model_object.json, so they are typed here with a citation. The guard is that they must STAY
% absent: if production ever compiles them, this block must read them instead of shipping a
% stale literal. Staleness is this repo's dominant failure mode; a typed number that cannot
% notice it has been superseded is the exact hazard.
pnames = {PJ.param.name};
assert(~any(ismember({'rho_pi_w_gap','a_w_pi','a_w_u'}, pnames)), ...
    ['prices: rho_pi_w_gap / a_w_pi / a_w_u now EXIST in the compiled model — the typed ' ...
     'literals from aux_pQ_nm.mod:96 are no longer authoritative. Read them via pprod().']);
```

---

## 6. `pe_eval_names.m` CONSEQUENCES

**The rule** (`pe_eval_names.m:1-15`): the list holds **definitional/derived** series that
`equation.evaluate` builds from pieces already on the database — the `pe_*` component
auxiliaries, the composite **target** variables, and lag helpers. **An AR state must NOT be
listed even though it must be observed**; an AR state gets a dbase history (§5), not an
`equation.evaluate` entry.

Current line 20 (`prices`' contribution) plus the stray `'pe_pq_ygap'` on line 21 `[stated]`:
```
         'pe_pq_o', 'pe_pq_piw', 'pe_pq_igap', 'pe_pq_pigap', 'pe_pq_ugap', 'AU_PQ_TARGET', ...
         'pe_n_o', 'pe_n_ygap', 'AU_N_TARGET', 'pe_pq_ygap', ...
```
**After the port:**
```
         'pe_pq_o', 'pe_pq_hat', 'AU_PQ_TARGET', ...
         'pe_n_o', 'pe_n_ygap', 'AU_N_TARGET', ...
```

| name | action | justification against the rule |
|---|---|---|
| `pe_pq_o` | **stays** | the `dd` component auxiliary; definitional, unchanged |
| `pe_pq_piw` | **removed** | its component is gone — the target law replaces the five loose `ll` legs |
| `pe_pq_igap` | **removed** | idem |
| `pe_pq_pigap` | **removed** | idem |
| `pe_pq_ugap` | **removed** | idem |
| `pe_pq_ygap` | **removed** | idem (⚠ it sits on line 21, out of the block's group — easy to miss) |
| `pe_pq_hat` | **added**, immediately after `pe_pq_o` | the new `ll` component auxiliary; definitional, and **the evaluate ORDER is load-bearing** (`pe_eval_names.m:14`) — components before their target |
| `AU_PQ_TARGET` | **stays**, after `pe_pq_hat` | the composite target variable |
| **`AU_PQ_HAT`** | **MUST NOT BE ADDED** | it is an **AR state**, not a definitional series. It is observed via §5.1's dbase construction. Adding it here would ask `equation.evaluate` to rebuild a state from its own lag — the rule's named prohibition. |
| **no core state** (`AU_Y_GAP`, `AU_I_GAP`, `AU_PI_GAP`, `AU_U_GAP`, `AU_G_GAP`, `AU_YHAT_US`, `AU_DPCOM`) | **MUST NOT BE ADDED** | all AR states; all already on the dbase |
| `AU_I_GAP_LAG` (line 16) | **stays untouched** | it is consumption's entry, and it *is* definitional (`AU_I_GAP_LAG = AU_I_GAP(-1)`) |

⚠ **Both callers read this list** (`pilot_gate.m`, `twin_baseline.m`). The §1.-90 state-port
attempt died at `calibrateresiduals` because two hardcoded copies drifted; do not re-introduce a
copy.

**Companion edit to `dd_twin/gates/pilot_gate.m:291-295`** (WALL 6's hand-maintained table — the
dwelling diff carries the same warning: *"this table is hand-maintained and MUST follow a block's
component set, or WALL 6 tests a component that no longer exists and the pilot dies in `pval()`"*):
```matlab
  'prices',      'h_pac_pq',          'AU_PQ_O',      {{'component2','AU_PQ_HAT','au_pq_hat_w'}}; ...
```

---

## 7. NUMBERED FALSIFIABLE PREDICTIONS

Baseline (Check B, 2026-08-26): `pQ_nm` **STATES PRESENT 61.8 %, REPRODUCED 0.0 %, SIGN 4/5**,
pin row `pQ_nm | 0.0000000000 | 4 | 5`. WALL 6 prices rows: component2 ratio **1.850e−02**,
`dd_contrib` **1.419e−04**.

### PRE-1 — A PREREQUISITE, NOT A PREDICTION (and it must land BEFORE the port is scored)

`check_belief_fidelity.py` must gain a **per-block host-unit bridge** (§0.1):
```python
# production pQ_level_nm is a PERCENT-class level (au_pac.mod:2211, + pi_ss_au = 0.625 %/q);
# the twin host is diff(log(AU_PQ)), FRACTION (prices.mod:424). The five other production
# hosts are log/fraction (ln_c_level, ln_ib_level_nm, ln_ih_level, ln_n_level_nm,
# ln_ib_m_level), so this bridge is keyed on the block and applies to pQ_nm alone.
BRIDGE_HOST = {'pQ_nm': ('x100', 100.0)}
```
⛔ **This is an INSTRUMENT correction and it moves the baseline BEFORE any port lands:** `i_gap`'s
ratio goes 0.0076 → **0.763**, inside `RATIO_OK`, so **today's** `pQ_nm` REPRODUCED becomes
**2.23 %**, not 0.0 %. The pin row must be re-written and the change recorded as an
**instrument change, not a port gain**. Reporting the 0.0 → 2.23 pp move as a result of this port
would be exactly the spin §5/§7 of the workflow forbids.

⚠ **Check B's `STATE` map is also short seven core states** — `AU_QM_GAP`, `AU_S_GAP`,
`AU_S_GAP_LAG`, `AU_G_GAP`, `AU_YHAT_US`, `AU_DPCOM`, `AU_PIBAR` have no entry
(`check_belief_fidelity.py:56-70`) `[stated]`. Under §4.3's recommendation only `AU_G_GAP`,
`AU_YHAT_US` and `AU_DPCOM` will actually appear, but they will report as **`EXTRA`** and their
production weight will still count as **MISSING** unless the map is extended. That costs 1.37 pp
of this block's score and is a **fan-out-wide** defect, not a `pQ_nm` one. Predictions below
assume the map is extended; **P2b** states the number if it is not.

### P1 — the companion stops being diagonal
`pe_pq_hat` will carry **at least six** non-zero cross-state `h` (`AU_Y_GAP`, `AU_I_GAP`,
`AU_PI_GAP`, `AU_U_GAP`, `AU_G_GAP`, `AU_YHAT_US`) plus `AU_PIW_GAP` and `AU_PQ_HAT` itself —
**eight** non-zero entries, against today's **one per component**.
*Instrument:* `dd_twin/blocks/prices_block_report.txt`, the "minted PAC expectation parameters"
block. **KILL if fewer than four are non-zero** — that would mean the core did not wire in and
the whole step is a no-op.

### P2 — Check B `pQ_nm` panel
With PRE-1 and the `STATE` map extension:

| row | predicted twin EFF ×100 | production h | predicted ratio | predicted verdict |
|---|---|---|---|---|
| `AU_PQ_HAT` → `piQ_hat` | ≈ +0.033 | +0.033248 | 0.9–1.1 | **ok** |
| `AU_PIW_GAP` → `pi_w_gap` | ≈ +0.053 | +0.053387 | 0.9–1.1 | **ok** |
| `AU_PI_GAP` → `pi_au_gap` | ≈ +0.021 | +0.020969 | 0.85–1.15 | **ok** |
| `AU_U_GAP` → `u_gap` | ≈ +0.025 | +0.024956 | 0.8–1.2 | **ok, SIGN REPAIRED** |
| `AU_I_GAP` → `i_gap` | ≈ −0.0065 | −0.006684 | 0.8–1.2 | **ok** |
| `AU_Y_GAP` → `yhat_nm` | ≈ +0.10 | +0.078815 | **1.2–1.9** | **ok, but the one at risk** |
| `AU_G_GAP` → `g_gap` | ≈ +0.0019 | +0.001922 | 0.8–1.2 | ok |
| `AU_YHAT_US` → `yhat_us` | ≈ +0.0021 | +0.002084 | 0.8–1.2 | ok |
| `AU_DPCOM` → `dln_pcom` | ≈ +0.00009 | +0.0000888 | — | below-floor |
| `AU_I_GAP_LAG` → `i_gap_lag` | 0 | 0 | — | below-floor |

**HEADLINE: STATES PRESENT 61.8 % → 74.2 %; REPRODUCED 0.0 % → 74.2 %; SIGN 4/5 → 8/8;
wrong-signed 1 → 0; MISSING 11 → 8 states worth 25.8 %.**
If `AU_Y_GAP` lands outside 2×: **REPRODUCED 47.9 %**, SIGN still 8/8.

**P2b — if PRE-1 does NOT land:** every ratio is 1/100 of the table, **REPRODUCED stays 0.0 %**,
and only the sign column moves (bridges are positive, so signs are bridge-invariant —
`check_belief_fidelity.py:29-31`). The workflow's per-block acceptance ("REPRODUCED rises from
0.0 %") would then read as a failure caused by the instrument. **State this before the run, not
after.**

**P2c — if the `STATE` map is not extended:** `AU_G_GAP`/`AU_YHAT_US`/`AU_DPCOM` report `EXTRA`;
STATES PRESENT and REPRODUCED both **72.9 %**, SIGN **6/6**.

### P3 — the ratchet accepts
`agree 4 → 8` (does not fall ✓), `disagree 1 → 0` (does not rise ✓), `REPRODUCED` does not fall ✓.
*Instrument:* the `==== RATCHET ====` section, and `CHECK B: PASS`.

### P4 — ⭑ THE SIGN REPAIR, and it is the discriminating test of §0.2's whole diagnosis
`AU_U_GAP`'s effective loading turns **POSITIVE**, from −0.000044 to ≈ +2.5e−4 (fraction host).
The mechanism is single and named: `AU_I_GAP = … − 0.048*AU_U_GAP` (`belief_core_eqns.inc:39`)
routed through `au_pq_hat_i = −0.021`, worth `+0.1008` per unit fraction of `u_gap` against the
direct leg's `−0.021` and the wage route's `−0.0218`.
**⛔ KILL CLAUSE — THIS IS THE PREDICTION THAT CAN KILL THE STEP.** If `AU_U_GAP`'s loading is
still negative after the core and both equation ports land, then §0.2's arithmetic is wrong, the
diagonal companion was **not** the cause of the sign disagreement, and the block's remaining
`scale` verdicts have an unidentified cause. **Revert the whole step, record the kill as fully as
a landing, and do not proceed to a second attempt without a new diagnosis.** A partial credit
("the other legs improved") does **not** rescue it: the sign was the one verdict Check B calls
robust, and a diagnosis that gets the robust reading wrong has not earned the magnitudes.

### P5 — WALL 6
The single `ll` component's contribution ratio rises from **1.850e−02** to **0.3–1.5**
(derivation: `|au_pq_hat_w × h| × std(AU_PQ_HAT)` ≈ `0.01 × 0.0332 × ~0.34` ≈ `1.1e−4` against a
`dd_contrib` of `1.419e−04`; `std(AU_PIW_GAP) = 0.7385` and `std(diff(AU_PQ_O)) = 0.00884` are
both **back-derived from the current report's own contribution numbers**, so the prediction is
falsifiable rather than hand-waved).
**KILL if the ratio falls below the 1e−3 wall** — that would mean the target-law component
arrives weightless, i.e. the port bought a structure and lost the channel.
*Instrument:* `dd_twin/gates/pilot_gate_report.txt`, WALL 6 `prices component2`.

### P6 — the variant that would FAIL, pre-registered so it is not discovered as a surprise
If the implementer keeps all twelve core states as members (the dwelling template, §4.3), then
`AU_QM_GAP`, `AU_S_GAP`, `AU_S_GAP_LAG` and `AU_PIBAR` mint **exactly zero**, Check B scores four
`INERT` rows, and `disagree` goes **1 → 5**. `check_belief_fidelity.py:297-302` computes
`disagree = scored − agree` **including** `INERT(exp)` rows, so an `EXPECTED` verdict **does not
rescue the ratchet** — it only stops the row becoming a `finding`. **The guard fails with
`pQ_nm: wrong-signed states ROSE 1 → 5`.** Either omit the four members (recommended) or change
the ratchet to exclude adjudicated rows; **do not** add `EXPECTED` rows and expect the ratchet to
pass.

### P7 — TOTALGAP (recorded, not gating, per R2)
Expected to get **worse**, and the workflow already predicts it (§5): the twin's live host speeds
were NLS-fitted against a weightless companion, so a correct companion breaks a compensation that
was doing real work. `au_ecm_pac_pq`'s native fit is 0.0593 against the ported 0.2577 —
**4.34×** (`prices_block_report.txt:147`), the largest such wedge in the twin, so this block is
where that effect should be **largest**. Report it prominently; it does not gate.

---

## RISKS AND WHAT I COULD NOT SETTLE

**R1 — `rho_pi_w_gap`, `a_w_pi`, `a_w_u` cannot be read from the compiled model.**
`model_facts.py` reports all three absent `[stated]`. They exist only at `aux_pQ_nm.mod:96`. The
port must type them, which is the one thing this repo's conventions are built to prevent. §5.4(b)
gives a guard that fires if production ever compiles them, but nothing can detect them being
changed **inside the aux file**. ⚠ `dynare/` is read-only and never re-run, so in practice the
literal is stable — but that is a property of the freeze, not of the guard. **An honest weakness.**

**R2 — the aux file's `w_qn_nm = 0.6043` disagrees with the compiled `w_qn_nm = 0.583.**  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.
`aux_pQ_nm.mod:108` vs `model_facts.py w_qn_nm` (`au_pac.mod:1525`) `[stated]`. This is Check N
S1's class (a shared name holding two values in satellite and `au_pac.mod`) **inside production**,
and it means production's own frozen `h_pac_pQ_nm_*` were minted at 0.6043. It is production's
business, not the twin's, and production is read-only — but it puts a floor on how exactly the
twin can reproduce those literals, because the twin ports **compiled** values by doctrine.
Estimated effect: the `kappa_pi` route's share weight is 3.6 % off, which is inside P2's stated
bands. **Recorded, not fixed. I could not settle whether the twin should prefer the aux value
(to reproduce `h`) or the compiled value (doctrine).** In §2.3 the question is moot because the
recommendation drops `/w_qn_nm` from the belief layer entirely.

**R3 — `AU_QM_GAP`'s dbase history divides by 100 where the core's equation does not.**
`build_dbase.m:646-650` writes `AU_QM_GAP(t) = rho_qm*AU_QM_GAP(t-1) + psi_qm_wd*yl/100`;
`belief_core_eqns.inc:61-62` writes `bc_psi_qm_wd_belief*AU_YHAT_US(-1)` with **no** `/100`, and
production writes `psi_qm_wd*yhat_us(-1)` also with none (`aux_pQ_nm.mod:150`). If `yhat_us` is
percent on both sides — which `build_dbase.m:312` and `belief_core_decl.inc:33` both say — the
**history is 100× under-forced relative to the equation**. `[inferred]` It does not affect this
port under §4.3 (the state is not a member), but it will affect any block that does carry
`AU_QM_GAP`, and it is a fan-out finding. **I could not settle it without running the model.**

**R4 — the four-member omission (§4.3) is a departure from the proven dwelling recipe.**
The dwelling proof listed all twelve core states and passed the pilot; I recommend eleven-minus-
four here on doctrine (a dead-ended member mints exact zero). The tension is real: template
consistency across the fan-out has value, and P6 quantifies what the template costs. **This is a
fan-out-level decision and I am flagging it rather than taking it unilaterally.**

**R5 — `AU_G_GAP` and `AU_S_GAP_LAG` have no equation in the joint model.**
`grep -c "name='AU_G_GAP'" dd_twin/model/consumption_joint.mod` = 0, same for `AU_S_GAP_LAG`
`[stated]`. Their companion law is their **only** law, so by the workflow's item-4 rule they
*should* be cherrypicked — yet the dwelling proof cherrypicked neither, and `aggregate()` will
resolve `AU_G_GAP` exogenous-from-dbase in the joint model, driving a live 0.64 %-weight channel
off a fixed historical series rather than off the twin's fiscal block. **This is a shared-core
decision that whichever block runs first in Stage 2 will silently settle.** It should be settled
once, in the core, before `ib_m` runs. I have not taken it here.

**R6 — the `yhat_nm` ratio is the single largest uncertainty in P2.**
26.34 % of the block's score turns on it. My estimate `h_hat(AU_Y_GAP) ≈ h(yhat_nm) +
h(yhat_nmk_gap) + h(yhat_dw_gap) = 0.108`, ratio 1.37, comes from the core's aggregate
substitution collapsing production's four-sector combo onto one state. The dwelling proof
measured its analogous ratio at **3.02×** — outside 2× — and that overshoot is what got the
dwelling port reverted. If the same happens here, REPRODUCED lands at 47.9 % rather than 74.2 %.
That is still a pass on the workflow's per-block acceptance, and it is **not** a kill.

**R7 — a compile risk I could not test.** `prices.mod:429` keeps
`+ au_pq_ygap_sr*AU_Y_GAP` **contemporaneously** in the host, and `AU_Y_GAP` becomes an
endogenous core state with a contemporaneous law of its own. The host is not a `var_model` member
so this should be fine, but it is a simultaneity the dwelling proof did not have (dwelling's
short-run leg is on GDP growth). If the preprocessor or NLS objects, the fallback is
`AU_Y_GAP(-1)` — **which would be a specification change and must be recorded as one, not
slipped in as a fix.**

**R8 — `AU_PIBAR` changes class in `prices.mod`, from `varexo` to core-endogenous.**
It is read by the host (`−au_pq_ulc_sr*AU_PIBAR/100`, `:428`) and by `AU_PIW_LIVE` (`:367`). It
has a dbase history (`build_dbase.m:269-278`) so NLS should be unaffected, and dwelling made the
same move for `AU_Y_GAP` `[inferred]` — but this block **reads** the variable in two live
equations where dwelling only had it as a companion member. Untested.

**R9 — what this spec does NOT buy.** 25.8 % of production's `h_pac_pQ_nm` weight stays
unreachable after a perfect execution: M3 owes 9.83 % (`yhat_nmk_gap`, `yhat_dw_gap`) plus the
industry split that would un-dead-end `AU_QM_GAP` (4.51 %); M4 owes 3.57 % (`pi_m` and the
`s_gap`/`s_gap_lag`/`pibar_au` routes that run through it); DATA owes 4.84 % (`tau_GST_gap`) and
0.002 % (`piQ`). ⛔ **And the object mismatch underneath all of it:** the twin's `AU_PQ` is
`au_cpi` (`build_dbase.m:180`), **not** production's non-mining market VA deflator
(`prices.mod:122-127`, `belief_core_decl.inc:10`). **What that costs this port:** the ported
`piQ_hat` is a target for a VA-price gap and the twin error-corrects a **CPI** onto it; the CPI
carries imported goods, indirect taxes and housing costs that `piQ_hat` has no leg for, and
excludes the mining VA prices `piQ_hat`'s `yhat_nm` object is defined against. The belief-layer
score (Check B) is **blind** to this — it compares `h` vectors, not what they forecast (its own
stated limit 4). So a 74 % REPRODUCED here means *the twin's agents forecast as production's do*,
and says nothing about whether the object they forecast is the same object. That gap closes only
when a VA deflator series exists, and no milestone in the current programme supplies one.
**It is a DATA blocker and it is the largest unquantified risk in this spec.**
