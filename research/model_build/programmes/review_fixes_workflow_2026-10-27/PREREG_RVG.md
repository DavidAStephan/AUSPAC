<!-- model-sha1: e8eeaa56ced8c3ccfe283702d12242cbee4c51ca | written 2026-10-29 07:50 before any batch-G screen -->
# PREREG RVG — batch G: R373, the consumption target reads the income-tax (PAYG) gap at t (RV2.7 / RVQ9 / G23)

The principal, 2026-10-29: "wealth is generally written as t-1 because it is a stock variable, end of period, income tax should be current
period" — ruling R373 (register §1.-1066), amending R229's timing only. Apply `apply_RVG.py`; chain `tools/rvg_chain.sh` (clone → apply →
syntax check → ROW SCREEN RVG → C1 → launch trigger → live → landing battery RVGL1 → examples → sector probe → sweep).

## What changes
- `blocks/consumption.mod`: the live target's `au_c_pvtax*AU_TAU_PAYG_GAP(-1)` → `au_c_pvtax*AU_TAU_PAYG_GAP`. The belief target already
  reads the gap at t (`au_c_tw_tau*AU_TAU_PAYG_GAP`), so G23's PAYG seam closes. Wealth stays at t−1 (a stock).
- `blocks/consumption.m`: the PV weight is the present value from τ_t, (1−β_c)/(1−β_c ρ), one ρ fewer than R229's from τ_(t−1):
  au_c_pvtax = au_c_tw_tau = −0.70 × (1−0.95…)/(1−β_c·0.7762) — i.e. the record's −0.103426 divided by ρ = 0.776153 → **−0.13325** (computed
  from the identity, not predicted from dynamics). The consumption companion re-mints (the belief weight changes).

## Measured before (Tier 0 on the record, `evidence/rvg/rvg_tier0_record.txt`)
+1 pp PAYG rate: consumption +0.0085 % at Q2, trough −0.079 % at Q3; GDP trough −0.033 % at Q3. (Disclosure 39: "about 0.08 % at Q3".)

## Bars (unchanged from the programme's)
- **C1:** no declaration changes (var, varexo, parameter sets identical); the changed assignments are au_c_pvtax, au_c_tw_tau and the
  consumption h-vector literals.
- **Screen RVG:** S1–S6 PASS (pilot, Check RC, PF gates ALL WALLS PASS with the planted control firing, Check MF); the R0 panel is a report.
- **Launch trigger → STOP to the principal:** |YUP| more than twice the record's, or GDP or consumption at Q1–Q4 of the launch path
  moving more than 1 pp from the record.
- **Landing battery RVGL1:** NO KILL (D0 no new row; D1, D3, D5; D2′).
- **Not predicted (read, not a bar):** the class-table consumption cells and the tax arm's own path after the change (the Tier 0 is
  re-run on the live tree after landing). A one-equation guess — that removing the seam removes the Q2 rise — is NOT made.
