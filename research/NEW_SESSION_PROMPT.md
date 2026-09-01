# ⛔ SUPERSEDED — THE DRIVER IS NOW `research/next_session.md`

<!-- repo-head: 73a40b69 | written: 2026-09-01 -->

**Invoke in a NEW session:** *"read and implement research/next_session.md"*

---

This file was the dd-twin session driver from 2026-08-20 to 2026-09-01. On **2026-09-01** the
principal asked for the next session to be written into **`research/next_session.md`**, and it was.

⛔ **THIS FILE IS NOT A SECOND DRIVER AND MUST NOT BECOME ONE.** It is reduced to a pointer rather
than deleted, because several artefacts cite it by name in their own comments —
`dd_twin/aux/run_guard_sweep.sh`, `dd_twin/aux/check_zero_lock.py` and
`dd_twin/aux/coverage_map_pin.txt` — and a citation that resolves to a *stale driver* is worse than
one that resolves to a signpost. ⚠ **None of those three READS this file**; all three merely
mention it, so nothing breaks by its being short.

⭐ **WHY THERE IS EXACTLY ONE DRIVER, DELIBERATELY.** `run_guard_sweep.sh`'s own header records
what happened the last time this programme kept load-bearing content in a prose file that is
rewritten every session: **Check H lived only in this file's §E command block, was in no automated
path at all, and had been FAILING for a day on a real replication defect while every other guard
stayed green** (§1.-244). The lesson was *"a list of guards kept in prose is a list that silently
shrinks"* — and **two competing drivers is the same failure with a second copy to disagree with.**

**Everything that was here is in `research/next_session.md`**, rewritten from the state actually
left: the orientation, the verified state table, the authorization and its fences, the
`AU_PQ` split specification, the protocol, the commands and the traps.

**Historical content is in git history** (this file's last substantive version is at `73a40b69`).
Rulings are in **`research/open project issues.md`**, which is authoritative for them and is not
rewritten each session — the §1.-244 lesson applied to the register itself.
