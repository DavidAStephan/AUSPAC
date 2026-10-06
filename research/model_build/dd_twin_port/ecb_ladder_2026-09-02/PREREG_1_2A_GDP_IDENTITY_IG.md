# PREREG — **LADDER ROW 1.2a (T4, first half): PUBLIC INVESTMENT ENTERS THE GDP IDENTITY.** Data-exact by construction.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (battery L11A): endo 358 (aux 68) | exo 121 | param 713 | mod_sha1 214d916bfd3c | legs 145 -->

## §0 THE DEFECT (SYNTHESIS T4) AND WHY IT IS SPLIT
`AU_YER = C + IB_M + IB_NM + IH + X − M + G + AU_REST_DEM` (simulation/identities/model.inc:2) omits
`AU_IG`, which `AU_YHAT_DOM` carries at `au_w_gi`; so a public-investment response reaches the
demand-side gap but NOT `AU_YER`, hence not `AU_Y_GAP` (= log AU_YER − AU_YSTAR_L), which
consumption, dwellings, `tau_PAYG` and house prices read. `AU_REST_DEM` was built as the data
remainder (build_dbase.m:774) and build_dbase.m:766 records that public GFCF SITS IN IT.
- **1.2a (this stage):** `+ AU_IG` in `AU_YER` and `AU_ABS`; `AU_REST_DEM := AU_REST_DEM − AU_IG` in
  the DATA, so the identity stays EXACT on history (WALL 2 holds by construction) and the
  remainder no longer contains public GFCF. The three decomposers that list the identity's
  components by name (phase_attribution.m node_decomp, equivalence_battery.m SH/comps, fiscal.m's
  remainder print) gain the new component in the same edit.
- **1.2b (NOT built; design filed):** the three inventory terms. In the twin they are
  FRACTION-class gap objects (`AU_IV_GAP = ΔAU_IV_STOCK`, `AU_IV_AG`, `AU_IV_M`, build_dbase.m:1120-
  1132, in units of output share), while `AU_YER` is a $bn LEVEL. Entering them needs a level
  bridge — the natural one is `IV_level = (AU_IV_GAP + AU_IV_AG + AU_IV_M) · exp(AU_YSTAR_L)` — and
  a decision on whether `AU_REST_DEM` is netted by the SAME model-generated object (which makes the
  history identity depend on a modelled series, not data) or whether an ABS inventories series is
  brought in (5206 has one). That is a design choice with a WALL 2 consequence and is filed here
  rather than guessed.

## §1 PREDICTIONS
| # | prediction | kill |
|---|---|---|
| L12-P1 | dimension triple identical (358/68/121/713); `mod_sha1` changes; **WALL 2 max|res_AU_YER| at machine zero** (the remainder is re-netted in data); PILOT ALL PASS; BGP walls unchanged to 3 dp | WALL 2 or any wall ⇒ REVERT |
| L12-P2 | `gdp_pct` moves on every shock by the `AU_IG` contribution: launch share ≈ 3–4 % of GDP × the IG response (e.g. `eps_i` −0.226 % → ≈ −0.008 on GDP; `eps_g` +0.012 → ≈ +0.0004). Through `AU_Y_GAP`, consumption/dwellings/policy legs move SMALL. `AU_YHAT_DOM` is UNCHANGED (it already carries IG) | a leg moving by more than the IG share × its own IG response on a non-gap chain ⇒ investigate |
| L12-P3 | **0 sign flips away; DEFECT 40 does not rise; INSIDE 12 does not fall; TOTALGAP 113 does not rise** | any ⇒ REVERT |
| L12-P4 | phase_attribution's `AU_YER` node decomposition residual stays at its P43 floor with EIGHT components | a non-zero residual ⇒ the decomposer is missing a component ⇒ STOP |
| L12-P5 | fiscal.m's remainder share falls by the IG share (was +4.25 % of GDP at 2025Q4; IG ≈ 3–4 %) | |

## §2 CONTROLS
- L12-C1 the compiled `AU_YER` reads `AU_IG` (grep); L12-C2 WALL 2 (pilot gate) is the exactness control and can be seen to fail (a remainder not re-netted fails it at the IG scale, ~1e1 $bn against a 1e-9 wall); L12-C3 `diff_legs.py` against `equivalence_legs_BEFORE_1_2A.csv`.
## §3 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 verbatim. Battery `L12A`.
