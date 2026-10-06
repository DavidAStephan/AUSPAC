<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: da0719e0 | written: 2026-09-08 -->
# ROW 3.6 — THE DRIVER'S §3 RE-ORDERING GROUND, RE-CHECKED **ON EVIDENCE**: R22(β) IS **INERT** ON 3.6's WHOLE NAMED CHAIN
Tag: L55R (battery of record; **documentary** — no MATLAB, no `.mod`, no coefficient, every number read from a committed artefact)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: research/model_build/dd_twin_port/lean/ROW_3.6.md
Snapshot: research/model_build/dd_twin_port/lean/snap_3.6/

## Object — the question was posed BEFORE the reading, and by someone else
`NEXT_SESSION_PROMPT_EMPLOYMENT_FIRST.md` §3 re-ordered the queue to put `3.8C` before the FX chain
on **four grounds**, of which two are about this row: **(2)** row 3.1's `eps_g/RER` kill "*its named
blocker is 3.6's object, the Taylor input `unemployment_gap_pp ← employment` — that is the employment
block, which is 3.8C*"; and **(3)** the class-band table, "`eps_g/policy_rate_ann_pp` is twin
**−0.0694 WRONG-SIGNED** against production **+0.2495 INSIDE** … **twin-own misses on legs where
production is fine**". The same §3 then instructs, for this row: "*re-check whether it is still
BLOCKED behind 3.3 **on evidence**, not on the ledger's old note.*"
⭐ **Row 3.8C supplies exactly that evidence at ZERO further cost** — its `L55A` arm built R22(β) and its
equivalence legs are committed at `L55A_evidence/equivalence_legs.csv`. ⚠ **PROVENANCE AND ITS LIMIT FIRST:**
`L55A` **ABORTED at the PF leg**, and these legs are valid anyway for a **checkable** reason — `grep -c
'pf_monetary_irf_report\|pf_e2_e3_report\|pf_phase2_report' dd_twin/parity/equivalence_battery.m` returns
**0**, the battery re-simulates R0 itself and ran to completion after the abort; the comparator is the same
file at `HEAD`. ⛔ **This row reads an existing artefact; it pre-registers nothing and claims no prediction**
— the question pre-dates the reading, the numbers do not.

## Measurement — 3.6's OWN named chain, HEAD vs R22(β) (verdict column quoted from the CSV, not paraphrased)
| leg (`eps_g`) | certificate | twin @ HEAD | twin under R22(β) | move | verdict |
|---|---|---|---|---|---|
| `policy_rate_ann_pp` | **+0.249476** @Q11 | −0.06940 @Q22 | **−0.06967** @Q22 | **0.393 %** | DEFECT, still WRONG-SIGNED |
| `policy_rate_qtr_pp` | +0.062369 @Q11 | −0.01735 | **−0.01742** | 0.393 % | DEFECT, still WRONG-SIGNED |
| `unemployment_gap_pp` | −0.384994 @Q6 | −0.12344 @Q5 | **−0.12342** @Q5 | **0.015 %** | `ATTRIBUTED(unported:employment) [employment]`, **32.06 %** of cert, RIGHT-signed |
| `exports_pct` | −0.05778 @Q19 | −0.01735 | **−0.01735** | 0.005 % | DEFECT (the leg §1.-324 says the FX block "faithfully transmits" this into) |
| `gdp_pct` (context, **not** an employment leg) | +0.98556 @Q5 | +0.90247 | **+0.90168** | 0.087 % | `ATTRIBUTED(unported:**fiscal**) [fiscal] · NEAR(chain)` — twin GDP is itself **91.5 %** of cert |
⚠ **THE LEG SWITCH IS DISCLOSED:** 32.06 % is against the **gap** certificate (−0.384994); §3's ground (3)
quotes the **rate** certificate (−0.31466), against which the twin is **39.22 %**. Both are printed so the
comparison cannot be read as the driver's own.

## Verdict — 2026-09-08
⛔ **THE DRIVER'S §3 RE-ORDERING FAILS AT ITS LAST STEP — AND ITS GROUNDS ARE RE-CONFIRMED, NOT FALSIFIED.**
A first draft of this row said "grounds (2) and (3) are FALSIFIED"; **the verifier struck it and was right.**
Ground **(3)** is a *description of the miss* — "twin −0.0694 WRONG-SIGNED against production +0.2495
INSIDE … twin-own misses on legs where production is fine" — and **every clause of it is re-verified by the
table above**. Ground **(2)**'s antecedent — the blocker is the Taylor input `unemployment_gap_pp ←
employment` — is likewise **re-affirmed**: the leg is still `ATTRIBUTED(unported:employment)`. What fails is
the **terminal identification**, "*that is the employment block, which is `3.8C`*": R22(β) re-bases the
employment host onto production's own architecture and moves **every leg in this chain by ≤ 0.393 %**,
leaving the `eps_g` policy rate wrong-signed at −0.06967 against a certified +0.249476.
⇒ **3.6's object is not R22(β)'s BASING.** ⛔ **An ordering that turned out not to help is not a refutation
of the evidence that motivated it**, and saying so was this row's own framing over-claim.
⭐ **The mechanism, with its own dependency disclosed:** `eps_g` does not move `AU_NSTAR_L`, so (β) is a
**deviation-identical re-parameterisation** on it but for the deleted `pe_n_o` + growth-neutrality forward
terms — worth ≤ 0.4 % here. ⚠ That is row 3.8C's control **C1**, and **3.8C's own C4 was NOT MEASURED**
(`AU_NSTAR_L`'s two-shock support rests on 3.8A's read, not on this battery). **The 0.393 % measurement does
not depend on C4; this explanation of it does.**
⛔ **AND INERT BASING EXCLUDES BASING AND NOTHING ELSE.** A first draft concluded "*the miss is in the
employment block's GAP DYNAMICS*" — **struck at the same verifier read**, because it is an attribution the
row disclaims two lines later and the CSV's own `why` field names other candidates it never tested: the
inherited **`gdp_pct` (Okun) → fiscal** miss (and twin GDP is itself only 91.5 % of cert), the belief
**COMPANION (P67)**, the **Okun/participation object (C-6)**, "*reachable only once the SUPPLY block's
unemployment law ports (P68)*". **One inert arm excludes one remedy; choosing among the survivors is a
measurement this row does not run.**
**Clause line:** no battery, no model change, no MATLAB ⇒ clauses 1–5 **NOT ENGAGED**; `dynare/` untouched,
no pin moved, `mod_sha1 737d70bf9331` unchanged. ⚖ **3.6 STAYS BLOCKED behind 3.3**, its ledger note extended
in place with the withdrawn readings quoted (§6.11). **Reversal:** a register entry. **NEXT:** the surviving
candidates above are four distinct objects with four distinct owners — naming which one carries the 32 % is
the next measurement, and it is not this row's to assert.
