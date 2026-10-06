<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: fd87bb6 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# SPEC A — Demand-aggregate adding-up closures, held BY CONSTRUCTION

**Workstream A of the weight-closure project.** Deliverable status: SPEC ONLY — no file
outside `research/model_build/accounting_identities/weight_closure_2026-08-02/` has been modified. `au_pac.mod` edits are given
as Edit-ready old/new pairs (§4); the checker (§5) and pre-commit wiring (§5.4) are specs;
the builder upgrade (§6) is a design document.

All parameter values verified live 2026-08-02 against the FRESH compiled model object
(`model_facts.py --check`: `mod_sha1=19426a...`, `head=fd87bb6`, 411 endo / 93 exo / 642
param). Every equation quote below was re-read from `dynare/au_pac.mod` in this session, not
carried from a summary. Evidence markers: [stated] = read from code/compiled object;
[computed] = my arithmetic from [stated] inputs; [inferred] as labelled.

**REVISED 2026-08-02 after independent math review.** Where any earlier text conflicts with
the appended **MATH REVIEW REVISION** section (end of file), the revision GOVERNS. Load-bearing
patch/checker content has additionally been fixed in place (E1, E9, E10, §3, §4.3, §5.1–§5.4,
§6 RAS targets), and a new patch **E14** (§4.4) covers the missed gate reader
`dynare/gates/check_identities.m`. The former `--write-artifact` /
`dynare/aux/weight_closure_derivation.txt` design is WITHDRAWN (revision R2/R6).

**Check G note for whoever commits this file:** fenced code blocks below necessarily quote
pre-patch literals verbatim (they are Edit `old_string`s and must stay byte-exact). Commit
this spec in the SAME commit as the `au_pac.mod` patch + regenerated
`dynare/aux/model_object.json`; if Check G flags a fenced pre-patch line, that hit is
expected and the sanctioned response is to append ` [superseded]` to the flagged *prose*
duplicates (already done throughout the prose here) — never inside the fenced `old_string`
blocks, whose exactness is load-bearing.

---

## 1. DERIVATION — the exact closure sum S

### 1.1 Market aggregate

Live equation, verbatim (`dynare/au_pac.mod:3486`, tag `name='dln_Q_nm_dem'`) [stated]:

```
dln_Q_nm_dem = w_c*m_c*(dln_c-g_c) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_ib*(dln_ig-g_g) + w_x*m_x*(dln_x-g_x) - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm;
```

with `yhat_nm_dem = ln_Q_nm_dem - w_qn_nm*ln_QN_nm - kappa_mqc*qn_m_abs + w_qn_nm*eps_q`
(`au_pac.mod:3498`; `kappa_mqc = 0`, RETIRED, `:1534`) [stated], and
`phi_mcapex_dom = (1 - omega_m_imp) * m_ib` — a **derived** parameter assignment, not a free
literal (`au_pac.mod:1721`; `omega_m_imp = 0.174` at `:1702`, `w_ib_m = 0.21` at `:1722`)
[stated].

**Thought experiment defining S.** Put a uniform permanent +1 into *every* demand-growth
channel the equation reads: the six bracketed growth-deviations `(dln_c-g_c)`,
`(dln_ib-g_ib)`, `(dln_ih-g_ih)`, `(dln_g-g_g)`, `(dln_ig-g_g)`, `(dln_x-g_x)` **and**
`dln_ib_m`. Including `dln_ib_m` is not optional: `dln_ib_m` is itself a de-drifted, SS=0
growth deviation (`au_pac.mod:3482`, the C4 comment: "dln_ib_m's own SS=0 (:3740-area
steady_state_model)"; the earlier `:243-244` citation was the bare var-block declaration —
corrected by math review R10) [stated], and the C4 comment block states the
aggregation identity `ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc` with
`diff(ln_ib_m_cyc) == dln_ib_m` exactly (`au_pac.mod:1715-1717`) [stated] — so a uniform +1
to `dln_ib` that held `dln_ib_m` at 0 would be an implicit *composition shift* (all of the
extra capex forced into non-mining), not a uniform expansion. Under the uniform experiment
the equation picks up, per quarter:

```
S = w_c*m_c
  + w_ib*m_ib*(1 - w_ib_m)          [ib leg net of the mining strip]
  + w_ib*phi_mcapex_dom*w_ib_m      [C4 domestic-content add-back]
  + w_ih*m_ih
  + w_gc*m_g
  + w_gi*m_ib                       [govt investment rides the m_ib content]
  + w_x*m_x
  = SUM6 + w_ib*w_ib_m*(phi_mcapex_dom - m_ib)
```

where `SUM6 = w_c*m_c + w_ib*m_ib + w_ih*m_ih + w_gc*m_g + w_gi*m_ib + w_x*m_x`.

**Closure condition:** `S = w_qn_nm`. Rationale [stated, equation structure; scale and
framing corrected by math review — revision R5 GOVERNS]: while a uniform expansion runs,
`yhat_nm_dem` accumulates `S − w_qn_nm` per quarter of expansion, and the realized gap feeds
headline `ln_Q` (`:2754`), the pQ/n VAR readers (`:2182`, `:2293`), `b2_pQ` (`:2310`), the
`b3_ib` growth accelerator (`:2342`), `b5_n` (`:2352`). **Scale, honestly stated:** the model
has NO permanent growth-RATE shock — all drifts are fixed parameters
(`g_y = g_c = g_ib = g_ih = g_x = g_m = g_g`, `au_pac.mod:1185-1194`), `ln_lambdaN_LR` is a
random walk in the LEVEL (`:2879`) approached by `ln_lambdaN` at `rho_lambdaN = 0.95`
(`:2882`), and `dln_pop_bar` is stationary AR (`:3688`) [stated]. Every trend shock therefore
delivers a permanent LEVEL shift with a FINITE cumulated growth deviation, so the residual
produces a bounded one-off wedge `(S − w_qn_nm) × (permanent log-level shift)`, drained at
`theta_dem = 0.05` (half-life 13.5q): a +1% permanent shift injects ≤ 0.0086% into
`yhat_nm_dem`, i.e. ≤ 0.0148% expressed as the sector gap `yhat_nm_dem/w_qn_nm` that all
five behavioural readers take (`:2182, :2293, :2310, :2342, :2352`) [computed]. The
unbounded reading `(S − w_qn_nm)/theta_dem = 0.173` would require a permanent growth-rate
shock that does not exist in this model. The `.mod:1600` "LOAD-BEARING for the
GDP-P=GDP-E reconciliation" gloss is quoted [stated] but is itself overreach — GDP-E
(`ln_Q_E`, `:3446`) is built from `w_i` only and never reads `m_*`/`n_*` (revision R4); E1
no longer repeats it.

**Current values** [stated, compiled: `w_c=0.55, w_ib=0.13, w_ih=0.06, w_gc=0.20, w_gi=0.04,
w_x=0.25` (`:1588-1598`); `m_c=0.535742, m_ib=m_ih=0.670678, m_g=0.299821, m_x=0.343808`
(`:1602-1606`, all [superseded] by this spec); `w_qn_nm=0.5830` (`:1650`)]:

| quantity | value [computed, exact decimal arithmetic] |
|---|---|
| `SUM6` | 0.59483024 |
| strip-net `w_ib*w_ib_m*(phi_mcapex_dom − m_ib)` | −0.0031858546356 |
| **S (full)** | **0.5916443853644** |
| residual `S − w_qn_nm` | **+0.0086443853644** (≈+1.48% relative; dynamic effect — correctly scaled, revision R5 — a ≤0.0148% transient sector-gap wedge per +1% permanent level shift, half-life 13.5q at theta_dem=0.05; the earlier "+0.86 pp of GDP-worth" level framing is retired) |
| six-leg-only residual `SUM6 − w_qn_nm` | +0.01183024 (the `.mod:1600` "~=" wedge, quoted there as 0.5948 vs 0.5830 [superseded]) |

**Convention adopted: S = the full reading (0.5916443853644), not SUM6.** The six-leg sum is
what the historical `.mod` comment tracked, but it corresponds to a composition-shift
experiment (mining capex frozen while total capex expands). Because `phi_mcapex_dom` is
derived in-mod as `(1−omega_m_imp)*m_ib`, S is homogeneous of degree 1 in the vector
`(m_c, m_ib, m_ih, m_g, m_x)` — so one scalar closes either convention exactly; the
alternative factor under the SUM6 convention would be 0.980111569311 [computed], rejected.

### 1.2 Non-market (nmk) aggregate

Live equation, verbatim (`dynare/au_pac.mod:3543`, tag `name='dln_Q_nmk_dem'`) [stated]:

```
dln_Q_nmk_dem = w_c*n_c*(dln_c-g_c) + w_ib*n_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ih*n_ih*(dln_ih-g_ih) + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_ib*(dln_ig-g_g) + w_x*n_x*(dln_x-g_x) - theta_dem_nmk*yhat_nmk_dem(-1) + w_qn_nmk*g_y;
```

with `yhat_nmk_dem = ln_Q_nmk_dem - w_qn_nmk*ln_QN_nmk + w_qn_nmk*eps_nmk` (`:3549`)
[stated]. The ib leg carries the same mining strip but **no** C4-style add-back — mining
capex is treated as having zero non-market content (verified against the equation text;
[stated]).

Same uniform experiment (including `dln_ib_m = +1`):

```
S_nmk = w_c*n_c + w_ib*n_ib*(1 - w_ib_m) + w_ih*n_ih + w_gc*w_nm_g + w_gi*n_ib + w_x*n_x
```

**Closure condition:** `S_nmk = w_qn_nmk`, by the mirrored stationarity argument for
`yhat_nmk_dem` (feeds `ln_Q_nmk` at `:2696` → headline `ln_Q` at `:2754`).

**Current values** [stated: `n_c=0.081823` (`:1774`), `n_ib=n_ih=0.013219` (`:1782-1783`),
`n_x=0.029501` (`:1784`) — all [superseded] by this spec; `w_nm_g=0.581727` (`:1765`),
`w_qn_nmk=0.1849` (`:1651`)]:

| quantity | value [computed] |
|---|---|
| govt own-production leg `w_gc*w_nm_g` | 0.11634540 |
| private legs (full, incl. strip) | 0.0550573913 |
| **S_nmk (full)** | **0.1714027913** |
| residual `S_nmk − w_qn_nmk` | **−0.0134972087** (−7.30% relative) |
| six-leg (no-strip) residual | −0.01313633 (the `.mod:1773` "−0.0131 wedge" [superseded]) |

### 1.3 Joint coherence and accounting basis (added by math review)

**Joint coherence [computed, review item 12]:** imposing BOTH closures is globally
consistent with the five-way GVA partition — post-patch implied mining+ag+dwellings content
`= 1 − 0.5830 − 0.1849 = 0.2321 = w_qn_m + w_qn_ag + w_qn_dw` exactly
(`0.118 + 0.0213 + 0.0928`, `:1649-1652,1748`). This is a real argument FOR imposing both
closures rather than one.

**Accounting basis [revision R3 GOVERNS]:** `m_*`/`n_*` are `nominal_basic_price` objects
(every row of `data/io_bridge_coefficients.csv`; `data/build_io_bridge.m:206-217`), while
the closure targets `w_qn_nm`/`w_qn_nmk` are chain-volume GVA shares. The builder's own
stated targets are nominal: `w_qn_nm_exag = 0.580455` (CSV `:26`) and
`pubserv_share = 0.188458` (CSV `:20`), and the register treats the bases as genuinely
different (`research/open project issues.md:3845-3847`). Decomposition [computed]:
market `S − w_qn_nm = +0.0086444 = (S − 0.580455) + (0.580455 − 0.5830)
= +0.0111894 (genuine bridge residual, +1.93%) − 0.002545 (basis/vintage)`;
nmk `S_nmk − w_qn_nmk = −0.0134972 = (S_nmk − 0.188458) + (0.188458 − 0.1849)
= −0.0170552 (genuine bridge residual, −9.05%) + 0.003558 (basis/vintage)`. On the
consistent nominal basis both wedges are LARGER and still opposite-signed — so "a single
scalar closes it" is an IMPOSITION of model-consistent chain-volume closure, not a diagnosis
of the wedge. See R3/R9 before adopting the nmk leg.

---

## 2. RESCALE SCHEME

### 2.1 Market: `m_i ← m_i × s_m`, `s_m = w_qn_nm / S`

`w_qn_nm = 0.5830` is a hard national-accounts number (five-way GVA partition summing to 1,
`:1649-1652,1748`; 40 word-bounded occurrences on 37 lines in `au_pac.mod` [stated,
`grep -o '\bw_qn_nm\b'` — the earlier "53" also counted `w_qn_nmk` substring hits]) and is **not**
touched. Because S is degree-1 homogeneous in the m-vector (§1.1, incl. through the derived
`phi_mcapex_dom`), a single scalar closes the identity exactly:

```
s_m = 0.5830 / 0.5916443853644 = 0.98538922099450697545...   [computed]
```

New values (12-decimal literals; residual with these rounded literals:
|S′ − w_qn_nm|/w_qn_nm = 1.12e-13 [computed], far inside the 1e-9 checker tolerance):

| param | old [superseded] | new (= old × s_m) |
|---|---|---|
| `m_c`  | 0.535742 | **0.527914392034** |
| `m_ib` | 0.670678 | **0.660878871958** |
| `m_ih` | 0.670678 | **0.660878871958** (convention `m_ih := m_ib` preserved exactly) |
| `m_g`  | 0.299821 | **0.295440381628** |
| `m_x`  | 0.343808 | **0.338784697292** |
| `phi_mcapex_dom` | 0.553980028 (derived) | 0.545885948237 — **no edit needed**: `:1721` derives it from `m_ib`, so it rescales automatically and the ratio `phi_mcapex_dom/m_ib = 0.826` is invariant |

Numeric size: a uniform **−1.4611%** on the market VA-content vector. Not tiny but small;
the value of the change is structural (the transient level-shift wedge through `yhat_nm_dem`
— corrected scale, R5 — goes to exactly zero and stays zero under the §5 guard). Loop-gain
statement, TWO-SIDED (revision, review minor-7): market loadings move **−1.4611%**, nmk
loadings move **+24.51%** on legs totalling 0.0550574 of GDP-content (§2.2). The
loop-gain-down claim applies to the `yhat_nm_dem` reader set only — every `yhat_nm_dem`
reader (`b3_ib`, `b2_pQ`, `b5_n`, `a_pQ_y`, `a_n_y`) sees demand loadings shrunk by 1.46%
(register §1.-4 found cycle onset only at ~8× joint gain — margin widens) [stated ruling +
computed direction]; the nmk aggregate has no equivalent behavioural reader loop [stated:
`yhat_nmk_dem` feeds `ln_Q_nmk` (`:2696`) → `ln_Q`], but see C7/C10 for the
`ln_QN_g`→`c_hat`/`h_pac_c` seam its `n_ib` leg touches.

### 2.2 Non-market: `n_i ← n_i × s_n`, **`w_nm_g` NOT rescaled**

Scheme: hold the govt own-production leg `w_gc*w_nm_g` fixed and close the residual on the
four `n_*` contents:

```
s_n = (w_qn_nmk − w_gc*w_nm_g) / (private legs) = (0.1849 − 0.11634540) / 0.0550573913
    = 1.24514798796869258860...   [computed]
```

| param | old [superseded] | new (= old × s_n) |
|---|---|---|
| `n_c`  | 0.081823 | **0.101881743820** |
| `n_ib` | 0.013219 | **0.016459611253** |
| `n_ih` | 0.013219 | **0.016459611253** (convention `n_ih := n_ib` preserved) |
| `n_x`  | 0.029501 | **0.036733110793** |

Residual with rounded literals: 1.26e-12 relative [computed] — inside tolerance.

Numeric size: **+24.51%** on the private nmk contents — large in relative terms, tiny in
absolute leg mass (0.0550574 → 0.0685546 of GDP-content). This is the honest price of
closing a wedge the `.mod` itself documents at `:1773` as "documented, immaterial"
[stated]; this spec supersedes that disposition (it is a `.mod` comment, not a register §5
ruling — no closed item is re-litigated [stated, register scout: no register item covers
the n_i closure]).

**Why `w_nm_g` is excluded** (the alternative — uniform `s = 1.078745559495` on all five
legs, giving `w_nm_g′ = 0.627535418089` [computed] — is REJECTED):

1. `w_nm_g` has live readers **outside** the nmk demand aggregate: `yhat_dom` at
   `au_pac.mod:3430` uses `(1 - w_nm_g)*w_gc` — and `yhat_dom` feeds `yhat_nm` (`:2386`),
   the **belief-proxy** market gap. Changing `w_nm_g` changes the belief seam, which walks
   into the **insulated belief VAR** closed ruling and the h_pac/PV regen cascade
   (CLAUDE.md closed list; register §4.9 protects exactly this). The `n_*`-only scheme
   leaves the belief-companion INPUT SET and all frozen literals byte-identical [stated:
   `yhat_dom`/`yhat_nm` read only `w_*`, `w_ib_m`, never `m_*`/`n_*` — verified by grep of
   `:2386`/`:3430`]. Precision (review minor-7): this is LITERAL-level insulation, not
   realized-path invariance — the frozen `h_pac_c` loading at `:2192` multiplies an
   anchor-netting argument containing `ln_QN_g(-1)`, and `ln_QN_g` (`:2614`) reads `n_ib`;
   see C7.
2. `ln_QN_g` at `:2614` nets `w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_ib*(dln_ig-g_g)`; with
   `w_nm_g` fixed and `n_ib` rescaled, both the demand leg and the netting leg read the
   *same* parameters, so the tax-financed-potential consistency `w_gc*w_nm_g =
   w_qn_nmk*theta_g_nmk` (`:1768-1770`) stays exact without touching `theta_g_nmk`.
3. `w_nm_g` carries its own I-O provenance and the HARD CONSTRAINT
   `w_nm_g*w_g <= w_qn_nmk` (`:1766-1767`). Post-spec check: `0.581727×0.24 = 0.13961448
   ≤ 0.1849` ✓ unchanged [computed].

### 2.3 Explicitly NOT changed

`w_qn_nm`, `w_qn_nmk`, all `w_*` expenditure weights, `s_div_*`, `w_nm_g`, `omega_m_imp`,
`w_ib_m`, `theta_dem = 0.05`, `theta_dem_nmk = 0.05` (register §1.-4 ADOPTED — untouched),
`g_qnm`, `g_y`, `theta_g_nmk` (derived, self-updating), `b3_ib`/`b2_pQ`/`b5_n` (their
re-estimation is register §4.9 hygiene, not this workstream). `m_xnr = 0.533312` (`:1607`)
stays at its **raw** io_bridge basis: it has zero live equation readers — declared `:860`,
assigned `:1607`, appears nowhere else in `au_pac.mod` or any `.m`/`.py`/`.sh` under
`dynare/`+`data/` except the generated `driver.m` and its own builder emit line
(`data/build_io_bridge.m:178,211`) [stated, repo-wide grep] — so rescaling it would break
its CSV provenance for no equation effect; a basis-note comment is added instead (§4, E6).

---

## 3. COUPLED CONSTRAINTS — every adding-up trap the rescale touches

Live-reader closure of `m_*` **inside the model**: `dln_Q_nm_dem` (`:3486`), the three tilt
equations (`:3514,3516,3518`), the `o_svc_*` residual definitions (`:1621-1624`), and
`phi_mcapex_dom` (`:1721`). Of `n_*`: `dln_Q_nmk_dem` (`:3543`) and `ln_QN_g` (`:2614`,
`n_ib` only). [stated, grep over `au_pac.mod` + `dynare/aux/*.mod`; the aux belief
generators reference none of `m_*`/`n_*`/`o_*`.]

**CORRECTION (math review R1, blocking): the original grep scope excluded `dynare/gates/`,
so the "complete" claim was false.** `dynare/gates/check_identities.m:39-42` is a tracked
live gate that computes BOTH closures itself with the retired SIX-LEG formula (no mining
strip, no C4 add-back) and hard-quotes the retired wedges in its fprintf narratives
("raises it ~+0.012", "-0.0131 wedge documented"). Post-patch, unpatched, it would print
`mclose = 0.586139` vs 0.5830 (+0.0031393) and `nmkclose = 0.185349` vs 0.1849
(+0.00044935) [computed], contradicting the new E1/E9 comments and Check H — and it never
fails (its `:66-68` assert covers identities (1)-(3) only): exactly CLAUDE.md's "a
superseded tool that still runs is a hazard". Patched by **E14 (§4.4)**, which must land in
the SAME change as E1-E13. Re-swept reader inventory [stated, re-grep of every `*.m` under
`dynare/` and `data/`, word-bounded, this session]: exactly three files reference any of
`m_*`/`n_*`/`o_*` — `dynare/gates/check_identities.m` (live closure formulas, E14),
`data/build_io_bridge.m` (the builder emit, §6), and
`data/pac_blocks/estimate_dwelling_consumption.m:6` (comment-only mention of `m_c`, no
formula). `check_identities.m` is the sole out-of-model formula holder.

| # | constraint | handling |
|---|---|---|
| C1 | **`sum_d o_d_k = m_k`** per component k∈{c,ib,g,x} — the `yhat_sat_sum_rep ≡ 0` trap (`:233`, tilt block `:3508`) | Rescale the 8 free literals `o_cst_*`, `o_gds_*` by the SAME `s_m` (§4, E7-E8). `o_svc_k = m_k − o_cst_k − o_gds_k` (`:1621-1624`) are derived residuals and then scale by `s_m` automatically — the identity holds *exactly* post-rescale and each division's composition is preserved (svc does not silently absorb the whole rescale, which is what would happen if E7-E8 were skipped). Sum check per k with new literals: exact to ≤1e-12 [computed]. |
| C2 | **`phi_mcapex_dom < m_ib`** (strict; C4 conservatism, `:1712-1718`, `:3479`) | Preserved identically: both scale by `s_m`, ratio fixed at `1−omega_m_imp = 0.826`. Checker enforces both the inequality and the derivation (§5, check d). |
| C3 | **`s_div_cst + s_div_gds + s_div_svc = 1`** (`:1616-1618`) | Untouched — `s_div_*` are nominal VA *shares*, not contents; `s_div_svc` is a derived residual of 1. No edit. |
| C4 | **Tilt adding-up `Σ_d tilt_d ≡ 0`** (`:3508`) | Holds automatically given C1 and `Σ_d s_div_d = 1`: under any shock the division legs sum to the aggregate legs (both ×`s_m`), and each tilt subtracts `s_div_d ×` the aggregate. The `(o_d_ib/m_ib)*phi_mcapex_dom` add-back terms in `:3514-3518` keep their ratios invariant (all three factors scale consistently). |
| C5 | **`m_ih := m_ib` and `o_d_ih := o_d_ib` conventions** (`:1613-1614`) | `m_ih` gets the same new literal as `m_ib`; the ih tilt legs structurally reuse `o_cst_ib` etc., so nothing extra to edit. Checker enforces `m_ih == m_ib`, `n_ih == n_ib` exactly (§5, check e). |
| C6 | **`w_nm_g*w_g ≤ w_qn_nmk`** hard constraint (`:1766-1767`) | Unaffected (`w_nm_g` not rescaled); checker enforces anyway (§5, check g). |
| C7 | **`ln_QN_g` fiscal netting** (`:2614`) reads `w_gi*n_ib`; `ln_QN_g` is in turn read by `c_hat` (`:2223`, the permanent-income consumption equation) AND inside the FROZEN belief expectation `h_pac_c`'s anchor-netting argument (`:2192`: `h_pac_c_var_c_hat_lag_1*(c_hat(-1) − (ln_QN_cyc(-1) − ln_QN_g(-1) − phi_fo*w_qn_m*ln_QN_m_cyc(-1)))`) [stated] | Auto-consistent on the demand/netting pair (same parameter both sides); netting magnitude rises 24.5% on a ≤0.0007-weight leg. AMENDED (review minor-7): no belief LITERAL changes — Tier-3 Legs A/C pass without regen — but the realized ARGUMENT the frozen `h_pac_c` loading multiplies moves because `ln_QN_g` moves, and `c_hat` is a live behavioural reader. Second-order; disclosed, no counter-edit. |
| C8 | **`@prov` tag on `n_c`** (`:1775-1781`; Tier-3 Leg E contract E1c/E1d, `dynare/aux/check_provenance.sh:42-49`) | E1d requires the tag value to equal the RHS literal and E1c requires it verbatim in the artefact — the rescale breaks both against `data/io_bridge_coefficients.csv`. REVISED (review R6, blocking): the original plan (re-point at a checker-emitted `weight_closure_derivation.txt`) is WITHDRAWN — the enforcing tool emitting its own E1c corpus is self-satisfying, exactly the circularity the guard's header rules out. E10 now uses the sanctioned **`@prov-exempt`** escape hatch (`check_provenance.sh:51-53,:132,:183`): counted and reported separately (`EXEMPT_COUNT` goes 0 → 1, first use, visible), keeps `n_c` out of the untagged ratchet, keeps the raw-CSV lineage on the record. No new tracked artefact ⇒ the `.gitignore:19` blanket `*.txt` trap (R2) is dissolved. Long-run: upgrade to a real tag against builder-emitted `data/weight_system.csv` when §6 lands. |
| C9 | **`kappa_xq = 0.1125` GE fixed point** (`:1532`; CALIBRATED-DISCLOSED — derivation on record at `research/MODEL_HISTORY_AND_FINDINGS.md:237-240`, which uses `m_x = 0.379963` and `w_qn_nm = 0.6043`, both OLDER vintages than the current 0.343808 / 0.5830, re-read this session [stated]; the `.mod:1530-1532` comment itself records no derivation) | The rescale moves `m_x` by −1.4611%; the accounting component of the fixed point is linear in `m_x`, so the expected first-order move is ≈ −1.46% × 0.1125 ≈ **−0.0016** (to ≈0.1109) if fully proportional [computed] — this is the materiality threshold. Do NOT silently retune; register follow-up: re-solve the zero-drift fixed point if `check_gn_residuals` (battery item 4) shows drift of order 0.0016 or larger. |
| C10 | **Belief seam / h_pac / PV literals** | No belief-companion parameter changes (`m_*`/`n_*`/`o_*` appear in no `dynare/aux/aux_*.mod` [stated, grep]); `yhat_dom`/`yhat_nm` untouched. Tier-3 legs A (h_pac regen) and C (PV hashes) should PASS with no regen — literal-level insulation only: per C7, the realized `h_pac_c` netting argument at `:2192` moves via `ln_QN_g`. Leg E is C8 (now `@prov-exempt`). |
| C11 | **IRF pins / gates** | Dynamics change by design (loadings ×0.98539 market; small-absolute nmk legs ×1.24515) → the full register §3 battery is owed after landing: 3× BK gates, Tier-3, C21, `check_gn_residuals`, `repin_irf` (+`derive_*_pins`), `irf_uncertainty_bands`. Steady state is UNCHANGED (all rescaled coefficients multiply SS-zero deviations; BGP offsets `w_qn_nm*g_qnm`, `w_qn_nmk*g_y` untouched) [stated, equation structure]. |
| C12 | **Stale prose quoting the old wedges** — in-mod (`:1599-1601`, `:1773`) AND the gate narratives `dynare/gates/check_identities.m:40,42` ("raises it ~+0.012", "-0.0131 wedge documented") | Rewritten in E1/E9 (mod) and E14 (gate) so no comment or gate narrative asserts a superseded closure state. |
| C13 | **`dynare/gates/check_identities.m:39-42`** computes both closures with the retired six-leg formula and cannot fail on a closure violation (its `:66-68` verdict covers identities (1)-(3) only) [stated] | **E14 (§4.4)**: full-S / full-S_nmk formulas, residuals printed against a 1e-9 tolerance, hard `assert`. Must land in the SAME change as E1-E13 (pre-patch the assert correctly fires). |
| C14 | **Accounting basis** — `m_*`/`n_*` are `nominal_basic_price` (every CSV row; `build_io_bridge.m:206-217`); closure targets are chain-volume; the CSV's own targets are `w_qn_nm_exag = 0.580455` (`:26`) and `pubserv_share = 0.188458` (`:20`), and the register treats the bases as genuinely different (`open project issues.md:3845-3847`) [stated] | Disclosed in E1/E9: post-rescale `m_*`/`n_*` are DEFINITIONALLY chain-volume-consistent contents, no longer `nominal_basic_price` io_bridge coefficients. Wedge decomposition in §1.3 + R3; the checker's `--explain` prints both-basis residuals and the joint residual (§5.3); §6's RAS column targets corrected to nominal shares. |

---

## 4. PATCH SPEC — Edit-ready old/new pairs for `dynare/au_pac.mod`

Apply with Edit, `replace_all: false`, in this order. Every `old_string` was byte-verified
against the working tree at head `fd87bb6` (line numbers cited for orientation only — match
on content). Fenced blocks quote pre-patch literals deliberately; see the Check G note in
the header.

**E1 — market closure comment (`:1599-1601`), 3 lines → new doctrine.**

old_string:
```
// F2 market-VA-content coefficients (io_bridge; non-market AND agriculture carved out of non-mining). Closure
// Sum w_i*m_i ~= w_qn_nm is LOAD-BEARING for the GDP-P=GDP-E reconciliation: if io_bridge is re-estimated, re-pin
// w_qn_nm (or re-derive these m_i) so the two stay close, else yhat_nm_dem responds under permanent trend shocks.
```
new_string:
```
// F2 market-VA-content coefficients — CLOSURE-RESCALED 2026-08-02 (DERIVED, not free literals: raw io_bridge
// pins x s_m, s_m = w_qn_nm/S = 0.583/0.5916443853644 = 0.985389220995). S = the dln_Q_nm_dem coefficient a
// uniform permanent +1 in ALL demand-growth channels (six legs AND dln_ib_m, via the :~1716 aggregation
// identity) picks up, incl. the C4 net mining-capex term. S = w_qn_nm now holds BY CONSTRUCTION (~1e-13): the
// coefficient a uniform permanent expansion contributes to ln_Q_nm_dem equals w_qn_nm exactly, so a permanent
// LEVEL shift injects no transient wedge into yhat_nm_dem. BASIS NOTE: these rescaled values are chain-volume-
// consistent contents, no longer the nominal_basic_price io_bridge coefficients; raw 2021-22 IxI pins live in
// data/io_bridge_coefficients.csv. Derivation: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md. On any
// io_bridge re-pin, re-derive s_m there — guarded by dynare/aux/check_weight_closure.py (pre-commit Check H).
```

**E2 — `m_c` (`:1602`).**

old_string:
```
m_c  = 0.535742;   // market-ex-agriculture VA content of consumption
```
new_string:
```
m_c  = 0.527914392034;   // market-ex-ag VA content of consumption. DERIVED = io_bridge 0.535742 [superseded] x s_m
```

**E3 — `m_ib` (`:1603`).**

old_string:
```
m_ib = 0.670678;
```
new_string:
```
m_ib = 0.660878871958;   // DERIVED = io_bridge 0.670678 [superseded] x s_m (phi_mcapex_dom rescales via :~1721)
```

**E4 — `m_ih` (`:1604`).**

old_string:
```
m_ih = 0.670678;
```
new_string:
```
m_ih = 0.660878871958;   // := m_ib (ABS 5209 GFCF not asset-split); DERIVED, same s_m
```

**E5 — `m_g` (`:1605`).**

old_string:
```
m_g  = 0.299821;   // market VA content of govt (distinct from non-market content w_nm_g=0.5817)
```
new_string:
```
m_g  = 0.295440381628;   // market VA content of govt (distinct from non-market w_nm_g=0.5817). DERIVED = io_bridge 0.299821 [superseded] x s_m
```

**E6 — `m_x` + `m_xnr` basis note (`:1606-1607`).**

old_string:
```
m_x  = 0.343808;   // market VA content of total exports (resource + ag exports excluded)
m_xnr = 0.533312;
```
new_string:
```
m_x  = 0.338784697292;   // market VA content of total exports (resource + ag excluded). DERIVED = io_bridge 0.343808 [superseded] x s_m
m_xnr = 0.533312;  // RAW io_bridge basis, deliberately NOT closure-rescaled (no live equation reader; reporting pin only — see SPEC_A_closure.md sec 2.3)
```

**E7 — `o_cst_*` row (`:1619`).**

old_string:
```
o_cst_c = 0.019555;  o_cst_ib = 0.242051;  o_cst_g = 0.022484;  o_cst_x = 0.023136;
```
new_string:
```
o_cst_c = 0.019269286217;  o_cst_ib = 0.238514446331;  o_cst_g = 0.022155491245;  o_cst_x = 0.022797965017;   // DERIVED: raw rows x s_m (closure rescale 2026-08-02) so sum_d o_d_k tracks the rescaled m_k exactly
```

**E8 — `o_gds_*` row (`:1620`).**

old_string:
```
o_gds_c = 0.066982;  o_gds_ib = 0.080358;  o_gds_g = 0.028021;  o_gds_x = 0.058232;
```
new_string:
```
o_gds_c = 0.066003340801;  o_gds_ib = 0.079183907021;  o_gds_g = 0.027611591361;  o_gds_x = 0.057381185117;   // DERIVED: raw rows x s_m; o_svc_* residual defs below then rescale automatically
```

(`o_svc_*` at `:1621-1624` and `s_div_*` at `:1616-1618`: **no edit** — derived residuals.)

**E9 — nmk closure comment (`:1773`), 1 line.**

old_string:
```
// Closure Sum w_i*n_i = 0.1718 vs target w_qn_nmk = 0.1849 (WIRED value; the old 0.1945 claim assumed the govt-INVESTMENT leg at w_nm_g, but :~2914 wires w_gi*n_ib -- comment corrected 2026-07-03 Tier-3). The -0.0131 wedge decays through theta_dem_nmk=0.05 (documented, immaterial; cf the checked market closure 0.5948 vs 0.5830).
```
new_string:
```
// Closure S_nmk = w_gc*w_nm_g + private n_i legs (incl. the ib mining strip) = w_qn_nmk = 0.1849 holds BY
// CONSTRUCTION since 2026-08-02: n_* below are DERIVED = raw io_bridge x s_n, s_n = (0.1849-0.1163454)/0.0550573913
// = 1.245147987969, and are thereby chain-volume-consistent contents, no longer nominal_basic_price io_bridge
// coefficients (raw pins stay in data/io_bridge_coefficients.csv). w_nm_g deliberately NOT rescaled (belief-seam
// reader :~3430 + ln_QN_g netting :~2614 + its own I-O provenance). The historical -0.0131 [superseded] wedge
// (old sum 0.1718 vs 0.1849) is retired; guarded by dynare/aux/check_weight_closure.py (Check H). Derivation +
// wedge-attribution caveats: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md (sec 1.3, R3, R9).
```

**E10 — `n_c` + its `@prov` tag (`:1774-1781`), 8 lines.** (C8/R6: the rescale breaks
E1c/E1d against the raw CSV; resolution = the sanctioned **`@prov-exempt`** escape hatch —
NOT a re-point at a checker-emitted artefact, which would be self-satisfying. The raw-CSV
lineage stays on the record in the comment. ⚠ Wording hazard, verified this session: the
guard's `PROV_TAG_RE` is `@prov\s+(\S+)\s+(\S+)` (`check_provenance.sh:131`), so the byte
sequence "`@prov` + whitespace + two words" ANYWHERE in the tag block would classify as a
live tag with a bogus artefact path and hard-fail E1a — the new comment below deliberately
never writes that sequence; keep it that way on any future rewording.)

old_string:
```
n_c          = 0.081823;  // private health/edu consumption (chuc) VA content
                          // @prov data/io_bridge_coefficients.csv 0.081823 | first live provenance tag (Leg
                          // E, 2026-07-27 guard-correction pass): data/build_io_bridge.m writes this row
                          // verbatim -- "n_c,0.081823,nominal_basic_price,NMK: non-market (public-services
                          // excl dwellings) VA content per $ of consumption (private health/edu chuc;
                          // demand-determined non-market 2026-06-24)" -- description matches this comment.
                          // Retires n_c from the 11-entry unverifiable list in
                          // research/audits_reviews/provenance_2026-07-30/SESSION_REPORT.md sec 3.1.
```
new_string:
```
n_c          = 0.101881743820;  // private health/edu consumption (chuc) VA content. DERIVED (closure rescale
                          // 2026-08-02) = raw io_bridge pin 0.081823 [superseded] x s_n 1.245147987969. The raw
                          // pin stays provenanced at data/io_bridge_coefficients.csv (n_c row, nominal_basic_price;
                          // build_io_bridge.m writes it verbatim -- the 2026-07-27 Leg-E tag pointed there while
                          // the literal WAS the raw pin; that lineage is kept on the record here).
                          // @prov-exempt DERIVED 2026-08-02 closure rescale: literal = raw io_bridge pin 0.081823
                          // (provenanced: data/io_bridge_coefficients.csv, nominal_basic_price) x s_n
                          // 1.245147987969; see research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md
```

**E11 — `n_ib` (`:1782`).**

old_string:
```
n_ib         = 0.013219;  // business-investment VA content (also the govt-investment leg n_gi)
```
new_string:
```
n_ib         = 0.016459611253;  // business-investment VA content (also the govt-investment leg n_gi AND the ln_QN_g netting :~2614). DERIVED = raw 0.013219 [superseded] x s_n
```

**E12 — `n_ih` (`:1783`).**

old_string:
```
n_ih         = 0.013219;  // housing-investment VA content (= GFCF content)
```
new_string:
```
n_ih         = 0.016459611253;  // housing-investment VA content (:= n_ib, GFCF convention). DERIVED, same s_n
```

**E13 — `n_x` (`:1784`).**

old_string:
```
n_x          = 0.029501;  // intl-education export VA content (total-X basis)
```
new_string:
```
n_x          = 0.036733110793;  // intl-education export VA content (total-X basis). DERIVED = raw 0.029501 [superseded] x s_n
```

### 4.4 E14 — companion gate patch: `dynare/gates/check_identities.m` (added by math review R1; placed here, out of numeric order, so it sits with the E-patches it must land with)

`check_identities.m` is agent-writable (it is not `au_pac.mod`) but the patch is specced
here so it lands atomically with E1-E13 — **pre-patch, E14's assert correctly hard-fails**
(the old weights violate the full-S closure), so E14 must never be applied alone. Replaces
lines `:39-42` (the six-leg formulas + retired-wedge narratives). Byte-verified against the
working tree this session; unique in the file.

old_string:
```
mclose = P('w_c')*P('m_c')+P('w_ib')*P('m_ib')+P('w_ih')*P('m_ih')+P('w_gc')*P('m_g')+P('w_gi')*P('m_ib')+P('w_x')*P('m_x');   % Stage 2: govt split = w_gc*m_g (consumption) + w_gi*m_ib (investment)
fprintf('    Market-VA closure sum(w_i*m_i) = %.6f   vs w_qn_nm = %.6f   (want close; Stage-2 govt-inv carve raises it ~+0.012 vs ag-carve -0.003 -- m_ib>m_g, immaterial via theta_dem)\n', mclose, P('w_qn_nm'));
nmkclose = P('w_c')*P('n_c')+P('w_ib')*P('n_ib')+P('w_ih')*P('n_ih')+P('w_gc')*P('w_nm_g')+P('w_gi')*P('n_ib')+P('w_x')*P('n_x');   % T1 (2026-07-04 industry-PAC audit): non-market demand closure, mirror of the market line
fprintf('    Non-mkt-VA closure sum(w_i*n_i) = %.6f   vs w_qn_nmk = %.6f   (want close; -0.0131 wedge documented, decays via theta_dem_nmk)\n', nmkclose, P('w_qn_nmk'));
```

new_string:
```
mclose = P('w_c')*P('m_c') + P('w_ib')*P('m_ib')*(1-P('w_ib_m')) + P('w_ib')*P('phi_mcapex_dom')*P('w_ib_m') + P('w_ih')*P('m_ih') + P('w_gc')*P('m_g') + P('w_gi')*P('m_ib') + P('w_x')*P('m_x');   % FULL-S convention (closure rescale 2026-08-02): ib leg net of the mining strip + C4 domestic-content add-back -- the dln_Q_nm_dem coefficient sum, same formula as dynare/aux/check_weight_closure.py check (a)
mres = abs(mclose - P('w_qn_nm'))/P('w_qn_nm');
fprintf('    Market-VA closure S (full: strip + C4 add-back) = %.12f  vs w_qn_nm = %.6f  rel resid = %.2e  (BY CONSTRUCTION since 2026-08-02; tol 1e-9)\n', mclose, P('w_qn_nm'), mres);
nmkclose = P('w_c')*P('n_c')+P('w_ib')*P('n_ib')*(1-P('w_ib_m'))+P('w_ih')*P('n_ih')+P('w_gc')*P('w_nm_g')+P('w_gi')*P('n_ib')+P('w_x')*P('n_x');   % FULL-S_nmk: mining strip on the ib leg, NO add-back (zero non-market mining-capex content) -- same formula as check (b)
nres = abs(nmkclose - P('w_qn_nmk'))/P('w_qn_nmk');
fprintf('    Non-mkt-VA closure S_nmk (full)                 = %.12f  vs w_qn_nmk = %.6f  rel resid = %.2e  (BY CONSTRUCTION since 2026-08-02; tol 1e-9)\n', nmkclose, P('w_qn_nmk'), nres);
assert(mres <= 1e-9 && nres <= 1e-9, 'WEIGHT CLOSURE violated (S or S_nmk off target). Diagnose: python3 dynare/aux/check_weight_closure.py --explain; doctrine: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md');
```

Notes. (i) The hard `assert` is deliberate — the pre-review gate could not fail on a closure
violation (`:66-68` covers identities (1)-(3) only), which is CLAUDE.md's superseded-tool
hazard. (ii) This embeds the S formula a THIRD time (mod equation, python checker, this
gate); accepted because the gate must stay MATLAB-native and independent of
`model_object.json` freshness mid-run — the checker's equation-hash check (h) (§5.2) plus
this assert mean silent divergence of any copy trips a guard. Shelling out to the python
checker (one formula) remains an acceptable alternative if a python dependency inside a
MATLAB gate is ruled acceptable. (iii) R4 measurement rider: record the `(5)` block's
`std(sd_gap)` line (`check_identities.m:62-63`) from the last pre-patch run and the first
post-patch run — that before/after pair IS the measured GDP-E-side effect of the rescale;
quote it in the adoption note instead of any by-construction GDP-E claim. (iv) If the
principal adopts market-only scope (R5/R9 option B), split the assert: keep `mres` hard,
demote `nres` to a printed WARN until the nmk wedge attribution closes.

### 4.1 Post-patch identity checks [computed, must reproduce]

- `S′ = 0.55×0.527914392034 + 0.13×0.660878871958×(1−0.21) + 0.13×(0.826×0.660878871958)×0.21 + 0.06×0.660878871958 + 0.20×0.295440381628 + 0.04×0.660878871958 + 0.25×0.338784697292 = 0.583000000000065` → rel. residual 1.1e-13 ✓
- `S_nmk′ = 0.20×0.581727 + 0.55×0.101881743820 + 0.13×0.016459611253×0.79 + 0.06×0.016459611253 + 0.04×0.016459611253 + 0.25×0.036733110793 = 0.184900000000233` → rel. residual 1.3e-12 ✓
- `Σ_d o_d_k = m_k` exact for all four k (svc rows are residual-defined) ✓
- `phi_mcapex_dom′ = 0.826×0.660878871958 = 0.545885948237 < m_ib′` ✓

### 4.2 An alternative considered and NOT specced

Making the `.mod` self-closing (raw `m_*_raw` pins + an in-mod `s_closure` derived
parameter) was rejected for this pass: the closure factor needs `omega_m_imp` (`:1702`) and
`w_ib_m` (`:1722`), both assigned AFTER the `m_*`/`o_*` block (`:1602-1624`), so it would
force a parameter-assignment reordering (Dynare executes assignments in file order) plus
+8 parameter declarations (642 → 650, churning the machine-generated RDP appendices C/D and
every "642" dimension claim). The literal+guard form delivers the same by-construction
property with a one-scalar derivation and no re-architecture; the §6 builder makes the
emit-side self-closing instead.

### 4.3 Sequencing (the human/orchestrator runs MATLAB; this agent never does)

1. Apply E1-E13 to `dynare/au_pac.mod` (human or sanctioned implementer — per the
   2026-07-28 doctrine an agent never edits `au_pac.mod` directly) AND E14 to
   `dynare/gates/check_identities.m` in the SAME landing (§4.4 — E14 alone hard-fails
   pre-patch, E1-E13 alone leave a live gate contradicting the new comments).
2. Regenerate the model object: `matlab -batch "addpath('dynare/paper'); export_model_object"`
   (repo root; compile-free, gate-concurrency-exempt).
3. Create `dynare/aux/check_weight_closure.py` per §5; run
   `python3 dynare/aux/check_weight_closure.py --explain` → must PASS and print the §1.3
   both-basis decomposition + joint residual. NO derivation artefact is emitted or tracked
   (R6: `n_c` is now `@prov-exempt`; R2: this also sidesteps the `.gitignore:19` blanket
   `*.txt` rule, which swallows any new `dynare/aux/*.txt` absent an explicit negation —
   the E1b "not tracked by git (gitignore trap?)" hard-FAIL of Tier-3 Leg E). Then run
   `bash dynare/aux/check_provenance.sh` and confirm `EXEMPT_COUNT` went 0 → 1 with `n_c`
   the sole exempt entry.
4. Apply the pre-commit patch (§5.4).
5. Full register §3 battery (all three BK gates serially, Tier-3 on a clean tree, C21,
   `check_gn_residuals`, `repin_irf` + `derive_nominal_pins`/`derive_supply_pins` with
   `AUSPAC_PIN_VINTAGE` set, `irf_uncertainty_bands`). Expect small IRF pin moves; adjudicate
   magnitudes before commit. RDP refresh debt (register §1.-4) grows accordingly — record it.
6. Commit (human only) with this spec + patches (E1-E14) + checker + pre-commit Check H +
   regenerated `model_object.json` together (no derivation artefact — withdrawn, R2/R6).

---

## 5. CHECKER REQUIREMENTS — `dynare/aux/check_weight_closure.py`

New file (agent-writable; it is not `au_pac.mod`). Requirements, in contract form:

### 5.1 Source of truth and freshness

- Reads **`dynare/aux/model_object.json` only** — never parses `au_pac.mod` for values
  (the `@#if`-decided-facts doctrine).
- **MUST refuse on staleness exactly as `model_facts.py` does.** Implementation: do not
  copy the logic — **import it**. `model_facts.py` lives in the same directory; its
  `load_model()` exits 2 on missing JSON, and `require_fresh(model, allow_stale=...)`
  compares the stamped `mod_sha1` against `git hash-object dynare/au_pac.mod`, warns-and-
  continues when git is unavailable, exits 2 when stale unless `--allow-stale`
  (`load_model` at `dynare/aux/model_facts.py:72`, `require_fresh` at `:101` [stated,
  re-verified this session; the earlier `:90-118` range was off]). Reuse verbatim:

  ```python
  import os, sys
  HERE = os.path.dirname(os.path.abspath(__file__))
  sys.path.insert(0, HERE)
  import model_facts as mf
  model = mf.load_model()
  mf.require_fresh(model, allow_stale=args.allow_stale)
  P = {p["name"]: p["value"] for p in model["param"]}
  ```

  This keeps the two tools' freshness semantics identical by construction (a change to one
  is a change to both) — the CLAUDE.md self-asserting-supersession doctrine.
- Self-locating paths only (`os.path.join(HERE, ...)`), so the CWD=dynare/ convention is
  irrelevant to it.

### 5.2 Checks (all from compiled values; targets and formulas from §1)

| id | check | pass condition |
|---|---|---|
| (a) | market closure | `abs(S − w_qn_nm)/w_qn_nm ≤ tol`, `S = w_c*m_c + w_ib*m_ib*(1−w_ib_m) + w_ib*phi_mcapex_dom*w_ib_m + w_ih*m_ih + w_gc*m_g + w_gi*m_ib + w_x*m_x` |
| (b) | nmk mirror | `abs(S_nmk − w_qn_nmk)/w_qn_nmk ≤ tol`, `S_nmk = w_c*n_c + w_ib*n_ib*(1−w_ib_m) + w_ih*n_ih + w_gc*w_nm_g + w_gi*n_ib + w_x*n_x` |
| (c) | division rows | for k in {c, ib, g, x}: `abs(o_cst_k + o_gds_k + o_svc_k − m_k)/m_k ≤ tol` (uses the COMPILED `o_svc_k`, so it also catches a future de-residualisation of the svc rows) |
| (d) | C4 conservatism | `phi_mcapex_dom < m_ib` strictly, AND `abs(phi_mcapex_dom − (1−omega_m_imp)*m_ib)/m_ib ≤ tol` (catches the derivation being replaced by a stale literal) |
| (e) | GFCF conventions | `m_ih == m_ib` and `n_ih == n_ib` exactly (bitwise on the compiled doubles) |
| (f) | s_div partition | `abs(s_div_cst + s_div_gds + s_div_svc − 1) ≤ tol` — TAUTOLOGY CAVEAT (review minor-8): like (c), this is true by residual construction while `s_div_svc = 1 − s_div_cst − s_div_gds` (`:1618`); it only bites if the residual definition is ever replaced by a literal — which is exactly the drift it exists to catch. A (c)/(f) PASS is NOT independent confirmation of the I-O bridge. |
| (g) | routing bound + w_g coherence | `abs(w_g − (w_gc + w_gi)) ≤ tol` AND `w_nm_g * w_g ≤ w_qn_nmk + tol` — uses the DECLARED `w_g` (`:1591`) via `P('w_g')`, not its reconstruction, so a future `w_g` vs `w_gc+w_gi` desync is caught rather than silently bypassed (review minor-8) |
| (h) | equation-drift guard | SHA-256 of the verbatim equation text following `[name='dln_Q_nm_dem']` and `[name='dln_Q_nmk_dem']` in `dynare/au_pac.mod` matches two hashes pinned **as constants inside the checker** (the `check_pv_literals.sh` precedent, but embedded — a new tracked `.txt` would re-open the `.gitignore` trap, R2). On mismatch: exit 1 with "equation leg structure moved — a closure PASS is meaningless against a formula the model no longer has; re-derive S per SPEC_A §1 and repin". `--print-eq-hashes` prints the current hashes for a deliberate constant update. VALUES still come only from the compiled object; the `.mod` text is read for STRUCTURE hashing only, which the `@#if`-decided-facts doctrine does not forbid (no value is quoted from text). |

### 5.3 CLI and output contract

- `--tol X` — relative tolerance, **default 1e-9** (post-rescale actuals are ≤1.3e-12, so
  the default has 3 orders of headroom; pre-patch it fails loudly: (a) at 1.48e-2, (b) at
  7.30e-2 — running the checker before the patch is the acceptance test that it works).
- **Failure output**: exit 1, and for each failed check a leg-by-leg diff table — one row
  per leg (`leg name | formula with names | numeric factors | product`), then `sum`,
  `target`, `abs diff`, `rel diff`, `tol`. A failure must be diagnosable from stdout alone.
- `--explain` — print the leg tables for ALL checks even when passing (the arithmetic audit
  trail), the freshness stamp line, AND the wedge-attribution block (R3/R9): S and S_nmk
  against BOTH targets — chain-volume `w_qn_nm`/`w_qn_nmk` from the object AND the nominal
  builder targets `w_qn_nm_exag = 0.580455` / `pubserv_share = 0.188458` (pinned constants
  with a comment citing `data/io_bridge_coefficients.csv:26,:20`) — plus the joint residual
  `(S_raw + S_nmk_raw) − (w_qn_nm + w_qn_nmk)` computed from the RAW CSV pins
  (pre-patch value −0.0048528233356 [computed]), so the offsetting-signs misallocation
  signal (R9) stays permanently visible instead of being buried by the by-construction PASS.
- `--write-artifact` — **WITHDRAWN by math review (R2 + R6).** A checker-emitted `@prov`
  artefact is self-satisfying (the enforcing tool would author its own E1c corpus — the
  guard's header rules out value-presence as a PASS criterion), and a new
  `dynare/aux/*.txt` would be swallowed by `.gitignore:19`'s blanket `*.txt` (every tracked
  `dynare/aux/*.txt` needed an explicit negation: `.gitignore:80,:83,:88,:107,:114`),
  making E1b hard-fail Tier-3 Leg E on the landing commit. E10 uses `@prov-exempt` instead;
  no artefact exists.
- `--allow-stale` — pass-through to `mf.require_fresh` (answering stale is then loudly
  flagged on stderr, never silent).
- Exit codes: 0 pass / 1 closure failure / 2 stale-or-missing model object (inherited from
  `model_facts`).

### 5.4 Pre-commit wiring — PATCH SPEC for `.githooks/pre-commit` (do not apply out of band)

The repo hooks live at `.githooks/` via `core.hooksPath` [stated, scout §10]. New **Check H**
goes after the Check E block, sharing its `touch_literals` trigger (fires whenever
`dynare/au_pac.mod` is staged, `.githooks/pre-commit:128`). **REVISED per math review
minor-7 (the original design was a no-op in its own headline scenario):**
`mf.require_fresh` compares the stamped `mod_sha1` against `git hash-object` of the
WORKING-TREE `au_pac.mod`, so a hand edit to the weights is PRECISELY the case where the
object is stale (no MATLAB run yet) — a blanket returncode-2→WARN would wave through the
one commit class the check exists for. Rule now: **returncode 2 BLOCKS when the staged
`au_pac.mod` diff touches a weight line** (regex
`^[+-]\s*(m_|n_|o_(cst|gds)_|s_div_|w_qn_|w_nm_g|omega_m_imp|w_ib_m)`), because a stale
object cannot certify the very lines being changed — the fix is cheap and MATLAB-light
(`export_model_object` is compile-free); otherwise returncode 2 stays a WARN (Check G
convention). Check H also gets its **own banner and fix hint** — it must NOT append to
`failures`, whose banner (`:274-282`) prints belief-sync regen instructions
(`regen_kappa_c_gn`/`regen_hpac`/`patch_hpac`), wrong advice for a closure failure.
`re` is already imported at `.githooks/pre-commit:51` [stated].

Edit-ready pair (anchor verified unique in the file):

old_string:
```
    for w in warnings:
        print(f"{YEL}[belief-sync] WARN: {w}{RST}")
```
new_string:
```
    # ---- Check H: demand-weight closure guard (2026-08-02) ----
    # S = w_qn_nm, S_nmk = w_qn_nmk, sum_d o_d_k = m_k, phi_mcapex_dom = (1-omega_m_imp)*m_ib
    # < m_ib hold BY CONSTRUCTION (research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md).
    # Compiled-object based. Staleness (rc 2) is a WARN unless the staged diff touches a
    # weight line -- then it BLOCKS: a stale object cannot certify the lines being changed.
    if touch_literals:
        closure = os.path.join(REPO, "dynare", "aux", "check_weight_closure.py")
        if not os.path.isfile(closure):
            warnings.append("check_weight_closure.py not found; skipped Check H")
        else:
            r = subprocess.run([sys.executable, closure], capture_output=True, text=True)
            weight_line = re.compile(r"^[+-]\s*(m_|n_|o_(cst|gds)_|s_div_|w_qn_|w_nm_g|omega_m_imp|w_ib_m)")
            d = subprocess.run(["git", "diff", "--cached", "-U0", "--", "dynare/au_pac.mod"],
                               capture_output=True, text=True, cwd=REPO)
            touches_weights = any(weight_line.match(l) for l in d.stdout.splitlines())
            closure_fail = None
            if r.returncode == 2:
                if touches_weights:
                    closure_fail = ("model object STALE while weight lines are staged -- Check H cannot\n"
                                    "    certify the closure. Regenerate first (compile-free):\n"
                                    "      matlab -batch \"addpath('dynare/paper'); export_model_object\"")
                else:
                    warnings.append("model object stale -- Check H could not run (no weight line staged)")
            elif r.returncode != 0:
                closure_fail = "WEIGHT CLOSURE violated:\n" + r.stdout.rstrip()
            if closure_fail:
                print(f"\n{RED}==== weight-closure gate (Check H): BLOCKED ===={RST}")
                print(f"{RED}  ! {closure_fail}{RST}")
                print(f"  Diagnose: python3 dynare/aux/check_weight_closure.py --explain")
                print(f"  Doctrine: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md")
                print(f"  Bypass (not recommended): AUSPAC_SKIP_HOOKS=1 git commit ...  or  --no-verify\n")
                return 1

    for w in warnings:
        print(f"{YEL}[belief-sync] WARN: {w}{RST}")
```

Residual disclosure: the escalation covers hand edits to weight lines; a weight-relevant
change that does NOT touch a matched line (e.g. editing only the `dln_Q_nm_dem` equation
legs) still passes on a stale object with a WARN — that hole is closed by the checker's
equation-hash check (h) at the next fresh run and by the §3 battery, and is accepted.

---

## 6. BUILDER-UPGRADE DESIGN (doc only) — one joint derivation of {w_i, m_i, n_i, o_d_k, w_qn_*}

**Problem.** Today the weight system is minted by three decoupled paths — `w_i` hand-pinned
(`:1588-1598`), `m_i`/`n_i`/`w_nm_g`/`m_xnr` from `data/build_io_bridge.m` (Leontief
`B = V̂(I−A)^{-1}` on `io_tables_australia.xlsx`, ABS 5209.0.55.001), `o_d_k`/`s_div_d` from
`data/build_io_division_rows.m`, and `w_qn_*` pinned from chain-volume GVA shares — with the
closures S=w_qn_nm / S_nmk=w_qn_nmk holding only via the §2 after-the-fact scalar. The §5
guard makes drift loud; the builder upgrade makes it impossible.

**Proposed: `data/build_weight_system.m`** (new; supersedes `build_io_bridge.m` +
`build_io_division_rows.m` + the manual §2 rescale).

- **Inputs.** (i) `data/io_tables_australia.xlsx` ABS 5209 IxI (Table 2 use/supply, Table 5
  Leontief inputs, the Table 2 GFCF product columns); (ii) ABS 5204 current-price and
  chain-volume GVA by division (targets for `w_qn_*` and `s_div_d`); (iii) ABS 5206
  expenditure aggregates averaged over the pin window (targets for `w_i`, import weight
  `w_m`); (iv) the mining-capex conventions as *declared constants* (`omega_m_imp`,
  `w_ib_m`, strip form) so the builder computes S under the SAME §1.1 definition as the
  model and the checker — one formula, three consumers.
- **Stage 1 — raw contents.** Exactly today's Leontief bridge: `B = V̂(I−A)^{-1}` →
  raw `m_i⁰`, `n_i⁰`, `w_nm_g⁰`, division rows `o_d_k⁰` (cst/gds/svc partition of
  market-ex-ag), `m_xnr⁰`.
- **Stage 2 — RAS balancing.** Build the allocation matrix `X` (rows = final-demand
  components c, ib, ih, gc, gi, x; columns = VA destinations {market-ex-ag, nmk, leak =
  imports+mining+ag+dwellings}), entries `X[i,j] = w_i · content_ij⁰` with the ib row
  carrying the strip/add-back convention. Biproportional (RAS) scaling — **CORRECTED per
  math review R3: the column targets must be NOMINAL-basis shares** (`w_qn_nm_exag`-class
  and `pubserv_share`-class, from the same ABS 5209/5204 nominal tables as the matrix
  itself): the allocation matrix is nominal basic-price, and biproportionally balancing a
  nominal I-O matrix onto chain-volume margins (`w_qn_nm`/`w_qn_nmk`) is not a valid I-O
  balancing operation. The chain-volume model targets are then reached by an explicit,
  separately-labelled **basis bridge** as a final stage: either (i) re-pin `w_qn_*` onto
  the nominal basis (one decision, ends the dual-basis ambiguity), or (ii) apply the
  §2-style scalar as a disclosed chain-volume step AFTER the nominal RAS balance — never
  fold the basis conversion into the RAS itself. (`w_gc·w_nm_g` cell optionally frozen —
  the §2.2 belief-seam argument — via the standard modified-RAS fixed-cell treatment.)
  **Row targets** = each component's total domestic-content mass
  `w_i·(1 − import content per $)` from the same I-O table. Iterate to 1e-12; RAS preserves zeros and signs and converges here because the
  matrix is strictly positive on its support. Divisions: after the market column lands,
  apply the SAME column scaling to `o_d_k⁰` and re-residualise svc against the balanced
  `m_k` (keeps C1 exact and keeps `s_div_d` pinned to the 5204 nominal shares).
- **Constraint matrix (what RAS + residualisation enforces, all simultaneously):**
  `Σ_i w_i·m_i` (strip-adjusted) `= w_qn_nm`; `S_nmk = w_qn_nmk`; `Σ_d o_d_k = m_k ∀k`;
  `Σ_d s_div_d = 1`; `w_c+w_ib+w_ih+w_gc+w_gi+w_x−w_m = 1`; `Σ w_qn_* = 1`;
  `phi_mcapex_dom = (1−omega_m_imp)·m_ib`; `m_ih = m_ib`, `n_ih = n_ib`, `o_d_ih = o_d_ib`.
- **Outputs.** `data/weight_system.csv` (every name, raw value, balanced value, **basis
  column mandatory** — nominal_basic_price vs chain-volume-consistent, per R3, vintage) + a
  paste-ready `.mod` block. The §5 checker is the acceptance test: builder output must pass
  at `--tol 1e-12`. When this lands, upgrade `n_c`'s `@prov-exempt` to a REAL tag against
  `data/weight_system.csv` — a builder-emitted, independently-tracked artefact is
  legitimate provenance (the checker-emitted `weight_closure_derivation.txt` was not, and
  is withdrawn — R6; `.csv` also evades the `.gitignore` `*.txt` trap — R2).
- **Supersession made self-asserting** (CLAUDE.md staleness doctrine): `build_io_bridge.m`
  and `build_io_division_rows.m` each get a top-of-file
  `error('superseded by build_weight_system.m (2026-08-02); raw-bridge mode: set AUSPAC_RAW_BRIDGE=1')`
  guard (env-var escape hatch for archaeology), and their CSV emits gain a
  `# SUPERSEDED-BY: weight_system.csv` header line so any downstream reader that greps the
  artefact sees the pointer. `@prov` tags then migrate from the retired CSVs to
  `weight_system.csv`. Until the builder lands, the §2 scalar + §5 guard are the complete
  interim system — the builder changes where the closed numbers are minted, not whether
  they are closed.

---

## 7. Register/rulings compliance statement

- No §5 closed item touched: `theta_dem=0.05` and `theta_dem_nmk=0.05` unchanged (§1.-4
  ADOPTED form preserved verbatim, including the `b3_ib` growth-form host); insulated
  belief VAR untouched (no companion input changes, §2.2); no do-not-re-chase parameter
  moved. The `w_pq_nmk` basis question (register §5.37 backlog) is adjacent but untouched —
  `w_pq_*` are price-composite weights, not in this closure. [stated]
- The `.mod:1773` "documented, immaterial" wedge disposition is a code comment, not a
  register ruling; this spec supersedes it openly (E9) — flag to the principal in the
  adoption decision.
- New register entries owed at adoption: (i) Check H + checker (a §3 battery footnote);
  (ii) the C9 `kappa_xq` fixed-point follow-up (threshold −0.0016, see C9); (iii) the RDP
  refresh debt increment (Check F will see moved pins after `repin_irf`); (iv) the nmk
  wedge-attribution question (R9) if the principal adopts the nmk leg anyway — the
  opposite-signed wedges must stay on the record as an open boundary-misallocation signal,
  kept visible by the checker's `--explain` joint-residual line.
- Independent math-review verification on the record (review item 13, machine-verified):
  **no register §5 ruling covers the m_i/n_i closure** — the "no closed item re-litigated"
  claim above is confirmed, not just asserted. Review item 12 (the 0.2321 joint-coherence
  identity) is folded into §1.3. All 13 E-patch old_strings byte-exact and unique at
  `fd87bb6`; every §1/§2/§4.1/§5.3 number reproduces under exact decimal arithmetic;
  SS-neutrality confirmed (no `m_*`/`n_*`/`o_*`/`s_div_*` token in `steady_state_model`,
  `au_pac.mod:3832`→EOF); no unit-class bridge created or destroyed; `m_xnr` reader-free
  status confirmed; the E10 tag-block parse and E6 Check-E non-trigger confirmed. [stated,
  math review]

---

## MATH REVIEW REVISION (governs over conflicting text above)

Independent math review, 2026-08-02, against the working tree at head `fd87bb6`
(model object FRESH, `mod_sha1=19426a...`). Five blocking findings, six minor. Load-bearing
patch/checker content has been fixed in place above (E1, E9, E10, §1.1 rationale, §1.3,
§3, §4.3, §4.4/E14, §5.1-§5.4, §6, §7); this section is the authoritative record of WHAT
changed and WHY, and **governs wherever any residual text above still conflicts**. All
review numbers below were re-verified this session under exact decimal arithmetic
[computed] unless marked otherwise.

### R1 (blocking) — missed reader: `dynare/gates/check_identities.m`

The original §3 "complete live-reader closure" grep excluded `dynare/gates/`.
`check_identities.m:39-42` computes BOTH closures with the retired six-leg formula and
hard-quotes the retired wedges; post-patch it would print `mclose = 0.586139` vs 0.5830
(+0.0031393) and `nmkclose = 0.185349` vs 0.1849 (+0.00044935) [computed] while never
failing (`:66-68` asserts identities (1)-(3) only) — a live gate contradicting the new
E1/E9 "BY CONSTRUCTION" comments and Check H. **Resolution: new patch E14 (§4.4)** — full-S
/ full-S_nmk formulas, residuals printed against 1e-9, hard `assert`; lands atomically with
E1-E13. Re-swept inventory [stated, this session]: exactly three `.m` files under
`dynare/`+`data/` reference `m_*`/`n_*`/`o_*` — `check_identities.m` (formulas → E14),
`build_io_bridge.m` (builder emit), `estimate_dwelling_consumption.m:6` (comment only).

### R2 (blocking) — `.gitignore` trap on the planned `@prov` artefact

`.gitignore:19` blanket-ignores `*.txt` (and `:20` `dynare/*.txt`); every tracked
`dynare/aux/*.txt` needed an explicit negation (`:80,:83,:88,:107,:114` — verified this
session) and `.gitignore`'s own comments document the rule swallowing evidence files.
`dynare/aux/weight_closure_derivation.txt` would have been swallowed, `git add` refused
without `-f`, and Leg-E E1b (`check_provenance.sh` `git ls-files --error-unmatch`) would
hard-FAIL Tier-3 on the landing commit. **Resolution: the artefact is WITHDRAWN entirely**
(see R6 — `@prov-exempt` removes the need for it). If any future design revives a tracked
`dynare/aux/*.txt`, it must add the `!`-negation AND verify with
`git check-ignore -v <path>` (expect no match) before running `check_provenance.sh`.

### R3 (blocking) — the closure targets' accounting basis was never established

`m_*`/`n_*` are `nominal_basic_price` objects (every row of
`data/io_bridge_coefficients.csv`; `build_io_bridge.m:206-217`); `w_qn_nm`/`w_qn_nmk` are
chain-volume GVA shares. The builder's own stated targets are nominal —
`w_qn_nm_exag = 0.580455` (CSV `:26`) and `pubserv_share = 0.188458` (CSV `:20`) — and the
register (`open project issues.md:3845-3847`) treats the bases as genuinely different.
Decomposition [computed, exact]:

| | genuine bridge residual (vs nominal target) | basis/vintage difference | total wedge (vs chain-volume target) |
|---|---|---|---|
| market | `S − 0.580455 = +0.0111894` (+1.93%) | `0.580455 − 0.5830 = −0.002545` | `+0.0086444` |
| nmk | `S_nmk − 0.188458 = −0.0170552` (−9.05%) | `0.188458 − 0.1849 = +0.003558` | `−0.0134972` |

On the consistent nominal basis both wedges are LARGER and remain opposite-signed — so the
scalar rescale is an IMPOSITION of model-consistent chain-volume closure, not a diagnosis
(the original framing implied the latter). Consequences fixed in place: (i) §1.3 carries
the decomposition; (ii) E1/E9 now state the rescaled literals are DEFINITIONALLY
chain-volume-consistent contents, no longer `nominal_basic_price` io_bridge coefficients;
(iii) the checker's `--explain` prints both-basis residuals + the joint residual (§5.3);
(iv) §6's RAS column targets corrected to nominal shares with an explicit, separate basis
bridge (a nominal I-O matrix must not be RAS-balanced onto chain-volume margins).

### R4 (blocking) — the "GDP-P = GDP-E exact" claim was false and is deleted

GDP-E is `ln_Q_E` (`au_pac.mod:3446`), built from `w_i` ONLY — no `m_*`/`n_*` anywhere —
error-correcting to `ln_Q` at `theta_E`; `sd_gap = yhat_E − yhat_au` (`:3458-3460`), and
`:3450-3452` states the gross-vs-VA wedge as a DESIGN property. The rescale moves `yhat_au`
(via `yhat_nm_dem`/`yhat_nmk_dem`) and therefore moves `sd_gap` by an amount this spec does
not compute; it certainly does not make GDP-P = GDP-E exact. This was a comment asserting a
falsifiable fact the model contradicts — Check E's defect class, but Check E would NOT fire
(its `CLAIM_RE` matches only "feeds nothing"/"is reporting-only"/"is never read",
`check_structural_claims.py:53-57`). **Resolution:** E1 rewritten to the true delivered
property (uniform-expansion coefficient equals `w_qn_nm`; a permanent LEVEL shift injects
no transient wedge into `yhat_nm_dem`); the GDP-E effect is to be MEASURED, not asserted —
E14 note (iii): record `check_identities.m`'s printed `std(sd_gap)` before/after and quote
the measured pair in the adoption note.

### R5 (blocking) — motivation was overstated ~two orders of magnitude; corrected scale and re-argued adoption

The model has NO permanent growth-RATE shock: all drifts are fixed parameters
(`:1185-1194`), `ln_lambdaN_LR` is a LEVEL random walk (`:2879`), `ln_lambdaN` is
AR(`rho_lambdaN = 0.95`) toward it (`:2882`), `dln_pop_bar` is stationary AR (`:3688`)
[stated]. Every trend shock ⇒ permanent LEVEL shift, finite cumulated growth deviation ⇒
the residual injects a bounded one-off wedge, drained at `theta_dem = 0.05` (half-life
13.5q). Per +1% permanent level shift [computed]: market `yhat_nm_dem` wedge ≤ 0.0086%
(≤ **0.0148%** as the sector gap `yhat_nm_dem/w_qn_nm` all five behavioural readers take);
nmk ≤ 0.0135% (≤ **0.073%** as sector gap). The unbounded `(S − w_qn_nm)/theta_dem = 0.173`
reading requires a shock class that does not exist. The "+0.86 pp of GDP-worth of content"
level framing is retired (§1.1 table).

**Adoption re-argued on the corrected numbers — decision for the principal:**
- **Option A — adopt both closures (E1-E14 as specced).** Benefit: by-construction adding-up
  discipline + three coordinated guards (Check H, checker, E14) + the §1.3 joint-coherence
  identity (0.2321 exactly); removes small but permanent-class transients; market direction
  is loop-gain-safe. Cost: full §3 battery + repin + RDP debt increment; the nmk leg's
  +24.51% bakes an UNDIAGNOSED, opposite-signed wedge (R9) into "by construction" status —
  mitigated (not resolved) by the checker's permanent `--explain` decomposition.
- **Option B — market-only now (E1-E8 + E14 with the nmk assert demoted to WARN + Check H
  market check only), nmk deferred** pending the R9 wedge attribution. Benefit: the cheap,
  well-understood −1.46% leg lands; the murky −9.05%-on-nominal-basis nmk wedge stays
  visibly OPEN instead of being closed by construction. Cost: two landing cycles; the
  `.mod:1773` wedge comment survives one more vintage (E9 deferred with E10-E13).
- Doing nothing is also defensible on pure magnitude (≤0.015%/0.073% transients); the case
  for acting is structural (guards + the CLAUDE.md staleness doctrine), not quantitative.
  The spec no longer claims otherwise.

### R6 (blocking) — the E10 `@prov` re-point was self-satisfying; replaced with `@prov-exempt`

Re-pointing `n_c`'s tag at a file emitted by `check_weight_closure.py --write-artifact`
would have the enforcing tool authoring its own E1c corpus — the guard's header rules out
value-presence-in-corpus as a PASS criterion, and the register (`:3847-3849`) already ruled
prose can never satisfy E1. It would also silently demote `n_c`'s real raw-data provenance
(the repo's FIRST and only retired entry from the 11-item unreproduced list, register
`:3828-3841`). **Resolution (in place):** E10 now carries
`@prov-exempt DERIVED 2026-08-02 closure rescale: ...` — the sanctioned escape hatch
(`check_provenance.sh:51-53`), counted separately (`EXEMPT_COUNT` 0 → 1, first use,
visible), raw lineage kept on the record, no artefact, no gitignore exposure (dissolves
R2). §4.3 step 3 now verifies `EXEMPT_COUNT` on the landing run. Long-run: upgrade to a
real tag against builder-emitted `data/weight_system.csv` when §6 lands. ⚠ Wording hazard
recorded at E10: `PROV_TAG_RE` (`:131`) matches "`@prov` + whitespace + two words" anywhere
in the tag block — never write that byte sequence in the comment prose.

### R7 (minor) — Check H was a no-op in its headline scenario and borrowed the wrong banner

`require_fresh` hashes the WORKING-TREE `au_pac.mod`, so a hand edit to weights is exactly
when the object is stale and the old design would warn-and-pass. §5.4 (in place) now:
returncode 2 BLOCKS when the staged diff touches a weight line
(`^[+-]\s*(m_|n_|o_(cst|gds)_|s_div_|w_qn_|w_nm_g|omega_m_imp|w_ib_m)`), with the
compile-free `export_model_object` as the stated fix; own banner + own hint text (never the
belief-sync `regen_*` advice); does not append to `failures`. Residual hole (equation-leg
edits on a stale object) disclosed and accepted — covered by check (h) + the battery.

### R8 (minor) — checker hardening

In place at §5.2: new check (h) pins SHA-256 hashes of the `dln_Q_nm_dem` /
`dln_Q_nmk_dem` equation text as embedded constants (structure from text, values from the
object; a tracked hash `.txt` would re-open R2), failing loudly when the leg structure the
S formula transcribes moves; check (g) now uses declared `P('w_g')` plus a
`w_g = w_gc + w_gi` coherence assert; the (f) (and (c)) residual-definition tautology is
stated so a PASS is not mistaken for independent bridge confirmation.

### R9 (minor, decision-relevant) — wedge attribution: three candidates the scalar must be argued against

1. **`w_i` pin-vintage mismatch.** Holding ALL `n_*` at raw pins, `w_gc` alone closes the
   nmk identity at `w_gc = (0.1849 − 0.0550573913)/0.581727 = 0.223202` [computed; the
   review's 0.223197 is a small arithmetic slip]. The io_bridge is the 2021-22 IxI table —
   a COVID year with elevated GFCE — while `w_gc = 0.20` is a sample-average 5206 pin, and
   the sign prediction (nmk content undershoots because the govt weight is under-pinned)
   matches the observed wedge. BUT: `w_gc → 0.223202` alone breaks the expenditure identity
   (`Σw_i − w_m` → 1.0232) — this route requires re-pinning the WHOLE `w_i` vector on a
   consistent vintage, which walks into every `w_i` reader including the belief seam. A
   live hypothesis for §6, not a cheap alternative today; §2.3's exclusion of `w_*` stands
   but now WITH this argument rather than by assertion.
2. **Nominal vs chain-volume basis** — quantified in R3: explains −0.0025/+0.0036 of the
   wedges, with the WRONG sign to explain the nmk wedge (it worsens on the nominal basis).
3. **Genuine bridge residual / boundary misallocation.** The wedges are opposite-signed
   (+0.0086444 / −0.0134972; joint residual −0.0048528233356) — the signature of a
   market/non-market boundary misallocation (private health/education is exactly the
   boundary item, and `n_c` is exactly the parameter inflated 24.5%), not a common scale
   error. A scalar fix bakes this into by-construction status; mitigation: the checker's
   `--explain` permanently prints the joint residual and both-basis decomposition (§5.3),
   so the signal remains visible; full diagnosis belongs to the §6 builder (which sees the
   underlying I-O rows).

### R10 (minor) — citation corrections (all applied in place)

- §2.1: `w_qn_nm` mentions = **40 occurrences on 37 lines** (word-bounded; "53" counted
  `w_qn_nmk` substrings).
- §1.1: `dln_ib_m` SS=0 cite → `au_pac.mod:3482` (C4 comment), not the `:243-244`
  declarations.
- §5.1: `load_model` at `model_facts.py:72`, `require_fresh` at `:101` (not `:90-118`).
- C9: `kappa_xq` lineage UPGRADED to [stated] (the review marked it [unverified] from the
  `.mod` alone, but `research/MODEL_HISTORY_AND_FINDINGS.md:237-240` was re-read this
  session: the derivation used `m_x = 0.379963`, `w_qn_nm = 0.6043` — older vintages,
  confirming "derived at an older m_x vintage"). First-order sensitivity added: expected
  move ≈ −1.46% × 0.1125 ≈ −0.0016 → the `check_gn_residuals` materiality threshold.

### R11 — positive verification (recorded so it is not re-done)

The review machine-verified, and this revision preserves: all 13 E-patch old_strings
byte-exact and unique at `fd87bb6`; every number in §1, §2, §4.1, §5.3 reproduces under
exact decimal arithmetic; SS-neutrality (no `m_*`/`n_*`/`o_*`/`s_div_*` token in
`steady_state_model`, `:3832`→EOF; `g_qnm` identity and the `w_qn_nm*g_qnm` /
`w_qn_nmk*g_y` BGP offsets untouched); the C1 tilt trap survives (residual construction +
`m_ih == m_ib` + invariant `(o_d_ib/m_ib)` ratios); no unit-class bridge created or
destroyed; `m_xnr` genuinely reader-free (`:860`, `:1607`, `build_io_bridge.m:178,211`
only); `w_nm_g*w_g = 0.13961448 ≤ 0.1849` and `phi′ < m_ib′` hold; the pre-commit anchor
`for w in warnings:` unique at `:270` with `re`/`REPO`/`os`/`sys`/`subprocess`/`warnings`/
`touch_literals` in scope; `check_provenance.sh` tag_block accumulation parses E10's
continuation-line tag; E6's "reporting pin only" does not trigger Check E; the 0.2321
joint-coherence identity (→ §1.3); no register §5 ruling covers the m_i/n_i closure
(→ §7). E14's old_string (4 lines of `check_identities.m:39-42`) was byte-verified and is
unique in that file [stated, this session].
