<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit) | repo-head: a678a4a3 | written: 2026-09-11 -->
# ROW W1.1 (+ W1.3) — ARM C: GIVE THE TWIN PRODUCTION'S OWN `eps_ustar`, AND DECOMPOSE ITS POLICY RULE
Tag: W11P (probe-only: no `.done`, no battery owed; a MEASUREMENT with no stage on the tree — Gate 1's own condition)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/parity/shock_defs.m, dd_twin/parity/shock_base_of.m, dd_twin/probes/w11_armc_probe.m, dd_twin/probes/run_w11_armc_probe.m, dd_twin/probes/w11_armc_probe_report_LIVE.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_W1.1/
## Object
Production fires `u_star_gap = 0.97·u_star_gap(-1) + eps_ustar` (`au_pac.mod:2714`) and normalises on
`u_star_gap` @Q1 (`make_shock_csvs.m:104`). The twin's wall, **ARM A**, steps the exogenous `AU_UBAR`
**permanently**; **ARM B** decays it at 0.97 from outside and is printed, not scored. **ARM C** fires
`res_AU_USTAR` through the twin's own ported law (`supply.mod:454`), normalised on `AU_USTAR_GAP` @Q1.
⛔ **The patch the workflow said was on disk is not, and never was committed** — `apply_W1_1_armC.py` is
REBUILT (a new `shock_defs` MODE `'armC'`, so every battery call site stays byte-identical).
⭐ **A STRUCTURAL PREDICTION, AND THE WORKFLOW'S OWN CONTROL IS EXPECTED TO FIRE.** In the compiled joint
model `AU_UBAR` and `AU_USTAR_GAP` are each read **only** through `AU_UBAR_EFF = AU_USTAR_GAP + AU_UBAR`
(`consumption_joint.mod:2787`; `:2790`'s `AU_NAIRU_REP` is report-only). ARM B and ARM C therefore put
the **same** `AU_UBAR_EFF` path into every equation, so the control *"ARM B and ARM C must differ, or the
new arm adds nothing"* should **fail** — and if it does, **ARM B has been the commensurable measurement
since P40**, printed in every battery. ⇒ W1.1's verdict can be read off ARM C *and* checked against B.
**W1.3** — `AU_I_GAP = ρ·I(-1) + π_r·PI_GAP(-1) + u_r·U_GAP(-1)`, each input accumulated through ρ.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| A1 | **C0** `shock_defs('armC')` = `shock_defs()` + one arm; `('equivalence')` still = `()` + 3; and an `--equiv-only` dry run after the edit leaves both scored CSVs **byte-identical** ⇒ otherwise the mode leaked into a battery |
| A2 | **K1** ARM C: max\|ΔAU_UBAR_EFF\| ≈ **1.0**, max\|ΔAU_NSTAR_L\| ≈ **0.010**, ΔAU_UBAR **exactly 0**; ARM A: ΔAU_USTAR_GAP **exactly 0** ⇒ if ARM C does not move `AU_NSTAR_L` it is not the channel the legs ride |
| A3 | **K2** max\|B − C\| over every leg and quarter **≤ 1e-8** — the workflow's "must differ" control **FIRES, as predicted** ⇒ > 1e-6 means some equation reads the two objects apart, and ARM C is genuinely new |
| A4 | **K3** ARM C at ρ = 1 reproduces ARM A: max\|A − C(ρ=1)\| **≤ 1e-8** |
| A5 | ⭐ **THE VERDICT: OUTCOME (ii), ROOT A REFUTED.** Rule, fixed now: a ROOT-A leg is **NOT FRAGILE** under C iff sign-correct at the certified quarter **and** its margin exceeds the move 3.8C's port produced on it under ARM A (`ROW_3.8C.md` P3: exports −0.0494, policy ann +0.2212, qtr +0.0553). Predicted: exports C@Q8 ∈ **(0, +0.0355]** (a decaying shock carries less capacity than a permanent one), policy ann C@Q10 ∈ **[−0.17, −0.05]** ⇒ **all three FRAGILE**. ⇒ (i) if all three clear their margins; (iii) if any is sign-wrong under C |
| A6 | **W1.3** under every arm the **u-term carries ≥ 90 %** of ΔAU_I_GAP at the twin argmax and at cert Q10, π-term the rest; identity residual ≤ 1e-12 ⇒ the policy-rate leg **is** the u-gap leg at HEAD |
## Controls — each with what would make it fire
**K1/K3** as above; **K2 is pre-registered to FIRE** and its firing is the finding, not a defect.
**Negative:** ARM A must leave `AU_USTAR_GAP` at exactly 0 — a non-zero means `res_AU_USTAR` leaks into ARM A.
**The rule identity** fires if the compiled Taylor rule carries a term the decomposition omits.
⚠ **Stated limit:** 3.8C's move under ARM C is **unmeasured** (no stage may be on the tree); A5 transfers
the ARM-A move as the yardstick — `[inferred]`, and the verdict says so.
## Kill clauses
None as kills: no model file is edited. Clause 4 in full. ⛔ No scoring decision is taken here — which arm
is the wall is ruling **W2.2**, and only under outcome (i).

## VERDICT — probe-only (`W11P`); every number is `w11_armc_probe_report_LIVE.txt`'s own line
| # | MET? + evidence |
|---|---|
| A1 | **MET** — C0: all four conjuncts true (printed separately); `--equiv-only` dry run after the edit: both scored CSVs **byte-identical** to HEAD ⇒ the new mode leaks into no battery. ⚠ First trial ABORTED on C0 itself: `isequal(NaN, NaN)` is false and every arm carries `decay = NaN`, and one `false` stood for a four-way `&&` (§H trap 7) — now `isequaln`, each conjunct printed |
| A2 | **MET** — ARM C: max\|ΔAU_UBAR_EFF\| **1.000000**, max\|ΔAU_NSTAR_L\| **0.010387**, ΔAU_UBAR **exactly 0**; ARM A: ΔAU_USTAR_GAP **exactly 0** |
| A3 | **MET — THE WORKFLOW'S CONTROL FIRED, AS PREDICTED.** max\|B − C\| over every leg and quarter **9.770e-13** (instrument paths 8.9e-16) ⇒ **ARM C adds nothing: ARM B, printed in every battery since P40, already was production's object** |
| A4 | **MET** — ARM C at ρ = 1 reproduces ARM A **exactly** (0.000e+00) |
| A5 | ⚠ **PARTIAL — PEAK EVIDENCE FOR OUTCOME (ii) ON THE POLICY PAIR AND RER, THE CLAUSE-3 OBJECT UNMEASURED; EXPORTS UNDETERMINED; MY FRAGILITY RULE COULD HARDLY SAY ANYTHING BUT FRAGILE.** Every leg flipped under ARM A and ARM C is smaller than ARM A (A5's own prediction), so "margin < 3.8C's ARM-A move" was near-certain — it measured nothing. ⛔ **And the prereg's "3.8C's move under ARM C is unmeasured" was FALSE:** L55A's own battery printed ARM B on 3.8C's model (≡ C by K2 at HEAD; the transfer to 3.8C's model is `[inferred]` — its spec touches neither `AU_UBAR` nor `AU_USTAR_GAP`) — `policy_rate_ann_pp` **+0.099284@Q18** and `_qtr_pp` **+0.024821@Q18**, `T1 sign MISS` (HEAD's ARM B −0.233853 / −0.058463, PASS); RER **−0.015318@Q21, MISS**; exports +0.083308@Q56, PASS, unchanged (`L55A_evidence/shock_battery_report.txt`). ⇒ under production's own instrument 3.8C still flips the policy pair's and RER's **peaks**. ⚠ Clause 3 kills on `t1b` at cert Q10; ARM B's Q10 value on 3.8C's model is on disk NOWHERE (`clause3_scan_L55A.txt` scored ARM A only) — a +0.099 peak bounds it, does not sign it; measuring it needs 3.8C on the tree, which Tier 1 forbids |
| A6 | ⛔ **MISSED AS PRE-REGISTERED.** At cert Q10 the u-term carries **89.0 %** under B/C against a ≥ 90 % band (ARM A 90.5 %; 99.0 % at the twin argmax Q4 under every arm); identity residual ≤ 5.3e-16. The u-gap carries the policy leg — but the band is scored as written, not redrawn |
**Controls.** K1 true · K2 fired (pre-registered) · K3 exact · negative (ARM A leaves `AU_USTAR_GAP` at 0) held ·
rule identity ≤ 5.3e-16. **Clause line:** no model file edited; clause 4 — C0's defect fired on the trial, in the
row's own code, before any verdict; repaired and disclosed. ⚖ **LAND (measurement).**
**Settles, and GATE 1:** (1) ⭐⭐ **ROOT A IS NOT REFUTED BY MEASUREMENT: L55A'S ARM-B PRINT FLIPS THE POLICY PAIR'S PEAK; THE CLAUSE-3 OBJECT (`t1b` AT CERT Q10) UNDER ARM B IS UNMEASURED —
and the new arm was never needed:** in **every** compiled variant (joint, PF, HY, MCE) `AU_UBAR` is read only through
`AU_UBAR_EFF` and `AU_USTAR_GAP` only through `AU_UBAR_EFF` and the report-only `AU_NAIRU_REP`, so ARM B is production's
object — MEASURED on the joint model (K2), `[inferred]` for HY and MCE, which carry leads. Exports stays undetermined. ⇒ **W2.2 is not taken** (it needs outcome (i), which nothing supports). ⛔ **A slip, caught before commit:** a line-prefix
rewrite overwrote the PREREG's A5/A6 rows with verdict text; restored verbatim from the pre-trial draft. (2) W1.3: the u-gap carries 89–99 % of the policy leg at HEAD, the channel 3.8C's repair moved.
