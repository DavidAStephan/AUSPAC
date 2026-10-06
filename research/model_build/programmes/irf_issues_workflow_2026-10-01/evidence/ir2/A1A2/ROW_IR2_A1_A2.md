<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.A1 + IR2.A2, Tier 0, scratch only; nothing built) -->
# ROW IR2.A1 (M1) and IR2.A2 (M2) — the price block's nominal anchor

Both rows share their mechanism, so they share one memo. Evidence in this folder: `switches_R0.md` (8 switch sets × 4 arms, R0),
`switches_fwd.md` (3 switch sets × 2 arms, MCE and HY), `terms_*.txt` (ir_terms decompositions, every identity residual ≤ 3e-10);
dumps `evidence/probe/a12_*`, `a12f_*` (each STAMP.txt ends `IR_PROBE: DONE`, model sha1 3ccc44b8…). Equations and rulings:
`../PREREAD_A1_A2.md`. All switches are post-compile `M_.params` overrides on both paths; nothing in `dd_twin/` was edited.

## 1. The findings on the IR1 instrument `[stated]`
- **M1** (`prod_1pct_sustained_fxfix`, potential +1 % on impact): CPI y/y −0.22 @2 → **+0.21 @7** (R0), −0.22 / +0.22 (HY), −0.16 @1 /
  +0.17 @6 (MCE); the CPI price level returns to baseline (+0.009 @40, −0.004 @99, R0); unit labour cost −0.80 @0 → −0.01 @40.
- **M2** (`mon_100bp`): CPI y/y −0.17 @7 → **+0.16 @20** (R0), −0.19 / +0.18 (HY), −0.16 / +0.11 (MCE); price level −0.29 @12 →
  +0.09 @30 → 0.000 @99 (R0).

## 2. Equations on the path (algebra chooses what to measure)
The VA price host `diff(log AU_PQ_NM)` (`.mod` :2561) error-corrects toward `AU_PQ_TARGET = AU_PQ_O + 0.01·AU_PQ_HAT`, where
`AU_PQ_O = log AU_PQ_NM − AU_PQ_NM_CYC/100` is the price level on the inflation-target path; its deviation from any no-shock path is
zero, so the ECM term `au_ecm_pac_pq·(target(−1) − log PQ_NM(−1))` (0.2577/q) pulls the price LEVEL back to its no-shock path. Other
legs: ULC growth `AU_PIW_GAP·au_pq_ulc_sr/100` (0.3488), the demand gap, lagged inflation, the real exchange rate (0.0067), the user cost.
Wages (:2729): short-run productivity pass-through 0.474, lag 0.526, and growth + LEVEL correction on the real-wage gap.

## 3. Term decomposition (`terms_M1_AU_PQ_NM*.txt`, `terms_M2_*.txt`; pp annualised) `[stated]`
- **M1, R0.** h0: −1.49 = ULC −1.11 + demand gap −0.38. Positive phase h3–5 (+0.47..+0.61): **anchor ECM +0.51 / +0.43 / +0.24**,
  lagged inflation +0.14..+0.19, ULC catch-up mostly earlier (+0.57 @1, +0.27 @2, +0.11 @3), demand gap positive from h5. MCE and HY
  give the same ordering (MCE anchor +0.38 @1, +0.30 @3, +0.23 @4; ULC +0.58 @1, +0.29 @2).
- **M2, R0.** VA-price overshoot h12–20 (+0.10..+0.19): **anchor ECM +0.29 @12, +0.23 @14, +0.16 @16**, ULC positive only from h18
  (+0.04..+0.07). Wages: the overshoot is the lag (0.526) plus the real-wage LEVEL ECM (+0.05..+0.075 @16–22).

## 4. Channel switches (`switches_R0.md`, `switches_fwd.md`) `[stated]`
| switch (hypothesis) | M1 positive lobe | M1 price level @40 | M2 overshoot | M2 price level @30 / @99 | controls moved |
|---|---|---|---|---|---|
| base | +0.209 @7 | +0.009 | +0.156 @20 | +0.091 / 0.000 | — |
| ULC leg off (H1-a) | +0.189 @8 (MCE +0.117) | +0.014 | +0.114 @19 | +0.047 / +0.001 | 0.075 / 0.048 |
| full wage pass-through (H1-d) | +0.273 @4 (first lobe gone) | +0.007 | unchanged | unchanged | 0 |
| **anchor off (H1-b / H2-b)** | +0.139 @16 (HY +0.157 @16) | **+0.295** | +0.178 @30 | **−1.228 / −0.727** | **0.765 / 0.326** |
| PPP off (H2-a) | +0.221 @7 | +0.008 | **+0.171** (larger) | +0.097 / 0.000 | 0.022 / 0.015 |
| RER leg off (H1-c) | +0.209 | +0.008 | +0.153 | +0.091 / 0.000 | 0.006 / 0.004 |
| rule's inflation term off (H2-d) | +0.206 | +0.006 | +0.158 | +0.099 / 0.000 | 0.009 / 0.004 |
| pre-LB1 employment lag (H2-c; measurement only) | +0.209 | +0.006 | +0.150 | +0.097 / 0.000 | 0.017 / 0.012 |
- ⚠ **Under MCE the anchor-off model has NO no-shock solution** (`a12f_ecmpq0`: "PF variant … ABSENT (no-shock reference did not
  converge)"); HY solves. The anchor is what makes the forward model determinate in prices — a direct measurement behind §1.-491.

## 5. Reading `[inferred from 3–4, not from one equation]`
- **M2's price-level round trip IS the price-level anchor (H2-b)**: removing it removes the round trip (level −0.73 @99, not 0) and the
  ECM term carries the VA-price overshoot at h12–16. **H2-a (PPP), H2-c (LB1 lag) and H2-d (rule) are rejected** in R0: none moves the
  overshoot by more than 0.015, and PPP-off makes it larger. The inflation overshoot does not vanish without the anchor (+0.18 @30): it
  moves later and is then carried by the demand gap turning positive and the wage catch-up, i.e. the real cycle's own overshoot.
- **M1's positive lobe is mostly the anchor's price-level catch-up (H1-b)**, with the ULC catch-up (H1-a) second (≈ 10 % in R0, ≈ 30 % in
  MCE) and the demand gap third. H1-c (RER) is nil. Removing the anchor does NOT remove the lobe (+0.14 @16 R0, +0.16 HY) and drives the
  price level UP (+0.30 @40): the wage side (anchored to `AU_PIBAR`, real-wage level ECM) restores unit labour cost while nothing pins
  the price level. So under R163's bar no single switch "restores the sign".

## 6. Reference convention `[stated from the PDFs, references/]`
- **FR-BDF (wp736 §4.4, eq. 38):** VA price PAC toward the **price frontier** `p*_Q = c0 + f(Q'_K) + log(W̃/(Ē·H))` — a markup over
  EFFICIENT unit labour cost, so a permanent efficiency rise lowers the target directly; the long-run price level is then pinned by the
  real exchange rate with exogenous competitors' prices and nominal rate (§2.7), a level that moves with fundamentals.
- **ECB-MC (WP3119 eq. 36–37):** GDP deflator by an INFLATION-form NKPC with an inflation attractor; no price-level ECM at all.
- **The frozen ll reference (`archive/au_pac.mod:2120, :2210-2222`):** the same form as the twin — `pQ_level_nm` error-corrects the
  de-drifted level `pQ_level_nm_cyc` toward a stationary auxiliary target `piQ_hat` at the same speed (`b0_pQ` = 0.2577). **INHERITED.**
- So the twin's target is neither convention: it is the fixed inflation-target path, with no efficient-ULC (FR-BDF) and no
  inflation-only form (ECB-MC). The papers' price levels do not round-trip (FR-BDF Hybrid +0.57 @25 on monetary; REBASE Fig 8 −0.2 lobes).

## 7. Candidate menu for IR3.A (each reopens or touches a ruling; none built)
| candidate | what changes | kind | rulings it touches | measured so far | reaches |
|---|---|---|---|---|---|
| (a) disclose | DISCLOSURES: "a supply shock's price level returns to the target path; the CPI lobe after the first year is that catch-up (R0 +0.21 at the papers' size)"; "a tightening's price level round-trips (+0.09 @30)" | disclosure | none (states §1.-491 / R85's property) | the numbers above | none |
| (b) price-frontier target | `AU_PQ_O` → a markup over efficient ULC (FR-BDF eq. 38), nominal anchoring left to wages (`AU_PIBAR`) and the rule | specification | **reopens §1.-491** ("the constant-path price level IS the nominal anchor") and **R85** | NOT measured: needs a block-`.mod` scratch build and pilot (§0.10); its determinacy under MCE is the first question, since anchor-off alone has no MCE solution | every arm (§0.4) |
| (c) inflation-form price equation (ECB-MC) | drop the level ECM, anchor inflation via `AU_PIBAR` | specification | reopens §1.-491 / R85 | ≈ the anchor-off switch: M1 lobe stays (+0.14), price level drifts (+0.30), **no MCE solution** | every arm |
| (d) ULC leg on trend productivity (H1-a, the workflow's s5) | `AU_PIW_GAP` nets trend, not actual, productivity | specification | none | ULC-off switch: −10 % (R0) to −30 % (MCE) of the lobe; does not restore the sign | wage/price arms |

**Recommendation for IR3.A:** (a) now for both findings (they are the documented property of a ruled anchor, inherited, and R163's
sign bar is not met by any single measured channel), plus — only if the principal wants the price-frontier convention explored — a
scratch build of (b) as a separate IR2 step whose first gate is MCE determinacy. Nothing about magnitudes is a reason (bands are warnings).
