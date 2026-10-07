<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | written 2026-09-25 | register §1.-582 -->
# ROW P0.3 (= N1.6e) — the population level extrapolated on the projection at `au_g_pop`

**Object** (§1.-492). `AU_POP_L` was held flat on the projection while heads and hours kept growing. Its two readers — `AU_HD_GAP`
(`consumption_joint.mod:2991`, `… + diff(AU_POP_L) − au_g_pop/100 − …`) and the dwelling-investment host's `au_ih_pop·diff(AU_POP_L)`
— therefore read a permanent population shortfall. That parked the household-formation gap at −(au_g_pop/100)/(1 − ρ_hd) ≈ −1.2 %
and the house-price gap near −6 %.

**The finding that changes the row's plan** `[stated]`. The build is **not pending**. The N1.6e block
(`auspac/parity/auspac_baseline.m:837-848`, the growth READ from the compiled `au_g_pop`) was committed in 6064ed3b (2026-09-21),
with no switch, and it has run unchanged in every battery since (L109A … L135A). `git show 8cf84416:auspac/parity/auspac_baseline.m`,
the last edit before L135A, contains it. The same commit's siblings N1.6d, N1.12, N1.13 and N3.3 were landed on L113A by citation
(§1.-517). N1.6e's ledger row was missed and stayed OPEN "awaiting its landing battery". A mini now would measure the model of
record against itself.

**Bars (pre-registered here, against a control that differs only in N1.6e):**
- B1: on the record's no-shock path, `AU_HD_GAP` at Q200 is inside ±0.05 % and smaller in magnitude than the control's.
- B2: the record's house-price gap at Q200 is smaller in magnitude than the control's.
- Control = the same baseline with `AU_POP_L` held flat at its launch value (the pre-N1.6e projection), same calibration.
- Reachable shocks: none. The change is a baseline input and every D-line differences two solves on the same baseline, so the
  class table and LR arms reach it only through the level of the path. L135A already scored it.

**Measured** — Tier 0, R0, T = 200, `tools/p03_n16e_t0.m` → `evidence/p03_n16e_t0.txt` (2026-09-25 10:27, model 12468d041339) `[stated]`:

| no-shock | Q1 | Q4 | Q20 | Q100 | Q200 |
|---|---|---|---|---|---|
| `AU_HD_GAP` % record | +0.945 | +0.378 | +0.181 | +0.080 | **+0.025** |
| `AU_HD_GAP` % control (pop flat) | +0.599 | −0.498 | −0.998 | −1.130 | −1.195 |
| house-price gap % record | −1.285 | +6.270 | +3.322 | +0.701 | **+0.139** |
| house-price gap % control | −1.285 | +4.583 | −2.055 | −4.445 | −5.054 |
| output gap % record / control at Q200 | | | | | +0.001 / −0.179 |
| u-gap pp record / control at Q200 | | | | | −0.004 / +0.082 |

B1 PASS, B2 PASS. The record's projection grows `AU_POP_L` at 0.003500/q = au_g_pop/100, as intended.
**Disclosed:** the house-price gap on the record shows a launch hump (+6.3 % at Q4, decaying to +0.14 % by Q200). That is a
separate launch-dynamics feature, present in the control too (+4.6 % at Q4). It is not N1.6e's object and is not claimed fixed
here. The T0 calibration loop closed at YUP −0.00712 against the stamped −0.00814 (it also iterates MUP). Check RC reads the stamp
as fresh; this is a Tier 0 disclosure only.

**Verdict: LANDED on L135A** (NO KILL; the battery ran this code). This is a provisional decision taken instead of a new mini plus
landing battery, on the ground that the code is byte-identical to what L135A scored; the next battery (L136A) re-confirms.
