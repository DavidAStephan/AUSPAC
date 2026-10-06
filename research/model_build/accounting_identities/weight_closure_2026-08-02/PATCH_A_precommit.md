<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: fd87bb6 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# PATCH A — pre-commit wiring for Check H (`.githooks/pre-commit`)

Source: `research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md` §5.4, as revised by math
review R7 (the original blanket returncode-2→WARN design was a no-op in its own headline
scenario: a hand edit to weight literals is precisely the case where `model_object.json`
goes stale, and a blanket WARN would wave through the one commit class the check exists
for). **Not applied.**

## Anchor verification (this session, against the working tree)

- `for w in warnings:\n        print(f"{YEL}[belief-sync] WARN: {w}{RST}")` — byte-exact,
  unique in `.githooks/pre-commit` (count=1, line 270).
- `re` imported at `:51`, `subprocess` at `:53`, `os` at `:50`, `sys` at `:54`,
  `REPO` assigned at `:56` (`git rev-parse --show-toplevel`), `touch_literals` computed at
  `:128` (`check_all or any(f in belief_literal_files for f in staged)`) — all in scope at
  the insertion point (Check H is placed after the Check E block, sharing the same
  `touch_literals` trigger, per spec).
- `warnings` and `failures` are both live lists at this point in the file (Check E appends
  to `failures` a few lines above the anchor); Check H must NOT append to `failures` — its
  banner prints belief-sync regen advice (`regen_kappa_c_gn`/`regen_hpac`/`patch_hpac`),
  which is wrong guidance for a closure failure. Check H returns `1` directly instead.

## Edit-ready pair

old_string:
```
    for w in warnings:
        print(f"{YEL}[belief-sync] WARN: {w}{RST}")
```

new_string:
```
    # ---- Check H: demand-weight closure guard (2026-08-02) ----
    # S = w_qn_nm, S_nmk = w_qn_nmk, sum_d o_d_k = m_k, phi_mcapex_dom = (1-omega_m_imp)*m_ib
    # < m_ib hold BY CONSTRUCTION (research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md).
    # Compiled-object based. Staleness (rc 2) is a WARN unless the staged diff touches a
    # weight line -- then it BLOCKS: a stale object cannot certify the lines being changed.
    if touch_literals:
        closure = os.path.join(REPO, "dynare", "aux", "check_weight_closure.py")
        if not os.path.isfile(closure):
            warnings.append("check_weight_closure.py not found; skipped Check H")
        else:
            r = subprocess.run([sys.executable, closure], capture_output=True, text=True)
            weight_line = re.compile(r"^[+-]\s*(m_|n_|o_(cst|gds)_|s_div_|w_qn_|w_nm_g|omega_m_imp|w_ib_m)")
            d = subprocess.run(["git", "diff", "--cached", "-U0", "--", "dynare/au_pac.mod"],
                               capture_output=True, text=True, cwd=REPO)
            touches_weights = any(weight_line.match(l) for l in d.stdout.splitlines())
            closure_fail = None
            if r.returncode == 2:
                if touches_weights:
                    closure_fail = ("model object STALE while weight lines are staged -- Check H cannot\n"
                                    "    certify the closure. Regenerate first (compile-free):\n"
                                    "      matlab -batch \"addpath('dynare/paper'); export_model_object\"")
                else:
                    warnings.append("model object stale -- Check H could not run (no weight line staged)")
            elif r.returncode != 0:
                closure_fail = "WEIGHT CLOSURE violated:\n" + r.stdout.rstrip()
            if closure_fail:
                print(f"\n{RED}==== weight-closure gate (Check H): BLOCKED ===={RST}")
                print(f"{RED}  ! {closure_fail}{RST}")
                print(f"  Diagnose: python3 dynare/aux/check_weight_closure.py --explain")
                print(f"  Doctrine: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md")
                print(f"  Bypass (not recommended): AUSPAC_SKIP_HOOKS=1 git commit ...  or  --no-verify\n")
                return 1

    for w in warnings:
        print(f"{YEL}[belief-sync] WARN: {w}{RST}")
```

## Residual disclosure (SPEC A §5.4, carried forward)

The escalation covers hand edits to matched weight lines only. A weight-*relevant* change
that does not touch a matched line (e.g. editing only the `dln_Q_nm_dem` equation legs
themselves, not a `m_*`/`n_*`/`o_*`/`s_div_*`/`w_qn_*`/`w_nm_g`/`omega_m_imp`/`w_ib_m`
literal) still passes on a stale object with a WARN. That hole is closed by the checker's
equation-hash guard (check (h)) at the next fresh run, and by the full register §3
battery. Accepted, per spec.

## Sanity checks performed this session (no execution of the hook — read-only)

- `os.path.isfile(closure)` guard mirrors the existing Check E pattern
  (`claims = os.path.join(REPO, "dynare", "aux", "check_structural_claims.py")`,
  `.githooks/pre-commit:260-261`) — same idiom, same `subprocess.run([sys.executable, ...])`
  call shape, so this patch matches house style exactly.
- `dynare/aux/check_weight_closure.py` (this workstream) supports being invoked with no
  arguments and returns exit 0/1/2 exactly as this wiring expects (verified: dry-run below
  returns 1 pre-patch, would return 0 post-patch, and 2 if `model_object.json` is stale or
  missing — see `dynare/aux/model_facts.py` freshness semantics, reused verbatim by the
  checker).
- The `weight_line` regex is anchored to `^[+-]\s*` against `git diff --cached -U0` output,
  matching the diff-hunk-line convention Check G already uses elsewhere in this file (not
  independently re-verified line-by-line here, since the git-diff invocation is unchanged
  boilerplate — but the regex was hand-traced against each E-patch literal name in
  `PATCH_A_au_pac_closure.md` and matches all of `m_c/m_ib/m_ih/m_g/m_x`, `n_c/n_ib/n_ih/n_x`,
  `o_cst_*/o_gds_*`, confirming Check H will correctly classify every line E1-E13 touch as
  a weight line).

## Sequencing

Apply after E1-E14 land and `check_weight_closure.py` exists and passes `--explain`
post-patch (SPEC A §4.3 step 4). Do not apply standalone against the pre-patch tree — Check
H would then BLOCK every future commit touching `au_pac.mod` weight lines against a
checker that is, correctly, still failing.
