# DECISION RULE — M5 STEP A: THE NON-MINING-MARKET SECTOR POTENTIAL `AU_QN_NM_L`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 7b42b4589b87 | repo-head: ceddde15 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Executes `FINDINGS_M5_SCOPING.md` **§5 item 1** — the standing programme's §6 item 1 (supply /
CES / potential) arriving as M5's prerequisite. Production READ-ONLY, never run, never written.

---

## §0 WHY THIS IS THE STEP, AND WHY IT IS SMALL

`FINDINGS_M5_SCOPING.md` measured the blocking chain for **both** frozen quasi-industries down to
one object, `yhat_nm_dem`, whose two parents are `ln_Q_nm_dem` (M5 STEP B) and **`ln_QN_nm`
(this step)**. And it measured that the twin is already most of the way there:

| production `ln_QN_nm` (`:2482`) | twin `AU_YSTAR_L` (`supply.mod:189`) | verdict |
|---|---|---|
| CES functional form | **algebraically verbatim** (the block's own comment says so) | ✅ present |
| `sigma_nm` = 0.5366, `alpha_nm` = 0.35 | `au_ces_sigma`, `au_ces_alpha` — **read from `C.sigma_nm`/`C.alpha_nm`** (`supply.m:33-34`) | ✅ **PORTED, exactly** |
| labour input `ln_N_eff + ln_lambdaN` | `AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1 - AU_UBAR/100)` | ✅ same object |
| ⛔ capital input **`ln_K_nm`** — non-mining **business** capital | ⛔ `AU_K = AU_KB + AU_KH` — business **incl. mining** **plus dwellings** | **THE GAP** |
| ⛔ `+ kappa_xq*((1-chi_wdrcap)*ln_wdr_dd + chi_wdrcap*ln_wdr_cap)` | ⛔ absent | **THE GAP** |

⭑⭑⭑ **PRODUCTION USES AGGREGATE LABOUR AND SECTORAL CAPITAL IN `ln_QN_nm`** — `ln_N_eff`
(`:2468`) is `pop x partrate x hours x (1-u*)`, an **aggregate** trend, and `ln_lambdaN` (`:2670`)
is aggregate labour-augmenting technology `[stated]`. **So only the capital needs splitting**, and
that is what makes this step tractable rather than a supply-block rebuild.

⭑⭑ **AND THE SPLIT IS DATA-BACKED, NOT A CHOSEN CONSTANT.** `data/market_sector_capital.csv`
carries **`k_nonmining_market`**, and its partition is verified additive `[stated]`:
`k_market + k_dwellings + k_pubadm + k_edu + k_health = k_all` (2025:
4 761 755 + 3 113 167 + 43 495*… = 8 888 463 exactly), with
`k_nonmining_market = k_market − k_mining` — **market, ex-mining, ex-dwellings: production's own
`nm` partition.** ⭑ It is the **same file and the same 2025 row** `build_dbase.m:434` already reads
for `sh_dw = 3113167/8888463`. **One more column in a file the twin already opens** — the
`q_market_exag` lesson (§6.1) applied before it bit.

⛔ `chi_wdrcap = 1` in the compiled model, so `(1-chi_wdrcap)*ln_wdr_dd` is **multiplied by zero**
and the capacity leg is `kappa_xq*ln_wdr_cap` alone. **Both legs are written anyway**, present and
zero-weighted, so the port is verbatim and Check J's class is visible rather than silently dropped.

---

## §1 THE CHANGE, IN FULL

**⭑ ADDITIVE ONLY. No existing equation, parameter or series is modified.** Nothing in the twin
reads the new objects; they exist for M5 STEP B. That is what makes §3's acceptance test sharp.

### C1 — `dd_twin/data/build_dbase.m`: four histories, on the block's own idioms
```matlab
sh_nm     = 3623683/8888463;   % k_nonmining_market/k_all, 2025 (data/market_sector_capital.csv)
AU_KB_NM  = pim_stock(AU_IB_NM, delta_k, sh_nm*kabs_q);   % the AU_KH line, one column over
AU_WDR_DD  = cumulated (diff(AU_WDR_L) - g_world/100), demeaned to SS=0   % au_pac.mod:2470
AU_WDR_CAP = rho_wdrcap*AU_WDR_CAP(-1) + (1-rho_wdrcap)*AU_WDR_DD          % au_pac.mod:2472
AU_QN_NM_L = au_ces_gamma_l + AU_ELS_L + CES(log(AU_KB_NM), AU_ELS_L) + kappa_xq*AU_WDR_CAP
```
⭑ **`AU_KB_NM` is `AU_KH`'s line with a different share and flow** — `pim_stock(flow, delta,
share*kabs_q)`, copied, not reinvented (the M4 STEP C doctrine).
⛔ **NO NEW LEVEL CONSTANT.** `AU_QN_NM_L` reuses `au_ces_gamma_l`, so `AU_YSTAR_L − AU_QN_NM_L`
is **exactly** the capital-narrowing plus the capacity term and nothing else. A second gamma would
be a normalisation choice; declining to make one is the minimal-choice option and is disclosed.

### C2 — `dd_twin/blocks/supply.mod`: the four equations, production's lines term for term
```
[name='AU_KB_NM']    AU_KB_NM  = (1-au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res_AU_KB_NM;
[name='AU_WDR_DD']   AU_WDR_DD  = AU_WDR_DD(-1) + (diff(AU_WDR_L) - au_g_world/100);      // :2470
[name='AU_WDR_CAP']  AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1) + (1-au_rho_wdrcap)*AU_WDR_DD;  // :2472
[name='AU_QN_NM_L']  AU_QN_NM_L = au_ces_gamma_l + AU_ELS_L
                                + (au_ces_sigma/(au_ces_sigma-1))
                                  * log( au_ces_alpha*exp(((au_ces_sigma-1)/au_ces_sigma)
                                         *(log(AU_KB_NM) - AU_ELS_L)) + (1-au_ces_alpha) )
                                + au_kappa_xq*((1-au_chi_wdrcap)*AU_WDR_DD + au_chi_wdrcap*AU_WDR_CAP);  // :2482
```
⚠ **THE `/100` ON `au_g_world` IS THE VISIBLE BRIDGE AND IS LOAD-BEARING.** `g_world = g_y = 0.75`
is **%/q**; `AU_WDR_L` is a **fraction** log level (`build_dbase.m:310` builds it as
`ln_wdr_obs_x100/100`, its own visible bridge). ⇒ `AU_WDR_DD`/`AU_WDR_CAP` are FRACTION, and
`AU_QN_NM_L` is a FRACTION log level like `AU_YSTAR_L`, so **`au_kappa_xq` ports 1:1 with no
further bridge**. The identical `/100` idiom is already live at `fiscal.mod:97` and
`exports.mod:162-168`.
⛔ **`AU_KB_NM` carries a residual and the other three do not.** `AU_KB_NM` is a PIM whose
identity must be invertible against an interpolated annual anchor — exactly `AU_KB`/`AU_KH`, whose
own comment says *"the residuals exist so the identity can be INVERTED and walled"*. The other
three are identities in objects the twin already carries; a residual would let them drift.

### C3 — `dd_twin/blocks/supply.m`: production's values, READ not typed
`au_kappa_xq`, `au_rho_wdrcap`, `au_chi_wdrcap`, `au_g_world` assigned from
`dynare/aux/model_object.json` through the `pprod` handle (`exports.m:27`'s pattern), each
**asserted equal to production's to 1e-12** in the block report, as P56–P67 do. Plus a **data-side
CES re-derivation** for `AU_QN_NM_L`, the exact twin of the existing `ces_resid < 1e-12` assert at
`supply.m:48`. The four names join the `cherrypick` list at `supply.m:155`.

---

## §2 NUMBERED PREDICTIONS

| # | prediction | instrument |
|---|---|---|
| **P1** | the joint model gains **exactly 4** endogenous variables and 1 exogenous (`res_AU_KB_NM`) | `build_joint` count line |
| **P2** ⭑ | **`AU_QN_NM_L` grows at the twin's BGP**: mean `diff(AU_QN_NM_L)` within 0.02 pp/q of mean `diff(AU_YSTAR_L)` over the OLS range. Both are `g_y`-trending potentials | `supply_block_report.txt` |
| **P3** ⭑ | **`AU_YSTAR_L − AU_QN_NM_L` is a positive, slow-moving level wedge** — `AU_KB_NM` is a strict subset of `AU_K`, so the narrower capital stock gives a LOWER potential at the same labour | report |
| **P4** ⭑⭑⭑ | **EVERY EXISTING IRF LEG IS UNCHANGED.** The four are a one-directional recursive appendage: they read `AU_IB_NM`, `AU_WDR_L`, `AU_ELS_L`, and **nothing reads them**. ⚠ NOT predicted *bit*-identical — M4 STEP A's KILL-2 is the standing lesson that bit-identity is a LINEAR control and this model is nonlinear — but predicted **inside the solver floor on every leg**, and predicted **0 verdict changes, 0 sign flips, 0 peak-quarter changes** across the 136 legs | `diff_legs.py` |
| **P5** | Check B **unchanged in every block**: the mint sees the belief core, which this step does not touch | Check B |
| **P6** | Check F's frozen set stays **4** and every SHARE is **unchanged** — the new states are not core belief states | Check F |
| **P7** | `TOTALGAP` / `INSIDE` **non-gating either way**; ⛔ **neither re-pinned** | Check Z |
| **P8** | the thirteen guards end where `FINDINGS_M5_SCOPING.md` §5 left them — `B/S/V/C/L/R/T/F` PASS, `U/W/X(2)/Z(32)` FAIL, `Y` 1 hit, **every failure pre-existing** | the full sweep |

### ⛔ KILL CLAUSES — pre-registered, not editable after the result
1. **KILL-1 — P4 fails.** Any existing leg moves outside its own solver floor ⇒ the appendage is
   **not** disconnected, something reads it that I did not find ⇒ **revert**.
2. **KILL-2 — a ported coefficient is not production's to 1e-12** ⇒ the map is wrong ⇒ revert.
3. **KILL-3 — the data-side CES re-derivation disagrees with the `.mod` by ≥ 1e-12** ⇒ the two
   algebras have drifted, which is the exact defect `supply.m:48` exists to catch ⇒ revert.
4. **KILL-4 — a leg SIGN FLIPS.** Disclosed **at the top of the record** and adjudicated
   explicitly; never traded against anything and never left to a tier count.
5. **KILL-5 — Check B's REPRODUCED falls in any block, or Check F's frozen set or any SHARE
   moves** ⇒ this step touched the belief layer, which it must not ⇒ revert.
6. **KILL-6 — BK/PF fails to solve, or `pilot_gate` loses a wall** ⇒ revert.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP`/`INSIDE` moving (P7). The two quasi-industries **staying frozen** — this step builds a
parent, not the laws; `AU_YHAT_NMK_GAP`/`AU_YHAT_DW_GAP` are STEP C. `AU_QN_NM_L` having no reader
— **that is the design**, and P4 is the test of it.

---

## §3 ⭑ WHY THE ACCEPTANCE TEST IS UNUSUALLY SHARP HERE

An additive, one-directional block has a **falsifiable IRF signature: none.** P4 is therefore not
a weak "nothing broke" check — it is a positive test that the reference graph is what §1 claims.
If anything in the twin already reads a name I am introducing, or if `cherrypick` pulls an
equation that closes a loop, **P4 fails and says so**. ⭑ That is the strongest form of P3.f
available to a step whose whole purpose is to build an object for a later one.

## §4 WHAT THIS STEP DOES **NOT** DO
⛔ It does **not** build `ln_Q_nm_dem` (STEP B) or write `:2285`/`:2288` (STEP C).
⛔ It does **not** touch `AU_YSTAR_L`, `AU_K`, `AU_KB`, `AU_KH` or anything reading them — the
aggregate potential must keep aggregate capital; swapping it would be a category error, not a
fidelity gain.
⛔ It does **not** re-open `AU_G_GAP` (§4 of the findings: closed pending a ruling about
production) or `AU_PI_M`.
⛔ It does **not** claim `AU_QN_NM_L` reproduces production's `ln_QN_nm` **path** — the inputs are
the twin's own, and no production run exists to compare against.

## §5 NON-NEGOTIABLES
Production (`dynare/`) **READ-ONLY, never run, never written**. **No re-estimation** (§1.-136).
**No object substituted for a missing one.** Neither ratchet re-pinned. Comparator bands are
WARNINGS; gate walls BLOCK. Claims marked `[stated]` / `[inferred]`. **Record a kill as fully as a
landing, and report what got WORSE as prominently as what improved.** Never commit, push, branch or
stash unless the principal asks.
