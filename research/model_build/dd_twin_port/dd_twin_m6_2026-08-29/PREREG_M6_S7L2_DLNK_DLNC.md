# PRE-REGISTRATION — M6 STAGE 7 **STEP L2**: `dln_k` and `dln_c`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE: `endo 289 (aux 64) | orig_endo 225 | exo 105 | param 649`, `mod_sha1 99994a817467` | repo-head: e5a18608 (clean) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Driver:** `research/sessions_archive/NEW_SESSION_PROMPT.md` §3.1, rows 3 and 6 of the suggested order.
**Rows:** `dln_k` `:2366` → `AU_DLN_KAGG` · `dln_c` `:2353` → `AU_DLN_C`

⭐ **THE TWO ARE BATCHED DELIBERATELY AND THE PAIRING IS THE INSTRUMENT.** `dln_k` is predicted
**structurally inert** (a new state with no consumer); `dln_c` is predicted **arithmetically exact**
(a textual substitution at four sites). Both predict zero movement, **for different reasons**, so a
moved leg is attributable without a per-leg switch: it refutes one specific stated reason.

---

## §1 ⭐⭐⭐ `dln_k` — THE MEASUREMENT THE PREVIOUS STEP PROMISED, AND IT REFUTES THE EASY READING

STEP L1 held this row back on trap 39's ground — *production linearises, the twin is exact; measure
whether the forms are equivalent before deciding which is the gap.* **Measured** (read-only script
over the twin's own `dbase_updated`, 124 quarters after burn-in):

```
production   dln_k = (1 - delta_k - g_y/100)*dln_k(-1) + (delta_k + g_y/100)*(dln_ib - g_ib)
             weights: lag 0.979100   investment 0.020900
twin         AU_KB = (1 - au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM) + res_AU_KB     [exact, levels]
```

| | mean %/q (de-drifted) | sd | corr with prod recursion | mean abs diff | max abs diff |
|---|---|---|---|---|---|
| production's recursion | **+0.37989** | 0.35654 | — | — | — |
| twin `dln(AU_KB)` | **−0.09178** | 0.41473 | **+0.6904** | **0.47168** | 1.13286 |
| twin `dln(AU_K)` | −0.07693 | 0.23865 | +0.7800 | 0.45682 | 0.97068 |

⛔⛔ **THE TWO FORMS ARE NOT EQUIVALENT, AND THE GAP IS NOT A LINEARISATION WEDGE.** `mean|diff|` is
**0.47 %/q against an sd of 0.36–0.41** — the same order as the series itself — and the means differ
in **sign**. ⇒ **`dln_k` is NOT `DDFORM`. The twin does not reproduce it.**

⭐ **THE MECHANISM IS VISIBLE AND IS A BGP ASSUMPTION, NOT A ROUNDING ONE.** Production fixes the
investment weight at the BGP ratio `delta_k + g_y/100 = 0.020900`. **The twin's actual `I/KB` ranges
0.012527 to 0.029594** (mean 0.020012) — ±48 % around production's constant. And the twin's own
`dln_ib` averages **+1.073 %/q against the imposed `g_ib = 0.75`**, so production's deviation-form
recursion accumulates a positive drift the twin's exact stock never has.

⭐⭐ **AND THE ROW'S ONLY LIVE PRODUCTION CONSUMER IS ALREADY BETTER SERVED IN THE TWIN.** Production's
`ln_K` is **reporting-only with ZERO readers** (verified over all 377 equations); its CES reads
`ln_K_nm`, built by `dln_k_nm = (dln_k − w_ib_m*dln_k_m)/(1 − w_ib_m)` — non-mining capital obtained
by **subtracting mining from an aggregate**. The twin already carries `AU_KB_NM =
(1 − au_delta_k)*AU_KB_NM(-1) + AU_IB_NM` — **the same object accumulated DIRECTLY and exactly** —
and it is what feeds the twin's sector CES `AU_QN_NM_L`.

⇒ **DECISION: PORT IT, UNWIRED, WITH THE DIVERGENCE DISCLOSED** — the `AU_DLN_H_STAR` /
`AU_DLN_LFP_STAR` pattern. §2.2 rules that inertness is not a reason to refuse, and the charter is
*port production in full*. But the measurement goes in the pin **and** beside the equation, and it
carries a **named hazard for STAGE 8b**: the day 8b wires `dln_k_nm`, it must choose between this
recursion and `AU_KB_NM`, and it must not end up with both live.

```
NEW (supply.mod)  [name='AU_DLN_KAGG']
  AU_DLN_KAGG = (1 - au_delta_k - au_g_y/100)*AU_DLN_KAGG(-1)
              + (au_delta_k + au_g_y/100)*(diff(log(AU_IB)) - au_g_ib/100);
```
⚠ **UNIT CLASS: FRACTION**, where production's `dln_k` is `%/q`. Both bridges are **visible**
(`au_g_y/100`, `au_g_ib/100`) as the convention requires. `au_delta_k` is already a per-quarter
fraction. Precedent in the same file: `AU_K_DW_G = (1 − au_delta_h − au_g_y/100)*AU_K_DW_G(-1) + …`
— production's linearised PIM form, already used by the twin for dwelling-services capital.

⛔ **NAME CHANGED BEFORE COMPILING:** `AU_DLN_K` is a **substring of `AU_DLN_KM` and its fifteen lag
states**. That is §3.0.3's check in the direction that bites — a short new name contained in sixteen
existing ones — and it would have made every `strfind`-based rewrite ambiguous. `AU_DLN_KAGG` is
clean in both directions.

---

## §2 ⭐⭐ `dln_c` — NAMING IT EXPOSES A LIVE MISSING CHANNEL

```
production   dln_c = (ln_c_level - ln_c_level(-1)) + g_y + chi_csup*s_crent*(yhat_dw_gap - yhat_dw_gap(-1))
             and ALL FIVE production consumers read `(dln_c - g_c)`, with g_c = g_y = 0.75
twin         four sites compute `diff(log(AU_HH_COR)) - au_g_c/100` INLINE and never name it
```

Measured pre-edit, on code lines only: `exports.mod` **1**, `fiscal.mod` **1**, `supply.mod` **2**
(`AU_XDD`, `AU_B_H`, `AU_Q_NM_DEM_L`, `AU_YHAT_DOM`). `consumption.mod`'s single occurrence is the
PAC **host's own LHS** and is **not** a consumer.

```
NEW (consumption.mod)  [name='AU_DLN_C']  AU_DLN_C = diff(log(AU_HH_COR));
EDIT x4                ... (AU_DLN_C - au_g_c/100) ...   -- the identical expression
```

⭐⭐⭐ **THE FINDING, AND IT IS WHY THIS ROW IS WORTH MORE THAN ITS COVERAGE POINT.** Production's
`dln_c` carries a **rent leg** `chi_csup*s_crent*(yhat_dw_gap − yhat_dw_gap(-1))` with
**`chi_csup = 1` and `s_crent = 0.217552` — both LIVE and material, neither zero.** The twin's
`AU_HH_COR` host equation carries **no such term**, and `AU_YHAT_DW_GAP` is a live twin state while
`au_chi_csup = 1` and `au_s_crent = 0.217552` are live twin parameters **used elsewhere**
(`AU_Q_NM_DEM_L`, `supply.mod:684`). ⇒ **A portable, live channel is absent from the twin's
consumption growth, and it is invisible today because the object has no name.**

⇒ **`dln_c` LANDS `PARTIAL`**, with the rent leg named as the missing term.

⚠⚠ **AND IT PUTS A PINNED `PORT` ROW IN QUESTION — RECORDED, NOT ACTED ON.** Production's `yhat_dom`
reads `w_c*(dln_c − g_c)`, the **full** `dln_c` including the rent leg; the twin's `AU_YHAT_DOM`
reads the rent-free growth. If that is right, `yhat_dom → AU_YHAT_DOM PORT` is **overstated and
should be PARTIAL**. ⛔ **I am NOT re-pinning it in this step** — it is a different row, it needs its
own reading of `AU_YHAT_DOM`'s other legs, and re-classifying a row on an inference is the shape
trap 32 names. **It is recorded as an open question with the evidence attached.**
⭐ By contrast `AU_Q_NM_DEM_L`'s `PORT` is **not** in question: `supply.mod:684` carries
`au_s_crent*(au_m_crent − au_m_cnr)*AU_K_DW_USE`, which is production's `iad`-form rent term.

---

## §3 PREDICTIONS AND KILL CLAUSES

| # | prediction |
|---|---|
| **P1** ⭐ | **ZERO of 136 legs change verdict, sign or peak quarter.** `dln_k` is structurally inert (no consumer); `dln_c` is an exact textual substitution. |
| **P2** | `endo 289 → 291`, `orig_endo 225 → 227`, **`exo 105` and `param 649` UNCHANGED** (no new parameter, no new shock). ⚠ **`aux` is NOT predicted**: `AU_DLN_KAGG(-1)` is a one-period lag on a new state (no aux), but `diff(log(AU_IB))` in `supply.mod` — a file with **`transform_unary_ops` deliberately OFF** — may or may not reuse an existing auxiliary. **Stated as unknown rather than guessed** (STEP L1's `param` miss is the reason). |
| **P3** | Check B unchanged: MEAN(LIVE) 100.0 / 99.9, sign 33/33, missing 0 — no belief-core state, no eqtags touched. |
| **P4** | COVERAGE **106 → 107** (`dln_k` PORT), PARTIAL **56 → 57** (`dln_c`), UNADJUDICATED **171 → 169**. |
| **P5** | TOTALGAP 99, INSIDE 12, DEFECT 33, UNPORTED 66 — all at pin. |

⛔ **KILL CLAUSE A.** Any leg moving verdict/sign/peak refutes one of the two stated reasons. **Stop
and attribute**: `AU_DLN_KAGG` has no consumer, so movement there means the port is not inert and
something reads it; movement from `dln_c` means the substitution is not exact.
⛔ **KILL CLAUSE B.** If `param` or `exo` moves at all, an unintended object was created — revert and
re-scope. (L1's `param` miss was a *removal*; here nothing should move in either direction.)

---

## §4 CONTROLS — **structural where possible, and every count MEASURED PRE-EDIT** (rule 26, trap 40)

| control | assertion |
|---|---|
| **C1** supply | `AU_DLN_KAGG` is **UNWIRED**, asserted **structurally**: every code line mentioning it must be one of the three shapes an unwired port has (declaration, `[name=]` tag, own LHS). ⭐ The L1 form, adopted from the start rather than after an abort. |
| **C2** supply | `au_delta_k`, `au_g_y`, `au_g_ib` all equal production's `delta_k`, `g_y`, `g_ib` to 1e-12, READ from `model_object.json`. |
| **C3** supply | The **measurement is recomputed in the block file, not quoted from this document**: `corr` and `mean|diff|` between the ported recursion and `100*diff(log(AU_KB))` are computed and **printed into the block report**, with an assertion that `corr` stays in `[0.4, 0.95]`. ⛔ **A band, not a point**: the claim being guarded is *"these are related but materially different objects"*, and both a 0.99 and a 0.1 would falsify the disclosure this row ships. |
| **C4** ×4 | The `dln_c` rewrite is **all-or-nothing**, measured on code lines: the inline form `diff(log(AU_HH_COR)) - au_g_c/100` must occur **0** times across `exports.mod`/`fiscal.mod`/`supply.mod` (pre-edit: 1/1/2) and `AU_DLN_C` must occur **exactly once per rewritten site**. |
| **C5** consumption | `AU_DLN_C`'s history equals `diff(log(AU_HH_COR))` to 1e-12 **and has non-zero variance** — a LIVE object, so the `> 0` form (trap 29's boundary). |
| **C6** consumption | ⭐ **THE RENT LEG'S ABSENCE IS ASSERTED, NOT ASSUMED.** `chi_csup` and `s_crent` are asserted **non-zero** in production, so the `PARTIAL` verdict is derived from live values rather than from a text reading — and if production ever zeroes them, this fires and the row becomes a `PORT` candidate. ⛔ **The inverse of the STEP F/J idiom**: there a zero justified writing a term out; here a NON-zero justifies recording one as missing. |

---

## §5 ⛔ NOT IN THIS STEP
- **`yhat_dom → AU_YHAT_DOM`'s `PORT` claim is questioned, not re-pinned** (§2). Recorded with evidence.
- **The rent leg is not implemented.** Adding a live channel to the consumption host is an IRF-moving change and belongs in its own step with its own battery — not inside a port step whose prediction is "nothing moves" (the G23 doctrine).
- **No ratchet re-pinned** (G7). **`pQ_level_nm_cyc` and `ln_QN_cyc` remain for L3/L4**, each with its own battery as §3.1 directs.
