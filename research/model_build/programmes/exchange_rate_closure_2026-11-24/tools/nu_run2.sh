#!/bin/zsh
# nu_run2.sh <label> <nu|asbuilt|opt> <T> "<shock>;<shock>;..." -- PROGRAMME SW, stage S8 (2026-11-26; ../stages/S8.md): the stripped-down FORWARD NOMINAL
# UIP in the MCE regime, or the MCE model of record for comparison, in the DEV WORKSPACE (tools/nu_solve.m). The live tree is read only (rsync live ->
# workspace each run). Mode nu adds two hooks to the WORKSPACE copy of pf_exhibit_setup.m (re-synced from live at the next run):
#   after build_joint_mce   python3 tools/nu_mce_patch.py <workspace consumption_joint_mce.mod>
#   after pf_map_auspac     res_AU_S_GAP's forward column zeroed (the carried residual of the replaced gap law)
# Evidence: ../evidence/<label>.txt and .log. One MATLAB at a time; judged by the token of THIS run's log.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; D=$LIVE/research/model_build/programmes/exchange_rate_closure_2026-11-24; EV=$D/evidence
LAB=$1; MODE=$2; T=$3; SHK=$4
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
# NU_SET (nu_run2.sh, stage S10): 'name=value,...' rewrites each parameter's assignment line in the WORKSPACE joint before the forward model
# is generated from it (run_dev.sh's DEV_SET idiom; exactly one line per name, asserted)
if [ -n "${NU_SET:-}" ]; then python3 - $WS/auspac/model/consumption_joint.mod "$NU_SET" <<'PY2' || { echo "$LAB: NU_SET failed"; exit 1; }
import re, sys
p, kv = sys.argv[1], sys.argv[2]; assert '/AUSPAC_devws/' in p; t = open(p).read()
for item in kv.split(','):
    n, v = [s.strip() for s in item.split('=')]
    rx = re.compile(r'^(\s*' + re.escape(n) + r'\s*=\s*)([^;]+)(;)', re.M); hits = rx.findall(t)
    assert len(hits) == 1, 'NU_SET: %s has %d assignment lines' % (n, len(hits))
    print('NU_SET %s: %s -> %s' % (n, hits[0][1].strip(), v)); t = rx.sub(lambda m: m.group(1) + v + m.group(3), t)
open(p, 'w').write(t)
PY2
fi
if [ $MODE != asbuilt ]; then   # nu: the S8 patch; opt: tools/nu_fwd_opt_patch.py with S9_OPT (stage S9)
  python3 - $WS/auspac/model/pf_exhibit_setup.m <<'PY' || { echo "$LAB: the workspace hooks failed"; exit 1; }
import sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p; t = open(p, encoding='utf-8').read()
a = "S.binfo = build_joint_mce();\n"
b = "S.a   = pf_map_auspac(S.enames, S.xnames, S.init, S.last, Binit, Xall, [S.ishk(:); S.ibs(:)], S.shock);   % ROW B1b\n"
assert t.count(a) == 1 and t.count(b) == 1, 'nu_run: a hook anchor is not unique in the workspace pf_exhibit_setup.m'
ha = ("if ~isempty(getenv('NU_MCE_PATCH')), [nust, nuout] = system([getenv('NU_PY') ' ' getenv('NU_MCE_PATCH') ' ' fullfile(pwd, 'consumption_joint_mce.mod')]); "
      "fprintf('%s', nuout); assert(nust == 0, 'NU: the MCE patch failed'); end   % PROGRAMME SW S8 workspace hook (nu_run.sh)\n")
hb = ("if ~isempty(getenv('NU_MCE_PATCH')) && ~strcmp(getenv('NU_ZERO_RES'), '0'), jnu = find(S.a.x2p == find(strcmp(M_.exo_names, 'res_AU_S_GAP'), 1)); assert(numel(jnu) == 1, 'NU: res_AU_S_GAP is not mapped'); "
      "fprintf('NU: res_AU_S_GAP zeroed in the forward window (max |carried| %.3e)\\n', max(abs(S.a.Xall(:, jnu)))); S.a.Xall(:, jnu) = 0; S.a.Xbase(:, jnu) = 0; end   % PROGRAMME SW S8 workspace hook\n")
t = t.replace(a, a + ha).replace(b, b + hb); open(p, 'w', encoding='utf-8').write(t); print('nu_run: two workspace hooks in pf_exhibit_setup.m')
PY
  # third hook, pf_solve_auspac.m: AU_DE_L joins the zero-pin set at T+1 (the nominal rate stops moving: the spread back at its no-shock value at T),
  # solved inside Newton. The generic flat terminal it would otherwise take is a fixed-point iteration whose map has slope ~1 for this variable: the
  # T = 100 probe hit the 41-pass cap on every solve (boundary move 1e-4) and left an unpinned slow drift in the tail (evidence/S8_nu_T100_probe.txt).
  python3 - $WS/auspac/model/pf_solve_auspac.m <<'PY' || { echo "$LAB: the zero-pin hook failed"; exit 1; }
import sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p; t = open(p, encoding='utf-8').read()
a = "ipvf = find(startsWith(M_.endo_names(:), 'AU_PV_') & "
assert t.count(a) == 1, 'nu_run: the zero-pin anchor is not unique in the workspace pf_solve_auspac.m'
t = t.replace(a, "ipvf = find((startsWith(M_.endo_names(:), 'AU_PV_') | strcmp(M_.endo_names(:), 'AU_DE_L')) & "); open(p, 'w', encoding='utf-8').write(t)
print('nu_run: AU_DE_L joins the zero pin in pf_solve_auspac.m')
PY
  export NU_PY=$(command -v python3) NU_ZERO_RES=1 NU_MCE_PATCH=$D/tools/nu_mce_patch.py
  if [ $MODE = opt ]; then export NU_MCE_PATCH=$D/tools/nu_fwd_opt_patch.py; [ ${S9_OPT:?S9_OPT} = F ] && export NU_ZERO_RES=0; fi   # F keeps the as-built law and its residual
fi
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh; cd auspac/model
export NU_REGIME=${NU_REGIME:-MCE} NU_MODE=$MODE NU_T=$T NU_IMP=$LIVE/auspac/probes/class_table_report.txt NU_OUT=$EV/$LAB.txt NU_SHOCKS=$SHK NU_Q=${NU_Q:-1,2,4,8,12,20,40,60,80,120,160,200,300,400}
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$WS/auspac'); addpath('$D/tools'); nu_solve" > $EV/$LAB.log 2>&1
grep -q "NU SOLVE: DONE" $EV/$LAB.log || { echo "$LAB: NOT MEASURED"; grep -n "rror\|NU patch\|NU:" $EV/$LAB.log | tail -8 | cut -c1-240; exit 1; }
echo "[$(date '+%H:%M:%S')] $LAB: DONE"; grep -E "^NU SOLVE|^no-shock|^== |^UIP check" $NU_OUT | cut -c1-230
