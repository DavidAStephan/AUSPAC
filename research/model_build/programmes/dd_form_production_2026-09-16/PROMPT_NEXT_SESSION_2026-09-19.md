# SESSION PROMPT — dd-form Phase N2: the MCE labour/potential block
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod). THIS DOCUMENT'S CLAIMS ARE AGAINST THE dd-form TWIN:
     dd_twin/model/consumption_joint.mod 8a0a94e621fc (the reverted L106A state). -->

**Written for:** the session that picks this up cold. Read §§1–3 before proposing anything; §4 is what not to
re-chase; §5 is the work.

---

## 1. V0 — verify every line before relying on it

| item | value at writing | verify with |
|---|---|---|
| model of record | `consumption_joint.mod` **8a0a94e621fc**, `consumption_joint_mce.mod` **5be5cc794370** | `shasum dd_twin/model/consumption_joint*.mod` |
| D0 | **OPEN — 383 standing, no new failure** (L106A's pin, T=200) | `python3 dd_twin/aux/check_lr_neutrality.py` |
| last SCORED battery | **`L106A`** (§1.-473). Next tag **`L107A`** | `ls dd_twin/*.done` |
| guards | only **Check Z 52** and **Check Q 30 hard-stale** — the by-design pair | `zsh dd_twin/aux/run_guard_sweep.sh` |
| tree | **dirty, nothing committed.** Two default-OFF switches + one guard change (§1.-477) + docs | `git status --short` |
| `dynare/` | **untouched, read-only** | `git status --short dynare/` |

⚠ **Two switches are in the tree and BOTH DEFAULT OFF.** `DD_TWIN_UREF_MULT` (`pf_uref_twin.m`, §1.-481) and
`DD_TWIN_WAGE_SLACK=ecbmc` (`build_joint_mce.m`, §1.-483). Byte-identity at default is **verified** for both.
⚠⚠ **`consumption_joint_mce.mod` is GENERATED.** It was regenerated at defaults at the end of the session, but a
probe run with a switch set **rewrites it** — always check its sha1 before trusting a read of it.

⚠ **`run_mini.sh` `rm -f`s `dd_twin/probes/lr_neutrality_report.txt`.** **Archive it before any mini run**, or D0
silently reads NOT MEASURED afterwards.

---

## 2. THE BLOCKER, stated precisely

**On a permanent supply arm, MCE absorbs the shock as unemployment and lower participation instead of employment.**

`eps_pop_bar_B` (population +1 %), L106A, the status quo:

| object | R0 | HY | **MCE** |
|---|---|---|---|
| `AU_N` | 1.0069 | 1.0070 | **0.9376** |
| `AU_U_GAP` | −0.0046 | −0.0046 | **+0.0421** |
| `AU_LFP_GAP` | +0.0046 | +0.0046 | **−0.0406** |
| `AU_KB_NM` | 1.1198 | 1.0393 | **1.6256** |
| `AU_RW_L` | −0.0060 | −0.0058 | **−1.2163** |

`AU_U_GAP` **+0.0467** and `AU_LFP_GAP` **−0.0452** are near-equal and opposite. **R0 and HY get this right**, so it
is **MCE-specific** and it is **not** the wage block or the reference machinery (both tested — §4).

**Why it matters now:** the anchor was *masking* it. Remove the anchor and it goes +0.0421 → **+0.0765** and breaks
11 supply-arm rows (§1.-484). So the best wage fix available is blocked on this.

---

## 3. What is established (all measured, all in the register)

- **§1.-475** the debt rule is innocent — `AU_W_G_GAP = 8.37·AU_Y_GAP`, R² 0.95, ~0 intercept; the fiscal block is
  byte-identical across regimes so no coefficient can cause a 33× regime gap.
- **§1.-476** both sides of the wage block's **×52.70** gearing are **LOCKED** (`au_ecm_pac_w` = a CLAUDE.md closed
  item; `au_w_kappa` = a Tier-3 Leg D pinned normalisation). No wage coefficient is available.
- **§1.-479/§1.-480** the MCE **no-shock baseline is not flat where R70 reads it**: `X_AU_UREF` tracks `AU_U_GAP` to
  1.7e−07 pp early and diverges to −0.2377 pp at Q200. Two horizons prove it is a **terminal** artefact —
  T=200@Q200 and T=100@Q100 agree to **0.04 %** at calendar quarters 100 apart.
- **§1.-484** the reference is a **family of three** (`X_AU_UREF`, `X_AU_DEMREF`, `X_AU_RWREF`) from one drive-off
  solve (`pf_uref_twin.m:68`); **all three carry the mismatch** and `m=2` cleans them **3.9–6.2×**.
- **§1.-483** **ECB-MC's wage-slack form works**: `AU_PV_U = (1−β_w)·au_pvu_live·AU_U_GAP(-1)/100` — a current
  lagged gap, no PV, no anchor, no reference. Baseline **106× flatter**; the mini **heals both MCE LR3 real-wage
  rows** (`eps_c` −0.0786 → **+0.0010**, `eps_s` +0.0465 → **+0.0009**) with **R0/HY 119/119 byte-identical**.
  ⚠ Cost: **11 new supply-arm failures** — §2's blocker, unmasked.

---

## 4. ⛔ DO NOT RE-CHASE — measured negatives, each with a register entry

| ruled out | why | §  |
|---|---|---|
| the debt rule / `AU_W_G_GAP` as a defect | an innocent ×8.37 amplifier | §1.-475 |
| any **wage coefficient** | both sides of the gearing locked | §1.-476 |
| a **faster anchor** (`rho` 0.995 → 0.9885) | measured **ADVERSE**; reverted | §1.-477 |
| a **constant reference offset** | opposite-signed across arms; +0.10 pp diverges | §1.-478 |
| **deleting the reference** (naive production port) | u-gap swings **3.7 pp**, §1.-334's spiral reproduced; **vindicates ROW 10.2r** | §1.-482 |
| `m=2` **as a fix for the supply arms** | 118 rows move, **zero verdicts flip** | §1.-485 |

⚠ **`m=2` is NOT ruled out as a fix for the reference family** — it cleans all three 4–6×. It is ruled out only as
an explanation of the supply-arm cost.

---

## 5. THE WORK, in order

**N2.2j — attribute the MCE supply-arm labour split.** Why does MCE put a permanent population increase into
unemployment and participation instead of employment, when R0/HY do not?

- ⭐ **Use the channel-switch idiom** (`dd_twin/probes/n22a_channel_switches.m`, §1.-474): post-compile parameter
  switches on `M_.params`, **no rebuild, no battery**. ⚠ **N2.2a measured `eps_s`/`eps_tp`/`eps_c` only — the
  SUPPLY arms were never measured.** That is the gap.
- Candidates with a prior: `au_phi_lfp` (Okun/participation — ⚠ §1.-474 found it **stabilising**, do not weaken it
  blindly), `au_ces_alpha` (capital in potential — `AU_KB_NM` overshoots to **1.63**), `sigma_nm_w` (user cost →
  investment target), `au_nlive` (ROW 10.2m's MCE-only **live employment target**, `consumption_joint_mce.mod:2225`).
- Objects to print: `AU_N`, `AU_U_GAP`, `AU_LFP_GAP`, `AU_H_GAP`, `AU_KB_NM`, `AU_YSTAR_L`, `AU_RW_L`.
- ⚠ Each switch needs **its own no-shock reference** re-solved (§1.-474), and the **gap**-object drift check, not
  the level one — a level check measures BGP growth and fires on its own control.

**Then, conditional on N2.2j:** if the split is attributed and fixable, re-run the ECB-MC mini (`N22G`'s exact arm
set) and check the 11 supply-arm rows heal. If they do, **N2.2g is the landing candidate** and needs
`run_step_fast.sh L107A` — which needs a reboot first (FB.6; swap was ~2.6 GB at session end).

**Owed if N2.2g ever lands:** Check T / `find_dead_names` adjudication (`AU_PV_ANCHOR_U` and `X_AU_UREF` become
unread by the PV); `pf_uref_twin.m:3-5`'s comment is **false as measured** and must be corrected either way
(Check E class).

---

## 6. ⚠ Standing lessons that bit repeatedly this session — read these

1. ⭐⭐⭐ **Predict nothing from one equation.** Three pre-registered predictions failed the same way — reasoning
   about one equation while holding a GE model still (§1.-477, §1.-478, §1.-482). Use algebra to choose **what to
   measure**, never the outcome. See `feedback_predict_nothing_from_one_equation`.
2. ⭐⭐⭐ **A measured contamination next to a failure is not its cause.** §1.-475, §1.-482 and §1.-485 all turned
   on this. Mark it `[inferred]` until a direct test runs.
3. ⭐⭐ **Design a control that MUST be unchanged.** R0/HY byte-identity (119/119, twice) is what made both a
   negative (§1.-477) and a positive (§1.-483) attributable.
4. ⭐⭐ **Look for the switch before writing an apply script.** `X_AU_UREF` is a varexo, so zeroing it tested an
   entire design option for one solve (§1.-482).
5. ⚠ **Read what the run printed before the crash dump.** Four MATLAB "crashes" were my own errors; `-batch` dies
   inside `mnPrintErrorMessage` and the dump reads as a pthread fault (§1.-478).
6. ⚠ **A deviation identity is not a level identity** (§1.-483) — and check a new prediction against **your own
   earlier measurements** before registering it (§1.-481's P3).
