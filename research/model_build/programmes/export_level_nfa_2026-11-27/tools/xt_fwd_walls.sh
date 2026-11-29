#!/bin/zsh
# xt_fwd_walls.sh (2026-11-28): xf_fwd_walls.sh with the TRYM / AUS-M terminal -- the equilibrium real rate steps at Q1 to the value a long-run solve
# gives (XT_K per log unit of permanent commodity-trend shift; R0 read XR5: -3.9955 % for +10 %), the gap is pinned to its reference value in the last quarter.
# No setup cache. Below, xf's own header.
# xf_fwd_walls.sh <label> ["name=value,name=value"] -- programme XN, OPTION 1 candidate (2026-11-28): the forward walls on
#   R0   : no calibrated leg and no integral (au_ga_on, au_pd_on, au_wd_on 0; au_pcib_theta 0; au_em_a 0), the commodity and FEER terms kept
#   MCE  : ECB-(RE)BASE's forward nominal parity, no equilibrium terms (tools/xt_mce_patch.py)
# in the DEV WORKSPACE only (the live tree is read; evidence is written). Four workspace hooks, as stage S8's nu_run.sh:
#   pf_exhibit_setup  after build_joint_mce: the forward patch; after pf_map_auspac: res_AU_S_GAP's carried column zeroed
#   pf_solve_auspac   AU_DE_L joins the zero pin at T+1
#   pf_emref_attach   X_AU_SPREF = the reference path's spread LESS its premium (the gate-off path is then an exact gate-on solution)
# The optional second argument sets further parameters in the workspace joint (a wealth-loading variant). One MATLAB at a time; tokens.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
LAB=$1; EXTRA=${2:-}
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod
python3 - $J "au_ga_on=0,au_pd_on=0,au_wd_on=0,au_pcib_theta=0,au_em_a=0,au_em_s=0${EXTRA:+,$EXTRA}" <<'PY' || { say "STOP: a parameter edit failed"; exit 1; }
import re, sys
p, sets = sys.argv[1], sys.argv[2]; assert '/AUSPAC_devws/' in p; t = open(p, encoding='utf-8').read()
for kv in sets.split(','):
    n, v = kv.split('='); hits = list(re.finditer(r'(?m)^' + re.escape(n) + r' = [^;]*;', t)); assert len(hits) == 1, '%s: %d assignment line(s)' % (n, len(hits))
    m = hits[0]; print('  %s: %s -> %s' % (n, m.group(0)[len(n) + 3:-1], v)); t = t[:m.start()] + '%s = %s;' % (n, v) + t[m.end():]
open(p, 'w', encoding='utf-8').write(t)
PY
python3 - $WS/auspac/model/pf_exhibit_setup.m $WS/auspac/model/pf_solve_auspac.m $WS/auspac/model/pf_emref_attach.m <<'PY' || { say "STOP: a workspace hook failed"; exit 1; }
import sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p; t = open(p, encoding='utf-8').read()
a = "S.binfo = build_joint_mce();\n"
b = "S.a   = pf_map_auspac(S.enames, S.xnames, S.init, S.last, Binit, Xall, [S.ishk(:); S.ibs(:)], S.shock);   % ROW B1b\n"
assert t.count(a) == 1 and t.count(b) == 1
ha = ("[nust, nuout] = system([getenv('NU_PY') ' ' getenv('NU_MCE_PATCH') ' ' fullfile(pwd, 'consumption_joint_mce.mod')]); fprintf('%s', nuout); assert(nust == 0, 'XF: the MCE patch failed');   % option 1 workspace hook\n")
hb = ("jnu = find(S.a.x2p == find(strcmp(M_.exo_names, 'res_AU_S_GAP'), 1)); assert(numel(jnu) == 1, 'XF: res_AU_S_GAP is not mapped'); fprintf('XF: res_AU_S_GAP zeroed in the forward window (max |carried| %.3e)\\n', max(abs(S.a.Xall(:, jnu)))); S.a.Xall(:, jnu) = 0; S.a.Xbase(:, jnu) = 0;   % option 1 workspace hook\n")
open(p, 'w', encoding='utf-8').write(t.replace(a, a + ha).replace(b, b + hb))
p = sys.argv[2]; t = open(p, encoding='utf-8').read(); a = "ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & "; assert t.count(a) == 1
t = t.replace(a, "ipvf = find((startsWith(M_.endo_names(:), 'AU_PV_') | strcmp(M_.endo_names(:), 'AU_DE_L')) & ")
g = "% ---- the guess -----------------------------------------------------------------\n"; assert t.count(g) == 1
hk = ("iqs = find(strcmp(M_.exo_names, 'X_AU_QTSW'), 1);   % XT workspace hook: the solved terminal\n"
      "if ~isempty(iqs) && M_.params(strcmp(M_.param_names, 'au_em_on')) ~= 0   % gate off (the reference pass): the switch stays 0\n"
      "    iqt = find(strcmp(M_.exo_names, 'X_AU_QTERM'), 1); iqd = find(strcmp(M_.exo_names, 'X_AU_QSS'), 1); assert(isfield(a, 'qref') && ~isempty(a.qref), 'XT: a.qref is not attached');\n"
      "    cpc = find(a.x2p == find(strcmp(M_.exo_names, 'res_AU_PCOM_BAR'), 1)); assert(numel(cpc) == 1 && isfield(a, 'Xbase') && ~isempty(a.Xbase), 'XT: the commodity-trend column or a.Xbase');\n"
      "    dsh = sum(a.Xall(1:Tn, cpc) - a.Xbase(1:Tn, cpc)); kx = str2double(getenv('XT_K')); assert(isfinite(kx), 'XT: XT_K'); if isfield(opt, 'uip_pin0') && ~isempty(opt.uip_pin0) && opt.uip_pin0, kx = -41.9212; fprintf('XT PLANT: the terminal of the R0 equation, not the solved one\\n'); end   % R492 run: W3E-R's planted wedge 1 restated for this closure\n"
      "    oo.exo_simul(a.mlP+1, iqd) = kx*dsh; oo.exo_simul(a.mlP+Tn, iqs) = 1; oo.exo_simul(a.mlP+Tn, iqt) = a.qref(min(Tn, numel(a.qref)));\n"
      "    fprintf('XT: T %d | permanent commodity-trend shift %+.6f -> equilibrium step %+.4f %% at Q1 | gap pinned at Q%d to %+.6f\\n', Tn, dsh, kx*dsh, Tn, a.qref(min(Tn, numel(a.qref))));\n"
      "end\n")
open(p, 'w', encoding='utf-8').write(t.replace(g, hk + g))
p = sys.argv[3]; t = open(p, encoding='utf-8').read(); a = "nfd = (Y(iNB, q - 1) - Y(iNG, q - 1)).';"; assert t.count(a) == 1
open(p, 'w', encoding='utf-8').write(t.replace(a, "a.qref = Y(ix('AU_S_GAP'), q).';   % XT workspace hook: the reference path's gap\n" + "ipm = ix('AU_S_PREM'); if any(strcmp(M_.endo_names, 'AU_DE_L')) && ~isempty(ipm), ide = ix('AU_DE_L'); assert(size(Y, 2) >= a.mlP + Tn + 1, 'XT: no column after the horizon'); spr = spr - Y(ipm, q).' - Y(ide, q + 1).';   % XT2: less the reference's own next-quarter change, so the gate-off path solves the gate-on parity\n fprintf('XF: X_AU_SPREF = the reference spread less its premium (max |premium| %.3e)\\n', max(abs(Y(ipm, q)))); end   % option 1 workspace hook\n" + a))
print('six workspace hooks written')
PY
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export NU_PY=$(command -v python3) NU_MCE_PATCH=$P/tools/xt_mce_patch.py
say "$LAB: workspace joint $(git hash-object $J | cut -c1-12) ${EXTRA:+| $EXTRA}"
( env XT_K=${XT_K:--41.9212} caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${LAB}_pfg.log 2>&1 )
grep -E "^XF|XF patch: DONE|XF: " $EV/${LAB}_pfg.log | sort -u | head -6 | cut -c1-160; grep -E "^XT: " $EV/${LAB}_pfg.log | sort -u | head -12 | cut -c1-200
grep -q "run stamp: $(date '+%Y-%m-%d')" $WS/auspac/gates/pf_gates_auspac_report.txt && newer=1 || newer=0
[ $WS/auspac/gates/pf_gates_auspac_report.txt -nt $EV/${LAB}_pfg.log -o $newer = 1 ] || true
if ! grep -q "AU_DE_L" $WS/auspac/model/consumption_joint_mce.mod; then say "$LAB: NOT MEASURED -- the forward model does not carry AU_DE_L"; grep -n "rror" $EV/${LAB}_pfg.log | tail -5 | cut -c1-240; exit 1; fi
if [ $(stat -f %m $WS/auspac/gates/pf_gates_auspac_report.txt) -lt $(stat -f %B $EV/${LAB}_pfg.log) ]; then say "$LAB: NOT MEASURED -- no new gate report (the run stopped before the walls)"; grep -n "rror\|assert" $EV/${LAB}_pfg.log | tail -6 | cut -c1-260; exit 1; fi
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${LAB}_pf_gates.txt
say "$LAB walls (run stamp $(grep -m1 'run stamp' $EV/${LAB}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${LAB}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${LAB}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|^PF GATES" $EV/${LAB}_pf_gates.txt | cut -c1-230
say "XT END"
