# FINDINGS — M6 STAGE 7 **STEP L2**: `dln_k` measured, `dln_c` named, and a live channel found missing

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin AFTER: `endo 291 (aux 64) | orig_endo 227 | exo 105 | param 649`, `mod_sha1 447844a2bb2d` | repo-head: e5a18608 + DIRTY | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Pre-registration:** `PREREG_M6_S7L2_DLNK_DLNC.md`, written before any edit.
**Rows:** `dln_k` `:2366` → `AU_DLN_KAGG` (**PORT**, unwired) · `dln_c` `:2353` → `AU_DLN_C` (**PARTIAL**)
**Result:** COVERAGE **106 → 107** (28.4 %), PARTIAL 56 → 57, UNADJUDICATED 171 → 169.
**Cost:** zero leg verdicts, zero peak quarters, zero sign flips; worst relative move **1.5e-10**.

⭐ **THE ENTIRE TOKEN BLOCK DIFFERS FROM THE PREVIOUS SEALED BATTERY IN ONE LINE — THE DIMENSIONS.**
Even the PF terminal-condition fixed point is character-identical, which L1's was not.

| # | pre-registered | measured | |
|---|---|---|---|
| **P1** | zero legs change verdict, sign or peak | `verdict` 0, `twin_q` 0, 0 sign flips; 41 legs moved in value, worst **relative 1.5e-10** | ✅ |
| **P2** | `endo 289→291`, `orig_endo 225→227`, exo and param unchanged; **aux stated as UNKNOWN** | exactly that; **aux unchanged at 64** | ✅ |
| **P3** | Check B unchanged | 100.0 / 99.9, sign 33/33, missing 0 | ✅ |
| **P4** | COVERAGE 106→107, PARTIAL 56→57, UNADJ 171→169 | exactly that | ✅ |
| **P5** | TOTALGAP 99, INSIDE 12, DEFECT 33, UNPORTED 66 | exactly that, all at pin | ✅ |

⭐ **P2's `aux` WAS DELIBERATELY LEFT UNPREDICTED**, and saying so was the point: STEP L1's one wrong
number came from predicting a preprocessor outcome. Declining to guess is cheaper than being wrong,
and the pre-registration says which parts are predictions and which are open.

---

## §1 ⭐⭐⭐ `dln_k` — THE MEASUREMENT REFUTES THE EASY READING IN BOTH DIRECTIONS

STEP L1 held this row back on trap 39's ground. The measurement, over 124 quarters of the twin's own
history and **recomputed inside `supply.m` rather than quoted from any document**:

| | mean %/q (de-drifted) | sd | corr with production's recursion | mean abs diff |
|---|---|---|---|---|
| production's recursion | **+0.37989** | 0.35654 | — | — |
| twin `dln(AU_KB)` | **−0.09178** | 0.41473 | **+0.6904** | **0.472 %/q** |
| twin `dln(AU_K)` | −0.07693 | 0.23865 | +0.7800 | 0.457 %/q |

⛔⛔ **NOT EQUIVALENT, AND NOT A LINEARISATION WEDGE.** `mean|diff|` is the same order as the series'
own sd, and the two means differ **in sign**. ⇒ **`dln_k` is not `DDFORM` — the twin does not
reproduce production's quantity**, which is what the "production linearises, the twin is exact"
reading would have implied.

⭐ **THE MECHANISM IS A BGP ASSUMPTION, AND IT IS VISIBLE.** Production fixes the investment weight at
`delta_k + g_y/100 = 0.020900`. **The twin's actual `I/KB` runs 0.012527 to 0.029594** — ±48 % around
that constant — and the twin's `dln_ib` averages **+1.073 %/q against the imposed `g_ib = 0.75`**, so
production's deviation-form recursion accumulates a drift the twin's exact stock never has.

⭐⭐ **AND THE ROW'S ONLY LIVE PRODUCTION CONSUMER IS ALREADY BETTER SERVED IN THE TWIN.** Production's
`ln_K` is **reporting-only with zero readers** (checked across all 377 equations); its CES reads
`ln_K_nm`, reached by `dln_k_nm = (dln_k − w_ib_m*dln_k_m)/(1 − w_ib_m)` — non-mining capital by
**subtraction**. The twin already carries `AU_KB_NM = (1 − au_delta_k)*AU_KB_NM(-1) + AU_IB_NM`, the
same object **accumulated directly and exactly**, and it is what feeds the twin's sector CES.

⇒ **Ported, unwired, disclosed** — the `AU_DLN_H_STAR` pattern, since §2.2 rules that inertness is
not a reason to refuse. ⚠⚠ **With a named hazard for STAGE 8b:** when 8b wires `dln_k_nm` it must
**choose** between this recursion and `AU_KB_NM`, and must not leave both live. Two disagreeing
capital objects in one model is the seam this programme keeps finding one step too late.

⭐ **THE CONTROL IS A BAND, NOT A POINT.** `supply.m` asserts `corr ∈ [0.40, 0.95]`. The claim the row
ships is *"related but materially different"*, and **both** a correlation of ~1 **and** one of ~0
would falsify it, in opposite directions — so a point assertion would be the wrong instrument, and
the failure message says to re-read the disclosure rather than widen the band.

⛔ **NAME REJECTED BEFORE COMPILING:** `AU_DLN_K` is a **substring of `AU_DLN_KM` and its fifteen lag
states** — §3.0.3's check in the direction that actually bites, a short new name contained in sixteen
existing ones. `AU_DLN_KAGG` is clean both ways.

---

## §2 ⭐⭐⭐ `dln_c` — NAMING THE OBJECT EXPOSED A LIVE, PORTABLE, MISSING CHANNEL

The twin computed production's `dln_c` **inline at four sites** and never named it: `AU_XDD`
(`exports.mod`), `AU_B_H` (`fiscal.mod`), `AU_Q_NM_DEM_L` and `AU_YHAT_DOM` (`supply.mod`). All five
of production's consumers read `(dln_c − g_c)` with `g_c = g_y = 0.75`; the twin's four read the
identical `(AU_DLN_C − au_g_c/100)`. Naming it changes no arithmetic — and P1 confirms it.

⭐⭐⭐ **WHAT THE NAME EXPOSED.** Production's `dln_c` carries a **rent leg**
`chi_csup*s_crent*(yhat_dw_gap − yhat_dw_gap(-1))`, and **both coefficients are live and material —
`chi_csup = 1`, `s_crent = 0.217552`, neither zero.** The twin's `AU_HH_COR` host carries no such
term, while `AU_YHAT_DW_GAP` is a **live twin state** and `au_chi_csup = 1` / `au_s_crent = 0.217552`
are **live twin parameters already used elsewhere** (`supply.mod:684`). ⇒ **A portable, live channel
is simply absent — and it was invisible while the object had no name.** That is the `PARTIAL`.

⭐ **THE VERDICT IS DERIVED FROM VALUES, NOT FROM A READING — AND IT IS THE INVERSE OF A FAMILIAR
IDIOM.** Control C6 asserts `chi_csup ≠ 0` **and** `s_crent ≠ 0` in production. In STEPS F and J a
structural **zero** justified writing a term **out**; here a **non-zero** justifies recording one as
**missing**. If production ever zeroes either, C6 fires and the row is re-adjudicated as `PORT`
rather than sitting at `PARTIAL` on a reason that has expired.

⚠⚠ **AND IT PUTS A PINNED `PORT` ROW IN QUESTION — RECORDED, NOT ACTED ON.** Production's `yhat_dom`
reads `w_c*(dln_c − g_c)` — the **full** `dln_c`, rent leg included — while the twin's `AU_YHAT_DOM`
reads the rent-free growth. If that is right, `yhat_dom → AU_YHAT_DOM PORT` is **overstated**.
⛔ **Not re-pinned here**: re-classifying a row on an inference is trap 32's shape, and it needs its
own reading of `AU_YHAT_DOM`'s other legs. ⭐ `AU_Q_NM_DEM_L`'s `PORT` is **not** in question —
`supply.mod:684` carries `au_s_crent*(au_m_crent − au_m_cnr)*AU_K_DW_USE`, production's `iad`-form
rent term.

⛔ **The leg is NOT implemented.** Wiring a live channel into consumption growth **moves IRFs**, and a
port step whose pre-registered prediction is "nothing moves" is the wrong place for it (G23).

---

## §3 ⛔ WHAT WENT WRONG — two, both caught by the cold probe

1. ⛔⛔ **TRAP 22 AGAIN, THIS TIME IN MY EDIT SCRIPT RATHER THAN MY CONTROL.** I measured the four
   consumer sites on **code lines** (correct: exports 1, fiscal 1, supply 2) and then rewrote with a
   whole-file `replace`, which also matches **comments**. It tripped on `supply.mod`, where the
   expression appears in a comment documenting `exports.mod`'s equation — the assert caught it at 3
   vs 2. ⭐ `exports.mod` and `fiscal.mod` had already run; **both were verified undamaged** before
   continuing (fiscal's comment writes the expression without spaces and never matched). The
   supply rewrite was redone **line by line, skipping comment lines**.
   ⭐ **The lesson generalises past controls: strip comments in anything that COUNTS code, and in
   anything that EDITS it.**
2. ⛔⛔ **NAMING AN OBJECT CAN ORPHAN ITS INPUT'S DECLARATION.** Replacing both of `supply.mod`'s
   `diff(log(AU_HH_COR))` uses left `AU_HH_COR` **declared and unread**, and Dynare refused to
   preprocess: `ERROR: AU_HH_COR not used in model block`. Same in `exports.mod`. **The declarations
   were removed, not bypassed with `nostrict`** — the check is right. ⭐ `fiscal.mod` **kept** its
   declaration, because it has a second, independent use
   (`au_c_share_sav*(log(AU_HH_COR) − AU_HH_OCOR_L)`) — checked per file rather than assumed
   uniform.

---

## §4 ⚖ RECORDED, NOT DONE

1. ⚖ **`yhat_dom → AU_YHAT_DOM PORT` is questioned** (§2), with the evidence attached and no re-pin.
2. ⚖ **The consumption rent leg is a live, portable, absent channel** — its own step, its own battery.
3. ⚖ **STAGE 8b must choose one capital object** (§1). Recorded in `supply.mod` beside the equation
   and in `coverage_map_pin.txt`, not only here.
4. ⚖ **No ratchet re-pinned** (G7). Z(36)/U/W remain failing exactly as inherited; X's two OPEN items
   are unchanged.
