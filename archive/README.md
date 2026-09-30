# archive/ — ARCHIVED: the frozen ll feature reference (not the model)

**AUSPAC's model is the dd-form model in `dd_twin/`.** This folder is the earlier ll-form model it was ported from, `au_pac.mod`,
with everything that built, gated and published it. It was `dynare/` until **2026-10-01**, when it was moved here (register
§1.-714); nothing in it was edited by the move except path strings in its own scripts, and the frozen files are byte-identical.

**Frozen since 2026-09-29** (register §1.-695). Check FZ (`dd_twin/aux/check_frozen_reference.py`, pin
`dd_twin/aux/frozen_reference_pin.txt`) pins `au_pac.mod`, its data CSV, the `aux/aux_*.mod` satellites, `aux/build_pv_var.m`,
`aux/model_object.json` and `pins/CURRENT_IRF_PINS.txt`. The pre-commit hook blocks any change to them unless
`AUSPAC_UNFREEZE=1.-NNN` cites a register entry whose heading contains UNFREEZE; the reference's gate battery (register §3 items
1–10) is then owed before the commit.

**Production runs no code from here.** The dd model reads two record files from frozen copies in `dd_twin/ported/` (Check FZ holds
each identical to its original here):
1. `aux/model_object.json`: the **ported parameter values** the dd model's blocks read;
2. `pins/CURRENT_IRF_PINS.txt`: the **certified IRFs** the dd model's comparator columns read.

The tools production uses every day moved to `dd_twin/aux/` (`model_facts.py`, Checks G, I, P, F, FZ). Some dd guards and probes
still **read** `au_pac.mod` and the satellites here as a reference for comparison. The paper's §4–§10 describe this model.

Also here: `dd_twin_experiments/`, abandoned dd experiments moved out of `dd_twin/` (`M2a_killed`, `M2c_killed`, `M2_*_bak`), and
the git-ignored estimation data the ll model was estimated on (`estimation_data.mat`, `estimation_meta.mat`, `nairu_bar.mat`; not
recoverable from git). How the reference was built and run is in the last section of `CLAUDE.md`. Older register entries and
research records say `dynare/…`: read those paths as `archive/…`.
