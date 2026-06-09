# AUSPAC Forward-Expectations Re-Alignment to ECB-(RE)BASE — Phased Workplan

**Date:** 2026-06-09
**Companion:** [ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md](ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md) (the diagnosis), memory `reference_ecb_rebase_wp2965`.
**Provenance:** ultracode workflow `wf_f4f9501f-323` (5 grounded investigators → adversarial verifier per lever → synthesis). The verifiers **ran the model live** and corrected several stale doc numbers; those corrections are folded in below and flagged.

---

## 0. Executive summary

AUSPAC's MCE diverges from ECB-(RE)BASE (WP2965) on three axes:
- **D1** — an overly-powerful consumption real-rate Euler channel (`alpha_c_r=-0.95` on `pv_r_lh_gap`, ~19× the permanent-income channel). ECB has *no* direct real-rate Euler term → their MCE dampens; AUSPAC's amplifies.
- **D2** — a non-ECB exchange-rate block (backward inertia `rho_s=0.775`, an un-normalized UIP cumulant loading ~8.4, a commodity term, a GE feedback loop). ECB UIP is the clean one-period jumper.
- **D3** — the core error-correction-target architecture (stationary-gap hybrid-`ll` vs trending-`dl`).

**The single most important live finding (verifier-confirmed on current `main`, 100bp `eps_i`):** the full-MCE failure is **NOT a Blanchard-Kahn rank failure** — full MCE is determinate (`n_exp==nsfwrd==5`, `max|eig|=1.087` in band) yet **IRF-catastrophic** (`s_gap=-99%`, `nfa_gdp=+822%`). The **only** PV flip that blows up is **`pv_i_uip` (UIP/FX)**. Forwarding `pv_i` (long rate), `pv_r_lh_gap` (consumption real rate), `pv_yh` (income), and `pv_u_gap` (unemployment) **all simultaneously** stays bounded — this is **O1** (`-DPVMODE_iuip=0`): `yhat_au -1.43%`, `s_gap -0.37%`, **PASS today, zero code change**.

Consequences that reshape the plan:
1. **The prize (bounded full MCE) is gated by D2 (FX/UIP) alone.** D1 is a *quality* lever (makes the bounded MCE *dampen* rather than merely stay bounded), **not** a determinacy prerequisite.
2. **O1 is the largest bounded selective-MCE achievable now** and is materially richer (more forward) than the shipped O2 — closer to ECB Hybrid MCE.
3. **The success criterion is IRF magnitude + reversion, never the eigenvalue count.** Gating on BK alone ships the −99% model.
4. **Several quoted doc numbers are stale** (O1 was historically `-6.5% FAIL`; full-MCE `yhat` was `-4.1%`). The model has drifted. **Re-baselining is mandatory before any edit.**

**The plan:** P0 re-baseline + resolve the base decision + port the gate harness → P1 institutionalize the corrected rollout ladder and ship O1 → P2 fix D2 (the binding amplifier) to unlock full MCE → P3 fix D1 (consumption) so the unlocked MCE dampens → P4 full-MCE attempt + attribution → P5 belief self-consistency → P6 consolidation. O1/O2 are the ECB-sanctioned ceiling if full MCE refuses to dampen.

---

## 1. THE BASE DECISION (D3) — RESOLVED: PATH A (stay on `main`)

> ### ✅ P0.1 EXECUTED 2026-06-09 → PATH A CONFIRMED (cure holds; NO re-base)
> Ran `eps_g`/`eps_pcom`/`eps_q_us` on current HEAD under REGIME=0 (VAR) and O2 (`dynare/p0_1_nonmon.m`). The non-monetary blow-up is **CURED** — every level-gap variable is single-digit %, matching the post-cure commit messages, vs the documented pre-cure blow-up:
>
> | shock (scaled) | var | pre-cure (BLOWN-UP) | live HEAD (VAR / O2) |
> |---|---|---|---|
> | `eps_g` 1% GDP | `yhat_au` / `ln_Q` | +72.9% / +116.9% | **+0.23% / +0.23%** |
> | `eps_pcom` 10% | `ln_Q` / `s_gap` | +20.8% / −285% | **+4.00% / −5.41%** |
> | `eps_q_us` 1pp | `s_gap` | −15.8% | **−4.41% / −4.46%** |
>
> `max|eig(T)|=1.0` (bounded). Monetary `eps_i` 100bp: `yhat_au −0.36%`, `s_gap −0.38%` (sane). *(`pi_au` shows the known 100× reporting artifact on inflation/rate rows — commit `ad45a06`; real ≈ +0.81%; not a decision variable.)*
>
> **DECISION: STAY ON `main` (the trending-`dl` core, non-monetary-validated). The PATH B re-base to ll@`7f16989` is NOT needed** — so the harness-porting (P0.3), the `levels_ss.m`/`compare_irf.m` back-port, and the canonical-line decision (P6) are all **N/A**. The remaining P0 work collapses to **P0.4 (add the NONMON gate to `check_bk.m`)** and **P0.6 (fix the stale `O1=-6.5%` refs)**; then straight to **P1 (ship O1) → P2 (D2 FX fix) → P3 (D1 consumption)**, all on `main`.

<details><summary>Original conditional reasoning (now historical — kept for the record)</summary>

The workflow recommended re-basing onto the legacy hybrid-`ll` core (commit `7f16989`). That recommendation rests on one premise — **that `main`'s trending-`dl` core still blows up non-monetary shocks** (`eps_g` +117% GDP, `eps_pcom` `s_gap` −285%). **That premise is contradicted by a newer memory and was never re-tested live.**

> ### ⚠ CONFLICT TO RESOLVE FIRST
> `project_var_fix_implementation` (memory, **2026-06-09, newer** than the blow-up memory) records that the **non-monetary blow-up was CURED 10/10 on `main`** (commit `5d06467`: *"path-B = free demand accumulator → stationary AR gap, + 3 sectoral-mapping fixes"*) and was *"NOT an intrinsic resonance."* The workflow's agents were given the **stale** `project_var_dl_nonmonetary_blowup` memory and did not weight the cure; **none of their live runs exercised a non-monetary shock on current HEAD.** So the cure's status on HEAD is genuinely unverified this session, and the base decision branches on it.

**P0.1 (PIVOTAL — the first empirical action): does current `main` HEAD blow up non-monetary shocks?** Run `eps_g` (1% GDP) and `eps_pcom` (10%) under REGIME=0 and O2; record `ln_Q`/`yhat_au`/`s_gap` peaks.

- **If non-monetary IRFs are SANE (cure holds) → PATH A: STAY ON `main`.** The dl core is then non-monetary-validated; the *only* remaining MCE problem is the full-MCE UIP blow-up (D2), which is identical on either base. Do D2 + D1 directly on `main`, ship O1 today. **No re-base, no abandoned work — the cheaper, lower-risk path. PREFERRED if the cure holds.**
- **If non-monetary IRFs BLOW UP (cure absent/regressed on HEAD) → PATH B: re-base to ll** (`git switch -c mce-rebase 7f16989`) per the workflow's recommendation, accepting the cost of abandoning the dl-rebuild + VAR-dl paper work (**USER-GATED**).

Everything from P0.3 onward is **base-agnostic** — it applies to whichever base P0.1 selects. The ECB-faithfulness argument (trend external, resolvent on stationary gaps) favours ll *architecturally*, but if path-B's cure already tamed dl's accumulators, the ECB-alignment win (D1+D2 on the live transmission) does **not** require paying the re-base cost.

**What "D3" actually is (verifier correction — load-bearing):** D3 is **NOT** "move the PV sum off the trend." The resolvent already acts on stationary belief gaps with the trend pulled out in **both** bases (`pv_i` loads `ibar` at 1.0 additively; belief states `b_*` are stationary). The real D3 distinction is the **core error-correction-TARGET** choice: stationary-target ll (`ln_QN=ln_QN(-1)+dln_y_star`, no de-drift; `yhat_nm` free unit-root fed by mean-reverting gaps) vs trending-target dl (`rho_ynm=0.30`, Fix-C de-drifts, `g_*_comp`). The cure (`5d06467`) tamed exactly the dl accumulator that integrates persistent demand — which is *why* P0.1 is decisive.

**Git facts (verified by the workflow):** `main` HEAD = `0b12a77`; `main` **IS** the trending-dl rebuild (`git log main..ecbbase-p0` empty → ecbbase-p0 merged at `344541d`, REGIME default=0). `7f16989` (Merge `levels-belief-regen`) is an **ancestor** of HEAD (REGIME default=1, the documented hybrid-ll BK-PASS state). `compare_irf.m`, `check_bk_var.m`, `levels_ss.m` were added by the dl rebuild and are **absent on `7f16989`** → path B must back-port them.

</details>

---

## P0 — Re-baseline, base decision, gate harness (do first; no model edits)

**Objective:** establish the validation harness and re-baseline every number against the *current* tree (verifiers confirmed the docs' numbers drifted), so every later edit is a controlled delta.

- **P0.1 — DONE 2026-06-09 → PATH A** (see §1 banner). `dynare/p0_1_nonmon.m` re-measured the non-monetary IRFs on HEAD under VAR + O2; the `5d06467` cure holds (`eps_g +0.23%`, `eps_pcom ln_Q +4.00%/s_gap −5.41%`, `eps_q_us s_gap −4.41%` — all single-digit). **Stay on `main`; no re-base.**
- **P0.2 — fix the doc base-error.** [ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md](ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md) §2 said "legacy hybrid-ll on main" — git proves `main` is the **dl rebuild**; ll is at `7f16989`. *(Corrected in this same session — see below.)* Treat `ECBBASE_REBUILD_ROADMAP.md` as authoritative on git state.
- **P0.3 — port/confirm the gate harness** (PATH B only; PATH A already has it). The PVMODE per-object scaffold **already exists on `7f16989`** (header — do NOT re-add). Port **only** the `check_bk.m` IRF-magnitude + reversion gate logic (~139-line diff: `irf_ok`, `rev_ok`, `eig_ok` band) and back-port `compare_irf.m`/`gen_var_irfs.m` (adapt forward-vs-backward auto-detect). Do **NOT** bring `levels_ss.m` (dl-specific) or any dl CORE re-spec.
- **P0.4 — close the non-monetary gate hole.** `check_bk.m` gates **only** `eps_i`. Add a `NONMON` block mirroring `check_bk_var.m` (`eps_g`=1pp, `eps_pcom`=10%, `eps_q`/`eps_q_us`/`eps_wdr`=1pp; bands `|yhat_au|<2%`, `|s_gap|<6%`, gap-targets revert), **OFF by default** (vacuous PASS, bit-identical). **Port note:** the forward gate reads `oo_.irfs` (1-std) not a hand-built `R` impulse → rescale per-shock by `target/std` to match the VAR gate's economic normalization.
- **P0.5 — record the gate mental model** (verifier-confirmed): BK count is config-specific (`n_exp==nsfwrd`=#undemoted forward objects: O2→2, O1→4, full→5); **BK PASS ≠ healthy** (full MCE passes `bk_ok`+`eig_ok`+`rev_ok` at `s_gap=-99%` — the IRF bound is the SOLE catastrophe gate; `rev_ok` gives no independent catch — full MCE "reverts" at +822% nfa); `max|eig|≈1.087≈1/beta_uip` is a **ceiling**, not a target; `max|eig(T)|=1.0` (REGIME=0) is uninformative (I(1) accumulators sit there).
- **P0.6 — re-baseline ALL numbers fresh** (mandatory; do not trust docs): VAR (REGIME=0); O2 default; O1 (`-DPVMODE_iuip=0`); full MCE. Then **fix the three stale `O1=-6.5%` references** (`au_pac.mod:21`, `MCE_FAILURE_INVESTIGATION.md:157`, any `check_bk.m` comment) to the re-measured O1 number, and **delete the "long-rate-before-UIP" ordering constraint** built on that phantom.

**Acceptance:** base chosen on data; harness present (NONMON OFF, bit-identical); all baselines recorded; stale-number/doc fixes landed. **Rollback:** none needed (no model edits). **ECB Table 1:** establishes the **VAR (Backward)** production floor.

---

## P1 — Institutionalize the corrected rollout ladder + ship the largest bounded MCE today

**Objective:** document the empirically-correct PVMODE turn-forward ladder in the model header and ship the largest passing rung. Comment-only model edit + a flag-config ship decision; bit-identical.

**The corrected ladder** (verifier rewrite — the original "income-first / long-rate-before-UIP / D1-gates-everything" sequencing is **refuted by live runs**):

| Rung | Config | Live result (eps_i, current main) | Status |
|---|---|---|---|
| **S0 VAR** | REGIME=0 | backward, `max|eig(T)|=1.0` | production floor (`check_bk_var`) |
| **O2** | `-DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0` | `yhat -0.356%`, `s_gap -0.385%` | PASS (shipped) |
| **O1 = largest bounded MCE** | `-DPVMODE_iuip=0` (ALL fwd except UIP) | `yhat -1.43%`, `s_gap -0.37%` | **PASS — recommended ship** |
| **Full MCE** | REGIME=2 (add `pv_i_uip`) | `s_gap -99.2%`, `nfa +822%` | FAIL (IRF) — diagnostic |

**The single surviving ordering rule:** *keep `pv_i_uip` VAR longest; every other object can flip in any order.* O1 is materially more forward than O2 (runs `pv_i`, `pv_r_lh_gap`, `pv_yh`, `pv_u_gap` forward; only UIP tamed) — richer real-rate transmission, closer to ECB Hybrid MCE, **bounded today**.

**Changes:** add a commented ROLLOUT LADDER block to the `au_pac.mod` header (four rungs, `-D` flags, gate, ECB Table-1 mapping). Comment-only. **Add the monetary-only scope disclaimer** to every rung's PASS, and re-run each rung with `NONMON=1` to validate demand/commodity/fiscal coverage (first place the non-monetary behaviour is *tested*, not assumed).

**Acceptance:** ladder documented; O1 confirmed PASS (monetary AND non-monetary); shipped as the selective-MCE production candidate. **Rollback:** revert the comment block; O2 remains bounded. **ECB Table 1:** O1 ≈ **Hybrid MCE with the financial block forward, term-premium/UIP kept VAR** — the direct analogue of ECB keeping the term premium VAR in *their* "full" MCE.

---

## P2 — D2: clean ECB one-period UIP jumper (the binding amplifier — highest priority)

> ### ✅ P2 EXECUTED 2026-06-09 → SUCCESS (full MCE now PASSES the gate)
> Two regime-gated edits to `au_pac.mod` (production paths byte-identical by construction):
> 1. **Normalized the `pv_i_uip` jumper branch** (`:2415`): `(1-beta_uip)*(i_au-ibar) + beta_uip*pv_i_uip(+1)` — discounted-average rate gap (loading 8.4→1.0).
> 2. **Regime-gated the `s_gap` host** (`:2419`): production/O2/VAR keeps `rho_s`+commodity (byte-identical); the `PVMODE_iuip==1` clean path drops `rho_s` and the commodity term (ECB Eq 10).
> 3. **Dropped the verifier-flagged change-3** (no `build_pv_var` belief regen); kept `alpha_s_uip=0.15`.
>
> **Results (100bp `eps_i`, gate `check_bk.m`):**
>
> | config | full-MCE monetary `s_gap` | `yhat_au` | `nfa_gdp` | gate |
> |---|---|---|---|---|
> | **before** | **−99.10%** | −0.72% | +822% (diverging) | **FAIL** |
> | after normalize jumper | −7.98% | −1.35% | — | (over 5%) |
> | **after clean s_gap path** | **−2.51%** | −1.43% | +16.3% (reverts) | **✅ PASS** (n_exp=5==nfwd=5, max\|eig\|=1.0870) |
>
> **Production preserved (bit-identical):** REGIME=0 VAR `yhat −0.3559%/s_gap −0.3845%/max|eig(T)|=1.0` PASS; O2 `yhat −0.3560%/s_gap −0.3849%/nfa +3.5266%` PASS. **Full MCE is now a gate-passing regime — the prior "full MCE NOT achievable / diagnostic-only" verdict is OVERTURNED by D2 alone.** (P1's ladder "Full MCE = FAIL" row is now superseded.) Driver: `dynare/p0_1_nonmon.m`. **Residual (not D2):** full-MCE `nfa_gdp +16.3%` reverts only slowly — a separate dl-core accumulator item, not a P2/P3 blocker. **NEXT:** full MCE is bounded but still *amplifying* vs VAR (`yhat −1.43%` vs `−0.36%`) — P3 (D1) makes it *dampen* (ECB Fig 3).

**Objective:** convert the *expectational* FX path to ECB clean UIP (WP2965 Eq 10) so forwarding `pv_i_uip` stops blowing up — unlocking the final rung (full MCE) by removing the *one* amplifier. **D2 alone gates the prize.**

**Changes (verifier-corrected — original change-3 DROPPED):**
1. **Normalize the JUMPER branch only** (`au_pac.mod:2415`): `pv_i_uip = (1-beta_uip)*(i_au - ibar) + beta_uip*pv_i_uip(+1);` — turns the undiscounted cumulant (loading `1/(1-0.92·0.9576)≈8.4`) into a discounted-average rate gap (loading `≈1.0`).
2. **Absorb the `(1-beta_uip)=0.08` rescale into `alpha_s_uip`** (single convention — pin monetary `s_gap=-0.385%`, solve the one free coefficient → `alpha_s_uip ≈ 0.15/0.08 = 1.875`). **Pick ONE convention** (rescale `alpha_s_uip` OR the PV weight, never both).
3. **Regime-gate the non-ECB terms out of the jumper branch** (`au_pac.mod:2419`): keep `rho_s*s_gap(-1)` + `-beta_s_tot*pcom_gap` on the production `PVMODE_iuip==0` path; the `@#else` (clean ECB jumper) path drops `rho_s` and the commodity term.

> **VERIFIER-MANDATED — DROP the original change-3** (regen `build_pv_var.m` at `wt=(1-beta_uip)`). The belief branch `b_i_gap` already uses `lambda_i_belief=0.1`, so the VAR-branch `pv_i_uip` loading is already `≈1.10` — **already tamed, already ~matching the normalized jumper**. Re-weighting the belief to `0.08` would shrink the passing O2 monetary FX **~12.5× and break the gate**. Leave `build_pv_var.m` weight=1.0; **no belief regen.**

**Defensive generalization:** live evidence says `pv_i`/`pv_r_lh_gap` already pass forward, so the `(1-beta)` normalization is *strictly* required only for `pv_i_uip`. For ECB faithfulness and drift-hardening, apply the same discounted-average prefactor to `pv_i` (`:2376`) and `pv_r_lh_gap` (`:2306`), re-gating after each — the difference between "bounded by current calibration" and "bounded by construction."

**BK risk + gate:** neutral-to-favorable (the prefactor multiplies the forcing term, not the lead → `nsfwrd` unchanged; gating `rho_s` out of the jumper removes a backward state). **Test the RIGHT config:** run **FULL hybrid (REGIME=1, all jumpers live)** to confirm the amplifier is gone (NOT the original `-DPVMODE_i=0 -DPVMODE_rlh=0 -DPVMODE_iuip=1`, which demotes the other rate jumpers and *cannot detect relocation*); then full MCE → `s_gap` must move from −99% into `|s_gap|<5%` reverting. For the 91%-pcom claim, run `eps_pcom` under full hybrid **with and without** the jumper-path commodity term and **report the measured `s_gap` delta** (do not paste the CURE_NONMONETARY VAR-regime number onto the forward path).

**Acceptance:** full MCE `s_gap` bounded `<5%` reverting under clean UIP; O2 production bit-identical; `eps_pcom` bounded on the jumper path (measured); `n_exp==nsfwrd`. **Rollback:** revert `s_gap`/`pv_i_uip`; O1 remains the bounded ceiling. **ECB Table 1:** **Backward + financial/UIP MCE**.

---

## P3 — D1: invert real-rate vs permanent-income dominance (the *dampening* lever)

> ### ✅ P3.1 EXECUTED 2026-06-09 → SUCCESS (amplification removed; full MCE now ≈ VAR)
> Demoted `alpha_c_r −0.95 → 0` (`:1099`) — the ECB-faithful "no real-rate Euler term" (removes both the forward `pv_r_lh_gap` amplifier in the host PAC `:1732` and the Δ(real-rate) term in `dln_c_star_bar :2314`). Results (100bp `eps_i`, **all gates PASS**):
>
> | config | `yhat_au` before→after | `dln_c` before→after | gate |
> |---|---|---|---|
> | **Full MCE** | **−1.43% → −0.37%** | −3.38% → −0.55% | ✅ PASS (5==5, `s_gap −2.51%`) |
> | REGIME=0 VAR (production) | −0.3559% → **−0.3646%** | −0.53% → −0.56% | ✅ PASS (essentially unchanged) |
> | O2 | −0.3560% → −0.3647% | — | ✅ PASS |
>
> **Net: VAR ≈ O2 ≈ full MCE ≈ −0.36%** on the monetary output response — all bounded, gate-passing, ECB-faithful (no real-rate Euler + clean UIP). The amplification is gone; the tamed-belief real-rate channel contributed only ~0.01pp to production, so global demotion is **production-neutral** (a trivial §4.7 refresh at most). This is the ECB-(RE)BASE "all expectation settings mutually consistent" picture.
>
> ### ⚠ P3.4 ATTEMPTED 2026-06-09 → BK-safe but NO dampening (REVERTED; production preserved)
> Tested `a_c_yh 0.10→0.419` **self-consistently** (live `:3313` + aux `aux_consumption.mod:80` + regenerated `h_pac_c` via `dynare aux_consumption.mod`; `yh_ratio_hat` loading 0.039→0.163). Findings:
> 1. **The make-or-break BK test PASSED** — full MCE stays `n_exp=5==nfwd=5` (max|eig|=1.0870). The documented legacy "edim 5→7 break" is **GONE** on the dl+D1+D2 model — i.e. the project *can* now impose the ECB-faithful **unit** permanent-income elasticity (retiring the BK-calibration compromise), per the coefficient policy.
> 2. **But NO dampening:** full MCE `yhat −0.4606%` ≈ VAR `−0.4621%` (they move together; still no MCE-shallower-than-VAR signature).
> 3. **Root cause:** AUSPAC's permanent-income proxy `yh_ratio_hat` is **output-driven**, so it falls *with* a monetary shock rather than looking *through* it — strengthening its elasticity deepens VAR and MCE *equally*, creating no forward-vs-backward divergence. Genuine ECB dampening needs a forward-PV that is *insensitive to temporary shocks*, which AUSPAC's belief structure does not provide → would require a **permanent-income belief re-architecture** (out of P3 scope).
> 4. It also deepens **production** ~0.10pp (`−0.3646% → −0.4621%`).
>
> **REVERTED** to the clean merged P2+P3.1 state (production untouched). **OPTION for the user:** adopt `a_c_yh=0.419` separately as a policy-aligned **ECB-faithfulness** improvement (impose the unit elasticity, now BK-safe) *if* accepting the ~0.10pp production change + a §4.7 refresh — this is independent of dampening (which it does not deliver). *(`P3.2` orphan hygiene — with `alpha_c_r=0`, `pv_r_lh_gap`'s sole consumer is gone, so it is a harmless decoupled stable jumper; optionally `-DPVMODE_rlh=0` or delete its def+SS.)*

**Objective:** move consumption from real-rate-dominated to permanent-income-dominated (ECB Eq 13, no direct real-rate Euler term) so that — once D2 has bounded full MCE — the MCE **DAMPENS** (output trough shallower, consumption smoother). **D1 is a quality lever, NOT a determinacy prerequisite** (O1 already runs `alpha_c_r*pv_r_lh_gap` forward, bounded).

**Sub-step ladder (each one `check_bk` run; controlled deltas):**
- **P3.1 — demote `alpha_c_r` ladder** (`-0.95 → -0.20 → 0`, `au_pac.mod:1099`) AND drop the `alpha_c_r·Δ(real-rate)` mirror in `dln_c_star_bar` (`:2314`) in lockstep. Keep `b2_c=-0.0071` (AU-OLS impact rate channel). **No h_pac/build_pv_var regen** (neither depends on `alpha_c_r`). Expect `yhat`/`s_gap` to shrink toward dampening; `nfwd` unchanged.
- **P3.2 — `alpha_c_r=0` + orphan hygiene:** `pv_r_lh_gap`'s sole consumer is the host PAC `:1732` (housing uses `kappa_mort*(i_lh-…)` directly), so `alpha_c_r=0` orphans it. BK still holds (decoupled stable block, eig `beta_c=0.95`) but **set `PVMODE_rlh=0`** (or delete the jumper def + SS `:2882`) — hygiene.
- **P3.3 — strengthen the ECB-sanctioned real-rate route** (`a_c_i=-0.043`/`a_c_pi=0.043`, user-cost-in-target loadings `:3306-07`) in lockstep, so the real rate reaches consumption through the *target* (ECB Eq 13/18 discount route), guarding against an over-flat monetary IRF. **Requires h_pac_c regen** (`a_c_i/a_c_pi` feed `var_c`).
- **P3.4 — the make-or-break hypothesis test:** with `alpha_c_r=0`, sweep **`a_c_yh` `0.10 → 0.25 → 0.419`** (`:3309` — the operative last-assignment; `L820=0.39`/`L819` are overridden), regenerating `h_pac_c` (`:832-855`) at each step; watch `diag_eig_mode.m` for the `edim 5→7` break.
  - **VERIFIER WARNING:** `a_c_yh=0.419` was **already proven to break BK edim 5→7 on the ll base** (BELIEF_REGEN L28/L55). The break is driven by forward error-correction to `c_hat` via `yh_ratio_hat` (output-gain ~1.71, `aux_consumption.mod:74-77`), a mechanism **independent of `alpha_c_r` and `pv_yh`**. Removing the real-rate jumper may free **zero** of the budget the break consumes. **This hypothesis (alpha_c_r-removal-frees-budget) is the sole new variable and may fail.** Cheapest make-or-break in the plan.
  - **DISAMBIGUATION:** `c_hat` (`:1738`) carries two distinct channels — `ln_QN·a_c_y` (output level, `a_c_y=0.419` already unit, L3305) AND `yh_ratio_hat·a_c_yh` (perm-income ratio, 0.10, L3309). D1 targets `a_c_yh`; separately confirm `a_c_y=0.419` survives the forward regime.
- **P3.5 — raise `kappa_inc`** (`:1097`, optional) toward the ECB-dominant weight on `Δpv_yh`. BK-trivial.
- **P3.6 — production regression guard:** `check_bk_var` (REGIME=0) + O2 default unchanged; refresh the stale `:820` dump during any regen.

**Acceptance:** **Primary (achievable):** O2/O1 monetary IRF shows the dampening signature as `alpha_c_r→0` (shallower `yhat`, smoother `dln_c` — ECB Fig 3); ships regardless of P3.4. **Stretch (gated on the hypothesis):** `alpha_c_r=0` + D2 + `a_c_yh=0.419` keeps `edim=5` → full MCE bounded AND dampening. **If `edim 5→7` returns, back off; O1/O2 is the documented ceiling — an acceptable success tier, not a regression.** **Rollback:** restore `alpha_c_r=-0.95`, `a_c_yh=0.10`, regen `h_pac_c`. **ECB Table 1:** **Hybrid MCE**.

---

## P4 — Attribution + full-MCE attempt

- **P4.1 — per-pole attribution:** after each structural fix, use the PVMODE switches as a controlled experiment (forward only the rate/UIP poles vs only consumption/income) to attribute any residual blow-up to a named object — distinguishes a *cure* from a *relocation* (the O1 trap).
- **P4.2 — full MCE** (REGIME=2) through the IRF-magnitude bound + NONMON. **Success = bounded AND dampening** (output trough shallower than backward VAR, consumption smoother, FX ~−2% reverting — ECB Figs 1–3). **If still amplifying, ship O1 as the lead variant** — keeping term-premium/UIP VAR is exactly ECB's "full" MCE.

**Acceptance:** bounded-dampening full MCE, OR O1 confirmed as the documented ceiling with the residual amplifier attributed. **ECB Table 1:** **Full MCE** (or ECB-sanctioned selective-MCE).

---

## P5 — h_pac / belief-vector self-consistency

**Any change to `a_c_yh`/`a_c_i`/`a_c_pi`, to which `b_*` the PV objects load, or to `lambda_i_belief` REQUIRES regenerating the frozen `(I-βΦ)⁻¹` h-vectors** — via **two distinct pipelines**: `aux/build_pv_var.m` (the 5 PV-object h-vectors) and the per-aux `h_pac` regen (when a belief-VAR companion parameter changes). `b_i_gap` (`:1682`) bakes `lambda_i_belief=0.1` into the frozen `pv_*` literals → a `lambda_i_belief` edit triggers **both**. Skipping silently breaks self-consistency (the roadmap notes 74/93 literals were once stale). **Acceptance:** all pipelines clean; gates green post-regen.

---

## P6 — Consolidation & canonical-line decision (USER-GATED)

Update `au_pac.mod` header + the companion doc. **If PATH B was taken, decide with the user:** does `mce-rebase` (ll) replace `main`'s dl core as the lead story, or do both persist (`main`=VAR-dl production paper §4/§7.5; `mce-rebase`=ll MCE)? Fast-forward is impossible (diverged at `7f16989`). Explicit "which is canonical" decision required to prevent h_pac/doc drift. (PATH A avoids this entirely.)

---

## WHAT WE WILL NOT DO

1. **Will NOT chase full-MCE on a trending-`dl` core that still blows up non-monetary** — but **will** use dl as the base *if* P0.1 confirms the `5d06467` cure holds on HEAD.
2. **Will NOT delete commodity transmission from the production layer.** `beta_s_tot·pcom_gap` and `rho_s` stay on the `PVMODE_iuip==0` path; only the diagnostic ECB-jumper path strips them.
3. **Will NOT amputate the `s_gap→trade→Taylor→pv_i_uip` GE loop** — CURE_NONMONETARY shows it is small and not the amplifier; the amplifier is the 8.4× UIP cumulant, fixed by normalization.
4. **Will NOT re-weight the belief `pv_i_uip` literal to `(1-beta)`** (dropped change-3) — it would break the passing O2 monetary FX 12.5×.
5. **Will NOT calibrate `a_c_yh` back down to squeak past a failing IRF bound.** Stop-rule: if a rung fails the IRF bound, STOP at the last passing rung and fix the STRUCTURE (D1/D2), not the calibration.
6. **Will NOT gate on Blanchard-Kahn / eigenvalues alone** — full MCE passes BK at `s_gap=-99%`. The IRF-magnitude bound is the sole catastrophe gate.
7. **Will NOT violate impose-targets/estimate-speeds.** `rho_s`/`b2_c` (AU-OLS) preserved on production; the work *retires* a calibration-for-BK compromise (`a_c_yh 0.419→0.10`) by moving toward the IMPOSED ECB target.

---

## VERIFIER ADJUSTMENTS — flagged & resolved

| Verifier finding (live) | Resolution |
|---|---|
| `O1=-6.5%` STALE; O1 now PASSES `-1.43%` | Deleted "long-rate before UIP"/"pv_i takes over"; rewrote ladder (P1); fix 3 stale refs (P0.6). |
| D1 is NOT a determinacy prerequisite (O1 runs `alpha_c_r·pv_r_lh_gap` fwd, bounded) | Re-scoped D1 (P3) as a *dampening/quality* lever; only D2 gates the prize. |
| Single binding amplifier = `pv_i_uip` alone | D2 (P2) = highest-priority structural fix; generalize-to-others is defensive. |
| `build_pv_var` change-3 contradicts "preserve O2" (12.5× break) | **Dropped.** Normalize jumper only; rescale `alpha_s_uip`. |
| D2's proposed diagnostic config can't detect relocation | Replaced with full-hybrid + same-normalization-on-pv_i/pv_rlh test. |
| `a_c_y` ≠ `a_c_yh` conflation | Disambiguated (P3.4): output (already 0.419) vs perm-income (0.10). |
| `a_c_yh=0.419` already broke BK on ll; break is `alpha_c_r`-independent | P3.4 stated as explicit go/no-go hypothesis; O1/O2 = acceptable ceiling. |
| Catastrophe is IRF-magnitude, NOT BK-rank | Threaded throughout; success = IRF magnitude + reversion; `rev_ok` gives no catch. |
| Non-monetary gate hole; tools absent on `7f16989` | P0.3/P0.4 port the gate logic + NONMON (per-shock rescale); back-port `compare_irf.m`; drop dl-specific `levels_ss.m`. |
| Model drift; docs numbers suspect | P0.6 mandatory fresh re-baseline. |
| Doc base-error ("ll on main") | P0.2 fixes it (done this session). |
| **Lead-added: non-monetary blow-up may be CURED on main (`5d06467`)** | **P0.1 made the pivotal base-decision test; base is now CONDITIONAL (PATH A stay-on-main preferred if cure holds).** |

**Dropped/down-ranked:** change-3 (DROPPED); "break the GE loop"/"amputate trade-Taylor" (DROPPED, wrong target); "D1-first-gates-everything" (REFUTED); "long-rate-before-UIP" (DELETED, phantom).

---

## THE ANALYTICAL PRIZE

A bounded-and-dampening MCE (full, or the ECB-sanctioned selective variant that keeps term-premium/UIP VAR) gives AUSPAC **clean anticipation / news-shock capability with NO forward-guidance puzzle**: pre-announced policy paths and dated future shocks produce *muted, smooth, correctly-signed* IRFs (consumption smoother than backward, output trough shallower, FX ~−2% reverting) — reproducing ECB-(RE)BASE **WP2965 Figs 5/7/9/11/13**. This is the capability the real-rate-Euler amplifier and the 8.4× UIP cumulant currently destroy. Acceptance bar: **the ECB-BASE authors would not be surprised** by AUSPAC's news-shock IRFs.

---

## Load-bearing line numbers (verified by the workflow)

`alpha_c_r`=`:1099` (−0.95), `kappa_inc`=`:1097` (0.05), `rho_s`=`:1135` (0.775), `alpha_s_uip`=`:1145` (0.15), `beta_uip`=`:1150` (0.92), `beta_s_tot`=`:1174` (0.0012), consumption host PAC=`:1732`, `c_hat`=`:1738`, `dln_c_star_bar`=`:2314`, `pv_i_uip` jumper=`:2415`, `s_gap`=`:2419`, `a_c_y`=`:3305` (0.419), `a_c_yh`=`:3309` (0.10, operative; stale dumps at `:819`/`:820`), stale `O1=-6.5%`=`:21`. Base branch point: `7f16989`. Toolchain: `reference_bk_verify_toolchain` memory.
