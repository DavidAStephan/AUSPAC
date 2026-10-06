<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
# ADJUDICATION — ROW M6 (TARGET SPLIT), probe run M6A

Inputs: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M6_TARGET_SPLIT.md` §2–§4 (this row has **no prereg** — the spec's §2 **is** its prereg [stated, brief]); `DIGEST_M6_TARGET_SPLIT_M6A.md`; `m6_twin_target_split_report_M6A.txt` (run 3, run of record). Report cited as `rpt:N`.

## §5 OUTCOME TABLE

| # | predicted (band) | measured (report:line) | verdict |
|---|---|---|---|
| P1 | `share_O(Q6) ≥ 60 %`, central 85–105 %, both shocks | eps_ustar **92.502 %** (`rpt:134`, datum `rpt:148`); eps_pop_bar **92.832 %** (`rpt:276`, datum `rpt:290`); DECIDABLE=1 both | **MET** [stated] |
| P2 | `|0.01·dvHAT|/|dvO| ≤ 0.50` at Q4–Q12; 0.25–0.90 at Q2–Q3 | Q4–Q12 max **0.398** (Q4, `rpt:132`) / **0.399** (Q4, `rpt:274`) — all ≤0.50. Q2–Q3: 0.436/0.899 (`rpt:130-131`), 0.436/**0.9009** (`rpt:272-273`) | **MET** on the Q4–Q12 clause [inferred, my arithmetic on the printed columns — the probe printed no ratio line]; Q3 eps_pop_bar 0.9009 is **0.0009 above** the 0.90 sub-band — disclosed, not a verdict change |
| P3 | `sign(O-part)=sign(TARGET)` at Q6 and `|O| > |HAT|` | eps_ustar TARGET −1.896177e-01, O −1.572e-01, HAT −3.238e-02 (`rpt:196`); eps_pop_bar −1.800129e-01 / −1.494e-01 / −3.061e-02 (`rpt:338`) | **MET** [stated] |
| P4 | `AU_PIW_GAP` leg #1 ≥ 70 % at **every** Q4–Q12; `AU_U_GAP` ≤ 1 % (band 0–3 %); `AU_TAU_GST_GAP` ≤ 5 % | PIW: eps_ustar Q7 **69.35 %** (`rpt:228`), Q11 **58.00 %** (`rpt:232`), Q12 **47.01 %** (`rpt:233`); eps_pop_bar Q11 **63.90 %** (`rpt:374`), Q12 **65.26 %** (`rpt:375`). U_GAP max **1.35 %** Q11 (`rpt:232`). GST max **4.7 %** Q12 (`DIGEST:33`) | **MISSED** on the ≥70 %-at-every-quarter clause (5 quarters); **MET** on U_GAP band (0–3 %) and on GST [stated] |
| P5 | `AU_YHAT_NM` ≤ 25 % of `Σ|y_j|` at Q6 | **0.17 %** (`rpt:227`) / **0.17 %** (`rpt:369`) | **MET** — 147× inside the band; **no new port finding**, no row 3.9 filed [stated] |
| P6 | `AU_S_GAP/100` < 0.5 % at Q6/Q8; `U_GAP+YHAT_NM ≥ 80 %`; onward `−2.898781·dv(PV_U)(Q6)` ∈ +3e-04..+9e-04 | S_GAP **0.0007 %** Q6 / **0.0013 %** Q8 (`rpt:238,253`), **0.0007 %** / **0.0012 %** (`rpt:380,395`); sum **76.15 %** Q6, **74.03 %** Q8 (`rpt:246,240,261,255`), **77.36 %** / **76.33 %** (`rpt:388,382,403,397`); onward **+5.285241e-04** (`rpt:250`) / **+5.424167e-04** (`rpt:392`) | **SPLIT**: FX clause **MET**, onward-band clause **MET** at Q6; the ≥80 % clause **MISSED** by 3.6–5.9 pp on all four cells [stated]. Q8 onward +1.625e-04 / +1.627e-04 (`rpt:265,407`) is below the band — the band was stated for Q6 only, disclosed |
| P7 | 5 C-N2 + 2 C-N3 residuals below derived floors, max Q1..Q200 | 7/7 PASS both shocks; largest 9.761e-10 vs floor 2.066e-09 (2d, `rpt:170`); LEVEL-4 4.163e-17 vs 3.784e-09 (`rpt:214`) | **MET** [stated] |
| P8 | stamps only; hash START==END; `M6A.done` not minted; 0 of 145 legs moved | hash `737d70bf9331…` START `rpt:11` == END `rpt:410`; status set-equal `rpt:411`; `M6A.done` ABSENT at START/END (`rpt:13,412`); C-N8 PASS=1 (`rpt:413`); `equivalence_legs.csv`/`biphasic_legs.csv`/`dd_twin/mint/` absent from the modified set (`DIGEST:56`) | **MET** [stated] |

**Separating P8 from the §8.1 no-op** [stated]: two non-zero normalisers with 0.000 % achieved error (`rpt:125-126,267-268`); two independent reproductions against files written by another session (C-N1a 2.401e-14 `rpt:212`, 4.857e-16 `rpt:354`; C-N1b diffs 1.774e-05/1.285e-05 `rpt:210,352`); five non-trivial identity residuals; and non-zero `dv(AU_PQ_TARGET)/dv(AU_PQ_O)/dv(AU_PQ_HAT)` throughout Q2–Q200 (`rpt:130-146, 272-288`). A silent no-op cannot produce those.

## OUTCOME LETTER (§0.6 rule, RAW level, Q6, both shocks)

`share_O(Q6)` = **92.502 %** (eps_ustar, `rpt:148`, DECIDABLE=1) and **92.83 %** (eps_pop_bar, `rpt:290`, DECIDABLE=1). Both ≥ 60 % ⇒ **OUTCOME U** — the ULC LEVEL `AU_PQ_O` owns the twin's PAC target at the M5 trough [stated]. Both sit inside P1's 85–105 % central band; the share is 71.5 % at Q4 and 107–108 % at Q8 (`rpt:132,136,274,278`), i.e. U holds across the Q4–Q12 window, not only at Q6 [stated].

## CONTROLS C-N0..C-N13

| id | deciding line | PASS |
|---|---|---|
| C-N0 | `rpt:125-126` scale −1→−1 err 0.000 %, K3 true; `rpt:267-268` +0.01→+0.01 err 0.000 % | 1 [stated] |
| C-N1a | `rpt:212` \|diff\|=2.401e-14; `rpt:354` 4.857e-16 | 1 |
| C-N1b | `rpt:119-121` lines found=2; `rpt:210,352` diffs 1.774e-05 / 1.285e-05 vs tol 1e-4 | 1 |
| C-N2 | 2b `rpt:128,270`; 2c `rpt:150,292`; 2d `rpt:170,312`; L4 `rpt:214,356`; PV_U `rpt:235,377` — all `max` over Q1..Q200 | 1 (5×2) |
| C-N3 | L4 superposition `rpt:214,356`; L2e `rpt:190,332` | 1 (2×2) |
| C-N4 | `rpt:78` 7/7 legs, `AU_U_GAP` bridge=1, other five bridge=0; `rpt:94` 13/13 PV_U legs | 1 |
| C-N5 | `rpt:97-111`; known case `au_pq_ulc` 1.000000 ⊂ `au_pq_ulc_sr` 0.348800 resolve to different values by exact `strcmp` (`rpt:111`) | 1 |
| C-N6 | `rpt:113` declaration printed; its verdict rides on C-N2's L4 and L2e | 1 |
| C-N7 | `rpt:32,36,40,44,48,52,56,60,64` — 9/9 found=1, verbatim | 1 |
| C-N8 | `rpt:10-13` START, `rpt:409-413` END, overall PASS=1 | 1 |
| C-N9 | `rpt:7` post-compile 1e-09/1e-12/200; `rpt:29` post-`twin_baseline` PASS | 1 |
| C-N10 | `rpt:15-27`, 11 sentinels, tail gap ≤ 1 q, `rpt:27` PASS | 1 |
| C-N11 | DECIDABLE=0 at Q1 only (`rpt:129,151,271,293`); 1 elsewhere | 1 |
| C-N12 | `rpt:5` max\|err\|=4.441e-16 | 1 |
| C-N13 | `rpt:123` `CHECK Z: FAIL (41 finding(s))`, read from `dd_twin/L38D.done:48` | 1 |

**SEEN TO FAIL** [stated]: **C-N10 only**, in run 1 — `pe_pq_o/pe_pq_hat/res_AU_PQ_O/res_b_pqhat MISSING`, token `M6: FAIL -- C-N10 dbase truncated` (`m6_twin_target_split_report_M6A_run1_aborted.txt:27-30,47`, `DIGEST:4`). Run 2 was an **abort before any control verdict** (`Undefined function 'cq_run_norm_arm'`, `..._run2_aborted.txt:128-129,143`, `DIGEST:5`) — a crash, not a control firing. Every other control's failure mode is **prose-only** for this row [inferred]; C-N1a/b, C-N2, C-N3 and C-N12 are nonetheless discriminating (they compare against derived floors and against files written by another session), while C-N5, C-N6, C-N9, C-N11 are assertions that printed their expected state and were never stressed.

## KILL CLAUSES

1. **PF own-rate REFUSAL — NOT MEASURED** (never "NOT TRIPPED"): no PF battery ran in this row (§4.1; `DIGEST:53`, `rpt:409-413` show no battery artefact) [stated].
2. **Check Z growing unadjudicated — NOT TRIPPED, and MEASURED**: `rpt:123` prints **41 findings** from `dd_twin/L38D.done:48` on the same `mod_sha1 737d70bf9331` (`DIGEST:58`). No shipped file changed (C-N8 `rpt:410-413`) and no battery ran, so no growth is possible by construction [stated + inferred]. M5's open disclosure gap is now closed with a printed count.
3. **Sign-licensed / lobe-order / inversion — CANNOT TRIP BY CONSTRUCTION**: no battery, no leg re-scored, neither csv written (`rpt:411`; both csvs absent from the modified set, `DIGEST:56`) ⇒ zero flips possible; no `t1b_sign_ok` can change. **Zero flips.** The **R8 block is EMPTY (0 members), emptied by register entry §1.-323, and stays empty at this stage** — it exempts nothing here, and M6 proposes no register entry [stated]. P4b's five fragile pairs are **unmoved**, re-read from the LIVE csv: `eps_g/unemployment_rate_pp` ratio 0.971905357234878 `t1b_sign_ok 1` (`biphasic_legs.csv:115`); `eps_g/unemployment_gap_pp` 0.971905357234873 `1` (`:116`); `eps_c/cpi_inflation_yy_pp` 0.966318384939954 `0` (`:13`); `eps_s/policy_rate_ann_pp` and `_qtr_pp` 0.95204661079341 `1`, label `T1:LOBE-ORDER` (`:29,30`) — identical to the spec's §2 P4b table [stated]. Under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0; none changed.
4. **A control failing is a STOP — NOT TRIPPED**: all 14 controls PASS in the run of record; token `M6: MEASURED` (`rpt:415`) [stated]. The two aborts produced `M6: FAIL` tokens and **license nothing**; their numbers are superseded by run 3.
5. **Check H / residual-free identity — NOT TRIPPED**: M6 owns no Check H row, writes no history, flat-fills nothing (§4.5); no Check H row is implicated by any printed line [stated].

## ATTRIBUTION of the two misses

- **P4's ≥70 % floor** breaks only where `dv(AU_PQ_HAT)` is crossing zero and is 2–3 orders of magnitude below its Q4 amplitude: Q7 `+6.999e-03`, Q11 `−1.169e-03`, Q12 `−1.576e-04` against Q4 `−1.651e-01` (`rpt:215,218,222,223`). The share denominator `Σ|y_j|` stays O(1e-3) while the `AU_I_GAP` leg holds ~1.3e-03 (`rpt:222-223`), so `AU_I_GAP` takes 29.9 %/38.6 % by arithmetic, not by gaining influence — **ATTRIBUTED** to the host `AU_PIW_GAP` sign reversal at Q7 [inferred, from the printed leg columns]. The verdict window (Q4–Q6, where the M5 trough sits) is 94.4–98.8 % `AU_PIW_GAP` on both shocks (`rpt:225-227,367-369`).
- **P6's ≥80 % clause** misses because `AU_I_GAP` carries 20.2–23.0 % of `Σ|terms|` at Q6/Q8 (`rpt:244,259,386,401`), a term the pre-data arithmetic did not size — **ATTRIBUTED** to `AU_I_GAP` in `AU_PV_U`, not to any instrument defect (the PV_U identity holds at 8.540e-10 vs floor 2.045e-09, `rpt:235,377`) [inferred]. `AU_U_GAP` remains leg #1 at Q6 on both shocks (57.83 % / 59.80 %, `rpt:246,388`).

**Pin edits required:** `row | old | new | reason` — **NONE**. No pin, ratchet, mint file, `.done` or csv is written by this row (`rpt:412-413`, `DIGEST:56`) [stated].

## VERDICT

**MEASURED — OUTCOME U.** (No LAND/REVERT exists for a probe-only row; the ledger row moves OPEN → LANDED *as a measurement*.) The numbers are **CERTIFIED**: all 14 controls PASS, seven identities under derived floors, hash unchanged START==END.

## WHAT THE OUTCOME LICENSES (§0.6 — RECOMMENDATIONS; M6 rules nothing)

- **Row 3.8** — U licenses a **re-scope/re-title** from "the twin's `AU_U_GAP`" to "the twin's wage LEVEL `AU_W` and its host's inputs (`AU_PV_U`, the `AU_RW_L` ECM, the `AU_PIBAR` anchor)". Two measured supports, both `[stated]`: (i) `dv(AU_PQ_O)` is wage-driven — `wageIn` is 156.8 % of it at Q6 against `prodIn` −56.8 % and `res` exactly 0 (`rpt:156`; eps_pop_bar 156.7 %/−56.7 %, `rpt:298`); (ii) the residual HAT part is itself 94.4–98.8 % `AU_PIW_GAP`, i.e. wage inflation (`rpt:225-227,367-369`). **`AU_U_GAP` is not discarded — it is re-routed**: its own `AU_PQ_HAT` leg is 0.09–0.10 % at Q6 (`rpt:227,369`), while inside `AU_PV_U` it is leg #1 at 57.83 %/59.80 % (`rpt:246,388`), reaching prices through the wage host's `−au_w_kappa·AU_PV_U/100` at `+5.285e-04`/`+5.424e-04` in `diff(log AU_W)` units (`rpt:250,392`) — the 1/10 000 double bridge the spec anticipated [inferred].
- **Row 3.3b** — **not unblocked** (still gated on R18, the principal's). M6 adds the datum: the `AU_S_GAP(-1)/100` term of `AU_PV_U` is **0.0007 %** of `Σ|terms|` at Q6 and **0.0013 %** at Q8 on eps_ustar (`rpt:238,253`), **0.0007 %/0.0012 %** on eps_pop_bar (`rpt:380,395`) — **far below the 0.5 % threshold**, so **FX does not reach the CPI through the wage curve**, and 3.3b's CPI circularity runs only through `AU_PI_M` / `AU_RER_PQ_GAP` / the h-vector `s_gap` loadings [stated].
- **P5 / a possible row 3.9** — **not needed**. `AU_YHAT_NM` is 0.17 % at Q6 on both shocks (`rpt:227,369`), far under 25 %, so the missing `/w_qn_nm` and the `AU_YHAT_NM`-vs-`yhat_nm_dem` object difference (§0.4(i)) is **sized and negligible at this horizon**; no new ladder row is filed [stated]. It is not thereby *closed* — M6 sized it at Q6 only.
- **§6 items are untouched**: whether `AU_PQ_O` should exist at all needs **ruling Rn** — I take no ruling and stop there.

## DISCLOSURES

1. **Two instrument aborts before the run of record**, both the probe's own code, neither the model's: run 1 C-N10 FAIL on four sentinels the pilot dbase does not store — `pe_pq_o`/`pe_pq_hat` are **endogenous** (`consumption_joint.mod:2254 ff.`, printed verbatim `rpt:59-65`), `res_AU_PQ_O`/`res_b_pqhat` are 2 of the 71 `varexo` the 369-column dbase does not carry (`DIGEST:4`); run 2 died on an **undefined local function** `cq_run_norm_arm` called at `m6_twin_target_split_probe.m:340`, appended verbatim from `m5_twin_cpi_perm_probe.m:562-607` (`DIGEST:5`) [stated].
2. **C-N13 read `dd_twin/L38D.done`, not the spec's `L37D.done`.** BOTH files exist on disk and are tracked; the orchestrator pointed C-N13 at L38D as the post-§1.-333 battery of record, same `mod_sha1 737d70bf9331`, same Check Z count 41 (`DIGEST:27,58`) [stated]. The spec §5's battery-cell text ("`L37D (shipped, printed hash 737d70bf9331…)`") is unaffected — the hash is the same object.
3. **P4 and P6 sub-clause misses** and the **P2 Q3 0.0009 overshoot on eps_pop_bar** are disclosures, not verdict changes: none is a control, none is a wall, and P3's own text pre-declares that a filtered-flow miss is a disclosure (`STAGE_SPEC:220`).
4. **P2 was not printed as an explicit ratio line** by the probe; the numbers above are my arithmetic on the printed `O` and `HAT(scaled)` columns (`rpt:130-146, 272-288`) — `[inferred]`, and a **printing gap in the instrument**, since §1.8's rule is "every printed comparator carries a PASS flag and a floor". P2 had neither because it was never printed.
5. M6's numbers are **not term-comparable with M5's ARM-L LEVEL-2 table**; the comparator is M5's **ARM S** column, reproduced by C-N1b (`rpt:210,352`) [stated, per §1.1].

## TEXT TO CARRY

**Register §1.-335 headline** —
`ROW M6 MEASURED (M6A, no model change, no battery, dynare/ untouched) — OUTCOME U: the twin's PAC target is owned by the ULC LEVEL AU_PQ_O, share_O(Q6) = 92.50 % (eps_ustar) / 92.83 % (eps_pop_bar) on the RAW level, 71.5 % @Q4 rising to 107–109 % @Q8; the residual 0.01·AU_PQ_HAT part is itself 94–99 % AU_PIW_GAP at Q4–Q6, and dv(AU_PQ_O) is 157 % wageIn against −57 % prodIn with an exactly-zero residual — the target is wage-driven twice over. AU_U_GAP's own AU_PQ_HAT leg is 0.09 %; AU_U_GAP reaches prices as leg #1 of AU_PV_U (57.8 %/59.8 % @Q6) through −au_w_kappa·AU_PV_U/100 = +5.29e-04/+5.42e-04 in diff(log AU_W). FX through the wage curve is DEAD: the AU_S_GAP term of AU_PV_U is 0.0007 % @Q6 / 0.0013 % @Q8. P5 sizes the missing /w_qn_nm port difference at 0.17 % — no new row. 14/14 controls PASS, 7 identities under derived floors (max 9.761e-10 vs 2.066e-09), Check Z printed at 41 (L38D.done), M6A.done NOT minted, hash START==END. P4 (≥70 % at every Q4–Q12) and P6 (≥80 %) miss and are disclosed, attributed to the AU_PIW_GAP zero-crossing at Q7 and to AU_I_GAP's 20–23 % of AU_PV_U. Twin state unchanged: 373 (aux 66) | 122 | 738 | 737d70bf9331. NEXT: row 3.8 re-scoped to AU_W/AU_PV_U on the principal's ruling; 3.3b stays BLOCKED on R18.`
(the `aux 66` figure is `[stated, brief]` — the report prints only `endo 373 | exo 122 | param 738`, `rpt:8`.)

**Ledger note, `WORKFLOW_STATUS.md:67`** —
`LANDED | L38D | §1.-335 | MEASURED — OUTCOME U: share_O(Q6) 92.50 %/92.83 % on the RAW level, both shocks DECIDABLE=1; target owned by AU_PQ_O (ULC LEVEL, wage-driven); AU_U_GAP routed via AU_PV_U (57.8 %/59.8 %), not via AU_PQ_HAT (0.09 %); FX-through-wages 0.0007 %; 14/14 controls PASS; no model change, no battery, no pin, no .done.`

**Row 3.8 note amendment (the NOTE only — the status is untouched)**, prepend: `M6 (§1.-335) measured the target split at 92.5 %/92.8 % share_O @Q6 in favour of AU_PQ_O; 3.8's AU_U_GAP object reaches the CPI through AU_PV_U inside the AU_W host (leg #1, 57.8 %/59.8 % @Q6), not through its own AU_PQ_HAT leg (0.09 %) — a re-scope to "AU_W and its host inputs (AU_PV_U, AU_RW_L ECM, AU_PIBAR)" is RECOMMENDED, and needs the principal's ruling.`

**Row 3.3b note amendment (NOTE only; status stays BLOCKED on R18)**, prepend: `M6 (§1.-335): the AU_S_GAP(-1)/100 term of AU_PV_U is 0.0007 % of Σ|terms| @Q6 and 0.0013 % @Q8 (both shocks) — FX does NOT reach the CPI through the wage curve; 3.3b's CPI circularity runs only through AU_PI_M / AU_RER_PQ_GAP / the h-vector s_gap loadings.`

**SYNTHESIS A1.36** —
`A1.36 (M6, 2026-09-06). M5 could name the twin's CPI trough as TARGET-sourced but not say which term of the target carried it; the verifier struck the "AU_PQ_O is inert" claim as FALSE and left the split unquotable. M6 measured it on the shipped twin, one arm, no edit: at Q6 the raw level share of AU_PQ_O in AU_PQ_TARGET is 92.50 % on eps_ustar and 92.83 % on eps_pop_bar, 71.5 % as early as Q4 and 107–109 % by Q8 — OUTCOME U. The finding is stronger than the letter: the 7–8 % that AU_PQ_HAT does carry is itself 94–99 % AU_PIW_GAP over Q4–Q6, and AU_PQ_O's own movement is 157 % wage input against −57 % productivity with an exactly-zero residual, so BOTH parts of the target are the wage. The unemployment gap, which row 3.8 was scoped on, contributes 0.09 % through its own AU_PQ_HAT leg and 57.8–59.8 % through AU_PV_U inside the wage host — the same variable, a different route, through a 1/10 000 double bridge. The corrected AU_PV_U regex (M5's failed on a bridge outside the parentheses, and its companion silently dropped a /100, printing a coefficient 100× the effective loading) recovered all thirteen terms to an identity of 8.540e-10 against a derived floor of 2.045e-09, and the FX term of the wage curve came back at 0.0007 % — FX does not reach the CPI through wages. Two predictions missed and are disclosed: AU_PIW_GAP's ≥70 % share breaks at Q7/Q11/Q12 where dv(AU_PQ_HAT) is crossing zero at 1/1000 of its Q4 amplitude, and AU_U_GAP+AU_YHAT_NM reach 74–77 % rather than 80 % because AU_I_GAP carries a fifth of AU_PV_U. The row rules nothing: whether AU_PQ_O should exist at all is a design question and needs a ruling.`

**Driver lesson (one)** — *the local-function/sentinel class*: **a probe built from a template must carry the template's LOCAL functions and must list only names the dbase actually stores.** Run 2 died because `cq_run_norm_arm` was called but never copied across from `m5_twin_cpi_perm_probe.m:562-607`; run 1 died because the sentinel list named two endogenous variables and two `varexo` that the 369-column dbase does not carry. Both are one-line template-transfer defects that cost a full compile-and-solve each, and both are detectable before the run — grep the probe for every function it calls, and intersect the sentinel list with the dbase's stored names, rather than with the equation's variable list.

**Files:** `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m6_twin_target_split_report_M6A.txt`, `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/DIGEST_M6_TARGET_SPLIT_M6A.md`, `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M6_TARGET_SPLIT.md`, `/Users/davidstephan/Documents/AUSPAC/dd_twin/parity/biphasic_legs.csv`.
