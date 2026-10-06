# ⛔ RULING NEEDED (S-4) — port #1 of the PORT ORDER failed twice under its own pre-registered clauses

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 0f27270f (tree restored to it) | written: 2026-08-24 -->

**What happened.** P52 (the consumption INCOME OBJECT, `AU_HH_YPOT = exp(Y*) − w_nm_g·G`) did what it
was built to do — `eps_g`/consumption sign restored, the DEFECT retired, and the monetary consumption
phase gap CLOSED (Q10 = Q10, from Q18) — and was **killed by K3**: removing the labour-income object
exposed the twin's unported rate response (policy rate 5.8× production on `eps_s`), which the old
object had been cancelling; five sign DEFECTs appeared (`eps_s`/C, `eps_pibar_au`/C+M, `eps_wdr`/C+IH)
and three unported counts rose. P53 (production's host wage-bill leg `alpha_c_wb` = 0.18, the
missing half) kept every chain wall and the phase pass, and was **killed by K1**: PF PHASE-2's
cold-init baseline solve diverges on the new level auxiliary (diagnosed, §2 of `FINDINGS_P53.md`).
Driver §4(5): the same stage failing twice needs a ruling. The tree is restored to HEAD.

**The options, with what each costs and what each asserts.**

- **(A) Re-order the port sequence — a rule, from a measurement.** The measurement: P52's five new
  DEFECTs are all consumption or its knock-ons on shocks where the twin's POLICY-RATE response is
  4–6× production's (`eps_s` −2.11 vs −0.36 pp; `eps_pibar_au`; `eps_wdr`). The income object is
  right by the compiled model (FINDINGS_P52 §2) and is masked by the rate response. Port
  **policy + pQ (row 8/9) before re-applying P52**. Cost: the two hardest blocks first (D3 loop).
- **(B) Re-apply P52 and pin its five DEFECTs OPEN with the candidate block `policy`/`pQ` named** —
  the state is then honest (Check Z FAIL, as today, with 16 OPEN instead of 14) and the phase
  closure and the `eps_g` retirement are LIVE. It requires the principal to accept that the
  equivalence pin's unported counts for `exports`/`pQ`/`consumption-remainder` move UP once (the
  ratchet is monotone downward by design — that is a ruling, not an edit). Cost: one seal cycle
  (the P52 half of the patch; ≈ 40 min MATLAB).
- **(C) P54 = P52 + P53 with `AU_WB_L` re-centred** (a constant, no economics) so the cold-init
  path converges; then the equivalence battery scores P53-B for the first time. Cost: one seal cycle;
  risk: K3 may still fire (the rate response is unchanged), which would make (A) the answer anyway.
- **(D) Leave it: P52/P53 stay killed, port #2 (mining) proceeds.** The `eps_g`/consumption DEFECT
  stays OPEN and the consumption phase stays at Q18.

**Recommendation: (A), with (C) run as the FIRST cycle after policy+pQ land** — it is the only
option in which no ratchet moves up and no wall is re-read, and the measurement that motivates it is
already on file. If the principal prefers the phase closure live now, (B) is honest and cheap; it
should be recorded as a ruling that lets three unported pins rise once.

**What is NOT being asked.** No wall, band, licence or pin has been touched; nothing is committed;
production untouched and not re-run.
