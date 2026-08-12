<!-- model-sha1: (measured on the d265103d Package A vintage + candidate code; see text) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-07 -->

# Package B demand-draw doors — BUILT, MEASURED, REJECTED (same day)

**Context.** After Package A (commit `d265103d`), the residual demand-vs-GVA wedge
concentrated on the export/supply family (`eps_pcom` 0.2009 #1, `eps_s`, `eps_cn`,
`eps_m_ne`) — the re-exposed doorless supply-VA content. The scoped remedy (Package B) was
Stage-M/O-class **demand-draw inventory doors**: `iv_m`/`iv_ag` positions drawn down while
demand-with-mining/ag-content runs above trend, rebuilding at the estimated inventory speed
`lambda_iv = 0.2553` (no free accumulator; permanent shocks left to the theta_dem EC by
design). Coefficients I-O-tied (raw-basis `mn_*`/`ag_*` rows); xres slice excluded from the
mining door (Stage O's own sales), xag from the ag door (Stage M/I); rent zero-content
corrections; no dwellings door (services cannot be stocked). Switch-gated `chi_ivmdd`/
`chi_ivagdd`, default OFF, **OFF-identity verified at the strongest level** (every wedge
census row byte-identical to the committed report; only the reconstruction residual moved at
1e-18).

## Measured — joint ON (both doors), REGIME=0, persistent basis

| object | Package A (OFF) | doors ON | move |
|---|---|---|---|
| persistent total | 2.1710 | **2.2495** | **+3.6% WORSE** |
| non-EC residual | 0.2158 | **0.2580** | **+20% WORSE** |
| eps_pcom | 0.2009 | 0.2115 | +5% worse |
| eps_m_ne | 0.1562 | 0.1635 | +5% worse |
| eps_s | 0.1017 | 0.1086 | +7% worse |
| eps_cn | 0.1014 | 0.1068 | +5% worse |
| eps_c | 0.1153 | 0.1196 | worse |
| eps_wtH | 0.1036 | 0.1073 | worse |
| eps_ib_nm | 0.0471 | 0.0465 | ~flat |
| eps_pib | 0.0391 | 0.0377 | −4% (the one winner) |

Evidence: `wedge_table_DOORS_ON.txt` / `wedge_ec_DOORS_ON.txt` (session scratch copies;
the tracked reports were regenerated at OFF afterwards). `check_bk_var` PASSED at ON —
the rejection is on the metric, not stability.

## Why it fails — two mechanisms, both structural

1. **The rebuild re-emits wedge exactly into the measurement window.** At
   `lambda_iv = 0.2553` the position's half-life is ~2.4 quarters: the door absorbs the
   impact-quarter wedge — which the census ruling already classifies as unreachable/not
   worklist ("nothing is behaving when it happens") — and re-injects it at h≈3–12, precisely
   where the persistent peaks of the demand-shock wedges sit. Even pure demand shocks
   (`eps_c`, `eps_wtH`) got WORSE. The door is a **deferral**, not an absorption. Slowing λ
   pushes the re-emission past the p4+ window, but that is the §1.-14(C) prohibited move —
   improving a defect metric by turning a damping knob — and λ→0 is the free accumulator
   (permanent stock displacement) the design excluded for BK reasons.
2. **The post-A worklist is supply-family, and demand-keyed draws mis-fire there.** Under
   `eps_pcom` the wedge is capacity-driven mining VA against *falling* (crowded-out)
   domestic demand; the doors read the demand legs' content flows (including the dln_x
   movements the res-use correction only partially strips) and shuffle stocks against a
   wedge whose driver is not the demand legs at all. The supply-side door for that family
   already exists (Stage O-CAP, adopted §1.-16) — what remains there is the EC-mediated
   capacity absorption, a different object.

**Verdict: REJECTED, code REVERTED** (register §1.-18 addendum). The residual worklist's
supply-family wedge is now measured to have **no inventory-door remedy on either side**:
demand-draw doors defer-and-worsen (this test), the supply door is already built (§1.-16),
and the EC share of what remains is the disclosed theta_dem reconciliation. What could still
move it, all rulings: re-opening kappa_mqc-class absorption strength, the sd_gap remedy menu
(§1.-5), or acceptance-and-documentation.

## Candidate 3 — `mu_iad_ig` own content (measured separately)

Built in the same pass (blend `om_iad_ig = chi_ig_own*imp_gi_io + (1−chi_ig_own)*mu_iad_ib`,
default OFF = bit-identical). See the register addendum for its census arm and disposition.
