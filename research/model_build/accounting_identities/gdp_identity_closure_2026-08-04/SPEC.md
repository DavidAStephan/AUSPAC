<!-- model-sha1: aad94989e861e47f2f79477bae4ce481b786b576 | repo-head: 5bee283d | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

# GDP(E)-vs-GDP(P) identity closure — implementation spec

**Trigger (2026-08-04, principal):** under simulation the demand-component IRFs and the GVA-component
IRFs "are not remotely close"; the principal's requirement is that a demand deviation be *spread
across the GVA components* so the two measures agree to close approximation, as they do in the
accounts. Register §1.-5 diagnosed the discrepancy unconditionally on 2026-08-03 but deliberately
decided no remedy. This spec is the remedy programme.

## 1. Measured starting point (shock-conditional, at HEAD 5bee283d)

Source: `dynare/diagnostics/sd_gap_irf_decomp.m` (new this pass) →
`sd_gap_irf_decomp_report.txt`. All three reconstruction identities hold at ~1e-18, so the
attribution is exact accounting, not a fit. Vintage cross-check: peak `sd_gap` for eps_i reproduces
the register's post-Tier-1a −0.0767 exactly.

| shock | peak \|yhat_au\| | yhat_E at that h | E over-response |
|---|---|---|---|
| eps_i (monetary) | −0.1667 @ h=7 | −0.2376 | **+42.5%** |
| eps_c (consumption) | +0.5555 @ h=0 | +0.7252 | **+30.5%** |
| eps_g (government) | +0.1188 @ h=3 | +0.1258 | **+5.9%** |

**The eps_g row is the control that identifies the mechanism.** Government consumption is the one
demand component with near-complete VA-content coverage (`m_g + w_nm_g = 0.8772`, vs 0.6298 for
consumption and 0.3755 for exports), and its two GDP measures nearly agree. Coverage — not
something incidental — is what drives the wedge.

Under eps_i, at h=8, −0.2843 pp of net final demand becomes −0.1792 pp of GVA. **Mining and
agriculture are 0.0000 at every horizon out to h=199** (`psi_qm=0` compiled; `yhat_us` is exogenous
to AU policy; ag is a pure weather AR). Dwellings peaks at −0.0095. So 23.2% of GVA weight is a flat
line through an entire monetary cycle.

### Wedge attribution at the eps_i peak (h=10, sd_gap = −0.0767 pp)

| group | pp | share | horizon profile |
|---|---|---|---|
| G1 uncovered content | −0.0851 | +111% | peaks h=7 |
| G2 imports | +0.0423 | −55% | offsets G1 |
| G4 reconciliation ECs | −0.0387 | +50% | peaks h=16 |
| G3b dwellings | +0.0048 | −6% | — |
| G3a mining+ag, G5, G6 | 0.0000 | 0% | identically zero for eps_i |

Two facts the unconditional decomposition did not make visible:

- **G2 offsets roughly half of G1.** The behavioural import response is *larger* than the import
  content buried in `m_k`/`n_k`, so net uncovered content is ~56% of the wedge, not the ~100% the
  raw 23.2% coverage figure suggests.
- **G1 and G4 are comparable in size for monetary but bite at different horizons.** Under eps_c the
  impact wedge is *entirely* G1+G2 with G4 exactly zero (it is a lagged term), G4 building to
  +0.0631 by h=5. Under eps_g — where G1 is nearly closed — G4 is **85.3%** of what remains.
  Content coverage owns impact and the near term; `theta_dem` owns the medium term.

## 2. The two structural breaks, stated as algebra

Δln_Q = Σ_k w_k(m_k+n_k)·dln_k − theta_dem·yhat_nm_dem(−1) − theta_dem_nmk·yhat_nmk_dem(−1)
        + w_qn_m·dlnQ_m + w_qn_dw·dlnQ_dw + w_qn_ag·dlnQ_ag + Δiv_gap

Δln_Q_div = Σ_k w_k·dln_k − w_m·dln_m + Δiv_gap

Equality requires **G1 + G2 + G4 + G3a + G3b = 0**, i.e.

    Σ_k w_k(1−m_k−n_k)·dln_k − w_m·dln_m
      + theta_dem·yhat_nm_dem(−1) + theta_dem_nmk·yhat_nmk_dem(−1)
      − [w_qn_m·dlnQ_m + w_qn_dw·dlnQ_dw + w_qn_ag·dlnQ_ag]  =  0

So full closure needs both of:

- **(B1) content closure** — per demand component k, a content row for every sector plus imports plus
  net product taxes summing to 1, *and* mining/dwellings/ag VA actually responding at their rows.
  This is precisely the principal's "spread the demand deviation across the GVA components".
- **(B2) EC symmetry** — the demand-to-potential drains must not appear on one side only.

## 3. Blockers (established, not assumed)

| blocker | status | gates what |
|---|---|---|
| §5.44 "marginal-VA-content REJECTED with prejudice", 4 reopen conditions | `w_iad` audit **cleared** (5bee283d); root-displacement **partial** (discharged for import-block changes only); `s_c` decomposition **owed**; R-A form **owed** | B1 |
| §1.-4 root-displacement analysis; HYBRID band slack 0.0396% of level, third widening prohibited (`gates/check_bk.m:100`) | **open** | any new *live* reader of `yhat_nm_dem` — which both the B2-into-imports route and B1's sector rows create |
| `psi_dw = 0` | **not a free parameter** — `au_pac.mod:1763` sets it to 0 to "break a near-unit-root chain" | the "cheap dwellings partial" is withdrawn |

Consequence: **neither structural fix can land before §1.-4 is discharged.** The programme below is
ordered accordingly.

## 4. Stage A (this pass) — `cap_rec_E`, the expenditure-side EC mirror

**What.** A new report-only accumulator carrying the expenditure-side mirror of the production-side
demand-to-potential error correction, subtracted inside `ln_Q_E`:

    cap_rec_E = cap_rec_E(-1) - phi_cap_rec*( theta_dem*yhat_nm_dem(-1)
                                            + theta_dem_nmk*yhat_nmk_dem(-1) )
    ln_Q_E    = ... + (cap_rec_E - cap_rec_E(-1))

**Why this and not the behavioural version.** The economically-right home for the drain is a
behavioural channel (excess demand over domestic capacity met by imports, or the EC moved into the
component equations). Both create a new live reader of `yhat_nm_dem` and are therefore blocked by
§1.-4. `ln_Q_E` is report-only by reference graph, so this route is BK-inert and can be measured
today. It is **staged, not final** — see §5.

**What it is honestly.** A named, visible reconciliation line, not an economic mechanism. It states
in the reported accounts what the model already does in its output determination, instead of leaving
it as an unexplained discrepancy. `ln_Q_div` is left **unchanged** so the free expenditure Divisia —
and therefore the honest `yhat_div − yhat_au` wedge diagnostic — is preserved.

**Design choices.**
- `phi_cap_rec = 1.0`, with **`phi_cap_rec = 0` reproducing the pre-change model bit-identically**
  (the `phi_mcapex_dom = 0` precedent).
- Uses the live `theta_dem` / `theta_dem_nmk` directly — never a typed copy.
- SS = 0, so SS-neutral; backward accumulator on predetermined states, so no BK surface change.

**Predicted delivery (indicative, NOT exact).** Removing the G4 row from the eps_i decomposition
would move peak `sd_gap` −0.0767 → ~−0.038. This is a partial-derivative read of the *current*
solution; `yhat_nm_dem` feeds live behaviour, so only a re-solve settles it. Measure, do not assume.

**Falsification.** `check_bk_var` must come back **bit-identical** to the committed report — direct
evidence the change is inert on the production side. If it is not, the "report-only" premise is
wrong and Stage A must be withdrawn.

**Known property, recorded not discovered:** `cap_rec_E` is **I(1) by construction** — it integrates
a stationary gap, so it wanders in a stochastic simulation and carries a permanent level shift along
an IRF. This is the same class as `ln_Q_div`, which the `.mod` already documents as a free I(1)
accumulator that "error-corrects to nothing", so it adds no new spectral pathology; `ln_Q_E` itself
stays anchored to `ln_Q` by `theta_E` and is unaffected. Read `cap_rec_E` as a *contribution* line,
never as a gap.

### Stage A — MEASURED RESULT (2026-08-04, all numbers from re-runs at the post-edit model)

**Falsifier PASSED, and more strongly than required.** All three BK reports were re-run and all three
are **byte-identical** to their pre-change versions (`check_bk_var` vs a saved copy; `check_bk_report`
and `check_bk_report_regime1` are tracked and `git diff` on both is empty), including the `yhat_au`
−0.3771% @Q8 pin. HYBRID `max|eig| = 1.088584` and full-MCE `2.216614` — identical to the post-Tier-1a
values, i.e. **zero jumper-root displacement**, so §1.-4's remaining band slack (0.0396% of level) is
fully preserved for Stages C/D. The "report-only, BK-inert" premise is confirmed, not assumed.

**Full battery.** BK 3/3 PASS (byte-identical) · `check_identities` (1)-(3),(6) PASS, id6 = 5.679e-11 ·
`check_nl` PASS (its report moves only in dims 411→412 / 655→656 and round-off at 1e-13–1e-15; every
verdict unchanged) · Check H weight closure **10/10 PASS** incl. the (h) and (j) equation-hash guards ·
Check E structural claims PASS · `find_dead_names` 0/0/0 · `export_model_object` + `model_facts --check`
**FRESH**, dims **412 endo / 93 exo / 656 param**, `phi_cap_rec` registered as param #267.

**NOT run, owed before any commit:** Tier-3 sync (needs a clean tree) · GN identity + C21 fragility ·
the C18 fan · `repin_irf` + `derive_nominal_pins`/`derive_supply_pins`. Byte-identical BK reports in
all three regimes are strong evidence no pinned quantity moved, but that is an **inference, not a
substitute** for running them.

Shock-conditional (`sd_gap_irf_decomp_report.txt`); the G4 row is now **exactly 0.0000 at every
horizon** for every shock, as designed:

| shock | E over-response, before → after | peak \|sd_gap\|, before → after |
|---|---|---|
| eps_i monetary | +42.5% → **+27.3%** | −0.0767 → **−0.0456** (−41%) |
| eps_g government | +5.9% → **−2.6%** | +0.0287 → **−0.0085** (−70%) |
| eps_c consumption | +30.5% → +30.5% | +0.1697 → +0.1697 (unchanged) |

`eps_c` is unchanged **at its peak** because that peak is impact (h=0), where G4 is identically zero —
a lagged term cannot act on impact. Expected, and it isolates the remainder: **G1 content coverage is
now the sole surviving break, and it owns the impact horizon.**

Unconditional (`sd_gap_decomp_report.txt`), all M1–M4 asserts PASS:

| statistic | pre-Stage-A (HEAD) | post-Stage-A |
|---|---|---|
| std(sd_gap) | 1.8641 | **1.3872** (−25.6%) |
| ratio to output gap | 0.754 | **0.561** |
| std(yhat_au) | 2.4717 | 2.4717 (unchanged) |
| std(yhat_E) | 3.8488 | 3.2957 |
| std(ΔD) vs ABS 0.5151 | 1.508× | **1.405×** |
| amplification std(sd_gap)/std(ΔD) | 2.663 | 1.917 |

**Against the §6 yardstick:** scale-free discrepancy/cycle is now 0.561 vs the ABS 0.509 = **1.10×**,
down from 1.65× at the start of the sd_gap programme and 1.48× after Tier-1a. The *level* is
essentially at the data. The *persistence* structure (model AR vs data white) is not yet addressed
and remains a Stage C/D question.

### Defects found and fixed en route (not part of the design)

1. **`sd_gap_decomp.m` was already failing at HEAD**, before Stage A touched anything. Its M1 control
   asserted `std(sd_gap)=2.0692`, a pre-Tier-1a value; Tier-1a (5bee283d, 2026-08-04) delivered
   1.8641 — the register's own §1.-3 figure — but did not re-pin the diagnostic. The script died at
   M1 and wrote a partial report. Now re-pinned, with the pin **selected by `phi_cap_rec`** so both
   arms stay checkable, and the re-pin history recorded inline.
2. **The evidence base for the sd_gap diagnosis is entirely outside git.** `.gitignore:19` blanket-
   ignores `*.txt`, and `sd_gap_decomp_report.txt` — which register §1.-5 cites as *the* artefact for
   the whole diagnosis — was never force-added (12 other reports were), so the baseline run this pass
   overwrote it. Following that up: **`.gitignore:212` ignores `research/` outright**, so
   `research/model_build/accounting_identities/sd_gap_2026-08-03/` has **0 tracked files** and so does **`research/open project
   issues.md` — the register itself**, which CLAUDE.md calls "the single living record". The
   2026-08-03 numbers are therefore preserved only on disk (in `SD_GAP_MEMO.md`, also untracked) and
   in the session transcript. **This may well be deliberate** — a decision to keep research out of
   git — in which case the defect is narrower: the register's evidence *pointers* read as if they
   resolve to durable artefacts when they resolve to working files. Principal's call. If research is
   meant to be durable, `git add -f` the register, the memo, and the two decomposition reports.
3. **Two different hashing conventions stamp the same file.** `model_facts.py` stamps the *git blob*
   hash (`aad94989…`); `sd_gap_decomp.m`/`sd_gap_irf_decomp.m` stamp `shasum -a 1` (`3e3594c1…`).
   A reader comparing the two stamps would wrongly conclude staleness. Not fixed this pass.

### Ripples owed by Stage A
- `sd_gap_decomp.m` M4: the G4 leg must be scaled by `(1-phi_cap_rec)` or its reconstruction assert
  fails. Same in `sd_gap_irf_decomp.m`.
- `sd_gap_decomp.m` M7 asserts *"with theta_E=0, ln_Q_E becomes character-identical to ln_Q_div"* —
  **false after this change**; the claim must be corrected, not left standing.
- M1's control assert pins `std(sd_gap)=2.0692`, a **pre-Tier-1a** value. Checked this pass.
- `au_pac.mod` comments at the `ln_Q_E` / `sd_gap` blocks.
- Dims 411→412 endo, 655→656 param. Check H (h)/(j) hash guards do **not** cover `ln_Q_E`.

## 4b. The leak, measured exactly (2026-08-04) — and the content rows that close it

**The requirement is an identity in simulation: ΔGDP-E ≡ ΔGDP-P, shock by shock, horizon by
horizon.** Data comparisons are struck from this spec's success criteria; they were never the point.

Per-component leak at the compiled parameters — market + public-services + the import routing the
`iad` block actually delivers, against 1. (`iad`/`iad_e` carry legs for c, ib, ih, g, x only —
**there is no `dln_ig` leg at all**, which is a plain defect, not a content judgement.)

| k | w_k | m_k | n_k | imp_k | sum | **leak** | w_k·leak |
|---|---|---|---|---|---|---|---|
| c | 0.5500 | 0.5279 | 0.1019 | 0.1806 | 0.8104 | **0.1896** | 0.10427 |
| ib | 0.1300 | 0.6609 | 0.0165 | 0.2409 | 0.9183 | 0.0817 | 0.01062 |
| ih | 0.0600 | 0.6609 | 0.0165 | 0.1389 | 0.8162 | 0.1838 | 0.01103 |
| gc | 0.2000 | 0.2954 | 0.5817 | 0.0960 | 0.9732 | **0.0268** | 0.00537 |
| gi | 0.0400 | 0.6609 | 0.0165 | 0.0000 | 0.6773 | 0.3227 | 0.01291 |
| x | 0.2500 | 0.3388 | 0.0367 | 0.2972 | 0.6727 | **0.3273** | 0.08182 |

**Total leak 0.226014 per unit of demand growth, against an unrouted GVA weight of 0.232100.** The
leak *is* the mining+dwellings+agriculture share; nothing else is going on. The `gc` row is the
identifying control — smallest leak (0.0268), smallest IRF discrepancy (−2.6% post-Stage-A).

**Content rows now derived from data** (`data/build_io_bridge.m`, extended this pass — this is the
register's owed `s_c` decomposition generalised to every component). The five industry groups
`mining | agriculture | pubserv | dwellings | market` are **asserted** to partition all 115
industries, and the partition's market/pubserv rows **reproduce the independently-derived `m_k`/`n_k`
to 1e-12** — same object, so these are not a new calibration. Dwellings = `NONMARKET_CODES \
PUBSERV_CODES` (ownership of dwellings + real estate): inside `w_qn_nmk`'s VA share but outside
`pubserv_pos`, which is what `n_k` is built on — so dwellings content is genuinely missing from the
routing, not double-counted.

| per $ | market | pubserv | **mining** | **dwellings** | **agric** | imports+tax | Σ |
|---|---|---|---|---|---|---|---|
| c | 0.5357 | 0.0818 | 0.0113 | **0.1766** | 0.0227 | 0.1719 | 1.0000 |
| ib | 0.6707 | 0.0132 | 0.0184 | 0.0000 | 0.0090 | 0.2887 | 1.0000 |
| g | 0.2998 | 0.5817 | 0.0059 | 0.0005 | 0.0041 | 0.1080 | 1.0000 |
| x | 0.3438 | 0.0295 | **0.4114** | 0.0092 | 0.0362 | 0.1700 | 1.0000 |

Two rows dominate and both are economically the obvious ones: **41% of an export dollar is mining
VA** (resource exports) and **17.7% of a consumption dollar is dwellings VA** (imputed rent).

**Basis conversion is required — do not paste these into the `.mod`.** The CSV is
nominal-basic-price; compiled `m_c = 0.5279` vs CSV `0.5357` is the weight-closure rescale. Level
closure `Σ_k w_k·content_k = GVA share` implies: mining **×1.0306**, dwellings **×0.9325**,
agriculture **×0.8734** (market ×0.9801 and pubserv ×1.0765 recover the existing convention). All
within ±13%, so the closure does not require violent recalibration.

## 4c. Stage D-1 — the export content split (implemented 2026-08-04)

**Finding that reframed the whole export leak.** `dln_x_res = eta_xm*(dln_Q_m − g_qm)` ([:3452](../../dynare/au_pac.mod))
means causality already runs **mining → resource exports**, i.e. §5.44's price-rationed-supply ruling
is already in code. So mining does **not** need a demand accumulator, and routing export demand into
mining VA would create exports→mining→exports circularity.

What was actually wrong: `dln_Q_nm_dem` applied the **total-export average** `m_x = 0.3388` to the
whole export leg, when the demand-driven part of exports (RER `b3_x*s_gap`, world activity
`b2_x*yhat_us`) is economically **non-resource**. From the I-O partition:

| per $ | market | pubserv | mining | dwell | agric | imp+tax |
|---|---|---|---|---|---|---|
| x (was used) | 0.3438 | 0.0295 | 0.4114 | 0.0092 | 0.0362 | 0.1700 |
| xres | 0.1639 | 0.0054 | **0.7497** | 0.0000 | 0.0012 | 0.0798 |
| xnr | **0.5333** | 0.0549 | 0.0550 | 0.0188 | 0.0730 | 0.2651 |

The 41% mining content of exports is **entirely** the resource part. Market content of a
demand-driven export change is **0.5255, not 0.3388 — a 55% understatement.**

**Implementation.** Both `dln_Q_nm_dem` and `dln_Q_nmk_dem` now route exports as
`w_x*(w_x_res*m_xres*(dln_x_res−g_x) + (1−w_x_res)*m_xnr*(dln_x_nonres−g_x))`. The `*res` legs are
typed from the I-O partition (basis-rescaled by the same s_m/s_n as `m_x`/`n_x`); **the `*nr` legs
are DERIVED as residuals**, so `w_x_res*m_xres + (1−w_x_res)*m_xnr ≡ m_x` exactly and Check H (a)/(b)
closure is preserved bit-exactly. Typed values miss by ~1.1e-05 against (a)'s 1e-9 tolerance, so the
derivation is load-bearing, not stylistic. Setting `m_xres = m_x` reproduces the prior model
bit-identically. Because `w_x_res*dln_x_res + (1−w_x_res)*dln_x_nonres ≡ dln_x`, the split is a pure
**reallocation** — total export contribution unchanged.

**Two structural claims corrected** (both were falsifiable and both became false): `dln_x_res` /
`dln_x_nonres` were commented "Both reporting-only" and are now LIVE inputs to the production
identity; `eta_xm` was commented "(reporting-only)" and is now live too.

**`eta_xm` is now identity-restricted and deliberately NOT changed in this edit.** For the mining VA
moved by a resource-export change to match its expenditure counterpart,
`eta_xm = w_qn_m/(w_x*w_x_res*mn_xres) = 1.19`; compiled is 1.0, leaving ~16% of the mining leg
unmatched. (An earlier figure of 1.11 in this session used `mn_x`, the total-export average, and was
superseded by the resource-specific row; a still earlier 2.17 additionally double-counted `w_x_res`
and was simply wrong.) It is a separate behavioural decision and must be measured on its own.

### Stage D-1 measured result

| shock | at start | after Stage A | after export split |
|---|---|---|---|
| eps_i monetary | +42.5% | +27.3% | **+22.2%** |
| eps_c consumption | +30.5% | +30.5% | +30.5% |
| eps_g government | +5.9% | −2.6% | −2.6% |

peak `|sd_gap|` eps_i: −0.0767 → −0.0456 → **−0.0394**. All (B)/(C)/(D) reconstructions exact at 1e-18.
`check_bk_var` PASS, SS residual 4.441e-16.

**⚠ IRF pins MOVED — repin is now required, not optional.** `yhat_au` peak −0.3771% → **−0.3947%** @Q8
(monetary transmission ~4.7% stronger, because more of the export decline now lands in market VA).
This is the first change in the programme to move a pinned quantity.

**`eps_c` unchanged is diagnostic, not disappointing:** a consumption shock's impact wedge is
consumption's OWN leak — `dw_c = 0.1766`, dwellings — not exports. Dwellings is now unambiguously the
largest remaining item.

### ⚠ Stage D-1 FAILS the HYBRID BK gate and is DISABLED (2026-08-04)

The split passes VAR and full-MCE but **fails HYBRID**:

| | max\|eig\| |
|---|---|
| post-Stage-A (baseline) | 1.088584 |
| **with the export split ON** | **1.089146** |
| band ceiling | 1.089022 |

Displacement **+0.000562 = +0.0516% of level** against **0.0402%** of remaining slack — over by
1.24e-4. Full-MCE unchanged at 2.216614, VAR passes. So this is specifically the `beta_uip` jumper
root: **the register §1.-4 class, exactly as pre-registered.**

**Mechanism (now identified, not speculated).** The split makes `dln_x_res` live, and
`dln_x_res ≡ eta_xm*(dln_Q_m − g_qm)`, so `yhat_nm_dem` acquires a **new read of mining output**,
which propagates through the `pQ`/`n`/`ib` readers into the UIP jumper. A third band widening is
prohibited (`gates/check_bk.m:100`) until §1.-4 is done, so the split is **disabled, not re-banded**.

**Disable mechanism.** Setting `m_xres = m_x` (and `n_xres = n_x`) makes the derived residual return
`m_xnr = m_x`, so both accumulators collapse to the pre-split form and the `dln_x_res` coefficient
`(m_xres − m_xnr)` is **exactly zero** — no Jacobian entry, no coupling, bit-identical. The switch
built into the design at implementation time is what made this a two-line revert.

**This is a positive result for §1.-4, not just a setback.** It is the first *quantified* measurement
of what a new demand-side reader costs on the jumper root (+0.0516% for a mining-output read), and it
is reproducible by flipping two parameters. That is exactly the evidence §1.-4 needs. **Consequence:
§1.-4 is no longer a nice-to-have — it is the hard gate on every remaining item in this programme**,
including dwellings (D-3), which will create a comparable new reader.

**Bug caught during D-1 (recorded because it will recur):** the first attempt de-drifted `dln_x_res`
and `dln_x_nonres` as if they were level-form growth rates and broke the steady state (`ss=0`).
`dln_x_res` is **already deviation-form with SS=0**; `dln_x_nonres` mixes bases and has
SS=`g_x/(1-w_x_res)`. The live form is written in pure deviations and avoids `dln_x_nonres` entirely.

## 4d. Stage D-3 — the consumption rent/non-rent VA split (2026-08-04, gates cleared)

`dw_c = 0.1766` of every consumption dollar is dwellings VA = rent. Rent is proportional to the
predetermined dwelling stock, so the *marginal* dwellings content of a consumption *change* is ~0
even though the *average* is 17.7%. The model routed 17.7% of every consumption fall to a sector
that correctly cannot respond. Implemented as
`w_c*( m_cnr*(dln_c-g_c) + s_crent*(m_crent-m_cnr)*dln_k_dw )`, with `m_crent`/`n_crent` **derived
residuals** so `s_crent*m_crent + (1-s_crent)*m_cnr ≡ m_c` exactly — Check H (a)/(b) untouched,
which is what distinguishes it from the blanket rescale §5.44 rejected.

**Full battery run and passed this pass** (it was owed; the model's behaviour changed, unlike
`1124cedf`): BK 3/3 · `check_identities` (1)-(3),(6) · `check_nl` · Check H 10/10 · Check E ·
`find_dead_names` 0/0/0 · `check_gn_residuals` (identity closes at 1.11e-16; the three
above-threshold blocks are the standing state — no PAC coefficient was touched, so GN is invariant
by construction) · C21 fragility · C18 fan (pin inside the 16–84 band) · `repin_irf` with
`derive_nominal_pins` 4/4 and `derive_supply_pins` both re-deriving independently and agreeing.

## 4e. The `iad` import-side mirror (2026-08-04) — Task 4.2, and the largest remaining lever

Having split consumption's VA content, its **import** content was left on the wrong basis for the
symmetric reason: `iad`/`iad_e` applied the *average* consumption weight to the whole deviation,
but the marginal consumption dollar is non-rent and imputed rent is nearly pure domestic VA. From
the same five-sector I-O partition:

| per $ of consumption | import + net product tax |
|---|---|
| total (`leak_c`) | 0.171851 |
| non-rent (`leak_cnr`) | 0.209293 |
| rent (**derived residual**, `leak_crent`) | 0.037187 = 21.6% of average |

so non-rent consumption is **1.2179×** as import-intensive as the average dollar.

**Form: a pure ratio pair, deliberately not a re-basing of `mu_iad_*`.** The `w_iad` audit rules the
AU re-basing of wp1044's `mu_j` not promotion-grade and requires both twins to move together. A
*ratio* carries no French-vs-AU level content — it says only which HFCE lines move at the margin,
which is a composition fact and applies to the energy twin identically. **Both twins moved in this
edit**, as that audit requires. Applying the same ratio to the energy twin assumes rent's
energy-import share equals its total-import share; disclosed in the `.mod`, no AU energy ×
rent/non-rent split exists in-repo to do better.

**The average is preserved exactly.** `q_iad_crent` is a derived residual, so
`s_crent*q_iad_crent + (1-s_crent)*q_iad_cnr ≡ 1`. Measured under a uniform +1% in every demand
component:

| configuration | horizon | iad | iad_e | total `dln_m` elasticity |
|---|---|---|---|---|
| disabled (q=1) | impact / LR | 1.000000 | 1.000000 | 1.000000 |
| live | impact | 1.090926 | 1.154592 | 1.094109 |
| live | **long run** | **1.000000** | **1.000000** | **1.000000** |

The long-run elasticity — the one the BGP and the expenditure identity actually require — is
preserved to machine precision in both twins. The impact rise is the intended reallocation.

⚠ **A reader will reach for the `.mod` tripwire at the `mu_iad_*` block ("the identity closes iff
the import elasticity is 1") and conclude this breaks it.** It does not, and the distinction
matters: that test assumes a uniform +1% in *every* component including rent, which is precisely the
counterfactual this split says is impossible on impact (rent tracks a predetermined stock). The
requirement binds in the long run, where it holds exactly. The empirical check is the one that
settles it, and it improved sharply — see below. Note also that the audit's quoted 1.051580 /
0.056530 figures are **pre-Tier-1a**: `5bee283d` re-linearised both twins as derived shares, and the
disabled configuration now returns exactly 1.000000 for each.

### Measured delivery — the whole programme

E over-response at the `yhat_au` peak:

| shock | at start | Stage A | + consumption VA split | **+ `iad` import split** |
|---|---|---|---|---|
| eps_i monetary | +42.5% | +27.3% | +10.2% | **+6.2%** |
| eps_c consumption | +30.5% | +30.5% | +7.5% | **+2.3%** |
| eps_g government | +5.9% | −2.6% | +1.1% | **+2.3%** |

peak `|sd_gap|`: eps_i −0.0231 → **+0.0194** (sign flips — slight over-correction at h=18, still
+6.2% under-corrected at the `yhat_au` peak); eps_c +0.0491 → **+0.0150** (−69%). All (B)/(C)/(D)
reconstructions exact at 1e-18. Unconditional `std(sd_gap)` 1.8641 (HEAD) → **1.2624**, ratio to the
output gap 0.754 → **0.434**.

**eps_g worsening +1.1% → +2.3% is real and reported as such**, not smoothed over: `gc`'s own import
weight is unchanged, but the consumption response *inside* a government shock now carries higher
import content. It is the smallest wedge and is now oscillating around zero at ~2% magnitude
(+5.9 → −2.6 → +1.1 → +2.3), which is the resolution floor of this exercise rather than a trend.

**Stability cost: none.** HYBRID `max|eig|` 1.088647 → **1.088646** — the import block sits outside
the UIP loop and a stronger import response is very slightly *stabilising*. See
`ROOT_DISPLACEMENT_RULING.md` §3.

## 4f. Export split — the recorded mechanism was FALSE; still disabled

Task 3's candidate 1 (drive the resource correction off mining **potential** `ln_QN_m` rather than
mining **output** `dln_Q_m`) was implemented and **did not reduce the displacement at all**:
`max|eig| = 1.089225` either way, identical to six decimals. Pursuing that led to the finding that
the correction term costs *exactly zero* and the entire cost is the `m_xnr` re-loading of `dln_x`
(+55%), which is expensive because `dln_x` is exchange-rate-driven and `s_gap` is the jumper's own
state. Full argument, both measurements and the ruling: **`ROOT_DISPLACEMENT_RULING.md`**.

`dln_x_res_cap` is **kept** — capacity is the channel Check H (a) closure is built on, and the
mining-gap part of the old driver did no work (mining GVA is 0.0000 at every horizon under eps_i).
It is simply not, as hoped, cheaper. The split itself **stays disabled**: it fails the band as
written, and a third widening is prohibited pending an adjudication that is the principal's.

## 4g. Task 4.3 — the missing `dln_ig` import leg: correct, measured, and DEFERRED

`iad`/`iad_e` carried legs for c, ib, ih, g(=GFCE) and x only. General-government GFCF — `w_gi` =
0.04 of GDP — had an import content of **exactly zero**, while the demand accumulators have always
routed it at the business-investment VA content. A plain omission, and it shows as the largest
per-dollar leak of any component (0.3227 vs 0.0817 for `ib`).

Built with the mirror content `mu_iad_ib`, in **both twins**, added to both the normaliser and both
equations so self-normalisation survives (long-run uniform elasticity re-measured at exactly
1.000000000 in each twin). Gates: BK 3/3 PASS, HYBRID 1.088646 → 1.088647.

**It makes the identity worse, and that is the finding.**

| criterion | before | after |
|---|---|---|
| eps_i E over-response | +6.2% | **+7.4%** |
| eps_c | +2.3% | **+3.4%** |
| eps_g | +2.3% | **+2.6%** |
| weighted \|error\| of model vs I-O import contents | 0.05592 | **0.04130** (−26%) |
| `ig` row's own content error | −0.2409 | **−0.0099** |

Both directions are real. `iad` is a **self-normalising** index — weights are `mu_j*w_j/N` and must
sum to 1 — so adding a leg raises `N` and dilutes every other weight (consumption's implied content
0.2200 → 0.2113, exports' 0.2972 → 0.2850). Those are moves *toward* the I-O, but the identity does
not close against the I-O; it closes against the model's own rescaled VA basis with
mining/dwellings/agriculture still unrouted, where a lower import content means a **larger**
per-dollar leak. The shocks that define the success criterion move consumption and exports, not `ig`.

Stated plainly: **the identity was closing partly because `ig`'s missing import content was being
carried by an inflated consumption weight** — error cancellation of exactly the kind the `w_iad`
audit condemns, and this leg is what exposes it. `phi_iad_ig = 0` (disable switch verified
bit-identical); it should land **with** the Stage D content closure, which removes the leak the
inflated weights are standing in for.

**Recorded separately because it is the largest single content error in the table and is not this
leg's doing:** exports carry a model import content of **0.2850 against an I-O 0.1700 (+68%)**, in
the *over*-importing direction. It partly masks the export VA-content leak that Stage D-1 exists to
close, so the two must be assessed together.

## 4h. Task 4.5 — `eta_xm` re-derived; three caveats, no change made

`eta_xm` is currently **numerically inert** (the export split is disabled, so its coefficient is
exactly 0); it is live in the reference graph only. Re-deriving as instructed:

- The restriction `eta_xm = w_qn_m/(w_x*w_x_res*mn_xres)` reproduces **1.19 only on one basis
  pairing** (chain-volume `w_qn_m` = 0.1180 with `mn_xres` rescaled by `s_mn` = 1.0306). Across the
  four defensible pairings it spans **1.176 – 1.227**. It is a ±2% band, not a 3-s.f. number.
- **A third, independently-built value exists and disagrees:** `data/io_bridge_coefficients.csv`
  carries `eta_xm = 1.129398` from `build_io_bridge.m:110` as `mining_exports/mining_va_direct`.
  That is a *different object* — a level ratio `X_res/VA_m`, not `VA_m/(X_res*mn_xres)` — so the two
  are not competing estimates of one quantity and must not be averaged or cross-checked. Nothing
  reads the CSV value.
- **The restriction is not a behavioural elasticity.** It exceeds 1 only because `mn_xres` < 1, so
  closing the accounting needs a larger export move per unit of mining VA. Imposing it would make
  resource export volumes over-respond to mining output by ~19% as a behavioural matter, which no
  estimate supports. Under the coefficient policy this is an identity-closure device, not a theory
  target, and belongs with the split's adjudication rather than imposed alongside it.

## 4i-CORRECTED. The variance lens was wrong; Stage D content closure IS the target.

⚠ **The scoping below (kept for the record, struck as a conclusion) ranked shocks by their share of
unconditional `sd_gap` VARIANCE and concluded "content closure is not the binding constraint". That
conclusion is WITHDRAWN.** Variance share is a function of the calibrated `stderr`; it measures how
much a shock moves the unconditional wedge, not whether the accounting closes for it. The
requirement is an identity **shock by shock, horizon by horizon**, so shock size is irrelevant —
and every metric that matters is scale-free, so `stderr` cancels out of the ranking entirely.

**The census that should have been run first.** `sd_gap_irf_decomp.m` now runs over **all 93
shocks** (86 with nonzero `stderr`), with the (B)/(C)/(D) reconstruction asserts firing for every
one — so the identity algebra is verified across the whole shock space, which it never was. Ranked
by `max_h |sd_gap(h)| / max_h |yhat_au(h)|`:

> **2 of 76 shocks that actually move output close the identity to within 1%.**
> (A further 10 have no output effect at all and are trivially closed.)

**Ranking by the largest GROSS group is misleading and was corrected.** G1 is the biggest row
almost everywhere *by construction* — `(1-m_k-n_k)` is 0.12–0.63 per component — and G2 offsets
most of it, because import content is part of what G1 leaves uncovered. At the `eps_i` peak
G1 = −0.0731 and G2 = +0.0568, netting to −0.0163. The identity requires
`G1+G2+G3a+G3b+G4+G5+G6 = 0`, so the informative question is **which absorber fails**. Re-grouped
net, and then split by which side leads:

| net mechanism | open shocks | worst |
|---|---|---|
| **content, G1-LED (exports)** | **49** | eps_w 180% · eps_pQ_nm 136% · **eps_x 102%** · eps_pcom 97% · eps_s 64% |
| G3a mining+ag VA | 10 | eps_y_ag 121% · eps_q_m 118% · eps_ag 118% |
| G3b dwellings VA | 9 | eps_q_dw 110% |
| **imports, G2-LED (no substitution)** | **6** | **eps_m_e 265%** · **eps_m_ne 183%** · eps_pg 48% |

**Two distinct root causes, both first-order:**

**(i) Export content under-routing — 49 of 74 open shocks.** Uncovered content per export dollar
is **0.625**, by far the worst of any component (consumption 0.370, govt consumption 0.123). Any
shock that moves exports leaves ~62% of the move unrouted to any sector. `eps_s` is the clean
illustration: at h=2 exports contribute +0.3663 pp, G1 = +0.2311, G2 only −0.0909. **This is
exactly what the disabled export content split fixes**, so the §1.-4 band adjudication gates the
single largest mechanism in the model — not a side issue.

**(ii) Imports move with no domestic-VA counterpart — the two most extreme failures.** `eps_m_ne`
at impact: `-w_m*ln_m` = **−0.2185**, every demand component **0.0000**, `iv_gap` **0.0000**,
`yhat_au` **−0.0000**. Imports rose, nobody bought them, nothing was displaced. That is an
accounting impossibility: an autonomous import rise must be matched by a fall in domestic VA
(substitution), a rise in some final demand component, or inventory accumulation. The model has
the import response (`gamma_m_ne = −0.40` on relative price) but **no import-substitution channel
into domestic VA at all**. This was never on any task list.

Three consequences that change the plan:

1. **`eps_x` sits at 102% and is G1-dominated.** That is direct evidence for the export content
   split at far greater weight than the `eps_i`-based measurement ever showed — `eps_i` only moves
   exports second-hand. The split is band-blocked, which makes the §1.-4 adjudication the gating
   item for the largest mechanism, not a side issue.
2. **The import shocks are the single worst pair in the model** (`eps_m_e` 265%, `eps_m_ne` 183%,
   both G2). An import shock moves `w_m*dln_m` on the expenditure side with no matching VA move.
   Nothing in the programme so far has touched this and it was never on the task list.
3. **Price/wage shocks dominate the G1 tail** (`eps_w` 180%, `eps_pQ_nm` 136%, and the whole
   `eps_pm_*`/`eps_pi_*`/`eps_i_us` block at 50–66%). These are nominal shocks whose real
   expenditure and VA responses diverge — a class the content-routing design was never tested on.

**What survives from the original prioritisation:** Stage A (G4, closed), Stage E (G5, closed), and
the consumption content split all remain correct and are unaffected — they closed real breaks. What
does not survive is the *ordering* of what remains, and the claim that Stage D was the wrong move.

---

## 4i (superseded reasoning, retained). Stage D scoped on variance shares

Going at Stage D directly, the first step was to measure where the wedge actually is at the
*current* model rather than design against the pre-Stage-A attribution. That measurement
**re-prioritised the whole remaining programme**.

`sd_gap_decomp.m`'s own M5 says the unconditional `sd_gap` variance sits almost nowhere near the
shocks this programme has been tuned on. The shock list in `sd_gap_irf_decomp.m` was extended
accordingly (it carried only `eps_i`/`eps_c`/`eps_g`):

| shock | variance share | E over-response | dominant group |
|---|---|---|---|
| eps_pcom | 32.1% | +36.9% | — |
| eps_m_ne | 22.8% | +20.3% | — |
| eps_cn | 8.1% | +34.5% | — |
| eps_s | 7.2% | +63.8% | — |
| **eps_q** | 7.2% | **−117.6%** | **G5 = 99.9%** |
| **eps_q_m** | 5.0% | **−117.6%** | **G3a = 99.9%** |
| **eps_ag** | 1.4% | **−117.6%** | **G3a = 99.9%** |
| eps_i | *not in the top 15* | +6.2% | G1/G2 |

**`eps_i` does not reach the top 15.** `MARGINAL_SPEC_v2.md` item 16 recorded the identical
mis-targeting a day earlier ("eps_i is 3.6% of sd_gap variance; dominant drivers eps_pcom 23.5%,
eps_m_ne 16.9% untouched") and it was not actioned; recorded again here so it is not missed twice.

**The decisive finding: for the three −117.6% shocks, G1 (content) and G2 (imports) are ~4% each
and cancel.** The break is not content coverage. It is that sector output moves with **no
expenditure counterpart at all** — the identical E/P ratio (−0.176) across three unrelated shocks
is the signature of a structural hole, not a calibration error. **Stage D's content-closure
apparatus would not touch any of it.**

## 4j. Stage E — `sup_rec_E`, the IS-residual expenditure counterpart (LANDED)

⚠ **A falsifiable comment was wrong and is corrected.** The `ln_Q_div` note described `eps_q` as
"supply-driven VA". It is not: `eps_q` is the **E-SAT IS residual**, declared in the
**'Private demand'** shock group and entering `yhat_nm` alongside the domestic demand aggregate
`yhat_dom`. It is *unexplained demand*. That mis-labelling is why this sat unfixed as a "supply"
problem. `eps_nmk` is its non-market twin.

A demand residual **is** expenditure by construction — the model simply does not say which
component moved. It reaches the realised identity gap as `+w_qn_nm*eps_q` and so raises GDP-P,
while the expenditure accumulators, built from named components only, never see it. Booking it on
the expenditure side states an accounting fact.

    sup_rec_E = phi_sup_rec*(w_qn_nm*eps_q + w_qn_nmk*eps_nmk);      // pure LEVEL term, SS=0, I(0)
    ln_Q_E    = ... + (sup_rec_E - sup_rec_E(-1));

Unlike `cap_rec_E` this is **I(0), not I(1)** — what it mirrors is itself I(0), so it adds no new
spectral object. `phi_sup_rec = 0` reproduces the prior model bit-identically.

**Falsifier PASSED as strongly as Stage A's.** All three BK reports came back **byte-identical** —
the report-only/BK-inert premise is confirmed, not assumed. Pins unmoved (`yhat_au` −0.4374% @Q9,
HYBRID −0.4419%, MCE −0.4541%).

| | before | after |
|---|---|---|
| eps_q E over-response | −117.6% | **−0.1%** |
| G5 row, every horizon | −0.3123 pp peak | **0.0000** |
| unconditional std(sd_gap) | 1.2624 | **1.2100** |
| ratio to output gap | 0.434 | **0.416** |

Every other shock is bit-identical — the change is surgical.

**Scope deliberately narrow.** This covers `eps_q`/`eps_nmk` only, where the counterpart is
definitional. It does **not** cover `eps_q_m`/`eps_ag` (G3a), which are genuine supply shocks
(`q_m_gap` is a supply AR around capacity; ag is weather). Their honest counterpart is
**behavioural** — a mining or farm output change must appear as exports or inventories — and
booking a reconciliation line for them would paper over a missing channel rather than state a fact.

**G3a is now the largest single identified break in the model**, and the mechanism is already
located: `ln_x_eq` reads mining **capacity** `ln_QN_m` but not mining **output**, which is exactly
why an `eps_q_m` output-gap shock moves no exports. Machinery partly exists (`w_x_ag = 0.10`,
`dln_x_res`). ⚠ It is an export-side channel, and `ROOT_DISPLACEMENT_RULING.md` §3 shows export
legs are the *dearest* class on the jumper root — so it lands behind the same band adjudication as
Stage D-1.

### Ripples paid
`sd_gap_decomp.m`: M2 recursion gains `d(sup_rec_E)`; a 14th Level-A leg `E1_suprec` (M3 would not
otherwise reconstruct — it failed at 1.28e-02 first); M1 control re-pinned 1.2624 → 1.2100.
`sd_gap_irf_decomp.m`: G5 scaled by `(1-phi_sup_rec)`, mirroring G4's `(1-phi_cap_rec)`.

## 4k. Stage F — the import-substitution channel: built, measured, BAND-BLOCKED

The G2-led break (`eps_m_e` 265%, `eps_m_ne` 183% — the two worst shocks in the model) has a
single cause: **the model has no import-substitution channel into domestic VA**. It has the import
*response* (`gamma_m_ne = −0.40` on the RER, plus `eps_m_ne`) but nothing that makes domestic
production fall when imports displace it.

**The object is already cleanly separable in the model.** `ln_m_ne_eq = beta_m_ne*ln_d_iad_ne +
(relative-price terms)`, so import **penetration**

    m_pen_ne = ln_m_ne_level − beta_m_ne*ln_d_iad_ne        (SS = 0; both accumulators are SS = 0)
    d_pen_ne = dln_m_ne − beta_m_ne*iad  ≡  b0_m_ne*m_ne_gap(−1) + b1_m_ne*dln_m_ne(−1) + eps_m_ne

is exactly "imports relative to the demand they serve", and its flow reduces **identically** to the
non-demand terms. Written in the subtracted form deliberately — it stays correct if the import
equation is re-specified; the expanded form would silently stop matching.

**The coefficient is one, and it is an identity, not a calibration.** Switch $1 of spending from a
domestic to an imported good: final demand unchanged, M up $1, GDP-E down $1. On the production
side the domestic good is not made, so its domestic VA (~0.63) is lost *and* its intermediate
imports (~0.37) are not bought — net imports rise 0.63 and domestic VA falls 0.63. One-for-one
against the **net** import change, which is what `w_m*dln_m` measures. Routed entirely to market VA
(imports compete with tradeables; non-market is public health/education/administration).

It is **zero under a pure demand shock** (imports then rise exactly with `iad`), so it does not
disturb the shocks that already close.

### ⚠ FAILS the HYBRID band — and the mechanism probe sharpens the §1.-4 rule

| | max\|eig\| | vs OFF |
|---|---|---|
| OFF (`phi_msub = 0`) | 1.088646 | — |
| **ON** | **1.089327** | **+0.000681 = +0.0625% of level** |
| ON, `gamma_m_ne = gamma_m_e = 0` | 1.088505 | **−0.000142** |
| ON, `b0_m_ne = b0_m_e = 0` | 1.088612 | −0.000034 |
| ON, `b1_m_ne = b1_m_e = 0` | 1.089349 | +0.000702 |

Band ceiling 1.089022 with 0.0345% of slack; VAR and full-MCE both PASS. Displacement is **larger
than the export split's +0.0532%**.

**The entire cost is the `s_gap` content of the import ECM target.** Sever `gamma_m_*` and the
channel becomes net *stabilising*; the own-lag read costs nothing. Decisively: **this term's algebra
is purely predetermined** — the bracket reduces to two lagged states and a shock — so *being lagged
does not make a read cheap*. What matters is whether the read variable is coupled to the UIP loop.
Third independent confirmation of the rule, after the export `b3_x` probe and the mining
output-vs-capacity pair.

**No cheaper formulation and no report-only shortcut.** Routing only the non-RER part would drop
the relative-price substitution that is the whole point. And unlike Stages A and E, the missing
information is on the **production** side — GDP-E is already correct here (imports really did rise)
— so booking a reconciliation line in `ln_Q_E` would be wrong, not merely staged.

**`phi_msub = 0`**, disable verified bit-identical.

## 4l. Consequence: the band ruling is the sole blocker on the rest of the programme

Three items now remain, and **all three are FX-coupled demand-accumulator reads**:

| item | mechanism | open shocks | cost | status |
|---|---|---|---|---|
| export content split | content G1-LED | 49 | +0.0532% | band-blocked |
| import substitution (Stage F) | imports G2-LED | 6 (incl. the 2 worst) | +0.0625% | band-blocked |
| G3a mining/ag export channel | G3a | 10 | not yet built; export-side, so predicted dear | owed |

Together the two measured ones are **+0.116% against 0.0345% of remaining slack**. There is no
route to closing the identity for 65 of the 74 open shocks that does not go through the §1.-4 band
adjudication. That is no longer one blocker among several — it is *the* blocker.

## 5. Stages B–D (not this pass)

- **Stage B — §1.-4 root-displacement analysis.** Why demand-side reader changes move the
  `beta_uip` jumper root. Gates everything below. Existing machinery:
  `evidence/gapfix/sweep_pqn_loopgain.m`.
- **Stage C — B2 behavioural.** Move the capacity drain into a real channel and retire `cap_rec_E`
  to zero. Requires Stage B.
- **Stage D — B1 content closure.** Five sector content rows + imports + net product taxes summing
  to 1 per component, with mining/dwellings/ag demand-fed at their rows. Requires Stage B, the `s_c`
  decomposition, and the R-A form per §5.44. Two things will **not** close and should be budgeted as
  a residual on the order of the ABS's own 0.5151: resource exports (price-rationed supply,
  `b_xres=0`, §5.44 final bullet) and the missing taxes-less-subsidies row.

## 6. Yardstick

ABS 5206, 1993Q2–2026Q1: published statistical discrepancy std **0.5151**% of GDP, **ACF(1) =
−0.009 (white)**. Model at HEAD: std(sd_gap) per the Tier-1a record **1.8641**, AR(0.90). Target is
not zero — it is the ABS's own order of magnitude, with the persistence structure closed as well as
the level.

---
<!-- model-sha1: f0879baadecf6f02d505c513568e07d779c97172 | repo-head: 1124ced | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

## 4m. Tasks 1 + 2 LANDED, and Stage G — the session that followed the band adjudication

Everything below is measured at the model stated, on re-runs. Nothing is committed; the tree is dirty.

### The combined displacement was measured, not extrapolated

The handoff warned that Tasks 1 and 2 are not additive to assume. Both edges carry exact disable
switches, so all four configurations came off **one compile**
(`probe_combined_displacement.m` → `combined_displacement_probe.txt`, REGIME=2, object =
`oo_.dr.eigval`):

| configuration | max\|eig\| | disp vs OFF | % of level | n_exp / nsfwrd |
|---|---|---|---|---|
| OFF / OFF (committed) | 1.088646105 | — | — | 3 / 3 |
| export split ON | 1.089225264 | +0.000579159 | +0.0532 | 3 / 3 |
| import substitution ON | 1.089326686 | +0.000680581 | +0.0625 | 3 / 3 |
| **both ON (landed)** | **1.089897579** | **+0.001251474** | **+0.1150** | 3 / 3 |

Sum of parts +0.001259740; measured combined +0.001251474; **cross-term −8.3e-06 = −0.66% of the
sum**, i.e. very slightly *sub*-additive. `bk_ok` holds at every configuration, which is what
determinacy actually requires; the ruling's measured determinacy margin runs to 1.1183, so this
consumes ~4% of it. `EIG_PIN.R2` re-pinned 1.088646 → **1.089898**, with the measurement in the
pin history. `EIG_PIN.R1` unmoved (2.216626669, drift +3.0e-07).

### Task 1 + Task 2 — the identity census, before and after

76 shocks that move output, ranked by `max_h |sd_gap(h)| / max_h |yhat_au(h)|`:

| shock | before | after | shock | before | after |
|---|---|---|---|---|---|
| **eps_m_e** | 264.8% | **8.1%** | eps_pcom | 96.9% | **13.6%** |
| **eps_m_ne** | 183.2% | **10.1%** | eps_s | 63.8% | **14.0%** |
| **eps_w** | 180.4% | **17.3%** | eps_i_us | 63.8% | **14.0%** |
| **eps_pQ_nm** | 136.2% | **13.6%** | eps_pm_e | 58.4% | **10.1%** |
| **eps_x** | 102.2% | **21.4%** | eps_tau_GST | 57.4% | **12.1%** |

Distribution over all 76: mean **40.9% → 18.2%**, median 22.9% → 12.9%, shocks above 50%
**21 → 6**, above 20% 41 → 15. The two named worst shocks in the model fell by 257 and 173
percentage points.

### ⚠ std(yhat_au) rose 20% and that is the channel working, not an artefact

`sd_gap_decomp`'s M1 control reported `std(sd_gap)` 1.2100 → 0.4549 as designed, but also
`std(yhat_au)` 2.4717 → 3.5424. That second move is a first-order model property and was measured
rather than reported as a side effect (`probe_yhat_volatility.m` → `yhat_volatility_probe.txt`;
analytic, MA-accumulated on the REGIME=0 transition, so free of the M1 harness's single-draw noise
— hence different levels, same story):

| configuration | std(yhat_au) | std(sd_gap) | ratio |
|---|---|---|---|
| OFF / OFF | 2.8169 | 1.1817 | 0.4195 |
| export split ON | 3.1306 | 0.8890 | 0.2840 |
| import substitution ON | 2.9537 | 0.7238 | 0.2450 |
| **both (landed)** | **3.3847** | **0.4522** | **0.1336** |

+20.2% overall, +11.1% from the export split and +4.9% from substitution. The movers are exactly
`eps_pcom` (+20.1% of total VAR), `eps_m_ne` (+12.0%), `eps_s`, `eps_cn` — **the shocks that
previously moved imports or exports with no domestic-VA counterpart at all**. The shock `stderr`s
were calibrated in a model where an autonomous import surge displaced nothing, so their variance
now lands in output. That is a re-estimation question, recorded in the `sd_gap_decomp.m` pin
history so it is not later read as unexplained drift.

### Two latent defects in the diagnostics, both surfaced by landing the changes

1. **Both decomposition scripts read the wrong export driver.** `G1x` read `dln_x_res` (mining
   OUTPUT) while both `.mod` accumulators read `dln_x_res_cap` (mining CAPACITY). Wrong the whole
   time, invisible only because the split was disabled so the coefficient `(m_xres-m_xnr)` was
   exactly zero and the two drivers were multiplied by nothing. It surfaced the instant the split
   landed, as `[eps_q_m] (D) sd_gap group reconstruction FAILED: 9.806e-04` — the two drivers
   differ by exactly `eta_xm*d(q_m_gap)`, which is the one thing an `eps_q_m` shock moves. Fixed in
   both scripts. The `(D)` assert did its job; the reconstruction asserts now also name the failing
   shock, which they did not before.
2. **A missing group, `G2b`.** Stage F subtracts an import-substitution term on the production side
   that no decomposition group carried, so `(D)` failed at 1.4e-05 across the census. Added as its
   own row (not, like G4/G5, as a scaling of an existing one — what it mirrors is a production-side
   term, not an expenditure-side reconciliation line), zero at `phi_msub=0`, and folded into the
   `content-vs-import` net bucket. The census's `G2%` column is now `G2net%` = G2 + G2b, since with
   substitution live the informative quantity is imports NET of what they displace.

## 4n. Stage G — supply-determined resource exports (Task 3, mining leg): LANDED

**The defect, restated exactly.** `dln_x_res` was only a *decomposition* of a total the demand ECM
fixes: `dln_x_nonres = (dln_x - w_x_res*dln_x_res)/(1-w_x_res)`. So when mining output rose,
`dln_x_res` rose, `dln_x_nonres` fell by exactly as much, and **total exports did not move**. Mining
dug more and sold none. `ln_x_eq` anchors the resource share on mining *capacity* `ln_QN_m`, which is
why the handoff's diagnosis ("reads capacity but not output") was right about the symptom.

**The channel.** Resource volumes are price-rationed (§5.44, `b_xres = 0`), so they clear
immediately rather than through an adjustment-cost ECM built for demand-driven trade:

    dln_x += chi_xsup * w_x_res * eta_xm * (q_m_gap - q_m_gap(-1))

Written on the **gap difference** deliberately: `ln_x_eq` carries mining *capacity*, which keeps
flowing through the ECM untouched, so there is no double count; and `q_m_gap` is stationary, so the
push cumulates to zero and neither the long-run export level nor the BGP moves. It accelerates the
response to a target it does not change. `dln_x_res_use` (= `dln_x_res_cap` at `chi_xsup=0`,
`dln_x_res` at `chi_xsup=1`) replaces `dln_x_res_cap` as the content-correction driver in both
accumulators and both `iad` twins, because once the extra exports are real they must be valued at
resource content, not capacity-only content.

**This reverses the ruling's "keep `dln_x_res_cap`" — on a condition, not a change of mind.** That
finding was measured on a model where total exports did not respond to mining output, so the
mining-gap part of the driver genuinely did no work. It stops being true the moment they do.

**Measured, and the result is the strongest kind — surgical:**

| shock | Tasks 1+2 | + Stage G push |
|---|---|---|
| eps_q_m | 117.6% | **41.7%** |
| eps_q_us | 61.5% | **22.4%** |
| **every other shock in the 76-shock census** | — | **moves by +0.0pp** |

**Zero jumper-root cost**, `max|eig| = 1.089897579` to nine decimals either way. This was
*predicted* from `ROOT_DISPLACEMENT_RULING.md` §3 before it was measured — `q_m_gap` has no
exchange-rate content — which makes it the rule's first successful forecast rather than a fourth
postdiction. `std(yhat_au)` essentially unchanged (3.5424 → 3.5458).

**The ~42% residual on `eps_q_m` is `eta_xm`, and it is left open deliberately.** The
identity-closing value is ≈1.22 on I-O import content (inside the §4h band 1.176–1.227 — the two
derivations agree, which is a real cross-check). `eta_xm` stays at **1.0**: one-for-one in *volume*
is the natural behavioural statement now that it is a behavioural elasticity, and the gap to 1.22 is
a units artefact (`mn_xres < 1`), so imposing it would be an accounting device dressed as an
elasticity. Disclosed per the coefficient policy, and measured rather than hidden.

**Agriculture is deliberately out of scope, on a structural reason.** `eps_ag` (113%) and
`eps_y_ag` (92%) are untouched. The I-O bridge partitions exports into **resource and non-resource
only**, and farm exports sit *inside* the non-resource row (`ag_xnr = 0.072954`). `ln_x_eq`'s
separate `w_x_ag = 0.10` slice is not commensurate with any content row — 0.073 of a non-resource
dollar is 0.0355 of a total-export dollar, not 0.10. Building a farm push on `w_x_ag` would close
the impact wedge by breaking the content partition. **Prerequisite: a three-way export content
partition out of `data/build_io_bridge.m`.** Owed.

### 4n-bis. The `iad` export resource/non-resource split: BUILT, MEASURED, DEFERRED

The import-side mirror of the export content split — `q_iad_xnr = leak_xnr/leak_x = 1.559312`, with
`q_iad_xres` a derived residual so the average, `N_iad_*` and the long-run uniform elasticity are
all exactly preserved; both twins, as the `w_iad` audit requires. Same disposition and same reason
as `phi_iad_ig` in §4g.

| | push only | push + iad split |
|---|---|---|
| median worst-horizon error | 12.9% | **5.8%** |
| shocks above 10% | 49 | **28** |
| shocks above 50% | **4** | 6 |
| eps_pc / eps_s / eps_wdr / eps_x | 13.8 / 14.0 / 20.1 / 21.4 | **1.6 / 4.3 / 5.6 / 11.4** |
| **eps_pg / eps_wnmk / eps_w / eps_pdw** | 30.7 / 31.1 / 17.3 / 22.8 | **51.5 / 51.7 / 35.8 / 34.9** |

**Net it is better and it is still deferred, because §4g predicted exactly this and the prediction
came true.** The model's implied import content of exports is 0.2850 against an I-O 0.1700 (+68%).
The ratio is compositionally right, but `0.2850 × 1.5593 = 0.4444` for the non-resource leg against
an I-O `leak_xnr` of 0.2651 — so on the shocks that work through *non-resource* exports (domestic
cost/price shocks moving the RER) it amplifies a known level error instead of correcting one, and
pushes two shocks past 50%. §4g said the two "must be assessed together"; that is now measured
rather than asserted. Landing a correct ratio on an inflated base is the error-cancellation pattern
the `w_iad` audit condemns, so it waits on the `mu_iad_x` level adjudication — promotion-grade, and
the principal's. **`q_iad_xnr = 1`; flipping that one literal is the whole change.**

## 4o. Where the identity stands now

Mean worst-horizon error across the 76 shocks that move output: **40.9% → 16.7%** over the session
(median 22.9% → 12.9%; above 50%: **21 → 4**; above 20%: 41 → 15). ⚠ The 15.1% / 5.8% figures in
§4n-bis are the config WITH the deferred `iad` export split; these are the LANDED model.
Unconditional `std(sd_gap)`
1.2100 → **0.3869**, ratio to the output gap 0.416 → **0.109** — now *below* the ABS's own
0.509, i.e. the model's discrepancy is smaller than the published statistical discrepancy.
`std(dD)` 0.6050 vs the ABS comparator 0.5151 = **1.175×**, down from 1.405×.

**The remaining worklist, ranked and with the reason each is still open:**

| item | shocks | worst | status |
|---|---|---|---|
| **G3a agriculture** | eps_ag, eps_y_ag | 113%, 92% | blocked on a three-way export content partition |
| **G3b dwellings** | eps_q_dw + 6 | 110% | `psi_dw = 0`; C21 now shows `psi_dw = 0.0119` passing BOTH arms |
| `eps_ib_m` mining capex | 1 | 60% | not investigated this session |
| `eps_ig` govt investment | 1 | 45% | the `phi_iad_ig` leg (§4g), still deferred |
| `eps_ih` / `eps_pih` housing | 2 | 37%, 32% | not investigated |
| `eps_pg` / `eps_wnmk` | 2 | 31% | non-resource export import content, §4g level defect |
| `eta_xm` | eps_q_m residual | 42% | measured; imposing 1.22 is the principal's call |
| net product taxes | all | — | irreducible residual; the model carries no such row |

### Gate battery — ALL PASS at the landed model

`check_bk_var` · `check_bk` REGIME=2 (drift −3.9e-07) · `check_bk` REGIME=1 (drift +3.0e-07) ·
`check_identities` (1)-(3),(6) · `check_nl` · `check_weight_closure.py` **10/10** — (h) fired on the
accumulator rewrite and was re-pinned deliberately with `--print-eq-hashes`, with (a)/(b)/(j)
re-verified PASS unchanged · `check_structural_claims.py` · `find_dead_names.py` 0/0/0 ·
`check_gn_residuals` (1.11e-16) · C21 fragility **5 PASS / 3 FAIL both arms, all eight verdicts
unchanged** · `repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins` both re-deriving
independently and agreeing · `irf_uncertainty_bands` (pin inside the 16–84 band, at p62) ·
`sd_gap_decomp` · `sd_gap_irf_decomp` (all (B)/(C)/(D) asserts pass for all 86 shocks).

Dims **415 endo / 93 exo / 674 param**. `export_model_object` re-run, `model_facts --check` FRESH.

**IRF pins MOVED and were re-pinned end to end:** REGIME=0 `yhat_au` −0.4374% → **−0.4521%** @Q8,
HYBRID −0.4419% → **−0.4443%**, full-MCE −0.4541% → **−0.4619%**. ⚠ `repin_irf` printed
`*** ORDERING CHANGED -- re-read Sec 11.1 before citing ***`: the regime ordering of the `yhat_au`
trough is now **MCE −0.4619 | VAR −0.4521 | HYBRID −0.4443**, so full-MCE is deepest where HYBRID
used to be. Recorded, not adjudicated.

**Not run, owed before any commit:** `bash dynare/aux/check_tier3_sync.sh` — it needs a clean tree
and git-mutates, so it can only run post-commit.

### Good news on a standing hazard
The handoff flagged C21's R0 overshoot margin as 83% consumed (+0.2078% against `HUMP_THRESH`
0.25%). At the landed model it is **+0.1801% = 72% consumed** — the margin *recovered*, it did not
erode further. R2 baseline +0.2031% (81%). `HUMP_THRESH` itself still has not been revisited.

### Hazard widened, not fixed
`sd_gap_decomp.m`'s `phi_cap_rec = 0` arm (`CONTROL_PIN_PHI0 = 1.8641`) is pinned against a model
that now also carries two consumption splits, the export content split, Stage F and Stage G — none
of which has a disable switch wired to `phi_cap_rec`. That arm has drifted further from what it
claims to reproduce with every change. The honest fix is to select the pin on the whole switch
vector rather than on `phi_cap_rec` alone; called out in the file rather than quietly tolerated.

---
<!-- model-sha1: 489d98d07d9b9824311fd0b39e8cd608392c1753 | repo-head: 1124ced | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

## 4p. The export identity calibration — the `mu_iad_x` level question, resolved

The principal authorised the `mu_iad_x` fork. What landed is **not** the AU I-O re-basing the
`w_iad` audit blocks, and the distinction is the whole of why it is defensible.

### First, the constraint that makes most of the search space unreachable

`iad` is a **self-normalising** index, so `Σ_j w_iad_j = 1` by construction and therefore

    Σ_j w_j · content_j  ==  w_m  EXACTLY,   for any μ_j whatsoever

while `Σ_j w_j·(1 − routed_j) = 0.4621`. Imports can absorb **0.23 of the 0.4621**; the residual
0.2321 is the unrouted mining + dwellings + agriculture GVA weight and *only those sectors
responding can close it*. **Re-weighting `iad` reallocates the error between components; it cannot
remove it.** That is the precise form of §4g's finding, and it bounds what any iad work can buy.

### The derivation

For component `j` moving alone the identity wants imports to absorb exactly what is not routed.
Per export leg, from the five-sector I-O partition:

| leg | what imports must absorb | why |
|---|---|---|
| resource | `leak_xres` = **0.079755** | mining VA now responds behaviourally (Stage G); market+pubserv routed at `m_xres`/`n_xres` |
| non-resource | `leak_xnr + mn_xnr + dw_xnr + ag_xnr` = **0.411832** | market+pubserv routed at `m_xnr`/`n_xnr`; the mining 0.0550, dwellings 0.0188 and ag 0.0730 content of a non-resource dollar is **not** |
| `w_x_res`-weighted required average | **0.241476** | vs the model's implied **0.297187** |

`q_iad_xnr` is average-preserving by construction, so it can only reallocate between the two legs —
the level gap is a separate dial. Solved as a **fixed point**, not a one-shot ratio, because
lowering `μ_x` also lowers `N` and partly restores the weight: the one-shot 0.812540 undershoots;
**0.744662** delivers 0.241476 to 5.6e-17.

**Landed:** `eta_xm` 1.0 → **1.2235** · `chi_iad_x` 1 → **0.744662** (`mu_iad_x` 0.337 → 0.2510 and
`mu_iad_e_x` by the same factor — the twin rule) · `q_iad_xnr` 1 → **1.705474**. wp1044's literals
are kept visible and multiplied by an explicit AU factor, so the provenance the audit found broken
in six places stays readable and `chi_iad_x = 1` restores the source exactly.

### Why this is not the re-basing the audit blocks

The audit's three disqualifying reasons are all about *claiming the μ_j are the AU I-O contents*:
`μ_ih` unobtainable in-repo, a single-year 2021-22 nominal frame against 1993-2026 chain-volume
shares, and no tracked artefact. **None is engaged.** This calibrates one leg so the model's own
accounting closes, claims nothing about AU import content, and is disclosed as a calibration. For
scale, the audit's AU I-O value is `μ_x = 0.1396` (0.1611 with re-exports); the trim stops at
0.2510, well short of it.

**And the decisive evidence that it is a calibration and not a fit: it moves every OTHER leg toward
its own requirement**, because self-normalisation redistributes the weight exports give up.

| leg | implied content before | after | requirement | err before | err after |
|---|---|---|---|---|---|
| c (non-rent) | 0.2200 | 0.2339 | 0.2357 | −0.0157 | **−0.0017** |
| ib | 0.2409 | 0.2568 | 0.3227 | −0.0817 | **−0.0659** |
| ih | 0.1389 | 0.1480 | 0.3227 | −0.1838 | **−0.1746** |
| gc | 0.0960 | 0.1022 | 0.1228 | −0.0268 | **−0.0206** |
| gi | 0.0000 | 0.0000 | 0.3227 | −0.3227 | −0.3227 (the `phi_iad_ig` omission) |

An independent grid search over (level, ratio) picked `q = 1.70` against this derivation's 1.7055 —
two routes sharing no arithmetic. Its *level* corner (0.70) was a fit and was **not** adopted; the
derived 0.745 sits beside the grid's 0.75 row and scores within 0.2 of the corner.

### ⚠ A derivation error, caught by its own output

The first version set the scale to the required **content** (0.2415) rather than to the **ratio** of
required to current — a units error. It reported the export leg as "314% too high", drove the
calibrated content to 0.0955 (a 4× undershoot), and scored census mean **19.9 against a 16.7
baseline**. The `q`'s are ratios of the two needs, so the level error cancelled out of them, which
is why `q` reproduced the grid's choice while the scale did not. Recorded at `chi_iad_x` so it is
not repeated.

## 4q. Final state — ΔGDP-E vs ΔGDP-P, 76 shocks that move output

| worst-horizon error | start of session | now |
|---|---|---|
| **>50%** | **21** | **4** |
| 20–50% | 20 | 7 |
| 10–20% | 11 | 9 |
| 5–10% | 6 | 20 |
| 2–5% | 16 | 25 |
| 1–2% | 0 | 6 |
| **<1% (CLOSED)** | **2** | **5** |
| mean | 40.9% | **12.5%** |
| median | 22.9% | **5.2%** |

Unconditional `std(sd_gap)` 1.2100 → **0.3184**; ratio to the output gap 0.416 → **0.090**.
`std(dD)` 0.5487 vs the ABS comparator 0.5151 = **1.065×** (was 1.405×).

**Everything still above 15%, with why:**

| shock | start | now | reason |
|---|---|---|---|
| `eps_ag` | 117.6% | **113.0%** | agriculture: needs a three-way export content partition |
| `eps_q_dw` | 110.2% | **109.3%** | dwellings: `psi_dw = 0`, and the driver is `beta_dw_c` not `psi_dw` |
| `eps_y_ag` | 121.2% | **92.6%** | agriculture, as above |
| `eps_ib_m` | 59.7% | **58.1%** | mining capex — never investigated |
| `eps_ig` | 45.2% | **45.0%** | the `phi_iad_ig` omission: `gi`'s import content is exactly 0 against a requirement of 0.3227, the largest single leg error left |
| `eps_ih` / `eps_pih` | 36.8 / 30.7% | **35.0 / 30.6%** | `ih`'s implied content 0.1480 vs 0.3227 — the second-largest leg error; `mu_iad_ih` is the one the audit says is unobtainable in-repo |
| `eps_wnmk` / `eps_pg` | 47.2 / 47.7% | **31.6 / 31.4%** | non-market price/wage; G1 ~110% against G2net ~90%, near-cancelling |
| `eps_pdw` | 18.3% | **24.0%** | dwellings-price; the one shock materially worse across the session |
| `eps_ph` | 21.0% | **20.4%** | house price |
| `eps_pcom` / `eps_cn` | 96.9 / 96.7% | **17.5 / 17.0%** | commodity |
| `eps_w` | 180.4% | **15.4%** | wage |

**The ranked worklist is now unambiguous, and none of it is iad re-weighting:**
1. **dwellings VA** (`w_qn_dw` = 0.0928 unrouted) — `eps_q_dw` 109%, and it is the largest single
   unrouted GVA block left.
2. **agriculture VA** (0.0213 unrouted) — `eps_ag` 113%, `eps_y_ag` 93%; blocked on the export
   content partition.
3. **`phi_iad_ig`** — `gi` content 0 vs 0.3227 required. Now that the export base is corrected, the
   §4g objection ("it makes the identity worse") should be **re-measured**, not inherited: it was
   measured against a model with an inflated consumption weight standing in for this leg.
4. **`mu_iad_ih`** — `ih` content 0.1480 vs 0.3227. Genuinely blocked by the audit's reason 1.

### Gate battery — ALL PASS at the landed model
BK 3/3 (HYBRID `drift_ok` **fired and was adjudicated**: 1.089898 → 1.089872501, **−2.34e-05
relative, i.e. DOWNWARD** — precisely the blind spot the old one-sided band had; `bk_ok` held at
n_exp == nsfwrd == 3; re-pinned to 1.089873) · `check_identities` · `check_nl` ·
`check_weight_closure.py` 10/10 including (h) and (j) **unchanged** (this change is parameter-only,
no equation text moved) · Check E · `find_dead_names` 0/0/0 · `check_gn_residuals` 1.11e-16 · C21
**5 PASS / 3 FAIL both arms, all eight verdicts unchanged**, R0 overshoot 73% consumed ·
`repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins` · `irf_uncertainty_bands` (pin at
p62.5, inside the band) · `sd_gap_decomp` (M1 re-pinned 0.3869 → 0.3184) · `sd_gap_irf_decomp`
(all (B)/(C)/(D) asserts pass for all 86 shocks).

Dims **415 endo / 93 exo / 675 param**. Pins re-derived end to end; REGIME=0 `yhat_au` −0.4505% @Q8.
Owed before commit: `bash dynare/aux/check_tier3_sync.sh` (needs a clean tree).

---
<!-- model-sha1: 106ff6b7a1adad34be5fed3c61fa2fdfd35a766f | repo-head: 1124ced | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

## 4r. Stage H — rent consumption IS dwellings VA (dwellings, LANDED)

**The strongest justification in the programme, and it is not behavioural at all.** Dwellings VA is
actual + imputed rent, and rent is simultaneously the *production* and the *consumption* of housing
services — the **same transaction**, recorded on both sides of the accounts by construction. So a
dwellings output change IS a household consumption change. Nothing is assumed about preferences or
adjustment; this is firmer ground than Stage G, where the mining→export link at least needed the
price-rationing argument.

**Where it is written, and why not in the PAC block.** `ln_c_level` is the consumption PAC object —
discretionary, forward-looking, error-correcting to `c_hat`. Putting rent there would be wrong
twice: a supply-determined quantity inside a behavioural equation, *and* the EC would then **fight
it** (`b0_c*(c_hat − ln_c_level)` turns negative and claws the rent back), which is exactly what
must not happen. So the push sits in the **definitional layer**, at `dln_c` and `ln_C`, which stay
mutually consistent — the level carries `s_crent*yhat_dw_gap` and the growth rate carries its
difference, so `share_c_nom`/`ln_CN` remain coherent.

**Level, not cumulated:** rent consumption's level gap *is* `s_crent*yhat_dw_gap`. `yhat_dw_gap` is
stationary, so the BGP, the SS and the consumption target are untouched.

**Routing:** `dln_k_dw_use = dln_k_dw + chi_csup*(yhat_dw_gap − yhat_dw_gap(−1))` replaces
`dln_k_dw` in both accumulators and both `iad` twins, so the extra consumption is valued at **rent**
content (`m_crent` = 0.1439), not the non-rent 0.6347. Without it the push would be routed as if
households had bought market-sector goods — converting a dwellings failure into a market one.

**The coefficient is exactly 1, checked before building:** per unit of `yhat_dw_gap`, GDP-E gains
`w_c*s_crent*(1 − 0.0416)` = 0.11468; GDP-P gains `w_qn_dw` = 0.0928 plus
`w_c*s_crent*(m_crent+n_crent)` = 0.01745, i.e. 0.11025. Agree to 4%, no free parameter.

| | before | after |
|---|---|---|
| **`eps_q_dw`** | **109.3%** | **5%** |
| dwellings mechanism group | 16 shocks | 7 shocks, all ≤ 2% |
| closed (<1%) | 5 | 8 |

Disable verified: at `chi_csup = 0`, `check_bk_var`'s report is byte-identical.

## 4s. Stage I — three-way export content, and why agriculture cannot close through exports

### The blocker was discharged with data, not calibrated around

SPEC §4n recorded the prerequisite as "a three-way export content partition out of
`data/build_io_bridge.m`". It turned out to need **no new data**: `agri_pos` was already computed,
and the carve is the identical zero-the-other-rows construction `fX_res` already used. The builder
now emits `xag` and `xoth` rows and **asserts the sector-by-sector identity**
`m_x == s_xres*m_xres + s_xag*m_xag + s_xoth*m_xoth` to 1e-10, so a mis-carve is caught at the data
step. A farm-export dollar: market 0.310512 + pubserv 0.005620 + mining 0.009452 + **agriculture
0.504758** + imports 0.169657 = 1.000000.

### Two findings, both of which matter more than the fix

**FINDING 1 — `w_x_ag` is 2.5× too high.** The I-O gross-value share of agriculture in exports is
`s_xag_val = 0.039502`; `ln_x_eq`'s rural slice `w_x_ag` is **0.10**. They are different objects
(`w_x_ag` was an "ABS 5368 ballpark" for the export *target*), and only the former is
identity-relevant, so `w_x_ag` is deliberately **not** touched here. But an export target that loads
farm output at 2.5× its actual export share deserves its own look. Recorded, not actioned.

**FINDING 2 — agriculture cannot close through exports, and this is now quantified.** For the
identity to close through exports alone, total exports must rise **0.16569% per 1% of farm output**,
i.e. **farm exports must rise 4.19× faster than farm output**. Not credible, and the reason is
structural: agriculture is 2.13% of GVA but only 0.99% of GDP in direct farm exports, so **more than
three quarters of farm output serves domestic demand through the food chain**. In a model where
market VA is demand-determined and farm VA is an exogenous weather AR, that domestic absorption has
no counterpart at all.

So `eta_xag` is set to **1** — farm exports grow *with* farm output, holding the export share
constant, which is the neutral and defensible statement — and the residual is **measured and
reported** rather than closed by an elasticity nothing supports. Predicted closure 23.8%; delivered:

| shock | before | after |
|---|---|---|
| `eps_ag` | 113.0% | **89.2%** |
| `eps_y_ag` | 92.2% | **89.9%** |

Net across the census: mean 11.16 → **10.91**, sum of errors 848.4 → 828.8, **better on 27 shocks,
worse on 12** (largest regression +5.3pp, `eps_w`). Landed on that balance; `chi_xag = 0` reverts.

**Disable verified by algebra rather than by report-diff**, because the report on disk had moved for
an unrelated reason: at `chi_xag = 0`, `m_xoth − m_xnr` and `n_xoth − n_xnr` are **0.000e+00**
exactly (the residuals return the two-way values bitwise) and the added terms multiply
`dln_x_ag_use ≡ 0`.

## 4t. Final state — ΔGDP-E vs ΔGDP-P

| worst-horizon error | session start | now |
|---|---|---|
| **>50%** | **21** | **3** |
| 20–50% | 20 | 8 |
| 10–20% | 11 | 13 |
| 5–10% | 6 | 13 |
| 2–5% | 16 | 16 |
| 1–2% | 0 | 16 |
| **<1% (CLOSED)** | **2** | **7** |
| mean | 40.9% | **10.9%** |
| median | 22.9% | **4.9%** |

Unconditional `std(sd_gap)` 1.2100 → **0.2930**, ratio to the output gap 0.416 → **0.081**.
`std(dD)` 0.5496 vs the ABS comparator 0.5151 = **1.067×** (was 1.405×).

**Everything still above 15%:**

| shock | start | now | why |
|---|---|---|---|
| `eps_y_ag` / `eps_ag` | 121.2 / 117.6% | **89.9 / 89.2%** | the 76% of farm output that serves domestic demand — a missing food-absorption channel, now quantified |
| `eps_ib_m` | 59.7% | **58.0%** | mining capex — still never investigated, and now the largest un-diagnosed item |
| `eps_ig` | 45.2% | **45.7%** | `phi_iad_ig`: `gi`'s import content is exactly 0 against a requirement of 0.3227 |
| `eps_wnmk` / `eps_pg` | 47.2 / 47.7% | **37.1 / 35.1%** | non-market price/wage; G1 ~112% against G2net ~90%, near-cancelling |
| `eps_ih` / `eps_pih` | 36.8 / 30.7% | **35.0 / 31.1%** | `ih` content 0.1480 vs 0.3227; `mu_iad_ih` is the one the audit says is unobtainable in-repo |
| `eps_pdw` | 18.3% | **26.6%** | dwellings price — the one shock materially worse across the session |
| `eps_w` | 180.4% | **21.6%** | wage |
| `eps_ph` | 21.0% | **20.8%** | house price |
| `eps_pcom` / `eps_cn` | 96.9 / 96.7% | **18.3 / 17.8%** | commodity |
| `eps_q_us` | 63.0% | **15.6%** | foreign output |

### Gate battery — ALL PASS
BK 3/3 (HYBRID `drift_ok` fired at +6.88e-05 = +0.0069% of level; adjudicated — `bk_ok` held at
n_exp == nsfwrd == 3, and the size is what the ruling's rule predicts, since Stage H reads a
non-FX gap while Stage I adds a driver to the FX-coupled `dln_x`; re-pinned to **1.089948**) ·
`check_identities` · `check_nl` · `check_weight_closure.py` **10/10**, with (a)/(b) PASS unchanged
— the substantive test that the three-way split preserves the closure — and (h) re-pinned
deliberately · Check E · `find_dead_names` 0/0/0 · `check_gn_residuals` 1.11e-16 · C21 **5 PASS /
3 FAIL both arms, all eight verdicts unchanged**, R0 overshoot 73% consumed · `repin_irf` +
`derive_nominal_pins` 4/4 + `derive_supply_pins` · `irf_uncertainty_bands` (pin at p60.5, inside
the band) · `sd_gap_decomp` (M1 re-pinned 0.3184 → 0.2930) · `sd_gap_irf_decomp` (all (B)/(C)/(D)
asserts pass for all 86 shocks).

Dims **417 endo / 93 exo / 683 param**. REGIME=0 `yhat_au` −0.4535% @Q8.
Owed before commit: `bash dynare/aux/check_tier3_sync.sh` (needs a clean tree).

⚠ **A stale-report near-miss, recorded because it is the project's own standing hazard.** The
census report on disk was left at `chi_xag = 0` after the isolation run and was nearly reported as
the final state (it showed `eps_ag` at 113.0% rather than 89.2%). Caught by re-running and checking
the report's `mod sha1` stamp against `shasum -a 1 au_pac.mod` — they now agree at
`106ff6b7a1adad34be5fed3c61fa2fdfd35a766f`. The stamp is what made it catchable; the gate reports
that carry no hash would not have been.

## 4u. Stage J (mining capex) and Stage K (dwelling investment): the two content defects, LANDED

### Task 1 — `eps_ib_m` diagnosed, and it was an arithmetic error

Per dollar of mining capex the pre-J model routed **0.5459 market VA + 0.0000 non-market VA +
0.1633 imports = 0.7092**, leaving **0.2908 uncovered** against **0.0596** for every other
investment dollar — a 4.9x gap. That gap *is* the shock: at impact the whole of `sd_gap`
(+0.0615 pp) is mining capex's, and 0.0612 pp / 0.2104 pp = **0.2909**, reproducing the parameter
algebra exactly. `G6` alone was +0.0277 pp, 45% of the impact wedge, and the census never showed it,
because the table prints `G1/G2net/MAg/Dw` and `G6` lives in the un-printed `G4+G5+G6` bucket.

Three distinct defects, in size order:

1. **`phi_mcapex_dom = (1-omega_m_imp)*m_ib` deducts imports twice.** `m_ib` is VA content per $ of
   the capital-goods bundle and already nets that bundle's own import content (`1-m_ib-n_ib` =
   0.3227; io_bridge's own `leak_ib` = 0.288660). The extra `(1-0.174)` factor removes the same
   leakage again. Cost 0.1150/$.
2. **`omega_m_imp = 0.174` is *below* the bundle's own leakage, not above it**, so C4's stated
   rationale — "an average investment dollar MINUS its documented extra import leakage" — has the
   sign of the adjustment backwards. C4's own §3/§10 flagged exactly this (`leak_I` = 0.288660 vs
   0.174, "counter-intuitive... worth a dedicated look") and deliberately did not act. Cost 0.0935/$.
3. **The non-market mirror was structurally absent.** `dln_Q_nmk_dem` stripped `w_ib_m*dln_ib_m` and
   never added it back, and `iad_e` had no mining-capex slot at all, so mining capex generated
   exactly zero non-market VA and zero energy imports. Cost 0.0165/$ plus the energy leg.

**Stage J** (`chi_mcapex = 1`) routes mining capex exactly as the economy-wide capital-goods bundle
on *both* sides — `m_ib`/`n_ib` on the VA side, `mu_iad_ib`/`mu_iad_e_ib` on the import side. That is
the only statement the data supports: C4 §2 established by direct inspection that
`io_tables_australia.xlsx` has no mining-GFCF-by-product cell, so there is no in-repo basis for *any*
mining-specific content. C4 applied that finding to one side and kept a mining-specific number on the
other; Stage J applies it consistently, and both carve-outs become algebraic no-ops. Post-J the
mining-capex leak is **0.0664**, identical to every other investment dollar.

### Task 3 — the `ih` data objection FELL, and the answer was the opposite of what the census wanted

The `w_iad` audit records an AU `ih` content as *genuinely unobtainable in-repo*. On the
**institutional** axis that is **correct and is not disputed**: Table 2 has exactly three GFCF
columns and they are private / public-corporations / general-government (measured totals
**457042.0 / 41224.2 / 108041.9** AUD m), so dwellings cannot be separated from other private GFCF
that way.

The **product** axis was never blocked and was already in the table. **IOIG 3001 is "Residential
building construction"** — one product row — carved by the identical zero-the-other-rows
construction `fX_res`/`fX_ag` already use, with no new data. Same discharge as the Stage I export
blocker. `data/build_io_bridge.m` now emits the rows, so this is a **tracked, regenerable
coefficient**, which is what makes the audit's reason 3 fall for this leg rather than be worked
around.

| per $ of dwelling investment (IOIG 3001) | value | vs the capital-goods bundle |
|---|---|---|
| market-ex-ag VA `m_ih_io` | **0.758228** | 0.670678 (+13.1%) |
| non-market VA `n_ih_io` | 0.014029 | 0.013219 |
| mining VA (unrouted) | 0.019986 | 0.018421 |
| agriculture VA (unrouted) | 0.008672 | 0.009023 |
| **import + net-product-tax leak** | **0.199085** | 0.288660 (-31%) |

**Residential building is MORE domestic and LESS import-intensive than the average capital-goods
bundle.** So the census's apparent "`ih` needs 0.3227 of import content and has 0.1480" was an
**artefact of routing housing investment at the wrong VA content**. The real requirement is
`1 - m_ih - n_ih` = **0.2460**, and `mu_iad_ih` was short of it by 0.09, not by 0.17.

**Stage K** gives `ih` its own content on both sides: `m_ih`/`n_ih` from the carve, and
`chi_iad_ih = 1.687709` on `mu_iad_ih` / `mu_iad_e_ih` (twin rule respected), solved as a **fixed
point** — not a one-shot ratio, because `iad` is self-normalising — delivering 0.246018 to 0.0e+00.
Unlike `chi_iad_x` this is **not a free calibration**: the target is the model's own re-measured
requirement and both ends of the leg are data-derived.

### The closure re-derivation, and why it is a feature not a cost

Check H (a)/(b) pin `Sum_j w_j*m_j == w_qn_nm`, and the C4 mining-capex leg sits *inside* sum (a). So
raising mining capex's routing and `ih`'s content forces the closure scalars to be re-derived:

    s_m  0.985389220995 -> 0.971531882810   (-1.4063%)
    s_n  1.245147987969 -> 1.235955805691   (-0.7382%)

Every other content falls ~0.54%/0.65%. **That is the removal of an error cancellation, not a side
effect**: the routing those two components were not getting was being carried by inflated contents
everywhere else — exactly the structure the `phi_iad_ig` note describes for the import side. It is
also why the near-closed shocks degrade (see below): part of their closure was that compensation.

Derivation and literals: `derive_stage_jk_pins.m` -> `stage_jk_pins.txt`, which asserts the closure on
the **printed** literals at 1e-12 and carries a falsifier that every published raw io_bridge pin
reproduces its compiled value through the OLD scalar (max|diff| 6.6e-13) before anything is re-scaled.

### Task 2 — `phi_iad_ig` re-measured, and the `gi` content is now carved too

The old verdict was re-measured on the census with the weight vector **correctly re-derived**
(`setiad()`), so the §4g trap that invalidated `sweep_identity_levers.m`'s row does not apply.

The data objection also fell: **COL_I(3) *is* the general-government GFCF column**, so `gi` gets its
own five-sector partition — `m_gi_io` 0.667595, `n_gi_io` 0.011392, `leak_gi_io` **0.302329**. The
model's stand-in ("government GFCF is ordinary non-mining capital formation") is **vindicated by the
data**: within 0.5% of `m_ib`/`n_ib` on the VA side. So no VA change is warranted, and the import
leg's content `mu_iad_ib` is right.

**Measured on the census** (76 shocks that move output):

| configuration | mean | median | >50% | >20% | >10% | <1% |
|---|---|---|---|---|---|---|
| baseline | 10.90 | 4.92 | 3 | 11 | 24 | 7 |
| `phi_iad_ig = 1` alone | 11.10 | 6.24 | 3 | 10 | 25 | 3 |
| **J + K** | **9.82** | **4.33** | **2** | **7** | **18** | 3 |
| J + K + `phi_iad_ig` | 10.35 | 5.10 | 2 | 6 | 20 | 2 |

`phi_iad_ig` takes `eps_ig` from 47.1% to 13.4% and costs +0.53 on the mean, +1.1pp on `eps_wnmk`,
+1.2pp on `eps_pg`, +2.2pp on `eps_pdw`. **J+K dominates J+K+ig on mean, median, sum of errors and
max**; ig only wins the `>20%` count, which is a threshold artefact of `eps_ig` crossing 20.

**So it stays deferred — but for a different and better-understood reason than §4g's.** Not "it is
wrong": it is right on the data. The reason is the structural budget. `Sum_j w_j*required_j` = 0.4621
against `w_m` = 0.23, so **every** leg is starved and giving `ig` its proportional share necessarily
takes it from legs that more shocks touch. The census counts shocks, and `ig` is moved by one; that
under-values fixing it. **This is a metric artefact and the principal's call, not a measurement
question — the measurement is done.**

### Task 4 — the `eps_pdw` regression: the Stage H hypothesis is REFUTED

Each live switch turned off in isolation, reading `eps_pdw`:

| switch at its disable value | `eps_pdw` |
|---|---|
| (live model) | 26.6% |
| `chi_csup = 0` (**Stage H — the hypothesis**) | **25.9%** |
| `chi_xag = 0` (Stage I) | 26.6% |
| `chi_xsup = 0` (Stage G) | 26.6% |
| `phi_sup_rec = 0` (Stage E) | 26.6% |
| `chi_iad_x = 1` | 26.6% |
| **`phi_msub = 0` (Stage F)** | **18.1%** |
| **`q_iad_xnr = 1`** | **15.0%** |
| `phi_cap_rec = 0` (Stage A) | 33.0% *(Stage A helps)* |

**Stage H accounts for 0.7pp of the 8.3pp regression.** The cause is **Stage F (import substitution,
+8.5pp) and the export `iad` composition `q_iad_xnr` (+11.6pp)**, both landed in the same session.
Independently confirmed by the `(D)` table: `G3b` (dwellings VA) is <=0.0002 pp at every horizon under
`eps_pdw`, so the rent-consumption push is not the channel. The shock's own output effect is also
tiny (peak `yhat_au` +0.0080 pp), so this is a ratio of two small numbers; the movers in `(B)` are
`w_ib*ln_ib` (-0.041 pp) and `w_c*ln_c`, i.e. the ordinary `ib` content-vs-import balance.

### Task 5 — agriculture: quantified, and the missing channel NAMED

Neither candidate mechanism can carry it, and both ceilings are now measured rather than argued
(`probe_ag_absorption.m` -> `ag_absorption_probe.txt`, I-O Table 2, 2021-22):

| route | ceiling |
|---|---|
| exports | 23.8% closure (measured last session; needs farm exports to rise 4.19x faster than farm output) |
| **import substitution** | agriculture + food-manufacturing imports are **3.676% of total imports** (21679 of 589795), so closing the residual through it needs food imports to fall **~1.9% per 1% of farm output** — an elasticity, which is what this is not allowed to be |

Where farm output actually goes: **64.3% intermediate use** (food manufacturing), 12.6% direct
household consumption, 19.7% direct exports, -1.0% inventories.

**The dominant destination is intermediate use by food manufacturing, which is market VA and is
demand-determined.** Nothing makes food manufacturers buy more grain when there is more grain. The
price channel that would do it — the agriculture analogue of Stage G's price-rationing argument for
mining — **is absent**: `pi_au_food` loads `piQ_dom`, `pibar_au` and world `dln_pcom` **only, with no
farm-output term**, so a good harvest does not lower Australian food prices and cannot raise real
income or food consumption. That is a **structural absence, not a small elasticity**, and it is the
scoped recommendation for a future session (it changes the CPI block and ripples through the whole
nominal side and the belief VAR, so it is not a same-session edit).

**Accepted as an irreducible residual for now, with the channel named.**

## 4v. Final state — dGDP-E vs dGDP-P

| worst-horizon error | session start | now |
|---|---|---|
| **>50%** | 3 | **2** |
| 20-50% | 8 | **5** |
| 10-20% | 13 | **11** |
| 5-10% | 13 | 15 |
| 2-5% | 16 | 35 |
| 1-2% | 16 | 5 |
| **<1% (CLOSED)** | 7 | **3** |
| mean | 10.90 | **9.82** |
| median | 4.92 | **4.20** |

**Read the two halves of that table honestly.** The tail is better on every count — `>20%` goes
11 -> 7 and the mean and median both fall. The near-closed set is worse: 1-2% and <1% collapse into
2-5%. Both are the same cause, the closure re-derivation, and the second is the price of the first:
those shocks were closing partly on contents inflated by the routing mining capex and dwellings were
not getting.

| shock | before | now |
|---|---|---|
| `eps_ib_m` | 58.0% | **12.7%** |
| `eps_ih` | 35.0% | **3.4%** |
| `eps_pih` | 31.1% | **4.1%** |
| `eps_ph` | 20.8% | **3.2%** |
| `eps_pcom` / `eps_cn` | 18.3 / 17.8% | **4.3 / 4.3%** |
| `eps_q_us` | 15.6% | **4.5%** |
| `eps_wnmk` / `eps_pg` | 37.1 / 35.1% | 48.1 / 44.6% (worse) |
| `eps_pdw` | 26.6% | 31.5% (worse) |
| `eps_w` | 21.6% | 23.6% (worse) |
| `eps_ig` | 45.7% | 47.1% (fixable — Task 2) |
| `eps_ag` / `eps_y_ag` | 89.2 / 89.9% | 88.8 / 91.1% |

`eps_wnmk`/`eps_pg` are now the largest non-agriculture items and they are the ones every
import-weight change makes worse, because their wedge is a small residual of two large opposing rows
(`G1` ~120%, `G2net` ~94%). They are the next diagnosis, and they are **not** a content problem in
the way `eps_ib_m` and `eps_ih` were.

### Gate battery — ALL PASS
`check_bk_var` · `check_bk` REGIME=2 (drift fired at **-2.63e-05**, i.e. DOWNWARD; `bk_ok` held at
`n_exp == nsfwrd == 3`; re-pinned to **1.089919**) · `check_bk` REGIME=1 (drift **-1.09e-05**,
re-pinned to **2.216602** — recorded as a *change of character*: this root was documented as moving
<=1e-6 for every prior stage, and Stages J/K move the closure scalars so every content moves at once)
· `check_identities` (its own copy of the closure needed the new `phi_mcapex_nmk` leg — a second,
independent transcription that had to be found) · `check_nl` · `check_weight_closure.py` **10/10**
with **(d) and (e) deliberately REWRITTEN** (they encoded the two superseded conventions) and (h)
re-pinned for `dln_Q_nmk_dem` only · Check E · `find_dead_names` 0/0/0 · `check_gn_residuals`
**1.11e-16** · C21 fragility **5 PASS / 3 FAIL both arms, all eight verdicts unchanged**, R0
overshoot 71% consumed (was 73%) · `repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins` ·
`irf_uncertainty_bands` (pin at p61.0, inside the band) · `sd_gap_decomp` (M1 re-pinned
0.2930 -> 0.2223, bookkeeping) · `sd_gap_irf_decomp` (all (B)/(C)/(D) asserts pass for all 86 shocks).

Dims **417 endo / 93 exo / 689 param**. Census report stamp `1a521fda...` matches
`shasum -a 1 au_pac.mod`.
**Owed before commit:** `bash dynare/aux/check_tier3_sync.sh` (needs a clean tree).

### New / changed artefacts this session
- `data/build_io_bridge.m` — dwelling-investment carve (IOIG 3001) and general-government GFCF carve
  (COL_I(3)); 14 new rows in `data/io_bridge_coefficients.csv`.
- `dynare/au_pac.mod` — `chi_mcapex`, `phi_mcapex_nmk`, `om_iad_ibm`, `om_iad_e_ibm`, `s_iad_e_ibm`,
  `chi_iad_ih`; one new term in `dln_Q_nmk_dem` and one in `iad_e`; the re-derived content literals.
- `dynare/aux/check_weight_closure.py` — (b) leg added, (d)/(e) rewritten, (h) re-pinned.
- `dynare/gates/check_identities.m` — the second closure transcription, (b) leg added.
- `dynare/gates/check_bk.m` — both EIG pins re-pinned with history entries.
- `dynare/diagnostics/sd_gap_decomp.m`, `sd_gap_irf_decomp.m` — `G6` now nets `phi_mcapex_nmk`;
  five shocks added to `DETAIL_SHOCKS`; M1 control re-pinned.
- `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/` — `sweep_stage_j.m`, `derive_stage_jk_pins.m`,
  `probe_ag_absorption.m` and their `.txt` outputs.

### Known defect introduced and left standing (deliberate, recorded)
`sweep_stage_j.m`'s `ihfix()` is evaluated when the config cell is *built*, i.e. BEFORE `setva()`
runs in the same row, so its `mu_iad_ih` scale is solved at the pre-rescale `m_ih`/`n_ih`. The landed
model uses `derive_stage_jk_pins.m`'s value, which is solved in the right order, and the landed census
(mean 9.82, median 4.20) is slightly BETTER than the sweep's J+K row (9.82 / 4.33). The sweep is a
search tool, the derivation is the pin; do not re-derive a pin from the sweep.

## 4w. The four follow-ups: two landed, one refuted, and a defect found underneath all of it

### (i) The price/wage cluster — diagnosed to the channel, and NOT fixable by calibration

`eps_wnmk` / `eps_pg` / `eps_w` / `eps_pQ_nm` are the worst remaining non-agriculture shocks and
they are all PRICE or WAGE shocks. The detail blocks show they are **not one failure but two**:

| shock | over @pk | WORST | character |
|---|---|---|---|
| `eps_wnmk` | **+37.9%** | 48.1% | LEVEL — wrong at its own peak |
| `eps_pg` | **−0.5%** | 44.6% | **PHASE** — CLOSED at its own peak, fails at h=3 |
| `eps_w` | −20.9% | 23.6% | level |
| `eps_pQ_nm` | −18.5% | 18.5% | level |

`eps_pg` closing at its peak and failing three quarters later is a different failure from
`eps_ib_m`'s, which was a per-dollar content error visible at impact. GDP-E and GDP-P agree on how
far and disagree on *when*.

**The channel is Stage F**, and it is measured (`probe_price_cluster.m` → `price_cluster_probe.txt`,
one compile, fourteen configurations):

| configuration | mean | `wnmk` | `pg` | `pdw` | `pcom` | `x` |
|---|---|---|---|---|---|---|
| baseline (J+K) | 9.82 | 48.1 | 44.6 | 31.5 | 4.3 | 1.7 |
| `phi_msub = 0` (Stage F OFF) | 16.70 | **13.0** | **16.2** | 18.6 | 31.4 | 7.7 |
| `gamma_m_ne = gamma_m_e = 0` | 9.83 | 27.4 | 27.1 | 28.5 | 14.2 | 1.6 |
| `b0_m_ne = b0_m_e = 0` | 9.85 | 34.0 | 33.9 | 30.4 | 6.4 | 1.6 |
| `gamma_m_pne = gamma_m_pe = 0` | 9.86 | 43.6 | 43.1 | 33.9 | 4.6 | 1.6 |

Stage F is worth **−35pp on `eps_wnmk` and −28pp on `eps_pg`** — and **+27pp on `eps_pcom`** and
−6.9 on the mean. The sub-rows localise it to the **RER leg (`gamma_m_ne`) of the import EC**: only
the `iad` term of the import response has a VA-side mirror by construction, and the EC's price legs
are routed by Stage F's one-for-one displacement.

**A calibration fix is ruled out, measured not assumed.** `phi_msub` is **monotone** on the census:

    0 -> 16.70 | 0.25 -> 14.43 | 0.50 -> 12.47 | 0.60 -> 11.72 | 0.70 -> 11.00
    0.75 -> 10.69 | 0.85 -> 10.17 | 1.00 -> 9.82

No interior optimum. One-for-one is right in aggregate and the price cluster's problem is
**composition, not level**. The fix would be to separate the price-driven component of the import
response from the Stage F driver, which needs a shadow EC recursion per twin (≈6 new state
variables). Scoped, not built — and deliberately not attempted on a story that is diagnosed to the
channel but not yet to the defect.

⚠ **A row that must NOT be acted on, recorded as a falsifier on the metric itself.** `theta_E = 0.30`
gives mean 7.88 / median 2.82 / `>10%` 11 — better than anything else measured today. It is
**meaningless**: `theta_E` is the speed at which `ln_Q_E` error-corrects *toward* `ln_Q`, so raising
it shrinks the wedge by fiat without closing any accounting. In the limit it drives the census to
zero on a model whose accounting is unchanged. **The census is partly a function of `theta_E`, and
that is a caveat on every number in this programme.**

### (ii) `phi_iad_ig` — TURNED ON

Re-adjudicated and landed (full argument at the `phi_iad_ig` assignment). `eps_ig` **47.1 → 13.4%**,
census mean 9.82 → 10.34, `>20%` 7 → **6**. The mean cost is the structural budget, not a defect:
`Σ_j w_j·required_j` = 0.4621 against `w_m` = 0.23, so every leg is starved and the census counts
shocks, of which exactly one reaches `ig`. The requirement is an identity shock by shock.

### (iii) ⚠⚠ THE BIGGEST FINDING OF THE DAY: the Leontief bridge does not close

The closure gap `s_m` absorbs was traced, and **the hypothesis it would be a frame/weights mismatch
is REFUTED** (`probe_closure_basis.m`). Replacing the model's expenditure weights with the I-O
table's own 2021-22 shares moves the closure sum by **+0.000735 — 0.12% of a 2.93% gap** — and the
I-O-internal check is *worse*, not better:

    Sum_j w_j^MODEL * m_j^raw = 0.600083  vs chain-volume target 0.583000  -> +2.93%
    Sum_j w_j^I-O   * m_j^raw = 0.599349  vs nominal      target 0.580455  -> +3.25%

So the gap is **inside the bridge**. Tested directly:

    sum(B * f_totalFD) / GVA(V1)   = 1.020185     [1.000000 required]
    sum(L * f_totalFD) / sum(x)    = 0.988662     [1.000000 required]
    sum|L*f - x| / sum(x)          = 0.092855     [0 required]

`B = V_hat*(Table7/100)` is only meaningful if `(I−A)^{-1}·f` returns the gross-output vector. It
does not. The aggregate miss is 2%; **the product-level miss is 9.29% of gross output**, with
individual rows off by −57.9% (IOIG 1701), −37.6% (5701), −37.5% (9402), −33.4% (6601), −31.7%
(2401), **+28.9% (IOIG 3001)**, +24.6% (3901), +23.9% (3002).

**Table 7's Leontief inverse and Table 2's flows are not on a mutually consistent basis as
`build_io_bridge.m` combines them.** Candidate causes, none yet verified: industry-vs-product axis,
direct-vs-indirect allocation of imports, or a valuation difference.

**What this means, stated without softening.** `s_m = 0.9715` is charging a **bridge defect** to the
**contents** — the part that is measured — which is why the fudge grows on the remaining components
every time one is given its correct content, and why the census's `<1%` set collapsed under Stages J
and K. And every `m_*`/`n_*` coefficient in the model carries a product-level uncertainty larger
than any of the content corrections this programme has been layering on top of them.

**Effect on what was landed today, assessed honestly.** Stage J is **not** exposed: it is a
*relative* statement (mining capex is routed the same as any other capital-goods dollar) built from
coefficients already in use, so it holds whatever their absolute level. **Stage K is exposed**: its
magnitude rests on `m_ih_io = 0.758228`, and IOIG 3001 is one of the worst-affected rows (+28.9%).
Its *direction* is robust — residential construction is unambiguously less import-intensive than a
bundle containing machinery and equipment — but the +13.1% is not a 3-s.f. number.

**Made self-asserting rather than left as a note**, per the project's own doctrine:
`build_io_bridge.m` now computes and prints the three ratios on every run and writes them into
`io_bridge_coefficients.csv` as tracked `leontief_va_ratio` / `leontief_x_ratio` /
`leontief_resid_share` rows. It is **not** an assert — making it fatal would stop the builder, and
the coefficients are still the best available — but it can no longer go quiet.

**This should be the next session's first item.** It sits underneath every content coefficient in
the model and it is a data-integrity question, not a modelling one.

### (iv) Agriculture — my own proposed channel is REFUTED by the timing

The previous handoff proposed a farm-supply → food-price channel (`pi_au_food` carries no farm-output
term). That is a true structural absence, but it **cannot fix `eps_ag`**, and the reason is in the
detail block: `eps_ag`'s `sd_gap` peaks at **h = 0** (−0.1084 pp against `yhat_au` +0.1216 pp). Farm
VA hits GDP-P at impact and nothing on GDP-E moves at impact. A price → real-income → consumption
channel operates over quarters and **cannot close an impact wedge**. Building it would have been
wrong-headed for this purpose.

**The mechanism that can is inventories, and it is an accounting statement rather than an
elasticity** — the same character as Stage H. An unsold harvest IS inventory accumulation in the
same period, which is a GDP-E component matched by farm VA on the GDP-P side. The obstacle is a
convention: `iv_gap` currently enters **both** `ln_Q_div` and `ln_Q` identically, so it cancels out
of `sd_gap` entirely and can absorb nothing. Routing a farm inventory build on the expenditure side
only is the change. Specified, not built.

### Gate battery after the `phi_iad_ig` landing — ALL PASS
`check_bk_var` · `check_bk` REGIME=2 (drift +4.18e-06, inside tolerance, **no re-pin needed**) ·
`check_bk` REGIME=1 (drift −1.37e-07) · `check_identities` · `check_nl` ·
`check_weight_closure.py` **10/10** · Check E · `find_dead_names` 0/0/0 · `check_gn_residuals`
1.11e-16 · C21 **5 PASS / 3 FAIL, all eight verdicts unchanged**, R0 overshoot 71% consumed ·
`repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins` · `irf_uncertainty_bands` (p60.5,
inside the band) · `sd_gap_decomp` (M1 re-pinned 0.2223 → 0.2440) · `sd_gap_irf_decomp`.

Final census: mean **10.34**, median **5.00**, `>50%` 2, `20–50%` 4, `10–20%` 14, `<1%` 2.
Census stamp `2902fdd5…` matches `shasum -a 1 au_pac.mod`.
**Owed before commit:** `bash dynare/aux/check_tier3_sync.sh` (needs a clean tree).

---

## 4x. PHASE 1 DISCHARGED — the Leontief bridge does not close because `build_io_bridge.m` combines three incompatible sheets, and the closure gap is *mostly* a second, separate defect

Session 5, 2026-08-04. The handoff made this the blocking first item with a stop condition
("STOP AND RE-SCOPE if `L_own` also fails — that is a data-acquisition problem"). **The stop
condition does not fire. The ABS data are sound.**

### Step 1 — what Table 7 is, from the workbook's own `table` contents sheet

| sheet | ABS description |
|---|---|
| Table 2 | Input by industry and final use category **and Australian production and imports by PRODUCT GROUP** |
| Table 3 | **Imports** — supply by product group and inputs by industry and final use category |
| Table 5 | **Industry by industry** flow table (**direct** allocation of imports) |
| Table 6 | Direct requirement coefficients (direct allocation) |
| **Table 7** | **Total requirement coefficients (direct allocation)** — the inverse of **Table 5** |
| Table 8/9/10 | the same three on **indirect** allocation |
| Table 17 | Primary input content (total requirements) per \$100 of final use **by industry** |

`build_io_bridge.m` forms `B = V_hat*(Table7/100)` and applies it to Table 2's final-use columns.
That is **three** mismatches in one construction:

1. **Axis.** Table 7 is industry×industry; Table 2's final-use columns are by *product*. The 115
   IOIG codes are shared between the two classifications, which is exactly why the error was
   invisible — the matrices conform, they just do not mean the same thing.
2. **Import treatment.** Table 7 is *direct allocation*, so its `A` is domestic-only and its
   final demand must be domestically-sourced. Table 2's final-use columns include imports.
3. **`V_hat`.** `v_ratio(i) = v(i)/x(i)` takes `v` from Table 2's `V1` **row** (industry GVA,
   correct) and `x` from Table 2's col-126 **row totals** (product *total use*, wrong object —
   it is neither industry gross output nor domestic).

### Step 2 — decisive, and Table 7 is exonerated

`A = Z₅·diag(1/x₅)` from Table 5's own 115×115 intermediate block, `L_own = inv(I−A)`:

```
max |L_own − Table7/100|   = 1.188883e-06        corr(L_own, L7) = 1.0000000000
sum(L*f)/sum(x)            = 1.000000  (both)
sum|L*f − x|/sum(x)        = 0.000000  (both)
```

Table 5's own row balance `rowsum(Z)+FD = x` holds to 3.9e-6. So the published inverse is right
and the flows are right; only the combination was wrong.

### The corrected construction, and why the denominator is forced

`au_pac.mod`'s closure is `Σ_j w_j·m_j = w_qn_nm` with `Σ_j w_j = 1.23 > 1` — the import leak
lives *inside* `m_j`. So `m_j` must be **domestic VA per dollar of TOTAL spend**: numerator on the
domestic-only direct-allocation system, denominator on total spend.

    content_{s,k} = Σ_{i∈s} [ V̂_dom · L_dom · f_dom,k ]_i  /  total_spend_k

and the denominator is not an assumption — it is an identity in the published tables:
**Table 5 (domestic) + Table 3 (imports) = Table 2 (total)** reproduces *every* final-demand
column to ≤3e-7 (C 2.4e-9, G 3.4e-10, I 1.4e-8, INV 3.0e-7, X 8.2e-9).

```
sum(B*f)/GVA         = 0.999999998    [was 1.020185]
sum(L*f)/sum(x)      = 0.999999998    [was 0.988662]
sum|L*f − x|/sum(x)  = 0.000000006    [was 0.092855]
```

**Independent falsifier, not a self-check.** Table 17 is a *published* total-requirements object
(primary-input content per \$100 of final use by industry, P1..P6 summing to 100). Basic-price GVA
content is `(P1+P2+P4)/100` — verified, since `V1 = P1+P2+P4+P5` exactly and P3 (taxes on
products) is outside basic-price GVA. Against the bridge's column sums:

| basis | max abs error vs Table 17 | mean |
|---|---|---|
| corrected (`L_own`) | **3.59e-06** | 4.56e-07 |
| corrected (Table 7 as published) | **1.35e-06** | 4.21e-07 |
| **current** | **6.22e-01** | 1.16e-01 |

### ⚠ The finding that changes the programme: the closure gap was mostly a DIFFERENT defect

The corrected contents on their own move the closure sum only **0.6474 → 0.6418** — ~0.55pp of a
~10pp gap. `probe_closure_attrib.m` then exploits the fact that on a closing bridge the closure
sum is an **exact identity** when the legs partition final demand:

```
Sum_k sh_k*m_k = 0.580455466   vs market VA/GVA = 0.580455468   (−1.3e-09)
Sum_k sh_k*n_k = 0.188458248   vs pubserv VA/GVA= 0.188458249   (−3.4e-10)
```

so the gap is fully attributable. It is **not** the weights (the handoff's §4w(iii) already
suspected this and was right): I-O weights → model weights moves the sum 0.580455 → **0.580545**,
+0.00009 net, because `+c +ih` and `−ib −gc` nearly cancel. It is the **leg carve**:

> `m_ib` is the market VA content of **all** GFCF — residential building and general-government
> GFCF included — and the model applies it to `w_ib` **and** to `w_gi`
> (`derive_stage_jk_pins.m:67`, `w_gi*RAW.m_ib`), while separately routing `w_ih` at `m_ih_io`.
> The same dollars are valued at the wrong content twice over.
> Correctly carved (GFCF ex-residential ex-general-government) `m_ib` = 0.622790, not 0.655210 —
> worth `0.13 × 0.03242 = +0.0042` on the closure sum, on top of the double-count on `gi`.

With both fixed, at the model's own weights:

```
Sum_j w_j*m_j = 0.580545   vs I-O nominal market-ex-ag VA share 0.580455   ->  +0.016%
                           vs the model's chain-volume pin      0.583000   ->  −0.42%
```

**`s_m` stops being a fudge: 0.9715 → ~1.0042**, and the entire residual is the nominal-vs-
chain-volume basis of the target itself (I-O nominal 0.580455 vs chain-volume pin 0.583000 is
−0.44%). Nothing is left for the contents to absorb.

**Read on the previous session's write-up, honestly.** §4w(iii)'s measurement was correct and its
diagnosis was half right. The bridge defect is real and is now fixed. But "`s_m = 0.9715` is
charging a bridge defect to the contents" was the *smaller* half; the larger half was a carve
error in the model's own leg structure, which no amount of I-O work would have found. The
prediction that followed from it — "every `m_*`/`n_*` carries a product-level uncertainty larger
than any of the content corrections layered on top" — is **REFUTED**: the corrections are ~1–9pp
and the basis change moves the routed contents by ~0.5–9pp, but **not** by the 28.9% the IOIG 3001
row error implied, because that row error was in the reconstruction, not in the coefficient.

**Stage K is therefore NOT exposed after all.** `m_ih_io` moves 0.758228 → **0.763880** (+0.7%).
The handoff's caveat that "the +13.1% is not a 3-s.f. number" is discharged. What *does* move is
`s_ih_val` 0.203435 → 0.158386, a product→industry axis change on a **reporting** row.

### What is worse under the correction, stated rather than buried

- **The `n` side.** `Σ_j w_j·n_j` = 0.170093 against the 0.1849 pin → `s_n` 1.0383 → **~1.0871**.
  Almost the whole gap is one term: `w_gc` = 0.20 against the I-O's own government-consumption
  share of 0.2363, times `n_gc` = 0.5771 (`Δw·n = −0.0210`). That is an expenditure-**weight**
  question, not a content one, and this change does not create it — it exposes it, because the
  `m` side no longer hides behind a shared fudge.
- **`c` and `cnr` leaks rise materially** (`leak_c` 0.1719 → 0.2291, `leak_cnr` 0.2093 → 0.2816),
  which is the direct import content of consumption now being counted where it belongs. The
  `iad` block's `mu_iad_c` requirement moves with it.
- **`x` and `xoth` market content rise sharply** (`m_xnr` 0.5333 → 0.6169, `m_xoth` 0.5530 →
  0.6430), because export re-exports leave the numerator.

### Artefacts

`probe_leontief_basis.m` → `leontief_basis_probe.txt` (step 1 + step 2, the exoneration and the
Table 17 falsifier); `probe_corrected_bridge.m` + `probe_closure_attrib.m` →
`corrected_bridge_probe.txt` (every coefficient old vs new, the Table5+Table3=Table2 identity,
and the term-by-term closure attribution).

### Ruling requested and given

Principal ruled: land **both** fixes — the axis correction *and* the `ib` leg carve — accepting
that `m_ib` changes meaning (business investment ex-residential ex-general-government). The
closure then becomes a true identity and `build_io_bridge.m` can **self-assert** it at 1e-9,
which is the project's standing doctrine for a superseded construction: make it self-checking or
delete it.

## 4y. PHASE 1 LANDED — the closure becomes an identity, and the census gets WORSE

Both fixes landed together, as ruled. Every number below is measured.

### What moved

| object | before | after |
|---|---|---|
| `s_m` | 0.985389220995 | **1.004044957861** |
| `s_n` | 1.245147987969 | **1.270867308901** |
| raw closure base `Bm` | 0.591644 | **0.580651** (vs the I-O's own nominal 0.580455, **+0.03%**) |
| `m_c` | 0.520490 | 0.487917 |
| `m_ib` | 0.651585 (all GFCF) | **0.625309 (business GFCF)** |
| `m_gi` | — (borrowed `m_ib`) | **0.686627** |
| `n_gi` | — (borrowed `n_ib`) | **0.019175** |
| `m_ih` | 0.736643 | 0.766970 |
| `m_x` | 0.334020 | 0.390780 |
| `w_nm_g` | 0.581727 | 0.577098 |
| `chi_iad_ih` | 1.687709 | 1.464597 |
| dims | 417/93/689 | **417/93/691** |

`s_m` is no longer a fudge: the raw base now agrees with the I-O's own nominal market-ex-ag VA
share to 0.03%, and the entire remaining 0.4% is the nominal-vs-chain-volume basis of the
`w_qn_nm = 0.583` target itself.

### The (D) assert earned its keep for the fourth time

Changing the `gi` leg's coefficient broke `sd_gap_irf_decomp`'s reconstruction at 1.557e-07 on the
first run — both decomposition scripts still read `m_ib` for `gi`. Exactly the failure mode the
handoff warns about, caught the same way. Both updated; all (B)/(C)/(D) asserts pass for all 86
shocks.

### ⚠ THE CENSUS REGRESSED. Reported, not buried, and NOT reverted.

| worst-horizon error | before Phase 1 | after |
|---|---|---|
| **>50%** | 2 | **4** |
| 20–50% | 4 | 6 |
| 10–20% | 14 | 16 |
| 5–10% | 17 | 36 |
| 2–5% | 34 | 10 |
| 1–2% | 3 | 4 |
| **<1% (CLOSED)** | 2 | **0** |
| mean | 10.34% | **14.32%** |
| median | 5.00% | **8.85%** |

Shock by shock: agriculture *improved* (`eps_ag` 91.1 → 88.2, `eps_y_ag` 88.8 → 84.1), and the
**price cluster blew out** — `eps_wnmk` 49.1 → **83.0**, `eps_pg` 45.7 → **72.7**, `eps_pdw`
33.6 → 46.1, `eps_w` 21.9 → 43.4.

**Why, and why it is not an argument for reverting.** The closure pins
`Σ_k w_k·(m_k + n_k) = w_qn_nm + w_qn_nmk = 0.7679`, so the *total* uncovered content is fixed at
`Σ_k w_k − 0.7679 = 0.4621` whatever the basis. Phase 1 does not change that total — it
**reallocates** it, and it reallocates it *toward consumption*:

```
w_c*(1 - m_c - n_c)   0.2081 -> 0.2260     (+0.0179)
w_x*(1 - m_x - n_x)   0.1574 -> 0.1431     (-0.0143)
```

Consumption carries weight 0.55 and moves under nearly every shock; exports carry 0.25 and move
under far fewer. So shifting uncovered content from exports to consumption makes the *typical*
shock's wedge larger even though every individual coefficient is now more accurate. The
mis-specified bridge was cancelling part of the structural gap by accident, and Phase 1 removed
the cancellation — the same phenomenon §4u recorded for Stages J/K, one level down.

**What it actually tells us, and it is the most useful thing the census has said.** The binding
constraint is no longer coefficient accuracy. It is that **0.2321 of GVA is UNROUTED** — mining
0.1180, dwellings 0.0928, agriculture 0.0213 — and no content correction can fix that, because
the demand accumulators have nowhere to put it. Consumption's own uncovered content is now
0.4109, of which the io_bridge says only 0.2291 is import+tax leak; the rest is dwellings
(`dw_c` = 0.1766), mining and agriculture VA that the model does not route. **Routing the
unrouted GVA is the lever; adjusting contents is not.** That is what Stages H and I began and
what Phase 2 (agriculture inventories) continues.

Reverting to restore the metric would mean putting a measurably wrong bridge back — three
independent confirmations say it is wrong (Table 5's own row balance, Table 7 as published,
Table 17's primary-input content) — in order to make a number look better. That is the same
error the `theta_E` falsifier warns about, one level up.

### Gate battery at the landed model

`check_bk_var` PASS · `check_bk` REGIME=2 PASS (**EIG_PIN R2 re-pinned 1.089919 → 1.090163**,
+0.0224% of level, `bk_ok` holds, ~4.3% of the 1.1183 determinacy margin consumed) ·
`check_bk` REGIME=1 PASS (drift −5.86e-06, no re-pin) · `check_identities` PASS ·
`check_nl` PASS · `check_weight_closure.py` **10/10** (Check H (h) re-pinned for the `gi`-leg
rewrite; **(a)/(b) pass at 1e-13**, which is the substantive test) · Check E PASS ·
`find_dead_names` 0/0/0 · `check_gn_residuals` 1.11e-16 · `sd_gap_decomp` PASS (M1 re-pinned
0.2440 → 0.3643) · `sd_gap_irf_decomp` PASS.

**Owed, deliberately deferred to the end of the session:** `repin_irf` +
`derive_nominal_pins` / `derive_supply_pins`, `irf_uncertainty_bands`, C21 fragility, and the
RDP paper reconciliation that follows a re-pin. The model will move again under Phases 2–4, and
re-pinning four times would mean reconciling ~60 paper claims four times. `CURRENT_IRF_PINS.txt`
is therefore KNOWINGLY STALE between this commit and the end-of-session re-pin — recorded here
and in the commit message so it is not a silent state.

### A staleness trap found and closed

`export_model_object.m` stamps `mod_sha1` of the **current** `au_pac.mod` onto an object rebuilt
from `+au_pac/driver.m` — i.e. from whatever compile last ran. Run after an edit but before a
recompile, it emitted `param=689` (the pre-edit count) under the post-edit hash, and
`model_facts.py` reported `fresh=True`. Only `check_weight_closure.py` crashing with
`KeyError: 'm_gi'` surfaced it. A one-way mtime tripwire now refuses to export when
`au_pac.mod` is newer than `driver.m`: mtime cannot prove freshness, but source-newer-than-
generated does prove staleness.

## 4z. PHASE 4 — metric hygiene, and it found something the census was hiding

Two additions to `sd_gap_irf_decomp`'s census table, both asked for in the handoff.

### (i) `Recon%` — the G4+G5+G6 bucket, computed since the census existed and never printed

It now prints. It reads **0.0% for every shock**, including `eps_ib_m`, and that is the correct
answer rather than a null result: Stage J set `chi_mcapex = 1`, which makes G6's coefficient
`w_ib*w_ib_m*(m_ib + n_ib − phi_mcapex_dom − phi_mcapex_nmk)` identically zero. The 45%-of-impact
mining-capex row that "stayed invisible for three sessions" is closed, and the column now proves
it rather than leaving it unobservable.

### (ii) `FREE%` — a `theta_E`-invariant companion, and the first explanation of it was WRONG

`FREE% = max_h |D| / max_h |ln_Q_div|` where `D = ln_Q_div − ln_Q` is the raw accounting wedge
*before* the `theta_E` filter. No `theta_E` appears in either term.

I first predicted it would degenerate on pure-potential shocks through a near-zero `ln_Q_div`,
and added a `<5%` guard to flag that. **The guard fired on nothing.** `probe_free_metric.m` then
measured the peaks directly (×100, pp of GDP):

| shock | `yhat_au` | `ln_Q` | `ln_Q_div` | `D` | `sd_gap` | WORST% | FREE% |
|---|---|---|---|---|---|---|---|
| `eps_nmk` | 0.1311 | 0.1311 | **0.0231** | 0.1542 | **0.0018** | **1.4** | **668.9** |
| `eps_q` | 0.2687 | 0.2687 | 0.0982 | 0.3160 | 0.0047 | 1.8 | 321.7 |
| `eps_nt` | 0.0773 | 0.3067 | 0.1359 | 0.1738 | 0.0014 | 1.9 | 127.9 |
| `eps_i` | 0.1933 | 0.2064 | 0.2884 | 0.1527 | 0.0189 | 9.8 | 53.0 |
| `eps_c` | 0.6192 | 0.6192 | 0.6759 | 0.1302 | 0.0568 | 9.2 | 19.3 |

`ln_Q_div` is not small. It is **5.7× smaller than `ln_Q`** — production moves and expenditure
does not follow. That is a first-order accounting failure, and `sd_gap` reports 0.0018 against a
raw wedge of 0.1542: **the headline metric under-reports it by a factor of ~86**, and calls the
shock 1.4%-closed.

**Two absorbers, both legitimate and both adjudicated, together produce this.** `sd_gap` responds
to the *growth* wedge `dD`, so a wedge that opens once and persists as a *level* contributes
nothing ongoing. And Stage A's `cap_rec_E` mirrors the production side directly into `ln_Q_E`, so
`ln_Q_E` can track `ln_Q` without the expenditure legs ever doing the work. Neither is a defect.
The consequence is: **the `theta_E` caveat in the handoff was understated.** It is not only that
`theta_E` could be tuned to flatter the metric — at the LIVE `theta_E = 0.1`, with Stage A on, the
metric *already* reports several badly-broken supply shocks as essentially closed.

`WORST%` asks whether the output gap is right. `FREE%` asks whether the expenditure account did
the work. Both print; neither is "the metric".

Census-wide, over the 76 shocks that move output: `WORST%` mean 14.32 / median 8.85 against
`FREE%` mean **50.42** / median **29.90**, with 16 shocks over 50% and 5 over 100%.

**Where they disagree in the other direction** the handoff's prediction was right: `eps_wnmk`
reads WORST **83.0%** but FREE **27.9%**, and `eps_pg` 72.7% vs 28.3% — their gross expenditure
movements really are several times their net output effects, so the Phase 3 cluster is less
catastrophic than the headline number says. `eps_ag` is the opposite and worse on both: WORST
88.2%, FREE **270.5%**.

## 5a. PHASE 2 / STAGE M — the farm inventory position. eps_ag 88.2% → 11.8%

### The ruling that was asked for, and the reason it goes the other way

The handoff asked whether `ln_Q = Σ VA + iv_gap` is itself the defect, given `iv_gap` enters
GDP-E and GDP-P identically and so cancels out of `sd_gap`. **It is not the defect, and removing
it would be wrong.** Under the model's own reading of the market VA aggregate — `yhat_nm_dem`
error-corrects to potential, i.e. it is a *demand/sales* object — `+ iv_gap` in `ln_Q` is exactly
the sales→output conversion and belongs there. GDP(P) = Σ GVA_sales + inventory build is correct
if the VA aggregates measure sales.

The real mismatch is one level down: **`ln_Q_ag` is a PRODUCTION object while `yhat_nm_dem` is a
DEMAND object, and the identity mixes the two.** A farm supply surprise raises production-VA with
no sales counterpart anywhere.

So Stage M adds `iv_ag` to the **expenditure aggregates only**. That asymmetry is not a fudge:
the unsold harvest is *already inside* `ln_Q` via `w_qn_ag*ln_Q_ag`, because farm VA is measured
on production. Adding it to the expenditure side is what makes the two sides agree; adding it to
`ln_Q` as well would double-count.

    iv_ag = chi_ivag * w_qn_ag * yhat_ag_gap

so the expenditure side picks up precisely the farm gap term the production side carries, at every
horizon, and reverts with it. **No new dynamics, no new speed parameter, nothing estimated** — one
switch, one identity.

`chi_ivag = 1` says 100% of a farm-output surprise is initially unsold. That is right *today*
precisely because the model has no farm→demand channel, so there is no other leg for it to appear
in and nothing is double-counted. ⚠ **If a farm→food-price→consumption or farm→export flow is ever
built, `chi_ivag` must come down by the share those channels absorb** (`ag_absorption_probe.txt`:
64.3% intermediate use by food manufacturing, 12.6% household consumption, 19.7% exports).

### Result

| shock | WORST% before | after | FREE% before | after |
|---|---|---|---|---|
| `eps_ag` | 88.2% | **11.8%** | 270.5% | **11.5%** |
| `eps_y_ag` | 84.1% | 84.1% | 56.6% | 56.6% |

Census: mean 14.32 → **13.31**, `>50%` 4 → **3**. `eps_ag` stops being the worst shock in the
census.

### ⚠ `eps_y_ag` is deliberately untouched, and that is the correct behaviour

`eps_y_ag` shocks farm **potential** (`dln_y_star_ag` → `ln_QN_ag`), not the gap, so `iv_ag` does
not respond to it. That is right: a *permanent* increase in productive capacity is permanently
sold, and routing it into inventories would make stocks grow without bound.

**The two agriculture shocks need different fixes and this is the first time that has been
stated.** Transitory (`eps_ag`) = inventories, now done. Permanent (`eps_y_ag`) = a genuine
farm→demand channel, not built. And the timing objection that killed the price channel for
`eps_ag` — a price→real-income→consumption route operates over quarters and cannot close an
*impact* wedge — **does not apply to `eps_y_ag`**, which is permanent and therefore has quarters.
The channel the earlier handoff proposed and SPEC §4w(iv) refuted is the right channel for the
other shock.

### Gates

All three stability gates PASS with **no re-pin**: R2 moved −4.45e-07, consistent with
ROOT_DISPLACEMENT_RULING §3 (`iv_ag` reads `yhat_ag_gap`, which carries no FX content, so it is
cheap — the Stage H class). `check_weight_closure` 10/10, `check_identities`, Check E,
`find_dead_names` 0/0/0. Dims **418/93/692**.

Both decomposition scripts required updating, and both asserts fired to enforce it: `sd_gap_decomp`
M3 failed at 5.5e-03 until `iv_ag` was given its own 15th Level-A leg. `sd_gap_decomp` M1 re-pinned
0.3643 → 0.3351. Disable switch verified: `chi_ivag = 0` returns `eps_ag` to exactly 88.2% / 270.5%
with every decomposition row identical.

## 5b. End-of-session re-pin and battery

`repin_irf` regenerated `CURRENT_IRF_PINS.txt` end to end; `derive_nominal_pins` **4/4** and
`derive_supply_pins` re-derived independently and agree. `irf_uncertainty_bands`: pin at
**p59.0**, inside the 16–84 band. C21 fragility: **5 PASS / 3 FAIL both arms, all eight verdicts
unchanged**, R0 overshoot +0.1770% against the 0.25% threshold (~71% consumed). Check F **0
mismatches / 44 agreeing**; the paper builds.

### Two things the re-pin corrected in the record

**`i_10y`'s peak sign is not a model property.** Earlier in this session I "corrected" the RDP's
`+0.019 @Q2` to `−0.019 @Q12` and wrote a footnote saying the paper had been wrong in sign
"throughout". After Phase 1 + Stage M the pin is `+0.019 @Q2` again. The sign of the peak flips
across model vintages — positive before 2026-08-04, negative at the pre-Phase-1 vintage, positive
now. **My footnote overstated and has been withdrawn in place**; the paper now says only that the
response is an order of magnitude smaller than the impulse and that its peak sign should not be
cited as a property.

**The regime ordering held.** `yhat_au` troughs are now VAR −0.4373 | MCE −0.4444 | HYBRID
−0.4283 — the same HYBRID < VAR < MCE depth ordering established at the earlier re-pin, spread
0.016 pp. The disclosed-unadjudicated framing written into S02/S03/S10/S11/S12 stands unchanged.

### A path bug, same class as `check_gn_residuals`

`C21_fragility_register_run.m` dies with `Unrecognized function or variable 'assert_ss_resid'`
unless `dynare/gates` is on the path — it has been un-runnable by its documented invocation since
the 2026-07-27 restructure. Run it as:

    matlab -batch "addpath('dynare'); addpath('dynare/gates'); addpath('dynare/diagnostics'); run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"

## 5c. PHASE 3 (Stage L) — NOT BUILT, and why

Scoped, not attempted. Two reasons, both recorded rather than implied:

1. **Phase 4 de-prioritised it.** The handoff ranked the price cluster on `WORST%`, where
   `eps_wnmk` reads 83.0% and `eps_pg` 72.7%. On the `theta_E`-invariant `FREE%` they read
   **27.9%** and **28.3%** — the handoff's own prediction that these are largely a degenerate
   denominator (their gross expenditure legs are several times their net output effect) is
   confirmed. They are no longer the largest real failures; the supply shocks are
   (`eps_nmk` FREE 668.9%, `eps_q` 321.7%, `eps_y_ag` 56.6%).
2. **It is a large build** — a shadow EC recursion per import twin, ≈6 new state variables, with
   both decomposition scripts to update in lockstep. Starting it without the budget to finish and
   verify it would have left the tree in a worse state than not starting.

**The next session's first item should be `eps_y_ag`, not Stage L**: farm potential has no demand
counterpart, the price→real-income→consumption channel that is wrong for `eps_ag` is the *right*
channel for a permanent shock, and it is a smaller build than Stage L.

## 5d. STAGE N — the farm-export CAPACITY leg. A split verdict, kept on the accounting

Principal's proposal: split farm exports to do the `eps_y_ag` accounting properly. Correct, and
the measurement sharpened it in two ways.

### The asymmetry, which was an omission rather than a choice

| | resource exports | farm exports (before) |
|---|---|---|
| target tracks capacity | `w_x_res*ln_QN_m` ✓ | `w_x_ag*ln_Q_ag` ✓ |
| **capacity flow leg** | `dln_x_res_cap = eta_xm*(Δln_QN_m − g_qm)` ✓ | **absent** |
| gap flow leg | `chi_xsup*eta_xm*Δq_m_gap` ✓ | `chi_xag*eta_xag*Δyhat_ag_gap` ✓ |

Stage I built the gap leg; nobody built the capacity leg. So `eps_y_ag`, which shocks farm
*potential*, moved farm VA into GDP-P at impact with **no export response at all** — the same
reason Stage M's `iv_ag` (also gap-driven) left it untouched. Stage N is the exact mirror:

    dln_x_ag_cap = eta_xag * (ln_QN_ag - ln_QN_ag(-1) - g_y)
    dln_x_ag_use = chi_xagcap*dln_x_ag_cap + chi_xag*eta_xag*(yhat_ag_gap - yhat_ag_gap(-1))

**No new elasticity.** `eta_xag` is the same physical object on both margins and nothing supports
it differing by margin.

### The measurement that corrects the handoff's framing

`probe_ag_disposition.m` → `ag_disposition_probe.txt`, closing on total agriculture VA to
**4.0e-09**. Of all agriculture VALUE ADDED, by the final-demand component that generates it:

| consumption | exports | business GFCF | govt C | dwelling inv | govt inv | inventories |
|---|---|---|---|---|---|---|
| **43.7%** | **41.1%** | 9.0% | 4.3% | 1.5% | 1.4% | −0.9% |

and the export door opened up: **direct farm-product exports 23.4%**, **processed-food exports
(inside `xoth`) 17.0%**, resource exports 0.7%.

Two corrections follow. (i) `ag_absorption_probe.txt`'s "19.7% direct exports" is the share of
farm **gross output** sold abroad raw; it is **not** the export share of farm **value added**,
because processed-food exports carry farm VA out through the *other* export leg. (ii) Exports are
41.1%, not 100% — **consumption at 43.7% is the larger door.** Sizing the export leg to close the
identity alone would force 2.4× the measured export response through it, the same error as forcing
the harvest through food prices, in the other direction.

FINDING 2's independently-derived "`eta_xag = 1` closes 23.8%" and this probe's measured 23.4%
direct-export share **agree** — a genuine cross-check on both, arrived at by different routes.

### ⚠ THE VERDICT IS SPLIT, and Stage N is kept on the accounting

| `eps_y_ag`, ×100 | before | after | |
|---|---|---|---|
| **D = ln_Q_div − ln_Q** (raw wedge) | 0.0045 | **0.0038** | **−15.6%** |
| `sd_gap` | 0.0043 | 0.0037 | −14% |
| `max\|yhat_au\|` (the WORST% denominator) | 0.0051 | **0.0040** | **−22%** |
| FREE% | 56.6 | **53.0** | improved |
| WORST% | 84.1 | **93.6** | **worsened** |

**The accounting improves and the headline metric worsens**, because `max|yhat_au|` falls faster
than the wedge. This is exactly the degenerate-denominator pathology Phase 4's FREE% was built to
detect — biting, this time, in the direction that makes a real gain look like a regression.
Aggregate census is flat: WORST mean 13.31 → 13.41, FREE mean 47.01 → 46.94, distribution
unchanged.

**Kept**, on three grounds: it removes a structural asymmetry that has no defence; it reduces the
raw accounting wedge, which is the stated requirement; and it introduces no free parameter.
**Reversible in one switch** (`chi_xagcap = 0`, verified to return `eps_y_ag` to exactly
84.1% / 56.6%) if the principal weighs the headline metric differently — this is a judgment call
about which metric governs, and it is flagged rather than absorbed.

It delivers ~16% of the wedge against ~31% derived analytically; the gap is the `ln_x_eq` export
EC interacting with the capacity jump, which is **not isolated** and is owed.

### What remains open on agriculture, now quantified rather than implicit

- **Consumption, 43.7%** — no farm→consumption channel at all. This is FINDING 2's "missing
  domestic food-absorption channel", finally given a number, and it is the largest single item.
  The price→real-income→consumption route that SPEC §4w(iv) correctly refuted for `eps_ag` (a
  transitory shock whose wedge peaks at h=0) is the **right** channel here, because `eps_y_ag` is
  permanent and therefore has quarters.
- **Processed-food exports, 17.0%** — routed through `xoth`, where Stage I's content split values
  them at *market* content and agriculture never sees them.

Gates all PASS, no re-pin needed (R2 root moved −4.45e-07). Dims **419/93/693**.
`check_weight_closure` 10/10, Check E, `find_dead_names` 0/0/0, `check_identities`,
`sd_gap_decomp` (M1 pin held), `repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins`,
`irf_uncertainty_bands` p59.0 inside the band, Check F 0 mismatches, paper builds.

## 6. TABLE INTERROGATION — measurement pass, no model change

Full record: **`FINDINGS_table_interrogation.md`**; instrument
`probe_table_interrogation.m` → `table_interrogation.txt`, one compile at
`sha1=0e53efd5…` / 419-93-693. The `.mod` is untouched.

`identity_table.txt` reproduces **byte-for-byte**. `diagnostics/sd_gap_irf_decomp_report.txt`
did not — it was stamped `56128dfe…`, an uncommitted mid-Stage-N state, and still read
`eps_y_ag` 84.1%. It is `.gitignore`d (working artefact, not committed evidence) and has been
**regenerated at the live model**; its WORST% column now agrees digit-for-digit with an
independent transcription of the G-algebra.

**The instrument.** `dW` re-split by CONTENT CLASS rather than by mechanism, because G1 mixes
routable and unroutable content. Four buckets summing to `dW` exactly (asserted 1e-12, all 76
shocks): **UNROUTED-VA** (mining/dwellings/agric content of uncovered demand + G3a + G3b) —
what survives a perfect import block; **LEAK** (import+product-tax content + G2 + G2b);
**BASIS** (the `s_m`/`s_n` closure rescale); **RECON** (G4+G5+G6, 0.0 everywhere).

**Verdicts.**

- **Q4 closed.** Nine of the ten no-output shocks are **bitwise zero** in `yhat_au`, `sd_gap`,
  `D` and `ln_Q_E`; `eps_v` is 6e-21. All ten have `max|R(:,j)|=1` and move 1–6 endos, so none
  is a dead shock. Not a 0/0 artefact.
- **Q5 closed.** `eps_iv`'s `iv_gap` is **83.6×** its wedge and appears in no G row — it cancels
  exactly, as §5a ruled. The wedge is wholly **induced** (impact `dln_c` −0.146 pp, `dln_m`
  −0.077 pp). `eps_iv` and `eps_nmk` share a demand composition to 0.0000. Nothing owed.
- **Q1 split.** Collinearity is **dead**: max off-diagonal |cos| over the whole-model shape
  basis is 0.9946, zero exact pairs. `WORST%` is a function of **demand composition** alone.
  Five pure-consumption shocks (`eps_c` `eps_lh` `eps_dep` `eps_dep_inc` `eps_DSR`) share a
  composition to 0.0000 and *are* one number (9.2). The ~19–22% group is also one mix
  (c 0.29–0.41 / ib 0.30–0.39, spread 0.06) — and it is **40% consumption, not "investment"**.
  But the ~8–10% "twenty shocks" is over-merged: `eps_lambdaN_LR`/`eps_ustp`/`eps_tau_GST`
  share 9.4% from mixes **1.11** apart. ⚠ The handoff's inverted-ordering puzzle dissolves
  without persistence: `0.4109` is the AVERAGE consumption dollar; the model routes the
  **non-rent** dollar, U = **0.2876 < ib 0.3532**. Ordering explained, magnitude still owed.
- **Q2 answered.** Perfect import block + no basis residual ⇒ census **MEAN 8.7% / MEDIAN
  7.0%** against the live 13.4 / 8.9 = **65%**. ⚠ **FLOOR% is NOT a lower bound** — buckets
  offset, `FLOOR ≥ WORST` for 26 of 76, so a worse import block can post a lower headline.
  The ~9% cluster is **not** the floor (FLOOR 5.1 against WORST 9.2). Mean |bucket|/|sd_gap| at
  the peak: LEAK 1.04, UNROUTED-VA 0.69, **BASIS 0.24**.
- **⚠ NEW: the closure rescale is worth 0.24 of the average wedge** and **46% of `eps_c`'s**
  (−0.0261 pp against +0.0568 pp — it *shrinks* the wedge). It is a deliberate
  nominal-vs-chain-volume reconciliation and cannot be set to zero without breaking
  `Σ w_j m_j = w_qn_nm`, but a quarter of the census number is a normalisation, not a missing
  channel. Same class of caveat as `theta_E`, and it had never been measured.
- **Q3 — both "big holes" are mis-sized, and the real one is a third block.**
  **Dwellings-via-consumption is not a hole**: `dw_cnr = 0.000000`, so a non-rent consumption
  dollar carries **zero** dwellings content and the whole 0.1766 sits on the rent dollar, driven
  by `dln_k_dw_use` (the stock, which moves 0.019× `dln_c`). Net dwellings bucket on `eps_c` =
  **0.1%** of `max|yhat_au|`; census mean **1.3%**. **Take it off the worklist.**
  **Mining-via-exports is 6.8× smaller than quoted**: under `eps_x`, `dln_x_res_use` is
  **identically zero** (Stage G made resource exports supply-determined), so the marginal export
  dollar is `xoth` and the coefficient is `w_x·mn_xoth = 0.0149`, not `w_x·mn_x = 0.1015`. And
  `q_m_gap` has no demand term at all, so routing it **reverses Stage G** — architecturally
  blocked, not merely unbuilt.
  **The block that bites is AGRICULTURE-via-consumption.** At `eps_c`'s peak the unrouted-VA
  bucket splits agriculture **65%** / mining 34% / dwellings 0.6%, because `ag_cnr = 0.0235`
  against `mn_cnr = 0.0123` and `dw_cnr = 0`. `w_c·ag_cnr = 0.0129` of GDP, unrouted
  *completely* — `yhat_ag_gap` is a pure AR(1) in `eps_ag`, acyclical by construction. This is
  §5d's farm→domestic-absorption channel arriving from the opposite direction, independently.
- **Outliers attributed.** All five price/wage outliers are **leak-dominated 2.5–5× over their
  floor** (`eps_wnmk` LEAK 96.0 / FLOOR 19.2; `eps_pg` 83.2 / 16.9; `eps_pdw` 43.6 / 6.3;
  `eps_w` 57.0 / 16.5; `eps_pQ_nm` 44.6 / 15.2) — **Stage L is aimed at the right thing**, which
  the G1-LED/G2-LED labels did not establish (they split this set two ways; the content split
  does not). `eps_y_ag` is the only outlier Stage L cannot touch (FLOOR 82.2 of 93.6, dominant
  term `AGRva`).
- **⚠ Reporting defect, flagged not fixed.** `sd_gap_irf_decomp.m:518` hardcodes
  `'content G1-LED (exports)'` onto every G1-dominant shock — **64 of 76**, including `eps_c`,
  `eps_DSR` and `eps_iv`, whose export leg does not move at all. A per-dollar fact promoted to a
  per-shock claim; the composition vector this pass computes is the obvious replacement.
