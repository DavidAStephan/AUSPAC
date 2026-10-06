# Register entry draft — marginal-VA-content routing (paste into `research/open project issues.md`)

Rewritten 2026-08-03 after three adversarial reviews (REVISE/REVISE/REJECT); the earlier
adoption-flavoured draft is superseded. Verdict and full disproof:
`research/model_build/accounting_identities/marginal_va_content_2026-08-03/MARGINAL_SPEC_v2.md`.

## For §5 (closed, do-not-re-chase)

- **Marginal-VA-content routing REJECTED (2026-08-03).** Proposal: route consumption's
  cyclical excess over potential growth at marginal content m_c/D_c (uplift ×1.182) to cut
  the GDP(E)-vs-GDP(P) wedge (std(sd_gap)=2.0692; eps_i Q8 leakage 36%). Disproof
  (MARGINAL_SPEC_v2.md §1, all measured at model-sha1 83f4a59f): (1) the inelasticity
  premise is FALSE for dwellings — beta_dw_c=0.053/rho_dw=0.945 (LR 0.9636), 40% of the
  unrouted slice, au_pac.mod:3484 in writing; (2) D_c = m_c+n_c+omega_pc splices
  price-frame and quantity-frame contents — s_c=0.154 < dwellings content 0.1687 and
  m_c+n_c+dw_c+omega_pc = 1.0147 > 1, so D_c has no accounting referent; (3) the
  premise-honest uplift is 1.00–1.05 and the identity-closing 1.377 sits on the
  absorption=1 boundary (sd_gap sign flips) — no constant content vector can close
  GDP(E)=GDP(P) at all horizons (theta_dem drain G4; eps_q/eps_q_m/eps_ag have no
  expenditure counterpart; absorption is horizon-varying); (4) HYBRID band slack 0.0405%
  of level vs +0.049%/+0.042% same-class precedents, third widening prohibited
  (check_bk.m:100) pending the §1.-4 root-displacement analysis; (5) delivery 0–2.3% of
  std(sd_gap) at any defensible calibration while the dominant drivers (eps_pcom 23.5%,
  eps_m_ne 16.9%, G4 −23.9% shutoff) are untouched. REOPEN only with all four of:
  w_iad_* audit resolved; s_c decomposed in build_io_bridge; root-displacement analysis
  done; successor uses the R-A form (realised supply-only aggregate reference, preserves
  the exact potential-cancellation of ln_Q). Do NOT re-derive the surviving machinery —
  it is archived in MARGINAL_SPEC_v2.md §4.
- **Blanket content rescale ×1/0.7679 REJECTED with prejudice** (confirmed by all three
  reviewers): rescaling m_j breaks Σ w_j m_j = w_qn_nm and reopens the 3c28165b permanent
  phantom wedge (0.3023·w_qn_nm·δ, drained only by theta_dem).
- **Exports excluded from any content-uplift scheme on economics** (price-rationed
  resource supply, b_xres=0): marginal domestic content of export demand is not above
  average. Not merely prudence — do not revisit without a non-resource io_bridge basis.

## For §1 (open) — new items arising

- **w_iad_* content-vs-share audit.** au_pac.mod:1821 declares the iad weights
  "import-CONTENT coefficients, NOT shares", but iad is used as the growth rate of imports
  (:3350), where the correct coefficient is the share imp_j·w_j/w_m. Implemented dln_c
  coefficient inside w_m·dln_m is 0.0425 vs content-consistent 0.1189 (0.36×); business inv
  1.64×; Σ w_j·imp_j = 0.283 vs w_m = 0.23. ~38% of the consumption content leak and
  eps_m_ne (16.9% of sd_gap variance) sit behind this. Resolve deliberate-vs-bug against
  the wp1044 Eq-107 recipe; a fix is an estimation change ⇒ full §3 battery + repin.
- **s_c decomposition in build_io_bridge** (measurement only): split
  1−m_c−n_c−omega_pc = 0.154 into {dwellings, mining, ag, net product taxes, basis
  residual} and reconcile omega_pc (price frame) vs 1−m_c−n_c (quantity frame) vs
  w_nm_m = 0.171851 (raw basis). Precondition to any future content-calibration talk.
- (Reinforced, already open as §1.-4) **HYBRID root-displacement analysis** — now gates
  every demand-side reader change; remaining band slack 0.0405% of level.

---

**Provenance of this draft.** Every parameter cited above was re-read this session via
`python3 dynare/aux/model_facts.py <name>` against the compiled model
(`model_facts.py --check` → FRESH, `mod_sha1=83f4a59f8ce966a61bf98355cb849151986c2eca`,
`generated=2026-08-03T15:57:17`, `head=98e6558` — same stamp as `MARGINAL_SPEC_v2.md`'s
front matter): `beta_dw_c=0.053`, `rho_dw=0.945`, `psi_dw=0`, `w_qn_dw=0.0928`,
`w_qn_m=0.118`, `w_qn_ag=0.0213`, `w_qn_nm=0.583`, `w_qn_nmk=0.1849`, `m_c=0.527914392034`,
`n_c=0.101881743820`, `omega_pc=0.2162`, `w_c=0.55`, `w_m=0.23`, `w_m_ne=0.95`,
`w_m_e=0.05`, `w_iad_ne_c=0.193`, `w_iad_e_c=0.027`, `theta_dem=0.05`,
`theta_dem_nmk=0.05`, `psi_qm=0`, `b_xres=0` — all [stated]. The derived arithmetic
(`s_c=0.154004`, `m_c+n_c+dw_c+omega_pc=1.014723`, import elasticity
`w_m_ne·w_iad_ne_c+w_m_e·w_iad_e_c=0.18470`, `m_ib+n_ib=m_ih+n_ih=0.677338`,
`m_g+w_nm_g=0.8771` for the govt-consumption content figure) reproduces to the digit from
these values and matches `MARGINAL_SPEC_v2.md`'s independent reproduction. No new
arithmetic beyond the spec was introduced; this draft is a compression of
`MARGINAL_SPEC_v2.md` §4/§6, not a new claim.
