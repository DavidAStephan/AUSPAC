#!/usr/bin/env python3
"""review 2026-11-29 F06 -- a growth-neutrality term on the forward (MCE) PAC hosts.

The m=1 recursion PE = (1-ec)*beta*PE(+1) + ec*dTARGET settles at ec/(1-beta*(1-ec)) of a constant target growth g, and the host's own lags
pass through sum(L) of it, so the host needs  c = 1 - sum(L) - ec/(1 - beta*(1-ec))  times g to grow with its target at a zero gap. The generator
(auspac/model/build_joint_mce.m) strips the backward hosts' growth-neutrality terms and writes none back, except on the price host (row WP3, on
AU_PITAR_DEV). This patch adds  +au_gn_mce_<host>*diff(<TREND>(-1))  to the five real hosts, on the SAME trend variable the backward host's own
term reads (the one pf_termpe pins the terminal expectation to). The recursion itself is untouched (closed item). Reverses ruling R57 (row 10.3,
"keep the GN deletion under MCE") in part: R57 tested the BACKWARD coefficient restored, not this one.

Usage:  python3 F06.py <path>
  <path> = .../consumption_joint_mce.mod : edits the generated MCE text in place (host lines, declarations, assignments).
  <path> = .../consumption_joint.mod     : TIER D route. The R0 joint is NOT changed (the finding is about generator output); the sibling
           build_joint_mce.m of the WORKSPACE copy is edited so pf_exhibit_setup generates the patched MCE model. Refused inside a git work
           tree (the live repo or a clone): there the change belongs in auspac/model/build_joint_mce.m itself.
Env:    F06_HOSTS  comma list of hosts to patch (default the five real hosts)
        F06_CWG=0  consumption only: do NOT subtract alpha_c_wb*au_cwg_on (the host's direct loading on trend growth; subtracted by default)
        F06_MA=N   the term reads the N-quarter average of trend growth, (TREND(-1)-TREND(-1-N))/N, not the one-quarter change (default 1)
        F06_OFF=1  (read by the patched generator at run time, not here) writes the record's MCE model: the probe's control arm
"""
import os, re, subprocess, sys

TREND = {  # host -> (ec, target, the backward host's growth-neutrality trend variable, own-lag coefficients)
    'AU_HH_COR': ('au_ecm_pac_consumption', 'AU_HH_OCOR_L', ['au_hh_cor_pac_L1']),
    'AU_IB_M':   ('au_ecm_pac_mining',      'AU_ELS_L',     ['au_ib_m_pac_L1']),
    'AU_IB_NM':  ('au_ecm_pac_binv',        'AU_IB_NM_O',   ['au_ib_nm_pac_L1', 'au_ib_nm_pac_L2']),
    'AU_IH':     ('au_ecm_pac_ih',          'AU_IH_O',      ['au_ih_pac_L1']),
    'AU_L_MKT':  ('au_ecm_pac_l',           'AU_L_O',       ['au_l_pac_L1', 'au_l_pac_L2', 'au_l_pac_L3']),
}
HOSTS = [h.strip() for h in os.environ.get('F06_HOSTS', ','.join(TREND)).split(',') if h.strip()]
assert HOSTS and all(h in TREND for h in HOSTS), f'F06: unknown host in F06_HOSTS {HOSTS}'
CWG = os.environ.get('F06_CWG', '1') == '1'   # default ON: form c, the tested recommendation (runs F06c; F06_CWG=0 = run F06a)
BETA = '0.98'
MA = int(os.environ.get('F06_MA', '1'))   # window of the trend-growth average, quarters (1 = the backward host's own diff(TREND(-1)))
assert 1 <= MA <= 8, 'F06: F06_MA out of range'


def growth(trend):
    # trend growth a quarter: the lagged change (MA = 1) or its MA-quarter average, (TREND(-1) - TREND(-1-MA))/MA -- same value on a constant-growth path
    return f'diff({trend}(-1))' if MA == 1 else f'({trend}(-1)-{trend}(-{1 + MA}))/{MA}'


def once(t, anchor, what):
    n = t.count(anchor)
    assert n == 1, f'F06: anchor for {what} found {n} times (expected 1): {anchor[:90]!r}'


def pname(h):
    return 'au_gn_mce_' + h[3:].lower()


def patch_mce(p):
    t = open(p).read()
    assert 'au_gn_mce_' not in t, 'F06: already applied'
    decl, asg = [], []
    for h in HOSTS:
        ec, trend, lags = TREND[h]
        a = f'+PE_MCE_{h}+res_{h};'
        once(t, a, f'{h} host line')
        line = [l for l in t.split('\n') if a in l][0]
        assert line.lstrip().startswith(f'diff(log({h})) ='), f'F06: {h}: the anchor is not on the host line'
        assert sorted(set(re.findall(r'\w+_pac_L\d+', line))) == sorted(lags), f'F06: {h}: the own-lag set on the host line moved'
        assert f'{ec}*(' in line, f'F06: {h}: {ec} is not the host EC coefficient'
        rec = f'PE_MCE_{h} =  (1-{ec})*{BETA}*PE_MCE_{h}(+1) + {ec}*('
        once(t, rec, f'{h} recursion')   # the m=1 recursion at beta = 0.98 with this ec: READ, not changed
        g = pname(h)
        t = t.replace(a, f'+PE_MCE_{h}+{g}*{growth(trend)}+res_{h};')   # review 2026-11-29 F06: MCE growth-neutrality term on the R0 host's own trend
        extra = ' - alpha_c_wb*au_cwg_on' if (CWG and h == 'AU_HH_COR') else ''
        decl.append(f'\t{g}\n')
        asg.append(f'{g} = 1 - ({" + ".join(lags)}) - {ec}/(1 - {BETA}*(1 - {ec})){extra};   // review 2026-11-29 F06: MCE growth neutrality of {h}, 1 - own lags - the m=1 recursion\'s pass-through\n')
    assert len(re.findall(r'^parameters\n', t, re.M)) == 1, 'F06: parameters block not unique'
    t = re.sub(r'^parameters\n', 'parameters\n' + ''.join(decl), t, count=1, flags=re.M)
    assert len(re.findall(r'^model;', t, re.M)) == 1, 'F06: model; not unique'
    t = re.sub(r'^model;', lambda m: ''.join(asg) + 'model;', t, count=1, flags=re.M)
    open(p, 'w').write(t)
    print(f'F06: {os.path.basename(p)}: {len(HOSTS)} host(s) given an MCE growth-neutrality term ({", ".join(HOSTS)}){" [consumption net of alpha_c_wb]" if CWG else ""}, trend-growth window {MA} q; equation and variable counts unchanged')


def patch_generator(joint):
    d = os.path.dirname(os.path.abspath(joint)); g = os.path.join(d, 'build_joint_mce.m')
    assert os.path.isfile(g), f'F06: {g} not found'
    r = subprocess.run(['git', '-C', d, 'rev-parse', '--is-inside-work-tree'], capture_output=True, text=True)
    assert r.returncode != 0, 'F06: REFUSED -- this joint is inside a git work tree. The Tier D route edits only the WORKSPACE generator copy.'
    t = open(g).read()
    assert 'F06' not in t, 'F06: workspace generator already patched (the workspace was not re-synced)'
    a0 = "newvars = cell(nrw,1);\n"
    a1 = "    L = strrep(L, ['+res_' h.name], ['+' pv '+res_' h.name]);\n"
    a2 = "if ~endsWith(txt2, newline), txt2 = [txt2 newline]; end\n"
    for a, w in ((a0, 'newvars init'), (a1, 'PE splice'), (a2, 'final newline')):
        once(t, a, w)
    hosts = "{" + ", ".join(f"'{h}'" for h in HOSTS) + "}"
    cwg = "true" if CWG else "false"
    t = t.replace(a0, a0 + "gnF06 = cell(0,2);   % review 2026-11-29 F06: the MCE growth-neutrality parameters (name, assignment)\n")
    t = t.replace(a1, (
        "    % review 2026-11-29 F06: the forward host keeps a growth-neutrality term, c = 1 - own lags - ec/(1 - beta*(1-ec)), on the trend the\n"
        "    % backward host's own term reads (h.trend); the price host has row WP3's term on AU_PITAR_DEV instead. F06_OFF=1 = the record's form.\n"
        "    gnt = '';\n"
        f"    if ismember(h.name, {hosts}) && ~strcmp(getenv('F06_OFF'), '1')\n"
        "        lg = unique(regexp(L, '\\w+_pac_L\\d+', 'match'), 'stable');\n"
        "        assert(~isempty(lg), 'build_joint_mce F06: host %s carries no own-lag coefficient', h.name);\n"
        "        gp = ['au_gn_mce_' lower(h.name(4:end))]; ex = '';\n"
        f"        if {cwg} && strcmp(h.name, 'AU_HH_COR'), ex = ' - alpha_c_wb*au_cwg_on'; end\n"
        "        gnF06(end+1, :) = {gp, sprintf('%s = 1 - (%s) - %s/(1 - %.17g*(1 - %s))%s;   // review 2026-11-29 F06: MCE growth neutrality of %s', gp, strjoin(lg, ' + '), h.ec, beta, h.ec, ex, h.name)}; %#ok<AGROW>\n"
        + ("        gnt = sprintf('+%s*diff(%s(-1))', gp, h.trend);\n" if MA == 1 else
           f"        gnt = sprintf('+%s*(%s(-1)-%s(-{1 + MA}))/{MA}', gp, h.trend, h.trend);   % the {MA}-quarter average of trend growth\n") +
        "    end\n"
        "    L = strrep(L, ['+res_' h.name], ['+' pv gnt '+res_' h.name]);\n"))
    t = t.replace(a2, (
        "for kF06 = 1:size(gnF06, 1)   % review 2026-11-29 F06: declare and set the MCE growth-neutrality parameters (read by no R0 equation, as au_pq_pitar_mce)\n"
        "    assert(numel(regexp(txt2, '^parameters\\n', 'lineanchors')) == 1 && numel(regexp(txt2, '^model;', 'lineanchors')) == 1, 'build_joint_mce F06: parameters / model; not unique');\n"
        "    txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\t%s\\n', gnF06{kF06, 1})], 'once', 'lineanchors');\n"
        "    txt2 = regexprep(txt2, '^model;', [gnF06{kF06, 2} '\\nmodel;'], 'once', 'lineanchors');\n"
        "end\n") + a2)
    open(g, 'w').write(t)
    print(f'F06: TIER D route -- the R0 joint is unchanged; workspace generator {g} patched for {", ".join(HOSTS)}{" [consumption net of alpha_c_wb]" if CWG else ""}, trend-growth window {MA} q')


if __name__ == '__main__':
    p = sys.argv[1]; b = os.path.basename(p)
    if b == 'consumption_joint_mce.mod':
        patch_mce(p)
    elif b == 'consumption_joint.mod':
        patch_generator(p)
    else:
        sys.exit(f'F06: {b} is neither consumption_joint.mod (Tier D route) nor consumption_joint_mce.mod')
