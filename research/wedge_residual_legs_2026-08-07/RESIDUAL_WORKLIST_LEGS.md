<!-- model-sha1: 2de7566cd875f1c3f4471b15f616d2394c57d309 | repo-head: b373ec5 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-07 -->

# The residual worklist, opened leg by leg — what the non-EC wedge is made of

**Question (register §1.-15(C), the named next step):** the persistent demand-vs-GVA wedge is
2.2218 pp summed across shocks, of which 88.3 % is the disclosed `theta_dem`/`theta_dem_nmk`
drain and 0.2992 pp is NOT — and that non-EC residual is concentrated in nominal/investment
shocks (`eps_ib_nm`, `eps_pib`, `eps_pQ_nm`, `eps_w`, `eps_COE`, `eps_lev`). The existing
tables print only the total and the largest single attribution term. What is the residual
actually made of, per shock and per expenditure leg?

**Standing constraints honoured:** EC% is not a triage key (§1.-14(A)); `theta_dem = 0.05` is
settled (§1.-4) and no parameter was changed; the `eps_q`/`eps_nmk` injections stay
disclosed-open (§1.-13); §5.44 (marginal-VA-content demand feeds) is not re-proposed.

## Method — two artifacts, both reproducible

1. **`dynare/diagnostics/wedge_residual_legs.m`** (new, tracked; report negated into git):
   exact decomposition of `D = ln_Q_div − ln_Q` per shock into per-leg gross-vs-content
   wedges (C/IB/IH/G/IG/X), the import leg split into its **iad-predicted** half and its
   **actual-imports** half, the EC drain, the identity injections, `kappa_mqc`, and the three
   supply-sector nets. Reconstruction asserted `< 1e-10` at **every horizon for every shock**
   (76 attributed). Detail set = top-12 by non-EC residual, computed at run time.
   [stated: `wedge_residual_legs_report.txt`, 2026-08-07, sha 74a125c6]
2. **`static_leg_cover.py`** (this folder): parameter-only arithmetic — per $ of each leg's
   demand growth, the iad import cover the content aggregates apply, against the I-O bridge's
   like-for-like import/tax/supply contents. Reads the compiled model object and
   `data/io_bridge_coefficients.csv`; types no value.
   [stated: `static_leg_cover_output.txt`]

A structural fact the decomposition makes explicit: at `phi_msub = 1`, **actual import
deviations cancel exactly** between the two aggregates — the "M leg (actual)" row is
0.0000 for all 76 shocks. The content side nets the iad **prediction**, not realised imports,
so every leg wedge is `unrouted content × its own demand`, offset only by what the iad
weights say imports *should* do. The import block's own dynamics (`b0_m_ne`, `b1_m_ne`,
`eps_m_ne`) never touch D. The wedge question is therefore **entirely a calibration-geometry
question about the iad weights and the unrouted contents** — plus the supply-sector doors.

## Finding 1 — the per-leg cover geometry is heterogeneous, and that heterogeneity IS the residual worklist

Per $ of each leg's demand growth [stated: static table, live compiled params]:

| leg | unrouted | iad cover | I-O imports | I-O taxes | I-O supply-VA | cover/imports | cover/unrouted | residual per $ |
|---|---|---|---|---|---|---|---|---|
| c (cnr) | 0.2876 | 0.2394 | 0.2696 | 0.0120 | 0.0061 | 0.888 | 0.832 | **+0.0482** |
| ib | 0.3532 | 0.2627 | 0.2848 | 0.0099 | 0.0586 | 0.923 | 0.744 | **+0.0905** |
| ih | 0.2154 | 0.2218 | 0.1824 | 0.0112 | 0.0218 | 1.216 | 1.030 | −0.0064 |
| g | 0.1120 | 0.1046 | 0.0959 | 0.0067 | 0.0094 | 1.090 | 0.934 | +0.0074 |
| ig | 0.2942 | 0.2627 | 0.2633 | 0.0099 | 0.0210 | 0.998 | 0.893 | +0.0315 |
| x (xoth) | 0.2799 | 0.2842 | 0.1713 | 0.0142 | 0.0944 | 1.659 | 1.015 | −0.0043 |

Two calibration philosophies coexist across the legs:

- **x and ih sit on the old "1 − routed VA behaves like imports" premise** (cover/unrouted
  1.015 and 1.030): they charge imports at 1.66× and 1.22× their true I-O import content, the
  over-charge standing in for their supply-VA content (exports carry 9.4 ¢/$ of mining+ag VA
  that cannot respond). This is the premise §1.-7 recorded as broken by Stages M/N/O, and the
  same anatomy behind the farm-export finding that led to the two-basis split — now measured
  for the *generic* legs.
- **ib and c under-cover even their import content** (92 % and 89 % of I-O imports; 74 % and
  83 % of unrouted), leaving the two largest per-$ residuals: **ib +0.0905/$** (the largest
  of any leg: a 0.0221/$ import-cover shortfall, the largest supply-VA content of any
  domestic leg at 0.0586/$ — mining and ag content of business GFCF — and 0.0099/$ taxes)
  and **c +0.0482/$** (mostly the 0.0302/$ import shortfall on the cnr basis; its supply
  content is only 0.0061/$).
- ig lands on its import content almost exactly (0.998); g slightly above (1.090).

Net product taxes (0.7–1.4 ¢/$ per leg) have **no door and cannot have one** — they are the
purchasers'-vs-basic-prices basis difference, a genuine conceptual E-vs-P wedge component.

## Finding 2 — the dynamic anatomy of the concentrated shocks follows the static geometry exactly

[stated: `wedge_residual_legs_report.txt`]

- **`eps_ib_nm` (residual 0.0274 pp, the #1 item):** at the persistent peak @h=5, IB leg
  +0.0953 against M(iad) −0.0824, plus the induced C leg +0.0217. The whole residual is the
  ib under-cover geometry (0.0905/$ × the dln_ib path) plus the consumption echo. No other
  term exceeds 0.005.
- **`eps_pib` (0.0221 pp):** identical anatomy delayed ~2 quarters (deflator → user cost →
  investment): IB +0.0798 vs M(iad) −0.0695 at @h=7, C +0.0134.
- **The `eps_c` family (`eps_c`, `eps_i`, `eps_s`, `eps_wtH`, `eps_ustp` — high-EC%,
  moderate residuals):** one anatomy — C leg vs M(iad) at the c under-cover ratio, EC
  draining the balance. For `eps_c` at @h=9: C +0.1289, M(iad) −0.0753 (58 % of the leg at
  the peak vs 83 % at impact — the gap grows as the rent-content correction, keyed to the
  slowly-building dwelling stock, lags the consumption flow).
- **`eps_w` and `eps_pQ_nm` (the §1.-15 under-mediated pair):** their non-EC wedge is a
  **composition swing, not a level** — relative-price shocks move ib and x in opposite
  directions (eps_w @h=10: IB +0.0393, X −0.0283; eps_pQ_nm @h=9: IB +0.0442, X −0.0215),
  and because the two legs sit on *different calibration philosophies* the swings do not
  net: ib's under-cover leaves +residue while x's unrouted-basis cover leaves ~none, so
  reallocation itself manufactures wedge. This refines §1.-15's supply-class reading of
  `eps_w`: the market-VA movement is real, and the demand-side non-EC part is this
  ib-vs-x asymmetry.
- **`eps_gprod` (PERMANENT, residual 0.0142 pp):** the small net hides large non-converging
  gross terms at h=200 — M(iad) −0.2453 against C +0.2307 and X +0.1418, with MINING net
  −0.0936 and DWELLINGS −0.0856 growing. The permanent-shock wedge is a knife-edge
  cancellation of leg-level miscovers an order of magnitude bigger than the net. [stated]
- **`eps_pcom` (for the record):** MINING net −0.1266 at @h=29 dominates, EC ~100 % —
  consistent with §1.-14(B)'s clean negative (no second defect behind the mining door).

## What this changes about the worklist

1. **The §1.-16 standing follow-up (routed-VA-aware level re-derivation of the iad legs) now
   has measured per-leg stakes**, and they are larger than the x-leg it was scoped for: the
   **ib leg is the single biggest under-cover in the system** (+0.0905/$ vs x's −0.0043/$),
   and c is second (+0.0482/$). Any re-derivation that moves each leg's cover toward its I-O
   import content redistributes rather than shrinks the aggregate (T1a pinned the aggregate
   elasticity at 1.000), so the wedge gain comes from *geometry*, not from more imports —
   and the supply-VA contents (ib 0.0586/$, x 0.0944/$) would then need an explicit
   disposition: either Stage-M/O-class doors or a disclosed no-door status. That is a
   modelling ruling, not taken here. ⚠ Both `w_iad` twins move in one commit or neither
   (§1.-6 stop condition); §5.44 (marginal-VA-content demand feeds) stays closed and nothing
   here re-opens it.
2. **The composition mechanism (Finding 2, eps_w/eps_pQ_nm) is an argument the per-leg
   geometry matters beyond the level shocks**: equalising the *philosophy* across legs
   (whatever target is chosen) kills the reallocation-manufactured wedge even if the
   aggregate is unchanged.
3. **The irreducible floor is now itemised**: net product taxes (~1 ¢/$ per leg, every leg)
   plus whatever supply-VA content is ruled door-less. No import-side change reaches these.
4. `eps_COE`/`eps_lev` (the remaining concentrated pair) are the same c/ib-leg geometry at
   smaller scale — no separate mechanism found. [stated: report tables]

## Decision arithmetic — what the unit-elasticity pin actually is, and what it leaves free

*(Added same day at the principal's request, before the ruling.)*

**The pin is two pieces, both [stated]:** (a) `beta_m_ne = beta_m_e = 1.00` in the import ECM
targets — wp1044's own BGP restriction, unidentified on AU data (`ln_m` and `ln_d_iad` do not
cointegrate in any tested form; §1.-6); (b) the weight normalisation at
[au_pac.mod:1601-1626](dynare/au_pac.mod#L1601): `w_iad_ne_j = mu_iad_j·w_j / N_iad_ne` with
`N_iad_ne = Σ mu_j·w_j = 0.23315` (compiled), so the weights sum to 1 by construction and a
uniform 1 % demand move produces iad = 1 % ⇒ imports +1 %.

**Why it is not negotiable:** `Σ_j w_j − w_m = 1.000000` exactly, so under uniform demand
growth GDP-E grows `1.23 − 0.23×(elasticity)` — the expenditure identity closes iff the
elasticity is 1 (measured: status quo −0.042 % identity error, both-twins-corrected 0.000 %,
the rejected `κ=μw/w_m` variant −2.435 %; IAD_AUDIT_v2 §2.5). It is equally the BGP
import-share constancy the GN gate protects.

**What it leaves free:** the allocation. The budget per uniform dollar is exactly
`w_m = 0.23`; the `mu_j/N` construction distributes it, currently with a near-unity shave
(`w_m/N = 0.9865`) applied to a μ-vector of mixed provenance — `mu_iad_c = 0.193` and
`mu_iad_ib = 0.276` are still wp1044 FRENCH content transcriptions (vs AU I-O `imp_cnr
0.2696`, `imp_ib 0.2848`), while `mu_iad_x` was re-derived to the AU routed-VA-aware need
basis in v2 (§1.-17). The static-table heterogeneity is exactly this provenance mix.

**The conserved-total theorem (the decision's shape):** because the uniform-move budget is
fixed at `w_m`, **any pure reweighting approximately conserves the total non-EC wedge (ex
taxes) and only reallocates it across legs** — re-deriving the under-covered legs upward
raises `N` and the normalisation claws the increase back from every leg. What reweighting
CAN do is (i) place the residual where shock traffic is lowest, and (ii) put every leg on
ONE philosophy, which kills the composition-manufactured wedge (eps_w/eps_pQ_nm). **Only
doors — Stage-M/O-class expenditure positions for the doorless supply-VA contents — shrink
the total**, because they add absorption beyond the import budget. Quantified (static, per-$
exposure GDP-weighted, taxes retained as floor):

| package | construction | total static exposure | composition wedge | notes |
|---|---|---|---|---|
| status quo | mixed philosophies | 0.0426 | present | exposure concentrated on c (0.0265), the highest-traffic leg |
| A: imp-faithful, no doors | all μ→`imp_j`; shave 1.0154 | 0.0483 | ~eliminated | c 0.0265→0.0077; x −0.0011→+0.0265: honest but re-exposes supply contents |
| C′: v2-need basis everywhere | all μ→imp+doorless-sup; shave ~0.82 | ~0.050 | ~eliminated | uniform philosophy, uniform 18 % shortfall; no level gain |
| B: doors + imp-faithful | Stage-M/O-class doors for ib/x mn+ag content, then A | **~0.015** (≈ taxes only) | eliminated | the only package that shrinks the total; new constructions + rulings |

Caveats: static arithmetic; shock-traffic weighting matters (the c leg drives the largest
shock family, so A/B's c-gain is worth more than the raw totals suggest) — score any
candidate with the existing dynamic census before adopting. Root-displacement risk for
import-block reweights was measured spectrum-free (§1.-6, +3e-6). Both `w_iad` twins move in
one commit or neither. Doors must be falsifiable expenditure claims with I-O-tied
coefficients (§1.-16 discipline), not `sup_rec_E`-class reconciliation lines; §5.44 stays
closed either way.

## ADOPTION RECORD — Package A LANDED (same day, principal's ruling)

**Ruling:** "keep the aggregate import elasticity at 1, it's important that the import
penetration ratio is constant (unless relative prices move) in the long-run. for the rest,
implement what you recommend" → Package A implemented in full.

**What landed** (`au_pac.mod`, derivation `derive_iad_import_basis.py` + output in this
folder): every iad leg's μ re-derived to its AU I-O import content on the like-for-like
carved basis — `mu_iad_c` 0.193→0.215480 (imp_c), `mu_iad_ib` 0.276→0.313865 (**imp_ibx**,
the model's actual leg basis; the csv's imp_ib row is the all-GFCF average and was the wrong
comparator in this note's first static table, since fixed), `chi_iad_ih` 1.4646→1.132839
(imp_ih/0.161), `mu_iad_g` 0.106→0.095941 (imp_g), `chi_iad_x` 0.530945→0.359864 (imp_x/0.337
— the v2 need basis is retired: the oth-leg's doorless supply content is no longer charged to
imports), `q_iad_cnr` leak→imp basis 1.251035, `q_iad_xnr` 1.582860→1.393101 (res/oth share
the within-x factor; farm stays EXACT at imp_xag via the in-mod `q_iad_xag` derivation).
Energy twins scaled by the same AU/FR factors (the chi_iad_ih/chi_iad_x precedent extended;
no AU energy-by-leg source exists). The ig slot keeps the μ_ib proxy, disclosed (+19% vs
imp_gi on a 0.04 leg). The unit-elasticity pin is preserved structurally (N normalisation);
per-leg blended covers land at 0.94–1.02 of I-O targets (measured post-compile, matching the
derivation's predictions to 1e-6).

**Scored** (persistent basis, before → after):
- **Non-EC residual 0.2992 → 0.2158 pp (−27.9%)** — the worklist object.
- Winners as predicted: `eps_ib_nm` residual 0.0274→0.0125 (−54%), `eps_pib` 0.0221→0.0140,
  `eps_c`/`eps_i`/`eps_wtH`/`eps_w`/`eps_COE`/`eps_lev` residuals all out of the top-15;
  composition pair confirmed dead (`eps_pQ_nm` p4+ 0.0281→0.0189, `eps_w` 0.0221→0.0206).
- Costs as predicted, cleanly isolated on the export family: `eps_pcom` p4+ 0.1771→0.2009
  (+13%, now #1), `eps_s` residual 0.0123→0.0239 (now the top residual), `eps_cn` +13%,
  `eps_m_ne` +7%. This is the re-exposed doorless supply content of exports — the doors
  ruling's object, no longer disguised inside the import charge.
- Total persistent wedge 2.2218 → 2.1710 (−2.3%). ⚠ The wedge table's MINING-VA dominant
  group label vanished (eps_pcom's dominant term is now demand-side because the x-leg terms
  grew) — **the mining door is NOT fixed; only the label moved.** Do not misread.

**Battery:** BK 3/3 PASS — HYBRID root 1.090239138, drift +1.57e-05 fired the tripwire as
designed and EIG_PIN.R2 was deliberately re-pinned 1.090222→1.090239 (v2/§1.-17 protocol,
history note at the pin); full-MCE R1 drift −5.89e-06 in tol, no re-pin; VAR clean.
check_nl, check_identities (1)-(3),(6), GN 1.11e-16, weight closure 10/10, Check E,
appendix C/D 9/9 (regenerated), appendix B 373/373 (B07 prose updated), Check I 39/39,
find_dead_names 0/0/0. Pins repinned at the Package A vintage; C18/C21 re-run (see register
§1.-18 for the numbers). Tier-3 owed post-commit (needs clean tree). S09's iad passage
rewritten to the live structure (it described the χ_mcapex=0 branch and the pre-two-basis
equation).

## Owed / not done here

- No model change; no battery owed. The new `.m` is read-only w.r.t. the model; the report
  is gitignore-negated for tracking (§5.25 pattern). Commit is the principal's.
- The re-derivation itself (item 1) is NOT started: it is a content calibration gated on a
  principal's ruling about the supply-content disposition, and it fires the full battery +
  repin when it lands.
