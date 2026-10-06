# Register entry drafts — sd_gap pass 2026-08-03 (v3, REDUCED SCOPE vs SD_GAP_SPEC_v2.md)

Drafts for `research/open project issues.md`, house style (IDs stable, closed §4 items move
to §5 with a back-reference; new §1 entries use the running negative-index convention —
`1.-4` was the last entry landed 2026-08-02, so this pass is `1.-5`; the last §5 entry is
`5.42`, so this pass's one closure is `5.43`). Numbers copied from `SD_GAP_MEMO.md` (v2,
finalised) only.

**Scope note — this is a REDUCED-SCOPE pass, not the full W3-ALT design the spec adjudicated.**
The main session ran the W1 diagnostic, the W2 import-deflator identity guard, the data
benchmark panel, `check_bk_var`, `export_model_object`, `check_weight_closure.py`, and
`check_structural_claims.py` — and applied **only three `.mod` comment corrections** (M4a,
M4b, and the un-bundled `:2817` share_E_sum_nom correction, `SD_GAP_MEMO.md` §7). **The W3
`share_iv_nom`/`share_GDP_sum_nom` equations were NOT applied**, nor was any of their
dependent battery (`irf_prepost`, the Check H 16→18 sentinel bump, `check_nl`, the full
three-BK-gate battery, GN/C21, the C18 fan, repin). Dims are **unchanged at 411/93/642**.

**Disposition of all three §4 items parked at "Parked 2026-08-03 (from the nominal-P×Q
go-live, §5.42 — three items, none started)" [stated, register grep 2026-08-03]:** this pass
closes **one of three**, not two.

| §4 item | disposition here | reason |
|---|---|---|
| `share_iv_nom` — inventories nominal-share leg | **STAYS PARKED — scoped and designed, NOT applied** | the low-risk two-variable design (spec `SD_GAP_SPEC_v2.md` W3, IA-B5) was adjudicated and is ready to apply, but the main session judged it a reporting-closure convenience that moves no number in the sd_gap diagnosis (`SD_GAP_MEMO.md` §8) and deliberately left it for the next `.mod`-touching change to this block, per the item's own original parking note. **Refinement to that note, from this pass's own finding:** the G4 group (theta_dem/theta_dem_nmk reconciliation terms) measured the LOWEST shut-off of any structural group in the sd_gap decomposition (`SD_GAP_MEMO.md` §4) — ahead of G1 — so the next `.mod`-touching change to this block is now more likely to be theta_dem/G4-motivated than a bare inventories-share addition. Bundle `share_iv_nom` with THAT change, not standalone. |
| `share_m_nom` vs `ln_MN` import-deflator alignment | **CLOSED** (§2 below) | proven a non-issue algebraically (spec W2); `check_identities` identity (6) measured 1.043e-10 |
| **P0c — dedicated agriculture deflator** | **LEFT PARKED — untouched, not in scope** | unchanged from the original parking note: needs a *coordinated* change to `w_pq_nm` (au_pac.mod:1730) **and** to Check H's check (i), not just a new data/equation leg; nothing in this pass touches `w_pq_nm`, ag's price routing, or check (i)'s bounds. Do not fold P0c into this closure — it stays exactly as parked, unstarted. |

---

## 1. NEW §1 entry (insert at the top of §1)

### 1.-5 ★ sd_gap DIAGNOSED + measured 2026-08-03: the GDP-E-vs-GDP-P discrepancy is NOT small (std 2.07 = 0.84× the output gap; yhat_E is 61% MORE volatile than yhat_au; ~1.4×–7× the ABS E-vs-P counterpart panel, scale-free ~1.7×); dominant measured driver is the theta_dem/theta_dem_nmk reconciliation-EC group (G4, lowest shut-off of any group), not the one unambiguous mis-specification candidate (G5, small). Only three `.mod` COMMENT corrections landed (M4a/M4b + the un-bundled :2817 correction); the `share_iv_nom`/`share_GDP_sum_nom` equations remain PARKED (deferred, not adopted — see the scope note above); import-deflator "misalignment" closed as a proven non-issue. ⚠ owed: Tier-3 sync (needs a clean tree — register §3 item 2, currently blocked on this pass's own dirty tree); the deferred share_iv_nom equations and their full ripple chain (irf_prepost, Check H 16→18, check_nl, the 3-gate BK battery, GN/C21, C18 fan, repin) whenever that change lands.

- **What was established.** `sd_gap = ln_Q_E − ln_Q` obeys
  `sd_gap = (1−theta_E)·sd_gap(−1) + ΔD`, ΔD the per-quarter growth wedge between the free
  expenditure Divisia and the VA identity; the AR(1−theta_E) filter's gain is
  frequency-dependent — [0.526, 10], DC gain 1/theta_E = 10, white-noise reference ×2.294 —
  and the measured amplification is **std(sd_gap)/std(ΔD) = 2.663** (`SD_GAP_MEMO.md` §5).
  Decomposed exactly into named legs by `dynare/diagnostics/sd_gap_decomp.m` (reconstruction
  asserted <1e-8 at every level, incl. the dwellings dwD/dwE sub-split; shut-off stats
  std(sd_gap−F_k) reported per leg/group). Inventories contribute ZERO as an accounting leg
  (level-vs-change cancels term-for-term; eps_iv's small effect is GE). Candidate wedge
  sources measured against each other: (a) the basis/pass-through wedge (impact coefficient
  0.2321; NOT uniform across sectors — dwellings carries a live beta_dw_c demand feed,
  mining reads foreign activity only, ag is weather); (b) the definitional G5 wedges
  (eps_q/eps_nmk VA with no expenditure counterpart); (c) theta_E's own persistence (DC gain
  10 vs an ABS counterpart that is WHITE). **Dominant legs measured** (`SD_GAP_MEMO.md` §4):
  G1 (uncovered demand content) has the largest β (53.2%, shut-off 1.9223) but per DE-B4 is
  NOT separable between readings (a) and (b) — same coefficient predicts it either way; **G4
  (reconciliation ECs theta_dem/theta_dem_nmk) has the LOWEST shut-off of any group (1.5752)
  and is the single biggest measured driver by that metric**, ahead of G1; G5 (the one
  unambiguous mis-specification-only reading) measures SMALL (β 3.1%, shut-off 2.0358 ≈
  baseline) — this pass does not support pinning the wedge primarily on VA-side
  mis-specification. Per-shock, the largest variance contributors are eps_pcom (23.5%) and
  eps_m_ne (16.9%), external price shocks, followed by demand shocks eps_c (7.8%)/eps_cn
  (6.0%) — a mixed picture, not a clean supply-shocks-dominate story. The free wedge
  yhat_div−yhat_au is I(1) a priori (ln_Q_div error-corrects to nothing) and measured
  confirming: un-demeaned block RMS does not settle (17.28/21.26/25.97/24.07/17.60), VR(k)
  grows net-upward across k=1/4/8/20 (1.00/0.97/1.22/1.63) — "bounded" holds only via
  theta_E, and the flip-test verdict (measured, `sd_gap_decomp_report.txt`) is
  "aggregation-wedge (std(dD) itself already exceeds the ABS comparator)", i.e. NOT purely
  theta_E-persistence either.
- **Data yardstick PANEL** (`research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py` v2, ABS
  5206 SA CVM 1993Q2–2026Q1, sign convention SD(E)−SD(P)=GDP(P)−GDP(E) — model counterpart
  is −sd_gap): published-SD std 0.5151 (WHITE, ACF(1)=−0.009; sub-period range ⇒ model
  3.20×–7.03×); chain-volume direct 100·ln((GNE+X−M)/(GVA+TLS)) raw 1.4941 / detrended
  0.7567 (⇒ 1.38×/2.73×); scale-free (HP1600 GDP cycle 1.0117) data ratio 0.509 vs model
  0.839 ⇒ 1.65×; innovation like-for-like std(ΔD) = 0.7769 vs 0.5151 ⇒ 1.508×. Published SDs
  are post-supply-use-balancing [pre-balancing counterpart assumed-absent]; the accounts'
  E-vs-P bridge includes taxes-less-subsidies which the model does not carry.
- **What changed in the model — comment corrections ONLY, no equation touched.** Three
  `.mod` comment corrections for the sd_gap block: `:3468-3469` (M4a, "small" claim
  retracted), `:3477-3478` (M4b, "intrinsic, bounded" claim corrected to "bounded BY
  theta_E"), and `:2817` (the `share_E_sum_nom` "~sd_gap" claim — spec open question 5,
  deliberately left un-bundled by the spec but bundled here because the measurement
  falsified it outright: std 7.9405, corr with sd_gap only 0.1931). All three are
  comment-only, hash-safe (Check H unaffected), out of Check G's scope (`.mod` comments),
  and Check E-safe (no `CLAIM_RE` phrase used). `check_bk_var` re-run produced a report
  BIT-IDENTICAL to the previously-committed one — direct evidence the edits are inert.
  `share_iv_nom`/`share_GDP_sum_nom` did **NOT** land (see the scope note and §4 disposition
  table above). theta_E untouched. Dims unchanged 411/93/642.
- **What is deliberately NOT decided here:** any remedy. Menu (spec open q1, four options):
  (i) raise theta_E — a live candidate, not a strawman: against a data counterpart that is
  WHITE, theta_E's DC gain of 10 is itself a leading suspect, and theta_E→1 gives
  sd_gap = ΔD exactly, matching the data's zero memory; (ii) demand-feed the genuinely
  demand-blind sectors (mining/ag only — dwellings already has one; the live dwellings
  question is the SPEED, rho_dw = 0.945); (iii) PEER-B-style weighted-average headline GDP
  measure with frozen discrepancies (the closest AU comparator's actual device, real
  ⅔E+⅓P, `memory/reference_peerb_model.md`); (iv) accept and re-document. **Nothing
  discriminates design-from-defect within G1 except the external ABS yardstick (the panel
  above)** — the shut-off stats, the G4-vs-G1-vs-G5 ordering, and the std(ΔD)-vs-0.5151 line
  are the numbers a remedy decision would weigh, but the choice itself is explicitly left to
  the principal. The supply-driven sector design collides with closed rulings and is not to
  be re-litigated casually. Evidence: `research/model_build/accounting_identities/sd_gap_2026-08-03/` (spec v2, memo v2,
  `sd_gap_decomp_report.txt`).
- **Owed.** Tier-3 sync (needs a clean tree, currently blocked on this pass's own uncommitted
  changes); the `share_iv_nom`/`share_GDP_sum_nom` equations and their full dependent
  battery, deferred per the §4 disposition table above — bundle with the next
  `.mod`-touching change to this block, which this pass's own G4 finding suggests is more
  likely to be theta_dem-motivated than a bare inventories addition; the remedy decision
  itself (menu above), which is the principal's, not this pass's, to make.

---

## 2. §5 closure — import-deflator alignment (was §4 parked, nominal-P×Q go-live rider)

Replace the parked bullet "**`share_m_nom` vs `ln_MN` import-deflator alignment.** …" with:

> - **`share_m_nom` vs `ln_MN` import-deflator alignment** — CLOSED 2026-08-03 as a
>   proven NON-ISSUE, see §5.43. Do not re-chase.

New §5 entry:

### 5.43 "Two different import deflators" — FALSE; the composite IS p_M_level identically (proven + gate-guarded 2026-08-03)

`w_m_ne·p_M_ne_level + w_m_e·p_M_e_level` obeys `def_p_M_level`'s own recursion exactly:
the weights sum to one exactly in IEEE-754, `pi_m` is their same-weight combination
(au_pac.mod:3392), all three accumulators sit unconditionally in the same LT_P trend group
with zero SS, so the difference satisfies d(t)=d(t−1), d(0)=0 ⇒ d≡0 on every path in every
regime (the identity also survives Dynare's detrending: pibar_au enters all three with
coefficient exactly 1). The item contributes NOTHING to the `share_E_sum_nom` price wedge
**as a deflator misalignment** — the import leg's contribution is the ordinary
w_m·(p_M_level−pQ_level) basis term. NB the share_E_sum_nom price residual as a whole is
an expenditure-deflator-vs-VA-deflator wedge that **no current guard bounds** (Check H
check (i) covers only the four VA-side w_qn-vs-w_pq legs). Standing guard for THIS
identity: `gates/check_identities.m` identity (6) (drift row, asserted <1e-8, **measured
1.043e-10** on the simulated path — inside the spec's ">1e-9 = implementation error" flag
line, well below the 1e-8 assert bound, though ~2 orders of magnitude above the naive
"~1e-12" static-QZ-row-error expectation) — its marginal value is guarding the recursion
FORM (single unconditional assignment, same trend group); the weight-sum premise is already
Check H (i).4. Comment recorded at `share_m_nom` (au_pac.mod:2803). Re-pointing
`share_m_nom` to `p_M_level` was considered and REJECTED (zero benefit, needless hash
re-pin). Proof: `research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_SPEC_v2.md` W2; measurement:
`research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_MEMO.md` §8 item C. If a future edit splits the ne/e
weights from summing to one, Check H (i).4 and identity (6) both fire — the only
reopening events.

---

## 3. §4 amendment — share_iv_nom stays parked (design ready, not applied)

Replace the parked bullet "**`share_iv_nom` — an inventories nominal-share leg.** …" with:

> - **`share_iv_nom` — an inventories nominal-share leg.** DESIGN ADJUDICATED 2026-08-03
>   (the low-risk two-variable `share_iv_nom` + `share_GDP_sum_nom` design,
>   `research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_SPEC_v2.md` W3, adopted over the earlier fold-in
>   alternative — keeps `share_VA_sum_nom` byte-identical, no `check_nl` patch, no piQ
>   comment edit, no moved Check H hash, two NEW hashes only) but **NOT applied this pass**
>   — judged a reporting-closure convenience that moves no number in the sd_gap diagnosis
>   (`research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_MEMO.md` §8), and left, as this item originally said,
>   to ride the next `.mod`-touching change to this block. **Refinement from the 2026-08-03
>   sd_gap pass:** that next change is now more likely to be theta_dem/G4-motivated (G4 —
>   the theta_dem/theta_dem_nmk reconciliation-EC group — measured the LOWEST shut-off of any
>   structural group in the sd_gap decomposition, ahead of G1) than a bare inventories-share
>   addition; bundle `share_iv_nom` with THAT change. When it lands: dims go 411→413 endo
>   (365 original + 48 aux; 93 exo / 642 params unchanged), and the full dependent ripple
>   applies — `irf_prepost` (NOISE_TOL=1e-9 tier, not strict bitwise — static-block QR
>   refactors when nstatic changes), Check H's 16→18 hash-guard sentinel bump, a `check_nl`
>   regression check (unedited payload, `share_VA_sum_nom` untouched), and the full register
>   §3 battery (it is an equation change). The design text (ready to apply verbatim) is at
>   `SD_GAP_SPEC_v2.md` W3 M1a–M1d.

(No new §5 entry for this item — it is not closed.)
