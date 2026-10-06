<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 609d182 | written: 2026-09-07 -->
# ROW 15 (ledger 6, second pass) — R-CUT-1/2/3 RULED BY THE PRINCIPAL, AND THE RULING'S PAYLOAD BUILT
Tag: L49A (the battery of record — no coefficient, pin, wall or `.mod` moves; no battery owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: documentation/rdp/sections/S02_overview.tex, dd_twin/aux/check_twin_irf.py, dd_twin/aux/phase6_estimation_table.py, dd_twin/aux/phase6_estimation_report.txt, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/CUTOVER_MEMO_PHASE6.md, research/model_build/dd_twin_port/lean/ROW_R-CUT.md
Snapshot: research/model_build/dd_twin_port/lean/snap_R-CUT/

## Object
§1.-356 parked Phase 6 and carried **R-CUT-1/2/3** to the principal. The principal has ruled, adopting
the recommendation. ⛔ **A ruling with no payload is a sentence.** R-CUT-1's whole content is
*"the two significant rejections become a DISCLOSURE instead of a coefficient change"* — so the
disclosure has to exist, in the paper, **guarded**, or the ruling has changed nothing.

| ruling | question | RULED |
|---|---|---|
| **R-CUT-1** | does the twin stop being a port on a leg where AU data significantly rejects production? | ⚖ **NO.** §1.-136 FULL FIDELITY FIRST stands; the rejections are **disclosed in the RDP** and the speeds stay production's |
| **R-CUT-2** | if yes, which legs? | ⚖ **MOOT** — it arises only under R-CUT-1 = YES. Recorded as not-arising, **not** as decided |
| **R-CUT-3** | is leg (b) re-estimation or re-specification? | ⚖ **NEITHER: the companion STAYS GENERATED** from production's compiled model. Re-estimating the carried 15 is the §1.-136 override R-CUT-1 refuses; expanding toward 19 is closed by §1.-191 and unreachable here anyway |

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ **THE PAYLOAD EXISTS AND IS GUARDED**: the RDP gains a `What Australian data says about the ported adjustment speeds` paragraph, and **every number in it is registered in Check U** against the GENERATED `phase6_estimation_report.txt` — never typed against a memory | §1.-119 built Check U because a paper quoted a vintage-old IRF table under a note claiming it was read from the pin file. An unguarded disclosure would repeat exactly that |
| P2 | ⭐ **CONTROL, MUST BE ABLE TO FAIL**: perturbing one quoted number in the `.tex` makes Check U **FAIL**, naming quoted-vs-live; restoring returns PASS | a registry that cannot be seen to fire guards nothing |
| P3 | the registry must **not** match production's numbers in the same file (§1.-133's own lesson: an unanchored twin count once matched production's 92 three paragraphs earlier and printed PASS) — every regex is anchored on this paragraph's own wording | an unanchored count is a guard that passes for as long as two unrelated numbers agree |
| P4 | ⛔ **KILL / SCOPE**: **no coefficient, no pin, no wall, no `.mod`.** The ruling is NOT to move a speed; a row that moved one would be implementing the opposite ruling | `mod_sha1 737d70bf9331` unchanged, `dynare/` clean |
| P5 | Check I, Check T and the advisory prose sweep all pass on the new paragraph; the twin's guard sweep is unchanged | a new RDP paragraph is exactly where a dimension or absence claim goes stale |

## VERDICT — 2026-09-07 (no battery owed)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET after a correction** | `S02_overview.tex:684` + **9 new Check U entries** (8 at first — the paragraph quoted `prices`' ported value where no entry captured it, so 7 of 9 quantities were guarded and the header said "every"; the entry was added rather than the claim softened) reading a new `phase6` source off `dd_twin/aux/phase6_estimation_report.txt`, which itself asserts **S1(i)** its export is fresh against the `.mod` and **S1(ii)** T17's ported column still matches the live model. Numbers: **10** speeds, **5** with a native estimate, **2** rejecting — `mining` native **0.013531** vs ported 0.1269 (t **3.465**), `prices` native **0.054912** vs 0.2577 (t **2.711**) |
| P2 | ⭐ **MET** | perturbing the mining t to 3.999 ⇒ `RDP mining native t  quoted 3.999  vs live 3.465` and **Check U FAIL**; restored ⇒ **PASS** |
| P3 | **MET, and the registry caught its own author first** | every regex is anchored on this paragraph's wording. ⛔ `RDP prices native t` reported **`claim not found`** on its first run — written with the doc's own **double space** where `norm()` collapses all whitespace to one. **The registry printed the gap loudly rather than silently guarding nothing**, which is the behaviour §1.-119 specifies |
| P4 | ⛔→✅ **MET** | no `.mod`, no coefficient, no pin, no wall; `mod_sha1 737d70bf9331`; `dynare/` clean (the RDP is not `dynare/`) |
| P5 | **MET** | Check I **PASS** (40 claims, 4 twin-scoped, negative control true), Check T **PASS**, prose sweep advisory-only; guard sweep unchanged — Z FAIL(41), BR FAIL(1), all else PASS |

**Clause line:** clauses 1–5 not engaged — nothing measured against a wall, nothing tuned. ⚖ **LAND.** **Settles:**
1. ⚖ **PHASE 6 IS DECIDED, NOT MERELY PARKED.** Row 6 goes **PARKED → RULED**: leg (a) KEEP-PORTED across the board, leg (b) companion stays generated, leg (c) moot by construction. The twin's speeds remain production's and **the AU rejections are now published rather than buried.**
2. ⭐⭐ **THE RULING'S REASON IS NOT "THE EVIDENCE IS THIN" — IT IS THAT THE QUESTION IS PREMATURE BY A MEASURED AMOUNT.** Port coverage is **157 of 377** (41.6 %), and the unported remainder includes the whole FX/rlong cluster Phase 3 was to carry. **A speed fitted inside a 41.6 %-complete replication absorbs the replication's own substitutions** — which §1.-237 measured from the other side when four of seven hosts moved *closer* to the certificate at native speeds.
3. ⛔⭐⭐⭐ **THE PUBLISHED PARAGRAPH WAS FALSIFIED BY ITS OWN CITED ARTEFACT, AND THE VERIFIER CAUGHT IT BEFORE IT SHIPPED.** My draft read *"three of the five cannot be distinguished from zero, **so Australian data has nothing to say against the ported value** … the remaining 2 **do reject it**"*. **T17's own `z` column rejects the ported value on FIVE of five** — `binv` 3.076, `ih` 9.902, `n` 14.660, `mining` 29.032, `pq` 10.010. What separates the escalated two is the **conjunction** the generated report states at S4(a) — *informative* (t > 1.96) **AND** *in conflict* (|z| > 1.96) — not an absence of conflict on the other three. ⚠ **The claim was contradicted by the file its own footnote names as its evidence**, in the RDP, which is the one place a wrong sentence is not recoverable. Corrected in place with the withdrawn text kept in the source comment. ⇒ what the twin's five estimates actually say is **"the sample is too imprecise on three legs to prefer its own number"**, not "the data agrees with production there".
4. ⭐ **WHAT THE DISCLOSURE IS WORTH, STATED NARROWLY.** The two t-statistics are a finding **about the parent model** and are publishable. ⚠ **The sentence built on them is answerable to its artefact and was wrong once already** — so what survives a later ruling is the measurements, not any framing of them. Their caveat travels in the source comment: the `z` statistics are **one-sample and overstate**, and native and ported **are not estimates of the same object**.
5. ⚠ **R-CUT-2 IS RECORDED AS NOT-ARISING, NOT AS DECIDED.** If R-CUT-1 is ever reversed, R-CUT-2 must be answered fresh — it has not been.
6. **Reversal path:** a register entry re-opening R-CUT-1. Nothing is minted, no pin moved, and the R1 probe machinery (`dd_twin/r1_native.m`) is kept, so the measurement is one battery away at any time.

**Next:** ⭐ **Phase 3** — the largest remaining gap and the reason §4 items 1 and 2 are still open (eight rows PARKED / PARKED-BEHIND). Also `5.6g`, `5.6h`, `5.6i`, `4b-M1`, `3.8C`, `M10`.
