# RESUME — AUSPAC VAR-expectations fix plan (workflow handoff)

**Date:** 2026-06-08. **Why this file:** a background ultracode workflow is generating the staged,
BK-gated plan to align AUSPAC with the ECB-BASE/MC VAR-expectation architecture (fix the non-monetary
blow-up). It may not have finished before the session ended. Everything completed is journaled and
recoverable.

## What was decided (locked, fold into any resume)
- **Ambition = BOTH, STAGED.** Stage 1 = faithful VAR-expectation cleanup (de-risk, BK-gated, ideally
  bit-identical IRFs). Stage 2 = deep accumulator re-architecture to fix the non-monetary blow-up.
- **Anchors = HYBRID policy.** Estimate the long-run target/anchor where AU data identifies it;
  calibrate or exogenously source (FRED/RBA/SPF/ABS, ECB-MC style) where it doesn't.

## The core finding driving the plan
AUSPAC's REGIME=0 VAR-dl model (main, production) is **monetary-validated only**. Non-monetary shocks
blow up regime-agnostically (1% govt → ln_Q +116.9%) because the unit roots live in **FREE in-model
accumulators** (`yhat_nm` au_pac.mod:1846; `nfa_gdp` :2395) that integrate persistent demand — whereas
ECB-MC quarantines unit roots in **external random-walk targets** and defines gaps relative to them
(output-gap target = 0). Stage 2 closes that divergence. Full diagnosis: `MCE_FAILURE_INVESTIGATION_2026-06-08.md`.

## Status: original run FAILED, continuation running
The first run (`wf_6373a4e6-d15`) failed at 12/24 agents — several schema verifiers (and the ws2 design)
finished without calling StructuredOutput. The 5 recon + 4 designs are cached. A **lean all-prose
continuation** was built that reuses the cached work, designs the missing **ws2 (de-accumulate yhat_nm)**,
verifies all 5 work-streams, and integrates → **run `wf_b0fa5eb5-4fc`**, script `dynare/continue_var_fix.js`.

## How to resume the workflow
1. **Resume the CONTINUATION (preferred):**
   `Workflow({scriptPath: "/Users/davidstephan/Documents/AUSPAC/dynare/continue_var_fix.js", resumeFromRunId: "wf_b0fa5eb5-4fc"})`
   Completed `agent()` calls return from cache; only the remaining ones re-run.
   - Rebuild the continuation script from the original journal if needed: `python3 dynare/build_continue.py`.
2. **Cross-session fallback (if resume can't see the cache):** the completed agent results are durably
   captured in `VAR_FIX_PLAN_WIP.md` (auto-extracted from the journal). Either (a) re-launch the workflow
   fresh (the script is the file above), or (b) hand-author a continuation from the journal:
   - Journal: `…/subagents/workflows/wf_6373a4e6-d15/journal.jsonl` and the per-agent
     `agent-<id>.jsonl` transcripts in the same dir.
   - Re-run the extractor any time: `python3 dynare/extract_wip.py` (regenerates `VAR_FIX_PLAN_WIP.md`).

## Artifacts
- `VAR_FIX_PLAN_WIP.md` — readable partial plan, auto-regenerated as agents complete (the durable record).
- `dynare/extract_wip.py` — the journal→markdown extractor (idempotent; re-run any time).
- `MCE_FAILURE_INVESTIGATION_2026-06-08.md` — the diagnosis the plan is built on.
- Workflow script: `…/workflows/scripts/auspac-var-expectations-fix-plan-wf_6373a4e6-d15.js`.
