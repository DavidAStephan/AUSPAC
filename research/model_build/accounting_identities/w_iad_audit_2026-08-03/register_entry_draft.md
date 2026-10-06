<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 (rewritten, second pass, against IAD_AUDIT_v2.md) -->

# Register entry — DRAFT, for `research/open project issues.md`

**This draft is REWRITTEN against `IAD_AUDIT_v2.md`** (`research/model_build/accounting_identities/w_iad_audit_2026-08-03/`), which
**supersedes `IAD_AUDIT.md` in full**. The first 2026-08-04 version of this draft was written
against `IAD_AUDIT.md`, and a **second round** of three adversarial reviews
(`REVIEW_dimensions.md`, `REVIEW_econometrics.md`, `REVIEW_provenance-data.md`) then falsified or
materially revised **six** things it asserted, all corrected below: **(1)** the **"74.8%"**
consumption-correction headline — retired; the honest read is **35.1% (status quo) → 82.1% (T1a)**
of the FR-content target, and delivery is **bounded a priori** by a uniform 0.859034 normaliser
residual, not a shortfall to chase further. **(2)** the **`μ_x` pairing** — the `2.09×`
France-vs-Australia export-content ratio belongs to `μ_x = 0.1611` (AU I-O **including**
re-exports, the like-for-like comparator wp1044's own construction implies), not to `0.1396`.
**(3)** the **IRF-cost mechanism** — WITHDRAWN in full; there is **no** `−w_m·dln_m` term anywhere
in `yhat_au`, so "imports cushion the trough" is not this model's wiring, and the real risk channel
is named below. **(4)** the **γ point estimate** — `−0.317 (t 1.81)` is WITHDRAWN, reproduced by no
alignment tried by four independent hands; the reproducible number is `−0.5408 (t +3.19)`, and even
that is **not quotable as a point estimate**. **(5)** the **D4 framing** — what this draft's first
version called "D4" (a missing `×100` on the RER legs) is **relettered `Rescue D-units`** below and
stays REFUTED; the numeral **D4** is reserved, per the audit's own naming ruling, for the
half-demeaned `iad_data` construction defect, which **is** real but has a **provably zero parameter
footprint** wherever a trend is in the specification. **(6)** the **`N_iad_ne` value** —
`0.2571400000`, which mixed two different readings of `μ_ib` across the non-energy and energy
twins, is replaced by the adopted **RULE-NM**'s `0.2543554000`. **None of the six superseded
numbers may be pasted.** The pre-review draft (`IAD_AUDIT_v1_SUPERSEDED.md`) remains not citable.
If an earlier copy of this draft (either version) was already pasted into the register, replace it
in full.

House style. Three edits: **(A)** replaces the `w_iad_*` bullet at §1.-6; **(B)** a new §1 item for
the trade-estimator sign/units convention; **(C)** a §5 stub to be filled only if Tier 1a is
adjudicated. Nothing here is authoritative for parameter *values* — per the truth taxonomy this is a
**ruling** record. IDs: §1.-6 exists; **§1.-7 is proposed as the next free negative ID — verify it
is unused before pasting** (confirmed free this pass, `grep -n '§1\.-7\|1\.-7'` on the live register
returns nothing).

---

## (A) REPLACES the `w_iad_*` bullet at §1.-6

- **`w_iad_*` content-vs-share audit — AUDITED 2026-08-03/04, TWO rounds of adversarial review
  (six reviews total) returned REVISE and were disposed of in full; D1 ruled BUG **against the
  primary source**; fix DESIGNED in tiers and Tier 1a BLOCKED on §1.-4.** Audit of record:
  `research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md` (model-sha1 `83f4a59f`) — **supersedes
  `IAD_AUDIT.md` in full**; both rounds of reviews alongside it; reproducible arithmetic
  `iad_weight_algebra.py`. `IAD_AUDIT.md` and `IAD_AUDIT_v1_SUPERSEDED.md` are retained only so
  citations resolve and are **not citable** for values or verdicts.
  - **⚠ The §1.-6 resolution criterion is DISCHARGED, and the reason it was open was a search
    error.** `wp1044` **is** in `references/`, at **`FR-BDF-update.pdf`** (Dubois, Ducoudré, Martin,
    Petronevich, Seghini, Thubin, Turunen — BdF WP #1044, May 2026), already mapped at
    `documentation/_provenance/STYLE_GUIDE.md:125`. Earlier passes globbed filenames for `*1044*`
    and concluded `[assumed-absent]`. **Every `[assumed-absent]` ruling about wp1044 anywhere in the
    repo is retracted.** Standing lesson: a reference named by content is not a missing reference —
    check `STYLE_GUIDE.md`'s map before declaring absence.
  - **D1 content-vs-share = BUG, source-confirmed.** wp1044 Eq (106) builds a **level index**
    `D_MO = Σ_j μ_j·D_j` and Eq (109) uses only its **log-difference**, so its effective coefficient
    on `Δln D_j` is the **self-normalising share** `κ_j = μ_j·D_j / Σ_k μ_k·D_k`, summing to 1 by
    construction. Eq (109)'s own text: the IAD coefficient *"is constrained to one in order to
    satisfy the balanced growth path condition"* — coherent **only** under the level-index reading
    (`Σ_j μ_j = 1.278`; under a log-sum reading the restriction would deliver `Δm_O = 1.278·Δȳ`,
    violating the very condition it states — the source's own stated rationale is proof of the
    reading). `au_pac.mod:3316` applies the same `μ_j` **directly to growth rates**, and
    `Σ_j μ_j·Δln D_j ≠ Δln(Σ_j μ_j·D_j)` unless all `μ_j` are equal. It is a
    **level-index-vs-growth-sum transcription error**. The distortion factor is `N/w_j` with
    `N = Σ_k μ_k w_k` — **`μ` cancels**, so the ruling needs no appeal to `omega_pc`, to `w_m`, or
    to any accounting claim about import exhaustiveness.
  - **⚠ Claims from the 2026-08-03/04 drafts WITHDRAWN and must not be requoted:** (i) the share
    denominator is **not** `w_m` — the index is defined only up to scale (Eq 108 carries a free
    `β0 = 4.70`), so `Σ_j w_j·μ_j` vs `w_m` **tests nothing** and any "±N% inconsistency" framing
    of it is struck; (ii) `Σ κ_j = 1` is a **normalisation invariant of the construction**, not a
    consequence of imports being exhausted by final demand; (iii) **the "74.8%" consumption-
    correction headline** — it was measured against a Tier-1b target that itself overshoots
    (single-year nominal I-O vs chain-volume expenditure shares); the honest pair is **35.1%
    (status quo) → 82.1% (Tier 1a)** of the FR-content target `(μ_j+μ^e_j)·w_j`, and the residual
    ~15-18% is a **uniform** per-leg shortfall (`w_m·w_m_ne/N_iad_ne = 0.859034` non-energy,
    `w_m·w_m_e/N_iad_e = 0.549479` energy) — it **is** the object `sd_gap` measures, not a defect
    still to chase; (iv) **the `2.09×` export-content ratio pairs with `μ_x = 0.1611`** (AU I-O
    **including** re-exports — wp1044 states its own weights assume imports can be directly
    re-exported, so this is the like-for-like comparator), **not** with `0.1396`
    (`0.337/0.1396 = 2.41×` is the excl.-re-exports ratio; an earlier pass mis-paired them).
  - **The status quo's aggregate elasticity is `1.001828` — two errors cancelling, and this is the
    binding sequencing constraint.** Under a uniform +1% in every component *including* `dln_ib_m`,
    non-energy gives `1.051580` (over-responds +5.16% against an imposed `beta_m_ne = 1.00`) and
    energy gives `0.056530` (**under-responds 17.69×** against an imposed `beta_m_e = 1.00`).
    **Fixing the non-energy twin alone would take the aggregate to `0.952827`** — and, because
    `Σ_j w_j − w_m = 1.000000` **exactly**, the expenditure identity closes iff the import
    elasticity is 1: status quo identity error **−0.042%**, non-energy-only **+1.085%** (**worse
    than the status quo**), both twins **0.000%**. **The two twins must move in the same commit.**
    NE-only, if ever forced anyway, still delivers **86.2%** of the consumption correction (cheap to
    avoid — the energy twin needs no data to re-linearise). All four earlier documents (both drafts
    + both review rounds' round-1 reads) computed `1.0222` because all omitted the mining
    recombination; that figure is struck.
  - **The RULE that fixes the mining leg — RULE-NM, adopted.** Two coherent readings exist for
    wp1044's `μ_ib` against AUSPAC's mining/non-mining split, and the first-pass draft applied
    **one for each twin** (a mixed vector, `N_iad_ne = 0.2571400000`) — this was itself a defect,
    caught by one round-2 reviewer and adjudicated against the other's proposed fix. **v2 adopts
    RULE-NM**: `μ_ib = 0.276` is read as France's **non-mining** content (France's `I_B` is
    essentially all non-mining, and AUSPAC already has an independent AU mining content,
    `omega_m_imp`), unrestated — the model's own reading (`au_pac.mod:3313`: *"strip it from the
    generic `dln_ib` term and route the sole mining channel via `omega_m_imp`"*). **`N_iad_ne` moves
    `0.2571400000 → 0.2543554000`; `N_iad_e` stays `0.0209289000` unchanged.** Diagnostic that the
    mixed vector was wrong: under it the `ib_nm` leg alone sat at an outlier **0.9272** of its
    content-implied target while every other leg sat at 0.813–0.850; under RULE-NM all six legs sit
    at **0.821–0.859**, as they must (uniform normaliser factor + energy mix only).
  - **The correction splits, and the split is the design.** **Tier 1a** — apply wp1044's own
    linearisation using the model's own expenditure weights `w_j`, RULE-NM; **no new data, no AU
    I-O, and `μ_ih` never enters**. Delivers **82.1%** of the consumption FR-content target: leakage
    inside `w_m·dln_m` goes `0.042481 → 0.099346` (**2.34×**), with `ib` 0.52×, `ih` 0.24×, `g`
    0.83×, and **`x` 1.01× — essentially unchanged**. **Tier 1b** — re-base `μ` to AU I-O;
    **DEFERRED**, trigger 6 fires: `μ_ih` cannot be separated from `μ_ib` in
    `io_tables_australia.xlsx` (institutional-sector columns, not asset type — confirmed
    independently by a second reviewer). **The AU energy/non-energy split IS now derivable
    in-repo** (a prior claim that it was not is corrected — `io_tables_australia.xlsx` Table 2's
    `P6` row, row 127, is indexed **by product**; IOIG codes 601/701/1701 carry **65,914/589,795 =
    11.18%** of total imports), which repairs an earlier double-counting objection in the
    illustrative T1b vector, but does not unblock `μ_ih` and Tier 1b stays deferred on three
    grounds (§ below). **Tier 1a′** — add the missing `dln_ig` leg (wp1044's `IG = 0.205`, its
    **second-largest** coefficient, absent from `iad` while `dln_ig` is a live variable at
    `w_gi = 0.04`); rescales **every** `κ` by `0.968768`; **sequence separately**, it is a
    new-variable-reader change — the exact class that has twice displaced the HYBRID root.
  - **Two transcription slips checkable against the source, plus a THIRD, new in the second review
    round.** (i) `IG` dropped from the non-energy vector. (ii) The energy twin's
    `w_iad_e_g = 0.009` is wp1044's **IG** column while `w_iad_ne_g = 0.106` is its **CG** column —
    the twins map the same model variable `dln_g` to two different source columns; immaterial in
    magnitude, material as evidence of a copy never checked. (iii) **NEW: `b1_m_e = +0.38`
    (`:1846`, used at `:3370` as `+ b1_m_e*dln_m_e(-1)`) is a SIGN FLIP against wp1044 Table 3.8.7's
    `β1 = −0.38`.** A damping AR(1) term is compiled as amplifying: cumulative energy response
    `1/(1−0.38) = 1.613` as compiled vs `1/(1+0.38) = 0.725` at the source value — **2.2×**, on the
    exact leg any IAD renormalisation moves. Dynamic consequence **not measured**
    `[assumed-absent]`. **This is an estimation decision for the human and must be ruled BEFORE, and
    not bundled into, the commit that renormalises the same block** (new stop condition; both
    reviewers who read wp1044 first-hand agree, and independently corroborate that wp1044's own
    non-energy relative-price elasticity, `β1 = 1.05, s.e. 1.16`, is insignificant in France too, on
    a different regressor). Separately, `estimate_trade_imports.m:145-148` attributes four values to
    wp1044 (`0.06`, `1.5`, `-0.4`, `0.23`) **none of which appear in wp1044 or wp736's import
    block**.
  - **D2 foreign provenance = BUG, conclusion stands, fix DEFERRED.** The values are wp1044 Eq (106)
    verbatim minus `IG`; differ from every one of wp736's own five (0.194/0.094/0.252/0.197/0.150/
    0.305), which dates the transcription to the 2026 update. **The disclosure is false in six
    lines across four files, not two** (a prior count of "two" undercounts by 3×) — two of the six
    claim "AU I-O", one is a **paper section** (`documentation/paper_sections/10-trade.md:204`, so
    the RDP inherits it), and one further site (`documentation/paper_sections/10-trade.md:150`)
    separately makes a **false-magnitude** claim ("higher import content" for mining capex; two
    other sites that use similar wording ("its own import content", "the sole mining-capex import
    channel") are, on inspection, TRUE and are not part of the false-provenance count). AU I-O
    contents are derivable in-repo, **including the energy split** (a prior claim to the contrary is
    corrected above), and disagree with the transcribed vector, but are **not** promotion-grade
    (single-year nominal basic-price frame closing only for the `C` column — `G`/`GFCF`/`X`
    residuals 0.052/0.058/0.030; `μ_ih` unobtainable; and the provenance record `DATA_DICTIONARY.md`
    cites for the *existing* I-O weights, `build_io_bridge.py`, is a **deleted file** — ten dead
    citations across four documents, not five). Re-basing delivers a further **18.1%** of the total
    correction (not the ~25% a prior draft estimated, which rested on the retired 74.8% arithmetic).
    **`omega_pc = 0.2162` is an ORPHAN, not merely unreproduced** — it matches **none** of its
    claimed sources (not the artefact's own imposed 0.23, not its free Step-1 estimate 0.2038, not
    wp1044's 0.23, not AU I-O's 0.1708) and four documents circulate 0.23 as the model's value while
    the model runs 0.2162; `omega_m_imp = 0.174` likewise has no reproducing artefact. **v2's D1
    correction uses `omega_pc` nowhere** — the fix is a normalisation and the distortion factor
    `N/w_j` is `μ`-free — so `omega_pc`'s provenance is a pure Tier-3 register item, opened below.
  - **AUDIT L7 (2026-06-11) engaged, not contradicted.** L7 ruled *"these are IMPORT-CONTENT
    coefficients … NOT shares … the audit's sum-to-1 expectation was mistaken"*. **L7 is right about
    the nouns and about the level frame**; what it missed is that wp1044 never puts contents on a
    growth rate. `au_pac.mod:1821`'s comment is a faithful record of a ruling that was correct about
    the nouns and wrong about the slot. (Note `1.278 − 1.073 = 0.205` exactly — the whole `Σ ≈ 1`
    coincidence in the compiled vector is simply the arithmetic of the dropped `IG` leg.)
  - **D3 estimator mis-specification = BUG of the EVIDENCE, not of the block; the first draft's
    re-diagnosis is WITHDRAWN; it is not the root defect.** The first draft's `a₂ ≈ b0(β−1)`
    mechanism and `β̂ = 1 + a₂/b₀ = 0.9828 ± 0.0508` are **refuted by their own pre-registered test**
    (the HP-absorption coefficient reads **≈1.66**, not ≈1, in **four** independent replications,
    `R² ≈ 0.974` not >0.99) and are struck, along with the scouting brief's `β̂ = −0.0173`. **β and γ
    cannot be estimated on this data at all** — `ln_m` and `ln_d_iad` are **not cointegrated in any
    specification tested** (Step-2 ECM `t` on `z(-1)` = **−1.98**, N=131, against a
    Banerjee/MacKinnon 5% cv ≈ **−3.5…−3.8**, not the DF/OLS value a prior draft used). **A further,
    separate finding, new this round: `au_pac.mod:1838`'s own cited `"t = −2.01, N = 126"` for
    `b0_m_ne` is that SAME Step-2 statistic compared to the WRONG critical value (≈−1.96)** — it
    fails to reject no cointegration on either reading; `b0_m_ne` is **calibrated-by-OLS**, not
    "estimated and significant" (T0-f). The half-demeaned `iad_data` mixing **demeaned** `dln_c`/
    `dln_ib` with **raw** `dln_ih`/`dln_g`/`dln_x` (this draft's original "D4", renamed below) is
    **real but does NOT explain the failed identification** — that failure is the absence of
    cointegration, which is provably D4-invariant.
  - **`beta_m_ne = 1.00 (imposed)` is CORRECT AS WRITTEN, for the strongest available reason — do
    not re-open it.** Not "β̂ is dispersed" (a symptom — β̂ spans **0.135 → 3.16** as a function of
    the detrending choice alone, four independent hands), but that *the cointegrating relation the
    estimator presupposes is absent from the data, so β has no sampling interpretation at all.* It
    is also wp1044's own imposed BGP restriction. **`au_pac.mod:1834` gets NO EDIT.**
  - **`gamma_m_ne = -0.40` STAYS CALIBRATED-DISCLOSED as a STABILITY-MOTIVATED CONSERVATIVE FLOOR —
    Tier 2 is WITHDRAWN, not merely deferred.** The `results_imports_dl.txt` label *"gamma
    WRONG-SIGNED (+) → AU cannot identify relative price"* **is** a reporting error: the recovery
    omits a `÷100` (percent LHS on a FRACTION-class `s_gap_proxy`) **and** a sign flip
    (`s_gap_proxy` up = APPRECIATION, model `s_gap` up = DEPRECIATION — written down at
    `estimate_rer_commodity.m:9-12` and applied by no trade estimator). **Corrected, every AU
    estimate is right-signed.** But no point estimate survives: the production-spec reproduction
    (γ = −0.5408, t = +3.19, `s_gap` contemporaneous, reproducing the committed `−0.548 (t 3.26)` to
    1.3%) is **the only reproducible number**; a prior draft's `−0.317 (t 1.81)` column is
    **WITHDRAWN — reproduced by no alignment tried by four independent hands** (its cause is
    unresolved, but the fact it is unsupported is settled 3-to-1). Levels coefficients on the
    **stationary** `s_gap` are attenuated (`ρ(s_gap) = 0.7846`, half-life 2.4q, vs an import
    half-life ~14q at `b0=0.048` ⇒ attenuation factor 0.1488, **6.7×**), so `−0.5408` implies an
    unattenuated ≈**−3.6**; unattenuated reads this round scatter **−0.60 … −6.61**, several on
    statistically meaningless denominators. **Ruling: disclose sign and attenuation, never an
    interval or a point estimate.** Both the earlier `−0.15…−1.68` range and a reviewer's own
    `−1.1…−4.4` counter-range are **struck**. `−0.40` is retained not as a midpoint but because
    every unattenuated read is larger in magnitude, and because tripling `|γ|` triples the
    FX→trade→`yhat`→Taylor loop gain in a model with **0.0396%** of HYBRID band left. **`:1835`'s
    conclusion is VINDICATED; only its stated reason ("can't identify" attributed to a wrong sign)
    was a reporting error.** This is *not* a violation of "never impose a stylised fact against a
    significant estimate" — no estimate here is significant once the test is the right one.
  - **D4 — RENAMED AND REDEFINED. The numeral "D4" in this and all future citations of the audit
    means, and only means, the demeaned/raw mixing in the estimator's `iad_data`
    construction — never the missing-`×100` RER candidate a prior draft called "D4".** That
    candidate is **relettered `Rescue D-units`** and stays REFUTED — now three times, most recently
    from the model's own **visible bridges**: `:2942`
    (`kappa_spill*share_n_m*(100*(dln_ib_m − dln_k_m))`), `:2558` (`b3_ibm*(dln_pcom/100)`),
    `:3342`'s own `s_bar/100` all show the `100×` bridge lives at the point of use elsewhere;
    `ln_d_iad_ne` is FRACTION class and `gamma_m_ne = −0.40` **is** an elasticity of 0.40; the
    `100×` lives in the estimator, not the model. **Do not chase it a third time.**
    **The real D4 is a REAL construction defect, but NOT the root, with a PROVABLY ZERO parameter
    footprint.** `iad_raw(t) − iad(t) = 0.489666 %/q` for **every** `t` (measured sd of the
    difference: **2.7e-16**), so cumulated it is **exactly** a linear trend, exactly collinear with
    `[1,t]`. Verified numerically, not argued: γ, β, `b0`, `b1` and every ADF verdict are
    **identical** with and without the correction in every trend-inclusive or HP specification; only
    `δ` moves (by exactly `β̂ × 0.489666`), and correcting D4 makes the β/δ collinearity **worse**
    (`R²(ln_d_iad~1,t)` **0.8718 → 0.9702** — the causation a prior draft asserted runs the wrong
    way). D4's real footprint is (a) one narrative number ("imports outgrow demand 3.8%/yr" becomes
    1.91%/yr corrected, and **exactly 0.00%/q** in the model's own basis, since `g_m = g_y`) and
    (b) the **no-trend** specifications only, which happens to be the model's own case (β̂
    3.16→1.54, γ −0.191→−0.447).
  - **⚠ Tier 1a is BLOCKED on §1.-4, and the displacement channel now has a NAME, not just a
    category.** `m_gap → tb_gap (:3223) → nfa_gdp (:3231) → s_gap` through the **live**
    `−alpha_s_nfa*(nfa_gdp(-1) − nfa_bar(-1))` FEER term (`alpha_s_nfa = 0.002`, present in **both**
    `PVMODE_iuip` branches, `:3197`), running directly into the FX/UIP block that `check_bk.m:92-108`
    guards (the `beta_uip` jumper). It has twice displaced that root (+0.049%, +0.042%); remaining
    slack **0.0396% of level** and `check_bk.m:100` carries a standing prohibition on a third
    widening. **The root-displacement analysis is a hard precondition, not a follow-up, and must
    analyse this named mechanism, not a generic "BK gamble".**
  - **⚠ WITHDRAWN — the IRF-cost mechanism a prior pass implied has NO basis in the model's wiring
    and must not be requoted.** There is **no** `−w_m·dln_m` term anywhere in `yhat_au`: `ln_Q` is
    built bottom-up from VA (`:2778`, no import leg) and `dln_Q_nm_dem` (`:3522`) has no import leg
    by its own comment (`:3510`). The complete reader set of `dln_m` is `ln_m_level` (`:3194`,
    nominal reporting only), `yhat_dom` (`:3456`), `ln_Q_E` (`:3476`), `ln_Q_div` (`:3490`);
    `yhat_dom`'s only reader is `yhat_nm` (`:2398`) — the non-market VA/employment block, not
    aggregate demand. Any "the trough gets shallower because imports cushion GDP" framing has no
    mechanism and is deleted in terms. **The two real channels are the belief-layer path
    (`dln_m→yhat_dom→yhat_nm→` frozen `h_pac_*` vectors, sign not determinable by inspection) and the
    `alpha_s_nfa` external-stabiliser path above**; channel (ii) is the risk story and cuts against
    the fix.
  - **Framing correction to carry forward.** A composition fix does **not** primarily move
    `eps_m_ne`'s 16.9% share of `var(sd_gap)`: `eps_m_ne` enters `:3350` at a round **calibrated**
    `stderr 0.01` (`:4613`), so the basis change does not alter the shock's assumed size. The target
    is `sd_gap`'s **G1** "uncovered demand content" group (β 53.2%), specifically **G1c = 0.2782**,
    directly hit through `sd_gap`'s largest single leg (`L1`, `w_c·d̃ln_c`, β 0.7515). **Tier 1a does
    NOT touch `G1x = 0.3185`** — the export leg moves 1.01× under the linearisation, i.e. not at
    all; only Tier 1b would reach it. Predicted sign on `std(sd_gap)`: **down**, magnitude
    unmeasured **and bounded a priori** by the 0.859034 uniform residual, and `ib`/`ih`/`g` move the
    other way. **Do not promote the honest `eps_m_ne` residual (0.0245–0.0264 FRACTION, ~2.6–2.8×
    the compiled 0.01)** — it is the residual of a regression with `R² ≈ 0.04` and a unit root, i.e.
    misspecification, not shock; promoting it would scale the variance contribution ~6.8× and make
    the diagnosis worse.
  - **Tier 0 is now SEVEN comment corrections, not four, and stays bit-identical / zero stability
    risk — do it regardless of everything else.** T0-a (the declaration, restated against Eq 106's
    level-index frame), T0-b (the "mining capex is import-heavy" claim, falsified by the compiled
    parameters — `omega_m_imp=0.174 < w_iad_ne_ib=0.276`), T0-c (`gamma_m_ne`'s rationale, retracting
    only the stated reason), T0-d (energy weights' provenance + the `dln_g`↔IG/CG mapping slip),
    **T0-e NEW** (energy ECM header: "no AU split" is false + the `b1_m_e` sign flip, value
    unchanged pending the human ruling above), **T0-f NEW** (`b0_m_ne`'s over-claimed `t=−2.01`),
    **T0-g NEW** (the energy IAD equation comment, records the RULE-NM rationale at point of use).
    All fourteen exact-substring counts (the seven Tier-0 blocks plus the Tier-1a equation/comment
    sites) verified at `=1` in **both** the working tree and `git show HEAD:dynare/au_pac.mod`.
    Separately, `au_pac.mod:1714` states `m_ib (=0.670678,` against a **compiled**
    `m_ib = 0.660878871958`; a prior draft's own `phi_mcapex_dom = 0.553980` citation was that stale
    literal carried forward — the compiled value is `0.5458859482373081` (Check-G class, T3-9).
    Tier 3 (estimator + paper hygiene) covers **five** copies of the weight vector, not three:
    `au_pac.mod:1822-1826`/`1828-1832`, `estimate_trade_imports.m:23-27`,
    `estimate_trade_imports_dl.m:23-27` (the **production** estimator),
    `estimate_trade_imports_dl_precovid.m:21-25`, `make_rdp_decompositions.m:506` — plus **ten**
    hygiene items total (§9 of the memo), including the `make_rdp_decompositions.m` date-grid bug
    (`:497,500`: `vol_dates_m` 1959Q4→1959Q3, `est_dates_m` 1993Q1→1993Q2) that makes the RDP's
    import decomposition wrong for **three** independent reasons.
  - **Next action:** run `data/pac_blocks/iad_basis_experiment.m` (Phase 0 — measurement only, no
    model change, zero stability risk; spec at `IAD_AUDIT_v2.md` §7 — the implementer writes it, the
    main session runs it). ⚠ Its assert **A8** must be a REPORT, not an assert (the VINTAGE ROW):
    the `a1` three-way replication disagreement is now **RESOLVED** — one reviewer independently
    reproduces the tracked artefact's `a1 = −0.2560` exactly and excludes `dln_ih` alignment as the
    cause, so the earlier "two faithful re-implementations disagree" framing is itself withdrawn —
    but **three live data vintages coexist in the folder** (`results_imports.txt` at N=126;
    `trade_price_data.mat` mixed-vintage, volumes 2025Q4 / TWI 2026Q2, N=130;
    `data/model_data_quarterly.csv`'s `A2304114F` now to 2026Q1, N=132) and no assert may compare
    across them.
  - **⚠ Do NOT require the experiment to adjudicate the basis on fit.** Both review rounds establish
    the estimator has no power over β or γ; D1 is an accounting question settled against wp1044's
    construction and against AUSPAC's own GDP-E closure identity. Requiring a fit improvement would
    be requiring evidence from an instrument known to be blind.

- **`s_c` decomposition in `build_io_bridge`** (measurement only; **unchanged, still open**): split
  `1 − m_c − n_c − omega_pc = 0.154` into {dwellings, mining, ag, net product taxes, basis
  residual} and reconcile `omega_pc` (price frame, **now an orphan, see above**) vs `1 − m_c − n_c`
  (quantity frame) vs `w_nm_m = 0.171851` (raw basis). It is a precondition for **Tier 1b only** —
  the audit establishes that **Tier 1a needs none of it**.

- (Reinforced, already open as §1.-4) **HYBRID root-displacement analysis** — now a hard gate on
  Tier 1a, and must specifically analyse the named `m_gap→tb_gap→nfa_gdp→s_gap` / `alpha_s_nfa`
  mechanism above, not a generic accounting-offset argument. Remaining band slack **0.0396% of
  level**.

- **NEW Tier-3 register items opened by the second review round** (details: memo §6/§9, audit §6.4):
  **T3-6** `omega_pc = 0.2162` is an orphan — no source reproduces the compiled value, four
  documents quote 0.23 instead; `omega_m_imp = 0.174` likewise has no reproducing artefact.
  **T3-7** `b1_m_e` sign flip vs wp1044 (rule before Tier 1a; see above). **T3-8** `w_m_e = 0.05`
  (ABS 5368 merchandise-trade share) vs 11.18% (2021-22 I-O import content) — different concepts,
  not asserted as an error, but the "both twins or nothing" stop condition is linear in it.
  **T3-9** `au_pac.mod:1714`'s stale `m_ib`/`phi_mcapex_dom` literals (above). **N4** extend
  `build_io_bridge.m` to emit the `mu_*` rows including the energy split, and retire the **ten**
  dead `build_io_bridge.py` citations (a prior sweep found five; the true count is ten, across
  `paper_redraft/4-2-supply.md` ×6, `model_spec/02-supply-potential.md`,
  `paper_sections/04-potential-supply.md`, `DATA_DICTIONARY.md` ×2) — Tier-1b precondition.

---

## (B) NEW §1 item — trade-estimator RER sign/units convention

### 1.-7 ★ Trade-estimator RER sign/units convention omitted repo-wide (opened 2026-08-03)

- `data/prepare_trade_price_data.m:163` builds `s_gap_proxy = ln_twi − HP1600(ln_twi)` in **raw log
  points (FRACTION class** — measured this pass sd 0.05652, max |·| 0.21356), and the RBA TWI
  convention is **up = AUD APPRECIATION**. The model's `s_gap` is **up = DEPRECIATION**
  (`au_pac.mod:1408`). Both facts are already written down in-repo at
  `estimate_rer_commodity.m:9-12`, together with the required flip.
- **Neither trade estimator applies the flip, and neither applies the `÷100`.** Affected files (all
  read `D.s_gap_proxy` raw): `estimate_trade_imports.m:109`, `estimate_trade_imports_dl.m:116`,
  `estimate_trade_imports_dl_precovid.m:120`, `estimate_trade_exports.m:57`,
  `estimate_exports_tradingpartner.m:32`, `estimate_exports_trendbreaks.m:19`,
  `estimate_trade_ecm_refit.m:23`, `make_rdp_decompositions.m:454,542`. `estimate_rer_commodity.m`
  is the **only** one that gets it right.
- **Consequences outside the import block, stated with both halves** (presenting only the favourable
  half is not admissible — that framing was itself withdrawn once): from `results_exports.txt`,
  `b3_x` corrects `−7.5603 → **+0.0756**` — right-signed and close to the imposed `0.10`, so
  `au_pac.mod:1528`'s *"AU OLS wrong-signed/insig"* is **FALSE on "wrong-signed"** and true on
  "insignificant" (t = −1.14). But `gamma_x` corrects `+10.81 → **−0.108**` — **wrong-signed for the
  model** against the compiled `+0.4`, so `:1548`'s *"AU can't identify it"* survives, on sign as
  well as on significance (t = +0.57). **The flip helps the SR coefficient and hurts the LR one.**
- **Action:** a single self-asserting helper (`s_gap_model_convention(D)` returning
  `−D.s_gap_proxy/100` with a units assert `max|·| < 0.5` on the input) — or the equivalent naming
  discipline `s_gap_model = -D.s_gap_proxy;` immediately after load, printed `/100` and labelled
  `[model convention, dimensionless]` for every affected coefficient — plus a header note in every
  caller, so the convention cannot be dropped again. **Do NOT re-calibrate `b3_x`, `gamma_x` or
  `gamma_m_ne` in the same pass** — one estimation change at a time, per the HYBRID slack, and per
  §1.-6 the corrected import γ does not survive a cointegration test anyway.
- **Ruling recorded now so it is not re-derived:** the phrase *"AU OLS wrong-signed"* in a
  trade-parameter comment is **presumptively an artefact of this convention omission** and must be
  re-checked against the flip before it is quoted — **and a corrected sign is not by itself grounds
  for a repin**; the cointegration/attenuation tests of §1.-6 apply. `corr(s_gap_proxy, dln_pcom)`
  is a **printed diagnostic only, never an assert** — its sign flips under an alignment error and
  cannot guard anything.

---

## (C) §5 stub — fill ONLY if Tier 1a is adjudicated

> Paste as §5.NN only after Phase 3 completes or is abandoned; leave out entirely if the pass ends
> at Tier 0/Tier 3. Check the live register's highest `§5.NN` before assigning a number (last used
> at the time this draft was written: §5.44, the marginal-VA-content rejection this audit's §1.-6
> arose from).

### 5.NN `w_iad_*` share-form conversion (Tier 1a) — {{TO-FILL: ADOPTED / REJECTED / PARKED}} {{TO-FILL: date}}

- Verdict: {{TO-FILL}}. Both twins moved in the same commit: {{TO-FILL: yes/no}} — **if no, the
  change must not have landed** (§1.-6 sequencing constraint: non-energy alone degrades the
  aggregate elasticity from 1.001828 to 0.952827, worse than the status quo on the GDP-E closure
  identity).
- Vector landed (RULE-NM, derived-in-`.mod` per Check-H, not hand-typed literals):
  `w_iad_ne_{c,ib,ih,g,x}` = {{TO-FILL}} (comparators 0.417329 / 0.141062 / 0.037978 / 0.083348 /
  0.331229); `s_iad_ne_ibm` = {{TO-FILL}} (comparator 0.088931); energy twin {{TO-FILL}}
  (comparators 0.709545 / 0.043481 / 0.002867 / 0.086005 / 0.167233). Check H closure rows added:
  {{TO-FILL: yes/no}}, recombined `Σκ` = {{TO-FILL, 10 dp}} on both twins, plus the `μ` back-out
  assert (`w_iad_ne_j·N_iad_ne/w_j = mu_iad_j`, 1e-9).
- `dln_ig` leg (Tier 1a′): {{TO-FILL: landed separately at <sha> / not landed}}.
- `b1_m_e` sign ruled before this commit, per stop condition 2: {{TO-FILL: date/ruling — must
  precede, not be bundled with, this commit}}.
- Delivery: `std(sd_gap)` {{TO-FILL}} (was 2.0692, predicted to fall, bounded by the 0.859034
  normaliser residual — not guaranteed); G1 β {{TO-FILL}} (was 0.5324); G1c {{TO-FILL}} (was 0.2782,
  the actual target); G1x {{TO-FILL}} (was 0.3185, **expected unchanged** — Tier 1a moves the export
  leg 1.01×, i.e. not at all); `eps_i` `yhat_au` trough {{TO-FILL}} (was −0.377% @Q8, re-founded as
  a **belief-layer perturbation test**, not an accounting offset — see the withdrawn IRF-mechanism
  note above). ⚠ `eps_m_ne`'s variance share is **not** the target and its `stderr` was **not**
  re-derived (the honest residual is misspecification variance from an `R²≈0.04`, unit-root
  regression, not shock variance).
- Stability: HYBRID `max|eig|` {{TO-FILL, 9 dp}} (was 1.087599179; analytic `1/beta_uip =
  1.086956522`; band 1.088592, slack 0.000430 = 0.0396% of level). Widening {{TO-FILL: NOT required
  / REQUIRED ⇒ prohibited by `check_bk.m:100`, not negotiable by argument}}.
  §1.-4 root-displacement analysis (naming the `m_gap→tb_gap→nfa_gdp→s_gap`/`alpha_s_nfa` mechanism)
  completed {{TO-FILL: date / NOT DONE ⇒ this must not have landed}}.
- If REJECTED, the trigger that fired: {{TO-FILL: stop condition #N (of six — see `IAD_AUDIT_v2.md`
  §6.3), with the measured number}}. **Do not re-propose without** {{TO-FILL}}. Surviving machinery
  (`iad_basis_experiment.m`, `iad_weight_algebra.py`, the derived AU content vector) is retained —
  do **not** re-derive it.
- ⚠ Regardless of the Tier-1a verdict: the **Tier-0 seven comment corrections stand**,
  `beta_m_ne = 1.00` keeps **no edit**, `gamma_m_ne` stays **−0.40 CALIBRATED-DISCLOSED as a
  stability floor**, and Tier 1b stays deferred on the `μ_ih` blocker (Tier 2 is **withdrawn**, not
  parked).
