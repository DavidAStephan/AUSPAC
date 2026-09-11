# PROVISIONAL RULINGS — adopted by the ladder under the principal's 2026-09-04 no-pause instruction
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- protocol: NEXT_SESSION_PROMPT_AUTONOMOUS_PHASES_3_6.md §B. APPEND-ONLY. Each row = one adopted
     ruling Rk-P: the memo (analyst, Opus), the verifier read (c) PASS line, the register entry that
     adopted it, the dependants (ledger rows / stages built under it — their snapshot_pre_<row>/ are
     KEPT, never pruned), and the reversal path. A ruling the principal later reverses is struck
     through here with the reversing register entry, never deleted. -->

| ruling | adopted (register §) | option adopted | falsifier | reversal path | dependants (snapshots kept) | status |
|---|---|---|---|---|---|---|
| R3-P | §1.-312 | MEASURED OMISSION -- keep the -0.726524 aggregate loading, disclose §1.-246's cost (Check X `S4:beta_ct` re-adjudicated EXPECTED); renormalisation DECLINED | a battery on the renormalised config (`beta_ct=0`, others ×1/0.726524) holding TOTALGAP <= 107 and INSIDE >= 18 with no new TIER 1 sign miss | restore `dd_twin/aux/twin_structure_pin.txt:150` to OPEN; run row 1.8 LIVE from `snapshot_pre_1_8/` (does not yet exist) | row 1.8 DISCLOSURE | ADOPTED 2026-09-04 |
| R7-P | §1.-313 | MOOT as a supersession question -- discharged by ONE annex line in `workflow_sep2.md` §1; SYNTHESIS §7 stays acceptance + row-id namespace | Check O S1 fails on a row whose id IS in §7, or a landed row §7 cannot express | write the full annex document (`workflow_sep2.md` §2A) | none | ADOPTED 2026-09-04 |
| R9-P | §1.-314 | PF exhibits publish as DIFFERENCES of two paths with the baseline disclosed; level and level-decomposition exhibits stay BLOCKED (named row-5.2 acceptance line) | a certified leg moves beyond the solver floor when only the baseline's `res_carry` set changes, or any `pf_termpe` host not reading OWN | withdraw/redraw rows 5.1-5.3 and the RDP twin PF figures from their stage snapshots | rows 5.1/5.2/5.3 + RDP twin PF figures | ADOPTED 2026-09-04 |
| R11-P | §1.-315 | NO WAIVER -- a FRAGILE-pinned lobe-order crossing still re-pins TOTALGAP/INSIDE with its reason; P51 unchanged; row 0.7 CONFINED is final | a crossing whose ratchet move admits no attributable reason (ratio >= 0.999, both lobes inside the band, `t1b_sign_ok` unchanged, move reversing on the next battery) | re-open the question; edit `check_equivalence.py:191/267` + C9; `snapshot_pre_0_7/` kept | every future FRAGILE-crossing adjudication | ADOPTED 2026-09-04 |
| R12-P | §1.-316 | LEAVE the sealed line; `wall5b_claim_split.txt` is the record; E6-b named in R6-P's versioned re-freeze scope with the citation in the new manifest's `register:` line | the WALL 5b sentence quoted anywhere as evidence for the live-regime claim (5b(ii)), or Phase 5 parking so the re-freeze never arrives | execute E6-b (`pilot_gate.m:280-281`, two `frep` lines) and disclose the S2 drift | row 4a-B5's E6-b DEFERRED; R6-P / row 5.4 | ADOPTED 2026-09-04 |
| R6-P | (not yet) | — | — | — | dependant of R12-P; scope must name pf_phase0/pf_phase2 S2 drift + rb3a S3 token + E6-b | PENDING (row 23) |
| R10-P | §1.-319 | Q1-ONLY relaxation of `fx_ok` to production's window form (`min(irf_s(1:12))<0 && mean(irf_s(1:12))<0 && trough<=FX_WIN=12`), Q2-Q12 per-quarter strictness KEPT AS A WALL (positives confined to Q1), `twin_s_peak < 0` (production's own 886c6c37 predicate) left LOAD-BEARING and untouched; strict `all(<=0)` printed as a diagnostic, Q1 dust ratcheted in `FX_Q1_POS_PIN` | production's `s_gap(Q1)` on `eps_i` measured `<= 0` in REGIME=0 AND in the two forward regimes, by `repin_irf.m`'s own `T,R`/`g1` formula | restore `dd_twin/parity/monetary_irf.m:345` and `dd_twin/parity/pf_monetary_irf.m:274`, drop the diagnostic/ratchet block and the `fx_ok` Q1-Q12 leg text in `dd_twin/probes/fragility_probe.m:73,91,95` and `dd_twin/probes/convention_irf_probe.m:69`, re-run the parity battery | JOINT 3.1+3.2 (+1.3), 3.3, 3.4, 4b-M3 (each `snapshot_pre_<row>/` kept) | ADOPTED 2026-09-05; wall LANDED L34W (five sites, token-identical control) |
| R13-P | §1.-320 | STAYS IN FORCE at the JOINT 3.1+3.2 stage, EMPTIES at row 3.3 (M2 measured `alpha_s_rlong` as the certified channel, not `alpha_s_uip·pv_i_uip`, which carries -0.1 % of `s_gap(Q16)`, wrong-signed); §1.-288's channel naming `[superseded]`; row 3.3's acceptance test becomes sign AND magnitude if the joint stage takes `|twin|` past 0.0459 | M2 re-run under REGIME=1/2 with the `uip` leg >= 50 % of `s_gap(Q16)`, or row 3.3 landing with the leg still wrong-signed at Q16 | register entry re-emptying the block at 3.1/3.2 and re-adjudicating `L34A`'s P7 alone (`snapshot_pre_3_1_3_2/` kept) | JOINT 3.1+3.2 (P7 scoring), 3.3 (acceptance test), 3.4 | ADOPTED 2026-09-05 ; EXECUTED §1.-323 (block emptied at row 3.3's stage); CONFIRMED at L35B (twin rlong share 21.8 % vs production 24.0 %; falsifier did not fire); the stage REVERTED on other legs — the emptying STANDS, R16 named for the principal |

## R18 — FILED for the principal (2026-09-06, §1.-328; NO provisional ruling taken)

(a) may a faithful port land on top of a known upstream (prices) defect, carrying the two RER legs as OPEN DEFECTs attributed to prices — spec §6 option (iii); and (b) the unresolved `equivalence_legs` "SIGN NOT LICENSED" why-note on both RER rows against the L35B prereg's sign-LICENSED treatment (spec §3 comparator note). Both are the principal's; a future re-land's clause 3 turns on (b).

Gates rows 3.3b and (b)'s clause-3 treatment of the two RER legs; M5 is a measurement and is not gated.

## R19 — ⚖ ADOPTED 2026-09-07 at OPTION (b′) (§1.-338) · ✅ IMPLEMENTED 2026-09-07 by battery L41A, ladder row 4c-H5 (§1.-341). Both dependants delivered: hyb_monetary_irf.m's classify_terminal_rule carries TERMINAL-1′ and PHASE-2′ with the floor READ from fx_phase_pin.txt (asserted at C-H12), and fx_phase_pin.txt | HY is WRITTEN by the run at 2.617245605436e-01 ± 2.000e-02 under classification TERMINAL-ARTEFACT and gates from the next run. ✅ **The second conjunct is NOW FULLY DISCHARGED at row 4c-H6 (battery L42A, §1.-342)** — the middle column is renamed to `interior-window max (1..T−3)`, a STATIONARY OBJECT column reports the second object at a fixed quarter DERIVED from the longest run's interior argmax on EVERY horizon (+0.000811/+0.000789/+0.000789/+0.000792 %, T-invariant to ~3 %), and the pin header is narrowed to what is on disk. **R19(b′) is discharged under both readings — as an act and as an outcome.** Options (a) and (c) remain NOT adopted; R17, the R18 collision and the pin's OBJECT are unchanged.

> *(adoption memo below, filed 2026-09-06 at §1.-333)*

> **THE RULING.** Amend the §0 terminal rule — `TERMINAL-1′` gains an amplitude arm and `PHASE-2′` a hump floor, the floor being `FX_PHASE_TOL` READ from `fx_phase_pin.txt` — **AND** report the terminal excursion and the interior feature as two separate rows, so a classification can never again turn on which of two unrelated objects is momentarily larger (§1.-337's finding). The `HY` row of `fx_phase_pin.txt` is then written from the run's own measurement under the amended classification. **Dependants:** `hyb_monetary_irf.m`'s classification function; the `HY` pin row. **Reversal path:** the rule is one function and the pin row is one line — reverse by register entry, re-run the exhibit, re-write the row from its own measurement. Options (a) and (c) are NOT adopted.

### The memo as filed, below.

**What the principal must decide for the HY `fx_phase` row.** Three live options, none takeable here: (a) rule the object a **decaying terminal artefact** and write the HY row at T=200 under §0's TERMINAL-ARTEFACT branch (gates, header records it guards the published peak sign *at this T*, future T changes re-pose it — the R17 class); (b) **amend the rule** (TERMINAL-1 amplitude arm, PHASE-2 hump floor) and re-run the four-run sweep as a new instrument row; (c) leave HY unpinned, in which case the hybrid exhibit ships permanently with one wall fewer than R0/PF. Note for (a): 0.261725 with tol 0.02 would pin an amplitude that is 8.8× the same model's AR-terminal value and 35× its T=400 value.

Gates the HY row of fx_phase_pin.txt only; the hybrid exhibit ships with fx_phase_ok(HY) forced true and disclosed until ruled; R17 inherited by the HY row of fx_q1_pos_pin.txt; the R18 number collision (§1.-326 vs §1.-328) remains the principal's to renumber.

---

## R21 — ⚖ **PARTIALLY ADOPTED 2026-09-07: THE CHEAP DECIDER FIRST, THEN CLOSE** (§1.-338). Filed 2026-09-06, §1.-334.

> **THE RULING.** The recommendation on record was "(i) or (iii)", which is not a single option, so what the principal adopted is the **decider** that recommendation named: **one probe arm at a smaller anchor ρ**, reading `AU_PQ_O`'s four-window spread on the ON path — no build, no battery. If the spread comes inside `pf_termpe`'s 0.30 wall, **(iii)** is live and returns to the principal as a **calibration** (it is not production's 0.995 and must be disclosed as a divergence, never tuned toward the wall); if it does not, **(i) CLOSED NEGATIVE** is taken on the arm's own evidence. **(a) and (iv) remain not recommended** — the measured arms bracket (a), and (iv) is MEASURED-NEGATIVE at one value. The retention question is already answered: the revert executed at §1.-334 took the four files OUT of the tree. **Reversal path:** none pending — no code stands under R21.

> ⚖ **THE DECIDER HAS RUN (2026-09-07, ARM V, §1.-339): OPTION (iii) IS LIVE.** `AU_PQ_O`'s four-window spread is MONOTONE in the anchor's persistence — **0.8485** at production's ρ = 0.995, **0.5468** at ρ = 0.95, **0.1684** at ρ = 0.90 — and at ρ = 0.90 it clears `pf_termpe`'s 0.30 wall with **all six hosts classified and no refusal** (OFF control: 0.1110). **The calibration is NOT taken here**: adopting ρ = 0.90 diverges from production's own `rho_pv_anchor` by 15× in half-life and would be the twin's second deliberate one-coefficient divergence. **This is now back with the principal as a straight choice: (i) CLOSED NEGATIVE, which costs the twin nothing today because the wage curve already carries the full backward `AU_PV_U` (§1.-331); or (iii) adopt a faster twin anchor as a disclosed calibration, at a value chosen on modelling grounds — NOT the 0.90 this sweep bracketed, since searching for the largest ρ that clears the wall would be tuning toward it.**

### The memo as filed, below.

**The question.** The port as specified refuses `pf_termpe`'s spread wall on the baseline path in every measured arm. Is row 4b-M6 CLOSED NEGATIVE as specified, or re-specced?

**What is measured, and by what.** The stage built production's REGIME=1 `pv_u_gap_mce` analogue for the twin's wage curve (two MCE-only variables `AU_PVU_ANCH`/`AU_PVU_MCE`, one token swap in the compiled host line, PF-only, default OFF). It never reached its fourth control: the first no-shock PF fixed-point solve refused at `pf_termpe.m:210` on host `AU_PQ_NM`, four-window spread 0.851 against the 0.30 wall, its ULC-level drift up 7.6× from +6.6452e-03 to +5.0390e-02 per quarter and decaying rather than settling. Four arms:

| arm | what it changed | result |
|---|---|---|
| RUN 1 / RUN 1b | nothing (the stage as specified) | REFUSED, `AU_PQ_NM`, spread 0.851; 1b reproduced 1 line for line with no other MATLAB alive |
| ARM Z | anchor initialised at 0, not the launch slack | THREE hosts refused (AU_HH_COR 0.321, AU_IH gap-drift 1.110, AU_PQ_NM 0.838) — the initial condition is not the cause |
| ARM Y | report-only, no PE* pinned | the terminal column is innocent: `AU_PVU_MCE`(T−1) = +4.5e-05 against a priced deviation of +9.9e-03 at T; the wage term runs at **+1.5641e-02 per quarter in fraction units, i.e. +1.56 %/q**, at Q1 and +1.5190e-02 (+1.52 %/q) at Q100 ⚠ [unit label corrected at the verifier read (b); this row previously read "%/q" directly and contradicted R21's own "~+1.5 %/q" below it by 100×]; C-NZ sd 2.060e-03 |
| ARM W | `res_decay` 0.9 (DIAGNOSTIC; the ruled default is 1.0, §1.-120) | the ON path's PF ramp does not converge at all (`ok=false`, relres Inf) |

**The mechanism, as far as the arms license it.** The twin's PF baseline parks `AU_U_GAP` near −1 pp for all 400 quarters (`res_carry` 'hosts', `res_decay` 1 — the ruled convention). The backward VAR prices that at 0.0633·u/100 and is untroubled. The forward object prices `(u/100 − anchor)` at a gain of 0.8–1.6 while a ρ = 0.995 anchor needs 139 quarters per half-life to absorb it, and `au_w_kappa`/100 = 2.9 converts the result into ~+1.5 %/q of extra wage growth sustained for a century of quarters. A 400-quarter window is 2.89 half-lives. This is production's own §1.-47 finding seen from the PF side, and the second instance of the sentence already written at `build_joint_mce.m:73-77`.

**The options.**
- **(i) CLOSED NEGATIVE as specified.**
- **(ii) re-spec with a horizon/terminal treatment for `AU_PVU_MCE` through `pf_termpe`** — ARM Y has largely closed this: the terminal error is of order 1e-4 against a path of order 5e-03, and the window collapse tracks the anchor catching the gap, not the terminal column.
- **(iii) re-spec with a smaller anchor ρ for the twin** — a deliberate twin-vs-production divergence, to be disclosed as a calibration and never tuned toward the 0.30 wall.
- **(iv) the baseline residual-carry convention** — MEASURED-NEGATIVE at one value: at `res_decay` 0.9 the ON path does not solve. Why is not measured (a Newton failure on the ramp is not a classifier refusal). Changing the convention is the principal's in any case (§1.-120, ruled 2026-08-23) and shared by every PF leg.
- **(a) a history-filtered anchor initial condition** — NOT recommended alone; the two measured arms bracket it, and the more favourable endpoint refused.

**The retention question R21 also carries.** The four files are REVERTED (byte-identity to HEAD printed on all five). If the principal prefers instead to keep `WAGEPV_DEFAULT = false` in the tree under the `ANCHOR_DEFAULT`/`FIN_DEFAULT` precedent, that costs the `build_joint_mce.m:63-77` idiom in full: what makes `ANCHOR_DEFAULT` safe is not the boolean but the fifteen lines of measured in-file rationale beside it. A dormant path that cannot solve its own baseline, carrying no such measurement, is the staleness hazard in its pure form.

**Recommendation (the orchestrator's, not a ruling):** (i) or (iii). The cheap decider for (iii) is one probe arm at a smaller ρ, reading `AU_PQ_O`'s four-window spread on the ON path — no build, no battery.

---

## R20 — ⚖ ADOPTED 2026-09-07 at OPTION (b) — ⛔ **AND THE ADOPTED ACT IS INOPERATIVE: ITS PREMISE WAS FALSIFIED AT SPEC TIME (2026-09-07, row 3.8B, §1.-340). SUPERSEDED BY R22.**

> ⛔ **READ THIS FIRST.** R20(b) instructs `L40A` to *"port production's industry-share-weighted netting"*. Specifying it showed **there is no such thing to port**: production's three netting terms are ONE HALF of a cancelling pair — `ownAg +1.105e-03` cancels `netAg −1.105e-03` exactly at Q1 and `+2.500e-03/−2.500e-03` at Q200 (`p38_prod_ugap_report_3_8A.txt:132-149`) — so what removes a trend from production's `u_gap` is the leaves' **own-VA** response, and the netting is only what stops it double-counting. **Ported alone the netting moves the leg AWAY** (+0.090 pp on a +0.957 pp gap). And production's actual retention is **not a constant**: it is biphasic and shock-specific (+7.35 / −27.63 / +4.52 % on `eps_pop_bar` against +7.28 / +32.42 / −23.01 % on `eps_ustar` at Q1/Q4/Q200), agreeing only at Q1 and **opposite-signed at Q4**. ⇒ **`L40A` is UNSPENT and the licence cannot be exercised as written.** The two repairs that do exist are R22's (α) and (β). ⚠ The principal's ruling is not overridden here — it is reported that the act it authorised does not do what its memo said it does.

### The adoption as taken, below. by the principal's "implement your recommendations" (§1.-338). Filed 2026-09-06, §1.-336.

> **THE RULING.** **The netting repair only.** Row 3.8's LIVE port `L40A` addresses the missing industry-share-weighted trend-netting in the twin's `AU_U_GAP` basing and **touches `AU_DPOP_BAR` not at all**. ⛔ The population port **stays killed** (K7, §1.-99); options (c) and (d) are NOT adopted. This licence overrides `STAGE_SPEC_3_8_LABOUR_UGAP.md:67`'s "no ruling licenses it" and is **no wider than the netting**. **Dependants:** `L40A`. **Reversal path:** revert `L40A`; the licence lapses with it and `AU_DPOP_BAR` is untouched either way.

### The memo as filed, below.

**Why it is filed only now.** R20 was *named* at the 3.8 spec (`STAGE_SPEC_3_8_LABOUR_UGAP.md:69`, renumbered from the analyst's "R19" by the orchestrator to avoid a collision) and cited as `L40A`'s gate, but no memo was written. Row 3.8A has now measured the two things that memo needed, so it is filed here with them. **The ruling is the principal's and nothing below takes it.**

**The question.** `dd_twin/blocks/employment.mod:28-31`'s population-growth port was **built and killed at K7 (§1.-99)** for a *build-level* reason. It is **not** on the closed-items list, so it is proposable — but re-opening a killed port is a ruling, not a stage decision. `L40A`, the LIVE port row 3.8 would license, is reserved and unspecced behind it.

**What 3.8A measured that bears on it** (both [stated], `p38_twin_ugap_report_3_8A.txt`):
1. **`AU_DPOP_BAR` is exactly 0.000000e+00 at every quarter ≤ 200 on both permanent supply shocks** (`:195`, `:345`), so the `au_n_hat_pop` leg of `AU_N_HAT` contributes nothing anywhere.
2. **The leg is WIRED AND LIVE, not broken.** C4's seam-2 self-test fires `res_b_dpopbar` at 1e-3 in a separate simulation and both `AU_DPOP_BAR` and `AU_N_HAT` move by exactly the compiled coefficient (`:120`, `AU_N_HAT@Q2 = 1.000000e-03 == au_n_hat_pop·AU_DPOP_BAR@Q1`).

**So the channel is UNFED, not absent** — which is a different object from what K7 killed, and it is the fact the ruling turns on.

**What 3.8A also established, and which bounds what a port can achieve** [stated]: the twin's Q1 defect is a **missing trend-netting worth 11.110×** (production nets to 0.090006 per unit of shift, the twin passes the trend whole), accounting for **95.05 %** of the `eps_pop_bar` Q1 gap. The population port is **not** that defect. Feeding `AU_DPOP_BAR` would change what `AU_N_HAT` sees; it would **not** net the trend out of `AU_U_GAP`'s own definition.

**The options.**
- **(a) CLOSED NEGATIVE — leave K7's kill standing.** `AU_DPOP_BAR` stays dead-but-wired and `L40A`, if specced at all, addresses only the netting.
- **(b) RE-OPEN for the netting repair only**, i.e. `L40A` ports production's industry-share-weighted netting into the twin's `AU_U_GAP`/`ln_n_level` basing and touches `AU_DPOP_BAR` not at all. **This is the orchestrator's recommendation**: it is where 95.05 % of the measured gap is, and it does not re-open a killed port.
- **(c) RE-OPEN the population port itself**, feeding `AU_DPOP_BAR`, with K7's build-level reason re-examined first. 3.8A shows this is *possible* (the leg moves when fed) without showing it is *worth* it — the leg's contribution is unmeasured because its input has always been zero.
- **(d) BOTH**, sequenced (b) then (c), with (c) gated on a measurement of what a fed `AU_DPOP_BAR` does to `AU_U_GAP`.

**What decides it cheaply, if the principal wants evidence before ruling**: one probe arm that fires `res_b_dpopbar` at a *plausible* population-growth magnitude (not C4's 1e-3 self-test value) and reads `AU_U_GAP` Q1–Q12 against the certificate. That sizes option (c)'s prize without any build. It is a probe, not a stage.

**Dependants:** ledger row 3.8's `L40A` (reserved, unspecced); nothing else. **Reversal path:** none needed — no code was written under R20 and no snapshot exists to keep.

---

## R22 — FILED for the principal (2026-09-07, §1.-340; NO provisional ruling taken)

**Why it exists.** R20(b) was adopted on 2026-09-07 and instructs `L40A` to "port production's industry-share-weighted netting into the twin's `AU_U_GAP`/`ln_n_level` basing". Specifying it falsified its premise, from 3.8A's own report:
1. **The netting terms are one half of a cancelling pair.** `p38_prod_ugap_report_3_8A.txt:149` prints `own*` beside `net*`: at Q200 on `eps_pop_bar` `ownAg +2.500e-03` cancels `netAg −2.500e-03` exactly. What removes the trend from production's `u_gap` is the leaves' **own-VA** response; the netting is what stops it double-counting.
2. **Ported alone it moves the leg AWAY**: `AU_U_GAP@Q1(eps_pop_bar)` +0.989852 → **+1.0799 pp** against cert +0.032514.
3. **There is no constant to port.** Production's retention of a labour-supply trend is biphasic and shock-specific: `eps_pop_bar` +7.35 / −27.63 / +4.52 % and `eps_ustar` +7.28 / +32.42 / −23.01 % at Q1 / Q4 / Q200. `0.090006` is not the retention at any quarter on either shock.
4. **No parameter can move the twin's Q1.** The host reads `AU_N_TARGET(-1)`, so `T:176`/`T:327` print `TARGET +0.000e+00` at Q1; production's trend passes *outside* the host (`au_pac.mod:2608`).

**The options.**
- **(a) CLOSED NEGATIVE.** Accept the twin's level basing as a disclosed divergence; pin the four unemployment legs OPEN with the retention table; row 3.6 inherits it. Cost: the twin's unemployment gap stays 11.110× at Q1 and wrong-signed at Q3.
- **(α) A DISCLOSED CONTEMPORANEOUS TREND LEG in the twin's host.** One new parameter `au_n_ntrend`, one new derived variable `AU_DNSTAR_DEV = diff(AU_NSTAR_L) − au_g_pop/100` (the `AU_HD_GAP:2687` idiom), one additive term in `[name='AU_N']`. Inert on **8 of the 10** certified shocks. ⚠ Its loading is **not** production's netting constant: the two certified shocks demand **0.914712** and **0.957337**, and at `1−0.090006 = 0.909994` the twin lands 1.06× cert on `eps_ustar` and **2.46×** on `eps_pop_bar`. ⚠ It also costs one quarter of the block's `dyn_ols` range (`AU_NSTAR_L` ends 2025Q4, `AU_N` 2026Q1) and opens the `AU_COE → AU_HH_DIR →` consumption channel on impact, against an `eps_ustar/gdp_pct` leg already 1.74× and 8 quarters late. **It is CALIBRATION, and calling it "the netting" would be false.**
- **(β) PRODUCTION'S ARCHITECTURE.** `log(AU_N) = AU_NSTAR_L + AU_N_LEVEL` as a definition, the PAC host moved onto `AU_N_LEVEL` with a stationary target. This is the faithful port and the only one that makes the netting *emerge*. It is a LARGE stage: it retires `AU_N_O`/`au_emp_scale`/`au_emp_tar_const`, changes the `pac_target_info` component structure and `pe_n_o`, touches the `esat_n` companion's eqtag list (`employment.mod:179`), the minted h-vectors, Check B and Tier-3 Leg A, and re-estimates the block.
- **(γ) BOTH**, sequenced (α) as an interim with (β) filed as its successor.

**The orchestrator's recommendation, not a ruling:** **(β)** is the only faithful repair and should be specced as its own ladder row with its own battery; **(a)** is the correct interim so the ladder is not blocked. **(α) is refusable on the measured two-loading contradiction** and should not be taken as "the netting repair" under any reading of R20(b).

**What decides it cheaply, if the principal wants evidence before ruling:** one build of (α) at `au_n_ntrend = 0.909994`, scored on the two supply shocks only, with the CPI-phase and `gdp_pct` risks of §2 P7 pre-registered. That is a stage, not a probe, and it needs this ruling first.

**Dependants:** ledger row 3.8's `L40A` (RESERVED, UNSPENT); row 3.6 (the Taylor rule's `unemployment_gap_pp` input). **Reversal path:** none needed — no code was written under R20(b) or R22.

---

## THE RULINGS SWEEP — eleven rulings taken PROVISIONALLY 2026-09-07 (§1.-343, ladder ROW 1)

Taken under the principal's standing no-pause authorisation, in one row, with no battery and no
model change. **Full dispositions, evidence and reversal paths: `research/lean/ROW_rulings.md`.**
Recorded here so the rulings file remains the index; that row file is not restated.

| R | disposition | dependants released |
|---|---|---|
| R1 | AUTHORISE K7/K8 read-only; `FIN_DEFAULT` **NOT** flipped (that is 4b-M2's question) | 4b-M1 |
| R2 | the reading already in practice: CPI leg scores HEADLINE `pi_au`; `gdp_deflator_inflation_qtr_pp` stays NULL | scoring convention, written down |
| R4 | DEFER to Phase 6 — blocks nothing today | — |
| R5 | CLOSED for the twin; it is PRODUCTION TICKET P1 (§1.-325) | — |
| R6 | VERSIONED RE-FREEZE **at row 5.4**, scope = all 11 S2 drifts + BOTH S3 tokens + E6-b | 5.4 |
| R14(i) | certified-quarter magnitude is a PRINTED DIAGNOSTIC, not a new kill | clause-3 scoring |
| R14(ii) | a bare `t1b_sign_ok` 1→0 with label (none) and a TOWARD argmax is NOT a kill | clause-3 scoring |
| R14(iii) | ⛔ **REFUSED provisionally, filed for the principal** — it would exempt the leg class that reverted L34A, and weakening a kill clause so a parked stage can pass is clause 4's forbidden move one level up | — |
| R16 | the default that needs no ruling: §1.-323's emptying STANDS, the R8 block stays EMPTY | — |
| R17 | ADJUDICATED RE-PIN WITH THE REASON, never a re-derived tolerance | FX_Q1_POS_PIN re-pins |
| R18(a) | ⛔ **REFUSED provisionally, filed for the principal** — the carry it asks for is an exemption **no clause provides**; the only mechanism is an R8-block entry, which takes a register entry AND the "under 5 % of certified in every state measured" admission rationale, **UNMEASURED for these two legs** | none — 3.3b becomes a MEASUREMENT row |
| R18(b) | the legs are **SIGN-LICENSED**; the why-note at `dd_twin/aux/equivalence_ledger.txt:64` is FALSE and its correction is **OWED, not done here** (the battery reprints it into `equivalence_legs.csv` every run until edited) | correction filed on 3.3b |
| R21 | **(i) CLOSED NEGATIVE** — (iii) is live only at the ρ=0.90 the sweep bracketed, and adopting it would be tuning toward the wall plus a second deliberate divergence from production's 0.995; (i) costs the twin nothing (§1.-331) | 4b-M6 closed |
| R22 | **(a) as INTERIM**, with **(β) filed as ladder row `3.8C`**; (α) refused on its own measured two-loading contradiction (0.914712 vs 0.957337, neither 0.909994) | 3.8, 3.6 |
| R23 | `4b-M3` **CLOSED as a measured omission carrying 3.2's verdict** — its object is 3.2's and never separable (falsifier: a design measuring the PF UIP object without porting 3.2; reversal: back to BLOCKED "on 3.2") | 4b-M3 (§1.-384) |
| R24 | `3.8C` **BLOCKED → REVERTED, closed negative on measured ground** — ROOT A not shown to be a scoring artefact (§1.-381: nothing for outcome (i); peak evidence for (ii), the clause-3 object unmeasured); under the corrected scorer (§1.-380) the revert stands on the **four** clause-3 kills outside ROOT A (`eps_pop_bar` policy pair and RER, `eps_ustar/RER`) plus clauses 2 and 4 — whether the three ROOT-A kills are artefacts is undetermined (falsifier: a stage landing (β) with those legs not flipping; reversal: back to BLOCKED on the FX chain) | 3.8C (§1.-384) |
| R25 | ⚖ PRINCIPAL-DELEGATED (2026-09-11). ONE adjudicated `FX_Q1_POS_PIN` re-pin for row **3.2** — R17's form, extended to the stage that replaces the UIP term (ground §1.-382: the pin is 100.04 % a calibrated shortcut; §1.-384: 3.2 breaches it by construction). **R0 and PF rows only** (§1.-382: HY "is not this object" — an HY breach needs its own ruling), 3.2's landing battery only, run-written by a one-shot verb armed by this id (to be built in row 3.2; none exists today); tol, production field, `fx_ok` sign/window legs and `fx_phase` ratchets untouched (falsifier: a UIP port that holds the pin; reversal: 3.2's revert restores the pin by file copy, a register entry withdraws R25) | 3.2 (§1.-385) |
| R26 | ⚖ PRINCIPAL-DELEGATED. R14(ii) IMPLEMENTED in `clause3_scan.py`, scope exactly `r14ii()`; changes no historical verdict (H1: L34A 3 → 1, still reverts) (falsifier: a leg of that class later shown to be a real sign loss; reversal: restore from `research/lean/snap_DR1/`) | clause-3 scoring (§1.-385) |
| R27 | ⚖ PRINCIPAL-DELEGATED. Row 2.5's C2 read AS WRITTEN — FAILED; 2.5 stays REVERTED, not re-attempted (falsifier: none sought — its own finding says the rescale is not T15's fix; reversal: a register entry) | 2.5 (§1.-385) |
| R28 | ⚖ PRINCIPAL-DELEGATED. L35B's "no argmax flip ⇒ nothing to qualify" RETIRED; the strict practice of §1.-306/-367/-378 is the rule (reversal: a register entry) | clause-3 scoring (§1.-385) |
| R29 | ⚖ PRINCIPAL-DELEGATED. No magnitude kill (R14(i) stands); `magnitude_scope.py`'s median is quoted beside TOTALGAP/INSIDE in each landing verdict (reversal: a register entry wiring the no-grow ratchet) | T6 (§1.-385) |
| R30 | ⚖ PRINCIPAL-DELEGATED (2026-09-11, row 3.2's M0). ONE adjudicated `FX_Q1_POS_PIN` re-pin of the **HY** row for row 3.2 — R25's excluded regime, on its OWN measured ground: M0 (the HY exhibit at the HEAD model, `research/ecb_ladder_2026-09-02/ROW_3_2_evidence/M0_hyb_monetary_irf_report_HEAD_model.txt`) puts **100.0427 %** of HY's `irf.S(1)` = −3.455935e-02 on `−au_s_uip*AU_I10Y_GAP` (au_s_uip = 0.3400358480, the P64 calibration), price leg −0.0427 %, residual −3.5e-17 — the same shortcut share as R0's (§1.-382), only the 10y differs. Run-written by `repin_ruled_row.m`, one-shot, tol and production field untouched; machine scope token `[repin: fx_q1_pos_pin.txt HY]` (falsifier: an HY Q1 not carried by the calibrated term; reversal: 3.2's revert restores the pin by file copy, a register entry withdraws R30) | 3.2 (§1.-386; UNSPENT — 3.2 reverted at its dry run) |
| R25a | ⚖ AMENDMENT of R25 (appended 2026-09-11, §1.-386) — the MACHINE SCOPE TOKEN that `dd_twin/parity/repin_ruled_row.m` reads, encoding R25's own "R0 and PF rows only"; it adds no licence beyond R25's text, and is void if R25 is struck `[repin: fx_q1_pos_pin.txt R0,PF]` (UNSPENT — 3.2 reverted at its dry run, §1.-386) | 3.2 (§1.-386) |
| R31 | ⚖ PROVISIONAL (§5(4), 2026-09-11, row B2 §1.-392). **The `AU_BS_*` belief-state HISTORIES are ZERO.** Options: (a) zero; (b) the belief laws run on the twin's calibrated residual history; (c) a filtered path — production's forecast harness is closest to (c): a replay from zero on shocks inverted from 11 observables (`run_forecast.m:57-63`). **Taken (a)** on two grounds: production's CERTIFIED IRFs — the object every scored leg is compared with — are state-space recursions from zero (`make_shock_csvs.m:94-96`, every `b_*` at its SS 0), and the twin's legs are IRF differences, so a starting value enters only through the baseline's nonlinearity; MEASURED (`ROW_B2_evidence/dryrun/b2_history_probe_report.txt`, both literals re-pointed, a one-s.d. displacement of all eleven states): consumption IRFs move ≤ 5.2e-3 relative, CPI ≤ 2.05e-2 relative but only on CPI responses of size ~1e-4 (absolute ≤ 3.7e-6). Row B2's own P8 (< 1e-2) MISSED on those two CPI responses, which is why this is ruled rather than assumed. Falsifier: a scored leg whose clause-2/3 verdict differs between (a) and (b). Reversal: build (b) in `consumption.m` by a register entry | B2 (§1.-392), B2a, 3.2b |

⛔ **PHASE 3 STAYS PARKED.** R18(a) refused ⇒ nothing lifts the §1.-324 park: with the legs
sign-licensed and clause 3 literal, `3.3b` faces the wall that killed L35B. **3.3b's first obligation
is the MEASUREMENT** (the two RER legs' twin response as a share of certified, in every state) that
would decide an R8-block entry — a measurement row, not a port. The ladder is **not** blocked by this:
`5.1`, `4b-M1` and `3.8C` are open and need no ruling.

⚠ **One deliberate departure from the session prompt's recommended dispositions:** **R14(iii) is
REFUSED** rather than taken as "the reading in practice", because it would exempt the leg class that
reverted L34A. **R18 was never in the prompt's table** and so is not a departure — it is ruled here on
the evidence alone, and its first disposition in this row was withdrawn after the verifier read.
