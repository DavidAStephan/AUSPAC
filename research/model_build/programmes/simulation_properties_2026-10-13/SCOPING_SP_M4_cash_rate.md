<!-- model-sha1: 54b06077eb05cb1d56583287b05b1028df2164e0 | repo-head: 22025129 | flags:  | written: 2026-10-21 -->
# SCOPING SP.M4 — the cash rate's history (R291 queue item 4; audit M4)

Written 2026-10-21 (read of the code + a measurement on the record's dbase; not a prereg).

## What the history is
- `auspac/data/build_dbase.m:320-352`: AU_I_GAP = i_nom − AU_IBAR_bd, where AU_IBAR_bd is the anchor law (λ_ibar AR toward i_ss) iterated from the mean of the
  first eight quarters of the cash rate — 1.302 %/q at 1993Q1, decaying toward i_ss.
- `auspac/blocks/financial.m:316` then OVERWRITES dbase.AU_IBAR with the CONSTANT au_iss_dom (1.0491 %/q) — "the series IS that constant" (the law's steady
  state with the shock unfired).
- The level AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF (joint .mod :2441; PITAR_EFF zero on history) is therefore i_nom − AU_IBAR_bd + 1.0491 ≠ i_nom.
  **Measured** (record dbase vs manual_data_quarterly au_cash_rate/4): max |AU_I_AU − data| 0.253 %/q (≈ 1.0 pp p.a.) at 1993Q1, shrinking as the anchor
  decays — the audit's M4 figure, now confirmed.

## Candidate fix (for the prereg)
Give AU_IBAR the history AU_I_GAP was built with (build_dbase's AR path; it satisfies the anchor's own law with a ZERO residual, so res_AU_IBAR stays zero):
financial.m stops overwriting it. AU_I_GAP — the policy rule's object, the belief VAR's state and the minted expectation companions' input — is UNCHANGED,
so no estimate or mint moves through it; AU_I_AU becomes the data exactly. Readers of AU_IBAR's history to check before the prereg: AU_PV_I (financial.m
STEP I), r31 at financial.m:1441, the term structure's anchor, any launch value (AU_IBAR at launch moves from 1.0491 to the AR path's launch value).
The alternative (AU_I_GAP = i_nom − constant) would move the gap's whole history and every mint on it — not preferred.
