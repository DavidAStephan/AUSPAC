<!-- model-sha1: 1d0855151442ce9947aee17108b34c2d2f02c98f | repo-head: 0e6cae4e | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# FINDINGS — `beta_uip`: the question was mis-specified

**RULING: C4 — `beta_uip` stays 0.92, recorded as calibrated-disclosed. No model parameter or
equation changed.** Not for the reason the scoping document anticipated ("on no AU evidence"), but
because the comparison that motivated the item sets AUSPAC's *forward* regime against the family's
*backward* device, and the ECB number it compares against carries no information.

Tree left DIRTY. Two files: `.githooks/pre-commit` (new Check K, §5) and the new tracked diagnostic
`dynare/diagnostics/beta_uip_irf_sweep.m`. `au_pac.mod` is **untouched** (verified: empty `git diff`).

---

## 1. Three independent grounds for C4

### G1 — Object mismatch: `alpha_s` is the family's BACKWARD device `[stated]`

- ECB-BASE eq **B.60** lives in the **Wapro** (wage-price-output) two-country satellite. Its
  estimate is in **Table D.16, "Wapro Parameters"** — *not* "Table B.4" as the scoping document
  cites. (`ecb-base.pdf`, text line 4996 of the extracted layout.)
- ECB-BASE's **core** FX block (eq 34–38, §3.1) has **no lead of `s` at all**:
  `q_t = q̄_t + α(r^f_t − r_t)`, estimated as eq 38 with `β1=1, β2=−1, β4=−β3` **imposed**
  (Table D.11: `β3 = −0.042`, st. err. 0.008).
- ECB-**(RE)BASE** WP2965 §2.1.3 eq (10) — the family's **forward** FX, and the direct analogue of
  AUSPAC REGIME 1/2 — is **pure, undamped UIP**: `i_t = i^F_t + E_t(s_{t+1} − s_t)`. No `alpha_s`,
  no trend damping. Their Table 1 marks "Exchange rate / UIP" ✓ under *Backward with financial and
  UIP MCE*, *Hybrid MCE* and *Full MCE*. Even the asset-purchase augmentation (eq 28) only adds a
  term-premium wedge to the LHS; the expectation stays undamped.
- AUSPAC **REGIME=2** (financial forward, real backward — `au_pac.mod:60-67`) **is** RE-BASE's
  "Backward with financial and UIP MCE" setting.

⇒ The comparator for `beta_uip` is RE-BASE's undamped UIP, not the backward satellite's damping.
`alpha_s` damps an expectation in the regime where AUSPAC uses the belief-VAR PV literal instead.

### G2 — `alpha_s = 0.0912` is ECB's PRIOR, not an estimate `[stated]`

Table D.16, the table's only exchange-rate row:

| | prior dist. | prior mean | prior s.d. | posterior mode | posterior s.d. |
|---|---|---|---|---|---|
| `α_s` | beta | 0.100 | 0.050 | **0.0912** | **0.0584** |

The mode moved **0.18 prior s.d.**, and the posterior s.d. **exceeds the prior s.d.** That is the
signature of a parameter the likelihood does not identify. Contrast identified rows in the *same*
table: `ρŷ` 0.200±0.100 → 0.5548±**0.0187** (3.5 prior s.d., s.d. shrank 5×); `βππC` 0.800±0.100 →
0.8127±**0.0115** (s.d. shrank 9×).

⇒ There is nothing to import. This is the same pattern the belief-VAR re-read hit
(9 of 17 companion "posteriors" were the prior).

### G3 — `beta_uip` does not mean what the comparison assumed `[stated, measured]`

The recursion is **normalised**: `pv = (1−b)·d + b·pv(+1)` ⇒ `pv = (1−b)·Σ_j b^j E_t d_{t+j}` — a
discounted **average**, not a sum. The forward branch prices `s_gap = −alpha_s_uip·pv` with **no
`rho_s` lag** (`au_pac.mod:3579`). Two consequences:

- **P1.** For a **permanent** differential, `pv = d` for *any* `b`. `beta_uip` sets **no** long-run
  FX gain.
- **P2.** For a **decaying** differential, `pv/d = (1−b)/(1−b·ρ_d)`, which is **decreasing** in `b`.
  **Lowering `beta_uip` AMPLIFIES the FX response.**

Measured — `dynare/diagnostics/beta_uip_irf_sweep.m`, 100bp `eps_i`, moving 0.92 → 0.0912:

| regime | `s_gap` trough @0.92 | @0.0912 | ratio |
|---|---|---|---|
| HYBRID | −0.3220 % | **−0.5663 %** | **1.76×** |
| full-MCE | −0.6345 % | **−0.8295 %** | **1.31×** |

and the realised `pv/d(0)` tracks the analytic `(1−b)/(1−b·ρ_d)` across the whole grid (exactly, to
4 dp, in full-MCE at the live value).

**Reconciliation `[stated]`.** At `beta_uip = 0.92` the sweep reproduces the committed gate reports
exactly: HYBRID `s_gap` peak **−0.3220** (`gates/check_bk_report.txt`); full-MCE **−0.6345**,
`pi_au` **−0.1186**, `pi_w` **−0.3766** (`gates/check_bk_report_regime1.txt`). An earlier draft of
the harness was 9× high — it applied the gates' one-std→100bp *rescale* as the shock itself; caught
by this reconciliation, which is why the check is written into the script.

Also: **`beta_uip → 1` does not approach pure UIP — it kills the channel.** At 0.99 the HYBRID
impact is −0.0169 % (vs −0.2366 % at 0.92), because the `(1−b)` prefactor → 0.

⇒ "0.92 vs 0.0912" cannot be read as "AUSPAC is 10× too forward-looking". Adopting 0.0912 would
nearly double the monetary FX response in HYBRID.

---

## 2. The scoping document's TRAP note is half right

**Right:** setting `beta_uip = 0.0912` would be wrong.
**Wrong:** the stated reason. The mapping is *not* ill-defined. Solving B.60 forward under ECB's
own UIP condition gives

```
ŝ_t = −Σ_j α_s^j E_t d_{t+j}
```

so **`α_s` IS a geometric discount on the expected interest-differential path — the same object
class as `beta_uip`**, and the two are directly comparable in *shape*. What genuinely differs is
*scale*: ECB-BASE's coefficient on the sum is 1 (arbitrage), AUSPAC's is `alpha_s_uip·(1−beta_uip)`.
The honest `α_s` analogue is therefore **the pair**, never `beta_uip` alone — which is why a
candidate that moves `beta_uip` and holds `alpha_s_uip` fixed changes forward-lookingness and gain
together, and why G3's amplification is not a paradox.

## 3. What IS comparable: the permanent-differential gain

By P1 this is the `beta_uip`-invariant object, hence the only one comparable across
parameterisations. In consistent decimal/decimal units:

| model | permanent gain | source |
|---|---|---|
| ECB-BASE Wapro (B.60) | `1/(1−0.0912)` = **1.10** | Table D.16 |
| **AUSPAC, UIP leg alone** | `alpha_s_uip/0.01` = **1.85** | `au_pac.mod:1511` |
| ECB-BASE core (eq 38) | **4.2** | Table D.11, `β4 = 0.042` |
| AUSPAC, both legs | ≈ **4.3** | register §1.-37 addendum `[cited]` |

AUSPAC is **bracketed by the family** on the object that is actually comparable, and its total
matches ECB-BASE's core equation. The FX gain is right. Only the horizon profile was ever in
question — and for that the family supplies no usable number.

## 4. No constraint binds — the deferral was never blocked by one

| constraint (doc §3, expected binding order) | verdict |
|---|---|
| 1. MCE nominal wall | **does not bind.** `pi_au` −0.1186 → −0.1239 at the extreme vs the 0.15 bound; headroom 20.9% → 17.4%. Thins, never breaks. `pi_w` −0.3766 → −0.3845 vs 0.50. **Hypothesis refuted.** |
| 2. `irf_ok` magnitudes | **does not bind.** max \|`s_gap`\| = 0.8295 vs the 5.0 bound. |
| 3. determinacy | **does not bind** — BK holds 0.0912–0.99 `[prior work, beta_uip_sweep.m]`. |

The item was deferred three times on a determinacy argument the previous pass retracted; the
economic constraints that retraction pointed to do not bind either. There was never a constraint —
there was a mis-specified question.

⚠ **The scoping document's own figure is stale.** It quotes full-MCE `pi_au` peak −0.1258 (≈16%
headroom); the live report says **−0.1186** (20.9%).

---

## 5. ★★ NEW DEFECT, FOUND AND CLOSED — the PV discount factors are duplicated and were unguarded

`dynare/aux/build_pv_var.m:28` re-declares its **own copies**
`beta_c = 0.95; beta_w = 0.98; kappa_10 = 0.97; beta_uip = 0.92;` and mints the `PVMODE==0` VAR-PV
literals from *those*, while `au_pac.mod:1522` declares the parameter the `PVMODE==1` branches read.

**So `beta_uip` reaches production (REGIME=0) after all** — indirectly, baked into the literal
coefficients at `au_pac.mod:3500`. The scoping document and the register both treat it as
forward-regime-only. That is wrong, and it matters: it is the difference between "this parameter
cannot affect the shipped model" and "it can, silently".

**Nothing guarded the duplication.** Check D hashes the literal against its own pin, so editing
`beta_uip` in `au_pac.mod` alone leaves the literal matching its pin and every guard silent — the
backward branch keeps pricing 0.92 while the forward branches price the new value. That is a
**silent branch asymmetry: the defect class M7 was opened to remove.** Tier-3 Leg C is a
paste-integrity hash and never reads either `beta_uip`.

**Verified `[stated]`:** perturbing `beta_uip` 0.92 → 0.75 in `au_pac.mod` and running the full hook
`--check-all` produced **zero** failures before Check K.

**Closed by Check K** (`.githooks/pre-commit`), written in Check C's existing mint-input-drift
idiom and covering all four betas. Verified both directions:

- clean tree → `belief-sync fast checks PASS`
- `beta_uip` 0.92 → 0.75 → `BLOCKED (1 desync)`, naming both values, both branches, and the
  three-command regeneration fix.

`au_pac.mod` restored; `git diff` empty.

---

## 6. Disposition of C1–C4

- **C1** (damped forward UIP, the B.60 analogue) — **REJECTED.** It implements the family's
  *backward* device inside AUSPAC's *forward* regime (G1), calibrated to a prior (G2). Its anchor
  would be the trend differential, which is identically zero in gap space, so it degenerates to C2.
- **C2** (lower `beta_uip` directly) — **REJECTED.** Measured to *amplify* rather than damp (G3),
  and no target value has empirical support.
- **C3** (adopt ECB-BASE's core eq 38, no lead) — **REJECTED as a change, because it is not one.**
  AUSPAC **already implements eq 38 in both branches**: `lambda_ppp` is the `β1=1, β2=−1` PPP level
  anchor and `alpha_s_rlong` is the symmetric `β4=−β3` real-rate leg. C3 describes what is already
  there.
- **C4** — **ADOPTED.**

### ★ One untested restriction, deliberately NOT acted on

ECB-BASE eq 37 **ties** the two legs C3 names: `α = 1/(1−θ^k)`. Their own estimate `α = 4.2` implies
`θ^k = 0.762`. AUSPAC's `alpha_s_rlong` (2.0 in decimal/decimal) and `lambda_ppp` (0.0937) are
calibrated **independently** and satisfy no such restriction. This is a real, cheap, open question
and deserves its own ticket — but **do not act on it from here**: `lambda_ppp` was just estimated on
BIS effective rates and `theta_rer_com` corroborated (§1.-37 addendum), and imposing a theoretical
restriction against a significant estimate is the standing 2026-06-14 prohibition.

## 7. Do not re-chase

Add to the closed-negative list: **the AUSPAC-`beta_uip`-vs-ECB-`alpha_s` comparison.** It is an
object mismatch (forward regime vs backward satellite) against an unidentified prior.

If `beta_uip` is ever revisited, the question must be posed as *"what is the right effective horizon
for capitalising the expected AU–US policy-rate differential?"* — with the `(1−b)` normalisation and
P1/P2 stated up front, and with **RE-BASE eq 10 as the comparator, not B.60**.

## 8. Reproduce

```
matlab -sd dynare -batch "beta_uip_irf_sweep"      # -> diagnostics/beta_uip_irf_sweep_report.txt
matlab -sd dynare -batch "beta_uip_sweep"          # determinacy curve (prior pass)
python3 .githooks/pre-commit --check-all           # Check K
```

⚠ `dynare/diagnostics/beta_uip_irf_sweep_report.txt` is caught by the blanket `*.txt` rule at
`.gitignore:19`; its 24 tracked siblings were force-added, so it needs `git add -f`.
