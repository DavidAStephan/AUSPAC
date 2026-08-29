# PRE-REGISTRATION — M6 STAGE 7 STEP G2: THE `ln_c_level` HOST CASH-FLOW LEGS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 275 (aux 63) / exo 100 / param 632 | mod_sha1 400c7573e58a | repo-head: f1c94ba3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Written BEFORE any edit, and BEFORE STEP G's battery returned** — the finding is independent of
STEP G's result. Successor to STEP G. Production `dynare/` READ-ONLY.

---

## §1 ⛔⛔⛔ WHY THIS EXISTS — CHECK C's STATED LIMIT, REALISED

`coverage_map_pin.txt:21` adjudicates **`ln_c_level | AU_HH_COR | PORT`**, note *"PAC host; speeds
ported P56/P63"*. Check C's own docstring names the hole: *"`relation = PORT` is a human claim …
A wrong PORT line would pass."* Measured today, that line is **wrong**, and it is wrong by three
LIVE legs whose states the twin **now has**:

| production leg (`au_pac.mod:2134`) | coefficient | twin state | in twin host? |
|---|---|---|---|
| `alpha_DSR*((DSR_gap − DSR_gap(-1))/100)` | **−0.1006** | `AU_DSR_GAP` (STEP F) | ⛔ **no** |
| `alpha_dep*((dep_inc_gap − dep_inc_gap(-1))/100)` | **+0.05** | `AU_DEP_INC_GAP` (STEP F) | ⛔ **no** |
| `alpha_c_wb*(w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1))` | 0.18 × **0.171875** | `AU_TR_H_REAL_GAP` (STEP F) | ⛔ **no** (*"transfers dropped, disclosed"*, `consumption.mod`) |

⭐ **`AU_DSR_GAP` and `AU_DEP_INC_GAP` are read by NOTHING in the joint model** — each appears only
in its own declaration and its own law (measured: 6 occurrences, all self). They are **live states
with real production coefficients, sitting inert**. That is **Check J's class one level up**, in a
place neither Check J nor the twin's Check F looks: not a belief-vector loading, a **live host leg**.

⛔ And the omission is **not ruled**: no verdict exists in `coverage_map_pin.txt`,
`twin_claims_pin.txt`, `consumption.{mod,m}` or the register. The register argues the *opposite*
(§ the `b2_c → 0` adjudication): *"The cash-flow channel remains explicit in `alpha_DSR`/`alpha_dep`
(MARTIN-sized)."* ⇒ the twin has **no** consumption cash-flow channel at all.

⚖ **G7 makes the alternative unacceptable.** Demoting `ln_c_level` to `PARTIAL` would drop COVERAGE
94 → 93 and break Check C's monotone ratchet, which G7 forbids re-pinning. **Landing the legs is
the constructive resolution**; the demotion is the fallback if they cannot be landed.

---

## §2 THE EDIT

`consumption.mod` — `varexo` += `AU_DSR_GAP AU_DEP_INC_GAP` (`AU_TR_H_REAL_GAP` already declared at
STEP G); `parameters` += `alpha_DSR alpha_dep au_wsav_tl` (all three verified collision-free against
the 632 compiled twin parameters **and** against STEP G's four — Check D); host gains

```
+ alpha_DSR*(AU_DSR_GAP     - AU_DSR_GAP(-1))/100
+ alpha_dep*(AU_DEP_INC_GAP - AU_DEP_INC_GAP(-1))/100
+ alpha_c_wb*au_wsav_tl*(AU_TR_H_REAL_GAP(-1) - AU_TR_H_REAL_GAP(-2))
```

⭑ **Written as EXPLICIT differences, never `diff()`** — production writes the first two that way
itself, and §1.-73's `pac_host_probe` records that a second `diff()` in a PAC host crashes the
preprocessor. The host already carries `diff(log(AU_HH_COR(-1)))` and `diff(AU_WB_L(-1))`.
⭑ `alpha_c_wb` is **shared**, not re-folded, so production's 0.18 stays visible one-to-one.
⭑ Units: production divides `DSR_gap`/`dep_inc_gap` by 100 ⇒ both are **PERCENT**; the twin's
[H15]/[H-dep] laws are built on `AU_I_LH`/`AU_I_DEP_GAP`, also percent ⇒ **the `/100` carries over
verbatim, no new bridge**.

## §3 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **Q1** | `TOTALGAP` moves again; the cash-flow legs are a **rate → consumption** channel, so the monetary legs are where to look. Direction not predicted. | — |
| **Q2** | Check B **unchanged** — the host is not the companion, and none of the three states is a belief member. | **KQ2**: any Check B movement ⇒ revert. |
| **Q3** | `ln_c_level`'s `PORT` line becomes **true**: after this the host's only remaining differences are structural zeros (`b2_c`, `alpha_c_r`, `b_HtM*`, `alpha_c_w`) plus the `AU_WB_L` aggregate-object substitution already disclosed in the pin. | — |
| **Q4** | ⭐ **`AU_DSR_GAP` and `AU_DEP_INC_GAP` stop being sinks** — measurable as a non-zero reader count in `consumption_joint.mod`. | **KQ4**: still zero readers ⇒ the wiring did not land. |

⛔ **KQ3 (stop-list 1):** any gate WALL break — `pilot_gate`, SANE magnitude, nominal bounds, FX
sign/phase, BK/PF. ⚠ `alpha_DSR < 0` on a **difference** of a persistent state is a genuine
stability question; if BK or PF fails this is the leg to suspect first.

## §4 CONTROLS — each must FAIL structurally

**D1 — SIGN AND SIZE.** Assert `alpha_DSR < 0 < alpha_dep` and both `|·| > 1e-6`, read from
`model_object.json`. The **signs are the economics** (mortgage debt-service is a drag, deposit
interest income an offset) and a sign flip is a structural failure, not a threshold breach.
**D2 — THE SINK CONTROL, and it must fail if inert.** After `build_joint`, `AU_DSR_GAP` and
`AU_DEP_INC_GAP` must each appear in **more than one** equation of `consumption_joint.mod`.
⭐ *Negative control, verified PRE-EDIT:* both are read by **nothing** today (6 occurrences, all
self-declaration and own law). A pass is therefore evidence the wiring landed.
**D3 — THE TRANSFERS WEIGHT.** Assert `au_wsav_tl == w_sav_T/w_sav_L` to 1e-15 from
`model_object.json` (0.154/0.896 = 0.171875), and that `alpha_c_wb` is **unchanged** at 0.18 — the
new leg must not silently re-scale the existing wage-bill leg.

## §5 RUN PLAN
Snapshot legs; `run_block_check.sh consumption S7G4`; full battery `S7G5`; `diff_legs.py` against
**S7G2's** after-image, so the diff isolates G2 from G (rule 2 — and the STEP G battery must have
completed and been recorded first). Report section **above** the final token (rule 16).
