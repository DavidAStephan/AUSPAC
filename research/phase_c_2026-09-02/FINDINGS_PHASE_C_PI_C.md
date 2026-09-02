# FINDINGS — PHASE C, the `pi_c` FULL PORT: **BUILT, MEASURED, REVERTED.** And the third revert is what finally locates the defect.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: eb05be33 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin at PC1 (reverted): endo 347 (aux 67) | exo 119 | param 702 | mod_sha1 355d05c18541 -->

**Prereg:** `PREREG_PHASE_C_PI_C_FULL_PORT.md`. **Batteries:** `C2BR` (green) → **`PC1`** → `PC1R`.
**NO MODEL CHANGE SURVIVES.**

---

## §1 THE STAGE BUILT CLEANLY AND STILL DIED

| | |
|---|---|
| ✅ `PILOT GATE` | **ALL PASS** |
| ✅ dimension triple | `endo 347 (aux 67) \| exo 119 \| param 702` — **CP-1 exact** |
| ✅ controls | **CC-1..CC-9 ALL PASS**; CC-3 EC disequilibrium **0.000e+00** at launch; CC-4 gap range **17.06** |
| ✅ legs moved | **115 of 136** — the cherrypick landed |
| ✅ shock battery | TIER-2 phase miss **63 → 62**; TIER-3 outside band **82 → 80** |
| ✅ INSIDE ratchet | **11 → 12** (monotone upward — an improvement) |
| ⛔ **kill clause 3** | **the SAME three legs sign-flip AWAY** ⇒ **REVERT** |
| ⛔ Check **Z** | 28 → **30** |
| ⚠ PF / RB3A | **ABORTED mid-battery** (see §5) |

---

## §2 ⛔⛔⛔ THE RESULT THAT MATTERS: THE ACCEPTANCE LEG IS **MONOTONE WORSE** ACROSS THREE INDEPENDENT, FAITHFUL PORTS

`eps_tot_perm/cpi_inflation_qtr_pp`, certified **+0.196527 @Q1**:

| state | twin | \|err\| |
|---|---|---|
| baseline (`C2BR`) | **+0.008374** | 0.1882 |
| `theta_rer` alone (§1.-263) | **−0.009584** | 0.2061 |
| `AU_PI_M` composite alone (§1.-266) | **−0.049199** | 0.2457 |
| **`pi_c` full port (this stage)** | **−0.074653** | **0.2712** |

⭐⭐⭐ **THREE DIFFERENT, INDEPENDENTLY FAITHFUL PORTS OF PRODUCTION'S OWN PRICE BLOCK EACH MAKE
THIS LEG WORSE, AND THE DAMAGE IS MONOTONE IN HOW MUCH OF THE BLOCK IS PRESENT.** `[stated]`

⇒ **THE "MISSING COUNTERWEIGHT" HYPOTHESIS IS NOW REFUTED IN ALL THREE OF ITS FORMS.**
§1.-263 proposed the import channel; §1.-266 supplied it and the leg got worse. This stage
proposed the **CPI-level error correction** — production's own `b_ECM_pc`, with the star level
built from production's own `p_C_star_level` — and the leg got **worse again**. **Adding more of
production's price block does not converge on production's answer.** `[stated]`

⛔ **That is not a small correction to the plan; it invalidates the plan's premise.** The driver's
joint STEP 2+3 was built on the counterweight idea. **It should not be built.**

---

## §3 ⭐⭐⭐ WHERE THE DEFECT ACTUALLY IS — TWO MEASUREMENTS THAT WERE ALWAYS ON THE REPORT

### 3.1 THE FX CHANNEL IS NOT THE DEFECT. IT IS ALREADY NEAR-EXACT.

`eps_tot_perm/real_exchange_rate_pct`: certified **−2.1330 @Q200**, twin **−2.1313 @Q65**,
verdict **INSIDE**. ⇒ the twin's real-exchange-rate response to a permanent ToT shock is right to
**0.08 %**. **Any explanation that blames the commodity→FX→import-price chain's *magnitude* is
refuted before it is written.** `[stated]`

### 3.2 ⭐⭐⭐ THE SIGNATURE IS **PHASE**, NOT LEVEL — AND EVERY STAGE SO FAR ADDED LEVEL MACHINERY

| | certified | twin (baseline) |
|---|---|---|
| `eps_tot_perm/cpi_inflation_qtr_pp` | +0.1965 **@Q1** | +0.0084 **@Q15** |

**Production's CPI jumps in the FIRST quarter of a permanent ToT shock. The twin's crawls to a
tiny peak fourteen quarters later.** ⇒ what is missing is an **IMMEDIATE pass-through**, and
`b_ECM_pc`, `p_C_level`, `p_C_star_level` and `AU_P_M_*_L` are all **level/anchor** machinery that
acts *slowly by construction*. ⭐ **That is why each of them made the leg worse rather than
better: they add persistence to a response whose defect is that it is too SLOW and too SMALL.**
`[inferred]` — the phase gap is `[stated]`; the causal reading is the hypothesis §6 hands on.

⭑ Production's own candidate for the Q1 jump is visible in the same equations: `pi_m_ne` carries
`b_sr_pm*(pcm_aud_level − pcm_aud_level(-1))`, a **short-run pass-through of the commodity-price
CHANGE**, which spikes exactly at the impact quarter of a permanent shock. The twin **has** that
leg (STEP 1 ported `au_pmne_sr`), so the question is not whether it exists but **what sign and
size `AU_PCM_AUD_L`'s own impact response has** — which nothing has measured.

---

## §4 ⭐⭐ THE OTHER HALF OF THE LEDGER — A STANDING SIGN MISS WENT TO **91 % OF CERTIFIED**

`eps_pibar_au/policy_rate_ann_pp`, certified **+0.150478**:

| state | twin | \|err\| | share of cert |
|---|---|---|---|
| baseline | **−0.055211** (sign miss) | 0.2057 | 37 % |
| `AU_PI_M` composite (§1.-266) | +0.073137 | 0.0773 | 49 % |
| **`pi_c` full port** | **+0.137017** | **0.0135** | **91 %** |

⭐⭐ **THE SAME CHANGES THAT RUIN THE ToT→CPI LEG DRAMATICALLY REPAIR THE `pibar`→POLICY-RATE
LEG**, monotonically, and in this stage carry it to within **1.4 pp of certified**. ⇒ the twin's
CPI chain is a **binding constraint on both, and they pull in opposite directions**. Any future
stage must expect to trade them off, and should say which it is buying. `[stated]`

⛔ **Still not a claim of cause:** this stage changed the CPI's import object **and** added the EC
leg **and** re-minted the price host's `h`. Three changes, one measurement.

---

## §5 ⚠ THE PF AND RB3A LEGS ABORTED — DISCLOSED, NOT DIAGNOSED

`PF BATTERY: ABORTED`, `RB3A PROBE: ABORTED`, both on a **segmentation violation whose stack trace
contains no repo frame** (`_pthread_tsd_cleanup` / `_pthread_exit`) — the §1.-66/§1.-232 signature,
which that ruling accepted as a **teardown** artefact. ⚠ **Here it fired MID-BATTERY, not at
teardown:** `pf_phase0` and `pf_phase2` regenerated (09:38) and `pf_phase2` got as far as
`CORRECTNESS relres = 1.119e-14 ... : true` before dying without writing its verdict line;
`pf_monetary_irf` and `pf_e2_e3` were **left at their C2BR vintage (08:56/08:57)** and their tokens
in `PC1.done` therefore describe a **345-endo model that no longer existed** — trap 43 exactly, and
the reason the token block prints mtimes.

⛔ **NOT SEPARATED FROM THIS STAGE'S CHANGE**, and I am not claiming it is unrelated: `C2BR` ran
the same leg to completion (341 KB of log) and `PC1` died at 20 KB. **Recorded as an open
observation.** It did not affect the verdict — kill clause 3 is independent of it.

---

## §6 WHAT THE NEXT STAGE SHOULD DO — AND WHAT IT MUST NOT

⛔ **DO NOT BUILD THE JOINT STEP 2+3.** Its premise is refuted (§2).
⛔ **DO NOT ADD MORE PRICE-BLOCK LEVEL MACHINERY** before §3.2's question is answered.

⭐ **MEASURE FIRST, AND IT IS CHEAP — A READ-ONLY IMPULSE COMPARISON, NO BATTERY.** Under
`eps_tot_perm`, compare the twin's `AU_PCM_AUD_L`, `AU_PI_M_NE` and `AU_P_QNM_L` impulse responses
against production's `pcm_aud_level`, `pi_m_ne` and `pQ_level_nm` — **at Q1 especially**. One of
three things will be true, and each names a different next stage:
1. `AU_PCM_AUD_L` has the **wrong sign at impact** ⇒ a single-object defect explaining all three
   reverts at once, and the cheapest possible fix.
2. It has the right sign but is **far too small** ⇒ the defect is in the ToT shock's transmission
   to commodity prices, upstream of the whole price block.
3. It matches ⇒ the defect is **downstream**, inside `pQ_level_nm`'s own short-run legs, and
   `theta_rer` is then the right object but needs the rest of `:2211` with it.

⚠ **Whatever it says, §2's monotone ladder stands: three faithful ports each made this leg worse.
A fourth port chosen without that measurement is a fourth revert.**

## §7 WHAT SURVIVES AS A STANDING FINDING

⭐ **The twin's CPI reads the WRONG IMPORT OBJECT, and that is independent of everything above.**
Production's `pi_c` (`au_pac.mod:3063`) multiplies `omega_pc` by **`pi_m_ne`**; the twin's `AU_CPI`
multiplies `au_pc_omega` by the **composite `AU_PI_M`**, which is also still a frozen varexo.
The mismatch is **narrow** — production's `pi_ib` (`:3067`) and `pi_ih` (`:3070`) *do* read the
composite and the twin's `AU_PI_IB` correctly follows them — which is why it reads as an error
rather than a convention. ⭑ Likely history: before PHASE C STEP 1 the twin had exactly one import
price series and used it; **STEP 1 removed that constraint and nothing re-read the equation.**
**Repairing it is a fidelity gain on its own merits, but it must not be landed alone** — this
stage measured that it moves the acceptance leg the wrong way.

⭐ **And `pi_c` is now fully portable:** `coverage_inventory.csv` gives it the blocker
`UPSTREAM:pQ_level_nm,p_C_level,p_C_star_level`, and all three are constructible today —
`AU_P_QNM_L` (STAGE A), plus `p_C_star_level` and `p_C_level` which this stage **built and
verified** (CC-1..CC-4 all PASS, EC disequilibrium exactly zero at launch). **The construction is
sound and liftable; it is the economics that refused it.**

---

## §8 THE REVERT RESTORED THE GREEN STATE EXACTLY

`PC1R`, **0 aborts**. `diff_legs` against the pre-stage snapshot: **136 legs IDENTICAL** — verdict,
peak quarter and value. Token diff against `C2BR` is the tag lines plus one transient (§8.1).
`PILOT GATE: ALL PASS`, `WALL 1` `6.208e-09`, `endo 345 | exo 119 | param 701 | mod_sha1
8e8a1d545158`. ⭐ **And the PF and RB3A legs ran to completion this time**, which is evidence —
not proof — that §5's mid-battery segfault was tied to the 347-endo model rather than ambient.

### 8.1 ⚠ ONE TRANSIENT GUARD FAILURE, TESTED RATHER THAN ASSUMED

`PC1R`'s in-battery sweep reported `CHECK C: FAIL (1 finding(s))` **against a model whose 136 legs
are bit-identical to `C2BR`'s**, where Check C passed. Re-running `check_coverage.py` standalone
and then the **full sweep** both return **`CHECK C: PASS`**, with every other guard back to its
`C2BR` verdict (`X` 1 OPEN `S4:beta_ct`, `Z` 28, `W` FAIL by design, `U`/`V`/`T` PASS).

⇒ **transient, and it is trap 43's class** — a guard reading an artefact the battery was still
regenerating (the §1.-244 U1 precedent: a false alarm from reading `check_equivalence` while the
equivalence leg was still writing its token). ⚠ **Recorded rather than dismissed:** the sweep runs
**last** in `run_step.sh` precisely to avoid this, so a flake there is mildly against the design
and is worth watching. **It is not adjudicated away and no pin was touched.**
