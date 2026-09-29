# dynare/ — the FROZEN feature reference (not the model)

**AUSPAC's model is the dd-form model in `dd_twin/`.** This folder holds `au_pac.mod`, the earlier ll-form model the dd model was
ported from. It has been **frozen since 2026-09-29** (register §1.-695) and is kept for three reasons:

1. The dd model's blocks read **ported parameter values** from `aux/model_object.json`.
2. The dd model's comparator columns read **certified IRFs** from `pins/CURRENT_IRF_PINS.txt`.
3. The paper's §4–§10 still describe this model.

**Do not edit it.** Check FZ (`aux/check_frozen_reference.py`, pin `aux/frozen_reference_pin.txt`) pins `au_pac.mod`, its data CSV,
the `aux/aux_*.mod` satellites, `aux/build_pv_var.m`, `aux/model_object.json` and `pins/CURRENT_IRF_PINS.txt`. The pre-commit hook
blocks any change to them unless `AUSPAC_UNFREEZE=1.-NNN` cites a register entry whose heading contains UNFREEZE; the reference's
gate battery (register §3 items 1–10) is then owed before the commit.

Some tools here serve the dd model too and are **not** frozen: `aux/model_facts.py` (answers from the dd model by default; `--prod`
for this reference) and the prose guards `aux/check_prose_staleness.py` (Check G), `aux/check_paper_dims.py` (Check I) and
`aux/check_paper_irf.py` (Check P). How this reference was built and run is in the last section of `CLAUDE.md`.
