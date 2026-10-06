# RDP COMPLETE — the driver's five criteria, each closed

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

The §5(6) completion report of `research/sessions_archive/NEXT_SESSION_dd_twin_RDP.md`. Rules **P40–P46**,
pre-registered, **none edited after its run**.

⛔ **NOTHING IS COMMITTED.** The tree is dirty and reported. **The human commits.**

---

## §1 THE FIVE CRITERIA

| # | criterion | closed by |
|---|---|---|
| **1** | **IRF PARITY IS COMPLETE** | Six comparisons + one null-port verdict; **25 of 25** unattributed legs given a MEASURED classification (20 localised, 5 honestly multi-source). `shock_battery_report.txt`, `phase_attribution_report.txt`. |
| **2** | **THE PAPER DESCRIBES THE MODEL IT DOCUMENTS** | `RDP_SECTION_VERDICTS.md`: every `S01…S12` **and** appendix `A–G` carries a written verdict — **1 REWRITE · 5 AMEND · 6 RETENTION · 1 DEFERRAL**. |
| **3** | **THE THREE DEFERRED CONSUMER CHECKS RE-POINTED AND GREEN** | `check_appendix_tables` ✅ · `check_appendix_b` ✅ · `check_paper_dims` ✅ **(RE-SCOPED for the twin, with a live control)**. |
| **4** | **THE PAPER BUILDS** | `build.sh` exit 0, `main.pdf` **1.77 MiB**, **zero undefined references** — the **build** checked, not the diff. |
| **5** | **NO PUBLISHED NUMBER IS UNGUARDED** | **Check U** extended to Stage 1 and to the paper: **37** registry claims, explicit, with a **proved visible-failing control**. |

## §2 ⛔ WHAT A READER MUST NOT CONCLUDE

1. **NOT that the twin's responses are the right size.** **81 of 83** magnitude comparators sit
   outside the retained band and **compute no flag**. That is unchanged and now measured across
   ten shocks instead of one.
2. **NOT that phase matches.** **71 of 74** decidable peak-quarter legs miss. The 25 that had no
   attribution now have one; **an attribution is not an agreement.**
3. **NOT that the RDP now describes the twin.** It describes **two forms** and says which is
   authoritative for what. Every number in it is still the **certified reference vintage's**, and
   §1's criterion 2 was met by supplying an **absence** — the paper never said there were two
   models — not by replacing numbers.
4. **NOT that D1 is settled.** A NAIRU shock in a model whose NAIRU is gap-identified is exactly
   where the circularity shows, and it showed: `eps_ustar` misses phase by 59 quarters. **Reported,
   not fixed**, as the driver required.
5. **NOT that `AU_X` has a phase verdict.** Three attribution chains terminate at a twin PAC host
   **nobody has ever adjudicated** — parity 1 does not carry trade. **A real gap, reported as one.**
6. **NOT that the paper is now free of stale values.** Check G reads it for the first time and
   found **16**; **3 were corrected, 2 marked, 7 adjudicated as detector false positives.** The
   sweep is advisory and the blocking form judges added lines only.
7. **NOT that anything is committed.**

## §3 THE FOUR RESULTS WORTH REMEMBERING

1. ⭑⭑⭑ **A NAMED COUNTERPART IS NOT NECESSARILY A NORMALISABLE ONE.** The driver's own table gave
   `AU_POP_L` for `eps_pop_bar`; it reaches effective labour through **no path**, so the certified
   normalisation base is **exactly zero** and the arm compares nothing. Derive the object the
   normalisation is defined on, never trust the shock's name.
2. ⭑⭑ **THE TWIN'S LONG-RUN SUPPLY ARITHMETIC IS GOOD AND ITS SHORT-RUN DEMAND TRANSMISSION IS
   NOT.** A permanent +1 % population gives **+0.862 %** against a certified **+0.963 %** — a 10 %
   miss where 50–500 % is ordinary. Two separate facts about the same model.
3. ⭑⭑⭑ **A KILL CLAUSE THAT NAMES ITS OWN DIAGNOSIS IS A HYPOTHESIS WEARING A RULE'S CLOTHES.**
   P42's K2 said *"the node table is wrong"*; the node was correct and the solver's absolute
   `dynatol.f` was the floor. Kill on the **symptom**; diagnose afterwards.
4. ⭑⭑⭑ **NO GUARD READ A PARAMETER VALUE IN THE PAPER, AND THE GAP HAD A PUBLISHED INSTANCE.**
   `kappa_w` was quoted at **280.23 in twelve places across six files** against a compiled
   **289.8781** — the paper one Leg-D firing behind, **contradicting its own generated Appendix D**,
   and saying *"fired three times"* where the model records a fourth. Found only because I made a
   *different* error in the same file and followed it.

## §4 WHAT REMAINS OPEN — sized, not hidden

* **`AU_X` / `AU_M` phase** — twin PAC hosts with no §1.-125 ruling. Adjudicating them is the
  §1.-125 exercise repeated for trade. **~1 day.**
* **The 5 `eps_s` (M) legs** — the demand identity is genuinely multi-source under an
  appreciation. Localising them needs a contribution decomposition **through time**, not at the
  peak. **~0.5 day.**
* **P40's C3 negligibility threshold is not unit-invariant** — `policy_rate_qtr_pp` (0.0063) fell
  below the 0.01 line while `policy_rate_ann_pp`, the **same series ×4**, did not. **Disclosed,
  deliberately not fixed**: changing a pre-registered criterion after seeing what it caught is what
  non-negotiable 6 forbids. A successor may adopt a per-object criterion **with this history
  recorded**.
* **The 7 adjudicated Check-G false positives in the paper.** Each is the detector matching a
  name whose value belongs to a *different object*, and each value below is quoted deliberately
  and disagrees with the compiled model **[superseded]**:
  `kappa_w = 0.3432` **[superseded]** — the underlying slope in native units, not the literal;
  `gamma_w = 0.5021` ×2 **[superseded]** — the detector reading the *result* of `1-λ_w-γ_w`;
  `rho_g = -0.19` **[superseded]** — an OLS estimate the text explicitly contrasts with the
  calibration; `beta_u = 64.4` **[superseded]** — a units bridge that self-explains on its own
  line (`= 0.644 × 100`); `w_m = 0.0066` / `w_m = 0.1180` **[superseded]** — the belief-Okun and
  nominal-share weights (`w_okun_m = 0.006637`), a different parameter from `w_m`.
  **Not added to the allowlist** — its own header says every entry is a permanent blind spot, and
  five names to silence an advisory sweep is the wrong trade.
  ⭑ **Check G blocked on this very list when it was first written**, which is the guard behaving
  correctly: a document that quotes stale values must say it is doing so.
* **Everything `PORT_COMPLETE.md` §6 already lists** — D1, D3, `W3e`, `AU_PIW_GAP`, the guard set,
  magnitudes, phase. Unchanged by this pass.

## §5 THE STANDING STATE

**Eleven battery tokens unchanged. `CHECK T: PASS` · `Check U PASS` (37 claims) · `CHECK V: PASS` ·
`Check W PASS` · `CHECK X: 2 OPEN/FAIL` (by design) · `CHECK Y: PASS`.** The parity record is still
**SEALED** and was never written to. `git hash-object dynare/au_pac.mod` =
`81152876c356c591092d579de017fe671ace2b20`, **verified before and after** the one production
recompile (gitignored derived files only). `dd_twin/model/consumption_joint.mod` =
`e74c964f62c3629075c33495c22dc31ad03df6b0`, untouched.

**Seven pre-registered rules. Twenty-six predictions scored verbatim — three refuted, one held
vacuously and said so, one half-refuted, six open ones answered. Every refutation produced a
finding, and three of the seven rules exist only because their predecessor was wrong.**
