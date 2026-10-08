<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: 2e55f7e | flags:  | written: 2026-10-08 -->
# SCOPE: DB5.6 — the real-wage leg from the employment hat to the employment target (R198)

Written 2026-10-08 after DB1.4 landed (§1.-754), BEFORE any build. Purpose: say exactly what the row is, re-measure its test on the new
record, and put the one decision it needs to the principal.

## 1. What exists today (the live model, blob 8234b53d3a93) `[stated]`
- The employment host error-corrects to `AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT` (`consumption_joint.mod:2537`).
- The real-wage leg lives INSIDE the live law of the belief hat, written at the JOINT level by `auspac/model/apply_live_n_target.m`
  (legs `ygap_rw`, rows N1.14b/N1.15, R92):
  `AU_N_HAT = 0.743*AU_N_HAT(-1) + [(1-θ_h)*0.257*AU_Y_GAP(-1) + au_n_rw*AU_RW_L(-1)] + pop leg` (`:2549`), with
  `au_n_rw = -au_ces_sigma*(1-au_n_hat_rho) = -0.1379` DERIVED (`:2157`; σ = 0.5366). So the real wage reaches the target through an
  AR(0.743) state, lagged one quarter, with long-run elasticity −σ but arriving with the hat's persistence.
- The block's belief VAR equation for `AU_N_HAT` (the expectation companion, `employment.mod:255`) has NO real-wage leg (`AU_RW_L` is not
  a member of `esat_n`; the preprocessor refuses it, `employment.mod:248-249`). **Consequence: the minted `h_pac` vectors and the block
  estimation do not read the leg; moving it is a joint-level change that re-mints nothing and re-estimates nothing.** R198's sentence "it
  re-mints the employment hat" is therefore wrong on the mechanism; the HOLD_N switch from DB1.4 stays in place and is inert for this row.
- `build_joint_mce.m:361-363` recognises the live string by EXACT TEXT and writes the MCE form with references (`X_AU_RWREF`); a new live
  form needs its own recognised string there (N4.3's pattern) or the MCE/HY builds fail loudly.
- `AU_RW_L = log W − log PQ_NM − PROD_LAB − const − AU_RW_REB` (`:2732`): the product real wage per efficiency unit, rebased to the launch
  quarter (RW1c), fraction class, as is the target.

## 2. What the class says `[stated: references/wp736.pdf eq. 55; references/ecb-mc.pdf eq. 34]`
FR-BDF: `n*_t = b0 + q_t − ē_t − h_t − σ(w̃_t − pQ_t − ē_t − h_t)`, σ = 0.53 — the real wage is a CONTEMPORANEOUS LEVEL term of the
target with the CES elasticity, no AR state between them. ECB-MC: `n*_t = mc + log(1−α) + y_t − w_t` (unit elasticity, contemporaneous).
AUSPAC's σ = 0.5366 is already the class value. The row's form: `AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT − au_ces_sigma*AU_RW_L`,
with the hat's live law losing its `au_n_rw` leg (the gap leg and the population leg stay). Contemporaneous as the class; `AU_RW_L(-1)`
is the fallback only if the backward solver's simultaneous block objects, and that would be disclosed.

## 3. The test, re-measured on the new record (R0, the DB5.1 instrument's dumps) `[stated]`
R198's purpose test was "the eps_s unemployment second-lobe/first-lobe ratio 1.41 → below 0.71", measured on the pre-DB1.4 record as
|dU(h16)|/dU(h8) = 0.607/0.430 (h = quarters after launch; `evidence/db5/eps_s_ugap_R0.md`).

| record | dU path h1..h17 (pp) | lobe extrema | DB5.1 statistic |
|---|---|---|---|
| 3ccc44b8 (before DB1.4) | +0.05 +0.19 +0.35 +0.44 +0.46 +0.43 +0.42 +0.43 +0.43 +0.38 +0.25 +0.04 −0.20 −0.41 −0.55 −0.61 −0.59 | +0.46 @h5, −0.61 @h16: ratio **1.33** | 0.607/0.430 = **1.41** |
| 8234b53d (now) | +0.05 +0.18 +0.32 +0.35 +0.25 +0.06 −0.09 −0.14 −0.08 +0.04 +0.14 +0.16 +0.08 −0.05 −0.18 −0.26 −0.25 | +0.35 @h4, −0.26 @h16: ratio **0.73** | h8 is NEGATIVE (−0.14): undefined |

DB1.4 removed most of the opposed lobe on its own (the hat's `dl` expectation no longer accumulates the real-wage swing), and the path is
now three-lobed. **R198's bar (0.71) is met to within 0.02 by the control before DB5.6 exists, and its named statistic no longer has a
sign.** A bar the control already passes measures nothing (memory: calibrate a bar on its control). The row cannot be built on R198's
test as written; the principal must re-state it or park the row. The class-form argument (§2) stands independently of the ratio: the
charter is "features, not results".

## 4. What the row would do, and what it must pre-register
- **Build:** `apply_live_n_target.m` gains legs `ygap_rwT` (the hat without `au_n_rw`; the target with `− au_ces_sigma*AU_RW_L`);
  `build_joint.m` default; `build_joint_mce.m` recognises the new string with `X_AU_RWREF` on the target term; `au_n_rw` retired from the
  live model (Check J/MJ ratchets: a parameter leaving the zero set is a visible event). Nothing in any block file moves; HOLD_N stays.
- **Pairing, disclosed:** the target term has no expectation component (`AU_RW_L` is not a companion member), the (2c) class: the EC
  acts on it, the expectation does not forecast it. Adding `AU_RW_L` to `esat_n` would change what AUSPAC's expectations ARE and is not
  this row.
- **Reachable shocks:** every arm that moves the product real wage: eps_pQ_nm (the price shock lowers the real wage → the target RISES
  immediately — this is row 12.7's kill mechanism, §1.-450: five D3 signs lost, four on eps_pQ_nm, when the leg entered the hat; the
  contemporaneous form is FASTER, so eps_pQ_nm cells are the first-named D3 risk), eps_s, eps_g, eps_i, eps_wdr, eps_eff_bar, eps_tp,
  the cost-push comparator family. Named cells: eps_pQ_nm unemployment (SPLIT), GDP (AGREE−), dwelling (AGREE−), policy rate (AGREE+),
  RER (AGREE+); eps_s unemployment (AGREE+, class +0.353, now +0.353/+0.427/+0.350); eps_g and eps_i unemployment (R198's side
  conditions); every D2 banded cell for a new OUTSIDE.
- **C-Q1 REPORTED** (the hat's launch value and the target's launch distance change: the hat loses its accumulated real-wage state and the
  target gains −σ·AU_RW_L, which RW1c rebases to ~0 at launch), as for R195. The launch unemployment swing (now +0.78 pp) is re-read.
- **Stops:** D1–D5 by reference; D3 no NEW sign loss (eps_pQ_nm named); no new D2 OUTSIDE; mini; the landing battery DB5L1 — then ONE
  T3 phase close covers DB1.4 and DB5.6 together (the SCN S8 finding and the full comparator re-run), instead of two.
- **Chain:** the DB1.4b pattern (clone → T0 reads → read (a) → live → mini → battery → exhibits), about 3 h of MATLAB plus the T3 close.

## 5. The decision owed (asked 2026-10-08)
R198's test must be re-stated or the row parked. Recommended: build as a class-form row with the purpose test re-stated as the opposed-lobe
ratio (|most negative dU| / |first positive peak|, h1..h40, R0) **≤ 0.50**, which the control FAILS at 0.73, plus R198's side conditions
unchanged; MCE/HY eps_s unemployment must keep the class sign. The alternatives: a non-regression test only (ratio ≤ 0.73), or PARK with
the remaining lobe disclosed (line 4 of KNOWN_LIMITATIONS §3 already carries the opposed lobe).
