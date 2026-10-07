#!/usr/bin/env python3
"""apply_NL4E3.py -- ROW NL4-E3: the domestic-demand proxy AU_YHAT_DOM -> AU_YHAT_NM at LAUNCH
expenditure shares (specs/SPEC_NL4-E3_E4.md, the E3 section, sec1 E1-E7), under RULING R114:
REAL launch shares (D1: recommend real, taken), the IB_M netting at launch share IN THIS ROW
(D2: recommend yes, taken). Anchors re-checked against the CURRENT file text (the spec's own
line numbers are indicative -- its own instruction), on a tree that ALSO carries the
uncommitted NL4-E1 (fiscal.*) and NL7-F2 prose edits; none of those files are touched here.

THE CHANGE. AU_YHAT_DOM's fixed production weights (au_w_c/ib/ih/gc/gi/x/m, the au_w_ib*au_w_ib_m
mining-investment netting) are REPLACED, in the equation only, by eight NEW parameters
au_ldsh_c/ibt/ih/gc/gi/x/m/ibm -- the SAME growth-share form at LAUNCH-QUARTER REAL expenditure
shares D_j(k)/AU_YER(k), k = the last quarter all nine of {HH_COR,IB,IH,G,IG,X,M,IB_M,YER} are
finite (asserted == the auspac_baseline launch, find(isfinite(IB_M),1,'last')). au_w_* themselves
are UNCHANGED and stay read elsewhere (AU_Q_DIV_L at the FULL weight, the three division tilts) --
this row touches ONLY the AU_YHAT_DOM/AU_YHAT_NM equations' own coefficients. The (1-au_w_nm_g)
market-input slice on government consumption is KEPT (an IO/behavioural coefficient, not a share).

T0 (research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e3_t0.m, already run this session, blob
1e12cb4958064c9bc989f1cd557818bde9f10644) read BUILD: the no-shock/K-ID/arms rule is FALSE on
both legs (no-shock max|dYNM| 2.940e-04 > 1e-4; worst arm ratio 6.23e-02 > 0.01 on eps_c). K-HIST/
K-ID/NEG all pass. The T0 script ALSO printed the launch shares at 2025Q4 (c=0.512909
ibt=0.148171 ih=0.053286 gc=0.229960 gi=0.038201 x=0.250138 m=0.237009 ibm=0.027842) and the
"Arm-L bar" CONTROL C-E3 below re-uses verbatim (half of the T=400 no-shock history-max wedge,
1.469823e-04) -- both independently reproduced here from auspac/data/dbase_updated.mat before
any edit (a python read of the v5 .mat's NAMES__/DATA__ arrays, since this script runs no MATLAB):
every one of the eight launch shares above matches the T0 txt to the printed 6 d.p., and a plain
history reconstruction (production weights, no RENTV, no fin() -- au_g_qnm/100 is a SINGLE
constant series on history, m5.g_c==m5.g_ib==...==au_g_qnm there, so the live .mod's shared
AU_G_QNM regressor already IS build_dbase.m's own per-leg drift on the historical window)
reproduces dbase.AU_YHAT_NM to 0.0 -- CONTROL C-E3 below is built on that same reconstruction.

Controls implemented: E2/E3 substring collision check (au_ldsh_* both ways against
auspac_model_object.json, before any edit -- G18/Check D, the NL6-C1c precedent); CHECK C-LIVE-SRC
(post-edit, MATLAB-free static substitute for spec sec3 item 5's C-LIVE, on the just-edited
supply.mod source: 'au_ldsh_c' once / 'au_w_c' 0 times on the AU_YHAT_DOM line, 'au_ldsh_ibm' once
/ 'au_w_ib_m' 0 times on the AU_YHAT_NM line -- the apply_NL4E1.py precedent for a MATLAB-free
C-LIVE substitute); CONTROL C-E3 (supply.m, whole series, inserted before the CONTROL 8b-C3
anchor): (i) NaN mask equality + |law_B - dbase.AU_YHAT_NM| <= 1e-12 on every finite quarter;
(ii) arm L, max|law_A - law_B| >= 1.469823e-04 (T0's own printed "Arm-L bar", fires on an
unpatched build where the placeholders survived, in which case law_A == law_B == 0 -- production
values on both sides); (iii) K-ID, shares := production weights reproduces law_A to 1e-15 (the
T0 precedent's regression-safety control, now cheap to keep since law_A/law_B/K-ID share ONE
local function, e3c3_recon, appended at supply.m's OWN end -- the script-function rule this file
already follows for assignp()). The DERIVED launch-share report line is printed AFTER the
set_param_value/assert pass (the Check V lesson: a value printed before the set that made it live
prints the PLACEHOLDER, not the landed value).

NOT BUILT HERE (this row's own explicit scope is E1-E7 only): E0 (Tier 0, already run this
session, BUILD verdict, blob 1e12cb495806); the pre-pilot evidence_E3/pre/ snapshot + save of the
h_pac_*_var_AU_YHAT_NM_lag_1 values (E8, a battery-time hand act, the apply_NL4E1.py precedent);
the fiscal.m/fiscal.mod "share the coefficient" stale-prose [superseded NL4-E3] mark (spec sec0,
an F2-class hand act, NOT one of E1-E7); the coverage_map_pin.txt PORT->PARTIAL relabel (D3: "the
principal's re-pin script, the NL5 precedent" -- explicitly not this script's act); SPEC NL4-E4
(a separate row, its own edit list on imports.mod/imports.m/build_dbase.m/iad_weights.m, not
built by this script at all). HY-S (spec sec3 item 6, a pre-mini MATLAB gate) is battery-time,
not an apply-time check.

Usage: python3 apply_NL4E3.py [--root <auspac dir>]"""
import json
import pathlib
import re
import sys

R = pathlib.Path(__file__).resolve().parents[2] / 'auspac'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL4-E3'

# ======================================================================================================
# Check T (auspac/aux/check_auspac_claims.py) phrase lists, REPRODUCED verbatim (not imported: this
# script must also work against a scratch clone that may not carry a fully-wired aux/ path) -- the
# apply_NL6C1c.py precedent. A hit in NEWLY WRITTEN text refuses the whole apply.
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
        sys.exit(f'apply_NL4E3: {where}: Check T claim phrase {m.group(0)!r} found in NEWLY WRITTEN '
                  f'text -- refusing (auspac/aux/check_auspac_claims.py phrase list)')


def edit(rel, pairs):
    """pairs: (old, new, n_exp, what). Every anchor asserted to occur EXACTLY n_exp times. ALL edits
    to one file happen in ONE call (the apply_NL6C1c.py lesson: a second edit() call on a file that
    the first call already wrote the sentinel into would wrongly refuse itself)."""
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL4E3: {rel} already carries the sentinel -- refusing a second run')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E3: {rel}: anchor for {what!r} found {n} times, expected {n_exp}')
        scan_check_t(f'{rel} ({what})', new)
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E3: edited {rel} ({len(pairs)} anchors)')


def new_file(rel, content):
    p = R / rel
    if p.exists():
        sys.exit(f'apply_NL4E3: {rel} already exists -- refusing to overwrite (this row creates it fresh)')
    scan_check_t(rel, content)
    p.write_text(content)
    print(f'apply_NL4E3: wrote new file {rel} ({len(content.splitlines())} lines)')


# ======================================================================================================
# Substring collision check (both directions) against auspac_model_object.json, BEFORE any edit --
# dyn_ols resolves parameters by substring (parse_ols_style_equation.m:322); G18/Check D, the
# apply_NL6C1c.py precedent. `au_ldsh_ib` is DELIBERATELY absent (spec sec1 E2) so that `ibt`/`ibm`
# do not collide with each other or with a future `au_ldsh_ib`.
# ======================================================================================================
LDSH_NAMES = ['au_ldsh_c', 'au_ldsh_ibt', 'au_ldsh_ih', 'au_ldsh_gc',
              'au_ldsh_gi', 'au_ldsh_x', 'au_ldsh_m', 'au_ldsh_ibm']
obj_path = R / 'aux' / 'auspac_model_object.json'
if obj_path.is_file():
    obj = json.loads(obj_path.read_text())
    names = []
    for k in ('endo', 'exo', 'param', 'aux'):
        for item in obj.get(k, []) or []:
            if isinstance(item, dict) and 'name' in item:
                names.append(item['name'])
            elif isinstance(item, str):
                names.append(item)
    for target in LDSH_NAMES:
        exact = target in names
        contains_others = [n for n in names if target in n and n != target]
        contained_in_others = [n for n in names if n in target and n != target]
        if exact:
            sys.exit(f'apply_NL4E3: {target} already exists in auspac_model_object.json -- refusing (expected NEW)')
        if contains_others or contained_in_others:
            sys.exit(f'apply_NL4E3: {target} collides by SUBSTRING with {contains_others + contained_in_others} '
                      f'in auspac_model_object.json -- refusing (G18/Check D)')
    # also pairwise among the 8 new names themselves (deliberate ldsh_ib absence, spec sec1 E2)
    for a in LDSH_NAMES:
        for b in LDSH_NAMES:
            if a != b and a in b:
                sys.exit(f'apply_NL4E3: new name {a} is a substring of new name {b} -- refusing (G18/Check D)')
    print('apply_NL4E3: substring check (both directions, +pairwise) against auspac_model_object.json: PASS '
          '-- all 8 au_ldsh_* names are new and collide with nothing')
else:
    print(f'apply_NL4E3: WARNING: {obj_path} not found -- substring check SKIPPED, said plainly rather than assumed')


# ======================================================================================================
# E2/E3/E4/E5: auspac/blocks/supply.mod -- ONE edit() call (declarations, placeholders, the
# AU_YHAT_DOM equation, the AU_YHAT_NM netting term).
# ======================================================================================================
E2_OLD = "au_w_qn_ag au_ag_xag_c au_w_qn_m au_w_nm_g au_rho_ynm\n"
E2_NEW = (
    E2_OLD +
    "au_ldsh_c au_ldsh_ibt au_ldsh_ih au_ldsh_gc au_ldsh_gi au_ldsh_x au_ldsh_m au_ldsh_ibm   // "
    + SENT + " (R101(d)/R114): LAUNCH real expenditure shares (accounting); DERIVED by\n"
    "                                           // ydom_launch_shares.m, set in supply.m. `au_ldsh_ib` is\n"
    "                                           // DELIBERATELY absent so `ibt`/`ibm` do not collide by\n"
    "                                           // substring (dyn_ols resolves parameters by substring).\n"
)

E3_OLD = "au_rho_ynm = 0.3;\n"
E3_NEW = (
    E3_OLD +
    "au_ldsh_c = 0.55; au_ldsh_ibt = 0.13; au_ldsh_ih = 0.06; au_ldsh_gc = 0.2; au_ldsh_gi = 0.04; "
    "au_ldsh_x = 0.25; au_ldsh_m = 0.23; au_ldsh_ibm = 0.0273;   // " + SENT + " placeholders; supply.m sets\n"
    "                                                                          // the DERIVED launch shares\n"
)

E4_OLD = (
    "  AU_YHAT_DOM = au_w_c*(AU_DLN_C - AU_G_QNM/100)\n"
    "              + au_w_ib*(diff(log(AU_IB)) - AU_G_QNM/100)\n"
    "              + au_w_ih*(diff(log(AU_IH)) - AU_G_QNM/100)\n"
    "              + (1 - au_w_nm_g)*au_w_gc*(diff(log(AU_G)) - AU_G_QNM/100)\n"
    "              + au_w_gi*(diff(log(AU_IG)) - AU_G_QNM/100)\n"
    "              + au_w_x*(diff(log(AU_X)) - AU_G_QNM/100)\n"
    "              - au_w_m*(diff(log(AU_M)) - AU_G_QNM/100)\n"
    "              + (AU_IV_GAP - AU_IV_GAP(-1))\n"
    "              + (AU_IV_AG  - AU_IV_AG(-1))\n"
    "              + (AU_IV_M   - AU_IV_M(-1));\n"
)
E4_NEW = (
    "  AU_YHAT_DOM = au_ldsh_c*(AU_DLN_C - AU_G_QNM/100)\n"
    "              + au_ldsh_ibt*(diff(log(AU_IB)) - AU_G_QNM/100)\n"
    "              + au_ldsh_ih*(diff(log(AU_IH)) - AU_G_QNM/100)\n"
    "              + (1 - au_w_nm_g)*au_ldsh_gc*(diff(log(AU_G)) - AU_G_QNM/100)\n"
    "              + au_ldsh_gi*(diff(log(AU_IG)) - AU_G_QNM/100)\n"
    "              + au_ldsh_x*(diff(log(AU_X)) - AU_G_QNM/100)\n"
    "              - au_ldsh_m*(diff(log(AU_M)) - AU_G_QNM/100)\n"
    "              + (AU_IV_GAP - AU_IV_GAP(-1))\n"
    "              + (AU_IV_AG  - AU_IV_AG(-1))\n"
    "              + (AU_IV_M   - AU_IV_M(-1));\n"
    "  // " + SENT + " (R101(d)/R114): LAUNCH real expenditure shares (accounting); ydom_launch_shares.m\n"
)

E5_OLD = "             + (AU_YHAT_DOM - au_w_ib*au_w_ib_m*diff(log(AU_IB_M)) + AU_EPS_Q);\n"
E5_NEW = "             + (AU_YHAT_DOM - au_ldsh_ibm*diff(log(AU_IB_M)) + AU_EPS_Q);   // " + SENT + "\n"

edit('blocks/supply.mod', [
    (E2_OLD, E2_NEW, 1, 'au_ldsh_* parameter declarations (NEW LINE after :340)'),
    (E3_OLD, E3_NEW, 1, 'au_ldsh_* placeholders (NEW LINE after :422)'),
    (E4_OLD, E4_NEW, 1, 'AU_YHAT_DOM equation: launch shares replace production weights'),
    (E5_OLD, E5_NEW, 1, 'AU_YHAT_NM netting term: au_ldsh_ibm replaces au_w_ib*au_w_ib_m'),
])


# ======================================================================================================
# CHECK C-LIVE-SRC (post-edit, MATLAB-free): a static substitute for spec sec3 item 5's C-LIVE (which
# reads the compiled/re-serialised consumption_joint.mod -- MATLAB, not run here). Re-reads the
# EDITED supply.mod source directly (the apply_NL4E1.py precedent).
# ======================================================================================================
def check_live_src():
    text = (R / 'blocks/supply.mod').read_text()
    m = re.search(r"\[name='AU_YHAT_DOM'\](.*?;)", text, re.S)
    if not m:
        sys.exit('apply_NL4E3: C-LIVE-SRC: AU_YHAT_DOM equation not found in supply.mod')
    eq_dom = m.group(1)
    n_new, n_old = eq_dom.count('au_ldsh_c'), eq_dom.count('au_w_c')
    if n_new != 1 or n_old != 0:
        sys.exit(f"apply_NL4E3: C-LIVE-SRC FAILED: AU_YHAT_DOM carries 'au_ldsh_c' {n_new}x "
                  f"(expected 1) and 'au_w_c' {n_old}x (expected 0)")
    m2 = re.search(r"\[name='AU_YHAT_NM'\](.*?;)", text, re.S)
    if not m2:
        sys.exit('apply_NL4E3: C-LIVE-SRC: AU_YHAT_NM equation not found in supply.mod')
    eq_nm = m2.group(1)
    n_new2, n_old2 = eq_nm.count('au_ldsh_ibm'), eq_nm.count('au_w_ib_m')
    if n_new2 != 1 or n_old2 != 0:
        sys.exit(f"apply_NL4E3: C-LIVE-SRC FAILED: AU_YHAT_NM carries 'au_ldsh_ibm' {n_new2}x "
                  f"(expected 1) and 'au_w_ib_m' {n_old2}x (expected 0)")
    print("apply_NL4E3: C-LIVE-SRC PASSED: AU_YHAT_DOM carries 'au_ldsh_c' once/'au_w_c' 0x; "
          "AU_YHAT_NM carries 'au_ldsh_ibm' once/'au_w_ib_m' 0x")


check_live_src()


# ======================================================================================================
# E1: auspac/ydom_launch_shares.m -- NEW helper, auspac ROOT (on the pilot path, the NL5-D1
# lesson: run_pilot.m:99 addpath(root) precedes :111 addpath(blocks), so supply.m can call it).
# ======================================================================================================
YDOM_HELPER = '''function s = ydom_launch_shares(L)
% ydom_launch_shares -- ROW NL4-E3 (R101(d)/R114): AU_YHAT_DOM's weights, read at LAUNCH-QUARTER
% REAL expenditure shares D_j(k)/AU_YER(k), replacing production's fixed sample shares
% (supply.mod's au_w_*, which stay READ elsewhere -- AU_Q_DIV_L at the FULL weight, the three
% division tilts -- and are UNCHANGED by this row). ONE definition, called by data/build_dbase.m
% (which builds the AU_YHAT_DOM/AU_YHAT_NM HISTORY on these shares) and by blocks/supply.m (which
% sets the compiled au_ldsh_* parameters and runs CONTROL C-E3 against them). Lives in the auspac
% ROOT, not blocks/ -- on the pilot path (the NL5-D1 lesson: run_pilot.m:99 addpath(root) precedes
% :111 addpath(fullfile(root,'blocks'))), so both callers reach it.
%
% L: a struct with numeric COLUMN fields HH_COR, IB, IH, G, IG, X, M, IB_M, YER -- the nine dbase
% histories research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e3_t0.m's own T0 probe reads and prints (its
% LAUNCH SHARES line is this function's own convention, inlined there since T0 makes NO model
% change; verified to reproduce that line's 6 d.p. values before this file was written).
%
% Launch index: the LAST quarter every one of the nine is finite. Asserted to equal
% find(isfinite(L.IB_M),1,'last') -- the auspac_baseline launch convention (register 1.-628):
% AU_IB_M (mining capex) is the shortest-history series of the nine, so if the two disagree the
% "last-9-finite" quarter is not the launch quarter the rest of the pilot uses.
fields9 = {'HH_COR', 'IB', 'IH', 'G', 'IG', 'X', 'M', 'IB_M', 'YER'};
mask = true(size(L.YER));
for f9 = fields9
    assert(isfield(L, f9{1}), 'ydom_launch_shares: L is missing field %s', f9{1});
    mask = mask & isfinite(L.(f9{1}));
end
kAll = find(mask, 1, 'last');
kIBM = find(isfinite(L.IB_M), 1, 'last');
assert(kAll == kIBM, ['ydom_launch_shares: launch index (all-9-finite, %d) does not equal ' ...
    'find(isfinite(IB_M),1,''last'') (%d) -- STOP, the launch quarter has moved off the auspac_baseline convention'], ...
    kAll, kIBM);
k = kAll;
YERk = L.YER(k);
s = struct();
s.c   = L.HH_COR(k) / YERk;
s.ibt = L.IB(k)     / YERk;
s.ih  = L.IH(k)     / YERk;
s.gc  = L.G(k)      / YERk;
s.gi  = L.IG(k)     / YERk;
s.x   = L.X(k)      / YERk;
s.m   = L.M(k)      / YERk;
s.ibm = L.IB_M(k)   / YERk;
fn = fieldnames(s);
for fi = 1:numel(fn)
    v = s.(fn{fi});
    assert(v > 0 && v < 1, 'ydom_launch_shares: share %s = %.6f not in (0,1) -- STOP', fn{fi}, v);
end
s.k = k;
end
'''
new_file('ydom_launch_shares.m', YDOM_HELPER)


# ======================================================================================================
# E6: auspac/blocks/supply.m -- ONE edit() call: the launch-share set + CONTROL C-E3, inserted
# before the CONTROL 8b-C3 anchor; the shared reconstruction local function, appended after
# assignp() (supply.m's own script-function rule: every local function lives in ONE block at the
# very end of the file).
# ======================================================================================================
E6_ANCHOR = "% ⭐⭐⭐ CONTROL 8b-C3 -- AU_Q_DIV_L MUST NOT HAVE SILENTLY BECOME AU_YHAT_DOM. Production's\n"
E6_BLOCK = (
    "% ================================================================================================\n"
    "% ⭐⭐⭐ " + SENT + " (R101(d)/R114): LAUNCH REAL EXPENDITURE SHARES for AU_YHAT_DOM/AU_YHAT_NM.\n"
    "% e3 = ydom_launch_shares.m (auspac root, on the pilot path). Sets the 8 au_ldsh_* placeholders\n"
    "% supply.mod declares (E2/E3), each asserted to land to 1e-15. CONTROL C-E3 (whole series) follows.\n"
    "% ================================================================================================\n"
    "e3 = ydom_launch_shares(struct('HH_COR', dbase.AU_HH_COR.data, 'IB', dbase.AU_IB.data, ...\n"
    "    'IH', dbase.AU_IH.data, 'G', dbase.AU_G.data, 'IG', dbase.AU_IG.data, 'X', dbase.AU_X.data, ...\n"
    "    'M', dbase.AU_M.data, 'IB_M', dbase.AU_IB_M.data, 'YER', dbase.AU_YER.data));\n"
    "e3names = {'au_ldsh_c','au_ldsh_ibt','au_ldsh_ih','au_ldsh_gc','au_ldsh_gi','au_ldsh_x','au_ldsh_m','au_ldsh_ibm'};\n"
    "e3vals  = [e3.c, e3.ibt, e3.ih, e3.gc, e3.gi, e3.x, e3.m, e3.ibm];\n"
    "for e3i = 1:numel(e3names)\n"
    "    set_param_value(e3names{e3i}, e3vals(e3i));\n"
    "    assert(abs(pval(e3names{e3i}) - e3vals(e3i)) < 1e-15, 'supply " + SENT + ": %s did not land', e3names{e3i});\n"
    "end\n"
    "e3sumsigned = e3.c + e3.ibt + e3.ih + (1 - pval('au_w_nm_g'))*e3.gc + e3.gi + e3.x - e3.m;   % DERIVED, printed AFTER the set (Check V)\n"
    "e3sumprod   = pval('au_w_c') + pval('au_w_ib') + pval('au_w_ih') + (1 - pval('au_w_nm_g'))*pval('au_w_gc') + pval('au_w_gi') + pval('au_w_x') - pval('au_w_m');\n"
    "fprintf('supply " + SENT + ": launch shares at %s: c=%.6f ibt=%.6f ih=%.6f gc=%.6f gi=%.6f x=%.6f m=%.6f ibm=%.6f; market-slice signed sum %.6f (production %.6f)\\n', ...\n"
    "    char(dbase.dates(e3.k)), e3.c, e3.ibt, e3.ih, e3.gc, e3.gi, e3.x, e3.m, e3.ibm, e3sumsigned, e3sumprod);\n"
    "\n"
    "% ⭐⭐⭐ CONTROL C-E3 (whole series): law_A (production au_w_*) vs law_B (launch au_ldsh_*),\n"
    "% independently reconstructed from the SAME raw dbase histories the compiled equation reads --\n"
    "% never merely re-reading dbase.AU_YHAT_NM back at itself.\n"
    "e3gQ   = dbase.AU_G_QNM.data / 100;\n"
    "e3dg   = @(x) [NaN; diff(log(x))];\n"
    "e3dC   = dbase.AU_DLN_C.data - e3gQ;\n"
    "e3dIB  = e3dg(dbase.AU_IB.data)   - e3gQ;\n"
    "e3dIH  = e3dg(dbase.AU_IH.data)   - e3gQ;\n"
    "e3dG   = e3dg(dbase.AU_G.data)    - e3gQ;\n"
    "e3dIG  = e3dg(dbase.AU_IG.data)   - e3gQ;\n"
    "e3dX   = e3dg(dbase.AU_X.data)    - e3gQ;\n"
    "e3dM   = e3dg(dbase.AU_M.data)    - e3gQ;\n"
    "e3dIBM = e3dg(dbase.AU_IB_M.data);\n"
    "e3dIV  = [NaN; diff(dbase.AU_IV_GAP.data)] + [NaN; diff(dbase.AU_IV_AG.data)] + [NaN; diff(dbase.AU_IV_M.data)];\n"
    "% verifier STOP 2: the HISTORY law (build_dbase.m) fin()s every leg (missing -> 0; e.g. AU_IB_M ends 2025Q4 while the\n"
    "% panel runs to 2026Q1), so the control applies the SAME convention -- never a looser mask.\n"
    "e3fin = @(x) fillmissing(x, 'constant', 0);\n"
    "e3dC = e3fin(e3dC); e3dIB = e3fin(e3dIB); e3dIH = e3fin(e3dIH); e3dG = e3fin(e3dG); e3dIG = e3fin(e3dIG);\n"
    "e3dX = e3fin(e3dX); e3dM = e3fin(e3dM); e3dIBM = e3fin(e3dIBM); e3dIV = e3fin(e3dIV);\n"
    "e3epsQ = dbase.AU_EPS_Q.data;\n"
    "e3k0 = find(isfinite(dbase.AU_YHAT_NM.data), 1); e3k1 = find(isfinite(dbase.AU_YHAT_NM.data), 1, 'last');\n"
    "assert(all(isfinite(dbase.AU_YHAT_NM.data(e3k0:e3k1))), 'supply " + SENT + " C-E3: AU_YHAT_NM has an interior NaN between k0 and k1');\n"
    "e3seed = dbase.AU_YHAT_NM.data(e3k0); e3rho = pval('au_rho_ynm'); e3n = dbase.nobs;\n"
    "YNM_A = e3c3_recon(e3dC, e3dIB, e3dIH, e3dG, e3dIG, e3dX, e3dM, e3dIV, e3dIBM, e3epsQ, ...\n"
    "    pval('au_w_c'), pval('au_w_ib'), pval('au_w_ih'), pval('au_w_gc'), pval('au_w_gi'), pval('au_w_x'), pval('au_w_m'), ...\n"
    "    pval('au_w_nm_g'), pval('au_w_ib')*pval('au_w_ib_m'), e3rho, e3k0, e3k1, e3seed, e3n);\n"
    "YNM_B = e3c3_recon(e3dC, e3dIB, e3dIH, e3dG, e3dIG, e3dX, e3dM, e3dIV, e3dIBM, e3epsQ, ...\n"
    "    pval('au_ldsh_c'), pval('au_ldsh_ibt'), pval('au_ldsh_ih'), pval('au_ldsh_gc'), pval('au_ldsh_gi'), ...\n"
    "    pval('au_ldsh_x'), pval('au_ldsh_m'), pval('au_w_nm_g'), pval('au_ldsh_ibm'), e3rho, e3k0, e3k1, e3seed, e3n);\n"
    "YNM_ID = e3c3_recon(e3dC, e3dIB, e3dIH, e3dG, e3dIG, e3dX, e3dM, e3dIV, e3dIBM, e3epsQ, ...\n"
    "    pval('au_w_c'), pval('au_w_ib'), pval('au_w_ih'), pval('au_w_gc'), pval('au_w_gi'), pval('au_w_x'), pval('au_w_m'), ...\n"
    "    pval('au_w_nm_g'), pval('au_w_ib')*pval('au_w_ib_m'), e3rho, e3k0, e3k1, e3seed, e3n);\n"
    "assert(isequal(isnan(YNM_B), isnan(dbase.AU_YHAT_NM.data)), ...\n"
    "    'supply " + SENT + " C-E3 (i): law_B NaN mask != dbase.AU_YHAT_NM''s');\n"
    "e3resid = max(abs(YNM_B(e3k0:e3k1) - dbase.AU_YHAT_NM.data(e3k0:e3k1)));\n"
    "assert(e3resid <= 1e-12, 'supply " + SENT + " C-E3 (i): |law_B - dbase.AU_YHAT_NM| = %.3e > 1e-12', e3resid);\n"
    "e3armL = max(abs(YNM_A(e3k0:e3k1) - YNM_B(e3k0:e3k1)));\n"
    "assert(e3armL >= 1.469823e-04, ['supply " + SENT + " C-E3 arm L: max|law_A - law_B| = %.3e < the T0 bar ' ...\n"
    "    '1.469823e-04 -- the placeholders may have survived'], e3armL);\n"
    "e3kid = max(abs(YNM_ID(e3k0:e3k1) - YNM_A(e3k0:e3k1)));\n"
    "assert(e3kid < 1e-15, 'supply " + SENT + " C-E3 K-ID: shares := production weights does not reproduce law_A (%.3e)', e3kid);\n"
    "fprintf(['supply " + SENT + " CONTROL C-E3: (i) law_B==dbase.AU_YHAT_NM to %.3e (<=1e-12); ' ...\n"
    "    '(ii) arm L max|law_A-law_B|=%.6e (>= bar 1.469823e-04); (iii) K-ID %.3e (<1e-15)\\n'], e3resid, e3armL, e3kid);\n"
    "fprintf(fid, '\\nROW NL4-E3 CONTROL C-E3: law_B==dbase.AU_YHAT_NM to %.3e; arm L max|law_A-law_B|=%.6e (bar 1.469823e-04); K-ID %.3e\\n', ...\n"
    "    e3resid, e3armL, e3kid);\n"
    "\n"
)
E6_NEW = E6_BLOCK + E6_ANCHOR

E6_FUNC_OLD = "M_.params(ix) = v;\nend\n"
E6_FUNC_NEW = (
    E6_FUNC_OLD +
    "\n"
    "function YNM = e3c3_recon(dC, dIB, dIH, dG, dIG, dX, dM, dIVsum, ibmdiff, epsQ, ...\n"
    "    wc, wib, wih, wgc, wgi, wx, wm, wnmg, wibm, rho, k0, k1, seed, n)\n"
    "% " + SENT + " CONTROL C-E3: ONE YHAT_NM reconstruction, parameterised on the weight set\n"
    "% (production au_w_* or launch au_ldsh_*), so law_A/law_B/K-ID share ONE algorithm -- a\n"
    "% divergence between the two call sites can only be a WEIGHT-VALUE bug, never an ALGEBRA bug.\n"
    "YDOM = wc*dC + wib*dIB + wih*dIH + (1 - wnmg)*wgc*dG + wgi*dIG + wx*dX - wm*dM + dIVsum;\n"
    "YNM = nan(n, 1);\n"
    "YNM(k0) = seed;\n"
    "for t = k0+1:k1\n"
    "    YNM(t) = rho*YNM(t-1) + (YDOM(t) - wibm*ibmdiff(t) + epsQ(t));\n"
    "end\n"
    "end\n"
)

edit('blocks/supply.m', [
    (E6_ANCHOR, E6_NEW, 1, 'CONTROL C-E3 + launch-share set, inserted before CONTROL 8b-C3'),
    (E6_FUNC_OLD, E6_FUNC_NEW, 1, 'e3c3_recon local function, appended after assignp()'),
])


# ======================================================================================================
# E7: auspac/data/build_dbase.m -- ONE edit() call: the launch-share call before the M5 STEP D
# accumulators, and the YDOM/YNM loop's weights (m5.w_* -> e3.*; the (1-d5.w_nm_g) market slice and
# the m5.g_* de-drift are KEPT, the history seam).
# ======================================================================================================
E7A_OLD = "IVS = zz(); IVG = zz(); IVA = zz(); IVM = zz(); YDOM = zz(); YNM = zz();\n"
E7A_NEW = (
    "e3 = ydom_launch_shares(struct('HH_COR', AU_HH_COR, 'IB', AU_IB, 'IH', AU_IH, 'G', AU_G, ...\n"
    "    'IG', AU_IG, 'X', AU_X, 'M', AU_M, 'IB_M', AU_IB_M, 'YER', AU_YER));   % " + SENT + " (R101(d)/R114):\n"
    "    % LAUNCH real expenditure shares, on the SAME rule supply.m's CONTROL C-E3 re-derives\n"
    + E7A_OLD
)

E7B_OLD = (
    "    YDOM(t) = m5.w_c *fin(dC(t) + RENTV(t) - m5.g_c/100) ...\n"
    "            + m5.w_ib*fin(dIB(t) - m5.g_ib/100) ...\n"
    "            + m5.w_ih*fin(dIH(t) - m5.g_ih/100) ...\n"
    "            + (1 - d5.w_nm_g)*m5.w_gc*fin(dG(t)  - m5.g_g/100) ...\n"
    "            + m5.w_gi*fin(dIG(t) - m5.g_g/100) ...\n"
    "            + m5.w_x *fin(dX(t)  - m5.g_x/100) ...\n"
    "            - m5.w_m *fin(dM(t)  - m5.g_m/100) ...\n"
    "            + (IVG(t) - IVG(t-1)) + (IVA(t) - IVA(t-1)) + (IVM(t) - IVM(t-1));\n"
    "    YNM(t)  = d5.rho_ynm*YNM(t-1) + (YDOM(t) - m5.w_ib*m5.w_ib_m*fin(dIBM(t)));\n"
)
E7B_NEW = (
    "    YDOM(t) = e3.c  *fin(dC(t) + RENTV(t) - m5.g_c/100) ...\n"
    "            + e3.ibt*fin(dIB(t) - m5.g_ib/100) ...\n"
    "            + e3.ih *fin(dIH(t) - m5.g_ih/100) ...\n"
    "            + (1 - d5.w_nm_g)*e3.gc*fin(dG(t)  - m5.g_g/100) ...\n"
    "            + e3.gi *fin(dIG(t) - m5.g_g/100) ...\n"
    "            + e3.x  *fin(dX(t)  - m5.g_x/100) ...\n"
    "            - e3.m  *fin(dM(t)  - m5.g_m/100) ...\n"
    "            + (IVG(t) - IVG(t-1)) + (IVA(t) - IVA(t-1)) + (IVM(t) - IVM(t-1));\n"
    "    YNM(t)  = d5.rho_ynm*YNM(t-1) + (YDOM(t) - e3.ibm*fin(dIBM(t)));   % " + SENT + ": launch shares, (1-d5.w_nm_g) and the m5.g_* de-drift KEPT\n"
)

edit('data/build_dbase.m', [
    (E7A_OLD, E7A_NEW, 1, 'ydom_launch_shares() call before the M5 STEP D accumulators'),
    (E7B_OLD, E7B_NEW, 1, 'YDOM/YNM loop: m5.w_* -> e3.* (weights only)'),
])

print('apply_NL4E3: done')
print('apply_NL4E3: supply.mod -- au_ldsh_* declared+placeholders; AU_YHAT_DOM/AU_YHAT_NM equations moved to launch shares')
print('apply_NL4E3: ydom_launch_shares.m -- NEW helper, auspac root')
print('apply_NL4E3: supply.m -- launch-share set (8 params, each asserted <1e-15) + CONTROL C-E3 (i)/(ii)/(iii); e3c3_recon appended')
print('apply_NL4E3: build_dbase.m -- e3 call before M5 STEP D; YDOM/YNM loop weights -> e3.*')
print('apply_NL4E3: NOT BUILT HERE: E0 (already run, BUILD verdict); E8 evidence_E3/pre snapshot + h_pac_*')
print('  save (battery-time hand acts); fiscal.m/fiscal.mod "share the coefficient" [superseded NL4-E3]')
print('  mark (F2-class hand act, not one of E1-E7); coverage_map_pin.txt PORT->PARTIAL relabel (D3:')
print('  explicitly the principal''s re-pin script); SPEC NL4-E4 (a separate row, not built by this script).')
