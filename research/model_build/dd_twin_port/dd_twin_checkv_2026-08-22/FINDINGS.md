# FINDINGS — roadmap stage 4: the coefficient-provenance guard (Check V) and what its first run found

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-102. Production untouched; nothing committed by the delegate.

## §1 — Why stage 4 resolves to a guard, not to re-estimation

Scoping §7's machinery was built block by block during stages 0–3: every PAC host runs
`pac.estimate.nls` under a fixed seed (`rng(20260820,'twister')` in all 13 block scripts),
every target its `dyn_ols` with elasticities imposed and constants estimated, every companion
pair its `sur`, the belief companions their generated Design II mint, and the non-PAC equations
(financial, supply, policy) `dyn_ols`. What the ledger still owed was the **exit criterion** —
*"every live twin coefficient carries a provenance tag, none left silently ported"* — which was a
sentence and not a test. `dd_twin/aux/check_provenance.py` (**Check V**) makes it one: the LIVE
set is read from `simulation/estimation/*/parameter-values.inc` (what `aggregate()` actually
writes into the joint model), each parameter is classified from the labelled sections of the
block reports, the report's printed value must be the live one, and an untagged parameter is a
ratcheted failure (`aux/provenance_pin.txt`). Two negative controls fire every run.

## §2 — First run: 240 live parameters, two real findings, three prose-only tags

| finding | what it was | fix (in the GENERATOR, never the pin) |
|---|---|---|
| **`au_ibm_leff` = 1 — a SILENT PORT** | production's unit `ln_Leff_cyc` loading in `ib_m_hat` (`au_pac.mod:2389`), ported at §1.-77, named only in running prose — in no labelled section for 12 sessions | `mining.m` prints it under `imposed (disclosed)` |
| **`au_rkb_ar_L1` — a tag on a value that is not live** | `business_inv` reports 0.5073 under `estimated:`; the live value is `financial`'s **0.2498**. Same name, two objects: the block's PERCEIVED companion law (not cherrypicked) vs the REALIZED law. The README's `pval`/`pval_block` trap, now visible in a tracked report | `business_inv.m` prints it under a `perceived companion law (NOT cherrypicked …)` header, which Check V treats as not-a-live-claim |
| `a_pQ_u_w`, `a_ih_hd_w`, `sigma_nm_w` | tagged only in running prose after a non-section header | added to the `imposed (disclosed)` lists / an inline `PORTED:` tag |

After regeneration (`run_pilot`, full pipeline): **ESTIMATED 49 · IMPOSED 29 · PORTED 20 ·
MINTED 142 · UNTAGGED 0**, every tagged value live, `CHECK V: PASS`, pin EMPTY. The
prose-only edits are a testable claim (§1.-98): `pilot_gate`, `monetary_irf`, `tot_parking`,
`cutover_package`, `govt_shock` reproduce the §1.-101 `before/` reports with **0 differing
lines**; `CHECK T: PASS`.

## §3 — Stated limits

* The classifier reads section headers and inline tags, so the IMPOSED/PORTED split is
  label-derived and noisy at the margin (a continuation line saying "READ from model_object.json"
  moves the mode for the next parameter). Mis-classes are adjudicated in the pin, never
  filtered; the test that matters — tagged at all, and at the live value — is not affected.
* It does not judge whether an imposition is justified; that is the coefficient policy's.
* It reads the GENERATED reports, so it is as current as the last `run_pilot`.

**Stage 4 of the roadmap is DONE on this criterion.** Remaining stage-4 items are recorded
impositions, each now visible with its citation in its block report.
