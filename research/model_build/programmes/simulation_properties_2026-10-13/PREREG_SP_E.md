<!-- model-sha1: 62914a20643bfa3fe7e73be1fff05ebab01675b5 | written: 2026-10-14 -->
# PREREG SP.E — consumption toward FR-BDF: aggregate target + an estimated short-run set (R225)

Written 2026-10-14 BEFORE any run. Record 62914a20643b (SPD4L1). The principal (R225): "try 1 and 2. but dont run crazy long/deep
batteries", answering: (1) drop the four income-composition legs in favour of the aggregate income measure; (2) re-estimate the short-run
legs as a SET with the speed, the output-gap leg in a lagged form.

## Stage T0 (no model change) — `tools/sp_e_t0.m`, `evidence/sp_e/sp_e_t0.txt`, token `SP_E T0: DONE`

The SP.D2 PAC-consistent concentrated NLS (h re-minted at each (EC, L1) grid point, `sp_d_pacnls_H.mat`; the grid is asserted to equal the
live h at the record point), COVID dummies 2020Q1–2021Q4 (the standing device), on two TARGETS:
- **REC**: the live target.
- **AGG**: the live target less the four composition legs (β_cl, β_ct, β_cp, au_c_w terms); their sample mean is reported (a non-zero mean
  is absorbed by the re-estimated target constant in the live build; at T0 the history is re-centred by it).

Output-gap leg forms: **Y_GAP(-1)** and **ΔY_GAP(-1)** (both predetermined; the contemporaneous Y_GAP is retired as endogenous). The
form with the lower BIC in the full set is carried.

**General-to-specific rule (fixed here):** start from {gap leg, ΔWB(-1), ΔDSR, ΔDEP, ΔTR(-1)} with (EC, L1) profiled; drop the leg with the
smallest |t| while it is < 1.96, re-profiling at each step; L1 is set to 0 if its LR set contains 0; EC must have an LR set excluding 0.
The final set is **adoptable under R214** iff every member passes R89 (|t| ≥ 1.96; EC by its LR set) — one fit, one set. A leg dropped by the
rule is REMOVED from the host (not zeroed). Reported for both targets; the AGG result is the candidate (it is what (1) asks for); REC is the
comparator. Robustness printed (not used): the same final set with the 2008Q4 target step.

## Stage C (only if T0 gives an adoptable AGG set) — clone, then live

The change: `AU_HH_TARGET_LIVE` loses the four composition legs and their parameters (if no other reader); the host carries the T0 final
set (EC, L1, the surviving legs at their T0 estimates — ESTIMATED provenance), the expectation minted at the new (EC, L1). Clone: pilot, C1
(declarations: only the removed parameters / renamed leg), the R0 cells by `sp_d_knockout.m`'s control row, recalibration + Check RC, the
mini — **no clone battery**. Live: pilot (blob = clone's), export, recalibration, ONE landing battery, the eight landing examples. No
sentinel, no PHASE set (owed at the phase close with S8).

**Bars (R0, read on the clone):** eps_i consumption peak in [−0.35, −0.15]; eps_i GDP in [−0.45, −0.25]; eps_g GDP 1.15 ± 0.10; eps_s
consumption in [−0.20, +0.25]; eps_tot_perm consumption ≥ +0.24 (the class's one-sided band). The T0 knock-out of the final set (EC, L1,
legs, h re-minted) is measured before the clone and printed beside each bar; a bar the T0 already misses is a STOP before the clone.
**Kill clauses (landing battery):** D0 new failure, D2′, D3, D4 anticipation, D5 — any one ⇒ REVERT the live tree. Pilot not ALL PASS,
Check RC FAIL, a NEW mini LR failure ⇒ STOP before the live chain.

## §2 — amendment after T0 (2026-10-14), before any build: R226 lands (1) ONLY

T0 (§1.-826) stopped (2) under the rule above. The principal (R226): "Land (1) only, lean battery". The change: `AU_HH_TARGET_LIVE` loses its
four income-composition legs; the five states read only by them leave the block's varexo list (AU_TR_H_REAL_GAP stays: the host's transfer leg
reads it); the four parameters stay DECLARED in the block as reference values (their value controls in consumption.m keep running) and leave
the joint model; consumption.m's wiring control C2 is INVERTED (the four parameters must be ABSENT from the cherrypicked model.inc). EC 0.12 and every
short-run leg unchanged. **C1 expected:** parameters −4 (beta_cl, beta_ct, beta_cp, au_c_w), var and varexo unchanged — anything else is a STOP.
**T0 for the bars** (`evidence/sp_e/sp_e_knockout_agg.txt`, the knock-out on the live record): eps_i consumption −0.211 @Q13, GDP −0.351,
u +0.057; eps_g GDP 1.150; eps_s +0.111; eps_tot_perm +0.552 — every §1 bar holds at T0. The target level rises by the composition legs'
sample mean (+0.0066) at launch; the recalibration absorbs it (disclosed).

## §3 — amendment (2026-10-14), R227: the WEALTH term stays

During the live chain of §2 the principal ruled (R227) that the wealth term au_c_w stays — it is the house-price → consumption channel (ECB-BASE
keeps wealth; FR-BDF has none). The §2 live chain was STOPPED before its battery and the live tree restored to 62914a20 (no landing). The change
is now: the THREE income-composition tilts (β_cl, β_ct, β_cp) leave AU_HH_TARGET_LIVE; AU_WT_H_REAL_GAP, AU_PROP_H_REAL_GAP, AU_TR_H_FISC
leave the block's varexo list; C2 asserts the three absent and au_c_w present. **C1 expected:** parameters −3 (beta_cl, beta_cp, beta_ct).
Bars as §1; their T0 is the knock-out with the three tilts off on the live record (`evidence/sp_e/sp_e_knockout_agg3.txt`), measured before
the clone. Same lean battery.
