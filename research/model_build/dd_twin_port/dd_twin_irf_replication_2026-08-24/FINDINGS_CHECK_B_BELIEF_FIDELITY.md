# FINDINGS — CHECK B, the belief-layer fidelity measure (M2)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

Instrument `dd_twin/aux/check_belief_fidelity.py`, ratchet `dd_twin/aux/belief_fidelity_pin.txt`.
MATLAB-free. **No model change: twin `6bedf259de8e`, TOTALGAP 99, DEFECT 25.**

## §0 WHY IT EXISTS — the metric that moved the wrong way

M2 ports the belief layer and **nothing scored it**. `TOTALGAP` could not, and this was measured,
not argued (`DECISION_RULE_M2.md` §11/§13.1): a business-investment belief vector was made
**substantially more like production's** — `ib_hat` absent → **0.97×**, `u_gap` 1.92 → **1.16×**,
`i_gap` 1.58 → **1.06×**, the accelerator's sign repaired — while **DEFECT went 25 → 29 and TOTALGAP
99 → 102**, and across **three** distinct belief vectors **not one** new DEFECT was a leg of the
block being ported. ⭑ **A metric that moves the wrong way when fidelity improves cannot drive the
work.** Check B measures the thing M2 actually changes.

## §1 WHAT IT MEASURES
Production REGIME=0's PAC expectations are **frozen literals** — `h_pac_<blk>_var_<state>_lag_k`
times the live state. The twin's joint model reaches the same applied form through Design II
components, so its **effective** loading on a state is `Σ_j w_j · h_j(state)`, where `w_j` is the
component's weight in the host equation (`au_c_tw_*`, `sigma_nm_w`, …). Check B computes that and
compares it against production's literal, **state by state, with no simulation involved.**

⚠ **Unit bridges are declared and derived, never assumed.** `u_gap` is *fraction* in production and
*percent* in the twin ⇒ `×100`. `rKB_hat` is `uc_k_gap/uc_k_ss` while `AU_RKB_GAP` is percent-per-
quarter, and `sigma_nm_w = −sigma_nm/uc_k_ss` reproduces production's term **only if**
`AU_RKB_GAP = uc_k_ss·rKB_hat` ⇒ the bridge is **`×uc_k_ss`, never `×100`** (the P67C bridge,
§1.-163; getting it wrong is a 40× error). ⭑ **Every bridge is positive, so a wrong bridge can move
a magnitude but can NEVER create or remove a sign disagreement** — which is why sign is the robust
reading and magnitude is the qualified one.

## §2 ⛔⭑⭑⭑ THE HEADLINE — 45.6 % PRESENT, **7.2 % REPRODUCED**

| block | states present | **REPRODUCED** | sign | missing |
|---|---|---|---|---|
| `pac_c` consumption | 92.7 % | **21.8 %** | 6/6 | 7 |
| `pac_pQ_nm` | 61.8 % | **0.0 %** | 4/5 | 11 |
| `pac_n_nm` | 14.9 % | **14.9 %** | 1/1 | 7 |
| `pac_ib_nm` | 5.3 % | **5.3 %** | 1/1 | 12 |
| `pac_ih` | 1.1 % | **1.1 %** | 1/1 | 11 |
| `pac_ib_m` mining | **97.6 %** | **0.0 %** | **0/1** | 3 |
| **MEAN** | **45.6 %** | **7.2 %** | **13/15** | 51 |

⭑⭑⭑ **THE TWO COLUMNS ARE DIFFERENT CLAIMS AND ARE NEVER SUMMED** — §1.-171(3)'s ruling ("an
equation being PRESENT and production being REPRODUCED are different claims") applied to
coefficients. **Mining is the proof: 97.6 % present, 0.0 % reproduced.**
⚠ **I built the first version of this instrument reporting only "weight carried" and it scored
mining at 97.6 %.** Reading the output caught it. The split is the fix, and it is why the summary
prints the warning under the table.

⭑ **7.2 % is strikingly close to COVERAGE's 6.9 %** (§1.-171) — two independent instruments, one
counting equations and one counting coefficients, landing in the same place.

## §3 ⛔ THE DEFECT IT FOUND ON ITS FIRST RUN — mining's belief channel is DEAD
`h_pac_mining_var_AU_IB_M_O_lag_1 = 0` **exactly**, against production's
`h_pac_ib_m_var_ib_m_hat_lag_1 = −0.126900` — **97.6 % of that block's entire expectation weight.**
The twin's mining PAC expectation is a **constant only**: `pac_expectation_pac_mining =
h_pac_mining_constant + 0·AU_IB_M_O(-1)`.
⭑⭑⭑ **This is exactly Check J's class — "wired, passes every gate, multiplied by zero" — living in
the twin's belief layer, where Check J does not look** (it sweeps *production's* frozen vectors).
**Check B FAILS on it, and should**, in the same way Check Z fails on open DEFECTs: read the finding,
not the word.
⭑ A second, softer case: **`pac_pQ_nm` carries five of production's states and loads them at
~0.00–0.01× production** (`pi_w_gap` 0.000004 against 0.053387). Present, signed 4/5, and
effectively weightless.

## §4 THE RATCHET AND ITS CONTROLS
`belief_fidelity_pin.txt` pins **REPRODUCED %** and **sign agreement** per block; both are monotone
non-decreasing. Three negative controls (bogus host / real host / bogus component) plus **two
ratchet controls demonstrated firing**: a raised REPRODUCED pin and a raised sign-agreement pin both
produce the expected failure.
⚠⚠ **A FALSE POSITIVE IN MY OWN GUARD, FOUND BY THE CONTROL RUN AND FIXED:** the pin first stored
4 decimals, so `ih` reported *"REPRODUCED weight FELL 1.13% → 1.13%"* — the guard firing on its own
rounding. **A guard with false positives is worse than none.** The pin now stores 10 decimals and
the tolerance is 1e-8 pp.

## §5 STATED LIMITS
1. **A loading is not a variance contribution** — Check J's own limit. A state with a small `h` and
   a large, persistent variance can matter more than its ratio says.
2. **Ratios are unstable where production's own `h` is ≈ 0.** Anything under `|h| < 1e-4` is printed
   but excluded from the score, and the exclusion is visible.
3. **It scores the VECTOR, not the MODEL.** A perfect score means the twin's agents forecast as
   production's do. It says nothing about the live equations they feed — and §13.1 measured that
   those can diverge, which is the whole reason this instrument exists.
4. **`AUX_DIFF_10` and `AU_HD_GAP` report as `EXTRA`** — twin states with no production counterpart
   in that block. They are shown, never scored, and never silently dropped.
