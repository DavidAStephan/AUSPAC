#!/usr/bin/env python3
"""w3e_late_check.py -- W3e diagnosis (register §1.-1129): is the late tail of the consumption target's growth gap (past the gate's windows) a model
property or the terminal condition? The same permanent-minus-control pair solved to T* = 320 and to the witness T* + 60 = 380 (the gate's own two solves,
dumped by run_w3e_dump.m). A terminal artefact moves with the end of the solve; a model property does not. Late decay rates are read on the witness up
to Q340 (= 380 - 40, the gate's own clearance from the terminal). Token 'W3E LATE: DONE'."""
import csv, pathlib, numpy as np
E = pathlib.Path(__file__).resolve().parents[1]/'evidence'
rd = lambda f: {r[0]: np.array([float(x) for x in r[1:]]) for r in list(csv.reader(open(E/f)))[1:]}
A, B = rd('w3e_dev.csv'), rd('w3e_dev_witness.csv'); par = {r[0]: float(r[1]) for r in csv.reader(open(E/'w3e_params.csv'))}
gr = lambda x: np.concatenate([[x[0]], np.diff(x)]); L = lambda x: np.concatenate([[0.0], x[:-1]])
def legs(d): return {'TARGET': d['AU_HH_TARGET'], 'income PV': d['AU_PV_YH'], 'potential income (OCOR_L)': d['AU_HH_OCOR_L'],
                     'wealth x c_w': par['au_c_w']*L(d['AU_WEALTH_GAP']), 'income AU_YH_DIS_REP': d['AU_YH_DIS_REP'], 'potential AU_YSTAR_L': d['AU_YSTAR_L']}
la, lb = legs(A), legs(B); Q = [96, 146, 196, 230, 246, 264, 280, 300, 320, 340]
print('growth gap g, T* = 320 solve (top) vs witness T* + 60 = 380 (bottom); relative move = |gA - gB| / |gB| at each quarter')
for k in la:
    ga, gb = gr(la[k]), gr(lb[k])
    print(f'{k:28} T*   ' + ''.join(f' Q{q} {ga[q-1]:+.3e}' if q <= len(ga) else '' for q in Q))
    print(f'{"":28} T*+60' + ''.join(f' Q{q} {gb[q-1]:+.3e}' for q in Q))
    print(f'{"":28} rel  ' + ''.join(f' Q{q} {abs(ga[q-1]-gb[q-1])/max(abs(gb[q-1]),1e-30):.1e}' if q <= len(ga) else '' for q in Q))
print('\nlate decay rates on the WITNESS solve (|g| ratio per quarter), clear of its terminal by >= 40 q:')
for k in lb:
    g = np.abs(gr(lb[k])); rr = [(g[b-1]/g[a-1])**(1/(b-a)) for a, b in [(146, 196), (196, 246), (246, 296), (296, 340)]]
    sc = np.where(np.diff(np.sign(gr(lb[k])[95:340])) != 0)[0] + 97
    print(f'  {k:28} 146-196 {rr[0]:.5f} 196-246 {rr[1]:.5f} 246-296 {rr[2]:.5f} 296-340 {rr[3]:.5f} | sign changes Q96-340 {list(sc[:8])}')
print('\nW3E LATE: DONE')
