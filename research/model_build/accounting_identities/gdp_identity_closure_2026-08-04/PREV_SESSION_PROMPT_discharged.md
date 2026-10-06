# Handoff prompt — GDP(E)=GDP(P) identity closure, next session

Paste everything below the line into a fresh session.

---

## Context

I'm working on AUSPAC (read `CLAUDE.md` first). The requirement, unchanged: **an identity in
simulation — ΔGDP-E ≡ ΔGDP-P, shock by shock, horizon by horizon. Do not benchmark against ABS
data; that is not the test.** Variance shares and shock sizes are *not* the test either — a shock
with a tiny `stderr` and a −118% accounting error is a first-order defect. Every metric in the
census below is scale-free for exactly this reason.

Prior work is in `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/` (note `research/` is gitignored, so it
is on disk only):

- **`SPEC.md`** — the implementation record, §4d–§4l are this session.
- **`ROOT_DISPLACEMENT_RULING.md`** — register §1.-4, now discharged and adjudicated.
- `sweep_reader_rootdisp.m`, `probe_xsplit_mechanism.m`, `probe_msub_mechanism.m` + their `.txt`.

**Nothing is committed. The tree is dirty and every change below is in the working tree.**

## Where the model stands

`dynare/diagnostics/sd_gap_irf_decomp.m` now runs an **identity census over all 93 shocks** (86 with
nonzero stderr), with the (B)/(C)/(D) reconstruction asserts firing for every one. Ranked by
`max_h |sd_gap(h)| / max_h |yhat_au(h)|`:

> **2 of 76 shocks that actually move output close the identity to within 1%.**

Worklist by net mechanism (the gross-group ranking misleads — G1 is the biggest row almost
everywhere by construction and G2 offsets most of it):

| net mechanism | open shocks | worst |
|---|---|---|
| **content, G1-LED (exports)** | **49** | eps_w 180% · eps_pQ_nm 136% · eps_x 102% · eps_pcom 97% |
| G3a mining+ag VA | 10 | eps_y_ag 121% · eps_q_m 118% · eps_ag 118% |
| G3b dwellings VA | 9 | eps_q_dw 110% |
| **imports, G2-LED (no substitution)** | **6** | **eps_m_e 265%** · **eps_m_ne 183%** |

Closed this session: **G4** (Stage A, `cap_rec_E`) and **G5** (Stage E, `sup_rec_E`, `eps_q`
−117.6% → −0.1%), plus the consumption rent/non-rent VA and import splits. Demand shocks are now
eps_i +6.2% / eps_c +2.3% / eps_g +2.3%; `std(sd_gap)` 1.8641 → 1.2100.

## THE BLOCKER IS GONE — this is the point of the session

The §1.-4 root-displacement analysis is **done and adjudicated**. `dynare/gates/check_bk.m` no
longer has an eigenvalue band. It now has two separate things:

- **`bk_ok`** — determinacy (`n_exp == nsfwrd`), unchanged. Measured to hold out to
  `max|eig| = 1.1183`, ~75× beyond where the old band sat.
- **`drift_ok`** — a **two-sided** tripwire, `|maxeig − pin|/pin ≤ 1e-5`, against a pinned
  *measured* root (`EIG_PIN.R2 = 1.088646`, `EIG_PIN.R1 = 2.216626`).

**So a displacement no longer blocks anything — it fires a notification you adjudicate and
re-pin.** The re-pin procedure is written at the `EIG_PIN` definition. Read it before your first
re-pin. The one rule: **never widen `EIG_DRIFT_TOL` to make a change fit.**

**The rule of thumb for what a reader costs** (measured three ways, `ROOT_DISPLACEMENT_RULING.md`
§3): *cost ≈ (size of the loading change) × (the read variable's exchange-rate content). Timing is
irrelevant — `s_gap` reached through a lag is as expensive as `s_gap` read directly.* Report-only
accumulators and import-block reweights are free; anything FX-coupled is not.

## TASK 1 — land the export content split (49 open shocks, the largest mechanism)

Everything is already written and sitting behind its disable switch in `au_pac.mod`. Re-enable by
restoring two values at the `m_xres` assignment:

```
m_xres = 0.161535840387;   n_xres = 0.006764889019;
```

Expected: `max|eig|` 1.088646 → ~1.089225 (+0.0532%), `bk_ok` still 1, `drift_ok` fires → adjudicate
and re-pin `EIG_PIN.R2`. Uncovered content per export dollar is **0.625**, worst of any component,
which is why this is 49 shocks.

⚠ **Two traps recorded because they each cost a cycle:**
- The recorded mechanism for this split's cost **was false** and is corrected in the `.mod` — it is
  *not* "a new read of mining output". The correction term costs **exactly zero** (verified to 9 dp
  with `eta_xm = 0`); the whole cost is that `m_xnr` is a derived residual, so lowering `m_xres`
  **raises the loading on the existing `dln_x` read** 0.3388 → 0.5255 (+55%), and `dln_x` is
  exchange-rate-driven twice over.
- `dln_x_res_cap` (mining **capacity**) is already wired as the correction driver and should stay —
  capacity is the channel Check H (a) closure is built on. It is *not* cheaper than the
  output-driven form; that hypothesis was tested and falsified.

Then measure `eps_x`, `eps_s`, `eps_w`, `eps_pQ_nm`, `eps_pcom` in the census and report the
before/after table.

## TASK 2 — land the import-substitution channel (the 2 worst shocks in the model)

Also already written, behind `phi_msub`. Set `phi_msub = 1.0`.

```
dln_Q_nm_dem += -phi_msub*w_m*( w_m_ne*(dln_m_ne - beta_m_ne*iad) + w_m_e*(dln_m_e - beta_m_e*iad_e) )
```

Expected `max|eig|` → ~1.089327 (+0.0625%), `bk_ok` still 1, `drift_ok` fires → re-pin.

The defect it fixes, at `eps_m_ne` impact: `-w_m*ln_m` = −0.2185, **every** demand component
0.0000, `iv_gap` 0.0000, `yhat_au` −0.0000. Imports rose, nobody bought them, nothing was displaced.
The coefficient is **one by accounting**, not a calibration — see the long note at `phi_msub`.

⚠ Tasks 1 and 2 are **not** additive to assume: measure the combined displacement. The
`reader_rootdisp_sweep.m` Part 3 found cross-terms of ~3% for other pairs, but that was measured at
the pre-Stage-E model and with these two both live it should be re-measured, not extrapolated.

## TASK 3 — G3a: mining/agriculture supply shocks (10 shocks, incl. 3 at ~118%)

`eps_q_m`, `eps_ag`, `eps_y_ag` all show ~−118% — a supply shock raises sector GVA with **no
expenditure counterpart**. Unlike `eps_q` (Stage E) these are *genuine* supply shocks, so a
reconciliation line in `ln_Q_E` would paper over a missing channel rather than state a fact.
**Do not take that shortcut.**

The mechanism is already located: `ln_x_eq` (`au_pac.mod`, the export LR target) reads mining
**capacity** `ln_QN_m` but not mining **output**, which is exactly why an `eps_q_m` output-gap shock
moves no exports. Machinery partly exists — `w_x_ag = 0.10`, `dln_x_res`. The honest counterpart is
behavioural: a mining or farm output change must show up as exports or inventories.

This is an export-side channel, so expect it to be dear on the jumper root. That is now a re-pin,
not a veto.

## TASK 4 — the remainder, in order

1. **G3b dwellings** — `eps_q_dw` at 110%, 9 shocks. ⚠ `psi_dw = 0` is **not** a free parameter
   (`au_pac.mod`, set to 0 to break a near-unit-root chain). Do not "fix" it casually. Note C21 now
   shows `psi_dw = 0.0119` passing both arms, so the documented hazard may no longer bind — but that
   needs its own measurement, not an assumption.
2. **`eta_xm`** — re-derived this session: the identity restriction is a **band, 1.176–1.227**, not
   the "1.19" previously quoted, and it is *not* a behavioural elasticity (it exceeds 1 only because
   `mn_xres < 1`). A third value, 1.129398, sits in `io_bridge_coefficients.csv` and is a
   **different object** (`X_res/VA_m`) — do not average or cross-check the two. Currently inert;
   adjudicate alongside the export split.
3. **`dln_ig` import leg** — built, measured, deferred at `phi_iad_ig = 0`. It improves I-O fidelity
   (weighted error −26%) but **worsens the identity** (eps_i +6.2→+7.4%), because `iad` is
   self-normalising so adding a leg dilutes every other weight. It should land **with** the content
   closure that removes the leak the inflated weights are standing in for — not before.
4. **Net product taxes** — the model carries no taxes-less-subsidies row at all. Budget it as an
   irreducible residual.

## Standing constraints

- **Never commit, push, branch or stash unless asked.** Leave the tree dirty and report.
- Never run two Dynare-compiling scripts concurrently — they share `dynare/au_pac/`.
- **Build every change with a disable switch that reproduces the prior model bit-identically**, and
  verify it. This turned three potential unpicks into two-line reverts this session.
- **Check H `(h)`** is a text hash over the two demand-accumulator RHS; it fires on any rewrite even
  when numerically inert. Re-pin deliberately with `--print-eq-hashes`, and confirm `(a)`/`(b)` still
  pass — those are the substantive tests.
- **Content parameters: type the `*res` legs, derive the `*nr` legs as residuals.** Typed values miss
  Check H (a)'s 1e-9 tolerance by ~1e-05.
- Any `.mod` comment asserting "X feeds nothing live" / "reporting-only" is a falsifiable claim
  checked by Check E. Several were corrected this session.
- ⚠ **"A gate report is not proof the gate ran."** This bit me this session: a battery loop omitted
  the two forward gates and left a stale FAIL report on disk that I nearly reported. Re-run
  `check_bk` for **both** REGIME=2 and REGIME=1 explicitly; `check_bk_var` does not cover them.
- `sd_gap_decomp.m`'s M1 control pin and `sd_gap_irf_decomp` need re-pinning after any change that
  moves `std(sd_gap)`. Current pin **1.2100**. There is a standing hazard note on the
  `phi_cap_rec=0` arm — read it before trusting that arm.

## Gate battery (register §3), all currently PASS

`check_bk_var` · `check_bk` REGIME=2 · `check_bk` REGIME=1 · `check_identities` · `check_nl` ·
`check_weight_closure.py` 10/10 · `check_structural_claims.py` · `find_dead_names.py` 0/0/0 ·
`check_gn_residuals` (1.11e-16) · C21 fragility · `irf_uncertainty_bands` · `repin_irf` +
`derive_nominal_pins`/`derive_supply_pins` · `sd_gap_decomp` · `sd_gap_irf_decomp`.

**Not run, owed before any commit:** `bash dynare/aux/check_tier3_sync.sh` — it needs a clean tree
and git-mutates, so it can only run post-commit.

## Known defects not yet fixed

- `model_facts.py` stamps the **git blob** hash while the diagnostics stamp `shasum -a 1` — two
  conventions for the same file, so comparing stamps falsely reads as staleness.
- `research/` is gitignored wholesale (`.gitignore:212`), **including `research/open project
  issues.md` — the register itself**. The register's evidence pointers read as durable but resolve
  to working files. Worth confirming with the principal whether that is deliberate.
- C21's R0 **overshoot margin is 83% consumed** (baseline +0.2078% against `HUMP_THRESH` 0.25%, up
  from the +0.108% in its header). The next change that deepens monetary transmission may push the
  *baseline* through and void that arm. A live margin print now warns, but the threshold itself has
  not been revisited.
