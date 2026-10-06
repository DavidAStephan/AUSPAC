#!/usr/bin/env python3
"""apply_NL4E4c.py -- ROW NL4-E4c: AU_IV_L, the inventory-flow identity, moves from the CURRENT
form (built off AU_IV_GAP, itself AU_IV_STOCK - AU_IV_STOCK(-1)) to the EXACT stock difference
IV_STOCK*e^{Y*} - IV_STOCK(-1)*e^{Y*(-1)} + BUF_M
(research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E4c_AMENDMENT.md, R121, R129, register 1.-664).
T0 verdict BUILD (nl4_e4_t0.m -> nl4_e4_t0.txt: no-shock max|wedge| 2.772691e-02 >= 1e-4 loaded
onto AU_IV_L, worst arm ratio 8.305936e-02 on eps_tot_perm >= 0.01).

THE OBJECT (spec sec0). Today (supply.mod:1290/:1294/:1327 = joint:3068/:3071/:3080):
  AU_IV_STOCK = (1-au_lambda_iv)*AU_IV_STOCK(-1) + au_psi_iv*AU_Y_GAP(-1) + res;   (UNCHANGED)
  AU_IV_GAP   = AU_IV_STOCK - AU_IV_STOCK(-1);                                     (UNCHANGED)
  AU_IV_L     = AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M;                              (THIS ROW)
The exact form is IV_STOCK*e^{Y*} - IV_STOCK(-1)*e^{Y*(-1)} + BUF_M -- it differs from today's by
the cross term IV_STOCK(-1)*(e^{Y*} - e^{Y*(-1)}), T0's own wedge_c (nl4_e4_t0.m:318). No parameter,
no variable, no new equation: the law/history/control edits below are the whole row. No cherrypick
or declaration edit, and no dyn_ols substring risk (supply.m calls no dyn_ols).

A0 (E0), BEFORE ANY WRITE: a MATLAB-free scipy read of <root>/data/dbase_updated.mat (the
NAMES__/DATA__ arrays, the apply_NL4E3.py precedent). Computes and REFUSES on:
  (a) K-REP0 -- AU_IV_L must equal fin(AU_IV_GAP)*exp(AU_YSTAR_L) + fin(AU_BUF_M) to <= 1e-12 *
      max|AU_IV_L| (relative), with AU_IV_L's NaN mask == AU_YSTAR_L's. A miss means the dbase is
      not the pre-row one -- refuse rather than build on top of an already-patched history.
  (b) H -- max_t |fin(IV_STOCK(t-1))*(e^{Y*(t)} - e^{Y*(t-1)})| over quarters where both Y* values
      are finite. BAR_L = 0.5*H, printed at %.6e and substituted as a LITERAL into control C-E4c's
      arm-L bar in supply.m (the apply_NL4E3.py "Arm-L bar" precedent: a printed number becomes a
      hardcoded literal in the generated MATLAB, not a symbolic reference the .m file cannot see).
  (c) the launch seam S = IV_STOCK(k-1)*(e^{Y*(k)} - e^{Y*(k-1)}), k = the last quarter AU_IB_M is
      finite (the twin_baseline launch convention). REFUSE if |S|/AU_YER(k) >= 1e-4 (T0 rule (a)'s
      bar in GDP-fraction terms) -- above it the seam is first-order and this script does not have
      a ruling to rebase it; that would need the principal, per the amendment finding 2.
  (d) a Check T phrase scan (dd_twin/aux/check_twin_claims.py's CLASS_D/X/R/C phrase lists,
      reproduced verbatim, the apply_NL4E3.py precedent) of every NEW text line this script writes.
Everything E0 computes and prints goes to <root>/../research/model_build/programmes/nonlinear_scope_2026-09-26/
evidence_E4c/e0.txt.

A1 (supply.mod): replace the whole [name='AU_IV_L'] equation line with the exact stock-difference
form, keeping the FARM-buffer comment.
A2 (supply.mod): insert a superseding comment line (never delete -- CLAUDE.md) restating the
one-quarter-lag loop under the new law: AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_L -> AU_YER.
A3 (build_dbase.m): replace the one-line AU_IV_L history construction with two lines -- IVP_L (the
stock at the $bn scale) and AU_IV_L as its own lagged difference plus fin(AU_BUF_M). Algebraically
identical to the pre-row series up to k0+1 (IV_STOCK(k0)=0) and wherever AU_YSTAR_L is NaN; differs
by exactly the cross term from k0+2 on. Line 1253 (the AU_REST_DEM netting) is untouched.
A4 (supply.m): insert CONTROL C-E4c (whole series, $bn, tolerances relative to max|AU_IV_L|) before
the CONTROL 8b-C3 anchor: (i) NaN mask unchanged; (ii) history == law to 1e-12*scale; (iii) fin()
does not silently drop a nonzero lagged stock; (iv) history minus the PRE-ROW form equals the cross
term to 1e-12*scale, and arm L (max|that difference|) is >= BAR_L (the E0 literal); NEG-A (lag
dropped), NEG-B (unpatched history), NEG-C (lag sign flipped) must all fire. The launch seam is also
recomputed and printed from the live dbase.

A5 (post-edit, MATLAB-free): CHECK C-LIVE-SRC -- order-independent token counts on the just-edited
supply.mod AU_IV_L line (the E4a F3 lesson: Dynare's aggregation reorders operands, so a substring
match on the SOURCE is the right level for a static, no-compile check): AU_IV_GAP 0x;
AU_IV_STOCK(-1) 1x; AU_YSTAR_L(-1) 1x; AU_IV_STOCK 2x (substring-inclusive of the lag term);
exp( 2x; AU_BUF_M 1x.

NOT BUILT HERE (battery-time hand acts, per the spec's own list): the evidence_E4c/pre/ snapshot
(every simulation/estimation/*/parameter-values.inc, simulation/identities/parameter-values.inc,
the block reports and mint files, the joint .mod's and dbase_updated.mat, the pilot_gate/
tot_parking/fiscal reports); nl_baseline_snap (NL_TAG=E4cpre); HY-S and C-HY calibrated on the
pre-tree; the pre-row W3E-R reading; pilot_gate WALL 1/WALL 2, Check H, HY-S, C-Q1 (all need a
compiled model); cpv_e4c.py (strict C-PV); nl4_e4c_controls.py (NEG-LOCK + C-LIVE on the compiled
joint); nl4_e4c_controls.m (C-NS arm L, needs a Dynare backward simulation).

Usage: python3 apply_NL4E4c.py [--root <dd_twin dir>]"""
import re
import sys
import pathlib

import numpy as np

R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL4-E4c'

# ======================================================================================================
# Check T (dd_twin/aux/check_twin_claims.py) phrase lists, REPRODUCED VERBATIM (not imported: this
# script must also work against a scratch clone that may not carry a fully-wired aux/ path) --
# the apply_NL4E3.py precedent. A hit in NEWLY WRITTEN text refuses the whole apply.
# ======================================================================================================
CLASS_D_PHRASES = [
    r'\bno\s+term\s+structure\b', r'\bresidual\s+alone\b', r'\bown\s+residual\b',
    r'\bthere\s+is\s+no\b', r'\bthere\s+was\s+no\b', r'\bhas\s+no\b', r'\bhad\s+no\b',
    r'\bhave\s+no\b', r'\bnothing\s+(?:reads|drives|feeds|pulls)\b', r'\bnot\s+wired\b',
    r'\bno\s+driver\b', r'\bis\s+absent\b', r'\bwas\s+absent\b', r'\bare\s+absent\b',
    r'\bdid\s+not\s+exist\b', r'\bdoes\s+not\s+exist\b', r'\bcannot\s+reach\b',
    r'\breach\w*\s+.{0,30}through\s+nothing\b', r'\bby\s+no\s+path\b', r'\bnever\s+moves\b',
    r'\bno\s+channel\b', r'\bno\s+transmission\b', r'\bstill\s+no\b', r'\bstill\s+absent\b',
]
CLASS_X_PHRASES = [
    r'\bis\s+exogenous\b', r'\bstays\s+exogenous\b', r'\bremains\s+exogenous\b',
    r'\bheld\s+(?:constant|fixed|flat)\b', r'\bis\s+not\s+endogenous\b',
]
CLASS_R_PHRASES = [
    r'\bread\s+by\s+nothing\b', r'\bnothing\s+reads\b', r'\bno\s+reader\b', r'\bnot\s+read\s+by\s+any\b',
]
CLASS_C_PHRASES = [
    r'\bno\s+supply\s+block\b', r'\bno\s+wage\s+block\b', r'\bno\s+fiscal\s+block\b',
    r'\bno\s+financial\s+block\b', r'\bno\s+term\s+structure\b', r'\bno\s+(?:Taylor|policy)\s+rule\b',
    r'\bno\s+inflation\s+target\b', r'\bno\s+exchange\s+rate\b',
    r'carries\s+no\s+population|no\s+population\s+(?:trend|state|object)',
    r'\bno\s+(?:unemployment|slack)\s+(?:rate|gap)\b',
    r'cannot\s+construct|could\s+not\s+construct|CANNOT\s+CONSTRUCT',
]
ALL_PHRASES = CLASS_D_PHRASES + CLASS_X_PHRASES + CLASS_R_PHRASES + CLASS_C_PHRASES
CHECK_T_RE = re.compile('|'.join('(?:%s)' % p for p in ALL_PHRASES), re.I)


def scan_check_t(where, text):
    m = CHECK_T_RE.search(text)
    if m:
        sys.exit(f'apply_NL4E4c: {where}: Check T claim phrase {m.group(0)!r} found in NEWLY WRITTEN '
                  f'text -- refusing (dd_twin/aux/check_twin_claims.py phrase list)')


def edit(rel, pairs):
    """pairs: (old, new, n_exp, what). Every anchor asserted to occur EXACTLY n_exp times. ALL edits
    to one file happen in ONE call (the apply_NL6C1c.py lesson: a second edit() call on a file that
    the first call already wrote the sentinel into would wrongly refuse itself)."""
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL4E4c: {rel} already carries the sentinel -- refusing a second run')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E4c: {rel}: anchor for {what!r} found {n} times, expected {n_exp}')
        scan_check_t(f'{rel} ({what})', new)
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E4c: edited {rel} ({len(pairs)} anchors)')


# refuse a second run BEFORE any read/compute (spec sec1: "the apply refuses if SENT is already
# present in supply.mod, supply.m or build_dbase.m")
for _rel in ('blocks/supply.mod', 'blocks/supply.m', 'data/build_dbase.m'):
    _p = R / _rel
    if _p.is_file() and SENT in _p.read_text():
        sys.exit(f'apply_NL4E4c: {_rel} already carries the sentinel -- refusing a second run')


# ======================================================================================================
# A0: E0 -- MATLAB-free scipy read of dbase_updated.mat, BEFORE any write.
# ======================================================================================================
def fin(x):
    return np.nan_to_num(x, nan=0.0)


def date_at(init, k):
    """init: 'YYYYQn' string (mat's INIT__). k: 0-based row index. Returns 'YYYYQn'."""
    yr = int(init[:4]); q = int(init[-1])
    total_q = yr * 4 + (q - 1) + k
    y2, q2 = divmod(total_q, 4)
    return f'{y2}Q{q2 + 1}'


def run_e0():
    import scipy.io as sio

    dbase_path = R / 'data' / 'dbase_updated.mat'
    if not dbase_path.is_file():
        sys.exit(f'apply_NL4E4c: E0: {dbase_path} not found')
    d = sio.loadmat(str(dbase_path), squeeze_me=True, struct_as_record=False)
    names = [str(x).strip() for x in d['NAMES__']]
    DATA = d['DATA__']
    db = {n: DATA[:, i].astype(float) for i, n in enumerate(names)}
    T = DATA.shape[0]
    init = str(d['INIT__'])

    for need in ('AU_IV_L', 'AU_IV_GAP', 'AU_IV_STOCK', 'AU_YSTAR_L', 'AU_BUF_M', 'AU_YER',
                 'AU_IB_M', 'AU_REST_DEM'):
        if need not in db:
            sys.exit(f'apply_NL4E4c: E0: {need} not found in {dbase_path} -- refusing (stale dbase)')

    IVG, YS, BUF, IVL = db['AU_IV_GAP'], db['AU_YSTAR_L'], db['AU_BUF_M'], db['AU_IV_L']
    IVS, YER, IBM, REST = db['AU_IV_STOCK'], db['AU_YER'], db['AU_IB_M'], db['AU_REST_DEM']

    # -------- (a) K-REP0
    recon = fin(IVG) * np.exp(YS) + fin(BUF)
    mask_ivl, mask_ys = np.isfinite(IVL), np.isfinite(YS)
    mask_ok = np.array_equal(mask_ivl, mask_ys)
    if not mask_ok:
        sys.exit('apply_NL4E4c: E0 K-REP0: AU_IV_L''s NaN mask != AU_YSTAR_L''s -- '
                  'the dbase is not the pre-row one -- REFUSING')
    scale = float(np.nanmax(np.abs(IVL[mask_ivl])))
    ok = mask_ivl & np.isfinite(recon)
    krep0_err = float(np.max(np.abs(recon[ok] - IVL[ok])))
    krep0_bar = 1e-12 * scale
    if krep0_err > krep0_bar:
        sys.exit(f'apply_NL4E4c: E0 K-REP0: max|recon - AU_IV_L| = {krep0_err:.6e} > {krep0_bar:.6e} '
                  f'(1e-12*max|AU_IV_L|) -- the dbase is not the pre-row one -- REFUSING')

    # -------- (b) H, BAR_L
    IVSlag = fin(np.concatenate(([np.nan], IVS[:-1])))
    YSlag = np.concatenate(([np.nan], YS[:-1]))
    both_fin = np.isfinite(YS) & np.isfinite(YSlag)
    wedge = IVSlag * (np.exp(YS) - np.exp(YSlag))
    H = float(np.max(np.abs(wedge[both_fin])))
    BAR_L = 0.5 * H

    # -------- (c) the launch seam
    kidx = np.where(np.isfinite(IBM))[0]
    if kidx.size == 0:
        sys.exit('apply_NL4E4c: E0: AU_IB_M has no finite observation -- REFUSING')
    k = int(kidx[-1])
    if not (np.isfinite(REST[k]) and np.isfinite(YER[k])):
        sys.exit(f'apply_NL4E4c: E0: AU_REST_DEM({k}) or AU_YER({k}) is not finite at the launch '
                  f'quarter -- REFUSING')
    S = float(IVSlag[k] * (np.exp(YS[k]) - np.exp(YSlag[k])))
    S_over_yer = S / float(YER[k])
    date_k = date_at(init, k)

    lines = [
        'apply_NL4E4c E0 -- MATLAB-free scipy read of %s' % dbase_path,
        'K-REP0: max|fin(AU_IV_GAP)*exp(AU_YSTAR_L)+fin(AU_BUF_M) - AU_IV_L| = %.6e (bar %.6e, '
        'relative to max|AU_IV_L|=%.6f) : %s' % (krep0_err, krep0_bar, scale, krep0_err <= krep0_bar),
        'NaN mask AU_IV_L == AU_YSTAR_L : %s' % mask_ok,
        'H (max cross term over both-finite quarters, n=%d) = %.6e $bn' % (int(both_fin.sum()), H),
        'BAR_L = 0.5*H = %.6e $bn' % BAR_L,
        'launch seam: k=%d (%s), S = %+.6e $bn, S/AU_YER(k) = %+.6e, |S|/AU_YER(k) = %.6e '
        '(refusal bar 1e-4)' % (k, date_k, S, S_over_yer, abs(S_over_yer)),
    ]
    if abs(S_over_yer) >= 1e-4:
        text = '\n'.join(lines) + '\nREFUSED: |S|/AU_YER(k) >= 1e-4 -- the launch seam is first-order; ' \
                                   'this needs a ruling (principal).'
        _write_evidence(text)
        sys.exit('apply_NL4E4c: E0: |S|/AU_YER(k) = %.6e >= 1e-4 -- REFUSING (needs a ruling)' % abs(S_over_yer))

    text = '\n'.join(lines) + '\nE0: PASS -- proceeding to A1-A5.'
    _write_evidence(text)
    for ln in lines:
        print('apply_NL4E4c: ' + ln)
    return BAR_L


def _write_evidence(text):
    outdir = R.parent / 'research' / 'model_build' / 'programmes' / 'nonlinear_scope_2026-09-26' / 'evidence_E4c'
    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / 'e0.txt').write_text(text + '\n')
    print(f'apply_NL4E4c: E0 evidence written to {outdir / "e0.txt"}')


BAR_L = run_e0()
BAR_L_LIT = '%.6e' % BAR_L   # E0 prints/substitutes at %.6e (spec A0(b))


# ======================================================================================================
# A1/A2: dd_twin/blocks/supply.mod -- ONE edit() call (the exact equation + the superseding comment).
# ======================================================================================================
A1_OLD = "  AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M;   // the FARM buffer withdrawn (exports.mod says why)\n"
A1_NEW = (
    "  AU_IV_L = AU_IV_STOCK*exp(AU_YSTAR_L) - AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) + AU_BUF_M;   // "
    + SENT + " (R121): the EXACT stock difference. The FARM buffer withdrawn (exports.mod says why)\n"
)

A2_OLD = "  //   AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_GAP -> AU_YER -> AU_Y_GAP, at a one-quarter lag.\n"
A2_NEW = (
    A2_OLD +
    "  // " + SENT + " (R121): the line above is SUPERSEDED -- the law reads AU_IV_STOCK at t and t-1, "
    "so the loop runs AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_L -> AU_YER at the same one-quarter lag; "
    "AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) is predetermined and exp(AU_YSTAR_L) at t was already read.\n"
)

edit('blocks/supply.mod', [
    (A1_OLD, A1_NEW, 1, 'A1: AU_IV_L equation -> exact stock difference'),
    (A2_OLD, A2_NEW, 1, 'A2: superseding comment on the loop-direction note'),
])


# ======================================================================================================
# A5: post-edit CHECK C-LIVE-SRC (MATLAB-free): order-independent token counts on the just-edited
# supply.mod AU_IV_L line.
# ======================================================================================================
def check_live_src():
    text = (R / 'blocks/supply.mod').read_text()
    m = re.search(r"\[name='AU_IV_L'\](.*?;)", text, re.S)
    if not m:
        sys.exit('apply_NL4E4c: C-LIVE-SRC: AU_IV_L equation not found in supply.mod')
    eq = m.group(1)
    counts = {
        'AU_IV_GAP': (eq.count('AU_IV_GAP'), 0),
        'AU_IV_STOCK(-1)': (eq.count('AU_IV_STOCK(-1)'), 1),
        'AU_YSTAR_L(-1)': (eq.count('AU_YSTAR_L(-1)'), 1),
        'AU_IV_STOCK': (eq.count('AU_IV_STOCK'), 2),
        'exp(': (eq.count('exp('), 2),
        'AU_BUF_M': (eq.count('AU_BUF_M'), 1),
    }
    bad = {k: v for k, v in counts.items() if v[0] != v[1]}
    if bad:
        sys.exit(f'apply_NL4E4c: C-LIVE-SRC FAILED: {bad} (name -> (found, expected))')
    print('apply_NL4E4c: C-LIVE-SRC PASSED: ' +
          '; '.join(f'{k} {v[0]}x (expect {v[1]})' for k, v in counts.items()))


check_live_src()


# ======================================================================================================
# A3: dd_twin/data/build_dbase.m -- ONE edit() call, the two-line history reconstruction.
# ======================================================================================================
A3_OLD = "AU_IV_L     = fin(AU_IV_GAP) .* exp(AU_YSTAR_L) + fin(AU_BUF_M);   % ROW IG3: the mining buffer is inventory investment (0 on history by construction)\n"
A3_NEW = (
    "IVP_L       = fin(AU_IV_STOCK) .* exp(AU_YSTAR_L);   % ROW NL4-E4c (R121): the stock at the $bn scale, NaN exactly where AU_YSTAR_L is (the pre-row mask)\n"
    "AU_IV_L     = IVP_L - fin([NaN; IVP_L(1:end-1)]) + fin(AU_BUF_M);   % ROW NL4-E4c: the EXACT stock difference, supply.mod's law. ROW IG3: the mining buffer is inventory investment (0 on history by construction)\n"
)

edit('data/build_dbase.m', [
    (A3_OLD, A3_NEW, 1, 'A3: AU_IV_L history -> IVP_L stock-difference reconstruction'),
])


# ======================================================================================================
# A4: dd_twin/blocks/supply.m -- ONE edit() call: CONTROL C-E4c inserted before CONTROL 8b-C3.
# BAR_L is the E0 literal (spec: "printed as %.6e and substituted into A4").
# ======================================================================================================
A4_ANCHOR = "% ⭐⭐⭐ CONTROL 8b-C3 -- AU_Q_DIV_L MUST NOT HAVE SILENTLY BECOME AU_YHAT_DOM. Production's\n"
A4_BLOCK = (
    "% ⭐⭐⭐ " + SENT + " (R121) CONTROL C-E4c (whole series, $bn, tolerances relative to max|AU_IV_L|)\n"
    "c4S = dbase.AU_IV_STOCK.data; c4Y = dbase.AU_YSTAR_L.data; c4B = dbase.AU_BUF_M.data;\n"
    "c4L = dbase.AU_IV_L.data;     c4G = dbase.AU_IV_GAP.data;\n"
    "c4f = @(x) fillmissing(x, 'constant', 0); c4Sl = [NaN; c4S(1:end-1)]; c4Yl = [NaN; c4Y(1:end-1)];\n"
    "assert(isequal(isfinite(c4L), isfinite(c4Y)), 'supply " + SENT + " C-E4c (i): AU_IV_L NaN mask moved');\n"
    "c4sc  = max(1, max(abs(c4L(isfinite(c4L)))));\n"
    "c4law = c4S.*exp(c4Y) - c4Sl.*exp(c4Yl) + c4B;   c4ok = isfinite(c4law) & isfinite(c4L);\n"
    "assert(sum(c4ok) >= 100, 'supply " + SENT + " C-E4c (ii): only %d evaluable quarters', sum(c4ok));\n"
    "c4res = max(abs(c4law(c4ok) - c4L(c4ok)));\n"
    "assert(c4res <= 1e-12*c4sc, 'supply " + SENT + " C-E4c (ii): |law - dbase.AU_IV_L| = %.3e', c4res);\n"
    "c4drop = isfinite(c4Y) & ~isfinite(c4Yl) & (c4f(c4Sl) ~= 0);\n"
    "assert(~any(c4drop), 'supply " + SENT + " C-E4c (iii): fin() drops a nonzero lagged stock at %d quarters', sum(c4drop));\n"
    "c4lin = c4f(c4G).*exp(c4Y) + c4f(c4B);  c4x = c4f(c4Sl).*(exp(c4Y) - exp(c4Yl));\n"
    "c4d = c4L - c4lin;  c4okd = isfinite(c4d) & isfinite(c4x);\n"
    "c4attr = max(abs(c4d(c4okd) - c4x(c4okd)));\n"
    "assert(c4attr <= 1e-12*c4sc, 'supply " + SENT + " C-E4c (iv): history - pre-row form ~= the cross term (%.3e)', c4attr);\n"
    "c4armL = max(abs(c4d(c4okd)));\n"
    "assert(c4armL >= " + BAR_L_LIT + ", 'supply " + SENT + " C-E4c arm L: %.3e < BAR_L (" + BAR_L_LIT + ") -- the history stayed at the pre-row form', c4armL);\n"
    "c4xA = c4f(c4S).*(exp(c4Y) - exp(c4Yl));                                                 % NEG-A: lag dropped\n"
    "assert(max(abs(c4d(c4okd) - c4xA(c4okd))) > 1e-9*c4sc, 'C-E4c NEG-A did not fire');\n"
    "assert(max(abs(c4law(c4ok) - c4lin(c4ok))) > 1e-12*c4sc, 'C-E4c NEG-B (unpatched history) did not fire');\n"
    "c4lawC = c4S.*exp(c4Y) + c4Sl.*exp(c4Yl) + c4B;                                           % NEG-C: lag sign flipped\n"
    "assert(max(abs(c4lawC(c4ok) - c4L(c4ok))) > 1e-9*c4sc, 'C-E4c NEG-C did not fire');\n"
    "c4k = find(isfinite(dbase.AU_IB_M.data), 1, 'last'); c4seam = c4d(c4k);\n"
    "fprintf(fid, '\\nROW NL4-E4c CONTROL C-E4c: law==history %.3e; attribution %.3e; arm L %.6e (bar " + BAR_L_LIT + "); launch seam S=%+.6e $bn = %+.3e of GDP at %s\\n', ...\n"
    "    c4res, c4attr, c4armL, c4seam, c4seam/dbase.AU_YER.data(c4k), char(dbase.dates(c4k)));\n"
    "\n"
)
A4_NEW = A4_BLOCK + A4_ANCHOR

edit('blocks/supply.m', [
    (A4_ANCHOR, A4_NEW, 1, 'A4: CONTROL C-E4c, inserted before CONTROL 8b-C3'),
])


print('apply_NL4E4c: done')
print('apply_NL4E4c: supply.mod -- AU_IV_L equation -> exact stock difference (A1); superseding loop comment (A2)')
print('apply_NL4E4c: build_dbase.m -- AU_IV_L history -> IVP_L stock-difference reconstruction (A3)')
print(f'apply_NL4E4c: supply.m -- CONTROL C-E4c inserted before CONTROL 8b-C3, BAR_L={BAR_L_LIT} (A4)')
print('apply_NL4E4c: C-LIVE-SRC (A5) PASSED (see above)')
print('apply_NL4E4c: NOT BUILT HERE (battery-time hand acts): evidence_E4c/pre/ snapshot; nl_baseline_snap')
print('  (NL_TAG=E4cpre); HY-S/C-HY calibrated on the pre-tree; the pre-row W3E-R reading; pilot_gate,')
print('  Check H, C-Q1 (need a compiled model); cpv_e4c.py; nl4_e4c_controls.py; nl4_e4c_controls.m.')
