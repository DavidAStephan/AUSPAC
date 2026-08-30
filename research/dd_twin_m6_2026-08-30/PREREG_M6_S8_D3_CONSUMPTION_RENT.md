# PRE-REGISTRATION — **D3: the consumption rent leg in `AU_DLN_C`**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 663 | mod_sha1 23a8a7a13680 (D2 sealed) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Driver: `NEW_SESSION_PROMPT.md` §3 row **D3**. Method: `DEEP_PUSH_dd_twin_M6_STAGE8.md` §5/§6/§10.
Written **before** any edit. Run **alone** — D2 is sealed and this is the session's second
IRF-moving change, so it gets its own battery (⛔ never batch two).

---

## §1 THE OBJECT
`au_pac.mod:2353`:
```
dln_c = (ln_c_level - ln_c_level(-1)) + g_y + chi_csup * s_crent * (yhat_dw_gap - yhat_dw_gap(-1));
```
`chi_csup = 1` (`:1657`, #306) and `s_crent = 0.217552` (`:1649`, #291), **both compiled, neither
zero** `[stated]`. `consumption.mod:706` carries `AU_DLN_C = diff(log(AU_HH_COR));` and no rent term.

`coverage_map_pin.txt:44` (STEP L2) already names this as the **only** thing keeping `dln_c`
`PARTIAL`, and `consumption.m`'s **control L2-C6** already asserts both coefficients non-zero so the
verdict is derived from values rather than read off text. **This step pays a debt the twin itself
booked, with the guard already written.** STEP L2 deliberately did not land it, on G23's doctrine
(*"wiring a live channel into consumption growth MOVES IRFs and does not belong in a port step whose
prediction is that nothing moves"*). This step's prediction is that things move.

---

## §2 ⭐⭐ THE UNIT QUESTION, SETTLED ON **FOUR INDEPENDENT LINES** — the answer is **NO BRIDGE**

This is the seam that has caused repeated 100× errors here, so it is settled before the edit, and
not by convention:

1. ⭐ **Check B carries NO bridge entry for `yhat_dw_gap`.** `check_belief_fidelity.py`'s `BRIDGE`
   dict lists `u_gap`, `s_gap`, `s_gap_lag`, `yhat_us`, `pcom_bar`, `pcom_gap`, `dln_pcom` and
   nothing else. A missing entry means *same unit class on both sides*, and the check is at
   `MEAN(LIVE) 99.9 %` with the **measured `AU_YHAT_DW_GAP ↔ yhat_dw_gap` ratio exactly `1.00`** in
   the `ih`, `n_nm` and `pQ_nm` blocks `[stated]`. A 100× mismatch would print as 100 or 0.01.
2. ⭐ **`belief_core_decl.inc:33` annotates the state itself**: `AU_YHAT_DW_GAP  // b_yhat_dw_gap
   fraction` — generated from the compiled production model by `make_belief_core.py`, not typed.
3. ⭐ **`check_belief_fidelity.py`'s `HOST_BRIDGE` comment names the host class outright**:
   *"pQ_nm is the ONE block of the six whose production host is PERCENT … The other five production
   hosts are log/fraction (`ln_c_level`, …)"*. ⇒ `diff(ln_c_level)` is **FRACTION**, and so is
   `diff(log(AU_HH_COR))`.
4. ⭐ **The twin already ports the identical bracket, unbridged.** `supply.mod:783`
   `AU_K_DW_USE = AU_K_DW_G + au_chi_csup*(AU_YHAT_DW_GAP - AU_YHAT_DW_GAP(-1))` is production's
   `:2527`, and `AU_K_DW_G` is unambiguously FRACTION (`:778` drives it with
   `diff(log(AU_IH)) - au_g_ih/100`).

⚠ **The one loose statement in the existing prose is being tightened, not repeated.**
`consumption.mod:694` says *"UNIT CLASS: FRACTION … where production's `dln_c` is %/q"*. Production's
`dln_c` is **not** uniformly %/q: it is a FRACTION growth plus the **percent constant `g_y = 0.75`**,
and it is only ever consumed as `(dln_c - g_c)`, where the constant cancels identically. That is why
the twin's consumers read `(AU_DLN_C - au_g_c/100)` and why the mapping works — **the `/100` is on
the DRIFT CONSTANT, not on the growth rate.** The rent leg lives on the growth side and takes none.

---

## §3 THE EDIT

`consumption.mod`, one term:
```
AU_DLN_C = diff(log(AU_HH_COR))
         + au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP - AU_YHAT_DW_GAP(-1));
```
`au_chi_csup` and `au_s_crent` are **already live twin parameters** (`supply.mod:294` region) but are
**not declared in `consumption.mod`** — trap 35, so they are declared there and READ from
`model_object.json` by `consumption.m`. ⭑ **Checked against all 663 compiled twin parameter names:
neither has a substring relation in either direction**, so Check D's dangerous short-inside-long
direction is clear before the first compile (D2's lesson, applied without waiting for the guard).

`consumption.m`, the matching history (rule 8 — the `.m` and `.mod` are two encodings of one
equation set): `l2_dc` gains `au_chi_csup*au_s_crent*diff(AU_YHAT_DW_GAP)`.

### §3.1 ⚠ THE ZIMIC SPLIT, DISCLOSED RATHER THAN DISCOVERED LATER
`AU_YHAT_DW_GAP` is **not declared in `consumption.mod`'s own `var`/`varexo` blocks**. It arrives via
`@#include "belief_core_decl.inc"`, and inside this block its law is the core's AR(1)
(`belief_core_eqns.inc:108`). **The core is never cherrypicked** (`consumption.mod:407`), so in the
JOINT model the name resolves to the **live** `supply.mod:898` law driven by `AU_YHAT_NM_DEM`.
⇒ the block compiles against the perceived law and the simulated model reads the live one — the same
split `piQ_phil_rep` is pinned under, and **it is what production does too**: `:2353` reads the live
`yhat_dw_gap` (`:2288`). Stated here so it is a recorded design fact, not a later surprise.

---

## §4 PREDICTIONS

| # | prediction | killed by |
|---|---|---|
| **P1** | the channel is LIVE: **≥1** of 136 legs moves, and the movement is **BROAD** rather than one-shock, because `AU_DLN_C` feeds **five** consumers (`AU_XDD` exports, `AU_B_H` fiscal, `AU_Q_NM_DEM_L`, `AU_QNK`, `AU_YHAT_DOM` supply) | 0 legs move |
| **P2** | **SMALLER than D2**: on history the leg has sd **0.000215 fraction/q = 0.0215 pp/q**, which is **1.3 %** of consumption-growth sd `[stated, from dbase_updated.mat]` | the aggregate `Σ\|twin−cert\|` moves by more than D2's 0.0315 |
| **P3** | ⭐ `param` stays **663**; `endo`/`orig_endo`/`exo` unchanged; `mod_sha1` changes. **Both parameters already exist in the joint model** — this prediction is written the way it is *because* D2's P5 got exactly this wrong. ⚠ `aux` NOT predicted. | any count moves |
| **P4** | **COVERAGE 111 → 112**: `dln_c` `PARTIAL → PORT`, the pin naming the rent leg as its only gap. `UNADJUDICATED` stays 150. | it does not, in which case a **second** difference exists and I adjudicate it from the pin's text, not from the outcome |
| **P5** | the pin's flagged row **`yhat_dom \| AU_YHAT_DOM \| PORT`, recorded as "may be overstated"**, becomes correct with **no further edit** — `AU_YHAT_DOM` reads `(AU_DLN_C − au_g_c/100)`, so it inherits the leg | inspection shows `AU_YHAT_DOM` reads something else |

**NOT predicted:** the direction or size of `TOTALGAP` / `INSIDE` / `DEFECT`. This is a **PORT**, so
default 3.4 applies — a ratchet regression is **disclosed and kept**, never re-pinned (G7).

---

## §5 KILL CLAUSES
1. ⛔ a **gate wall** fails (`PILOT GATE`, BK, SANE magnitude, FX sign, identity residuals) ⇒ REVERT (3.6).
2. ⛔ the port does not land: `|pval − pprod| > 1e-12` on either parameter ⇒ revert.
3. ⛔ either production coefficient is zero (C2) ⇒ the leg does not exist; revert.
4. ⛔ block-check summary **line 2 ≠ 0** (rule 21) — every token below an abort is the previous run's.

---

## §6 CONTROLS — **run before this document was written (rule 20)**

| | asserts | measured now |
|---|---|---|
| **C1** | `au_pac.mod:dln_c` still carries `chi_csup*s_crent`, comments stripped, statement echoed | **found** ⇒ passes |
| **C2** | *(existing L2-C6, kept and re-pointed)* both production coefficients non-zero | 1, 0.217552 ⇒ passes |
| **C3** | the port lands: both twin values equal production's to 1e-12 | to be measured in the run |
| **C4** | the rent bracket **MOVES** (dead-channel guard): `sd(diff(AU_YHAT_DW_GAP)) > 1e-8` | **0.000988** over 131 obs ⇒ passes |
| **C5** | ⭐ **the structural unit-convention guard** — `supply.mod:AU_K_DW_USE` must keep the **same unbridged** `au_chi_csup*(AU_YHAT_DW_GAP − AU_YHAT_DW_GAP(-1))` bracket. The two sites now share ONE unit convention, and if supply ever adds a `/100` there this port is silently inconsistent | **found, unbridged** ⇒ passes |

**Negative controls, RUN and their output read before being written down:**
* **NC-1** — C1's regex asking for `chi_csup*s_cnr` (a real neighbouring parameter): **not found**.
* **NC-2** — C5's regex asking for the `/100`-**bridged** variant of the same bracket: **not found**,
  so C5 discriminates between the two unit conventions rather than matching either.

---

## §6.5 ⚖ AMENDMENT, WRITTEN **BEFORE THE RESULT**, AFTER THE FIRST PILOT FAILED A WALL

**The first pilot run (`DQc2_pilot.log`) returned `PILOT GATE: FAIL` on
`WALL 1 replication worst = 2.265e-02 on AU_U_GAP` (wall 1e-6).** Kill clause 1 says a gate wall
⇒ revert. **I am not reverting yet, and here is the reason, stated before the re-run.**

⭐⭐⭐ **The wall did not fail because the port is wrong. It failed because the edit was
INCOMPLETE, and `supply.m` says so in its own words.** `supply.m:628`:

> *"HISTORY. Read BELOW every input's own write (run-rule 29). **`AU_DLN_C = diff(log(AU_HH_COR))`
> EXACTLY (consumption.mod:706)**, so the consumption leg is built from `AU_HH_COR` …"*

**D3 makes that premise false.** Three downstream `.m` files reconstruct production's `dln_c`
INLINE from `AU_HH_COR` instead of reading `AU_DLN_C`, so their `dbase` histories still encode the
rent-free object while the `.mod` equations now encode the rent-bearing one — the simulated path
and the data path disagree, and WALL 1 is exactly the test for that:

| site | series it builds |
|---|---|
| `supply.m:535` (`b8d`) | `AU_Q_DIV_L` |
| `supply.m:632` (`b82d`) | `AU_Q_NMK_DEM_L` |
| `fiscal.m:127` (`dlnC`) | the `AU_B_H` closed-form accounts |

⇒ **This is run-rule 8 one level out.** The rule says a `.mod` fix without its `.m` replication
costs a battery; the unstated part is that **the `.m` side of one equation can live in FOUR files**,
and only one of them is the equation's own block.

**THE REPAIR, and it is better than patching three copies:** all three sites are downstream of
`consumption` in the pilot order (steps 4c and 7f against step 3), so `dbase.AU_DLN_C` is already
written when they run. They now **read `AU_DLN_C` directly** instead of rebuilding it. That
**removes the duplicated encoding permanently** rather than adding a fourth copy of the rent leg to
keep in sync.

**AMENDED KILL CLAUSE 1:** the wall stands. If `PILOT GATE` is not `ALL PASS` **after** the three
reconstructions read `AU_DLN_C`, D3 is reverted and the failure recorded as the result. What is
withdrawn is only the inference that *this particular* failure condemns the port; what is not
withdrawn is that a failing wall blocks a seal.

**NEW CONTROL D3-C6, added with the repair:** `supply.m` and `fiscal.m` must not reconstruct
consumption growth from `AU_HH_COR` any more. Asserted structurally, in `consumption.m`, by reading
both files with comments stripped and requiring **zero** occurrences of a `diff(log(AU_HH_COR))`-
shaped reconstruction inside a `au_w_c`-weighted demand leg. ⚠ **Its count was run first (rule 20):
before the repair the pattern matches 3 times; a control asserting `== 0` therefore genuinely fires
on today's tree.**

## §6.6 ⚖ SECOND AMENDMENT, ALSO BEFORE THE RESULT — **§6.5's repair was necessary and NOT sufficient**

The second pilot still returned `PILOT GATE: FAIL`, and **`WALL 1 replication worst = 2.265e-02 on
AU_U_GAP` to the same four significant figures**. ⭐ *A number bit-identical across a change that
should have moved it is a diagnosis, not a coincidence*: §6.5's three reconstructions were a real
defect but they are **not what this wall is measuring**.

**The real cause, measured.** Against the sealed `DQB2` baseline every walled series replicates at
**1e-9 to 1e-12** (worst 1.452e-08). After D3 **every one of them degrades to ~1e-4**, uniformly —
`AU_I_GAP` 6.691e-10 → 4.009e-03, `AU_N_LEVEL` 9.832e-12 → 2.671e-04, `AU_U_GAP` 9.844e-10 →
2.265e-02 (which is just `AU_N_LEVEL`'s error through the `×100` in `supply.mod:546`). **A uniform
degradation across unrelated equations is an INITIAL-CONDITION shift, not an equation error.**

`pilot_gate.m:155` starts the replication at
`simul_backward_model(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), …)`, and
`firstobservedperiod` is the **max over every endogenous series' first finite observation**.
Measured in `dbase_updated.mat`:

| series | first finite index, before | after |
|---|---|---|
| `AU_HH_COR` | 0 | 0 |
| `AU_YHAT_DW_GAP` | 1 | 1 |
| **`AU_DLN_C`** | **1** | **2** |

⇒ **the rent term needs `AU_YHAT_DW_GAP` at `t` AND `t−1`, so it costs `AU_DLN_C` one extra leading
NaN, and that moves the whole replication's launch by a quarter.**

**THE FIX:** the rent increment is set to **0 in the single period where it is not computable**,
using this codebase's own standing idiom (`b8d(~isfinite(b8d)) = 0`, `d(~isfinite(d)) = 0`). That
restores `AU_DLN_C`'s original span exactly. ⚠ **Disclosed, not hidden**: it sets one observation,
in a period BEFORE the model can evaluate the equation at all (the simulation starts after
`firstobservedperiod`), and it changes no period the wall or any IRF reads.

**NEW CONTROL D3-C7:** assert `AU_DLN_C`'s first finite index **equals** `diff(log(AU_HH_COR))`'s,
so a future leg that silently shortens the panel fails here instead of surfacing as a uniform
replication degradation nobody can attribute. ⭑ **Run first (rule 20): without the zero-padding the
indices are 2 vs 1, so the control genuinely fires.**

⚠ **KILL CLAUSE 1 STILL STANDS AND IS NOT BEING WEAKENED AGAIN.** This is the second and last
amendment: if `PILOT GATE` is not `ALL PASS` after C7's fix, D3 is reverted and the failure is the
result.

## §7 SEQUENCE
`.mod` + `.m` together → `run_block_check.sh consumption DQc1` (**line 2 first**) → `run_pilot` →
`run_step.sh DQC1` → guard repairs (**T is expected**: the comment block asserting the leg is absent
becomes false and must be rewritten) → `run_step.sh DQC2` to seal → record.
