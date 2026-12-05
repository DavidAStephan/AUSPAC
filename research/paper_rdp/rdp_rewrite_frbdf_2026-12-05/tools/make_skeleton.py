#!/usr/bin/env python3
"""make_skeleton.py -- programme RW Stage 3: the skeleton of the FR-BDF-ordered paper in documentation/rdp/sections_rw/ and main_rw.tex.

One-off (Stage 3). Writes, per section file: headings and labels for every slot of WORKFLOW.md section 2, the \\input of each generated
fragment at its place, and a `% PENDING` block per slot listing the CROSSWALK.tsv units that move there (src:lines, kind, labels, gist,
stale/handtyped flags), so the Stage 4 drafter works from the list. Refuses to overwrite a section file that no longer carries the skeleton
marker (a drafter's work is never clobbered).
"""
import csv, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
RDP = os.path.join(REPO, 'documentation', 'rdp')
OUT = os.path.join(RDP, 'sections_rw')
XW = os.path.join(HERE, '..', 'CROSSWALK.tsv')
MARK = '%% RW-SKELETON (programme RW Stage 3) -- replace the PENDING blocks; delete this line when the section is drafted.'

HOSTS = [('5.1', 'pq', 'The Non-mining Value-added Price', 'sec:rw_pac_pq'), ('5.2', 'l', 'Market Hours: Labour Demand', 'sec:rw_pac_l'),
         ('5.3', 'consumption', 'Household Consumption', 'sec:rw_pac_c'), ('5.4', 'binv', 'Non-mining Business Investment', 'sec:rw_pac_ib'),
         ('5.5', 'mining', 'Mining Investment', 'sec:rw_pac_m'), ('5.6', 'ih', 'Dwelling Investment', 'sec:rw_pac_ih')]

def fig(stem, caption, label, note):
    return ('\\begin{figure}[htbp]\\centering\n\\includegraphics[width=\\textwidth]{%s}\n\\caption{%s}\\label{%s}\n'
            '\\par\\smallskip{\\footnotesize\\emph{Notes:} %s}\n\\end{figure}\n' % (stem, caption, label, note))

# file, section title, section label, slots: (slot id, heading or None, label, [fragments])
SECTIONS = [
    ('W01_intro', 'Introduction', 'sec:intro', [('1', None, None, [])]),
    ('W02_glance', 'The Model at a Glance', 'sec:rw_glance', [
        ('2', None, None, []),
        ('2.1', 'Expectations and Polynomial Adjustment Costs', 'sec:rw_glance_pac', []),
        ('2.2', 'The Belief Layer and Three Expectation Regimes', 'sec:rw_glance_beliefs', []),
        ('2.3', 'Supply and the Industry Structure', 'sec:rw_glance_supply', []),
        ('2.4', 'Demand Components and their Deflators', 'sec:rw_glance_demand', []),
        ('2.5', 'The Financial and External Block', 'sec:rw_glance_fin', []),
        ('2.6', 'Accounting Framework and Public Finances', 'sec:rw_glance_acc', []),
        ('2.7', 'The Long Run', 'sec:rw_glance_lr', []),
        ('2.8', 'Estimation Approach', 'sec:rw_glance_est', [])]),
    ('W03_expectations', 'Expectations: the Belief VAR and the PAC Framework', 'sec:rw_var', [
        ('3', None, None, []),
        ('3.1', 'Specification of the Belief VAR', 'sec:rw_var_spec', ['tables/gen_belief_core_system', 'tables/gen_belief_core_matrix']),
        ('3.2', 'Estimation of the Belief Core', 'sec:rw_var_est', ['tables/gen_belief_core_estimates']),
        ('3.3', 'Estimation Results and Impulse Responses', 'sec:rw_var_irf', [
            fig('dd_belief_irf_rate', 'The Belief Core: Response to a Cash-rate Shock', 'fig:rw_core_irf_rate',
                'Responses of the belief core alone (no live model) to a 100 basis point annualised cash-rate innovation, deviations from zero.'),
            fig('dd_belief_irf_world', 'The Belief Core: Response to a US Output Gap Shock', 'fig:rw_core_irf_world',
                'Responses of the belief core alone to a 1 per cent US output gap innovation, deviations from zero.')]),
        ('3.4', 'From Beliefs to PAC Expectations', 'sec:rw_var_pac', []),
        ('3.5', 'Three Expectation Regimes', 'sec:rw_var_regimes', [])]),
    ('W04_supply', 'Supply: Production and the Industry Structure', 'sec:rw_supply', [
        ('4', None, None, []),
        ('4.1', 'Notation and the Five-way Partition of Value Added', 'sec:rw_supply_partition', ['tables/gen_supply_partition']),
        ('4.2', 'Technology: the CES Core, Factor Demands and Capital', 'sec:rw_supply_tech', []),
        ('4.3', 'Trend Labour Input', 'sec:rw_supply_labour', []),
        ('4.4', 'Potential Output, Gaps and Aggregation', 'sec:rw_supply_potential', []),
        ('4.5', 'Long-run Output and the Balanced-growth Path', 'sec:rw_supply_bgp', []),
        ('4.6', 'Provenance of the Supply Coefficients', 'sec:rw_supply_prov', ['tables/gen_supply_params'])]),
    ('W05_pac', 'The PAC Equations', 'sec:rw_pac', [('5', None, None, [])] + [
        (sid, title, lab, ['tables/gen_vars_%s' % k, 'tables/gen_est_%s' % k, 'tables/gen_pac_policy_%s' % k]) for sid, k, title, lab in HOSTS]),
    ('W06_other', 'The Other Equations', 'sec:rw_other', [
        ('6', None, None, []),
        ('6.1', 'Wages and the Rest of the Labour Market', 'sec:rw_other_wages', ['tables/gen_vars_wages', 'tables/gen_est_wages']),
        ('6.2', 'External Trade and Commodity Prices', 'sec:rw_other_trade', ['tables/gen_vars_exports', 'tables/gen_est_exports',
                                                                              'tables/gen_vars_imports', 'tables/gen_est_imports']),
        ('6.3', 'The Deflator Chain and Consumer Prices', 'sec:rw_other_prices', []),
        ('6.4', 'The Financial Block', 'sec:rw_other_fin', []),
        ('6.5', 'Fiscal Policy and Public Finances', 'sec:rw_other_fiscal', []),
        ('6.6', 'Accounting Framework, Income Accounts and the External Position', 'sec:rw_other_acc', []),
        ('6.7', 'Trends and Exogenous Processes', 'sec:rw_other_trends', [])]),
    ('W07_properties', 'Model Properties and Impulse Responses', 'sec:properties', [
        ('7', None, None, []),
        ('7.1', 'Long-run Convergence and Neutrality', 'sec:rw_prop_lr', [
            fig('dd_baseline_convergence', 'The Unconditional Baseline: History and Projection', 'fig:rw_baseline',
                'The R0 no-shock baseline from the 2026Q2 launch (vertical line). Expenditure shares are of real (chain-volume) GDP.')]),
        ('7.2', 'Impulse Responses', 'sec:rw_prop_irf', ['tables/fig_dd_irf_other']),
        ('7.3', 'Monetary Transmission across the Expectation Regimes', 'sec:rw_prop_regimes', ['tables/fig_dd_irf_monetary', 'tables/tab_s11_auspac_three_regime']),
        ('7.4', 'Comparison with Peer Models', 'sec:rw_prop_peer', []),
        ('7.5', 'Announced Paths, Scenarios and Optimal Control', 'sec:rw_prop_scen', [])]),
    ('W08_conclusion', 'Conclusion', 'sec:rw_conclusion', [('8', None, None, [])]),
]


def load_xw():
    rows = []
    with open(XW, encoding='utf-8') as f:
        next(f)
        for r in csv.DictReader(f, delimiter='\t'):
            rows.append(r)
    return rows


def slot_of(dest):
    d = dest.split(':')[-1]
    m = re.match(r'(\d(?:\.\d)?)', d)
    return (m.group(1), d[len(m.group(1)):].lstrip('-')) if m else (d, '')


def main():
    xw = load_xw()
    by = {}
    for r in xw:
        s, part = slot_of(r['dest'])
        by.setdefault(s, []).append((part, r))
    os.makedirs(OUT, exist_ok=True)
    placed = set()
    for fn, title, lab, slots in SECTIONS:
        path = os.path.join(OUT, fn + '.tex')
        if os.path.exists(path) and MARK not in open(path, encoding='utf-8').read():
            print('make_skeleton: %s has been drafted (no skeleton marker): left untouched' % os.path.relpath(path, REPO)); continue
        L = [MARK, '\\section{%s}' % title, '\\label{%s}' % lab, '']
        for sid, head, slab, frags in slots:
            if head:
                L += ['\\subsection{%s}' % head, '\\label{%s}' % slab, '']
            units = by.get(sid, [])
            placed.add(sid)
            if sid.startswith('5.') or sid in ('6.1', '6.2'):
                for part, lead in (('vars', 'Variables'), ('target', 'Target'), ('shortrun', 'Short-run equation'), ('expectations', 'Expectations'), ('contrib', 'Dynamic contributions')):
                    if sid in ('6.1', '6.2') and part == 'expectations':
                        continue
                    L.append('\\paragraph{%s.}' % lead)
                    L += pending([u for p, u in units if p == part or (part == 'target' and p == '')], sid + '-' + part)
                    if part == 'vars':
                        L += ['\\input{%s}' % f for f in frags if 'gen_vars' in f]
                    if part == 'shortrun':
                        L += ['\\input{%s}' % f for f in frags if 'gen_est' in f]
                    if part == 'expectations':
                        L += ['\\input{%s}' % f for f in frags if 'gen_pac_policy' in f]
                    if part == 'contrib':
                        L.append('%% G7 (dynamic contributions) is built after the restructure lands (R507 (4)).')
                    L.append('')
                rest = [u for p, u in units if p not in ('vars', 'target', 'shortrun', 'expectations', 'contrib', '')]
                if rest:
                    L += pending(rest, sid + ' (other parts)')
            else:
                L += pending([u for _, u in units], sid)
                for f in frags:
                    L.append(f if f.startswith('\\begin') else '\\input{%s}' % f)
            L.append('')
        L.append('\\FloatBarrier')
        open(path, 'w', encoding='utf-8').write('\n'.join(L) + '\n')
        print('make_skeleton: wrote %s' % os.path.relpath(path, REPO))
    unplaced = sorted({slot_of(r['dest'])[0] for r in xw} - placed - {'DROP'})
    print('make_skeleton: destinations not in the skeleton (appendices, footnotes, drops): %s' % ', '.join(unplaced))


def pending(units, sid):
    if not units:
        return ['%% PENDING %s: no crosswalk unit moves here; draft new text from the generated fragments and the model.' % sid]
    out = ['%% PENDING %s: %d crosswalk unit(s) move here --' % (sid, len(units))]
    for u in units:
        flags = ''.join([' [STALE]' if u['stale'] == 'True' else '', ' [HANDTYPED]' if u['handtyped_numbers'] == 'True' else ''])
        out.append('%%   %s:%s %s%s%s -- %s' % (u['src'].replace('documentation/rdp/', ''), u['lines'], u['kind'],
                                               (' {%s}' % u['labels']) if u['labels'] else '', flags, u['gist'].replace('%', 'pct')))
    return out


if __name__ == '__main__':
    sys.exit(main())
