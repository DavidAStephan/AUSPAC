#!/bin/zsh
# xf_fwd_walls.sh <label> ["name=value,name=value"] -- programme XN, OPTION 1 candidate (2026-11-28): the forward walls on
#   R0   : no calibrated leg and no integral (au_ga_on, au_pd_on, au_wd_on 0; au_pcib_theta 0; au_em_a 0), the commodity and FEER terms kept
#   MCE  : ECB-(RE)BASE's forward nominal parity, no equilibrium terms (tools/xf_mce_patch.py)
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
open(p, 'w', encoding='utf-8').write(t.replace(a, "ipvf = find((startsWith(M_.endo_names(:), 'AU_PV_') | strcmp(M_.endo_names(:), 'AU_DE_L')) & "))
p = sys.argv[3]; t = open(p, encoding='utf-8').read(); a = "nfd = (Y(iNB, q - 1) - Y(iNG, q - 1)).';"; assert t.count(a) == 1
open(p, 'w', encoding='utf-8').write(t.replace(a, "ipm = ix('AU_S_PREM'); if any(strcmp(M_.endo_names, 'AU_DE_L')) && ~isempty(ipm), spr = spr - Y(ipm, q).'; fprintf('XF: X_AU_SPREF = the reference spread less its premium (max |premium| %.3e)\\n', max(abs(Y(ipm, q)))); end   % option 1 workspace hook\n" + a))
print('four workspace hooks written')
PY
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export NU_PY=$(command -v python3) NU_MCE_PATCH=$P/tools/xf_mce_patch.py
say "$LAB: workspace joint $(git hash-object $J | cut -c1-12) ${EXTRA:+| $EXTRA}"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${LAB}_pfg.log 2>&1 )
grep -E "^XF|XF patch: DONE|XF: " $EV/${LAB}_pfg.log | sort -u | head -6 | cut -c1-160
grep -q "run stamp: $(date '+%Y-%m-%d')" $WS/auspac/gates/pf_gates_auspac_report.txt && newer=1 || newer=0
[ $WS/auspac/gates/pf_gates_auspac_report.txt -nt $EV/${LAB}_pfg.log -o $newer = 1 ] || true
if ! grep -q "AU_DE_L" $WS/auspac/model/consumption_joint_mce.mod; then say "$LAB: NOT MEASURED -- the forward model does not carry AU_DE_L"; grep -n "rror" $EV/${LAB}_pfg.log | tail -5 | cut -c1-240; exit 1; fi
if [ $(stat -f %m $WS/auspac/gates/pf_gates_auspac_report.txt) -lt $(stat -f %B $EV/${LAB}_pfg.log) ]; then say "$LAB: NOT MEASURED -- no new gate report (the run stopped before the walls)"; grep -n "rror\|assert" $EV/${LAB}_pfg.log | tail -6 | cut -c1-260; exit 1; fi
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${LAB}_pf_gates.txt
say "$LAB walls (run stamp $(grep -m1 'run stamp' $EV/${LAB}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${LAB}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${LAB}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
grep -E "W3E-R WITNESS \(v2|W3E-R WITNESS-NEG|^PF GATES" $EV/${LAB}_pf_gates.txt | cut -c1-230
say "XF END"
