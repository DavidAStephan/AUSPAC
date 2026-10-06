<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.C1: M6 and M17; Tier 0; nothing built) -->
# ROW IR2.C1 (M6, M17) — persistence after a monetary shock; the sustained-G gap; consumption under a held-rate G shock

Evidence here: `sustained_G_convergence.txt` (IR1 CSV), `terms_g16_AU_HH_COR.txt`, `terms_g16_AU_HH_TARGET.txt`, `terms_g16_AU_HH_OCOR_L.txt`
(dump `evidence/probe/c1_g16`, `fisc_1pct_16q_ruleoff` R0 with the fiscal rule held; identity residuals ≤ 2.1e-10).

## 1. M6 — the monetary consumption plateau `[stated]`
`mon_100bp` consumption: −0.65 @12, a plateau −0.32..−0.30 over h25–40, then −0.20 @50, −0.14 @60, −0.07 @80, −0.03 @99 (R0; HY and MCE the
same shape). The two-horizon read (memory `feedback_monotone_decay_does_not_rule_out_terminal`) shows REVERSION, not a terminal effect:
the slow tail after h40 halves in ≈ 18 q. **Class: the disclosed slow mode** (the ~30 q half-life, §1.-613, DISCLOSURES line 13; a
closed item, measured not reopened).

## 2. M6 — the sustained-G gap `[stated]` (`sustained_G_convergence.txt`, G pinned at +4.373 % in every regime since IR1.5)
At h = 99 the output gap is +0.56 / +0.55 / +0.73 (R0/HY/MCE), the policy rate +0.45 / +0.43 / +0.36, CPI inflation ≈ 0.000, unemployment
−0.20 / −0.20 / −0.16 — and these have SETTLED (R0 output gap +0.005 over h80→99, policy +0.007). Potential is still FALLING slowly
(−0.018 / −0.068 / −0.038 over h80→99) and consumption with it: capital crowded out by a permanently higher rate, strongest in HY
(business investment −3.6 %), where the forward financial block prices the permanent rate rise into the long rate — which is why HY is
the twin's weakest regime on G while the paper's Hybrid is its strongest. **Class: R108's N4.1 class** (§1.-516, §1.-637: a permanent
demand-composition shock leaves a permanent gap with inflation on target because the Taylor rule carries no neutral-rate term; the
principal accepted and disclosed it for world demand and the terms of trade, DISCLOSURES line 7). Sustained G is the same class.

## 3. M17 — consumption falls under a held-rate G expansion (ECB-MC Fig 13) `[stated]`
With the rate and the fiscal rule held, consumption falls −0.26 @15 (R0). The decomposition: the consumption ECM `ecm·(AU_HH_TARGET(−1) −
log C(−1))` carries −0.15 @2 and −0.10..−0.07 over the hold, against a positive household-income expectation term (`pe_yh` +0.03..+0.06).
The TARGET falls −0.64 on impact and stays −0.57..−0.63 for the 16 quarters; its anchor `au_hh_ypot·log AU_HH_YPOT(−1)` carries
**−0.70 @1..16** (back to −0.01 @20 when the hold ends), because **`AU_HH_YPOT = exp(AU_YSTAR_L)·(…) − w_nm_g·AU_G`** (`.mod` :2186,
`w_nm_g` = 0.577, the non-market value-added content of G): households' permanent income is potential output NET of government
consumption, so a G expansion lowers the consumption target at once, one-for-one with G's non-market content. The real-wage and
property legs partly offset it (+0.16..+0.45, +0.14..+0.23 early).
**INHERITED:** the frozen reference builds `ln_QN_g`, "cumulated tax-financed government output, netted out of the c_hat income base"
(`archive/au_pac.mod:2435`); the twin's block ports it in levels (`dd_twin/blocks/consumption.mod:46`). No register entry rules on the term
itself (searched `w_nm_g`, `HH_YPOT`).
**Class:** a ported design choice — households treat tax-financed public output as lowering their permanent income immediately (a
Ricardian-flavoured anchor); the euro-area papers' consumption RISES (+0.94..+1.55 in ECB-MC). Not a code defect; a specification question.

## 4. Candidate menu for IR3.C
| finding | candidate | kind | touches |
|---|---|---|---|
| M6 monetary | (a) none beyond DISCLOSURES line 13 (already covers the slow mode) | disclosure | §1.-613 (closed) |
| M6 sustained G | (a) extend DISCLOSURES line 7 to sustained G (numbers above, with the HY crowd-out) | disclosure | R108 |
| M17 | (a) disclose: "a debt-financed G expansion lowers the consumption anchor at once by G's non-market content (households net tax-financed public output from permanent income); with the rate held, consumption falls (−0.26 % at 16 q)" | disclosure | none |
| M17 | (b) specification question: should the permanent-income anchor net G immediately, or with the tax path that finances it (a fiscal-financing-aware anchor)? | specification | inherited design; would change every G arm and the fiscal multiplier (DISCLOSURES line 1) |

**Recommendation:** (a) for all three; (b) only if the principal wants the anchor's Ricardian treatment of G revisited.
