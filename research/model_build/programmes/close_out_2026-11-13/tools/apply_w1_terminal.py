#!/usr/bin/env python3
"""apply_w1_terminal.py [ROOT] [--check] -- programme CO, ROW CO-W1 (register 1.-1174, 2026-11-13): the PF gate's W1 wall
(guess-independence of the MCE no-shock solve) failed from COAF1 on (8.286e-08; COF1 6.979e-07) because review row 4.1 (register
1.-1173) put AU_PI_GAP(+1) in the MCE consumption target and pf_solve_auspac gave that lead NO terminal treatment: its T+1 column
was the guess's (sim1 never solves it), so ramp A and chain B solved two different boundary problems.

Edits ONE file under ROOT: auspac/model/pf_solve_auspac.m. Every other PF entry point (pf_solve_pereq, pf_solve_ramp,
pf_solve_ramp_pereq, pf_solve_fp, pf_uref_auspac, pf_exhibit_setup, scenario/fwd_setup's mce_solve/hy_solve, optcontrol_run's
fwd_eval -> F.solve) reaches the terminal column only through pf_solve_auspac, so they inherit the fix; pf_grow_continue (guess
only -- the terminal it writes is now overwritten) and pf_termpe (PE_MCE_* only) need nothing.

  - DERIVES from M_.lead_lag_incidence(end,:) > 0 the endogenous variables that carry a lead and sit in NONE of the treated sets
    (a.ipe, ipvf, iyhT, iuT, ipuT, ilaux, ilroot) and puts them on the flat one-step fixed point y(T+1) = SOLVED y(T) in the kfp
    loop, in hasfp, in the fpmv convergence measure and in fb5_move (signature + its one call site).
  - fb5_move also gains the UIP terminal iuT, which its "VERBATIM" comment claimed and its body omitted.
  - d.nflatfp, d.flatfp (names), d.fpmv (final boundary move) reported.
  - leadterm 'flat'/'ar': the generic set is EMPTY (pre-CO-W1 behaviour). Negative controls (opt.maxit, no opt.polish): one pass,
    no extra step, unchanged.

ROOT defaults to the repo this script sits in (parents[5]); pass a COPY's root to dry-run. --check prints the unified diff and
writes nothing. Every anchor is asserted to occur exactly once; the script refuses if 'ROW CO-W1' is already in the file; the new
text is computed in memory and written only if every anchor held.
"""
import argparse, difflib, sys
from pathlib import Path

REL = 'auspac/model/pf_solve_auspac.m'
TAG = 'ROW CO-W1'
HDR = 'ROW CO-W1 (programme CO, register 1.-1174, 2026-11-13)'

EDITS = []   # (name, old, new)

# ---- E1: derive the untreated-lead set, after every treated set exists (iyhT/iuT/ipuT are built just above) ----------------
E1_OLD = "nnewt = 0; nr1 = 0; r1last = ~strcmp(getenv('PF_R1_LAST'), '0');"
E1_NEW = (
    f"% ⭐ {HDR}: EVERY OTHER LEAD takes the flat one-step FIXED POINT y(T+1) = SOLVED y(T), DERIVED from the\n"
    "% compiled lead incidence, never from a name list. MEASURED NEED: review row 4.1 (register §1.-1173) put AU_PI_GAP(+1) in the MCE\n"
    "% consumption target, a lead in none of the sets above, so its T+1 column was the GUESS's (sim1 never solves it): ramp A carried a\n"
    "% 51-quarter extrapolation, chain B a 101-quarter one, and W1 read 8.286e-08 (COAF1) / 6.979e-07 (COF1) with A-B 4.47e-4 at Q200 --\n"
    "% the L86A class ROW 7.5(i) fixed for the lead chains (two guesses, two terminals). iflat = carries a lead AND is in none of a.ipe\n"
    "% (termPE), ipvf (the 0 pin), iyhT, iuT, ipuT, ilaux, ilroot. Flat, not 0: a gap that has not closed by T (AUSPAC's gaps park under\n"
    "% a permanent shock) would make a 0 pin a terminal wedge -- the reason AU_PV_YH left its 0 pin (ROW 10.0b, L82A).\n"
    "% Under opt.leadterm 'flat'/'ar' (attribution modes) the set is EMPTY: those modes keep their pre-CO-W1 terminal byte for byte.\n"
    "% A negative control (opt.maxit, no opt.polish) still gets ONE pass and NO extra step; the flat value is assigned before that pass,\n"
    "% as the lead auxiliaries' is. A set that does not contract shows as d.termfp = 41 (the cap) with d.fpmv > 1e-14.\n"
    "iflat = [];\n"
    "ltco = 'fp'; if isfield(opt, 'leadterm') && ~isempty(opt.leadterm), ltco = opt.leadterm; end\n"
    "if strcmp(ltco, 'fp') && M_.maximum_lead > 0 && ~isempty(M_.lead_lag_incidence)\n"
    "    ilead = find(M_.lead_lag_incidence(end, :)' > 0);\n"
    "    itreated = [a.ipe(:); iyhT(:); iuT(:); ipuT(:); ilaux(:); ilroot(:)];\n"
    "    if exist('ipvf', 'var'), itreated = [itreated; ipvf(:)]; end\n"
    "    iflat = setdiff(ilead, itreated);\n"
    "end\n"
    + E1_OLD
)
EDITS.append(('E1 derive iflat', E1_OLD, E1_NEW))

# ---- E2: hasfp + fpmv initialised (a negative control breaks before the loop body sets it) ---------------------------------
E2_OLD = "~isempty(iuT); pu_tau0 = NaN;"
E2_NEW = "~isempty(iuT) || ~isempty(iflat); pu_tau0 = NaN; fpmv = NaN;"
EDITS.append(('E2 hasfp', E2_OLD, E2_NEW))

# ---- E3: the flat terminal, assigned with the other fixed-point terminals before each pass's solve -------------------------
E3_OLD = "oo = perfect_foresight_solver(M_, options_, oo);"
E3_NEW = (
    f"if ~isempty(iflat), oo.endo_simul(iflat, end) = oo.endo_simul(iflat, end-1); end   % {TAG}: y(T+1) = SOLVED y(T), every untreated lead\n"
    + E3_OLD
)
EDITS.append(('E3 flat terminal in kfp loop', E3_OLD, E3_NEW))

# ---- E4: fb5_move call site ------------------------------------------------------------------------------------------------
E4_OLD = "&& fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA) > 1e-14;"
E4_NEW = f"&& fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA, iuT, iuD, iflat) > 1e-14;   % {TAG}: + iuT, iflat"
EDITS.append(('E4 fb5_move call', E4_OLD, E4_NEW))

# ---- E5: fpmv in the loop --------------------------------------------------------------------------------------------------
E5_OLD = "if fpmv <= 1e-14, break; end"
E5_NEW = (
    f"if ~isempty(iflat), fpmv = max([fpmv; abs(oo.endo_simul(iflat, end-1) - oo.endo_simul(iflat, end)) ./ max(1, abs(oo.endo_simul(iflat, end-1)))]); end   % {TAG}\n"
    + E5_OLD
)
EDITS.append(('E5 fpmv', E5_OLD, E5_NEW))

# ---- E6: reported fields ---------------------------------------------------------------------------------------------------
E6_OLD = "d.polish = npolish;"
E6_NEW = (
    f"d.nflatfp = numel(iflat);                                              % {TAG}: variables on the generic flat terminal (0 = none)\n"
    "d.flatfp  = M_.endo_names(iflat)';                                     % ... and their names, so a gate can print which took it\n"
    f"d.fpmv    = fpmv;                                                       % {TAG}: final boundary move; > 1e-14 with termfp = 41 = the CAP bound, NOT a fixed point\n"
    + E6_OLD
)
EDITS.append(('E6 d fields', E6_OLD, E6_NEW))

# ---- E7: fb5_move signature ------------------------------------------------------------------------------------------------
E7_OLD = "function fpmv = fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA)"
E7_NEW = "function fpmv = fb5_move(oo, iyhT, iyhD, ilaux, ilsrc, ipuT, ipuL, ipuU, ipuX, ipuA, iuT, iuD, iflat)"
EDITS.append(('E7 fb5_move signature', E7_OLD, E7_NEW))

# ---- E8: fb5_move body: the UIP terminal (claimed VERBATIM, omitted since RV1.3) and the flat set ----------------------------
IPU = ("if ~isempty(ipuT), pt = ipuL*(oo.endo_simul(ipuU, end-1) - oo.exo_simul(end-1, ipuX))/100 - oo.endo_simul(ipuA, end-1); "
       "fpmv = max(fpmv, abs(pt - oo.endo_simul(ipuT, end))/max(1, abs(pt))); end")
E8_OLD = IPU + "\nend\n"
E8_NEW = (
    IPU + "\n"
    f"% {TAG}: the UIP terminal (ROW RV1.3) was in the loop's measure but not here, so a pass on which ONLY it moved took an R1 step the\n"
    "% next pass discards (cost, never correctness: the loop's own fpmv carried it). Now verbatim again, with the generic flat set.\n"
    "if ~isempty(iuT), pu3 = oo.endo_simul(iuD(1), end-1) - (oo.endo_simul(iuD(2), end-1) - oo.endo_simul(iuD(3), end-1)); fpmv = max(fpmv, abs(pu3 - oo.endo_simul(iuT, end))/max(1, abs(pu3))); end\n"
    "if ~isempty(iflat), fpmv = max([fpmv; abs(oo.endo_simul(iflat, end-1) - oo.endo_simul(iflat, end)) ./ max(1, abs(oo.endo_simul(iflat, end-1)))]); end\n"
    "end\n"
)
EDITS.append(('E8 fb5_move body', E8_OLD, E8_NEW))


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('root', nargs='?', default=str(Path(__file__).resolve().parents[5]))
    ap.add_argument('--check', action='store_true', help='print the unified diff; write nothing')
    args = ap.parse_args()
    path = Path(args.root) / REL
    if not path.is_file():
        sys.exit(f'apply_w1_terminal: {path} not found (ROOT = {args.root})')
    old = path.read_text(encoding='utf-8')
    if TAG in old:
        sys.exit(f"apply_w1_terminal: '{TAG}' already in {path} -- refusing to apply twice")
    new = old
    for name, a, b in EDITS:
        n = new.count(a)
        if n != 1:
            sys.exit(f'apply_w1_terminal: anchor {name} occurs {n} times (expected exactly 1) -- nothing written')
        new = new.replace(a, b, 1)
    # post-conditions: the call and the definition agree, and every new field is present once
    assert new.count('iuT, iuD, iflat)') == 2, 'fb5_move call/definition disagree'
    for s in ('d.nflatfp = ', 'd.flatfp  = ', 'd.fpmv    = ', 'iflat = setdiff('):
        assert new.count(s) == 1, s
    diff = ''.join(difflib.unified_diff(old.splitlines(True), new.splitlines(True), fromfile='a/' + REL, tofile='b/' + REL))
    if args.check:
        sys.stdout.write(diff)
        print(f'\napply_w1_terminal --check: {len(EDITS)} anchors held; nothing written ({path})', file=sys.stderr)
        return
    path.write_text(new, encoding='utf-8')
    print(f'apply_w1_terminal: wrote {path} ({len(EDITS)} edits)')


if __name__ == '__main__':
    main()
