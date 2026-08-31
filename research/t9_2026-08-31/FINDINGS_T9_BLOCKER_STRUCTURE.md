# T9 — WHAT THE REMAINING PORT ACTUALLY COSTS: THE BLOCKER STRUCTURE, MEASURED

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 324 (aux 65) | exo 112 | param 680 | mod_sha1 3db420df5733 | COVERAGE 128/377.
     Report-only stage: NO model change, NO battery. Measured off the committed
     dd_twin/aux/coverage_inventory.csv at 9938416c. -->

## §0 WHY THIS EXISTS

Two porting tranches landed tonight (§1.-238, §1.-239) and both were scoped by hand, one
candidate at a time. That works and it does not scale: after two tranches the one-hop
candidate list is nearly empty, and the honest question is no longer *"which row next"* but
**"what is actually holding up the other 132, and what would paying each blocker buy?"**
This memo answers that with a number per family instead of an adjective.

⚠ **REACHABLE IS NOT PORTABLE, and the counting below is an UPPER BOUND.** A reachable row
still needs its parameters, a home block that can declare its reads, and to survive the
block's own guards. **This session has a worked counter-example**: `dln_k_nm` is in the
"reachable with nothing new" set and was **refused** by `supply.m`'s CONTROL L2-C1. Read
every number here as *"the reference graph permits at most this"*.

## §1 THE MEASUREMENT

Transitive closure over the production reference graph: an `UNADJUDICATED` row becomes
reachable once every read that is itself an equation is available, iterated to a fixed point.
`MINT` rows count as available (they exist in the belief namespace). `SUBST` does **not**
count — a substituted input changes the object, which is the whole reason the relation exists.

```
UNADJUDICATED today: 132        COVERAGE 128/377 (34.0 %)

  A  nothing new                             11 rows  ->  ceiling 139/377 = 36.9 %
  B  + the VA-deflator / price-index family  43 rows  ->          171/377 = 45.4 %
  C  + the Tier-C quasi-industry family      27 rows  ->          155/377 = 41.1 %
  D  + BOTH families                         70 rows  ->          198/377 = 52.5 %

  E  UNREACHABLE even with both:             62 rows  =  47 % of everything left
```

- **family B** = `pQ_level`, `pQ_level_nm`, `pQ_level_nm_cyc`, `p_Qg_level`, `piQ`,
  `piQ_dom`, `pi_m`, `pi_m_e`, `pi_m_ne` — the VA deflator and the price-index chain. Its
  head, `pQ_level`, is the **single biggest blocker in the model: it holds up 16 rows on its
  own**, and `pQ_level_nm` another 14. This is the **earned `DATA:` blocker** (the twin's
  panel has never carried a non-mining VA deflator) wearing its true size.
- **family C** = `ln_Q`, the four `ln_QN_*` sector VA levels, `ln_QN_nm_cyc`, the
  `dln_y_star_*` sector potentials, `ln_N_*`, `ln_QN_recon` — **G12's Tier-C quasi-industry
  rewrite**, which §1.-186 ruled out of scope and which production's own `:2497` comment
  calls *"NOT IRF-neutral"*. `ln_Q` alone blocks 15 rows.

## §2 THE THREE THINGS THIS CHANGES

1. ⭐ **The driver's "COVERAGE ceiling ≈ 49 % without the NM deflator" is in the right
   neighbourhood and was never decomposed.** The measurement replaces it with three numbers:
   **36.9 %** as things stand, **41.1 %** if only Tier C were paid, **45.4 %** if only the VA
   deflator were, **52.5 %** for both. The claim can now be re-derived rather than quoted.
2. ⛔ **Almost half of what is left — 62 rows, 47 % — is reachable by NEITHER named family**,
   so paying both of the blockers the project already knows about does **not** get the port
   past ~53 %. **Those 62 are decomposed in §2A below**: the closure was run once more from
   set D rather than left as a recommendation, and it names two further families and, with
   them, the single pattern behind all of it.
3. ⭐ **The one-hop frontier is exhausted, and that is why tonight's tranches got smaller.**
   Set A has **11** rows and **nine of them already carry a verdict** (below). Continuing to
   scope one row at a time will now produce one- and two-row tranches for a twenty-minute
   battery each. **The next tranche has to be a CASCADE — build a blocker, collect its
   dependants — and §3 pre-scopes the cheapest one.**


## §2A THE 62, DECOMPOSED — AND THE ONE PATTERN BEHIND THE WHOLE REMAINING PORT

Running the same closure from set D, the 62 unreachable rows are held up by two further
families, not one:

| family | head blockers | rows held | what it is |
|---|---|---|---|
| **F3a — the trend-growth SUBSTITUTIONS** | `dln_lambdaN` (8), `dln_emprate` (7) | ~15 | Both are adjudicated **SUBST**: the twin has a counterpart (`AU_PROD_TR`, `AU_NSTAR_L`) and it is a **different object**. Not a data blocker — a substitution debt |
| **F3b — the FX and commodity price-LEVEL chain** | `e_level` (5), `pcm_aud_level` (5), `p_oil_aud_level` (3), `p_X_level` (3), `p_Qm_level` (3) | ~16 | Headed by `e_level` (`:2627`), the **nominal exchange-rate LEVEL**. The twin carries `AU_S_GAP`, a gap |
| (the external-balance cluster) | `inc_out_gap`, `tb_gap`, `m_e_gap` | ~5 | `AU_TB_GAP` / `AU_INC_OUT_GAP` / `AU_NFA_GDP` are simply absent from the twin |

By section, the 62 are: **34** in the nominal P·Q overlay, **11** in the non-mining-market
PAC clones, **9** in the non-farm measures, **8** in the three quasi-industry sections.

⭐⭐ **AND HERE IS THE FINDING THE WHOLE MEMO WAS FOR.** Line up every head blocker named
anywhere above — `pQ_level`, `pQ_level_nm`, `ln_Q`, `ln_QN`, `e_level`, `dln_lambdaN`,
`dln_emprate`, `p_IH_level`, `i_10y` — and **they are one class**: in every single case the
twin carries a **GAP where production carries a LEVEL**, or a **substitute where production
carries the exact object**. `AU_PQ` is a CPI for a VA deflator; `AU_S_GAP` is a gap for
`e_level`; `AU_PROD_TR` and `AU_NSTAR_L` are substitutes for two trend growth rates;
`AU_I10Y_GAP` is a gap for the long-rate level, and that one is already a **closed ruling**
(R-B3 §1.-89).

⇒ **The remaining port is not 132 scattered rows. It is about EIGHT missing or substituted
objects, and everything else is downstream of them.** That reframes what "finish the port"
costs, and it is the number G10 has been missing: the question is not *"port 132 equations"*
but *"build these eight objects, or rule that the twin will not"*. ⚠ Three of the eight are
already ruled or earned — the NM deflator's `DATA:` blocker, Tier C's out-of-scope ruling,
and `i_10y`'s closed R-B3 ruling — so the genuinely open set is **five**.

## §3 SET A, ROW BY ROW, WITH TONIGHT'S VERDICTS

| row | line | liveness | verdict |
|---|---|---|---|
| `p_Qg_level` | 2117 | LIVE | ⭐ **cascade row 3** (§4) |
| `dln_k_nm` | 2423 | LIVE | ⛔ **REFUSED by `supply.m` L2-C1** — `AU_DLN_KAGG` must stay unwired; STAGE 8b must CHOOSE between it and `AU_KB_NM` (§1.-239) |
| `pi_w_m` | 2449 | LIVE | scoped, NOT taken — 2 new parameters, a LIVE satellite on a PARTIAL wage host |
| `pi_w_nmk` | 2452 | LIVE | ⭐ **cascade row 1** (§4) |
| `ln_K_nm` | 2466 | LIVE | BLOCKED downstream of `dln_k_nm` |
| `i_LB_firms` | 2854 | LIVE | ⛔ BLOCKED on the **closed** `i_10y`-LEVEL ruling (R-B3 §1.-89), weight `1−omega_lb` = 0.4812 |
| `i_BBB` | 2857 | LIVE | ⛔ same ruling, weight `1−omega_bbb` = 0.9000 |
| `wacc` | 2860 | LIVE | BLOCKED downstream of both rates |
| `ln_IHN` | 2919 | REPORTING-ONLY | ⛔ BLOCKED — `p_IH_level` has no twin counterpart (no `pi_ih`) |
| `ln_GN` | 2921 | REPORTING-ONLY | ⭐ **cascade row 4** (§4) |
| `pi_g` | 3107 | LIVE | ⭐ **cascade row 2** (§4) |

## §4 THE PRE-SCOPED NEXT TRANCHE — THE GOVERNMENT-DEFLATOR CASCADE

Four of set A's eleven form one chain, and it is the cheapest cascade available. **It is
scoped here and deliberately NOT executed tonight** — see §5.

```
pi_w_nmk (:2452)  ->  pi_g (:3107)  ->  p_Qg_level (:2117)  ->  ln_GN (:2921)
```

**What each row needs, all of it verified by reading, not assumed:**

| row | twin form | new parameters | new residual |
|---|---|---|---|
| `pi_w_nmk` | `AU_PI_W_NMK = au_rho_wnmk*AU_PI_W_NMK(-1) + (1−au_rho_wnmk)*100*diff(log(AU_W)) + res_AU_PI_W_NMK` | `au_rho_wnmk` = 0.1957 | yes |
| `pi_g` | `AU_PI_G = au_alpha_pg*(AU_PI_W_NMK − au_prod_pub) + (1−au_rho_pg−au_alpha_pg)*AU_PIBAR + au_rho_pg*AU_PI_G(-1) + res_AU_PI_G` | `au_alpha_pg` = 0.54, `au_rho_pg` = **0**, `au_prod_pub` = **0** | yes |
| `p_Qg_level` | `AU_P_QG_L = AU_P_QG_L(-1) + (AU_PI_G − AU_PIBAR) + au_piss_au` | none (`au_piss_au` exists) | no |
| `ln_GN` | `AU_GN_L = log(AU_G) + AU_P_QG_L/100` | none | no |

⛔⛔ **THE ×100 IS THE TRAP AND IT IS NAMED HERE SO THE NEXT SESSION DOES NOT MEET IT COLD.**
Production's `pi_w` is **PERCENT** (%/q). The twin has **no variable holding `pi_w`** — its
`AU_W` is the wage **LEVEL**, and `wages.mod:49` says in its own words that
*"this LHS is `diff(log(AU_W))`, i.e. `pi_w/100`"*. So the first cascade row needs a
**visible ×100**, and `ln_GN`'s deflator term needs the usual **/100** the other way. Two
bridges in opposite directions in one four-row chain is exactly trap 40's habitat, and the
tranche should carry a structural regex control for both, on the `check_twin_irf`/E-C4
pattern that tranche 2's T9B-C3 used (and that was proved able to fire).

⚠ **Two of the four new parameters are ZERO in production** (`rho_pg`, `prod_pub`). Write
them OUT rather than folding them away — trap 11's rule, and the same reason the tilts keep
their zero-weighted `au_theta_dem` leg: the equation then keeps production's shape and a
later move of either constant is visible instead of silent.

**What it buys:** the four rows themselves (COVERAGE 128 → 132), plus `p_Qg_level` leaves
the blocker list, which unblocks `share_g_nom` and `share_ig_nom` and removes one of the
nine members of family B. **What it costs:** `exo 112 → 114` and four parameters.

## §5 ⭐ SUPERSEDED THE SAME NIGHT — THE CASCADE WAS EXECUTED AFTER ALL (§1.-241)

⚠ **This section's deferral was reversed within hours of being written, and the original
reasoning is kept below rather than deleted.** The revision and its three reasons are in
`PREREG_T13_GOVT_DEFLATOR_CASCADE.md` §0; in short: the deferral was mine and not the
principal's, no §A fence covers the row, and there was no night's delay to be had — the
instruction was to keep going. **T13 LANDED**: four rows, `COVERAGE 128 → 132/377 = 35.0 %`,
`diff_legs` 136 legs IDENTICAL with two new exogenous shocks in the model, three guards fired
after the battery and all three were adjudicated with reasons. ⭐ **`p_Qg_level` has left the
blocker list**, so family B below is now EIGHT members, not nine — and the ceilings in §1 are
unchanged, which is the first test §1's closure arithmetic has passed across a landing.

**The original reasoning, kept as written:**

## §5 (as written) WHY THE CASCADE WAS NOT EXECUTED TONIGHT, STATED PLAINLY

It is not a reporting port. `pi_w_nmk` and `pi_g` are **LIVE** in production, they sit on top
of a wage host the pin adjudicates **PARTIAL**, they add two exogenous residuals, and the
chain crosses three blocks (wages → prices → fiscal). The §A delegation licenses
implementing recommendations without review; it does not make a live three-block chain on a
partial host the same kind of object as four reporting identities, and the difference is
worth one night's delay. ⭐ **The scoping above is the deliverable** — the next session
starts from a verified form, a verified parameter list and the named ×100 trap, not from a
blank page.

## §6 THE RECOMMENDATION FOR THE PRINCIPAL

1. ⭐ **Decide the port's target against §2A's eight objects, not against a row count.**
   G10 asked what *done* means and is still open; this memo is the first artefact that can
   price the answer. Three of the eight are already ruled or earned, so the open question is
   **five objects** — chiefly the non-mining VA deflator, the nominal exchange-rate LEVEL,
   and the two trend-growth substitutions. Each is a decision the principal can take on its
   own merits; none of them is "keep porting".
2. **52.5 % is the ceiling of everything currently on the roadmap**, and it is reached only
   if BOTH already-named blockers are paid. That is worth knowing before any further
   one-row tranche is spent.
3. **The cascade in §4 is the next tranche whichever way that goes** — it is cheap, scoped,
   and independent of every blocker family above.
