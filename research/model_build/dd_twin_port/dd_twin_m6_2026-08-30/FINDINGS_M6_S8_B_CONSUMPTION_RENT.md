# FINDINGS — **ITEM B: THE RENT LEG IS LANDED. COVERAGE 111 → 112.**
### And the defect that reverted D3 is now named, measured, and is **not** what D3 thought it was.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin AFTER: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 663 | mod_sha1 33458f231d27 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Pre-registration: `PREREG_M6_S8_B_CONSUMPTION_RENT.md`. Prior attempt: `FINDINGS_M6_S8_D3_CONSUMPTION_RENT.md` (REVERTED).
Acceptance test: **CHECK H**, built as item A the same session.
Batteries `DSB1` (result) and `DTB1` (seal). `dynare/` READ-ONLY and only read.

**OUTCOME: LANDED, DISCLOSED under kill clause 4 / rule 3.4 (port ⇒ disclose).** Kill clauses 1–3
were not triggered: `CHECK H: PASS`, `PILOT GATE: ALL PASS`, and the `AU_XDD` fixed point converged.

---

## §1 ⭐⭐⭐ THE DEFECT THAT REVERTED D3 IS NAMED — AND IT WAS NEVER ABOUT THE RENT LEG

Adding `AU_DLN_C` to `fiscal.m`'s `e7in` input list **shifts the entire fiscal sample by one
quarter.** The mechanism is three lines of code:

```matlab
for k = 1:numel(e7in), e7ok = e7ok & isfinite(E.(e7in{k})); end
e7ok(2:end) = e7ok(2:end) & e7ok(1:end-1);   % <- reads e7ok(1) HERE
e7ok(1) = false;                             % <- forces it AFTER
```

`AU_DLN_C` is a growth object, so it is NaN at `t=1`. Put it in `e7in` and `e7ok(1)` is false
**before** the lag-shift consumes it, which kills `e7ok(2)` and moves `e7t0`. Every accumulator in
the SCC loop below — `gdr`, `bG`, `bF`, `bH`, `wG` — then integrates over a different span.

**Measured, by reverting only that one line:**

| identity | with `AU_DLN_C` in `e7in` | with it loaded after the gate |
|---|---|---|
| `AU_REV_RES_GAP` | **1.212e+00** | 1.11e-15 |
| `AU_B_F` | **9.663e-03** | machine zero |
| `AU_B_H` | **4.700e-03** | machine zero |

⭐⭐⭐ **`4.700e-03` IS, TO THREE SIGNIFICANT FIGURES, THE NUMBER THE D3 FINDINGS RECORD FOR
`AU_B_H`.** Two independent confirmations that this is what D3 hit:

1. With the window correct, `AU_B_H`'s sensitivity to `AU_DLN_C` is `au_w_c × rent = 2.724e-04` —
   **identical to `AU_YHAT_DOM` and `AU_Q_DIV_L`**, as it must be, since all three carry `|au_w_c|`
   on the consumption leg. Under the shifted window it is **17.3× larger**.
2. D3's own §2 recorded that re-pointing `fiscal.m:127` left the wall *"bit-identical at
   2.265e-02"* and called that *"a diagnosis, not a coincidence"*. It was — but of a **window
   shift**, not of the missing histories.

⇒ **Item A's §1 explanation ("second-round SCC effects") was right in kind and imprecise in
mechanism.** The mechanism is now exact, and the correction is recorded rather than quietly folded
in. ⭑ **D3's headline residual was an artefact of its own repair, not a measurement of the port.**

---

## §2 THE SCOPE WAS **11**, NOT 6 — AND THAT WAS MEASURED BEFORE THE FIRST EDIT

Check H, run on an in-memory repair with no file touched:

| wave | rows | reached how |
|---|---|---|
| 1 | `AU_XDD`, `AU_B_H`, `AU_Q_NM_DEM_L`, `AU_YHAT_DOM`, `AU_Q_DIV_L`, `AU_Q_NMK_DEM_L` | read `AU_DLN_C` directly — **exactly the six D3 named**, so D3's arithmetic instrument was complete at the first level |
| 2 | `AU_W_H_GAP`, `AU_B_ROW`, `AU_X_RES_USE`, `AU_YHAT_NM_DEM`, `AU_YHAT_NM` | **second round** — they read the six |
| 3 | 13 `pe_*` + `AU_HH_TARGET` | no dbase history (the pinned NOEVAL set) |

⭐ **The verification set is 11; the edit set stayed 6**, because every wave-2 row is built in the
*same loop* as its wave-1 parent. All eleven are now at machine zero, and **every evaluation window
`n` is unchanged from baseline** — no panel shortened anywhere.

---

## §3 PREDICTIONS — **five held, one failed, and the failure is in the model's favour**

* **P1 ✓** `CHECK H: PASS`, exactly the pinned seven, 0 unpinned breaches.
* **P2 ✓ INCLUDING `aux`, WHICH WAS NOT PREDICTED.** `endo 304 (aux 64) | exo 108 | param 663`,
  all unchanged; only `mod_sha1` moved (`23a8a7a13680 → 33458f231d27`). ⭑ Not predicting `aux` was
  right — but it is worth recording that it did not move, so `S02_overview.tex` needed no edit and
  **Check I passes against the artefact the battery regenerated at 17:37:45**, not a stale one.
* **P3 ✓** `AU_DLN_C` keeps **132** finite observations (equation window 131), first finite index
  unmoved. Control L2-C7 asserts this in the block, so a future regression aborts rather than
  surfacing as a wall. ⚠ P3 said "131 observations", conflating the series (132) with the
  equation's evaluation window (131); the substance — unchanged — is what C7 proves.
* **P4 ⛔ FAILED.** I predicted the `yhat_dom` flag would clear but **COVERAGE would not rise**.
  **COVERAGE 111 → 112 (29.4 % → 29.7 %), PARTIAL 60 → 59.** I reasoned only about the flagged
  `yhat_dom` row and forgot that **`dln_c` was itself a `PARTIAL` row whose ONLY named difference
  was this leg** — so porting it promotes the row to `PORT`. ⭑ The pin's own text said so; I
  scored the step against the wrong row. Both pin rows are now updated.
* **P5 ✓ on the ratchets, and the "some legs move" half is emphatically right.** `TOTALGAP` **99,
  AT its pin**; `INSIDE` **12, AT its pin**. **115 of 136 legs changed.** ⛔ But the composition
  moved underneath a static total: **DEFECT 32 → 34, UNPORTED 67 → 65** — `TOTALGAP` is not
  injective, and here it is exactly that: two legs crossed from UNPORTED to DEFECT and the total
  did not notice. §4 names them.
* **P6 ✓** the `AU_XDD` fixed point still converges with `AU_XDD` inside it. This was the
  prediction I flagged as least certain and it held. It solves in **8 iterations**, and
  ⭐ **the declared normalisation re-solved as it should**: `au_yhat_nmdem_const`
  **0.03231856 → 0.03196535 (−1.09 %)**. That is the fixed point doing its job, not drift — the
  constant exists to hold `mean(AU_YHAT_NM_DEM) = 0`, and adding a live leg to the recursion moves
  where that is. ⛔ **A parameter VALUE moved while the parameter COUNT did not**, which is exactly
  the case a count-based check cannot see; Check V passes because the value is derived in-block and
  reported, not typed.

---

## §4 ⛔⛔ THE TWO SIGN FLIPS — **and they are a PEAK-SELECTION ARTEFACT, established from the repo's own instrument**

`eps_tot_perm/unemployment_gap_pp` and `/unemployment_rate_pp` went **+0.033435 @Q26 → −0.033017
@Q8**, verdict `ATTRIBUTED(unported:employment) → DEFECT`. Certified is **+0.0687 @Q11** and
**+0.08893 @Q13** — positive. Taken at face value that is a sign regression against certified, the
class CLAUDE.md flags specially, so it was adjudicated rather than counted.

**`parity/biphasic_legs.csv` — which the battery writes and which nothing in this step touched:**

| | reported | hump | tail | `twin_lobe_ratio` | flag |
|---|---|---|---|---|---|
| HEAD (pre-D2) | +0.032474 @Q26 | +0.032474 @Q26 | −0.030823 @Q8 | **0.949** | `biphasic FRAGILE` |
| now (post-B) | −0.033017 @Q8 | +0.032854 @Q26 | −0.033017 @Q8 | **0.995** | `biphasic FRAGILE ⭑ CROSS-CANDIDATE T1:INVERTED` |

⇒ ⭐⭐⭐ **THE RESPONSE DID NOT INVERT. TWO LOBES CROSSED.** The twin's path is biphasic with
**both signs present before and after**; the reported "peak" is whichever lobe is marginally
larger. Item B moved the **tail** lobe by **0.0022 pp** (6.7 % of it) and barely touched the hump,
which pushed the ratio through 1.0 and switched the argmax. The leg was **already** flagged
`biphasic FRAGILE` at 0.949 *before this session*.

⭐ **AND THE REAL FINDING IS THE COMPARISON, NOT THE FLIP:** `cert_lobe_ratio = 0.422`. Production's
path is **decisively signed**; the twin's is a **0.5 % near-tie**. So the twin's reported sign on
this leg is not a stable statistic and never was — a 1.31 % consumption channel is enough to move
it. ⭑ **This is trap 8 one level up: `dq` is not a smallness test, and on a leg with
`lobe_ratio → 1` neither is the reported SIGN.** A future pre-registration predicting a sign on a
FRAGILE leg is testing the argmax operator, not the model.

⚠ **Not claimed: that the twin is right on this leg.** It is not, either way — its positive lobe is
+0.0329 against a certified +0.0687, **48 % of magnitude, at Q26 against Q11.** The leg was a
defect in waiting; item B changed which of two near-equal lobes is reported.

---

## §5 RESULTS AND WHAT REGRESSED — **disclosed, and NO RATCHET RE-PINNED (G7)**

| | before | after |
|---|---|---|
| COVERAGE | 111 / 377 = 29.4 % | **112 / 377 = 29.7 %** |
| PARTIAL | 60 | **59** |
| `TOTALGAP` | 99 (at pin) | **99 (at pin, thirteenth consecutive step)** |
| `INSIDE` | 12 (at pin) | **12 (at pin)** |
| DEFECT / UNPORTED | 32 / 67 | **34 / 65** |
| Check Z | FAIL (36) | **FAIL (37)** |
| guards | `B/C/D/F/L/R/S/T/V/Y` PASS, `X` 2 OPEN, `U`/`W` FAIL | **unchanged**, plus `H` PASS |
| Check I | PASS | **PASS** against the artefact regenerated 17:37:45 |

⛔ **Check Z 36 → 37 and DEFECT 32 → 34 come from the SAME two legs of §4**, plus
`unported:consumption-remainder 1 → 2`. **Nothing is re-pinned in either direction.** Under
kill clause 4 this is rule 3.4 — a faithful port, disclosed: the term is production's own
(`au_pac.mod:2353`), its coefficient READ from `model_object.json`, unbridged on four independent
lines, and `supply.mod:783` already carried the identical bracket.

**Token block:** `DSB1` vs the sealed `DQB3` differ in **exactly two lines** — the counts line
(`mod_sha1` only; every count identical) and one solver `relres` (8.000e-15 → 7.949e-15, both far
inside a 1e-10 wall). Abort counters **1 and 1**. Every gate token identical, `PILOT GATE: ALL PASS`.

## §5.1 ✅ SEALED
`DSB1` and `DTB1` token blocks are **bit-identical apart from the tag** — not even the counts line
or the `relres` moves — and **0 of 136 legs differ** in verdict, peak quarter or value. Verified per
trap 33 rather than asserted: `DTB1.done` 17:51:35 against its own pilot log 17:43:13 (rule 4);
`equivalence_legs.csv` rewritten 17:51:34 against a 17:42:16 launch (rule 3); abort counters **1 and
1**, the standing `PF BATTERY: ABORTED`. ⭐ **And this seal carries extra weight for this particular
step:** `AU_XDD` now sits INSIDE the `nmd_const` fixed point, so a second run reproducing
`au_yhat_nmdem_const` to the last digit is a determinism test of the new recursion, not just of the
report writer.

---

## §6 ⚠ MY OWN ERRORS, BOTH CAUGHT BY INSTRUMENTS RATHER THAN BY READING

1. **`pval` in STEP L2.** `pval` reads the live global `M_`, which above a block's own compile is
   still the **previous** model. Cost one pilot (~2 min). Fixed to `pprod`, which is also
   `build_dbase.m`'s source — so the two encodings of the rent leg now read the **same** file by
   construction, and control **B-C4** (post-compile, where `pval` does work) pins the compiled
   literals to it.
2. ⭐⭐ **THE COMMENT I WROTE ON THE `e7in` LINE ASSERTED THE EXACT OPPOSITE OF THE TRUTH.** It
   read *"e7ok's window is unchanged (e7ok(1) is forced false two lines below anyway)"* — and the
   forcing happens **after** the shift has already consumed `e7ok(1)`. ⛔ **A comment asserting an
   invariant is a falsifiable claim about the code, and this one was false the moment it was
   written.** Check H refuted it in two seconds, on the single diagnosis kill clause 1 allowed.
   The replacement comment carries the measurement instead of the reasoning.

⭑ **Controls:** L2-C6 was **INVERTED, not deleted** — it still asserts `chi_csup`/`s_crent` are
non-zero, now because a zero would make this a leg production does *not* have. L2-C7 (panel length)
and B-C4 (three-way coefficient pin) are new. Check T's three new claims are pinned with the
measurements behind them (`max|AU_K_DW_G| = 0.0039`, `|AU_K_DW_USE| = 0.0059`,
`|AU_YHAT_DW_GAP| = 0.0381` — all O(1e-2), so fraction-class).

⭐ **And item A's "live obligation" dissolved on inspection rather than being carried forward.**
The negative control was expected to go inert once B landed. It does not: post-B the histories
carry the rent once and the perturbation makes `AU_DLN_C` carry it twice, so the same seven rows
break by the same one-rent-leg discrepancy. **Checked, not assumed**, and the docstring now says so.
