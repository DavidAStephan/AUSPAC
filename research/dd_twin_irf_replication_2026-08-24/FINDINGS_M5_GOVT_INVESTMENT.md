# FINDINGS — M5: WHERE PUBLIC INVESTMENT ACTUALLY SITS, AND A BLOCK REPORT THAT ASSERTED THE OPPOSITE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: 52f909df | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `SCOPING_M5_STEP_B.md` §5 item 1 — *"verify whether public GFCF already sits inside
`AU_IB_NM`/`AU_IB_M` before adding a separate `dln_ig` term"*, the **double-counting** check that
replaced §4's withdrawn `DATA:` blocker. Production READ-ONLY, never run, never written.

---

## §0 THE HEADLINE

⭑⭑⭑ **`dln_ig` IS PORTABLE. THERE IS NO DOUBLE-COUNT.** Measured over **1993Q1–2025Q4 (n = 132)**
against ABS 5206 SA chain-volume GFCF `[stated]`:

| twin object | vs | mean gap ($bn) | sd | corr |
|---|---|---:|---:|---:|
| `AU_IB_M + AU_IB_NM + AU_IH` | ⭑ **Private GFCF** | **+1.64** | 2.36 | **0.9968** |
| ″ | All sectors − GenGov | −5.11 | 2.13 | 0.9981 |
| ″ | ⛔ All sectors GFCF | **−20.21** | 7.98 | 0.9964 |
| `AU_REST_DEM` | ⭑ **Public GFCF** | **+1.28** | 5.47 | 0.7845 |
| ″ | GenGov GFCF | +8.11 | 4.32 | 0.7860 |

⇒ **The twin's investment series ARE private GFCF, and PUBLIC INVESTMENT SITS IN
`AU_REST_DEM`** — the demand remainder is *exactly the right size to hold it*, and the investment
series do **not** contain it.

⛔⛔ **AND `fiscal_block_report.txt` ASSERTED THE OPPOSITE, ON A HARDCODED NUMBER, UNDER A HEADING
PROMISING THE OPPOSITE OF THAT TOO.** This is the finding that matters, and §2 is it in full.

---

## §1 THE TEST, AND WHY IT HAD TO BE A LEVEL TEST

`dln_Q_nm_dem` (`au_pac.mod:3150`) carries `w_gi*m_gi*(dln_ig − g_g)` at weight **+0.027465**.
`SCOPING_M5_STEP_B.md` §4.1 found the series — `abs_5206_vol.csv` col 114, `General government ;
Gross fixed capital formation`, SA / $ Millions / Quarter, 276 obs to 2026Q1 — and identified it
by weight (gen-govt GFCF / GDP = **0.0396** against production's `w_gi = 0.04`).

What remained was whether adding the term would **double-count** something the twin's other
expenditure objects already carry. That is a question about **levels**, not growth rates, and it
is answerable without any model run: compare the twin's constructed aggregates against the ABS
sector partition they were built from. The ABS partition is exact `[stated]` — at 2026Q1,
`Private 136,367 + Public 38,862 = All sectors 175,229`.

### 1.1 ⚠ A STALE COMMENT FOUND ON THE WAY, AND CORRECTED IN PASSING
`build_dbase.m`'s header states the identity as
`AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X − AU_M + AU_REST_DEM`.
**It omits `AU_G`.** The compiled joint model (`consumption_joint.mod:1359`) has it, and evaluating
the header's version leaves a residual of **exactly −`AU_G`** (−159.6 at 2025Q4) `[stated]`. The
identity is fine; **the comment describing it is stale**, and that is what sent the first pass of
this check looking for public investment in the wrong place.

---

## §2 ⛔⛔ THE BLOCK REPORT — THREE DEFECTS IN FIVE LINES

`fiscal.m` printed, and `fiscal_block_report.txt` therefore said:

> *"DEMAND DECOMPOSITION at 2025Q4, **checkable arithmetic rather than an assumption**: …
> remainder after C, IB_M, IB_NM, IH, X-M and G = inventories + statistical discrepancy,
> **measured at −0.16 % of GDP**. ⚠ **PUBLIC INVESTMENT IS NOT SEPARATELY IDENTIFIED** — the
> remainder is **far too small to contain it**, so it **already sits inside one of the investment
> series**."*

1. ⛔⛔ **THE NUMBER WAS A HARDCODED LITERAL IN THE `fprintf`.** `grep` finds `-0.16` only inside
   the format string `[stated: fiscal.m:91, pre-fix]`. Nothing computed it. ⭑ **The sentence
   immediately above it promises "checkable arithmetic rather than an assumption", and it was the
   assumption** — the repo's documented *"hardcoded baselines have silently decoupled from the
   model at least three times"* class, sitting inside the artefact that certifies the block.
2. ⛔ **THE NUMBER IS WRONG.** `AU_REST_DEM` is **+4.25 % of `AU_YER`** at 2025Q4, not −0.16 %.
3. ⛔⛔ **THE INFERENCE IS BACKWARDS**, and that is worse than the number. From *"the remainder is
   far too small"* it concluded public investment *"already sits inside one of the investment
   series"*. §0 measures the reverse on both halves: the remainder is **the right size** (Public
   GFCF gap +1.28 $bn), and the investment series **are private** (gap +1.64 $bn against private,
   −20.21 against all sectors).

⭑ **AND THE CONCLUSION IT SUPPORTED SURVIVES ANYWAY, FOR A DIFFERENT REASON.** The block ships
government **consumption** only. That is still right — but the reason is **scope**, not the
double-counting risk the report cited. **A right answer resting on a wrong argument is exactly
what a `[stated]`/`[inferred]` discipline exists to separate.**

### 2.1 WHAT WAS FIXED
`fiscal.m` now **computes** `rem_share = AU_REST_DEM/AU_YER` and prints it **with its date**, with
the measurement above and the corrected inference written into both the code and the report.
⭑ Per CLAUDE.md — *"a superseded tool that still runs is a hazard; one that checks itself against
the authoritative artefact is not"* — the fix is to make the line **self-computing**, not to
correct the constant. Measured on the regenerated report: **`+4.2544 % of GDP at 2025Q4`**,
matching §0's independent 4.25 %.

### 2.2 ⚠⚠ AND MY FIRST FIX PRINTED `NaN` — CAUGHT BY RUNNING IT, AND THE FAILURE IS THE POINT
Version one evaluated at `rangeOLS(end)`, which for this block is **2026Q1** — but `AU_REST_DEM`
inherits `AU_IB_M`'s **2025Q4** end, so it returned **`NaN`**, and the regenerated report said
`= NaN % of GDP`. ⭑⭑⭑ **That is the whole indictment of the line it replaced, delivered by
accident: the hardcoded `−0.16 %` "worked" for months precisely BECAUSE IT NEVER TOUCHED THE DATA.**
A number that cannot go NaN is a number that is not being computed. Fixed to take the last
**finite** observation and **print its date**, so the quarter is checkable rather than assumed to
be the block's own range end.
⚠ Same class as Check F's rounding defect at M4 STEP C — *a guard (or a report) caught by running
it, not by reading it.*

### 2.3 THE CHANGE IS A MEASURED NO-OP ON THE MODEL
`diff_legs.py` against the pre-change image: **"no leg changed — verdict, peak quarter or value.
IDENTICAL."** Battery byte-identical (`endo 162 (aux 55) | exo 60 | param 444 | mod_sha1
f291f1c96d92`, `PILOT GATE: ALL PASS`, tier-1 14 / tier-2 65 / tier-3 81 of 83 / UNATTRIBUTED 26,
phase 25/25). **Zero aborts on all seven logs of both runs.** Guards end `B/S/V/C/L/R/T/F` PASS,
`U`/`W`/`X`(2)/`Y`(1)/`Z` FAIL — all pre-existing.

---

## §3 ⚖ WHAT THIS UNBLOCKS, AND WHAT IT DOES NOT

✅ **`dln_ig` may be added to `dln_Q_nm_dem` without double-counting `AU_IB_M`/`AU_IB_NM`/`AU_IH`.**
The twin's other expenditure terms are private investment, household consumption (`AU_HH_COR`,
0.513 of GDP), government **consumption** (`AU_G`, 0.230), exports and imports — **none carries
public investment.**

⚠ **BUT `AU_REST_DEM` DOES, AND THAT IS A SEPARATE, LATER PROBLEM.** `dln_Q_nm_dem` is its own
object and does not touch `AU_YER`'s identity, so nothing double-counts **today**. The moment
anything makes `AU_REST_DEM` behavioural — or a fiscal block ships public investment as a
component — public GFCF would be in the identity **twice**. **Recorded now, while it is free.**

⛔ **It does NOT make STEP B buildable on its own.** `SCOPING_M5_STEP_B.md` §0.1 stands: `chi_csup
= 1` makes `ln_Q_nm_dem` read `yhat_dw_gap`, so **B and C are one simultaneous block**. This closes
one of the three gates; the `iad_e` residue (1.1 %, §3.3) and the joint B+C pre-registration remain.

## §4 WHAT THIS DOCUMENT DOES **NOT** CLAIM
1. ⛔ **It does not claim `AU_REST_DEM` IS public GFCF.** It is public GFCF **plus** inventories
   and the statistical discrepancy — which is why its correlation is 0.78, not 0.99, and why the
   gap's sd (5.47) is four times the mean gap.
2. ⛔ **It does not claim the twin's investment series are exactly private GFCF** — the +1.64 $bn
   mean gap is real and unexplained here; `All sectors − GenGov` fits the *variance* slightly
   better (sd 2.13 vs 2.36). What is decisive is the **20 $bn** gap against all sectors, not the
   choice between the two closer candidates.
3. ⛔ **It does not re-run or re-pin anything.** `fiscal.m`'s change is report text plus one
   computed scalar; no model, no data, no ratchet.
4. ⛔ It does not build `dln_ig`, which belongs to the joint B+C step.

## §5 NON-NEGOTIABLES OBSERVED
Production **READ-ONLY, never run, never written**. **No re-estimation.** No ratchet re-pinned.
Claims marked `[stated]` / `[inferred]`. **A defect found in an existing artefact is reported as
prominently as the result, and the conclusion that survives it is separated from the argument that
did not.**
