# PREREG P3 — ARM THE SECTOR COHERENCE LEG (written 2026-08-31, BEFORE the post-closure probe run)

<!-- repo-head: 19a136a6 + P1/P2 working-tree edits | follows PREREG_P1_TRENDON_TERMPE.md and PREREG_R2_DEMAND_CLOSURE.md ADDENDUM -->

## THE OBJECT
`bgp_coherence_probe`'s sector-VA leg — |g(POTENTIAL) − g(sector VA)| = |g(AU_YSTAR_L) −
g(AU_Q_NM_DEM_L)|, measured **0.2717 %/q pre-closure** (report 13:31:54; the probe's own
WALL_TOL note says "Arm it when Ruling 2 lands" — this is that hand-off).

## PREDICTIONS
- **P3-A:** with the P2 closure landed, the sector-VA wedge SHRINKS materially (the level
  leg ties demand into potential through capital by construction; the parent prereg's P3
  predicted the same direction for |g(sector VA) − g(sector POTL)|, 0.1032 pre-closure).
  "Materially" pre-registered as: the 0.2717 wedge falls by at least a third.
  **If it does NOT shrink materially, that is a finding about where the closure's capacity
  flows — ATTRIBUTE before touching anything (trap: a ratio is not a contribution); do NOT
  arm a wall around an unattributed number.**
- **P3-B:** the economy pair stays inside its armed 0.05 wall (P2's leg moves investment
  INTO potential, not economy growth off g_y*; BGP2 measured 0.0143).
- **P3-C (the edit, only after P3-A adjudicates):** arm the sector leg at **measured×3**
  headroom (production's wall-setting doctrine, the same 3.5×-class margin the economy pair
  got): add the sector term to the probe's `ok` with its own tolerance, retire the
  "reported, NOT walled" caveat, and update the WALL_TOL note to record the arming with
  this authorization cited. Acceptance (workflow M3): WALLS PASS on BOTH pairs.

## CONTROLS
NC1/NC2 (the probe's own instrument controls) must stay true; the wall must be shown able
to fire — scored against the PRE-closure measurement (0.2717 > armed tolerance ⇒ the wall
would have FAILED the pre-closure model; stated in the report note rather than re-run).

---

# RESULTS (2026-08-31, scored from the R2B2 landed state; evidence in ../R2B2_landed_evidence/)

- **⛔ P3-A MISSED — the pre-registered finding branch taken.** Post-closure sector-VA wedge
  = **0.2714 %/q vs 0.2717 pre-closure** — unchanged to the third decimal (the ≥⅓ shrink
  criterion missed by two orders of magnitude); |sector VA − sector POTL| WIDENED
  0.1032 → 0.1118. ATTRIBUTION (per the trap clause, before touching anything): the closure
  raised investment growth (+0.5891→+0.6213) and sector potential (+0.3932→+0.4063) in
  LOCKSTEP — on the no-shock projection AU_YHAT_NM_DEM is nearly driftless (production's
  gap is driftless by construction, §1.-220), so a level leg on it adds ≈ a constant to
  capex growth and CANNOT see the VA growth wedge. The wedge is carried by the VA
  aggregation's own trend seams (sector VA growing +0.29 vs g_y* +0.556) — BGP3/M8
  territory, not a demand-gap phenomenon.
- **P3-B HELD.** Economy pair 0.0143 → 0.0122, inside its armed 0.05 wall.
- **P3-C NOT EXECUTED.** No wall is armed around an unmoved wedge, and the closure itself
  was killed by the parent prereg's half-life clause (RESULTS-R2B2). The sector leg stays
  reported-not-walled; its WALL_TOL note stands. M3 goes back to the principal together
  with the Ruling-2 redesign (options (b)/(c)/BGP3-re-scope).
