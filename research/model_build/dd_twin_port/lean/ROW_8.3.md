<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | twin mod_sha1 (pre-row): 96e41f2110c7 (L73H) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-13 -->
# ROW 8.3 — `alpha_s_rlong · AU_RLONG_DIFF(-1)`, RE-LANDED ALONE ON THE 8.4 + 8.2 BASE. Tag `L74A`
Clauses: `dd_twin/aux/STANDING_CLAUSES.md` @ `888e3fbdd1` (v3)
Script: **`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_8_3.py`**, DERIVED from `apply_3_3_rlong.py` (kept
unchanged as the record). **22 anchors, all dry-run against HEAD `4875e556` and matched exactly once**
(financial.mod 10, financial.m 9, fragility_probe.m 1, build_joint_mce.m 2).
Snapshot: `research/model_build/dd_twin_port/lean/snap_8.3/` (bytes; `shasum` in this file's §Snapshot).

## Object
Production's fifth `s_gap` leg (`au_pac.mod:2878`, identical forward branch `:2894`):
`− alpha_s_rlong · [ ((i_10y_eh(-1) − cp_gap(-1) − i_ss − tp_ss) − (pi_c(-1) − pi_ss_au)) − ((ibar_us(-1) − i_ss_us + ustp_gap(-1)) − (pi_us(-1) − pi_ss_us)) ]`,
`alpha_s_rlong = 0.02` (`model_facts.py`: FRESH, `au_pac.mod:1245`), `rho_s = 0.775`.
Twin: a residual-free static identity `AU_RLONG_DIFF = (AU_PV_I + AU_TP_GAP − (AU_PI_C − au_pi_ss)) − ((AU_IBAR_US − au_iss_us) + AU_USTP_GAP − (AU_PI_US − au_piss_us))`, read at (−1) in
`AU_S_GAP` with `au_s_rlong = alpha_s_rlong × S_BRIDGE = 2.00` (the block's coefficient-bridge convention;
every bracket term PERCENT/q). **Never measured alone**: 3.3 reverted inside the L35B joint (§1.-324).

## What was re-checked rather than inherited (the 8.2 lesson — the script, not the spec, goes stale)
| item | finding | status |
|---|---|---|
| the AU half's object | `AU_PV_I` is now row 8.2's **belief-core PV** = production's `pv_i` under `PVMODE_i == 0` (`au_pac.mod:2824`) — **more** faithful than L35B's realised-state PV, not less | `[stated]` |
| execution order in `financial.m` | every input the history block reads exists **before** the `h7_win` anchor (:816): `r31_pi_ss` :347, `AU_PV_I` :367, `r31_own` :413, `AU_USTP_GAP` :440, `AU_PI_US` :461, `AU_TP_GAP` :789; `dyn_ols(AU_S_GAP)` runs **after** (:900), so the fixed term exists when the OLS parses it | `[stated]`, grep |
| the old "would DOUBLE-COUNT tp" comment | **false since rows 7.6/8.2** (`AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y`); the reason that survives is `res_AU_I10Y`, which absorbs on history what the law omits. Restated `[superseded]` in the equation comment | fixed in script |
| **the HY regime** | ⚠ **a specification point the 3.3 script could not see.** The HY exhibit builds **FIN-ON** (`class_table_probe.m:352`), so its 10-y is Form A's model-consistent EH average. Left alone, the HY rlong leg would read the **backward** belief PV inside a **forward** 10-y regime, while production's REGIME=2 makes `pv_i` forward (`:2827`) and the rlong leg reads `i_10y_eh = pv_i + tp + cp_gap` (`:2833`). **R20** rewrites `AU_PV_I → (AU_I10Y_GAP−AU_TP_GAP−res_AU_I10Y)` inside `AU_RLONG_DIFF` in FIN-ON builds only — **exact** (it is Form A's expected-path half by the line Form A just wrote), **no new lead**, asserted (one law, one token, `AU_PV_I_UIP` untouched). The MCE file of record is FIN-OFF, so MCE reads the belief PV — **consistent with its own 10-y**. Side effect worth naming: Check T's pinned claim *"in any FIN-ON build AU_PV_I loses its only reader"* **stays TRUE** | new, pre-registered here |
| stale prose | five sites still asserting *"alpha_s_rlong NOT PORTED"* that 3.3 never reached (R15–R19), restated `[superseded 2026-09-13]`, none deleted | fixed in script |
| Check V | L35B found `au_s_rlong` **untagged**; the report now prints it on a value line tagged PORTED | fixed in script |

## ⚖ THE OLD LEDGER'S THREE RE-LAND CONDITIONS — each addressed on its object, none waived by this row
Row 3.3 (§1.-324) listed: (a) M4 measured; (b) row 3.6's object owned; (c) R17 answered or an
adjudicated re-pin before any battery that lands a lagged 10-y.
- **(a) MET** — M4 LANDED (§1.-328): rlong owns the permanent-supply RER flip, gain matched 8.889.
- **(b) its KILL is gone, its OBJECT is not.** (b) existed because L34A/L35B killed on the production
  sign of `eps_g/exports_pct`, and 3.6 names the upstream cause (the policy rate falls on `eps_g`).
  Under v3 clause 3′ that cell is scored against the **class** (`eps_g | exports_pct | −0.83..−0.28 |
  AGREE−`), and the twin's base is **−0.0176, right-signed**; the `eps_g/policy_rate_ann_pp` disagreement
  is already `OPEN-KNOWN (ratcheted)` in D3. **Row 3.6 stays OPEN**; this row does not claim to pay it.
  ⚠ **VERIFIER: this is reasoning about which clause applies, not a ruling. If you read (b) as still
  binding, STOP here.**
- **(c) ANSWERED** — R17 is RULED (§1.-343, adjudicated re-pin with the reason) and R49 (§1.-409) made
  `FX_Q1_POS_PIN` a disclosure ratchet; row 8.2 already landed a lagged 10-y under exactly that state.
  Moreover this leg enters at (−1), so it contributes **exactly zero at Q1** and cannot move `irf_s(1)`.

## Predictions (base = `L73H`)
| # | prediction (in the instrument's units) | a miss means |
|---|---|---|
| **P1** | build: 22/22 anchors; `AU_RLONG_DIFF` declared + cherrypicked; financial report prints C-R1..C-R6 PASS, `au_s_rlong = +2.0000000000` PORTED, C-P65 `|t| < 2` (L35B: −0.095, t −0.08); endo 388 → **389**; PILOT ALL PASS; Check H PASS; `dynare/` clean | C-P65 `|t| ≥ 2` opposite-signed ⇒ imposing against a significant estimate, escalate — not a silent land |
| **P2** | R20: the HY build log prints `build_joint_mce ROW 8.3: AU_RLONG_DIFF AU half re-pointed to Form A`; `consumption_joint_hyb.mod`'s `AU_RLONG_DIFF` law carries **no** `AU_PV_I`; `consumption_joint_mce.mod`'s **does**; Check MF PASS | the generator asserted ⇒ joint formatting differs from the regex; fix the anchor, never the assert |
| **P3** | ⭐ **CLASS EXIT (magnitude).** `eps_i/real_exchange_rate_pct` deepens from −0.4931 (R0) / −0.4949 (PF) / −0.4931 (HY) to **R0 ∈ [−1.25, −0.70]**, **PF ∈ [−1.25, −0.70]**, **HY ∈ [−1.60, −0.70]**, all INSIDE −2.4..−0.4. Ground: L35B's rlong leg added ≈ −0.44 at the peak (−0.594 → −1.037), and the bracket's two live inputs (the 10-y, +0.2058 then vs +0.2062 now; `AU_PI_C`) are essentially unchanged | shallower than −0.60 ⇒ L35B's decomposition does not transfer to the belief-state UIP base; deeper than −1.60 ⇒ a CPI–FX feedback the M4 decomposition did not see |
| **P4** | ⭐ **CLASS EXIT (phase) — the row's stated exit and 8.5's failure mode.** R0 trough **Q7–Q10**; `fx_ok` **true in all three regimes**, `fx_tq ≤ FX_WIN = 12`; `irf_s(1)` byte-unchanged (+2.361e-08, the leg is lagged). ⛔ **`fx_tq > 12` in any regime is a clause-1 REVERT, said in advance**; `FX_WIN` is not touched on either branch | a late trough ⇒ the rlong accumulation (ρ 0.775 on a lagged, slowly-decaying bracket) shifts the phase exactly as 8.5's bridge did |
| **P5** | clause 3′: **no newly lost class sign**; clause 6: **2×-edge NEW 0**; D1 solves; D5 walls hold (PILOT, BGP, PF W2/W3a-c, E2/E3, three exhibits' TIER 1) | a kill, adjudicated as such |
| **P6** | D2 (disclosure): RER is already INSIDE in all three, so **14/15/17 ± 1** from downstream legs (`eps_i` exports/imports/investment, `eps_s` CPI/imports) | a move ≥ 2 in a regime is adjudicated by cell, not assumed |
| **P7** | `#NOBAND` arms move a lot and are **printed, not scored**: `eps_ustar`/`eps_pop_bar`/`eps_pibar_au` RER (L35B: ustar −0.52, pop_bar −0.51, pibar_au +1.27) | none — stated so that a large number there is not read as a finding |
| **P8** | `eps_tp` (NA sign band): a term-premium rise enters the bracket through `AU_TP_GAP` ⇒ RER turns **negative** (appreciation) from Q2, from +0.0011 today; reported only | positive ⇒ the premium does not reach `AU_RLONG_DIFF` under the joint model |
| **P9** | guards: **Check T FAILS** on `m10_rlong_split_probe.m`'s pinned premise (*"AU_S_GAP law carries no au_s_rlong term"*, TRUE → FALSE) and the coverage map's `s_gap` row needs restating — both **owed re-pins on landing**, not defects; Check V PASS; Check U owed | a Check T failure on any **other** claim is new and read before landing |

**Controls that can be seen to fail:** C-R1 (law + NaN mask, independent recomputation), C-R2
(`AU_CP_GAP` absent, grep), C-R3 (both structural zeros asserted live), C-R4 (bridge value + absence),
C-R6 (exactly one estimated parameter), R20's three asserts, and the exhibits' own C-H controls.

## Snapshot
```
65890072211040b10deb2b9c9b81d751b9eff74c  build_joint_mce.m
6d175166fda2f7688df67cd36e02e6768e1a6e79  financial.m
162bdd8edb77fa695a3ec02a2fc92efa7d4d140b  financial.mod
139ae34e0df8f0ca0f144e98eb7f50b4f97e09e8  fragility_probe.m
```
Revert = copy these four back and verify the hashes.

---

## ⛔ ADJUDICATION — battery `L74A`, 2026-09-13. **ROW 8.3 REVERTS (clause 1 via D1, and clause 3′ via D3).**
Evidence archived: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_8_3_evidence/` (L74A.done, the three exhibits, the
class table, the financial report, the equivalence report, and the HY attribution probe + its report).
Scoreboard: `KILL(S): D1; D3; D5 (new wall failure: HY monetary exhibit TIER 1)`.
Verifier read (a) on the prereg + diff: **PASS** (before the battery; findings folded in below).

| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | 22/22 anchors, idempotent re-run 22 NOOP; `au_s_rlong = +2.0000000000 PORTED`; C-R1..C-R6 PASS; C-P65 **−0.757, se 1.066, t −0.71** — no escalation; endo 388→**389**; PILOT ALL PASS; Check H PASS; Check V PASS (the tag fix worked); `dynare/` clean |
| P2 | **MET** | `consumption_joint_hyb.mod:2140` reads `(AU_I10Y_GAP-AU_TP_GAP-res_AU_I10Y)`; `consumption_joint_mce.mod:2146` keeps `AU_PV_I`; Check MF PASS |
| **P3** | ⛔ **MISSED — DEEPER THAN THE BAND I PREDICTED, STILL INSIDE THE CLASS BAND** | R0 **−1.5042** (predicted −1.25..−0.70), PF **−2.0046 @Q10** (predicted −1.25..−0.70), HY **not computable**. Class band −2.4..−0.4: R0 and PF INSIDE. ⇒ L35B's ≈ −0.44 rlong contribution does **not** transfer to the belief-state UIP base: here it is ≈ −1.01 (R0) and ≈ −1.51 (PF) |
| **P4** | ⚠ **VERDICT MET AT THE WALL'S EDGE** | `fx_ok` **true** R0 and PF; R0 trough **Q12** (predicted Q7–Q10) — exactly `FX_WIN`; `irf_s(1)` +2.361e-08 **byte-unchanged** as predicted. HY: exhibit crashed, not a measurement |
| P5 | ⛔ **MISSED — TWO KILLS** | **D1**: the HY **no-shock reference** does not converge (`converged false, relres Inf` at rung T=100; the exhibit's own solve reaches maxit at err 3.6e-06), so all 12 HY arms are REFUSED and the HY exhibit dies indexing a truncated path. **D3**: `MCE eps_s/policy_rate_ann_pp` class AGREE−, **−0.0884 @Q7 → +0.1084 @Q21**, NEW, not reached by R50's lobe exemption. Clause 6: 2×-edge NEW 0 |
| P6 | ⛔ **MISSED** | D2 R0 **14→12**, MCE **15→10**, HY 17→0/0 (unscorable). Leavers include `eps_i/exports_pct` (R0 −0.29→−0.96, PF −0.30→−1.26), `eps_i/gdp_pct` (R0 −0.66→−0.99, PF −0.33→−0.71), `eps_s/cpi_inflation_yy_pp` R0, and PF `eps_s` gdp/imports/policy |
| P7 | as stated | `#NOBAND`: `eps_pibar_au/RER` R0 +1.354 / PF +1.791; `eps_ustar/RER` R0 −0.487 — printed, not scored |
| P8 | **MET** | `eps_tp/RER` +0.0011 → **−1.3593 @Q7** R0 / −1.4338 PF: appreciation, as predicted |
| P9 | **MET** | Check T FAIL (the pinned `m10_rlong_split_probe` premise), Check Z 44→46, Check Q 19→24 — all owed only on a landing, and this row does not land |

### ⭐ THE HY FAILURE IS ATTRIBUTED — AND IT IS NOT R20
One probe (`p83_hy_attrib.m`, the class table's own HY idiom, three variants of the generated file):
```
A_as_built           ok=0 relres=Inf  (fails at rung 100)
B_R20_undone         ok=0 relres=Inf  (fails at rung 100)   <- rlong reads the belief PV AU_PV_I
C_no_rlong_CONTROL   ok=1 relres=6.844e-16                  <- the L73H base, reproduced
```
⇒ **the rlong leg itself makes the HY baseline unsolvable**; the Form-A substitution I added is
**exonerated**. (The probe's `resol` side-check threw on a call signature and says nothing either way.)

### 📐 THE MECHANISM — `[inferred]`, stated with what would falsify it
C-R1 prints `sd(AU_PV_I) = 0.0016` against `sd(AU_PI_C) = 0.3449` on history: **the bracket is almost
entirely CPI inflation**. The leg therefore acts as a **FX → CPI → FX loop**: appreciation lowers
`AU_PI_C`, which raises `AU_RLONG_DIFF`, which appreciates further (gain 8.889 on the bracket). Every
symptom fits: the monetary trough **tripling and moving 5 quarters later** (the 8.5 bridge's signature
again), **`eps_tp`'s** RER appearing from nothing, **`eps_s`** gaining persistence enough to turn the MCE
policy rate positive, and a **HY baseline** with a 40-lead 10-y that no longer converges.
⚠ **Not measured here:** the loop gain itself (a decomposition of `AU_S_GAP` on `eps_s` into the rlong
leg's `AU_PV_I` vs `AU_PI_C` halves, twin and production). Production carries the **same** leg and its
REGIME=2 passes BK, so if the loop is the cause the difference is in the twin's FX→`AU_PI_C`
pass-through, not in this port — consistent with M5A's finding that 65 % of the CPI gap is the
import/FX source, but **that link is an inference** and is filed as a measurement row, not asserted.

### Stop rule (driver §4 Phase 8)
The row's **class exit is met** in R0/PF (magnitude inside, trough ≤ Q12); it reverts on **walls**
(D1, D3), not on the exit. No adjudicated fix is available without the mechanism, so none is attempted:
**disclosed and filed (ledger row 11.13)**, the phase continues.
⛔ **NOT CLAIMED:** that the port is wrong. Its bracket is production's term for term (verifier read
(a)), and production's own certificate is −1.32 @Q8 — the twin moved from 37 % to 114 % of it in R0.

---
## 🔁 RE-RUN as row 8.5's adjudicated fix, on the 11.14 base — battery `L80A`, 2026-09-14. Predictions BEFORE the battery.
`apply_8_3.py` 22/22 anchors on the 8.5 tree; snapshot `snap_8.3_L80/` (HEAD financial.mod/fragility_probe.m/build_joint_mce.m + financial.m post-8.5).
| # | prediction | a miss means |
|---|---|---|
| S1 | ⭐ **D1: the HY no-shock reference SOLVES.** §1.-417 killed on it; §1.-418 traced the loop to a CPI response that did not turn; 11.14 fixed that and 11.15 fixed the ramp | HY refuses ⇒ the FX→CPI loop is intrinsic, revert both |
| S2 | R0/HY `eps_g/exports_pct` back to class sign (≤ 0) | still + ⇒ revert both; 8.5 disclosed as needing a different counterweight |
| S3 | `eps_i` RER stays inside −2.4..−0.4 (L74A alone gave −1.50; with 8.5 and a turning CPI, predicted −0.9..−2.0); `fx_ok` true all regimes | beyond −2.4 OUTSIDE (disclosure); beyond −4.8 clause-6 kill |
| S4 | MCE `eps_s/policy_rate_ann_pp` (L74A's D3 kill, −0.0884 → +0.1084) — risk restated, not predicted away | a kill ⇒ revert both |

### ⛔ `L80A` ADJUDICATION — 8.5 + 8.3 BOTH REVERT (register §1.-424). Evidence `ROW_8_3_L80A/`.
| # | MET? | evidence |
|---|---|---|
| S1 | ⭐ **MET** | D1 PASS — the HY no-shock reference SOLVES with the rlong leg live (§1.-417's kill was the non-turning CPI + the ramp, as §1.-418/§1.-420 traced) |
| S2 | ⛔ **FALSIFIED** | `eps_g/exports_pct` WORSE: R0 +0.1139 @Q32, MCE +0.0466, HY +0.1132 (8.5 alone: +0.023). The long-rate leg AMPLIFIES the late depreciation instead of offsetting it |
| S3 | **MET** | `eps_i` RER −1.3146/−1.2559/−1.8853 inside; `fx_ok` true |
| S4 | ⛔ **MISSED** | MCE `eps_s/policy_rate_ann_pp` −0.0812 → +0.0975 (the L74A kill again), plus MCE `eps_i` unemployment (+0.0377 → −0.0547) and `eps_s` unemployment (+0.1696 → −0.2006): D3 7 lost; D5 R0 + PF monetary TIER 1 false (a peak sign); clause 6 NEW `HY eps_i/gdp_pct` −1.3673 |
**Verdict: REVERTED** — both rows' sources restored to HEAD bytes (`git diff HEAD` empty on the four files). What the pair proved and keeps:
(1) 8.3's HY solvability defect is GONE on the 11.14 base; (2) 8.5's FX-phase defect is GONE; (3) the remaining obstacle is **not** the FX
block's units or phase — it is the **response of exports and labour to a larger exchange-rate swing**: with both legs live the RER on
`eps_i` doubles (−0.49 → −1.31) and the twin's exports/unemployment/policy paths flip in MCE. ⇒ filed as ledger row **11.17** (measure the
exports and employment responses to an exogenous `eps_s` path, twin vs production, before any FX-block re-land). Phase 8 continues (stop rule).
