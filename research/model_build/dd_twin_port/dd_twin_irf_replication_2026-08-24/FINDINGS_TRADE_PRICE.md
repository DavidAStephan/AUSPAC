# FINDINGS — the TRADE PRICE probe (driver `NEXT_SESSION_dd_twin_TRADE_PRICE.md` §3.1, STEP 1)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->
<!-- twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 (VERIFIED at run time by the probe itself) -->

Instrument `dd_twin/probes/trade_price_probe.m` (+ `run_trade_price_probe.m`), report
`dd_twin/probes/trade_price_probe_report.txt`, log `dd_twin/trade_price.log`.
Token: **`TRADE PRICE PROBE: MEASURED`**. 17 mechanical scans, 4 controls, 3 passes with the
amendment between passes recorded in the script header (§0.2). Predictions were pre-registered
in the script header (§0.1) before the first run; both anchors are verified inside the script.

---

## §0 THE HEADLINE — THE MISSING OBJECT IS **`s_bar`**, IT IS A PORT AND NOT A SUBSTITUTION, AND IT **CANNOT LAND ALONE**

The driver §3.1 states, `[stated]` and correctly, that `gamma_x_w = gamma_x/100` exactly and
multiplies **`AU_S_GAP`** where production multiplies a price-competitiveness **level**. It then
supposes the right object needs a foreign price in AUD and a de-drifted VA price, neither of which
the twin has — so §3.1 was written as a scoping that might die on data.

**It does not need either.** Reading production's own definition chain (all scanned, §1):

```
ln_x_eq  reads  gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100)            au_pac.mod:2961
pcm_aud_level = pcm_f_level + e_level                                      au_pac.mod:2648
e_level = e_level(-1) + eps_e_lvl + (100*d s_gap + d s_bar)
          - lambda_ppp*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1) - s_bar(-1))   :2623-2625
PPPANCHOR defaults to 1, so that EC is LIVE in the certified build              :38-39
s_bar = -theta_rer_com*pcom_bar                                                :2381
```

⭑⭑⭑ **The PPP anchor makes production's competitiveness object `RER ≡ pcm_aud_level −
pQ_level_nm_cyc` ERROR-CORRECT TO `s_bar`.** Its long run is `s_bar` and nothing else. The twin's
`AU_S_GAP` is a stationary gap error-correcting to **zero**. **The long-run difference between the
two objects is EXACTLY `s_bar = −theta_rer_com·pcom_bar`** — one term, production's own, whose only
input (`pcom_bar`) the twin already carries as `AU_PCOM_BAR` (`consumption_joint.mod:845`, a
driftless RW, exogenous). No new data. No object substitution. **A PORT.**

⭑ Production's own rationale says so in the words this session had to re-derive
(`research/AU_PAC_MODEL_RATIONALE.md` §theta_rer_com): *"Routed into the I(1) export/import LEVEL
targets (ln_x_eq/ln_m_*_eq) + e_level ONLY -> the stationary s_gap/growths are untouched."* **The
twin ported `s_gap` faithfully and got none of `s_bar`, because `s_bar` lives in exactly the three
places the twin does not have.** ⚠ That doc's prose says `=0.107`; the compiled value is **0.214**
(`model_facts.py theta_rer_com`, `au_pac.mod:1297`) — a stale prose value, flagged, not used.

**AND IT CANNOT LAND ALONE.** Measured (§4): the port takes two legs INSIDE the certificate band and
pays the tier-1 sign on three DEFECT legs — and **flips four right-signed legs to the wrong sign**,
which prices out at **TOTALGAP 99 → 101** against a DEFECT ratchet pinned at zero. **No
`DECISION_RULE_P72` is written.** See `SCOPING_P72_TRADE_PRICE.md`.

## §1 THE READING — 17/17 SCANS PASS, and three of them are the finding

Every claim in §0 is a regex scan of the source, asserted in the probe; a false scan voids the run.
The three that carry the result:

| scan | what it establishes |
|---|---|
| **R3b/R3c** | `e_level` carries the PPP EC **and `PPPANCHOR` defaults to 1** — so the EC is live in the certified build and `RER → s_bar` |
| **R5a** | the certificate's `real_exchange_rate_pct` column **IS `100*s_gap + s_bar`** — `make_shock_csvs.m:128`, the column's own definition |
| **R7b** | `AU_PCOM_BAR` has exactly one defining equation and one driver, so a `res_AU_X_O`/`res_AU_M_O` injection is an **EXACT re-solve** with full feedback, not an open-loop approximation |

⭑ **R5a is why `UP-financial`'s ledger ground is MISDESCRIBED.** The row reads *"FX object (nominal
TWI, one driver) vs production's real s_gap (C-1)"*. The certified column is not a deflator-based
real exchange rate at all — it is `100*s_gap + s_bar`, and the twin's `AU_S_GAP` **is** production's
`s_gap` ported term-for-term (`financial.mod:160-164`, three legs disclosed as not ported). The twin
is **one named TERM short of the certified column**, not "one deflator short" of a different object.
⛔ Not edited: editing the ledger beyond a restatement a landed port paid is outside authority.

**R9, the §2(A) check, run either way and recorded as the driver requires:** `gamma_x` (+0.3928,
`:1375`), `gamma_m_pne` (−0.8615, `:1740`), `theta_rer_com` (+0.214, `:1297`) and `beta0_pm` (+0.44,
`:1758`) are all **literals**, so none cancels a visible `/100`. **It did not fire.**

**R8 — the driver's "same for imports" is CORRECT IN KIND AND WRONG IN DETAIL, and the detail
matters.** Production has **no `gamma_m`**. It has `gamma_m_pne = −0.8615` on
`(p_M_ne_level − pQ_level_nm)/100` (`:3008`) and `gamma_m_pe = −0.19` on the energy twin (`:3028`).
`p_M_ne_level` error-corrects to `p_M_ne_star_level = pQ_level_nm + (1 − beta0_pm)·RER` (`:3043`),
so production's **long-run** gain on the competitiveness object is `gamma_m_pne·(1 − beta0_pm)`, with
a lag. `gamma_m_w = gamma_m_pne/100` applies the **whole** elasticity to the FX gap with **no lag**:
**1/0.56 = 1.786× too strong in the long run, and instantaneous.**

## §2 THE ARITHMETIC, AND THE CERTIFICATE CONFIRMS IT WITHOUT RE-RUNNING PRODUCTION

At the certified normalisation `pcom_bar = 10` (READ from `shock_index.csv`):

| | |
|---|---|
| `s_bar` long run = `−theta_rer_com·pcom_bar` | **−2.14000 %** |
| certified `eps_tot_perm`/RER @Q200 (`100*s_gap + s_bar`) | **−2.13303 %** |
| ⇒ the certified long-run RER **is** `s_bar` to | **0.33 %** |

⭑ **The residual 0.007 is `100·s_gap` at Q200, i.e. the stationary half having decayed.** Production
is READ-ONLY and was not re-run: this is arithmetic on its compiled parameters checked against its
own shipped certificate.

Predicted long-run target shifts from restoring `s_bar`: exports `gamma_x·s_bar/100` = **−0.841 pp**;
imports uncorrected **+1.844 pp**; imports at `(1−beta0_pm)` **+1.032 pp**.

## §3 LEG A — THE DRIVER'S LITERAL TEST, AND THE RULING ON ITS CLAUSE

⛔ **RULING (standing authority §0(a), a STRICTER measurement; reason recorded).** The driver's
falsification clause tests *zeroing* `gamma_x_w`/`gamma_m_w` — which measures what the twin's
**existing** channel CARRIES. The hypothesis is about the **object it multiplies**. §1.-168
established, on this ladder and at the cost of a published attribution, that these are different
questions. So the clause was run **on its letter** as LEG A and is reported at face value, **and** the
test it should have asked was added as LEG B. The verdict gates on both. **The clause was not
weakened:** had LEG B also failed to move the legs, the hypothesis would have been withdrawn outright.

| shock / leg | CERT | SHIPPED | `gamma=0` | the leg carries |
|---|---|---|---|---|
| `eps_tot_perm`/exports | +1.7316 | +2.5044 | +2.3510 | +0.153 |
| `eps_tot_perm`/imports | +1.6422 | +0.3517 | +1.1391 | −0.787 |
| `eps_s`/exports | −3.8333 | −3.6439 | −1.4114 | **−2.232 (61 %)** |
| `eps_s`/imports | +0.7039 | +1.2916 | −1.0105 | +2.302 |
| `eps_pibar_au`/exports | +0.5423 | −0.0355 | −0.3413 | +0.306 |

**A1 FAILED and the failure is informative.** Zeroing `gamma_x_w` moved `eps_tot_perm`/exports by
**0.153 pp** against a predicted `< 0.05`. **Why: exports is an ECM LOG LEVEL, so even a STATIONARY
target shift leaves a PERMANENT level imprint.** The prediction confused a stationary *object* with a
stationary *effect*. The imprint is +0.153 pp where the right object gives **−0.736 pp** — 4.8×
smaller and opposite in sign — so the finding survives its own failed prediction.
**A2 HELD:** the import price leg carries 2.30 pp of the `eps_s` import response.

## §4 LEG B — WHAT THE PORT BUYS AND WHAT IT COSTS, PRICED AGAINST THE RATCHET

Three configurations, each an **exact re-solve** (the injected term is a function of an exogenous):
**CFG3** `s_bar` into both trade targets at the twin's own gammas; **CFG5** CFG3 plus `gamma_m_w`
scaled by `(1−beta0_pm)` everywhere; **CFG6** `s_bar` scaled by `(1−beta0_pm)` in the import target
**only**, `gamma_m_w` untouched. ⭑ **CFG6 is the faithful one** — `(1−beta0_pm)` is production's
long-run gain and `s_bar` is the permanent component, while `AU_S_GAP` is the transitory one where
the twin's no-lag convention has stood; **CFG5 measures what scaling the transitory half costs and
it is not free** (`eps_g`/imports +0.391 → +0.432, `eps_i`/imports +0.198 → +0.243, and
`eps_s`/gdp leaves the certificate band, −0.069 → −0.203).

⭑ **CFG3 and CFG6 are SHOCK-SCOPED: `AU_PCOM_BAR` moves on `eps_tot_perm` alone, so every other
certified shock is byte-identical to SHIPPED.** Verified in the report.

`eps_tot_perm`, every certified leg, SHIPPED → CFG6:

| leg | CERT | SHIPPED | CFG6 | reading |
|---|---|---|---|---|
| exports | +1.7316 | +2.5044 `lr +0.369` | **+1.7352 `lr +0.0021`** | ✅ **INSIDE** |
| RER *(twin's CURRENT leg map, `AU_S_GAP`)* | −2.1330 | −0.0975 `lr −3.086` | +0.0110 | ⛔ **wrong sign — the map does not see `AU_S_BAR`** |
| RER *(the CERTIFIED column's own definition, `AU_S_GAP + AU_S_BAR`)* | −2.1330 | −2.2375 `lr +0.0478`* | **−2.1290 `lr −0.0019`** | ✅ **INSIDE** |
| imports | +1.6422 @Q114 | +0.3517 `lr −1.541` | +1.4797 @Q124 `dq +10` `lr −0.104` | 93 % of the log gap; misses on phase |
| unemployment_gap | +0.0889 @Q13 | **−0.1919 (SIGN)** | **+0.0841 @Q36 `lr −0.0565`** | ⭑ tiers **1 AND 3 PAID**; phase only |
| unemployment_rate | +0.0687 @Q11 | **−0.1919 (SIGN)** | **+0.0841 @Q36 `lr +0.202`** | ⭑ tier 1 PAID |
| consumption | +0.2738 @Q91 | **−0.6056 (SIGN)** | **+0.0999 `lr −1.008`** | ⭑ tier 1 PAID |
| business investment | +2.6703 @Q55 | +1.1497 `dq −38` `lr −0.843` | +2.0335 `dq −4` `lr −0.272` | much better, still DEFECT |
| govt consumption | +0.7673 | +0.1330 `lr −1.753` | +0.3649 `lr −0.743` | better |
| gdp | +0.7534 | +0.3780 `dq −57` `lr −0.690` | +0.3452 `dq 0` `lr −0.781` | ⛔ **magnitude WORSE**, phase fixed |
| dwelling | −0.4769 | −0.1294 | **+0.0460 SIGN WRONG** | ⛔ |
| cpi inflation | +0.1965 | +0.0717 | **−0.0294 SIGN WRONG** | ⛔ |
| policy rate (ann/qtr) | +0.1436 | +0.5346 | **−0.0583 SIGN WRONG** | ⛔ ×2 |

⚠ **\*THE SHIPPED CELL ON THE SECOND RER ROW IS A RESTATEMENT, NOT A MODEL OUTPUT** — it adds the
`s_bar` term arithmetically to the *shipped* `AU_S_GAP` path, which is a counterfactual the twin does
not carry. It is shown because it isolates one fact worth the principal's attention: **the reporting
fix ALONE would take that leg inside the band without touching the model.** The CFG6 cell is a
genuine model output with full feedback. The two rows are kept separate because reading one number
under two different leg maps is exactly the object confusion this ladder keeps paying for.

⛔⭑⭑⭑ **THE PRICE, COMPUTED ON THE RULED BAND AND THE CURRENT LEDGER, NOT ON JUDGEMENT.**
Two legs go **ATTRIBUTED-UNPORTED → INSIDE** (exports, and RER **only if the leg map is also
updated**): TOTALGAP −2. Three DEFECT legs pay tier 1 but stay DEFECT on phase/magnitude: TOTALGAP 0.
And **four legs move from a licensed tier set to an unlicensed one and become NEW DEFECTs** —
`dwelling` (`UP-housing`, 23 → 123), `cpi_inflation` (`UP-pQ`, 23 → 123), `policy_rate_ann` and
`policy_rate_qtr` (`UP-policy`, 3 → 13). **TOTALGAP 99 → 101, and `equivalence_pin.txt`'s DEFECT
ratchet is at ZERO.** ⭑ **The decision is made by the ratchet, not by a judgement call.**

## §5 ⭑⭑⭑ WHY IT COSTS THAT — AND IT IS THE §1.-77 HALF-PORT HAZARD, MEASURED RATHER THAN FEARED

Production's permanent ToT shock has **two opposing channels**: a real-income/mining EXPANSION and a
Dutch-disease CONTRACTION. Production's expansion dominates — GDP **+0.753**, CPI **+0.197**, policy
rate **+0.144**, all positive. **The twin has (part of) the expansion and none of the contraction.**
Porting the contraction alone tips the nominal block negative. The GDP decomposition says where the
residual sits, CFG6 against certified:

| component | CERT | CFG6 | short by | owner |
|---|---|---|---|---|
| business investment | +2.670 | +2.033 | **0.637** | `UP-ib_nm` / mining |
| dwelling | −0.477 | +0.046 | **0.523 (wrong sign)** | P69, blocked on the deflator |
| govt consumption | +0.767 | +0.365 | **0.402** | `UP-fiscal` |
| consumption | +0.274 | +0.100 | **0.174** | `UP-consumption-remainder` (P70) + `UP-belief` |
| imports | +1.642 | +1.480 | 0.162 | — |
| exports | +1.732 | +1.735 | ✅ | — |

⭑ **AND A CORRECTION I NEARLY PUBLISHED AND WITHDREW BEFORE WRITING IT.** Under **CFG3** consumption
lands at +0.253 against +0.274 — a 0.021 pp gap that P70's +0.023 pp would close entirely, which
would have overturned §1.-168(7)'s scope-out. **Under CFG6 consumption is +0.100 and P70 closes
13 %, not 100 %.** The difference is that CFG3's consumption was bought by a **larger wrong-signed
policy easing** (−0.330 vs CFG6's −0.058). *A leg that improves because another leg went wrong is
not an improvement.* ⭑ **§1.-168(7)'s P70 scope-out therefore STANDS**, restated: 3.6 % of the
shipped gap, 13 % of the CFG6 gap — better, still not decisive, and **not** the bundle's main member.

## §6 ⭑⭑⭑ TWO OF THE THREE EXPORT DEFECTS ARE NOT TRADE-BLOCK WORK — they are the FX gap

`[inferred]` — peak-to-peak linear superposition on measured twin elasticities, **not** a re-solve.
The twin's own export elasticity to the RER, read off the `eps_s` arm (a −10 % RER shock giving
−3.6439 % exports) is **0.3644 export-% per RER-%**. Applying it to the RER the twin is missing:

| shock | cert RER | twin RER | missing RER | implied export shift | twin exports | ⇒ | cert | `lr` now → then |
|---|---|---|---|---|---|---|---|---|
| `eps_i` | −1.3202 | −0.1267 | −1.1935 | −0.4349 | −0.0764 | **−0.5113** | −0.5653 | **−2.001 → −0.100** |
| `eps_pibar_au` | +0.9186 | −0.0379 | +0.9564 | +0.3485 | −0.0355 | **+0.3130** | +0.5423 | **SIGN → −0.549** |
| `eps_g` | −0.1276 | −0.0707 | −0.0568 | −0.0207 | −0.0531 | −0.0738 | −0.0578 | ⚠ −0.084 → **+0.245 WORSE** |

⭑ **`eps_i`/exports (`lr −2.001`, the second-worst trade DEFECT) is 90 % explained by the twin's RER
being 10.4× too small on a monetary shock**, and `eps_pibar_au`/exports' SIGN defect by the twin's
RER being **wrong-signed** on that shock. Both are the **`financial`** block: the twin's `s_gap`
ports two of production's five legs and **`alpha_s_pi`, `alpha_s_rlong` and `alpha_s_nfa` are all
NOT PORTED by disclosed ruling** (`financial.mod:135-155`, rule P65 §5 — the data rejected imposing
the differential coefficients on the AU half alone). ⚠ **Which of the three carries it is NOT settled
and is not asserted.** ⛔ `eps_g`/exports goes the other way and is reported as such.

⭑ **This is §3.0's own pattern one block over:** the driver found five `policy_rate` DEFECTs that
are downstream of unemployment. **Two of the three export DEFECTs are downstream of the FX gap.**
The trade cluster is smaller than the leg count says.

## §7 §3.3 — THE ABSORPTION/CAPACITY GROUNDS, VERIFIED AGAINST THE COMPILED MODEL

The driver requires the `UP-exports`/`UP-imports` grounds be checked, not believed. They hold:

- `UP-imports` *"the 5 % energy sub-block folded into one series"* — `w_m_e = 0.05`, `w_m_ne = 0.95`
  (`model_facts`). ✅
- `UP-exports` *"the IG/`k_dw_use`/`x_res_use`/`x_ag` sub-terms of `xdd_absm` absent"* — production's
  `xdd_absm` (`au_pac.mod:3121`) carries `w_gi*mn_iad_ig*(dln_ig−g_g)`, `−s_crent*dln_k_dw_use`
  inside the consumption term, and `−w_x_res*dln_x_res_use − w_x_ag_val*dln_x_ag_use` inside the
  export term; the twin's `AU_XDD` (`consumption_joint.mod:1023`) has five plain terms and none of
  the four. ✅ **Check L clean on both rows.**
- ⚠ All four are absent **for want of an object or a series** the twin does not carry (no `AU_IG` —
  government capital formation is folded into `AU_IB_NM` and disclosed; no `k_dw_use`; no
  `x_res_use`/`x_ag`). **STEP 3 is a data/structure scoping, not a payable step.**

## §8 THE PRE-REGISTERED PREDICTIONS

| | prediction | result |
|---|---|---|
| **R1-R11** | 17 mechanical scans | **17/17 TRUE** (validity condition) |
| **A1** | zeroing `gamma_x_w` moves `eps_tot_perm`/exports < 0.05 pp | **FALSE** — 0.153 pp (§3) |
| **A2** | zeroing `gamma_m_w` moves `eps_s`/imports substantially | **TRUE** — 2.30 pp |
| **B1** | exports fall 0.84 ± 0.15 pp on restoring `s_bar` | **TRUE** — 0.736 pp |
| **B2** | RER goes to ≈ −2.14 against cert −2.133 | **TRUE** — −2.129 (CFG6) |
| **B3** | imports rise toward cert | **TRUE** — +0.352 → +1.480 |
| **B4** | the UNCORRECTED import coefficient OVERSHOOTS | **TRUE** — +2.041 pp against a predicted +1.844 |
| **C1** | `(1−beta0_pm)` moves `eps_s`/imports toward 1.0× | **TRUE** — `lr +0.607 → +0.217` |
| **C2** | it moves `eps_pibar_au` and `eps_g`/imports the same way | **FALSE on `eps_g`** — `+0.391 → +0.432`, WORSE |
| **D1-D4** | controls | D1/D2/D3 **FIRE**; **D4's coded threshold FAILED and was re-classified, not relaxed** (§0.2) |

⛔ **D4, recorded in full because a control that encodes a hypothesis is not a control.** Its prose
said the response with `gamma_x_w = 0` is "still LARGE — the au_x_fx HOST leg carries it"; its code
required the zeroed response to exceed 50 % of the shipped one. Measured: the **TARGET** leg carries
**61 %** and the host leg 39 %. The threshold was an unstated substantive claim, it FAILED, and it is
reported as failed; D4 reverts to the validity condition its prose states.

## §9 STATED LIMITS
1. §6's export attribution is a **peak-to-peak linear superposition** on a twin elasticity read off a
   different shock, **not a re-solve**. It is an order-of-magnitude routing claim and nothing more.
2. The `s_bar` injection is exact **as a port of the target term**; it does **not** reproduce
   production's transition, in which `RER` error-corrects to `s_bar` at `lambda_ppp` (half-life 7.0 q)
   while `AU_S_BAR` jumps with `AU_PCOM_BAR`. The measured `dq` costs on imports (+10) and
   unemployment (+23/+25) are consistent with that and **are not separately identified**.
3. `pcm_f_level` and `pQ_level_nm_cyc` are dropped from the port by the PPP-anchor argument, which
   is a **long-run** argument. Their transition content is a named omission, and `pQ_level_nm_cyc`
   remains `UP-pQ`'s blocker — measured here as the reason `s_bar` does **nothing** for
   `eps_pibar_au`/exports or /RER (byte-identical across every configuration).
4. Only `eps_tot_perm` moves under CFG3/CFG6, so the four wrong-signed consequences are measured on
   **one** shock. Whether a bundle removes them is **not** measured.
5. The RER "INSIDE" verdict requires the **leg map** to become `AU_S_GAP + AU_S_BAR`. That changes
   the twin-side object of a scored leg and is **routed, not taken** (§0 forbids changing what a tier
   scores on). Reported both ways throughout.

## §10 STATE — nothing landed, nothing committed
No model file changed; both parameter overrides restored with the restoration asserted
(`max|d| = 0`). Twin still **`6bedf259de8e`**. `TOTALGAP` unchanged at **99** (DEFECT 24 + UNPORTED
75); Check Z **FAIL (24)**, `CONTROLS: ALL FIRE`. Guards **V/T/X/L/R/S all PASS**.

⚠ **Check R FIRED on this memo's own prose and was adjudicated once, with the reason** — the
§1.-168 pattern, one guard over. Four names: **`gamma_m`** and **`AU_IG`**, which appear here
*because they do not exist* (§1 R8 and §7 are absence claims), and **`AU_S_BAR`** ×2, the name
PROPOSED for a port this session measures and refuses. Pinned in `claim_names_pin.txt` with a
standing note that the two `AU_S_BAR` lines must be **pruned, not left standing**, if P72 ever
lands. **The guard is working exactly as built: it checks EXISTENCE, and an absence claim is
indistinguishable from a wrong one until a human adjudicates it.**

New files: the two probe scripts, the probe report, `dd_twin/trade_price.log`, four lines in
`claim_names_pin.txt`, this memo, `SCOPING_P72_TRADE_PRICE.md`, and the successor driver
`research/sessions_archive/NEXT_SESSION_dd_twin_TOT_BUNDLE.md`.
