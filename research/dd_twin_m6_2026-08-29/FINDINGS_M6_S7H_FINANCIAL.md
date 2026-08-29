# FINDINGS — M6 STAGE 7 STEP H: FOUR FINANCIAL ROWS. COVERAGE 91 → 94, AND A CONTROL TURNED AN "INERT" ABORT INTO A STRUCTURAL FINDING.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6928a6c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Successor to STEP F (§1.-199). Production READ-ONLY. **Nothing committed.**
⭑ Scoped from the one-hop closure re-measured at the end of STEP F — **the track that does NOT
need the G22 ruling**, taken because STEP G is an architecture step.

---

## §1 RESULT

| measure | before | after |
|---|---|---|
| Check C COVERAGE | 91/377 = 24.1 % | **94/377 = 24.9 %** |
| `PARTIAL` / `UNADJUDICATED` | 55 / 199 | **56 / 195** |
| twin dims | 271 / 98 | **275 / 100** |
| ported values | — | **12 at worst \|diff\| `0.000e+00`** |

| Check B MEAN(LIVE) | 100.0 / 99.9 / 33-33 / 0 | **identical** |
| `TOTALGAP` / `INSIDE` | 100 / 11 | **100 / 11 — unchanged** |
| ⭐ the 136 IRF legs | — | ⭐ **IDENTICAL — verdict, peak quarter AND value** |
| `pilot_gate` | ALL PASS | **ALL PASS** |
| guards | baseline + `X` 1 OPEN | ⭐ **identical** |

⭐ **REPRODUCIBILITY (rule 9) — SEALED, to the same standard as STEPS E and F.** Two full
batteries on the final model (`S7H4`, `S7H5`). All **136 legs IDENTICAL** run-to-run in verdict,
peak quarter AND value — and identical again against the pre-STEP-H baseline. ⭐ **The two runs'
whole token blocks differ in EXACTLY ONE LINE — the tag name.** Same dims `275/100/632`, same
`mod_sha1 400c7573e58a`, `PILOT GATE: ALL PASS` both. ⭑ **Rule 2 was checked against the RUN'S
START TIME** (`10:45:14`) rather than merely "newer than some file": the legs were written at
`11:01:19`. After §6's near-miss, that is the standard this step held itself to.

⭐ **TOKEN BLOCK IDENTICAL TO `S7F8` — not one report line differs.** `mod_sha1`
`915c8ee5f923` → `400c7573e58a`, dims 271/98/621 → **275/100/632**.

Rows: `tp` (`:2819`), `lev_nfc_gap` (`:2842`), `i_COE` (`:2851`), `nfa_bar` (`:2941`) — three
`PORT`, one `PARTIAL`. All in `financial`, a block already edited twice this session.

⭐ **`i_COE` is reachable ONLY because STEP F ported `s_COE`** — that was its single missing read.
⛔ It does **not** unblock `wacc`: `i_LB_firms` and `i_BBB` still need `s_LB_firms`/`s_BBB`, so the
corporate chain's blocker is now three objects rather than four. And `i_COE` is `PARTIAL`
**permanently** — `(1 − omega_coe) = 0.85` of its anchor is the `i_10y` LEVEL, the closed R-B3
ruling.

---

## §2 ⭐⭐⭐ THE STEP'S FINDING: A CONTROL ABORTED THE BLOCK, AND THE RIGHT FIX WAS TO **INVERT** IT

I gave all four rows the same control — *must FAIL if inert* — and `AU_TP_GAP` came back
`std = 0.000e+00`, aborting the block. ⛔ **The fix was not to relax the threshold.** Production's
`tp` has exactly two drivers besides its own lag, and **in the twin both are dead on history**:

| driver | why it is dead |
|---|---|
| `beta1_tp * yhat_au(-1)` | **`beta1_tp = 0`** — Check J's **founding case**, named in CLAUDE.md's closed list as *"never estimated, shipped inert"*. Verified against the compiled model, still zero. |
| `beta2_tp * ustp_gap` | **`AU_USTP_GAP` is identically zero on history** — its own coverage pin says so, and **literally names `tp` as its reader**. |

⇒ ⭐ **`tp` inherits the `AU_USTP_GAP`/`pibar_us` status exactly: a channel ONLY A SHOCK CAN OPEN,
which must still be VISIBLE.** Its history is legitimately zero, and the assertion now runs in the
**opposite direction** — `AU_TP_GAP` must be **< 1e-12**, with a message naming which upstream zero
would have had to change for it not to be.

⭑ **trap 21's distinction is what makes this defensible rather than a relaxed test:** the zero is
**derived from two independently adjudicated zeros upstream**, whereas a zero on `AU_I_COE_GAP` or
`AU_NFA_BAR` would mean a mis-wired state — and those three keep their `> 0` controls
(`AU_LEV_NFC_GAP` 2.03e-02, `AU_I_COE_GAP` 4.98e-01, `AU_NFA_BAR` > 0).

⚠ **This is the second time in two steps that a control of mine aborted a block and was right to.**
STEP F's C3 fired twice on its own defects; here the control was correct and my *classification*
was wrong. **Both are the same lesson from the other side: run the control before believing the
port.**

---

## §3 THE `au_pcom_norm` CLASS, FOR THE THIRD TIME

`nfa_bar` reads `pcom_bar`. Production's has **SS = 0** (`:2374`/`:3769`); the twin's
`AU_PCOM_BAR` is a **raw log level** — `build_dbase.m:868` sets `AU_PCOM_BAR = AU_PCOM_L`
(*"bar = level, gap zero"*), so it carries `AU_PCOM_L`'s non-zero mean of ~3.985. Reading it
directly injects a constant of order `100 × 3.98` into the NFA trend.
⇒ **×100** for the class **and** the `au_pcom_norm` declared normalisation for the level, exactly
as STEP E's `rev_res_gap`. ⭑ `financial.m` computes it from the **same series** as `fiscal.m`, so
the two blocks cannot silently diverge.

---

## §4 ⛔ TWO ROWS DROPPED FROM SCOPE ON A MEASUREMENT — recorded so they are not re-offered

`dln_lambdaN` (`:2673`) and `ln_lambdaN_LR` (`:2667`) look like cheap one-hop ports. **They are
not `PORT` material.** The twin's `AU_PROD_TR` is `AU_YSTAR_L − AU_NSTAR_L` — **measured trend
labour productivity** — where production's `ln_lambdaN` is **labour-augmenting technical
progress**. The mismatch is already measured (M6 STAGE 3 §9) and already recorded: the `rw_gap`
coverage pin adjudicates `AU_RW_L` **SUBST** partly *because* `dln_prod` is substituted by
`diff(AU_PROD_TR)`. ⇒ porting them would add **SUBST**, not COVERAGE, and would re-litigate a
settled substitution. **Left unadjudicated deliberately.**

---

## §5 SINKS AGAIN — trap 25 applied before building

All four names were new twin-side and **nothing reads them**: `nfa_bar`'s only production reader is
`s_gap`'s `alpha_s_nfa` leg (**not ported**, S-3), and `lev_nfc_gap`/`i_COE` feed the corporate
credit chain (closed ruling). ⇒ **`TOTALGAP` cannot move at STEP H either**, and the 136 legs
should be bit-identical — the third consecutive step for which that is the prediction.


---

## §6 ⛔⛔⛔ THE MOST TRANSFERABLE FINDING: A BLOCK CHECK PASSED ON A **WARM** DBASE WHILE THE PILOT DIED ON A **COLD** ONE

My STEP H code read `dbase.AU_I_AU` but sat **above** the STEP A rate-chain block that *creates* it,
inside the same file. **`run_block_check.sh financial` PASSED** — because it loads
`dbase_updated.mat` from the **previous** run (run-rule 5), which already held `AU_I_AU` from an
earlier pilot. The full battery then died at PILOT step 4b with
`dseries::subsref: Unknown public method`, taking `PILOT` / `PHASE ATTRIBUTION` / `EQUIVALENCE`
down with it and leaving `export_twin_model_object: UNREGENERATED`.

⭐⭐ **This is exactly the warm-vs-cold hazard that makes option (D) unacceptable for STEP G's
build-order cycle** (§1.-199 §8) — *a thing that works on your machine because the artefact is
already there* — and it arrived unprompted, in a different guise, one step later. The `.mod` now
carries the ordering constraint as a comment so it cannot be moved back.

### ⛔⛔ AND I NEARLY REPORTED THE ABORTED RUN AS A PASS

`diff_legs.py` returned *"no leg changed — IDENTICAL"* and `pilot_gate_report.txt` still read
`ALL PASS`. **Both came from artefacts the aborted run never rewrote** — `equivalence_legs.csv`
still carried the previous run's mtime. ⭐ **Run-rule 2 is the only reason this was caught**
(*"a diff against a stale artefact ALWAYS passes — check the after-image's mtime is newer"*).
After the fix and a fresh tag, the legs were rewritten at `10:40:10` against a run that started
`10:26:48`, and the result above is that verified one.
