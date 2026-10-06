# Next-session prompt — AUSPAC, after the 2026-08-05 absolute-wedge session

Paste the block below as the opening prompt. Everything above the rule is context for you, the
principal; everything below it is written to be handed to the agent verbatim.

Read `research/open project issues.md` §1.-7 through §1.-11 first — they were all written this
session and carry the measurements the prompt refers to. `research/` is **gitignored**, so this
file and the register exist only in the working copy.

---

## PROMPT

Continue the demand-vs-GVA wedge programme on AUSPAC. Read `CLAUDE.md`, then
`research/open project issues.md` §1.-7 to §1.-11 (all written 2026-08-05) before proposing
anything. The authoritative ranking is
`dynare/diagnostics/demand_va_wedge_table_report.txt`; regenerate it with
`matlab -sd dynare -batch "demand_va_wedge_table"` rather than trusting the copy on disk.

**State at handoff.** Five commits landed on `main` (`8af471aa..90ae9ac1`): Stage P
(government consumption tracks non-market potential), the wedge-table refresh (SHAPE + entry
KIND columns), the Tier-3 Leg A gate fix, Stage R (the `c_hat` income-base renormalisation),
and the fiscal-multiplier diagnostic. Total ranked |D| 2.9636 → 2.7603. Full battery PASS
including Tier-3 11/11. Tree clean.

The ranking now splits by SHAPE, and that split — not the peak — is the worklist:

    PERMANENT    8 shocks   0.1209 pp  ( 4.4%)   <- largely exhausted by Stages P and R
    hump        64 shocks   2.1674 pp  (78.5%)   <- mostly the disclosed theta_dem drain
    SPIKE        4 shocks   0.4720 pp  (17.1%)   <- eps_q + eps_nmk identity injections

**Four things are open. The first two are DECISIONS I owe you, and they block real work — put
them to me early rather than working around them.**

1. **RULING OWED (1) — the routed-VA premise** (register §1.-7). This blocks the largest
   remaining coherent block: `eps_pcom` 0.1892 + `eps_cn` 0.0955 + `eps_q_us`, ≈0.30pp, all
   dominant-MINING-VA. Stages M/N/O broke the "unrouted VA behaves like imports" premise the
   `iad` calibration rests on, so a capacity-margin absorber for the 19.7% of mining output
   sold domestically cannot be derived until this is settled. Note two things already
   established, so they are not re-chased: `q_m_gap` is identically ZERO under `eps_pcom` (the
   response is all capacity), so Stage O's `iv_m` absorber catches nothing; and **Stage Q — a
   mining-capacity export push in `dln_x`, the exact mirror of Stage N's farm leg — was built,
   measured and REFUTED** (it made `eps_pcom` worse, +3.3%, because `b0_x = 0.3749` gives the
   export ECM a ~1.5q half-life so a capacity push cannot reach an h≈30 peak). Bring me the
   options with numbers; do not re-propose Stage Q as a wedge fix.

2. **`eps_q` / `eps_nmk` attribution** — 0.470pp, 17% of the ranked table. Both are *identity*
   shocks: they enter `yhat_nm_dem` / `yhat_nmk_dem`, which are contemporaneous DEFINITIONS
   (gap ≡ level − potential) with no lag, no AR and no EC, and `ln_Q` reads them directly. That
   is why they are one-quarter spikes with no expenditure counterpart, and Stage E already
   books the whole of it in `ln_Q_E`. Closing them further means deciding **which expenditure
   component an IS residual moved** — ECB-BASE and FR-BDF have no free-floating IS residual at
   all. That is a modelling decision, not an accounting one. **Do not make `ln_Q_div` carry
   `sup_rec_E`: that zeroes the metric while changing no model.**

**The other two are work you can start without me.**

3. **An external fiscal-multiplier comparator.** `dynare/diagnostics/fiscal_multiplier.m` now
   measures the model: impact **0.776**, cumulative 4q **0.787**, 8q **0.708**, 20q **0.342**,
   40q **−0.273**. The repo holds **no Australian multiplier estimate** to compare against, so
   the diagnostic deliberately asserts no benchmark. Getting a defensible comparator in (PEER-B /
   Treasury, PEER-A, RBA) would let the fiscal claims be benchmarked the way the monetary ones
   already are against MARTIN / RBA-DSGE / `hambur2024monetary`. If you cannot source one from
   `references/`, say so and stop — **do not invent a literature range.**

4. **RDP prose catch-up.** The figures are re-synced and Check F passes 0/0, but prose lags the
   model in at least two places: the fiscal/government sections still describe the
   pre-Stage-P **aggregate-potential** government rule, and the consumption section predates
   Stage R's income-base renormalisation. Check F compares NUMBERS only, so it cannot see this.

**Method notes that cost real time this session — read them before editing.**

- **`research/` is gitignored.** The register and `AU_PAC_MODEL_RATIONALE.md` live only in the
  working copy. Do not assume `git log` will show your documentation.
- **Two pre-commit gates will block you and both are right to.** Check F (paper-vs-pin) fires
  whenever pins move — fix the RDP figure, never bypass. Tier-3 needs `au_pac.mod` clean only,
  not the whole tree.
- **An unassigned Dynare parameter is NaN, not 0.** A derived parameter placed above its
  inputs produces NaN and the model then fails to solve behind nothing but a "parameters have
  no value" warning. Put derived assignments *after* everything they read.
- **`resol` in Dynare 7 will not accept a populated `oo_.dr`.** To compare two parameter
  settings, recompile each arm and restore with `git checkout` from a clean tree.
- **A pin guard catches a stale number, never a category error.** The RDP called a GDP
  *response* "the multiplier" and Check F passed it every time, because the figure was
  correctly pinned — to the wrong concept. When you verify a published claim, check what the
  number *is*, not only whether it matches.
- **Every structural change gets a disable switch that is bit-identical at 0** (`chi_gnmk`,
  `chi_inc_norm`, `chi_xcap`, `chi_xagcap`, `phi_cap_rec`, `phi_sup_rec`), and derived
  constants are computed in the `.mod`, never typed.

**Two standing cautions.**

- **Do not re-litigate `theta_dem`** (§1.-4, spectrum-load-bearing) or the **`gamma_x` rescale**.
  The latter is the single largest lever measured — total |D| −14.1% — and is **rejected on
  doctrine**: the F10 convention makes `gamma_x = 0.4` the deliberate TOTAL-basis elasticity
  with implied non-resource 0.82, published at `S09_trade.tex:87-89`. Any revisit must come
  from estimation of the export block, never from the identity.
- **Judge changes on structure, not on the ranked total.** Stage R moved the total by only
  −1.8% and made six hump shocks slightly worse; it was adopted because the model was violating
  balanced growth (a permanent productivity gain permanently lowered the consumption share by
  0.2483pp). Say which criterion you are using, and if a change is good structurally but bad on
  the metric, say that too rather than picking whichever number flatters it.

Leave the tree dirty and report; I do the committing unless I ask otherwise.
