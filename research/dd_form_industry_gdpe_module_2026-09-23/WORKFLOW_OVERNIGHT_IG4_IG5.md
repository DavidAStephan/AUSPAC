# WORKFLOW — overnight 2026-09-23/24: IG4 landed, then IG5-0, dwelling (b), IG5 (register §1.-551 onward)
<!-- the principal's instruction (2026-09-23, after reading §1.-550): "1. yes do a full run, 2) yes, 3) market host, for the rest implement as
     you recommend. im off to sleep, finish everything without review and run the full battery when you need". -->

**Written for:** this session and any session that resumes it after a context compaction.

## Rulings taken from that instruction (principal's words, 2026-09-23)
- **IG4:** its landing battery L121A is run; IG4 is COMMITTED after it lands ("yes do a full run" answers "run L121A and commit IG4?").
- **Cadence:** "just the small one" STANDS for later rows (Tier 0 + the mini), with the full battery "when you need" — i.e. at landings.
- **IG5 host:** MARKET employment is the PAC host (D1 (A)).
- **The rest as recommended in ROW_IG5_SPEC.md / DWELLING_SUPPLY_SHOCK_REVIEW.md:** measure both target objects then take the market gap
  unless the measurement says otherwise (D2); IG5-D data first (D3, may fold into the IG5 build); the u-gap exact (D4); the short-run legs to
  the market host (D5); the monetary cell judged on D2′ with disclosure, not the band (D6); IG5-0 (employment launch) as its own row first;
  dwelling option (b) as a small row after IG4.
- **Commits:** only IG4 was asked for. Later rows are left UNCOMMITTED, each with a pre-build snapshot of `dd_twin/` in the scratchpad.

## Order
1. L121A → adjudicate IG4 → hand acts → commit IG4 (with §1.-548…-551 records).
2. **IG5-0** — the employment host's launch. Tier 0 first: decompose the no-shock target path (O, the Y-gap leg, the real-wage leg); F2's
   refined cause is that `AU_N_HAT`'s HISTORY is the belief law (no live legs) while the projection runs the live legs, and `AU_RW_L` is
   +6.0 % at launch (2025Q4), so the CES leg pulls the target down ~2 %. Candidate: employment in `RB` with a DECAYING add-factor
   (decay READ, not typed) so NADD keeps the terminal. Spec → build → mini → (battery).
3. **Dwelling (b)** — `ROW_IGDW_SPEC.md`: rent term for the dwelling gap's residual component in GDP(E) and TLS. Spec → build → mini.
4. **IG5** — IG5-D data (ABS Labour Account shares; trends in the leaves' history), market host, exact u-gap, target object measured,
   re-estimation of speeds on market data. Spec → T0-b → build → mini → class table → full battery.

## Stop rules (autonomous)
Any wall failure or D0/D3 kill that is not covered by a ruling ⇒ REVERT that row from its snapshot, record it, continue with the next
independent row. Never widen a tolerance. Never commit anything but IG4.

## Outcome (2026-09-24 00:20)
1. IG4 LANDED on L121A and COMMITTED (feeaf97c), §1.-551.
2. IG5-0 WITHDRAWN on its own Tier 0 (the rise is the real-wage leg + a demand dip, not a missing rebase), §1.-553.
3. IGDW LANDED on L123A, §1.-552; uncommitted.
4. IG5 BUILT and REVERTED on L122A (D0: two NEW MCE MOVING rows, the Phase-N2 slow mode), §1.-553; the patch is archived for re-landing
   if the principal pins those rows OPEN.
