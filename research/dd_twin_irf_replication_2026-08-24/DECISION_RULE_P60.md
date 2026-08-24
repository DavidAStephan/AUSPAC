# DECISION RULE P60 — STEP 4 under REORDER_RULE_R3: the EMPLOYMENT host speeds and legs, and a target-weight CORRECTION

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P59 ran; §0 finalised from P59's result BEFORE the P60 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2.

## §0 BASELINE = THE P59 TREE — see `FINDINGS_P59.md` §1 (written before this run)

## §1 THE OBJECT — derived from the compiled model (`au_pac.mod:2199`, `:2257`; `model_facts.py`)

Production's non-mining employment host (`:2257`, log level, fraction class — `ln_N = ln_N_star +
ln_n_level`, both logs):

```
diff(ln_n_level_nm) = b0_n*(n_hat(-1) - ln_n_level_nm(-1)) + b1_n*diff(ln_n_level_nm(-1))
                    + b2_n*diff(ln_n_level_nm(-2)) + b3_n*diff(ln_n_level_nm(-3)) + b4_n*(...)   [b4_n = 0]
                    + pac_expectation + (yhat_nm_dem/w_qn_nm)*b5_n
n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y + dln_pop_bar(-1)*a_n_pop
      + (ln_rw_level(-1)/100)*a_n_rw + eps_var_n              [a_n_i = a_n_pi = a_n_u = 0]
```

| production | value | twin | port | derivation |
|---|---|---|---|---|
| `b0_n` | 0.5034 | `au_ecm_pac_n` | **0.5034** | 1:1 (both EC gaps own-unit log) |
| `b1_n` | 0.2391 | `au_n_pac_L1` | **0.2391** | 1:1 |
| `b2_n` | −0.0048 | `au_n_pac_L2` (NEW) on `diff(log(AU_N(-2)))` | **−0.0048** | 1:1 — a second additive lag regressor, never combined with the first (§1.-73) |
| `b3_n` | 0.0201 | `au_n_pac_L3` (NEW) on `diff(log(AU_N(-3)))` | **0.0201** | 1:1 |
| `b5_n` | −0.0231 | `au_n_ygap_sr` (NEW) on `AU_Y_GAP` | `b5_n / w_qn_nm` = **−0.03962** | aggregate→non-mining gap; both fraction (no /100) |
| `au_n_dy` (twin's, on GDP growth) | est. | — | **retired (= 0)** | production has no such leg; the gap leg above is its object |
| `a_n_y` | 0.257 | `a_n_y_w` | `a_n_y / w_qn_nm` = **0.44082** | ⚠ **CORRECTION**: the twin typed 0.257 with "no unit bridge"; production loads `yhat_nm_dem/w_qn_nm`. The `1/w_qn_nm` (1.715×) was missing — the same bridge P55 applied to `a_pQ_y`. READ, not typed |
| `rho_n_aux` | 0.743 | — | **S-3(a)** | target AR (LR gap response 1/(1−ρ) = 3.89× impact); Design II's composite is contemporaneous — the pQ block's S-3(a) class. Sized: the twin's employment gap response is 3.89× too small in the long run, `a_n_y_w` corrected or not |
| `a_n_pop` | 1 | — | **S-3, LICENSED** | §1.-99 KILLED (perceived ρ 0.9863 > the kind-ll ceiling); `UP-employment-pop` licenses tiers 1–3 on `eps_pop_bar` |
| `a_n_rw` | −0.0159 | — | **S-3** | on `AU_RW_L(-1)` (now exists, P58); a kind-ll component whose WALL 6 contribution is predictably marginal (≈ −0.0159 × std 0.03); recorded, not risked |

**The re-mint is called after the port** (§1.-143(5)). `pac.estimate.nls` still fits nothing live
except as a comparator; the natives print under a `comparator` header.

## §2 PREDICTIONS

- **P60-A** chain walls all PASS; `EMPLOYMENT BLOCK: PORTED`. WALL 6 `employment` rows move with the
  re-mint (h scales with EC speed 0.0717 → 0.5034: expect the dd reference and every row to rise
  ≈ 5–7×; verdict IDENTICAL, no new kind-ll component).
- **P60-B** PF PHASE-2 PASS (no number). The EC 7× faster on a stationary gap host — the P56 class
  (pQ 5.26×, PASS), not the §1.-99 class (no near-unit-root component is added).
- **P60-C** Check Z: `employment` 15 → **lower**; the `eps_tot_perm` unemployment DEFECTs (pinned,
  attributed to exports) stay; P54-B's finding — the policy rate 3.8× on `eps_s` because employment
  is unported — moves with it. Every DEFECT names an unlanded block.
- **P60-D** dims: +2 endo (two lag auxiliaries `diff(log(AU_N(-2)))`, `(-3)`), +3 params
  (`au_n_pac_L2`, `au_n_pac_L3`, `au_n_ygap_sr`), `au_n_dy` kept as a name at 0 (Check X S4 zero
  ratchet: adjudicated EXPECTED — production has no GDP-growth leg).
- **P60-E** the corrected `a_n_y_w` moves the monetary unemployment leg toward certified
  (PARITY 1 `u_gap` +0.3334 pp @Q11): magnitude up by ~1.7× at the target, phase earlier.

## §3 KILL CLAUSES (R3 §2): K1, K2, K4, K6. K3 recorded.
