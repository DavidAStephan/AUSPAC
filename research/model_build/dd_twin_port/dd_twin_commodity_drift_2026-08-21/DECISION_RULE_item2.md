# DECISION RULE — dd-twin ITEM 2: the terminal-regime `g_prod` (a separate pass)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81 and ITEM 1 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Written BEFORE the measurement and not edited after. Prompt:
`research/sessions_archive/NEXT_SESSION_dd_twin_commodity_drift.md` ITEM 2. Run AFTER ITEM 1 landed and was
adjudicated (it did: CONFIRMED, Option A shipped — see FINDINGS.md beside this file).

## The question, and what this pass does NOT do

`opts.trend` extrapolates `AU_EFF_L` at its **full-sample** mean drift. `AU_EFF_L` is the
wp1044 Eq-7 **broken deterministic trend** (breaks 2002Q2 and 2008Q3, plus COVID level
shifts), so a full-sample average describes **no regime the economy was ever in**. The
BGP-consistent candidate is the **terminal regime** (post-2008Q3). But §1.-81 measured that
on the one like-for-like comparison (`g_y`) the twin's data and production's calibration
agree to −0.0363 %/q, and a terminal-regime `g_prod` moves the twin's implied trend growth
away from production's 0.75. **That tension is the principal's call, not the
implementer's.** This pass MEASURES BOTH and PICKS NEITHER: `opts.eff_regime` is added with
default `'full'` (the shipped §1.-81 behaviour, unchanged), the side-by-side is published,
and no default is flipped.

## Pre-registered predictions

* **Q1 — the derived rate.** The terminal-regime drift, derived from `AU_EFF_L`'s own
  trailing constant-diff segment (never typed), comes out **0.144188 %/q** — the diff is a
  step function and its trailing segment is bit-constant (measured on the dbase before this
  rule was written: trailing 12+ diffs all 0.144188; COVID shifts return exactly to it).
* **Q2 — direction.** Trend-ON GDP growth (late window) falls from 0.77863 %/q (full,
  post-ITEM-1) under the terminal regime — the direct effect of `AU_EFF_L` entering
  `AU_ELS_L` and every target that reads it. Expected order: ~0.6 %/q (the full-vs-terminal
  eff gap is ~0.17 %/q and ELS enters several targets at unit elasticity; no precise number
  is registered because step (ii) is undone and the blocks add their own drifts).
* **Q3 — the tension, quantified for the principal.** Against production's `g_y` = 0.75
  (READ from `model_object.json`): full-sample sits ABOVE (+0.03 at ITEM-1 close); the
  terminal regime will sit clearly BELOW. Both gaps are reported; neither is scored
  "better" — they answer different questions (match the economy's current regime vs match
  production's calibration).
* **Q4 — differentials and T_valid** under each are reported (worst AND mean, per §1.-81 —
  the worst governs, the mean shows the model moved); no prediction on direction of
  T_valid, it is measured.

## Controls, and both can be seen failing

* **C1 — the option must be INERT when `opts.trend` is false.** The trend-OFF `innov0` must
  be numerically identical under `eff_regime = 'full'` and `'terminal'` (max |diff| exactly
  0). This guards the shipped default path — every gate and parity exercise — against the
  option leaking.
* **C2 — the derivation must be honest.** The trailing constant segment must be ≥ 8
  quarters of bit-equal diffs (asserted in code). If `AU_EFF_L` ever stops being a
  deterministic broken trend, the assertion fires rather than silently averaging a cycle.

## The rule

* This pass produces a MEASUREMENT and a flag for the principal. It is **VOID** (stop,
  attribute) if C1 or C2 fails, or if the trend-ON baseline stops solving at every probe
  horizon under either configuration.
* No verdict criterion is registered because **no verdict is taken here**. The default
  stays `'full'`; flipping it — like flipping `opts.trend` itself — is a principal ruling
  with this before/after attached.
