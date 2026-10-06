#!/usr/bin/env python3
"""check_weight_closure.py -- demand-aggregate adding-up closure guard (Check H).

WHY THIS EXISTS
----------------
`dln_Q_nm_dem` (au_pac.mod:3486) and `dln_Q_nmk_dem` (au_pac.mod:3543) are demand-growth
identities whose coefficients on a uniform permanent demand expansion (S, S_nmk) should
equal the corresponding chain-volume GVA shares (`w_qn_nm`, `w_qn_nmk`) -- otherwise a
permanent level shift injects a transient wedge into `yhat_nm_dem` / `yhat_nmk_dem`, which
feed every pQ/n VAR reader, `b2_pQ`, `b3_ib`, `b5_n`. Pre-2026-08-02 the io_bridge-derived
`m_*`/`n_*` literals left both sums off target (S vs w_qn_nm: +1.48% rel; S_nmk vs
w_qn_nmk: +7.30% rel). The 2026-08-02 closure rescale (s_m, s_n scalars) makes both hold
BY CONSTRUCTION (~1e-13). This script is the guard that keeps it that way.

Full derivation: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md (SPEC A, §1-§5).

SOURCE OF TRUTH
----------------
`archive/aux/model_object.json` ONLY -- never `au_pac.mod` text for VALUES (the `@#if`-
decided-facts doctrine). Freshness is delegated to `model_facts.py` verbatim -- imported,
not re-implemented -- so the two tools' staleness semantics can never diverge. The `.mod`
text IS read for check (h), but only to hash equation STRUCTURE, never to source a value.

CHECKS (see SPEC A sec 5.2; (i)/(j) added 2026-08-03, DESIGN_SPEC_v2 W2)
--------------------------------------------------------------------------
  (a) market closure       S = w_qn_nm
  (b) nmk mirror           S_nmk = w_qn_nmk
  (c) division rows        o_cst_k + o_gds_k + o_svc_k = m_k, k in {c, ib, g, x}
  (d) mining-capex routing phi_mcapex_dom/phi_mcapex_nmk match the chi_mcapex definition
                           (REWRITTEN 2026-08-04 Stage J -- it used to enforce the C4
                           double-deduction; see check_d's docstring)
  (e) GFCF conventions     m_ih/m_ib and n_ih/n_ib match the io_bridge dwelling rows
                           (REWRITTEN 2026-08-04 Stage K -- was m_ih == m_ib bitwise)
  (f) s_div partition      s_div_cst + s_div_gds + s_div_svc = 1
  (g) routing coherence    w_g == w_gc + w_gi, and w_nm_g*w_g <= w_qn_nmk
  (h) equation-drift guard SHA-256 of the dln_Q_nm_dem / dln_Q_nmk_dem RHS text matches
                           pinned constants below -- a closure PASS is meaningless against
                           an equation whose leg structure this script no longer transcribes
  (i) overlay partitions   w_qn_* / w_pq_* / expenditure / import-basis partitions sum to 1,
      + cross-basis wedges plus the four cross-basis (w_qn vs w_pq) wedge legs stay inside a fixed
                           +/-0.005 bound with the equal-and-opposite identity holding to 1e-9
  (j) overlay eq-drift     SHA-256 over 16 nominal-P*Q overlay equations' RHS text (piQ,
      guard                piQ_dom, the eight share_Q*_nom/share_VA_sum_nom legs, the six
                           expenditure-side share_*_nom legs, share_E_sum_nom), extracted by
                           `eq_rhs_text_block()` -- which (h) also uses since 2026-08-05, the
                           single-line extractor having been removed as a live hazard

(c) and (f) are TAUTOLOGY CAVEATS: both use compiled `o_svc_*`/`s_div_svc`, which are
themselves residual definitions (`o_svc_k = m_k - o_cst_k - o_gds_k`, `:1621-1624`;
`s_div_svc = 1 - s_div_cst - s_div_gds`, `:1618`). A PASS here is not independent
confirmation of the I-O bridge -- it only bites if a residual definition is ever replaced
by a free literal, which is exactly the drift class it exists to catch.

SHARED-PARAMETER NOTE (corrected 2026-08-03, DESIGN_SPEC_v2 §0.3 -- supersedes any earlier
"only w_qn_nm is shared" statement, which was FALSE): checks (a)/(b) and the nominal-P*Q
overlay (au_pac.mod:2768-2804) share EIGHT parameters -- {w_c, w_ib, w_ih, w_gc, w_gi, w_x,
w_qn_nm, w_qn_nmk}. The closure S = Sum_j w_j*m_j = w_qn_nm has two sides: a future closure
repair executed on the EXPENDITURE weights (legitimate at an ABS basket re-base) would keep
(a)/(b) green while breaking the overlay's expenditure-side partition
w_c+w_ib+w_ih+w_gc+w_gi+w_x-w_m = 1. That two-sided exposure is check (i)'s #3 sub-check.

USAGE
-----
    python3 archive/aux/check_weight_closure.py                # PASS/FAIL, exit 0/1/2
    python3 archive/aux/check_weight_closure.py --explain       # leg tables for every check,
                                                                # both-basis + joint residual
    python3 archive/aux/check_weight_closure.py --tol 1e-6      # relative tolerance override
                                                                # (default 1e-9; (a)-(h) only --
                                                                # (i) uses fixed absolute bounds,
                                                                # see CHECK_I_* constants below)
    python3 archive/aux/check_weight_closure.py --allow-stale   # answer from a stale object
    python3 archive/aux/check_weight_closure.py --print-eq-hashes  # print current (h) AND (j)
                                                                   # hashes, for a deliberate re-pin

Exit codes: 0 pass / 1 closure failure / 2 model object stale or missing (from model_facts).

NOTE ON --write-artifact: WITHDRAWN by math review (R2 + R6, SPEC A). A checker-emitted
`@prov` artefact would be self-satisfying, and a new `archive/aux/*.txt` would be swallowed
by the `.gitignore:19` blanket `*.txt` rule without an explicit negation. `n_c`'s
provenance uses `@prov-exempt` instead (au_pac.mod, E10) -- no artefact exists or is needed.
"""
import argparse
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
MOD_PATH = os.path.join(REPO, "archive", "au_pac.mod")

sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(REPO, 'dd_twin', 'aux'))   # model_facts.py moved there at the archive move (§1.-714); found at the first UNFREEZE (§1.-732)
os.environ['MODEL_FACTS_MODEL'] = 'prod'   # D.2b (§1.-615): this guard judges au_pac.mod's prose -- pinned to the feature reference
import model_facts as mf  # noqa: E402  (freshness semantics reused verbatim, not copied)

GREEN, RED, YEL, DIM, RST = mf.GREEN, mf.RED, mf.YEL, mf.DIM, mf.RST

DEFAULT_TOL = 1e-9

# ---- (h) equation-drift pins: SHA-256 of the RHS text (LHS name through the terminating
# ';', trailing '// comment' stripped) of the two demand-growth identities. Pinned against
# au_pac.mod at mod_sha1=19426a288ab37db1ec578a10847059ba2b67a78d (fd87bb6, pre-patch --
# these equations are unaffected by the E1-E13 literal rescale, only their coefficients
# move). Re-pin deliberately with --print-eq-hashes after any legitimate equation edit.
EQ_HASHES = {
    # RE-PINNED 2026-08-04 (GDP identity closure, Stage D-1): the export leg in both equations is
    # now written at resource-vs-non-resource VA content --
    #   w_x*(m_xnr*(dln_x-g_x) + w_x_res*(m_xres-m_xnr)*dln_x_res)
    # -- replacing w_x*m_x*(dln_x-g_x). This guard is a TEXT hash, so it fires on the rewrite even
    # though the split is currently DISABLED (m_xres=m_x => m_xnr=m_x => the dln_x_res coefficient is
    # exactly zero and the equations are numerically identical to the pre-change form; see the
    # au_pac.mod note at the m_xres assignment for why it is disabled -- it fails the HYBRID BK band).
    # Closure checks (a)/(b) PASS unchanged, which is the substantive test: the *nr legs are DERIVED
    # residuals so Sum w_j*m_j == w_qn_nm holds bit-exactly either way.
    # Previous pins (pre-2026-08-04):
    #   dln_Q_nm_dem  69e9bd2ba8306b61b599c3defd55bd1eabd4c97cedb28f2895afd5461ec6c5b4
    #   dln_Q_nmk_dem 21f65536897ba1e7a9c24e7b9c9b6d9bed23f3903762ce95388064f5bde5594c
        # RE-PINNED again 2026-08-04 (D-3): the CONSUMPTION leg is now split rent vs non-rent --
    #   w_c*(m_cnr*(dln_c-g_c) + s_crent*(m_crent-m_cnr)*dln_k_dw)
    # Rent is ~proportional to the predetermined dwelling stock, so the marginal dwellings
    # content of a consumption CHANGE is ~0 though the average is 17.7%. m_crent/n_crent are
    # DERIVED residuals => s*m_crent+(1-s)*m_cnr == m_c exactly, so (a)/(b) are untouched.
    # Previous pins (export-split rewrite, earlier same day):
    #   dln_Q_nm_dem  04e9e642a744a3d2bdf34b2910d50373d477392b781a8313d58f387918ccc1e6
    #   dln_Q_nmk_dem 27eca17bc72a8d0e724c4aff346d20231ec9722dca3de74a8f9a83bca05a02bb
    # RE-PINNED again 2026-08-04: the export correction's DRIVER changed from dln_x_res (mining
    # OUTPUT) to dln_x_res_cap (mining CAPACITY, au_pac.mod dln_x_res_cap block). NUMERICALLY INERT
    # -- the split is still disabled, so the coefficient (m_xres-m_xnr) is exactly zero and neither
    # driver moves anything; this is a pure text change, which is precisely the case (h) is built to
    # notice. (a)/(b) re-verified PASS at the same commit. The driver was swapped because capacity is
    # the channel Check H (a) closure is actually built on (ln_x_eq's w_x_res*ln_QN_m leg); it was
    # ALSO hoped to be cheaper on the HYBRID jumper root and it is NOT -- see the au_pac.mod note,
    # which now records the corrected mechanism.
    # RE-PINNED again 2026-08-04 (Stage F): the market accumulator gained the IMPORT-SUBSTITUTION
    # term  -phi_msub*w_m*(w_m_ne*(dln_m_ne - beta_m_ne*iad) + w_m_e*(dln_m_e - beta_m_e*iad_e)).
    # NUMERICALLY INERT as committed -- phi_msub = 0, because the channel fails the HYBRID BK band
    # (+0.0625% of the jumper root's level; see the au_pac.mod note at the phi_msub assignment for
    # the measured mechanism). So this is again a pure TEXT change, exactly what (h) exists to
    # notice. (a)/(b) re-verified PASS at the same commit -- the term is not a demand-content
    # coefficient and does not enter either closure sum. The nmk hash is UNCHANGED: import
    # substitution displaces market (tradeable) output only, so dln_Q_nmk_dem was not touched.
    # ⚠ THE TWO "NUMERICALLY INERT" CLAIMS ABOVE WERE TRUE WHEN WRITTEN AND ARE NOW FALSE, marked
    # here rather than edited away, since they are the record of what was measured at the time.
    # Both edges LANDED later on 2026-08-04, once the derived eigenvalue band was replaced by
    # bk_ok + drift_ok (research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/ROOT_DISPLACEMENT_RULING.md §4):
    # the export split is live (m_xres = 0.161535840387) and phi_msub = 1. So the export-correction
    # coefficient and the import-substitution term are both nonzero now, and the hashes those two
    # re-pins recorded are history, not the current model.
    # Previous pins (export-correction driver swap, earlier same day):
    #   dln_Q_nm_dem  61d2dcdd86ac83b68812a7d169c53cf7d829fb28b9b8fea1821eac83ea140a24
    # Previous pins (consumption rent/non-rent split, earlier same day):
    #   dln_Q_nm_dem  4524c8fb0a3ed829491b6fbf2bf34ad5c459420937096358555eee970eeb5ad6
    #   dln_Q_nmk_dem ebb0b180ab5e8779fa38d0f0f54ebbcf2cc0c6b0c8ca7bff7b0c969e9c97a7d4
    # RE-PINNED again 2026-08-04 (Stage G): BOTH accumulators' export-correction driver changed from
    # dln_x_res_cap to dln_x_res_use (au_pac.mod dln_x_res_use block) = dln_x_res_cap +
    # chi_xsup*eta_xm*(q_m_gap - q_m_gap(-1)). NOT numerically inert this time, and that is deliberate
    # -- unlike the three re-pins above, this one accompanies a live behavioural change (chi_xsup = 1
    # makes total exports respond to the mining utilisation gap, so the extra exports must be valued
    # at RESOURCE content instead of capacity-only content). The capacity-only driver was correct for
    # the model it was pinned on, where exports did not respond to mining output at all; it stops
    # being correct the moment they do. (a)/(b) re-verified PASS at the same edit -- (m_xres-m_xnr)
    # and (n_xres-n_xnr) are unchanged, only what they multiply, so neither closure SUM is touched.
    # (j) also re-verified PASS unchanged. Both hashes move: the correction is in both accumulators.
    # Previous pins (Stage F import substitution, earlier same day):
    #   dln_Q_nm_dem  b18db069cf9af1ef946ef8544b9391c87b6d5ed6e7d879cece8297040cbccb21
    #   dln_Q_nmk_dem 5f98341f3c4a77d9d4a671df3dc422b6250c893888685bcbabb2ee3e604a10b4
    # RE-PINNED again 2026-08-04 (Stages H and I, one edit). BOTH accumulators changed twice over:
    #   H: the consumption RENT leg's driver dln_k_dw -> dln_k_dw_use (= dln_k_dw + chi_csup*
    #      d(yhat_dw_gap)), so the rent leg carries the dwellings UTILISATION gap, not only the
    #      dwelling stock. Rent IS dwellings VA by construction, so a dwellings output change must
    #      appear as consumption of housing services and be routed at RENT content.
    #   I: the export leg went TWO-way -> THREE-way (resource / agriculture / other), so m_xnr is
    #      replaced by the derived m_xoth and a w_x_ag_val*(m_xag-m_xoth)*dln_x_ag_use term is added.
    # NOT numerically inert -- both accompany live behavioural changes (chi_csup = 1, chi_xag = 1).
    # (a)/(b) re-verified PASS at the same edit, which is the substantive test and the one that
    # matters here: the three-way split satisfies m_x == w_x_res*m_xres + chi_xag*w_x_ag_val*m_xag +
    # (1-w_x_res-chi_xag*w_x_ag_val)*m_xoth EXACTLY by derivation (m_xoth/n_xoth are residuals, never
    # typed), and data/build_io_bridge.m asserts the same identity sector-by-sector at 1e-10 on the
    # I-O side. (j) also re-verified PASS unchanged.
    # Previous pins (Stage G export-driver swap, earlier same day):
    #   dln_Q_nm_dem  4c8396c36cf5d54066f227461afe25eaab7f235b1886e6c22d15cf524152307a
    #   dln_Q_nmk_dem 3fda3fa98d1ad1c2ae44ec05fa28821319dad7c8520076c8717957635826a153
    # RE-PINNED again 2026-08-04 (Stage J). ONLY dln_Q_nmk_dem moves: it gained
    #   + w_ib*phi_mcapex_nmk*w_ib_m*dln_ib_m
    # -- the non-market mirror of the C4 mining-capex add-back, which was STRUCTURALLY ABSENT (the
    # equation stripped w_ib_m*dln_ib_m out of the ib leg and never put any of it back, so a mining
    # capex dollar generated exactly zero non-market VA). dln_Q_nm_dem's TEXT is unchanged -- Stage J
    # moves phi_mcapex_dom's VALUE, not the equation -- so its hash is deliberately the same.
    # NOT numerically inert: chi_mcapex = 1 is live. (a)/(b) re-verified PASS at the same edit, which
    # is the substantive test, and (b)'s leg list gained the matching term.
    # Previous pins (Stages H and I, earlier same day):
    #   dln_Q_nmk_dem de6f3c059069660f8597a025237f7cbb4e92ce65724841427401d33600e5c89f
    # RE-PINNED 2026-08-04 (PHASE 1, the leg-carve fix): the government-investment leg in both
    # equations changed from w_gi*m_ib / w_gi*n_ib to w_gi*m_gi / w_gi*n_gi. m_ib was the content
    # of ALL GFCF and was being applied to w_ib AND w_gi while w_ih was routed separately at
    # m_ih_io, so the residential and general-government dollars were valued twice. m_ib now
    # carries the BUSINESS-GFCF content (io_bridge m_ibx) and gi has its own m_gi/n_gi
    # (io_bridge m_gi_io/n_gi_io, general government being its own institutional column of the
    # I-O use table). {ibx, ih, gi} partition GFCF exactly. This is a SUBSTANTIVE rewrite, not a
    # cosmetic one -- and checks (a)/(b) PASS at the re-derived s_m = 1.004045 / s_n = 1.270867,
    # which is the test that matters. See au_pac.mod's m_c block and
    # research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md sec 4x.
    # Previous pins (pre-Phase-1):
    #   dln_Q_nm_dem  4c9366dafc65aa9092d29e58de03c614aab82502f9485164c51c54f0d1208eff
    #   dln_Q_nmk_dem 1685081f6e5297d202d003d87f5fe01708a2fd07b2a0cfc7dccde08719ee1f95
    "dln_Q_nm_dem": "ae9f464117dde3201041a36e0d21b52e1782100050bfbf7e1b6e5101c17b6915",
    "dln_Q_nmk_dem": "bc19c5425ebfa20e4acc32a375195f79469c40d06b879077bbd91978c16e04d7",
    # ADDED 2026-08-05, to close the defect class that (a)/(b) structurally cannot see.
    # ln_QN_g is the THIRD equation carrying a per-dollar non-market content coefficient, and it is
    # the only one not covered by a closure sum -- (b) tests dln_Q_nmk_dem, nothing tested this.
    # Phase 1 (0c8943f7) split n_ib into n_ib (business GFCF) and n_gi (general-government GFCF),
    # updated dln_Q_nmk_dem, check (b) here, and gates/check_identities.m nmkclose -- and left
    # ln_QN_g reading n_ib while rewriting its comment to say n_gi. Nothing fired. The result was a
    # live 12% error in the government-investment income netting that feeds c_hat, found only by
    # reading the diff. A text hash on this equation would have caught it the moment the comment and
    # the code diverged, which is the whole idiom of (h). Fixed 2026-08-05; hash pinned post-fix.
    "ln_QN_g": "deed9392376d99567156241dbf2019f88325381f5ace74c6cafe120a92713e2a",
}

# ---- wedge-attribution constants for --explain (SPEC A sec 1.3 / R3). These are the
# builder's own NOMINAL-basis targets, pinned as constants because they live in a CSV, not
# the compiled object -- never used as a pass/fail target, display only.
NOMINAL_W_QN_NM = 0.580455  # data/io_bridge_coefficients.csv:26, w_qn_nm_exag
NOMINAL_W_QN_NMK = 0.188458  # data/io_bridge_coefficients.csv:20, pubserv_share

# ---- check (i) constants (DESIGN_SPEC_v2 W2.1 / A-6). ABSOLUTE tolerances throughout --
# the four partition weights are hand-rounded literals (measured deviation from 1 is
# ~1e-16, floating-point noise, not a relative-scale quantity), so `--tol` (relative,
# shared with (a)/(b)) does not apply here; document the dual semantics at every print site.
CHECK_I_PARTITION_TOL = 1e-9          # abs dev of each of the four partition sums from 1
CHECK_I_WEDGE_BOUND = 0.005           # fixed bound on each cross-basis (w_qn vs w_pq) wedge
                                       # leg (closure-N4; measured today +/-0.0014, cannot
                                       # false-fire at this bound). au_pac.mod:1730 records the
                                       # design intent: w_pq_nm carries ag's price slice.
CHECK_I_WEDGE_EQOPP_TOL = 1e-9        # abs tol on the equal-and-opposite wedge identity

# ---- check (j) overlay equation-drift pins (DESIGN_SPEC_v2 W2.2 / A-6, "fix first, pin
# second"): pinned 2026-08-03 AFTER the main session applied DESIGN_SPEC_v2 edits E1-E4 to
# au_pac.mod, from --print-eq-hashes on the post-edit tree. Pin-time mod_sha1 (git blob):
# 97c796fbd5f2c71402505eb9e8b2c064931eac97 (implementation-time was c730f81a..., pre-edit).
# Comment-only edits do not move these hashes (comments are stripped before hashing --
# verified: E3/E4 left share_* hashes unchanged; only piQ (E1) and share_Qnm_nom (E2) moved).
PENDING_SENTINEL = "PENDING-MAIN-SESSION-EDIT-E1-E4"
OVERLAY_EQ_HASHES = {
    "piQ": "0900c38212e7653be8bb924c1a82565c94843ba706f43a5f2641886fc1acbc77",
    "piQ_dom": "a59ef87b027f637acc8826527cb4baf53c18ebcfaa2caf0f4c214172ec07950c",
    "share_Qm_nom": "6f2406e84c83b0df87f3b0ffd94fd0120c2abaa75306d7ead497244327700bf7",
    "share_Qnm_nom": "83bae76bff18a5b7870340324b9c3ad0790c4d869f648ac7960fb826ec62e59d",
    "share_Qnmk_nom": "29e3407ae21df4b624d2c3dd3df884386a144ecd9a3e58be83b73e6daf1fd445",
    "share_Qdw_nom": "e3f907793533537bda6a5afa741241c20a625332539f6adb2be7a0a6c1898ce5",
    "share_Qag_nom": "20ef986660cc6e71fac28bdc6ae352122c824c92f949bc78658f9c52f5df62c8",
    "share_VA_sum_nom": "0e75e6c7c6536f36ea92ee0dfab5424aeb8907c0016baa80559ec258f5b209e9",
    "share_x_nom": "58c8b1f6ef5a06949bfc228247f0c68173dac5fd56997acf11f778015441283e",
    "share_m_nom": "14251ace260375ac89e581b93505ed09855b9644d1eb9c143783cef63fd15de9",
    "share_c_nom": "4ed2ddd115fa0b2575b4f82688efe01754b7e3055d6fe4d24408cbb6302f6953",
    "share_ib_nom": "0cd3c4eb7f498152d9da4ca8ee6d069d737c5c9cb0a60ae31aaf262c92ac8642",
    "share_ih_nom": "b377d47a964023776837f58bfcf908047588ff6c396b840614a22cc6f8d5f374",
    "share_g_nom": "c9471fa9b458282afad074194b9323500a77dc2789d83229bd5f4d2bcfeff065",
    "share_ig_nom": "5125c83ea0d5ce4733d2060f25f287e9145ffd2e2b7534e4333cf16d9a347c96",
    "share_E_sum_nom": "08ca4a4a689831fbba639d6f04fee1e3b4af185d7423ce886d880c43d18e7385",
}


# REMOVED 2026-08-05: eq_rhs_text(). It read only the FIRST line after the [name=...] tag, so any
# equation with a preamble comment hashed the EMPTY STRING -- silently, turning the guard into a
# no-op. Its own docstring documented the hazard and check (h) used it anyway; the hazard fired the
# moment ln_QN_g was brought under the guard, and --print-eq-hashes would then have handed out the
# empty-string hash for someone to paste in, making the guard vacuously pass. check (h) and
# --print-eq-hashes both use eq_rhs_text_block() now, which strips comments FIRST and only then
# looks for the terminating ';'. Deleted rather than left with a warning, per CLAUDE.md: a
# superseded tool that still runs is a hazard. The two pre-existing (h) pins are bit-identical
# under both extractors (verified 2026-08-05), so no re-pin was needed.

def leg_row(label, formula, factors, product):
    fac = " * ".join(f"{n}={v!r}" for n, v in factors)
    return f"    {label:<14s} {formula:<46s} {fac:<60s} = {product:.12f}"


def check_a(P, tol):
    """S = the dln_Q_nm_dem coefficient a uniform permanent +1 in ALL demand-growth channels picks up.

    ⚠ SCOPE NOTE (2026-08-05 review). "ALL channels" now includes dln_x_res_use, dln_x_ag_use and
    dln_k_dw_use -- the Stage G/H/I/N capacity-and-gap drivers -- because the consumption and export
    legs are written as split-with-derived-residual forms whose average collapses to m_c / m_x only
    when every driver moves together. NO SHOCK PRODUCES THAT CONFIGURATION. Under a pure DEMAND
    movement the routed market VA is strictly LESS than w_qn_nm, by design: that reduction IS Stages
    G/H/I (rent is stock-determined, resource exports are supply-determined, farm exports carry
    agriculture VA), and it is the point of those stages rather than a leak.

    So (a) certifies the BGP/level-shift property -- a permanent uniform expansion injects no
    transient wedge into yhat_nm_dem, which is what keeps the steady state clean -- and it does NOT
    certify that a demand shock routes w_qn_nm of VA. Do not read a PASS here as the latter; the
    shock-by-shock statement is the identity census (diagnostics/sd_gap_irf_decomp_report.txt),
    and its honest headline is FREE%, not WORST%.
    """
    legs = [
        ("w_c*m_c", P["w_c"] * P["m_c"]),
        ("w_ib*m_ib*(1-w_ib_m)", P["w_ib"] * P["m_ib"] * (1 - P["w_ib_m"])),
        ("w_ib*phi_mcapex_dom*w_ib_m", P["w_ib"] * P["phi_mcapex_dom"] * P["w_ib_m"]),
        ("w_ih*m_ih", P["w_ih"] * P["m_ih"]),
        ("w_gc*m_g", P["w_gc"] * P["m_g"]),
        ("w_gi*m_gi", P["w_gi"] * P["m_gi"]),
        ("w_x*m_x", P["w_x"] * P["m_x"]),
    ]
    S = sum(v for _, v in legs)
    target = P["w_qn_nm"]
    rel = abs(S - target) / target
    rows = [leg_row(f"leg {i+1}", name, [], v) for i, (name, v) in enumerate(legs)]
    return {
        "id": "a", "label": "market closure  S = w_qn_nm",
        "ok": rel <= tol, "sum": S, "target": target, "rel": rel, "tol": tol,
        "rows": rows,
    }


def check_b(P, tol):
    legs = [
        ("w_c*n_c", P["w_c"] * P["n_c"]),
        ("w_ib*n_ib*(1-w_ib_m)", P["w_ib"] * P["n_ib"] * (1 - P["w_ib_m"])),
        # STAGE J (2026-08-04): dln_Q_nmk_dem gained the non-market mirror of the mining-capex
        # add-back. It is exactly 0 at chi_mcapex=0, so this leg is inert on the pre-J model and
        # (b) still measures the same sum there. Its ABSENCE was not a transcription slip before
        # Stage J -- the equation genuinely had no such term.
        ("w_ib*phi_mcapex_nmk*w_ib_m", P["w_ib"] * P["phi_mcapex_nmk"] * P["w_ib_m"]),
        ("w_ih*n_ih", P["w_ih"] * P["n_ih"]),
        ("w_gc*w_nm_g", P["w_gc"] * P["w_nm_g"]),
        ("w_gi*n_gi", P["w_gi"] * P["n_gi"]),
        ("w_x*n_x", P["w_x"] * P["n_x"]),
    ]
    S = sum(v for _, v in legs)
    target = P["w_qn_nmk"]
    rel = abs(S - target) / target
    rows = [leg_row(f"leg {i+1}", name, [], v) for i, (name, v) in enumerate(legs)]
    return {
        "id": "b", "label": "non-market mirror  S_nmk = w_qn_nmk",
        "ok": rel <= tol, "sum": S, "target": target, "rel": rel, "tol": tol,
        "rows": rows,
    }


def check_c(P, tol):
    ok = True
    rows = []
    for k in ("c", "ib", "g", "x"):
        o_cst, o_gds, o_svc = P[f"o_cst_{k}"], P[f"o_gds_{k}"], P[f"o_svc_{k}"]
        m_k = P[f"m_{k}"]
        s = o_cst + o_gds + o_svc
        rel = abs(s - m_k) / m_k
        ok = ok and (rel <= tol)
        rows.append(f"    k={k:<3s} o_cst_{k}={o_cst!r} + o_gds_{k}={o_gds!r} + "
                     f"o_svc_{k}={o_svc!r} = {s:.12f}  vs m_{k}={m_k!r}  rel={rel:.2e}")
    return {"id": "c", "label": "division rows  sum_d o_d_k = m_k  (k in c,ib,g,x)",
            "ok": ok, "rows": rows, "tol": tol}


def check_d(P, tol):
    """STAGE J (2026-08-04) REWRITE. This check used to assert the C4 construction itself --
    phi_mcapex_dom < m_ib strictly, and == (1-omega_m_imp)*m_ib. That construction was found to
    DOUBLE-DEDUCT IMPORTS: m_ib is VA content per $ of the capital-goods bundle and already nets
    that bundle's own import content (1-m_ib-n_ib), so the extra (1-omega_m_imp) factor removes the
    same leakage twice. It left a mining-capex dollar with 0.2908 of content routed nowhere against
    0.0596 for every other investment dollar, which was the whole of eps_ib_m's 58% identity error.
    C4's own note flagged the tension (leak_I 0.288660 vs omega_m_imp 0.174) and did not act on it.
    The guard now tests the SWITCHED definition, so it still bites on a mis-typed phi_mcapex_dom
    while no longer enforcing the defect. See au_pac.mod at the phi_mcapex_dom assignment.
    """
    phi, phi_n = P["phi_mcapex_dom"], P["phi_mcapex_nmk"]
    chi, m_ib, n_ib = P["chi_mcapex"], P["m_ib"], P["n_ib"]
    want_d = (1 - chi) * (1 - P["omega_m_imp"]) * m_ib + chi * m_ib
    want_n = chi * n_ib
    rel_d = abs(phi - want_d) / m_ib
    rel_n = abs(phi_n - want_n) / m_ib
    in_range = 0.0 <= chi <= 1.0
    ok = in_range and rel_d <= tol and rel_n <= tol
    rows = [
        f"    chi_mcapex = {chi!r}  (0 = C4 discount, 1 = average capital-goods dollar; in [0,1]: {in_range})",
        f"    phi_mcapex_dom = {phi!r}  vs (1-chi)*(1-omega_m_imp)*m_ib + chi*m_ib = {want_d:.12f}  rel = {rel_d:.2e}",
        f"    phi_mcapex_nmk = {phi_n!r}  vs chi*n_ib = {want_n:.12f}  rel = {rel_n:.2e}",
    ]
    return {"id": "d", "label": "mining-capex routing  phi_mcapex_{dom,nmk} match the chi_mcapex definition",
            "ok": ok, "rows": rows, "tol": tol}


# Stage K: the residential-building / capital-goods-bundle content RATIOS, on the RAW io_bridge
# (nominal basic price) basis so they survive the s_m/s_n closure rescale. Pinned as constants for
# the same reason NOMINAL_W_QN_NM is: they live in data/io_bridge_coefficients.csv (rows
# m_ih_io/n_ih_io against m_ib/n_ib), not in the compiled object.
# PHASE 1 (2026-08-04) re-pin: both numerator and denominator moved. The denominator is now the
# BUSINESS-GFCF row m_ibx/n_ibx (total GFCF ex-residential ex-general-government), because m_ib
# itself was repointed there -- see the au_pac.mod m_c block, defect (2).
# Previous pins: 0.758228/0.670678 and 0.014029/0.013219.
IH_RATIO_M = 0.763880 / 0.622790
IH_RATIO_N = 0.013869 / 0.016901


def check_e(P, tol):
    """STAGE K (2026-08-04) REWRITE. This used to assert m_ih == m_ib and n_ih == n_ib BITWISE --
    the "ABS 5209 GFCF not asset-split" convention. Dwelling investment now carries its own I-O
    content, carved on the PRODUCT axis (IOIG 3001 residential building construction) rather than
    the institutional axis that genuinely is blocked. So the guard becomes a RATIO test: it still
    catches the drift it existed to catch (a re-pin of m_ib that forgets m_ih) without enforcing a
    convention the data has superseded.
    """
    rm = P["m_ih"] / P["m_ib"]
    rn = P["n_ih"] / P["n_ib"]
    ok_m = abs(rm / IH_RATIO_M - 1) <= tol
    ok_n = abs(rn / IH_RATIO_N - 1) <= tol
    rows = [
        f"    m_ih/m_ib = {rm:.12f}  vs io_bridge m_ih_io/m_ib = {IH_RATIO_M:.12f}  "
        f"rel = {abs(rm/IH_RATIO_M-1):.2e}  -> {ok_m}",
        f"    n_ih/n_ib = {rn:.12f}  vs io_bridge n_ih_io/n_ib = {IH_RATIO_N:.12f}  "
        f"rel = {abs(rn/IH_RATIO_N-1):.2e}  -> {ok_n}",
    ]
    return {"id": "e", "label": "GFCF conventions  m_ih/m_ib and n_ih/n_ib match the io_bridge dwelling rows",
            "ok": ok_m and ok_n, "rows": rows, "tol": tol}


def check_f(P, tol):
    s = P["s_div_cst"] + P["s_div_gds"] + P["s_div_svc"]
    rel = abs(s - 1.0)
    rows = [f"    s_div_cst={P['s_div_cst']!r} + s_div_gds={P['s_div_gds']!r} + "
            f"s_div_svc={P['s_div_svc']!r} = {s:.12f}  abs diff={rel:.2e}"]
    return {"id": "f", "label": "s_div partition  sum = 1  [tautology caveat: s_div_svc is residual]",
            "ok": rel <= tol, "rows": rows, "tol": tol}


def check_g(P, tol):
    w_g_decl = P["w_g"]
    w_g_recon = P["w_gc"] + P["w_gi"]
    rel = abs(w_g_decl - w_g_recon)
    coherent = rel <= tol
    bound = P["w_nm_g"] * w_g_decl
    bound_ok = bound <= P["w_qn_nmk"] + tol
    rows = [
        f"    w_g (declared) = {w_g_decl!r}   w_gc+w_gi = {w_g_recon:.12f}   "
        f"abs diff={rel:.2e}  coherent={coherent}",
        f"    w_nm_g*w_g = {P['w_nm_g']!r}*{w_g_decl!r} = {bound:.12f}   "
        f"vs w_qn_nmk={P['w_qn_nmk']!r}  bound_ok={bound_ok}",
    ]
    return {"id": "g", "label": "routing coherence  w_g==w_gc+w_gi, w_nm_g*w_g<=w_qn_nmk",
            "ok": coherent and bound_ok, "rows": rows, "tol": tol}


def check_h():
    """Text-drift guard on the equations that carry per-dollar VA content coefficients.

    ⚠ EXTRACTOR SWAPPED 2026-08-05: eq_rhs_text() -> eq_rhs_text_block(). The old one reads only
    the FIRST line after the tag, so an equation with a comment line between its tag and its body
    hashes the EMPTY STRING -- silently, and the guard then "passes" against a pinned e3b0c442...
    (sha256 of ""). Its own docstring documents that hazard and check (j) already avoided it; check
    (h) did not, and it bit the moment ln_QN_g (which HAS preamble comments) was added. The two
    pre-existing pins are BIT-IDENTICAL under both extractors (verified 2026-08-05: single-line
    equations with no preamble), so this is a pure robustness change and no re-pin was needed.
    The degeneracy guard below now refuses to hash an empty or malformed block at all, so the
    failure mode cannot recur as a silent pass.
    """
    ok = True
    rows = []
    for name, pinned in EQ_HASHES.items():
        rhs = eq_rhs_text_block(name)
        if rhs is None:
            ok = False
            rows.append(f"    {name}: NOT FOUND under [name='{name}'] in {MOD_PATH}")
            continue
        if (not rhs.strip()) or (name not in rhs) or ("=" not in rhs):
            ok = False
            rows.append(f"    {name}: EXTRACTION FAILED (empty/degenerate block) -- refusing to "
                        f"hash it. Got: {rhs!r}")
            continue
        fresh_hash = hashlib.sha256(rhs.encode("utf-8")).hexdigest()
        match = fresh_hash == pinned
        ok = ok and match
        rows.append(f"    {name}: pinned={pinned}")
        rows.append(f"      {'MATCH' if match else 'MISMATCH'}  found={fresh_hash}")
        if not match:
            rows.append(f"      text: {rhs}")
    return {"id": "h",
            "label": "equation-drift guard  SHA-256(dln_Q_nm_dem / dln_Q_nmk_dem / ln_QN_g RHS)",
            "ok": ok, "rows": rows}


def eq_rhs_text_block(name):
    """Equation text for [name='NAME']: starting at the line AFTER the tag line, strip
    '//' comments from each line FIRST, then accumulate stripped text until it contains
    the terminating ';' (a ';' inside a comment must never terminate the scan);
    whitespace-collapse to single spaces. Returns None if the tag is absent.

    Handles multi-line equations and/or comment-preceded equations (piQ has 4 preamble
    comment lines and a 5-line equation body; piQ_dom's single preamble comment line
    contains an embedded ';'). eq_rhs_text() above is NOT reusable here -- see its
    docstring (numerics-N7).
    """
    with open(MOD_PATH, encoding="utf-8") as fh:
        lines = fh.readlines()
    tag = f"name='{name}']"
    tag_idx = None
    for i, line in enumerate(lines):
        if tag in line:
            tag_idx = i
            break
    if tag_idx is None:
        return None
    parts = []
    for line in lines[tag_idx + 1:]:
        stripped = line.split("//", 1)[0]  # strip the comment FIRST
        parts.append(stripped)
        if ";" in stripped:                # then, and only then, look for the terminator
            break
    return " ".join("".join(parts).split())


def check_i(P):
    rows = []
    ok = True

    s_qn = P["w_qn_m"] + P["w_qn_nm"] + P["w_qn_nmk"] + P["w_qn_dw"] + P["w_qn_ag"]
    dev_qn = abs(s_qn - 1.0)
    ok_qn = dev_qn <= CHECK_I_PARTITION_TOL
    ok = ok and ok_qn
    rows.append(f"    1. w_qn_m+w_qn_nm+w_qn_nmk+w_qn_dw+w_qn_ag = {s_qn!r}  "
                f"abs dev={dev_qn:.3e}  tol={CHECK_I_PARTITION_TOL:.1e}  -> {ok_qn}")

    s_pq = P["w_pq_nm"] + P["w_pq_m"] + P["w_pq_nmk"] + P["w_pq_dw"]
    dev_pq = abs(s_pq - 1.0)
    ok_pq = dev_pq <= CHECK_I_PARTITION_TOL
    ok = ok and ok_pq
    rows.append(f"    2. w_pq_nm+w_pq_m+w_pq_nmk+w_pq_dw = {s_pq!r}  "
                f"abs dev={dev_pq:.3e}  tol={CHECK_I_PARTITION_TOL:.1e}  -> {ok_pq}   "
                f"[HARD SS REQUIREMENT (numerics-N8): the LT_P trend cancels in pQ_level "
                f"(au_pac.mod:2184) IFF this sum is 1; model(balanced_growth_test_tol=1e6) "
                f"(au_pac.mod:2134) disables Dynare's own symbolic BGP test, so nothing "
                f"else catches a break -- SS solve would fail hard instead]")

    s_e = P["w_c"] + P["w_ib"] + P["w_ih"] + P["w_gc"] + P["w_gi"] + P["w_x"] - P["w_m"]
    dev_e = abs(s_e - 1.0)
    ok_e = dev_e <= CHECK_I_PARTITION_TOL
    ok = ok and ok_e
    rows.append(f"    3. w_c+w_ib+w_ih+w_gc+w_gi+w_x-w_m = {s_e!r}  "
                f"abs dev={dev_e:.3e}  tol={CHECK_I_PARTITION_TOL:.1e}  -> {ok_e}   "
                f"[two-sided closure exposure, DESIGN_SPEC_v2 S0.3: a repair on the "
                f"expenditure side would keep (a)/(b) green while breaking this]")

    s_m = P["w_m_ne"] + P["w_m_e"]
    dev_m = abs(s_m - 1.0)
    ok_m = dev_m <= CHECK_I_PARTITION_TOL
    ok = ok and ok_m
    rows.append(f"    4. w_m_ne+w_m_e = {s_m!r}  abs dev={dev_m:.3e}  "
                f"tol={CHECK_I_PARTITION_TOL:.1e}  -> {ok_m}")

    wedge_nm = (P["w_qn_nm"] + P["w_qn_ag"]) - P["w_pq_nm"]
    wedge_m = P["w_qn_m"] - P["w_pq_m"]
    wedge_nmk = P["w_qn_nmk"] - P["w_pq_nmk"]
    wedge_dw = P["w_qn_dw"] - P["w_pq_dw"]
    wedge_legs = [
        ("(w_qn_nm+w_qn_ag)-w_pq_nm", wedge_nm),
        ("w_qn_m-w_pq_m", wedge_m),
        ("w_qn_nmk-w_pq_nmk", wedge_nmk),
        ("w_qn_dw-w_pq_dw", wedge_dw),
    ]
    ok_wedges = True
    for label, v in wedge_legs:
        w_ok = abs(v) <= CHECK_I_WEDGE_BOUND
        ok_wedges = ok_wedges and w_ok
        rows.append(f"    5. {label} = {v:+.6f}  bound=+/-{CHECK_I_WEDGE_BOUND:.3f} "
                    f"(fixed constant, NOT --tol)  -> {w_ok}")
    eqopp = wedge_nm + wedge_m
    ok_eqopp = abs(eqopp) <= CHECK_I_WEDGE_EQOPP_TOL
    ok_wedges = ok_wedges and ok_eqopp
    rows.append(f"       equal-and-opposite: [(w_qn_nm+w_qn_ag)-w_pq_nm] + [w_qn_m-w_pq_m] "
                f"= {eqopp:+.3e}  tol={CHECK_I_WEDGE_EQOPP_TOL:.1e}  -> {ok_eqopp}   "
                f"[au_pac.mod:1730: w_pq_nm carries ag's price slice by design -- this "
                f"identity formalises that rule, today only a comment]")
    ok = ok and ok_wedges

    return {"id": "i", "label": "overlay partitions + cross-basis wedges (5 sub-checks, "
                                 "absolute tol)", "ok": ok, "rows": rows}


def check_j():
    ok = True
    rows = []
    pending = [n for n, h in OVERLAY_EQ_HASHES.items() if h == PENDING_SENTINEL]
    if pending:
        ok = False
        rows.append("    FAIL -- hashes pending: apply DESIGN_SPEC_v2 main-session edits "
                     "E1-E4, then run --print-eq-hashes and paste the measured values")
        rows.append(f"    ({len(pending)}/{len(OVERLAY_EQ_HASHES)} equations pending pin "
                    f"-- expected pre-fix state, not a bug)")
    for name, pinned in OVERLAY_EQ_HASHES.items():
        block = eq_rhs_text_block(name)
        degenerate = (block is None) or (not block.strip()) or (name not in block) or ("=" not in block)
        if degenerate:
            ok = False
            if block is None:
                reason = "tag not found"
            elif not block.strip():
                reason = "empty block"
            else:
                reason = "missing equation name or '=' token"
            rows.append(f"    {name}: EXTRACTION FAILED ({reason}) -- refusing to hash a "
                        f"degenerate block")
            continue
        measured = hashlib.sha256(block.encode("utf-8")).hexdigest()
        if pinned == PENDING_SENTINEL:
            rows.append(f"    {name}: PENDING  measured={measured}")
            continue
        match = measured == pinned
        ok = ok and match
        rows.append(f"    {name}: pinned={pinned}")
        rows.append(f"      {'MATCH' if match else 'MISMATCH'}  found={measured}")
        if not match:
            rows.append(f"      text: {block}")
    return {"id": "j", "label": "overlay equation-drift guard  "
                                 "SHA-256(16 overlay-eq RHS blocks, comment-stripped extraction)",
            "ok": ok, "rows": rows}


def print_check(chk, explain):
    status = f"{GREEN}PASS{RST}" if chk["ok"] else f"{RED}FAIL{RST}"
    print(f"  ({chk['id']}) {chk['label']}  ...  {status}")
    if explain or not chk["ok"]:
        for r in chk["rows"]:
            print(r)
        if "sum" in chk:
            print(f"    sum={chk['sum']!r}  target={chk['target']!r}  "
                  f"abs diff={abs(chk['sum']-chk['target']):.3e}  "
                  f"rel diff={chk['rel']:.3e}  tol={chk['tol']:.1e}")
        print()


def print_wedge_attribution(P):
    """--explain only: both-basis residuals + joint residual (SPEC A sec 1.3 / R3 / R9)."""
    S = (P["w_c"] * P["m_c"] + P["w_ib"] * P["m_ib"] * (1 - P["w_ib_m"])
         + P["w_ib"] * P["phi_mcapex_dom"] * P["w_ib_m"] + P["w_ih"] * P["m_ih"]
         + P["w_gc"] * P["m_g"] + P["w_gi"] * P["m_gi"] + P["w_x"] * P["m_x"])
    S_nmk = (P["w_c"] * P["n_c"] + P["w_ib"] * P["n_ib"] * (1 - P["w_ib_m"])
             + P["w_ib"] * P["phi_mcapex_nmk"] * P["w_ib_m"]
             + P["w_ih"] * P["n_ih"] + P["w_gc"] * P["w_nm_g"] + P["w_gi"] * P["n_gi"]
             + P["w_x"] * P["n_x"])
    print("  --- wedge attribution (SPEC A sec 1.3 / R3 / R9; display only, not a pass/fail target) ---")
    print(f"    market : S={S:.12f}  vs chain-volume w_qn_nm={P['w_qn_nm']!r} "
          f"(diff={S-P['w_qn_nm']:+.10f})  vs nominal w_qn_nm_exag={NOMINAL_W_QN_NM!r} "
          f"(diff={S-NOMINAL_W_QN_NM:+.10f})")
    print(f"    nmk    : S_nmk={S_nmk:.12f}  vs chain-volume w_qn_nmk={P['w_qn_nmk']!r} "
          f"(diff={S_nmk-P['w_qn_nmk']:+.10f})  vs nominal pubserv_share={NOMINAL_W_QN_NMK!r} "
          f"(diff={S_nmk-NOMINAL_W_QN_NMK:+.10f})")
    joint_raw = (S + S_nmk) - (P["w_qn_nm"] + P["w_qn_nmk"])
    print(f"    joint residual (S+S_nmk)-(w_qn_nm+w_qn_nmk), computed from the RAW pins "
          f"currently loaded = {joint_raw:+.10f}")
    print("    opposite-signed market/nmk wedges partially cancel here; this does NOT confirm the")
    print("    bridge, it is the boundary-misallocation signal a by-construction PASS would hide (R9).")
    print()


def main(argv=None):
    ap = argparse.ArgumentParser(
        prog="check_weight_closure.py",
        description="Demand-aggregate adding-up closure guard (Check H). "
                    "See research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md.")
    ap.add_argument("--tol", type=float, default=DEFAULT_TOL,
                     help=f"relative tolerance (default {DEFAULT_TOL:.0e})")
    ap.add_argument("--explain", action="store_true",
                     help="print leg tables for every check, even when passing, plus the "
                          "wedge-attribution block")
    ap.add_argument("--allow-stale", action="store_true",
                     help="answer even if model_object.json is stale (discouraged)")
    ap.add_argument("--print-eq-hashes", action="store_true",
                     help="print current SHA-256 of the (h) equation texts and exit "
                          "(for a deliberate re-pin after a legitimate equation edit)")
    args = ap.parse_args(argv)

    if args.print_eq_hashes:
        print("(h) demand-growth identity hashes:")
        for name in EQ_HASHES:
            # MUST use the same extractor as check_h (swapped 2026-08-05). While this printed
            # eq_rhs_text() and check_h consumed it too, they agreed; the moment check_h moved to
            # the block extractor this would have printed the EMPTY-STRING hash for any equation
            # with a preamble comment, and pasting it in would have made the guard vacuously pass.
            rhs = eq_rhs_text_block(name)
            h = hashlib.sha256(rhs.encode("utf-8")).hexdigest() if rhs else None
            print(f"  {name}: {h}")
        print()
        print("(j) overlay equation hashes (pin these into OVERLAY_EQ_HASHES after "
              "DESIGN_SPEC_v2 edits E1-E4 land):")
        for name in OVERLAY_EQ_HASHES:
            block = eq_rhs_text_block(name)
            h = hashlib.sha256(block.encode("utf-8")).hexdigest() if block else None
            print(f"  {name}: {h}")
        return 0

    model = mf.load_model()
    mf.require_fresh(model, allow_stale=args.allow_stale)
    P = {p["name"]: p["value"] for p in model["param"]}

    fresh, live, stamped = mf.freshness(model)
    stamp = model.get("stamp", {})
    print(f"check_weight_closure: model_sha1={stamped}  head={stamp.get('repo_head', '')[:7]}  "
          f"fresh={fresh}  tol={args.tol:.1e}")
    print()

    checks = [
        check_a(P, args.tol), check_b(P, args.tol), check_c(P, args.tol),
        check_d(P, args.tol), check_e(P, args.tol), check_f(P, args.tol),
        check_g(P, args.tol), check_h(), check_i(P), check_j(),
    ]

    for chk in checks:
        print_check(chk, args.explain)

    if args.explain:
        print_wedge_attribution(P)

    n_fail = sum(1 for c in checks if not c["ok"])
    if n_fail:
        print(f"{RED}WEIGHT CLOSURE GUARD: FAIL  ({len(checks)-n_fail}/{len(checks)} pass){RST}")
        print("  Diagnose further: python3 archive/aux/check_weight_closure.py --explain")
        print("  Doctrine: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md")
        return 1
    print(f"{GREEN}WEIGHT CLOSURE GUARD: PASS  ({len(checks)}/{len(checks)} checks){RST}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
