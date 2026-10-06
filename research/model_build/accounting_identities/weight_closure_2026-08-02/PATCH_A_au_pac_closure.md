<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: fd87bb6 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# PATCH A — Edit-ready old/new pairs for `dynare/au_pac.mod` + `dynare/gates/check_identities.m`

Source: `research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md` §4 (as amended by the
appended MATH REVIEW REVISION, which governs). **Not applied.** An agent never edits
`dynare/au_pac.mod` (2026-07-28 doctrine) — apply E1-E13 by hand or via a sanctioned
implementer, and E14 to `dynare/gates/check_identities.m` (agent-writable, but specced
here so it lands in the same change — see §4.3/E14 note below).

**Verification performed this session** (2026-08-02, against working tree at head
`fd87bb6`, `mod_sha1=19426a288ab37db1ec578a10847059ba2b67a78d`): every `old_string` block
below was extracted and matched against the current file content with Python exact
substring counting — all 14 are **byte-exact and unique (count=1)**. `--explain` on the
new checker (see `A_checker_dryrun.txt`) independently confirms the pre-patch closure
sums (S=0.5916443853644, S_nmk=0.1714027913) that this patch is designed to close.

Apply in this order (§4.3): E1-E13 to `au_pac.mod`, E14 to `check_identities.m`, in the
**same landing** — E14 alone hard-fails pre-patch (old weights violate full-S closure);
E1-E13 alone leave a live gate printing retired six-leg wedge narratives that contradict
the new E1/E9 comments.

---

## E1 — market closure comment (`au_pac.mod:1599-1601`)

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

## E2 — `m_c` (`:1602`)

old_string:
```
m_c  = 0.535742;   // market-ex-agriculture VA content of consumption
```
new_string:
```
m_c  = 0.527914392034;   // market-ex-ag VA content of consumption. DERIVED = io_bridge 0.535742 [superseded] x s_m
```

## E3 — `m_ib` (`:1603`)

old_string:
```
m_ib = 0.670678;
```
new_string:
```
m_ib = 0.660878871958;   // DERIVED = io_bridge 0.670678 [superseded] x s_m (phi_mcapex_dom rescales via :~1721)
```

## E4 — `m_ih` (`:1604`)

old_string:
```
m_ih = 0.670678;
```
new_string:
```
m_ih = 0.660878871958;   // := m_ib (ABS 5209 GFCF not asset-split); DERIVED, same s_m
```

## E5 — `m_g` (`:1605`)

old_string:
```
m_g  = 0.299821;   // market VA content of govt (distinct from non-market content w_nm_g=0.5817)
```
new_string:
```
m_g  = 0.295440381628;   // market VA content of govt (distinct from non-market w_nm_g=0.5817). DERIVED = io_bridge 0.299821 [superseded] x s_m
```

## E6 — `m_x` + `m_xnr` basis note (`:1606-1607`)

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

## E7 — `o_cst_*` row (`:1619`)

old_string:
```
o_cst_c = 0.019555;  o_cst_ib = 0.242051;  o_cst_g = 0.022484;  o_cst_x = 0.023136;
```
new_string:
```
o_cst_c = 0.019269286217;  o_cst_ib = 0.238514446331;  o_cst_g = 0.022155491245;  o_cst_x = 0.022797965017;   // DERIVED: raw rows x s_m (closure rescale 2026-08-02) so sum_d o_d_k tracks the rescaled m_k exactly
```

## E8 — `o_gds_*` row (`:1620`)

old_string:
```
o_gds_c = 0.066982;  o_gds_ib = 0.080358;  o_gds_g = 0.028021;  o_gds_x = 0.058232;
```
new_string:
```
o_gds_c = 0.066003340801;  o_gds_ib = 0.079183907021;  o_gds_g = 0.027611591361;  o_gds_x = 0.057381185117;   // DERIVED: raw rows x s_m; o_svc_* residual defs below then rescale automatically
```

(`o_svc_*` at `:1621-1624` and `s_div_*` at `:1616-1618`: **no edit** — derived residuals.)

## E9 — nmk closure comment (`:1773`)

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

## E10 — `n_c` + its `@prov` tag (`:1774-1781`)

C8/R6 resolution: the rescale breaks E1c/E1d against the raw CSV; use the sanctioned
`@prov-exempt` escape hatch (`check_provenance.sh:51-53,:132,:183`), NOT a re-point at a
checker-emitted artefact (that would be self-satisfying). ⚠ Wording hazard, verified this
session: the guard's `PROV_TAG_RE` is `@prov\s+(\S+)\s+(\S+)` (`check_provenance.sh:131`),
so "`@prov` + whitespace + two words" ANYWHERE in the tag block classifies as a live tag
with a bogus artefact path and hard-fails E1a — the new comment below deliberately never
writes that sequence; keep it that way on any future rewording.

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

## E11 — `n_ib` (`:1782`)

old_string:
```
n_ib         = 0.013219;  // business-investment VA content (also the govt-investment leg n_gi)
```
new_string:
```
n_ib         = 0.016459611253;  // business-investment VA content (also the govt-investment leg n_gi AND the ln_QN_g netting :~2614). DERIVED = raw 0.013219 [superseded] x s_n
```

## E12 — `n_ih` (`:1783`)

old_string:
```
n_ih         = 0.013219;  // housing-investment VA content (= GFCF content)
```
new_string:
```
n_ih         = 0.016459611253;  // housing-investment VA content (:= n_ib, GFCF convention). DERIVED, same s_n
```

## E13 — `n_x` (`:1784`)

old_string:
```
n_x          = 0.029501;  // intl-education export VA content (total-X basis)
```
new_string:
```
n_x          = 0.036733110793;  // intl-education export VA content (total-X basis). DERIVED = raw 0.029501 [superseded] x s_n
```

---

## E14 — `dynare/gates/check_identities.m` (added by math review R1)

Agent-writable (not `au_pac.mod`) — but must land atomically with E1-E13: pre-patch, this
new hard `assert` correctly FAILS (old weights violate the full-S closure), so E14 must
never be applied alone, and E1-E13 alone leave this live gate printing retired six-leg
wedge narratives ("raises it ~+0.012", "-0.0131 wedge documented") that contradict the new
E1/E9 comments. Replaces the old six-leg formulas and narratives at lines `:39-42`;
byte-verified unique in the file this session (count=1).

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

Notes (SPEC A §4.4): (i) the hard `assert` is deliberate — the pre-review gate could not
fail on a closure violation (its `:66-68` verdict covers identities (1)-(3) only), which
is CLAUDE.md's superseded-tool-that-still-runs hazard. (ii) This embeds the S formula a
THIRD time (mod equation, python checker, this gate) — accepted because the gate must
stay MATLAB-native and independent of `model_object.json` freshness mid-run; silent
divergence of any copy trips a guard via check (h) (equation-hash) plus this assert.
(iii) R4 measurement rider: record the `(5)` block's `std(sd_gap)` line
(`check_identities.m:62-63`) from the last pre-patch run and the first post-patch run —
that before/after pair IS the measured GDP-E-side effect of the rescale; quote it in the
adoption note instead of any by-construction GDP-E claim. (iv) If the principal adopts
market-only scope (R5/R9 option B), split the assert: keep `mres` hard, demote `nres` to a
printed WARN until the nmk wedge attribution closes.

---

## Post-patch identity checks [computed, must reproduce — SPEC A §4.1]

- `S′ = 0.55×0.527914392034 + 0.13×0.660878871958×(1−0.21) + 0.13×(0.826×0.660878871958)×0.21 + 0.06×0.660878871958 + 0.20×0.295440381628 + 0.04×0.660878871958 + 0.25×0.338784697292 = 0.583000000000065` → rel. residual 1.1e-13 ✓
- `S_nmk′ = 0.20×0.581727 + 0.55×0.101881743820 + 0.13×0.016459611253×0.79 + 0.06×0.016459611253 + 0.04×0.016459611253 + 0.25×0.036733110793 = 0.184900000000233` → rel. residual 1.3e-12 ✓
- `Σ_d o_d_k = m_k` exact for all four k (svc rows are residual-defined) ✓
- `phi_mcapex_dom′ = 0.826×0.660878871958 = 0.545885948237 < m_ib′` ✓

`dynare/aux/check_weight_closure.py` is the mechanical re-verification of all four (run
`--explain` post-patch and after `export_model_object`; see SPEC A §4.3 sequencing).

## Sequencing (human/orchestrator runs MATLAB; no agent does — SPEC A §4.3)

1. Apply E1-E13 to `au_pac.mod` AND E14 to `check_identities.m` in the SAME landing.
2. `matlab -batch "addpath('dynare/paper'); export_model_object"` (repo root, compile-free).
3. `python3 dynare/aux/check_weight_closure.py --explain` → must PASS. Then
   `bash dynare/aux/check_provenance.sh` and confirm `EXEMPT_COUNT` went 0 → 1 (`n_c` sole
   exempt entry).
4. Apply `PATCH_A_precommit.md` (Check H wiring).
5. Full register §3 battery (all three BK gates, Tier-3 on a clean tree, C21,
   `check_gn_residuals`, `repin_irf` + `derive_nominal_pins`/`derive_supply_pins`,
   `irf_uncertainty_bands`). Expect small IRF pin moves; adjudicate before commit.
6. Commit (human only): this spec + both patch files + checker + pre-commit Check H +
   regenerated `model_object.json` together.
