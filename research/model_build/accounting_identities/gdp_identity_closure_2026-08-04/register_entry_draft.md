<!-- model-sha1: (regenerate with model_facts.py --stamp after export_model_object) | repo-head: 5bee283d + working tree | written: 2026-08-04 -->

# Draft register entry — for `research/open project issues.md` §1

Draft only. The principal decides whether, where and in what wording this lands, per the
`sd_gap_2026-08-03/register_entry_draft.md` precedent. **Nothing was committed.**

---

### 1.-6 ★ GDP(E)-vs-GDP(P) IDENTITY CLOSURE — Stage A LANDED (uncommitted) 2026-08-04: the `cap_rec_E` expenditure-side EC mirror. std(sd_gap) 1.8641 → **1.3872 (−25.6%)**; scale-free vs ABS now **1.10×** (was 1.65× at programme start). Monetary E-over-response **+42.5% → +27.3%**; government **+5.9% → −2.6%**. BK 3/3 PASS with **zero** jumper-root displacement. Stages B–D scoped and BLOCKED on §1.-4.

- **Trigger (principal).** The demand-component and GVA-component IRFs "are not remotely close";
  requirement is that a demand deviation be spread across the GVA components. §1.-5 had diagnosed
  the discrepancy unconditionally on 2026-08-03 but deliberately left the remedy open.

- **New diagnostic: `dynare/diagnostics/sd_gap_irf_decomp.m`** — shock-conditional companion to
  `sd_gap_decomp.m`. Same filtered-leg algebra (exact on an impulse path by linearity), plus the
  demand-vs-GVA contribution tables that are the actual object of the complaint. Three hard
  reconstruction asserts, all holding at ~1e-18.

- **What the shock-conditional measurement established** (at HEAD 5bee283d, pre-Stage-A):
  monetary E-over-response **+42.5%** at the `yhat_au` peak; **mining and agriculture are 0.0000 at
  every horizon out to h=199** (`psi_qm=0`; `yhat_us` MP-exogenous; ag is weather), dwellings peaks
  at −0.0095 — i.e. 23.2% of GVA weight is a flat line through a whole monetary cycle. **G2 offsets
  ~half of G1** (the behavioural import response exceeds the import content inside `m_k`/`n_k`), so
  net uncovered content is ~56% of the wedge, not the ~100% the raw coverage figure implies.
  **eps_g is the identifying control**: `m_g + w_nm_g = 0.8772` (vs 0.6298 c, 0.3755 x) and its
  E-over-response was only +5.9%, with G4 at 85.3% of the residual wedge. Coverage is the mechanism.

- **Stage A, what landed.** New report-only accumulator `cap_rec_E`, the expenditure-side mirror of
  the production-side demand-to-potential ECs, entering `ln_Q_E` as its own first difference:
  `cap_rec_E = cap_rec_E(-1) - phi_cap_rec*(theta_dem*yhat_nm_dem(-1) + theta_dem_nmk*yhat_nmk_dem(-1))`.
  Reads the LIVE `theta_dem`/`theta_dem_nmk` (never a typed copy). New param `phi_cap_rec = 1.0`;
  **`phi_cap_rec = 0` reproduces the pre-2026-08-04 model bit-identically** (`phi_mcapex_dom=0`
  precedent). `ln_Q_div` deliberately **unchanged**, so the free expenditure Divisia and the honest
  `yhat_div − yhat_au` wedge diagnostic are preserved. Dims **411→412 endo / 655→656 param**.

- **This is a reconciliation line, not an economic mechanism**, and the `.mod` says so. The right
  home for the drain is behavioural (excess demand over capacity met by imports, or the EC moved
  into the component equations); both create a new LIVE reader of `yhat_nm_dem` and are blocked by
  §1.-4. Staged, to be retired to `phi_cap_rec=0` when Stage C lands.

- **Delivered (measured, all re-runs at the post-edit model).** G4 row now **exactly 0.0000 at every
  horizon for every shock**. std(sd_gap) **1.8641 → 1.3872 (−25.6%)**; ratio to the output gap
  0.754 → **0.561**; std(yhat_E) 3.8488 → 3.2957; std(yhat_au) **2.4717 unchanged**; std(ΔD) vs the
  ABS 0.5151 comparator 1.508× → **1.405×**; amplification 2.663 → 1.917. Scale-free
  discrepancy/cycle **0.561 vs ABS 0.509 = 1.10×** (1.65× at programme start, 1.48× post-Tier-1a) —
  the *level* is essentially at the data; the *persistence* structure is not yet addressed.
  Per shock: eps_i peak |sd_gap| −0.0767 → **−0.0456 (−41%)**, E-over-response +42.5% → **+27.3%**;
  eps_g +0.0287 → **−0.0085 (−70%)**, +5.9% → **−2.6%**; eps_c unchanged at its peak because that
  peak is impact, where a lagged term cannot act — which cleanly isolates **G1 content coverage as
  the sole surviving break, owning the impact horizon**.

- **Gates.** `check_bk_var` **BIT-IDENTICAL** to the pre-change report (the pre-registered
  falsifier for the "report-only, BK-inert" premise — confirmed, not assumed), incl. the
  `yhat_au` −0.3771% @Q8 pin. **BK 3/3 PASS with ZERO root displacement**: HYBRID `max|eig|`
  **1.088584** and full-MCE **2.216614**, both identical to the post-Tier-1a values — §1.-4's
  remaining band slack is fully preserved for Stages C/D. `check_identities` (1)-(3),(6) PASS
  (id6 = 5.679e-11). Check E PASS. [check_nl, Check H, `export_model_object`/`model_facts`,
  prose guards — see the session report for final status.]

- **NOT run, owed before any commit:** Tier-3 sync (needs a clean tree); GN identity + C21;
  the C18 fan; `repin_irf` + `derive_nominal_pins`/`derive_supply_pins`. Judgement: `check_bk_var`
  being bit-identical and both other regimes' eigenvalues being unchanged is direct evidence no
  pinned quantity moved, but that is an inference, **not** a substitute for running them.

- **Three defects found en route** (see SPEC.md §4): (1) `sd_gap_decomp.m` was **already failing at
  HEAD** — its M1 control pinned the pre-Tier-1a 2.0692 while the model delivered 1.8641; Tier-1a
  did not re-pin it, so the script died at M1 and wrote a partial report. Now re-pinned with the pin
  **selected by `phi_cap_rec`** so both arms stay checkable. (2) **the sd_gap evidence base is
  entirely outside git** — `.gitignore:19` ignores `*.txt` so `sd_gap_decomp_report.txt` (cited by
  §1.-5 as *the* artefact) was never force-added and this pass's baseline run overwrote it; and
  `.gitignore:212` ignores `research/` outright, so `research/model_build/accounting_identities/sd_gap_2026-08-03/` has 0 tracked files
  and **so does the register itself**. Possibly deliberate; if so the narrower defect is that the
  register's evidence pointers read as durable when they resolve to working files. (3) `model_facts.py` stamps
  the git-blob hash while the diagnostics stamp `shasum -a 1` — two conventions for the same file,
  so comparing stamps falsely reads as staleness.

- **Also corrected:** `psi_dw = 0` is **not** a free parameter (`au_pac.mod:1763` sets it to 0 to
  "break a near-unit-root chain"), so the "cheap dwellings partial" floated earlier this session is
  **withdrawn**. And `sd_gap_decomp.m`'s M7 argument ("with theta_E=0, ln_Q_E is character-identical
  to ln_Q_div") is **false after Stage A** and has been corrected in place rather than left standing.

- **Stages B–D (scoped, NOT started).** **B — §1.-4 root-displacement analysis**, which gates
  everything below (machinery: `evidence/gapfix/sweep_pqn_loopgain.m`). **C — make the drain
  behavioural** and retire `cap_rec_E`. **D — content closure**: five sector content rows + imports
  + net product taxes summing to 1 per component, with mining/dwellings/ag demand-fed at their rows.
  D additionally needs the `s_c` decomposition in `build_io_bridge` and the R-A form per §5.44,
  whose `w_iad` precondition is now cleared by 5bee283d. Budget a residual on the order of the ABS's
  own 0.5151: resource exports are price-rationed (`b_xres=0`, §5.44 final bullet) and the model
  carries no taxes-less-subsidies row.
