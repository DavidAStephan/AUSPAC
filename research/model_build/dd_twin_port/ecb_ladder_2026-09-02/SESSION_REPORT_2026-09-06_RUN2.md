<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
# SESSION REPORT — autonomous run 2, 2026-09-06 (ECB dd-form ladder, Phases 3–6)

Protocol: `NEXT_SESSION_PROMPT_AUTONOMOUS_PHASES_3_6.md` §D.3. No question is asked of the principal here; every open decision is a memo in the repo.

## What landed

| row | register | tag | outcome |
|---|---|---|---|
| **4b-M6** — the wage curve's forward slack PV under MCE/PF | §1.-334 | L39A *reserved, never minted* | **REVERTED on clause 1** |
| **M6** — the `AU_PQ_TARGET` split and `AU_PQ_HAT`'s legs | §1.-335 | M6A | **MEASURED — OUTCOME U** |
| **3.8** — the twin's `AU_U_GAP` on permanent supply shocks | §1.-336 | 3.8A | **MEASURED** |
| **4c-H4** — the §0 terminal rule's two defects | §1.-337 | H4A | **MEASURED** |

**M6 (OUTCOME U).** The twin's PAC price target is owned by the ULC LEVEL `AU_PQ_O`: `share_O(Q6)` = 92.50 % (`eps_ustar`) / 92.83 % (`eps_pop_bar`). The finding is stronger than the letter — the 7–8 % that `AU_PQ_HAT` carries is itself 94–99 % `AU_PIW_GAP`, and `dv(AU_PQ_O)` is 157 % wage input against −57 % productivity with an exactly-zero residual. **Both parts of the target are the wage.** `AU_U_GAP` reaches prices as leg #1 of `AU_PV_U` (57.8 %/59.8 % @Q6), not through its own `AU_PQ_HAT` leg (0.09 %). **FX does not reach the CPI through the wage curve**: the `AU_S_GAP` term of `AU_PV_U` is 0.0007 % @Q6.

**3.8.** The twin's Q1 defect is a **missing trend-netting worth 11.110×**: production nets a permanent labour-supply trend to 0.090006 per unit of shift, the twin passes it whole (+1.0387 / +1.0000 pp @Q1 against certificates +0.0762 / +0.0325). That alone is 95.05 % of the `eps_pop_bar` Q1 gap. The Q6 reversal is **employment**, not participation. `AU_DPOP_BAR` is exactly 0 on both shocks yet **wired and live** — unfed, not broken, which is R20's object. Repairing `AU_U_GAP` toward the certificate would **raise** the twin's wages early (+0.174 pp @Q1).

**4c-H4.** The §0 terminal rule returned UNDECIDED because the hump statistic **conflates two objects**: a last-column excursion that is **non-monotone in T**, and a stationary interior feature at Q135 (+0.000789 %, ratio 0.007421). The amended rule — an amplitude arm on `TERMINAL-1`, a hump floor on `PHASE-2`, the floor being `FX_PHASE_TOL = 0.02` **read** from the pin and ported from `check_bk_var.m:176` — returns **TERMINAL-ARTEFACT**, invariantly at tol/2, tol and 2·tol. R19's option (b) is evidenced, and a new **(b′)** is recommended: amend the rule *and* report the two components separately.

## What reverted, and the finding

**4b-M6.** The build was clean and passed verifier read (a). Its first no-shock PF fixed-point solve refused at `pf_termpe.m:210`: host `AU_PQ_NM`'s ULC-level drift rose 7.6× and stopped being constant (four-window spread 0.851 against a 0.30 wall). Three further arms established the mechanism: **ARM Z** (anchor started at 0) refused *three* hosts, so the initial condition is not the cause; **ARM Y** (report-only) showed the terminal column innocent and named the twin baseline's **parked** `AU_U_GAP` as the object — the forward PV prices a gap that sits near −1 pp for all 400 quarters at a gain of 0.8–1.6 where the backward VAR prices it at 0.0633, and `au_w_kappa`/100 = 2.9 turns that into ~+1.5 %/q of extra wage growth for a century of quarters; **ARM W** (diagnostic `res_decay` 0.9) does not converge on the ON path at all. **The port is not wrong, it is slow**: a ρ = 0.995 anchor has a 139-quarter half-life and a 400-quarter window is 2.9 of them. This is production's own §1.-47 finding seen from the PF side, and the second instance of the sentence already written at `build_joint_mce.m:73-77`. The revert was executed by file copy from the stage snapshot with printed hash-equality on all five files; the revert battery is waived on that byte-identity.

## Provisional rulings

**None adopted.** Two memos filed for the principal, neither taken:
- **R21** (§1.-334) — is 4b-M6 closed negative as specified, or re-specced? Four options with ARM Y and ARM W's evidence; option (a) not recommended (the arms bracket it), option (iv) MEASURED-NEGATIVE at one value. Recommendation: (i) or (iii). No code was written under it, so no reversal path is needed.
- **R20** (§1.-336) — may the `AU_DPOP_BAR` population port killed at K7 be re-opened? It had been *named* as `L40A`'s gate since the 3.8 spec but never written; it is now a memo carrying 3.8A's two data and four options. Recommendation: (b), the netting repair only, which is where 95.05 % of the measured gap is and which re-opens nothing.

R19 (the HY `fx_phase` row) gains 4c-H4's evidence and a fourth option. R17 and the R18 number collision are unchanged.

## Both verifier reads (b) STOPPED, and what that caught

The session rate limit killed both reads mid-row; they were taken after the reset and **both stopped**.

- **4b-M6** — a **100× unit mislabel** in the filed record: the wage term was written `+1.564e-02 %/q` when the host's LHS is a fraction per quarter, so the value is `+1.5641e-02` per quarter = **+1.56 %/q**. It had reached four places, including **R21's own arm table, where it contradicted R21's correct figure two paragraphs below by 100×** — in the document the principal must read to rule. Corrected in three files plus an addendum; the commit message is immutable and is corrected in the record. This is exactly the two-unit-class seam `CLAUDE.md` names as the project's repeated failure.
- **4c-H4** — three narrative defects, none in the probe: a crossing story (*"the argmax jumps to Q135 and stays"*) **refuted by the row's own T=300 run**; a seven-significant-figure claim that only two of three horizons supported; and an over-claim that C-R7 had given C-H8 the negative arm it lacks. All corrected in the adjudication, register, SYNTHESIS and the probe's printed output.

The 4c-H4 read also **upgraded a control**: it observed that C-R4's three synthetics classified identically under both rules, so the control proved *reachability* and never that either new clause changes an answer, and it named the missing case. A fourth synthetic was added and the probe re-run — an interior stable hump *below* the floor returns PHASE-PROPERTY under the current rule and UNDECIDED under the amended one. **C-R4 is stronger than when the row was filed.**

## Guard state

`B F C V R T S L X Y D A H O MJ MF Q` **PASS**. `Z` FAIL (41 findings, every one a deliberately-pinned OPEN defect, unchanged all session). `BR` FAIL (1, backlog by design, unchanged). Twin state **unchanged all session**: endo 373 (aux 66) | exo 122 | param 738 | `mod_sha1 737d70bf9331`. Battery of record stays **L38D** — no battery was run this session and none was owed. No pin was written. `dynare/` untouched.

## Where the ladder now stands

⛔ **Every remaining non-ruling row is blocked.** 3.4 is parked behind Phase 3; 3.3b, 3.5, 3.6, 3.7, 4b-M1/M2/M3, 5.2–5.4 and 6 are blocked on other rows or rulings. **Row 5.1 is UNBLOCKED on its own dependency (4c-H3 landed at §1.-333) but Phase 5 does not open**: §C's rule is *"Phase 5 opens only when Phase 3 is landed (with findings) and 4c-H3 is landed or measured-omission"*, and **Phase 3 is PARKED (§1.-324)**, not landed. The gate is the phase's, not the row's.

**The ladder cannot advance further without a principal ruling.** Open and awaiting: R1, R2, R4, R5, R6, R14, R16, R17, R18 (+ its number collision), R19, R20, R21.

## Commits pushed (7 this session, all on `main`)

`112c7c4b` §1.-335 M6 · `1c3845b6` §1.-334 4b-M6 · `fa248dfd` §1.-336 3.8 · `0a3d4a60` the P8 instrument repair · `adf7c88d` §1.-337 4c-H4 · `34fce9be` the R20 memo · `1c73c982` both verifier corrections.

## Instrument lessons (all three cost a run, none cost a battery)

1. **Derive a comparison wall from the precision of the source you compare against; never type one.** Row 4a-B3 lost two batteries to a 1e-15 wall against a 14-decimal print; 4c-H4's run 1 scored four exact-to-the-digit reproductions as failures for the same reason. Correct form: absolute, twice the half-ulp of the source's own print format.
2. **A probe that prints a comparison must prove it is comparing two different objects.** 3.8A's P8 line read the twin's own value as the certificate and printed `twin − cert = −0.000000` — a zero difference reads as a perfect match, not as a degenerate comparison. Repaired with a control that fails when both sides resolve to the same file.
3. **A max over a path can silently change which object it reports.** When a summary statistic is an argmax, print its argument's identity; when two candidate objects exist, report them separately rather than letting the max choose.

And one on carrying numbers: **a number transcribed from a probe into a memo loses its unit unless the unit travels with it as a word.** Write the unit class at every transcription, not once at the source.
