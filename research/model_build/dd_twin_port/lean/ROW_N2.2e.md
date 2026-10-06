# ROW N2.2e — DECOUPLE THE REFERENCE'S HORIZON FROM THE SCORING HORIZON. PRE-REGISTRATION.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin at the reverted L106A state (8a0a94e621fc). -->

<!-- Follows §1.-479 (the defect) and §1.-480 (its confirmation by the two-horizon test).
     Written BEFORE any code change. -->

## 1. ⛔ A FALSE COMMENT AT THE HEART OF THE DEVICE

`pf_uref_twin.m:3-5` states the device's justification:

> *"With the drive on, the PV term is identically zero along this path, so it is an **exact solution of the
> drive-ON model as well**: the no-shock solve reproduces it"*

**The no-shock solve does NOT reproduce it** — §1.-479/§1.-480 measured the two paths diverging to **−0.2377 pp**
at the terminal, and confirmed the divergence is indexed to the terminal. The comment is a **falsifiable claim
about the model that is false**, and it is exactly the class CLAUDE.md's Check E doctrine exists for.

⭐ **And the reason is visible in the code.** The reference switches off **two** channels
(`pf_uref_twin.m:22,24`): `au_pvu_live = 0` **and** `au_nlive = 0` (ROW 10.2m's live employment drive). The
"identically zero along this path" argument covers **only the first**. With `au_nlive` also off, the reference is
a **genuinely different model**, so nothing guarantees it solves the drive-ON model — and at a pinned terminal it
demonstrably does not.

## 2. The options, with their grounds

| # | option | ground | cost |
|---|---|---|---|
| **A** | Solve the reference at **N = 2T**, use its first T quarters | pushes its terminal 200 q beyond the read point; §1.-480 measured contamination falling 15–32× with distance-to-terminal | one longer cached solve |
| B | Make both solves **share a terminal** | removes the mismatch at its root | invasive; a new terminal-coupling design |
| C | **Delete the reference**, port production's form exactly | ⭐ production's anchor *already* extracts parked components — that is its disclosed purpose — so the reference **duplicates the anchor's job**. But the anchor needs ~138 q and ROW 10.2r added the reference precisely to avoid that wait | removes a device; reopens what 10.2r fixed |

**This row tests A**, because it is the only one measurable without a design decision, and because §1.-480's
distance-to-terminal scaling predicts its effect quantitatively. ⚠ **A is not asserted to be the right final
design** — C has a real claim on port fidelity and must be adjudicated later, not silently foreclosed.

## 3. The change — a SWITCH, not a landing

`DD_TWIN_UREF_MULT` (default **1** = today's behaviour, so the tree is unchanged unless the switch is set).
At `m`, the reference solves on an exogenous base extended to `m·N` and returns its **first N** quarters.

⚠ **The extension must not break the trend.** `a.Xbase` is trend-ON by default, so holding the last row flat for
another N quarters would kink every trending exogenous. The extension is therefore **linear in the final
increment** (`Xbase(end,:) + k·(Xbase(end,:) − Xbase(end-1,:))`), which continues a BGP drift and leaves a
settled residual settled.

## 4. PREDICTIONS

- **P1 (primary).** At `m = 2`, the Q200 referenced slack falls from **−0.2377 pp** toward the interior scale
  §1.-480 measured 100 q from a terminal — **≤ 0.02 pp**, a ≥10× reduction.
- **P2.** The no-shock `AU_RW_L` at Q200 falls from **0.1401** toward the terminal-clean **≈ 0.035** (§1.-480's
  Q100-at-T=200 reading), i.e. **≤ 0.06**.
- **P3.** The interior is barely touched: Q1–Q50 slack changes by **< 20 %** — the defect is terminal, so a fix
  that alters the interior materially is doing something else and must be explained.
- **P4 (control).** At `m = 1` the report is **byte-identical** to `n22d_report_T200.txt`. Any difference is a
  build defect, not a result.

## 5. Kill clauses

- The extended reference **fails to converge** (its assert is `relres < 1e-10`) ⇒ report REFUSED; do not relax it.
- P4's byte-identity control fails.
- P3 fails ⇒ the change is not confined to the terminal and the mechanism is not what §1.-480 measured.
- ⛔ **One value of `m`.** If P1 fails at `m = 2`, this row does **not** climb to `m = 4` — searching upward until
  a wall clears is the tuning §1.-339 forbids. A second value needs a new ground.

## 6. Scope — what this row is NOT

- Not a landing. It is a **switched measurement** on the no-shock path (`n22d`), one solve per arm of the test.
- It does **not** touch `dynare/`, any coefficient, or any equation.
- ⚠ **Blast radius is deliberately out of scope here.** §1.-480 flagged that every MCE Q200 reading is suspect;
  whether this heals D0 rows needs a battery, and a battery must not be spent before P1–P4 are read.

---

# ADJUDICATION — 2026-09-19. **P2 ✅ · P4 ✅ · P1 ⛔ · P3 ⛔.** The row does not land; it reports.

Reference solved at **400 quarters** (`m=2`), relres **9.48e-16**; no-shock solve relres **1.011e-15**. No errors.

| # | prediction | measured | |
|---|---|---|---|
| **P4** | `m=1` byte-identical | **identical** bar the timestamp | ✅ |
| **P2** | no-shock `AU_RW_L`@Q200 ≤ 0.06 | **0.0483** (from 0.1401) | ✅ |
| **P1** | Q200 slack ≤ 0.02 pp **and** ≥10× | **0.0387 pp, 6.2×** | ⛔ |
| **P3** | interior Q1–Q50 changes < 20 % | **76 %** — *improved* | ⛔ |

## ⭐ The distance-to-terminal signature is textbook

| q | slack m=1 (pp) | slack m=2 (pp) | reduction |
|---|---|---|---|
| 1 | 0.000017 | 0.000004 | 4.0× |
| 50 | 0.001600 | 0.000379 | 4.2× |
| 100 | 0.007323 | 0.001645 | 4.5× |
| 160 | 0.044690 | 0.007389 | 6.0× |
| **200** | **0.237700** | **0.038650** | **6.2×** |

The reduction **grows monotonically with proximity to the old terminal** — exactly what pushing the terminal from
Q200 to Q400 should do. The mechanism §1.-479/§1.-480 identified is confirmed a third time, now by intervention.

And the no-shock baseline is far flatter: `AU_RW_L` Q160→Q200 was **+0.0771**, now **+0.0115** — **6.7× flatter**.

## ⛔ P1 FAILED, AND THE RESIDUAL MATTERS

0.0387 pp is **1.9× above** the registered threshold, and 6.2× is below the registered 10×. Re-running the row's
own sizing: the residual maps to ~1.917e-04 of `d AU_RW_L` against the 7.865e-04 failure — **ratio 0.24**, down
from 1.50. ⇒ **After this fix the reference artefact would explain only ~24 % of the real-wage failure**, so it is
**not the whole story**, or a larger `m` is needed.

⛔ **This row does not climb to `m = 4`.** §5 bound it to one value; searching upward until a wall clears is the
tuning §1.-339 forbids. A larger `m` needs a new ground, not a failed measurement.

## ⚠⚠ P3 WAS MIS-SPECIFIED, AND AGAINST MY OWN PRIOR MEASUREMENT

I predicted the interior would move < 20 % "because the defect is terminal". **§1.-480 had already measured every
quarter 15–19× more contaminated at the shorter horizon** — i.e. the terminal's influence reaches the *whole*
path, weakly at the front and strongly at the back. My own data contradicted the prediction when I wrote it.

The interior moved **76 %, and it improved**. So P3's stated kill inference — *"the mechanism is not what §1.-480
measured"* — is **itself wrong**: the mechanism is exactly what §1.-480 measured; the threshold was wrong.

⚠ **I am not waiving the clause.** It fired, it is recorded as fired, and the row does not land on a waiver — it
does not land at all, because §3 made it a **switch, not a landing** (`DD_TWIN_UREF_MULT` defaults to 1 and P4
verifies the default is byte-identical). Nothing about the tree's behaviour has changed.

## ⭐ A side observation that matters for any future fix

`AU_U_GAP` at Q200 **itself moved**, −1.0119 → −1.0347. The reference feeds the PV, which feeds wages, which feeds
everything — so the "true" u-gap is **not independent of the device**. No future row may treat the measured u-gap
as a fixed target the reference should be made to hit.

## Verdict and what it hands forward

**The fix direction is confirmed and substantial but incomplete at `m = 2`.** Three options now have grounds, and
choosing between them is a principal decision, not a measurement:

1. **A larger `m`** — needs a ground other than "the wall did not clear". The natural one: pick `m` so the
   reference's terminal is a fixed multiple of the *anchor's* 138-q half-life rather than of the scoring horizon.
2. **Option C from §2 — delete the reference** and port production's form. ⭐ Strengthened by this row: the
   residual shows the device cannot be made exactly consistent while it solves a different model, and production's
   anchor already has extracting parked components as its disclosed job.
3. **Accept `m = 2`** as a partial improvement and re-own the residual.

⚠ **Blast radius still `[unverified]`** — no arm was solved here, and whether this heals D0 rows needs a battery.
