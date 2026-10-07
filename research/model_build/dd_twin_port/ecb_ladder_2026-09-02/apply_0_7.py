#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_0_7.py -- LADDER ROW 0.7 (INSTRUMENT, CONFINED): prints a KNIFE-EDGE label (lobe ratio >=
0.95, the §1.-299-refined clause 3(b) number) beside a biphasic leg's argmax read in
equivalence_battery.m's report, and adds a FRAGILE guard (S7) + an informational pin block naming
the 9 pairs at or near that threshold today. THE ROW IS CONFINED (§0 of the prereg): P51 is
unchanged, no verdict/tier/count/CSV row moves, and TOTALGAP/INSIDE still re-pin on any real
crossing exactly as R8's rule already requires. Every anchor asserted EXACTLY ONCE; DRY RUN by
default, --apply to write. Prereg: PREREG_0_7_KNIFE_EDGE_LABEL.md.
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
BAT  = os.path.join(REPO, 'auspac', 'parity', 'equivalence_battery.m')
PIN  = os.path.join(REPO, 'auspac', 'aux', 'equivalence_pin.txt')
CHK  = os.path.join(REPO, 'auspac', 'aux', 'check_equivalence.py')
APPLY = '--apply' in sys.argv

def sub(s, old, new):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)

bat = open(BAT, encoding='utf-8').read()
pin = open(PIN, encoding='utf-8').read()
chk = open(CHK, encoding='utf-8').read()

# ==================================================================================================
# equivalence_battery.m -- E1..E5
# ==================================================================================================

# E1 :44 -- KNIFE, PRINTS ONLY (no scoring quantity reads it)
bat = sub(bat,
"NEGL = 1e-2; NEGL_ESC = 5e-2; PHQ = 0.95;   % P40 C2/C3, unchanged\n",
"NEGL = 1e-2; NEGL_ESC = 5e-2; PHQ = 0.95;   % P40 C2/C3, unchanged\n"
"KNIFE = 0.95;                               % ladder row 0.7: the KNIFE-EDGE lobe ratio = the §1.-299 clause-3(b) number. PRINTS ONLY.\n")

# E2 :194 -- two legend lines after the per-shock header, before the dashed rule
bat = sub(bat,
"    frep('\\n  %-30s %-22s %-22s %-6s %-5s %-8s %s\\n', 'certified leg', 'CERTIFIED (R0)', 'AUSPAC', 'sign', 'dq', 'ln-ratio', 'VERDICT');\n"
"    frep('  %s\\n', repmat('-',1,118));\n",
"    frep('\\n  %-30s %-22s %-22s %-6s %-5s %-8s %s\\n', 'certified leg', 'CERTIFIED (R0)', 'AUSPAC', 'sign', 'dq', 'ln-ratio', 'VERDICT');\n"
"    frep('  (row 0.7) a trailing \"| r 0.978 KNIFE-EDGE\" = the auspac path is biphasic with lobes within 5 %% (ratio >= %.2f):\\n', KNIFE);\n"
"    frep('  the reported extremum can hop lobes on a small move. IT CHANGES NO VERDICT, TIER, COUNT OR CSV ROW - P51 unchanged.\\n');\n"
"    frep('  %s\\n', repmat('-',1,118));\n")

# E3 :237-238 -- lobe_row moved earlier (ONE lobe measurement, printed AND stored); kelab appended
bat = sub(bat,
"        frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s\\n', cname, m.cert, qtag(m,HC), m.auspac, m.tq, ...\n"
"             ternary(m.sign,'ok','MISS'), dqtag(m), lrtag(m), v);\n",
"        lb = lobe_row(sh.cert, cname, m, v, DQ_CERT, LX_CERT, NEGL);   % row 0.7: ONE lobe measurement, printed AND stored\n"
"        frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s%s\\n', cname, m.cert, qtag(m,HC), m.auspac, m.tq, ...\n"
"             ternary(m.sign,'ok','MISS'), dqtag(m), lrtag(m), v, kelab(lb, KNIFE));\n")

# E4 :248 -- reuse `lb` computed at E3; the :214/:222 calls (OBJECT-MISMATCH / CERT-NEGLIGIBLE) are NOT touched.
# Anchored on the preceding ROWS(end+1,:) line (8-space indent) so the 12-space :214/:222 calls cannot match
# as a substring of a differently-indented anchor.
bat = sub(bat,
"        ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.auspac, m.tq, m.need, m.dq, m.lr, v, why}; %#ok<SAGROW>\n"
"        LOB{end+1,1} = lobe_row(sh.cert, cname, m, v, DQ_CERT, LX_CERT, NEGL); %#ok<SAGROW>\n",
"        ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.auspac, m.tq, m.need, m.dq, m.lr, v, why}; %#ok<SAGROW>\n"
"        LOB{end+1,1} = lb; %#ok<SAGROW>\n")

# E5 -- end of file, after band_verdict's closing `end`
bat = sub(bat,
"function v = band_verdict(x, lo, hi)\n"
"% ladder row 0.2: INSIDE if lo <= x <= hi with an open side where the file says NA; NA if x is not finite.\n"
"if ~isfinite(x), v = 'NA'; return, end\n"
"okl = isnan(lo) || x >= lo; okh = isnan(hi) || x <= hi;\n"
"if okl && okh, v = 'INSIDE'; else, v = 'OUTSIDE'; end\n"
"end\n",
"function v = band_verdict(x, lo, hi)\n"
"% ladder row 0.2: INSIDE if lo <= x <= hi with an open side where the file says NA; NA if x is not finite.\n"
"if ~isfinite(x), v = 'NA'; return, end\n"
"okl = isnan(lo) || x >= lo; okh = isnan(hi) || x <= hi;\n"
"if okl && okh, v = 'INSIDE'; else, v = 'OUTSIDE'; end\n"
"end\n"
"function s = kelab(r, KNIFE)\n"
"% kelab -- ladder row 0.7 (INSTRUMENT, CONFINED): the KNIFE-EDGE label. Same measurement as the\n"
"% §3.1 annex's lobe_row/FRAGILE class (r.bi, r.ratio), read at the stricter KNIFE = 0.95 threshold\n"
"% (the §1.-299-refined clause 3(b) number). Computes NOTHING NEW: `r` is lobe_row's own struct,\n"
"% already built once per leg (E3/E4 of apply_0_7.py). PRINTS ONLY -- changes no verdict, tier,\n"
"% count or CSV row (P51 unchanged). ·LAH marks a permanent shock's level-at-horizon read (P40 C2).\n"
"if ~(r.bi && isfinite(r.ratio) && r.ratio >= KNIFE)\n"
"    s = '';\n"
"else\n"
"    s = sprintf('  | r %.3f KNIFE-EDGE%s', r.ratio, ternary(r.ph_un, '·LAH', ''));\n"
"end\n"
"end\n")

# ==================================================================================================
# equivalence_pin.txt -- E6, APPEND ONLY
# ==================================================================================================
FRAGILE_BLOCK = (
"\n"
"# ---------------------------------------------------------------------------------------------\n"
"# LADDER ROW 0.7 (2026-09-04, INSTRUMENT, CONFINED) -- THE KNIFE-EDGE (FRAGILE) PIN, printed\n"
"# beside every ratio >= 0.95 crossing by equivalence_battery.m's kelab() (PREREG_0_7_KNIFE_EDGE_\n"
"# LABEL.md). \"A FRAGILE line is INFORMATIONAL. It changes no verdict and no count: TOTALGAP /\n"
"# INSIDE see a crossing as they see any verdict move, and a count that moves is still re-pinned\n"
"# with its reason. This is R8's rule (`:457-459`) applied to a second class. Rule P51 is\n"
"# unchanged; a ratchet waiver is a RULING, not a pin edit.\"\n"
"# grammar: FRAGILE | shock | leg | ratio-at-pin | reported-lobe-sign-at-pin (+/-) | note (FIRST WORD: ACTIVE | DORMANT)\n"
"# values from today's biphasic_legs.csv; ACTIVE iff live ratio >= 0.95 (check_equivalence.py's S7b).\n"
"FRAGILE | eps_g         | unemployment_rate_pp     | 0.977521 | - | ACTIVE\n"
"FRAGILE | eps_g         | unemployment_gap_pp      | 0.977521 | - | ACTIVE\n"
"FRAGILE | eps_s         | policy_rate_ann_pp       | 0.940128 | + | DORMANT (crossed at rows 1.6, 2.1, 2.2, 2.4b, 2.4c)\n"
"FRAGILE | eps_s         | policy_rate_qtr_pp       | 0.940128 | + | DORMANT (same pair, quarterly bridge)\n"
"FRAGILE | eps_tot_perm  | unemployment_rate_pp     | 0.883797 | + | DORMANT (five crossings, section 1.-301/1.-302)\n"
"FRAGILE | eps_tot_perm  | unemployment_gap_pp      | 0.883797 | + | DORMANT (same pair)\n"
"FRAGILE | eps_g         | imports_pct              | 0.899308 | + | DORMANT (flipped TOWARD at row 1.9)\n"
"FRAGILE | eps_wdr       | dwelling_investment_pct  | 0.894794 | + | DORMANT\n"
"FRAGILE | eps_c         | business_investment_pct  | 0.774983 | - | DORMANT (entered DEFECT at row 2.4c)\n"
)
assert 'FRAGILE |' not in pin, 'equivalence_pin.txt: a FRAGILE block already exists -- row 0.7 would duplicate it'
pin = pin + FRAGILE_BLOCK

# ==================================================================================================
# check_equivalence.py -- E7..E14
# ==================================================================================================

# E14 :9-18 -- the S7 docstring line
chk = sub(chk,
"                    RAISES a per-block count while leaving the sum unchanged.\n"
"  Controls (--controls): three synthetic cases that must produce the stated verdicts:\n",
"                    RAISES a per-block count while leaving the sum unchanged.\n"
"  S7  row 0.7's KNIFE-EDGE guard: every FRAGILE-pinned leg (equivalence_pin.txt) still exists in\n"
"        biphasic_legs.csv and its ACTIVE/DORMANT word matches live ratio >= 0.95; any unpinned\n"
"        leg newly crossing 0.95 FAILS. PRINTED, never verdict-changing -- a crossing is still a\n"
"        real TOTALGAP/INSIDE move, re-pinned like any other (R8's precedent, applied to a 2nd class).\n"
"  Controls (--controls): three synthetic cases that must produce the stated verdicts:\n")

# E7 :32 -- BIP path
chk = sub(chk,
"PIN    = os.path.join(HERE, 'equivalence_pin.txt')\n",
"PIN    = os.path.join(HERE, 'equivalence_pin.txt')\n"
"BIP    = os.path.join(ROOT, 'parity', 'biphasic_legs.csv')\n")

# E8 :45 -- pin dict gains fragile={}
chk = sub(chk,
"    pin = dict(defects={}, unported={}, totalgap=None, inside=None, regressions={})\n",
"    pin = dict(defects={}, unported={}, totalgap=None, inside=None, regressions={}, fragile={})\n")

# E9 :55 -- the FRAGILE pin line, after the REGRESSION branch
chk = sub(chk,
"        elif p[0] == 'REGRESSION': pin['regressions'][(p[1], p[2])] = (p[3], p[4] if len(p) > 4 else '')\n"
"    return pin\n",
"        elif p[0] == 'REGRESSION': pin['regressions'][(p[1], p[2])] = (p[3], p[4] if len(p) > 4 else '')\n"
"        elif p[0] == 'FRAGILE': pin['fragile'][(p[1], p[2])] = (float(p[3]), p[4], p[5] if len(p) > 5 else '')\n"
"    return pin\n")

# E10 :71 -- run() gains bip=None
chk = sub(chk,
"def run(rows, ledger, pin, report_token):\n",
"def run(rows, ledger, pin, report_token, bip=None):\n")

# E11 -- S7, inserted before `return fails, out.getvalue()`
chk = sub(chk,
"        for (sh, lg), (st, note) in sorted(pin['regressions'].items()):\n"
"            P(f\"       {st:<6} {sh}/{lg} -- {note[:110]}\")\n"
"    return fails, out.getvalue()\n",
"        for (sh, lg), (st, note) in sorted(pin['regressions'].items()):\n"
"            P(f\"       {st:<6} {sh}/{lg} -- {note[:110]}\")\n"
"    # S7 -- row 0.7's KNIFE-EDGE guard (informational; PREREG_0_7_KNIFE_EDGE_LABEL.md). A FRAGILE\n"
"    # line changes no verdict and no count -- TOTALGAP / INSIDE see a crossing as they see any\n"
"    # verdict move (R8's rule, equivalence_pin.txt:457-459, applied to a second class).\n"
"    frag = pin.get('fragile', {})\n"
"    bipd = bip or {}\n"
"    n_active = 0; n_dormant = 0; n_held = 0; n_crossed = 0\n"
"    for (sh, lg), (ratio_pin, sign_pin, note) in sorted(frag.items()):\n"
"        b = bipd.get((sh, lg))\n"
"        if b is None:\n"
"            fails.append(f\"S7: FRAGILE pin {sh}/{lg} names a leg not in biphasic_legs.csv -- retire it\")\n"
"            continue\n"
"        r = b['ratio']; is_finite = (r == r)\n"
"        rtxt = f\"{r:.3f}\" if is_finite else 'nan'\n"
"        should = 'ACTIVE' if (is_finite and r >= 0.95) else 'DORMANT'\n"
"        word = note.split()[0] if note else ''\n"
"        if word != should:\n"
"            fails.append(f\"S7: FRAGILE {sh}/{lg} is marked {word} at live ratio {rtxt}\")\n"
"        if word == 'ACTIVE': n_active += 1\n"
"        elif word == 'DORMANT': n_dormant += 1\n"
"        if word == 'ACTIVE':\n"
"            rep = b.get('reported')\n"
"            if rep is not None and rep > 0: new_sign = '+'\n"
"            elif rep is not None and rep < 0: new_sign = '-'\n"
"            else: new_sign = sign_pin\n"
"            if new_sign == sign_pin:\n"
"                n_held += 1\n"
"                P(f\"  S7d {sh}/{lg}: HELD (sign {sign_pin}, ratio {rtxt})\")\n"
"            else:\n"
"                n_crossed += 1\n"
"                P(f\"  FRAGILE crossing, both lobes present, not a sign result -- {sh}/{lg} reported {sign_pin} -> {new_sign} at ratio {rtxt}; the TOTALGAP/INSIDE move it causes is REAL and must still be re-pinned with its reason (P51 unchanged; R8 precedent, equivalence_pin.txt:457-459).\")\n"
"    new_findings = 0\n"
"    for (sh, lg), b in bipd.items():\n"
"        r = b['ratio']\n"
"        if b.get('biphasic') and (r == r) and r >= 0.95 and (sh, lg) not in frag:\n"
"            new_findings += 1\n"
"            fails.append(f\"S7: unpinned KNIFE-EDGE leg {sh}/{lg} (ratio {r:.3f}) -- pin it (a new knife-edge leg enters deliberately)\")\n"
"    P(f\"  S7 FRAGILE (KNIFE-EDGE, informational): {len(frag)} pinned lines, {n_active} ACTIVE ({n_held} HELD, {n_crossed} crossed), {n_dormant} DORMANT, {new_findings} new findings\")\n"
"    return fails, out.getvalue()\n")

# E12 -- load bip in main(), pass it to run()
chk = sub(chk,
"    rows = load_rows(LEGS)\n"
"    fails, txt = run(rows, ledger, pin, report_token(REPORT)); print(txt, end='')\n",
"    rows = load_rows(LEGS)\n"
"    bip = load_bip(BIP)\n"
"    fails, txt = run(rows, ledger, pin, report_token(REPORT), bip); print(txt, end='')\n")

# E12b -- the load_bip helper (defined once, beside load_rows/report_token)
chk = sub(chk,
"def report_token(path):\n",
"def load_bip(path):\n"
"    # row 0.7's S7 reads biphasic_legs.csv for the SAME auspac_lobe_ratio the harness already wrote;\n"
"    # an absent file prints a note rather than failing silently (E12: 'load bip ... else a printed note').\n"
"    bip = {}\n"
"    if not os.path.isfile(path):\n"
"        print('S7: biphasic_legs.csv not found')\n"
"        return bip\n"
"    for r in csv.DictReader(open(path, encoding='utf-8')):\n"
"        try: ratio = float(r.get('auspac_lobe_ratio', ''))\n"
"        except ValueError: ratio = float('nan')\n"
"        try: rep = float(r.get('reported', ''))\n"
"        except ValueError: rep = None\n"
"        bip[(r['shock'], r['leg'])] = dict(\n"
"            biphasic=(r.get('biphasic', '0').strip() in ('1', '1.0', 'True', 'true')),\n"
"            ratio=ratio, reported=rep)\n"
"    return bip\n"
"\n"
"def report_token(path):\n")

# E13 -- controls() gains C8-C11, appended before `return ok`
chk = sub(chk,
"    P7 = dict(P6); P7['inside'] = None\n"
"    f, _ = run(base, ledger, P7, tok(base)); c7 = any('INSIDE = 1 is not pinned' in x for x in f)\n"
"    print(f\"  C7 INSIDE unpinned -> FAIL : {c7}\"); ok &= c7\n"
"    return ok\n",
"    P7 = dict(P6); P7['inside'] = None\n"
"    f, _ = run(base, ledger, P7, tok(base)); c7 = any('INSIDE = 1 is not pinned' in x for x in f)\n"
"    print(f\"  C7 INSIDE unpinned -> FAIL : {c7}\"); ok &= c7\n"
"    # C8-C11 -- row 0.7's S7 guard (§0: THE ROW IS CONFINED -- a FRAGILE crossing is informational,\n"
"    # NOT a ratchet waiver; TOTALGAP/INSIDE must still fire on it, exactly as R8's precedent requires).\n"
"    # two synthetic DEFECT legs (C4's own pattern) so TOTALGAP genuinely rises 1 -> 2; 'nonfrag' is\n"
"    # the one a FRAGILE pin will attach to in C9, 'other' just carries the second unit of the rise.\n"
"    rows8 = base + [dict(shock='eps_zz', leg='other', verdict='DEFECT'), dict(shock='eps_zz', leg='nonfrag', verdict='DEFECT')]\n"
"    P8 = dict(defects={**pin['defects'], ('eps_zz','other'):('RULED',''), ('eps_zz','nonfrag'):('RULED','')},\n"
"              unported=pin['unported'], totalgap=1, fragile={})\n"
"    f8, txt8 = run(rows8, ledger, P8, tok(rows8), {})\n"
"    c8 = any(x.startswith('S4: TOTALGAP ROSE 1 -> 2') for x in f8) and 'FRAGILE crossing' not in txt8\n"
"    print(f\"  C8 negative control (DEFECT, no FRAGILE pin) -> TOTALGAP fires, no FRAGILE text : {c8}\"); ok &= c8\n"
"    # C9 THE CONFINEMENT CONTROL: the SAME rows, now WITH a FRAGILE pin that crosses -- both the\n"
"    # crossing note AND the TOTALGAP failure must fire (neither suppresses the other: §0's ruling).\n"
"    P9 = dict(P8); P9['fragile'] = {('eps_zz','nonfrag'): (0.99, '-', 'ACTIVE synthetic')}\n"
"    bip9 = {('eps_zz','nonfrag'): dict(biphasic=True, ratio=0.99, reported=0.5)}   # reports '+' -> crosses '-'\n"
"    f9, txt9 = run(rows8, ledger, P9, tok(rows8), bip9)\n"
"    c9 = any(x.startswith('S4: TOTALGAP ROSE 1 -> 2') for x in f9) and 'FRAGILE crossing' in txt9\n"
"    print(f\"  C9 confinement control (FRAGILE crossing prints AND TOTALGAP still fires) : {c9}\"); ok &= c9\n"
"    # C10 a FRAGILE pin naming a leg absent from bip -> FAIL (S7a)\n"
"    P10 = dict(defects=pin['defects'], unported=pin['unported'], totalgap=pin['totalgap'], inside=pin['inside'],\n"
"               fragile={('eps_zz','absent_leg'): (0.99, '-', 'ACTIVE synthetic')})\n"
"    f10, _ = run(base, ledger, P10, tok(base), {})\n"
"    c10 = any('names a leg not in biphasic_legs.csv' in x for x in f10)\n"
"    print(f\"  C10 FRAGILE pin naming an absent leg -> FAIL (S7a) : {c10}\"); ok &= c10\n"
"    # C11 a FRAGILE pin marked ACTIVE at live ratio 0.42 -> FAIL (S7b)\n"
"    P11 = dict(defects=pin['defects'], unported=pin['unported'], totalgap=pin['totalgap'], inside=pin['inside'],\n"
"               fragile={('eps_zz','lowratio'): (0.99, '-', 'ACTIVE synthetic')})\n"
"    bip11 = {('eps_zz','lowratio'): dict(biphasic=True, ratio=0.42, reported=-0.1)}\n"
"    f11, _ = run(base, ledger, P11, tok(base), bip11)\n"
"    c11 = any('is marked ACTIVE at live ratio 0.420' in x for x in f11)\n"
"    print(f\"  C11 FRAGILE pin marked ACTIVE at ratio 0.42 -> FAIL (S7b) : {c11}\"); ok &= c11\n"
"    return ok\n")

print('[equivalence_battery.m] 5 anchors (E1-E5); [equivalence_pin.txt] 1 append (E6); '
      '[check_equivalence.py] 9 anchors (E7-E14, incl. load_bip helper)')
if APPLY:
    open(BAT, 'w', encoding='utf-8').write(bat)
    open(PIN, 'w', encoding='utf-8').write(pin)
    open(CHK, 'w', encoding='utf-8').write(chk)
    print('WRITTEN', BAT, PIN, CHK)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
