#!/bin/zsh
# pg_w3e_dump.sh -- ROW PG (2026-11-21): the forward walls on light battery PGL1 printed a NEW failing host on wall W3e, AU_IB_NM (rho2 0.99594 against
# the bar 0.99288; the record, HHF2, read 0.98730). Which leg of AU_IB_NM_TARGET carries the slow tail? The dump copy of the LIVE PF gate, made as
# research/model_build/programmes/w3e_diagnosis_2026-11-04/tools/make_w3e_dump.py makes it (the gate's own solves; its report goes beside the dump, never
# to auspac/gates/), then pg_w3e_legs.py. The dump (three large csv files) is written to PG_DUMP_DIR (the scratchpad), the leg table to evidence/a3/pg/.
# One MATLAB at a time; judged by the token 'W3E DUMP: WRITTEN'.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/pg
D=${PG_DUMP_DIR:?the folder for the dump}; mkdir -p $D
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
cd $REPO; source auspac/aux/auspac_env.sh
say "model $(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)"
python3 - $REPO $D <<'PY' || { echo "STOP: the dump copy was not made"; exit 1; }
import pathlib, sys
R, D = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
src = (R/'research'/'model_build'/'programmes'/'w3e_diagnosis_2026-11-04'/'tools'/'make_w3e_dump.py').read_text()
# the generator's own text, with its two paths re-pointed: the gate copy goes to the dump folder, not to the 11-04 programme's tools
a = "H = pathlib.Path(__file__).resolve().parent; R = H.parents[4]"; assert src.count(a) == 1
src = src.replace(a, "H = pathlib.Path(%r); R = pathlib.Path(%r)" % (str(D), str(R)))
exec(compile(src, 'make_w3e_dump(pg)', 'exec'))
PY
cat > $D/pg_w3e_run.m <<'M'
% pg_w3e_run -- the setup of auspac/probes/run_pf_gates_only.m, then the dump copy of the gate (w3e_dump_gates.m beside this file).
here = fileparts(mfilename('fullpath')); root = fullfile(getenv('PG_REPO'), 'auspac');
addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model')); addpath(here);
try
    cd(fullfile(root, 'model'));
    w3e_dump_gates;
catch ME
    fprintf('W3E DUMP: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
M
PG_REPO=$REPO W3E_DUMP=$D/w3e caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$D'); pg_w3e_run" > $D/dump_run.log 2>&1
say "$(grep -h 'W3E DUMP' $D/dump_run.log | tail -1 | cut -c1-200)"
grep -q "W3E DUMP: WRITTEN" $D/dump_run.log || { say "STOP: no dump"; grep -n "rror" $D/dump_run.log | tail -5 | cut -c1-300; exit 0; }
grep -h "run stamp\|WALL W3e\|AU_IB_NM     ec\|W3E-R WITNESS (" $D/w3e_gates_report.txt | cut -c1-200
python3 $P/tools/a3/pg_w3e_legs.py $D > $EV/PGL1_w3e_legs.txt 2>&1; cut -c1-200 $EV/PGL1_w3e_legs.txt
say "PG W3E DUMP END"
