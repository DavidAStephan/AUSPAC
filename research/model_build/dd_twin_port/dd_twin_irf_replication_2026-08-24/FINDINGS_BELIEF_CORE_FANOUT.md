# FINDINGS — M2 SHARED-CORE FAN-OUT, STAGE 1 COMPLETE, STAGE 2 **HELD**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md`. **Stage 1 delivered in full: six
`PORT_SPEC_*.md`, one per block.** ⛔ **Stage 2 is NOT started, and this memo is why.**

⭑⭑⭑ **THE FAN-OUT WORKED, AND WHAT IT FOUND IS THAT THE SCOREBOARD IS WRONG FOR HALF THE
BLOCKS.** Five parallel readers plus one written by hand found four defects in the two artefacts
Stage 2 was to be built on — the shared core and Check B. Every one was confirmed independently
against sources the finder did not use. **Had Stage 2 run on schedule, five blocks would have
been built on them.**

---

## §1 ⛔⛔ FINDING 1 — CHECK B'S COMPARATOR IS **DORMANT** IN PRODUCTION FOR THREE OF SIX BLOCKS

Check B scores every block against production's frozen `h_pac_<block>_*` literals. In
**REGIME=0, production's default**, only three blocks read those literals `[stated]`:

| block | REGIME=0 form | `au_pac.mod` | Check B's comparator is… |
|---|---|---|---|
| `c` | frozen `h_pac_c_*` literals | `:2127` | ✅ what production runs |
| `pQ_nm` | frozen `h_pac_pQ_nm_*` literals | `:2207` | ✅ what production runs |
| `ib_m` | frozen `h_pac_ib_m_*` literals | `:2395` | ✅ what production runs |
| `ib_nm` | **analytical `kappa_pac_ib`** | `:2226` | ⛔ **DORMANT vector** |
| `ih` | **analytical `kappa_pac_ih`** | `:2181` | ⛔ **DORMANT vector** |
| `n_nm` | **analytical `kappa_pac_n`** | `:2250` | ⛔ **DORMANT vector** |

**Production says so in its own words** (`au_pac.mod:2246-2249`) `[stated]`:
> *"The `h_pac_n_nm_*` parameters stay DECLARED, ASSIGNED and REGENERATED (Tier-3 Leg A
> unchanged) as the **DORMANT** omega record — exactly the standing convention for the ib/ih
> kappa blocks, whose `h_pac_ih_*` and `h_pac_ib_nm_*` vectors are **likewise
> dormant-but-regenerated** (`check_gn_residuals` reads them as the omega)."*

And for `ih` the frozen literal was not merely replaced but **repudiated** (`:2159`) `[stated]`:
> *"replaces the frozen belief-VAR literal (**minted for the OLD mean-reverting `ih_hat`** ->
> permanent overshoot once `ih_hat` tracks the persistent income trend)"*

⛔ **Worse for `ih`: the dormant vector is minted at the WRONG DISCOUNT, and production's own
guard already says so.** `dynare/aux/satellite_fidelity_pin.txt:60` (Check N) `[stated]`:
> *"`b0_ih` is the ONE satellite coefficient that enters the h-vector (it sets the discount
> `delta=(1-b0)*beta_pac`). The satellite is at the PRE-PROMOTION **0.2974** while the live model
> runs **0.5397**. It does not bite TODAY only because `h_pac_ih_*` is adjudicated DEAD in every
> regime. **If `h_pac_ih` is ever revived, THIS MUST BE SYNCED FIRST or the vector is minted at
> the wrong discount.**"*

⭑⭑⭑ **CHECK B REVIVED IT AS A COMPARATOR.** Verified: `b0_ih` compiled **0.5397**
(`au_pac.mod:3937`) vs satellite **0.2974** (`aux_housing_inv.mod:73`).

### 1.1 WHAT THIS INVALIDATES — stated plainly, including my own published numbers
1. ⛔ **The `ih` port was killed by a bad measurement.** `CORE_proof/README.txt` records
   `REPRODUCED 1.13 % -> 0.00 %` with `ih_hat` at **2.58x** and attributes it to the `w_qn_*`
   split, "M3 content". The `ih` reader **refuted that arithmetically** — `ih_hat` enters the
   companion only via its own AR(0.699), identical in both models, so the `w_qn_*` split predicts
   **exactly 1.00x**. Regenerating production's h at its own **live** `b0_ih` gives
   `h(ih_hat) = 0.32951324`, **the twin's number to 8 s.f.** ⇒ **the overshoot was the discount,
   not the model.** ⚠ **The `w_qn_*` attribution in `CORE_proof/README.txt` is WITHDRAWN.**
2. ⛔ **The workflow's §1(c) weight table is computed on `h_pac_*` shares**, so the
   block-specific-vs-core split it reports is measured on dormant vectors for `ib_nm`, `ih` and
   `n_nm` — including the headline **"69.9 % is each block's OWN TARGET LAW"**.
3. ⛔ **§5's acceptance — "mean REPRODUCED >= 60 %" — averages six blocks, three scored against
   the wrong object.** ⚠ Live-only mean today is **7.27 %** (c 21.8, pQ_nm 0.0, ib_m 0.0) against
   the six-block **7.2 %**: numerically near-identical, which is why nothing looked wrong.

### 1.2 ⚖ WHAT IS **NOT** SETTLED, AND IT IS THE PRINCIPAL'S
**What should the twin's belief layer reproduce for `ib_nm`, `ih` and `n_nm`?** The twin's dd/PAC
machinery is built on the h-vector representation, and WALL 5/5b proves it reproduces production's
frozen h **bit-for-bit** when fed production's companions (4.7e-17 … 6.9e-17) — but that is a
statement about the MACHINE, not a claim that production uses those literals live. Three routes,
none of which I may choose:
  (a) score those blocks against the **analytical `kappa_pac_*`** form production actually runs;
  (b) keep the h comparator but **regenerate it at the live `b0_*`** first (Check N's own
      instruction), accepting that it scores a dormant object;
  (c) rule the three blocks **out of scope for Check B** and score them another way.
⛔ **Each changes what a tier SCORES ON, which §0 of the driver reserves to the principal.**

---

## §2 ⛔ FINDING 2 — THREE UNIT-CLASS ERRORS IN THE SHARED CORE ✅ **FIXED**

Found independently by the `ib_m` and `c` readers; confirmed by me from sources neither used.

| core term | twin class | production class | fix |
|---|---|---|---|
| `bc_gamma_oil_belief*AU_DPCOM(-1)` | FRACTION (`build_dbase.m:640`, diff of a log) | PERCENT (`au_pac.mod:4194` *"stderr 6.4933 … percent"*) | **×100** |
| `bc_delta*AU_YHAT_US(-1)` | PERCENT (`build_dbase.m:312`) | FRACTION (`au_pac.mod:3085` writes the visible `100*yhat_us`) | **/100** |
| `bc_psi_qm_wd_belief*AU_YHAT_US(-1)` | PERCENT | FRACTION | **/100** |

⭑ **The decisive corroboration is the twin's OWN code.** `build_dbase.m:649` builds this very
state as `AU_QM_GAP(t) = rho_qm*AU_QM_GAP(t-1) + psi_qm_wd*AU_YHAT_US(t-1)/100`, and
`mining.mod:204` writes `au_b_us_pcom*AU_YHAT_US/100`. **The core was the only place the bridge
was missing** `[stated]`.

**This is not cosmetic.** The core feeds the MINT, so a wrong bridge inside `AU_PI_GAP`'s law
corrupts the whole minted h-vector, not one display number.

⚠ **WHY THE HAND-PROOF MISSED IT.** §3 calls the core *"PROVEN on `dwelling.mod`"*. It is —
`dwelling`'s h carries essentially no weight on `dln_pcom`/`yhat_us`, so the proof never exercised
these legs. ⭑ **A proof on one block is not a proof of a SHARED artefact**, and that is the
general lesson: the fan-out's value was in the READING, exactly as §4 predicted.

**FIXED** in `dd_twin/aux/make_belief_core.py` and regenerated; the diff on
`belief_core_eqns.inc` is exactly four lines and nothing else. The fourth is `bc_psi_qm*AU_DPCOM`
→ `bc_psi_qm*(100*AU_DPCOM)`: `psi_qm = 0` today so the term is inert, but **a bridge that is
only right while a coefficient is zero is a trap for whoever revives it**.
⚠ **The core has NOT been re-proven on `dwelling` since the fix.** That is Stage 2's first act.

---

## §3 ⛔ FINDING 3 — CHECK B HAS NO HOST-UNIT BRIDGE, AND `pQ_nm` IS THE ONE BLOCK THAT NEEDS ONE

Production's `pQ_level_nm` is **PERCENT**-class (`au_pac.mod:2211`, `+ pi_ss_au = 0.625 %/q`); the
twin's host is `diff(log(AU_PQ))`, **FRACTION**. The other five production hosts are log/fraction
(`ln_c_level`, `ln_ib_level_nm`, `ln_ih_level`, `ln_n_level_nm`, `ln_ib_m_level`), so this is
keyed on the block and applies to `pQ_nm` alone `[stated]`.

⇒ Check B reads `pQ_nm`'s loadings **100x too small**. Applying the bridge moves `i_gap` from
ratio **0.0076 → 0.763**, inside the ok band. ⚠ It explains **one** of the five `scale` verdicts;
the `pQ_nm` reader attributes the residual to a block-diagonal companion (the `yhat_nm` route via
`kappa_pi → a_w_pi → a_pQ_w` is **11x** the direct leg) and a missing `rho_pQ_aux` partial
adjustment. **All three causes are needed; none alone closes it.**

⛔ **This RAISES today's baseline before any port lands** (`pQ_nm` REPRODUCED 0.00 → ~2.23 %).
It is an **instrument change, not a gain**, and it must be recorded as one. ⚠ Adding it is
"restating a wall onto the object the model imposes at the same tolerance" (§0 authority (c)) —
but it moves a pinned baseline, so I have **not** applied it.

---

## §4 ⛔ FINDING 4 — R3'S ADJUDICATION DOES NOT WORK; `EXPECTED` CANNOT SAVE AN `INERT`

R3 asserts *"open work reads as EXPECTED and only a NEW defect turns the guard red"*.
**It does not.** In `check_belief_fidelity.py`, `agree` increments only when `pv*ec > 0`; an
`INERT` state has `ec == 0.0`, so `pv*ec == 0` and it lands in `disagree = scored - agree` —
**whatever its verdict**. The verdicts file is consulted only inside the `ec == 0.0` branch to
relabel the row `INERT(exp)` and suppress a *finding*; it never touches the **ratchet** `[stated]`.

Reproduced: `pv = -0.126900`, `ec = 0.0` ⇒ `scored 1, agree 0, disagree 1`.

⇒ **Consequences, both live:** the `c` reader's step admits `AU_S_GAP`/`AU_S_GAP_LAG`, which mint
at exactly zero with `pi_m` unported, and predicts `wrong-signed ROSE 0 -> 2` **failing acceptance
despite adjudication**. The `pQ_nm` reader hits the same wall on four core states and recommends
omitting them from `eqtags` rather than minting exact zeros. ⚠ **`scale`, `SIGN` and a
REPRODUCED-fall have NO adjudication path at all** — the verdicts file reaches only `INERT`.

⚖ **Fixing this changes what the tier scores on ⇒ the principal's.** ⛔ I did not weaken Check B.

---

## §5 SMALLER CORRECTIONS, ALL VERIFIED

1. **The workflow's `aux_consumption.mod:277` citation is wrong.** `var_c` is at **`:231`**
   (tag `:230`); `:275-279` is inside `shocks;` and is empty of law `[stated]`.
2. **`a_n_y_w = a_n_y/w_qn_nm` un-does a weight `var_n` never applies.** Production has **two**
   non-mining gap objects: `yhat_nm_dem` (`:3156`) is **share-scaled**, so host legs (`b3_ib`,
   `a_pQ_y`) correctly divide by `w_qn_nm`; `yhat_nm` (`:2278`, *"belief-seam reader only"*) is
   not, and it is what `var_n` reads. ⭑ **Settled from the model, not from which value scores
   better** — the score-preferred choice happens to coincide, which is exactly when to be careful.
   The same 1.715x over-weight is in `prices.mod`'s `a_pQ_y_w`.
3. **Satellite-vs-live drifts recorded, not acted on** (production is READ-ONLY; Check N's class):
   `sigma_nm` 0.545 sat / 0.5366 compiled; `w_qn_nm` 0.6043 sat / 0.583 compiled;
   `rho_pcomgap` compiled 0.745 is **dead/divergent** — the load-bearing value is
   `1 - lambda_pcom = 0.90`. ⚠ Live `n_hat` (`:2199`) lacks the `/100` on `i_gap` that its sibling
   `ih_hat` (`:2192`) carries — **latent, masked by `a_n_i = 0`**.
4. **`var_c` cannot be ported the dwelling way.** `h_pac_c_var_c_hat_lag_1 = 0` exactly, so a
   `c_hat` state would be decoration. The `c` block's 61.8 % prize is **one misassigned
   coefficient**: `consumption.m:201` sets the mint target's `yh` weight to the **live/PV**
   `a_c_yh*wpv = 0.0862` where the companion loads it at **1.0**.
5. **`mining`'s `design2_spec.m` classification HOLDS** — `sigma_ibm` still 0, so `simple`/`kind dl`
   is unchanged and **no** `pilot_gate` WALL 6 edit follows. The place the dwelling diff must NOT
   be copied.
6. **The workflow's "33 parameters" for the core is 32**, per the generator's own count.
7. ⭑ **`ih`'s option (b) was REFUSED by its reader** — `a_ih_y*w_qn_nm` scores best
   (REPRODUCED 26.08 %) and is anti-faithful: production loads the **full** `a_ih_y` on a
   combination that IS the aggregate gap (`def_yhat_au`), and weighting it breaks the unit-LR
   restriction (`a_ih_y` equals `1 - rho_ih_aux` exactly). **Only argument for it was the score ⇒ refused.** That is the
   standing rule against tuning to a scoreboard, applied by the fan-out to itself.

---

## §6 WHAT WAS BUILT AND VERIFIED THIS SESSION

- **Six `PORT_SPEC_*.md`** — the five of §4's table plus **`PORT_SPEC_ib_nm.md`**, the block the
  table OMITS while §5's acceptance demands it ("all six blocks on the core").
- **`dd_twin/run_block_check.sh`** — Stage 2's per-block cycle (block → `build_joint` → Check B).
  ⭑ `build_joint` is in the loop because Check B reads the JOINT model; a block run alone would
  score the PREVIOUS wiring and report "no change" for a port that landed.
  ✅ **CONTROL: on an unchanged tree it rebuilt `consumption_joint.mod` BIT-IDENTICAL
  (`6bedf259de8e`) and reproduced Check B exactly**, in under a minute against the pilot's ~15.
- **Core bridges fixed** (§2) and regenerated; diff is exactly four lines.
- **Guards, one tree:** V/T/X/L/R/S/C **PASS**, B **PASS**, Z **FAIL(25)** by design.
  **TOTALGAP 99** (DEFECT 25 + UNPORTED 74), INSIDE 12, ATTRIBUTED-LEDGER 0.
- ⭑ **Two guards fired on MY OWN work and both were right:** Check G caught a stale parameter
  quote (deliberate, now `[superseded]`); Check R caught three names a spec proposes but that do
  not exist — pinned, each naming the file that will create it, **marked for retirement**.

## §7 WHY STAGE 2 IS HELD RATHER THAN STARTED

Stage 2 is **serial, one MATLAB at a time**, and its per-block gate is Check B. For three of six
blocks that gate scores a **dormant** comparator, and for `ih` a demonstrably **wrong-discount**
one. Building on it would manufacture exactly what §1(a) warns of — a fidelity number moving
independently of fidelity — and `ih` is the worked example: **a correct port was reverted because
the scoreboard was wrong.**

⚠ **NOT held for want of specs.** All six are written and each carries §4's seven items. `ib_m`,
`c` and `pQ_nm` are scored against LIVE comparators and could be built today. ⭑ **The `ib_m`
spec's prediction is the single largest available gain: REPRODUCED 0.0 → 100.0 %, mean 7.2 →
~23.9 %** — and it is the one block whose `EXPECTED` verdict §5 demands be *retired, not restated*.

⚖ **THE RULING NEEDED, in one line:** §1.2's (a)/(b)/(c) for the three dormant blocks; whether
§3's host bridge and §4's adjudication gap are fixed. **Until then Stage 2 can proceed on the
three LIVE blocks only, and I have not started it.**
