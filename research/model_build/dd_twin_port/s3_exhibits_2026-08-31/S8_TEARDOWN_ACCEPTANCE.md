# S8 — THE MATLAB TEARDOWN SEGFAULT: DATED WRITTEN ACCEPTANCE (2026-08-31)

<!-- register §1.-232; authorization: the principal's "Implement what you recommend"
     (this session). The workflow S8 row's second branch, taken inside the time-box. -->

**The fact.** After heavy PF work, `matlab -batch` intermittently dies at PROCESS EXIT
with a segmentation violation (observed again this session: `S10A_pf.log` 18:08:42,
`run_s3.log` 18:33:40 — both AFTER every report file was already written and stamped).

**The diagnosis, as far as it goes (time-boxed).** The faulting stack is entirely inside
MATLAB/system libraries: `mnFatalSignalHandler` → `_sigtramp` → **`_pthread_tsd_cleanup`
inside `_pthread_exit`** (thread-local-storage destructors at process teardown), with
`libmwfl`/`libmwmcr` handling the terminate. **No repo `.m`, no Dynare mex frame appears
in the faulting path.** This is MATLAB R2026a's own multi-threaded teardown on
darwin-arm64 after the PF stack's heavy mex/threading use — not reachable from this
repository's code, and §1.-66 documented the class from the project's first weeks
("MATLAB R2026a can segfault at teardown after successful work").

**The acceptance.** The defect is ACCEPTED as an environment property under the standing
report-token doctrine, which already makes it harmless BY CONSTRUCTION:
- every runner and battery is judged by its REPORT FILES' final tokens and mtimes, never
  by the process exit code (§1.-66; trap 43's mtime check is the enforcement);
- the crash fires strictly AFTER the work — both observations this session postdate their
  run's last report write;
- `run_step.sh`'s `.done` token is built from the report files, not the exit codes.

**What would re-open this**: a segfault whose stack contains a repo or Dynare frame, or
one that fires BEFORE a report token is written (i.e. work lost). Neither has ever been
observed. Until then, no further diagnosis is scheduled.
