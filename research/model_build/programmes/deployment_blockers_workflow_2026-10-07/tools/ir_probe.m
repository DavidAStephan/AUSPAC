function ir_probe()
% ir_probe -- IR0.3 tool 2 (WORKFLOW_IRF_ISSUES.md §2): the CHANNEL-ATTRIBUTION probe. PROBE-ONLY: no .mod edit, no pin, no wall.
% Runs ONE arm under post-compile parameter switches and dumps the LEVELS of every endogenous and exogenous series on the shocked
% and the no-shock path (same switches on both), plus the parameter vector, for ir_terms.py.
%
% ENV
%   IRP_ARM      comp:<id>              a comparator arm (research/comparators/comparator_overlays_2026-09-29/comparator_arms_probe.m's arm_table),
%                                       run THROUGH that probe's IR0.3 hooks, so the arm, its variant, its normalisation and its
%                                       nominal pin are the comparator's own (never a second copy of the arm table);
%                class:<cert>[:<arm>]   a class-table arm (auspac/parity/shock_defs('class')), R0 only, size IRP_SCALE
%                                       (defaults: eps_i 0.25 = 100bp, exact by construction; eps_eff_bar 0.01 = +1 %, the auspac's
%                                       own LR2 size). Other class arms need IRP_SCALE: this probe does not re-run the P66
%                                       normalisation, so its size is stated, not certified.
%   IRP_SET      'name=value,...'       switches, applied after the arm's variant to BOTH paths; reset per run
%   IRP_REGIMES  R0 (default) | R0,MCE,HY ...  (comp only)
%   IRP_TAG      output folder name under evidence/probe/ (default: arm id + '_base')
%   IRP_SCALE    class arms: shock size (exogenous units)
% OUTPUT  evidence/probe/<tag>/: dump/<id>_<REG>_s1.csv, _s0.csv, _params.csv; STAMP.txt (mod sha1, arm, switches, regimes, time);
%         for comp arms also the comparator's own report and CSV rows.
% CWD CONTRACT: auspac/model (the comparator probe and the class route both compile consumption_joint there). Judge by
%         STAMP.txt's last line 'IR_PROBE: DONE' and the mtime of the dump files, never the exit code.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir_probe: CWD must be auspac/model');
irp.root = fileparts(pwd); irp.repo = fileparts(irp.root);
irp.here = fileparts(mfilename('fullpath'));
irp.arm = getenv('IRP_ARM'); assert(~isempty(irp.arm), 'ir_probe: set IRP_ARM=comp:<id> or class:<cert>[:<arm>]');
irp.set = getenv('IRP_SET'); irp.regs = getenv('IRP_REGIMES'); if isempty(irp.regs), irp.regs = 'R0'; end
irp.tag = getenv('IRP_TAG');
pp = strsplit(irp.arm, ':'); irp.kind = pp{1}; irp.id = pp{2};
if isempty(irp.tag), irp.tag = [strrep(strjoin(pp(2:end), '_'), ':', '_') '_base']; end
if strcmp(irp.kind, 'raw'), irp.id = pp{2}; end
irp.out = fullfile(irp.here, '..', 'evidence', 'probe', irp.tag); irp.dump = fullfile(irp.out, 'dump');
if ~isfolder(irp.dump), mkdir(irp.dump); end
[~, sha] = system(sprintf('cd "%s" && git --no-pager hash-object auspac/model/consumption_joint.mod', irp.repo));
irp.stamp = fullfile(irp.out, 'STAMP.txt');
fs = fopen(irp.stamp, 'w');
fprintf(fs, 'ir_probe | %s | model sha1 %s | arm %s | regimes %s | IRP_SET [%s]\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(sha), irp.arm, irp.regs, irp.set);
fclose(fs);
switch irp.kind
  case 'comp'
    addpath(fullfile(irp.repo, 'research', 'comparators/comparator_overlays_2026-09-29'));
    setenv('COMPARM_ONLY', irp.id); setenv('COMPARM_REGIMES', irp.regs); setenv('COMPARM_SUFFIX', '');
    setenv('COMPARM_OUTDIR', irp.out); setenv('COMPARM_SET', irp.set); setenv('COMPARM_DUMP', irp.dump);
    c = onCleanup(@() cellfun(@(e) setenv(e, ''), {'COMPARM_ONLY', 'COMPARM_REGIMES', 'COMPARM_OUTDIR', 'COMPARM_SET', 'COMPARM_DUMP'}));
    irp_run_comp();
    rep = fileread(fullfile(irp.out, 'comparator_arms_report.txt'));
    ok = contains(rep, 'COMPARATOR ARMS PROBE: DONE');
    fs = fopen(irp.stamp, 'a'); fprintf(fs, 'comparator report token: %s\n', string(ok));
  case 'class'
    irp_run_class(irp, pp);
    fs = fopen(irp.stamp, 'a');
  case 'raw'   % ROW DB1.1 (this copy only): raw:<label>:<exo>:<size>:<K> -- add <size> to residual <exo> for quarters 1..K, R0, dump id <label>
    irp_run_raw(irp, pp);
    fs = fopen(irp.stamp, 'a');
  otherwise
    error('ir_probe: IRP_ARM kind must be comp, class or raw, got %s', irp.kind);
end
d = dir(fullfile(irp.dump, '*_s1.csv'));
fprintf(fs, 'dump files: %s\nIR_PROBE: DONE\n', strjoin({d.name}, ' '));
fclose(fs);
fprintf('ir_probe -> %s\n', irp.out);
end

function irp_run_comp()
% the comparator probe is a SCRIPT; run it in this function's own workspace so its variables cannot reach ir_probe's
comparator_arms_probe;
end

function irp_run_class(irp, pp)
global M_ options_
root = irp.root; addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
assert(strcmp(irp.regs, 'R0'), 'ir_probe: class arms run in R0 only (IRP_REGIMES=%s)', irp.regs);
S = shock_defs('class'); sel = strcmp({S.cert}, pp{2});
if numel(pp) >= 3, sel = sel & strcmp({S.arm}, pp{3}); end
assert(nnz(sel) == 1, 'ir_probe: class arm %s matched %d entries', strjoin(pp(2:end), ':'), nnz(sel));
sh = S(sel);
sc = str2double(getenv('IRP_SCALE'));
if isnan(sc)
    switch sh.cert
      case 'eps_i', sc = 0.25;
      case 'eps_eff_bar', sc = 0.01;
      otherwise, error('ir_probe: class arm %s needs IRP_SCALE (no certified normalisation is re-run here)', sh.cert);
    end
end
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
fs = fopen(irp.stamp, 'a');
if ~isempty(irp.set)
    for kv = strsplit(irp.set, ',')
        q = strsplit(kv{1}, '='); ip = find(strcmp(M_.param_names, strtrim(q{1})), 1);
        assert(~isempty(ip), 'ir_probe: %s is not a compiled parameter', q{1});
        fprintf(fs, 'SET %s : %.10g -> %s\n', q{1}, M_.params(ip), q{2});
        M_.params(ip) = str2double(q{2});
    end
end
[init, innov0, exon, last] = auspac_baseline(T);
s0 = simul_backward_model(init, T, innov0);
[s1, dbg] = shock_run_arm(sh, sc, innov0, exon, init, T, last);
fprintf(fs, 'class arm %s (%s): scale %.6g, %s\n', sh.cert, sh.label, sc, dbg);
fclose(fs);
L = max(M_.maximum_lag, 4); rr = (last+1-L):(last+T); h = (-L:T-1)';   % 4 history rows: diff(X(-1)) needs X(-2) at h = 0
id = strjoin(pp(2:end), '_');
for w = {{'s1', s1}, {'s0', s0}}
    ds = w{1}{2}; X = ds(rr).data; nm = ds.name(:)';
    fd = fopen(fullfile(irp.dump, sprintf('%s_R0_%s.csv', id, w{1}{1})), 'w');
    fprintf(fd, 'h'); fprintf(fd, ',%s', nm{:}); fprintf(fd, '\n');
    fprintf(fd, ['%d', repmat(',%.17g', 1, size(X, 2)), '\n'], [h, X]'); fclose(fd);
end
fd = fopen(fullfile(irp.dump, sprintf('%s_R0_params.csv', id)), 'w'); fprintf(fd, 'name,value\n__model__,%s\n', M_.fname);
for i = 1:numel(M_.param_names), fprintf(fd, '%s,%.17g\n', M_.param_names{i}, M_.params(i)); end
fclose(fd);
end

function irp_run_raw(irp, pp)
% ROW DB1.1 raw arm (DB copy of ir_probe only): IRP_ARM=raw:<label>:<exo>:<size>:<K>. The residual <exo> is raised by <size> in quarters
% 1..K of the R0 projection (K = 1: an impulse); everything else as irp_run_class (same baseline, same dump layout, dump id <label>).
global M_ options_
root = irp.root; addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
assert(numel(pp) >= 5, 'ir_probe raw: need raw:<label>:<exo>:<size>:<K>');
label = pp{2}; exo = pp{3}; sz = str2double(pp{4}); K = str2double(pp{5});
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, exon, last] = auspac_baseline(T);
ie = find(strcmp(exon, exo), 1); assert(~isempty(ie), 'ir_probe raw: %s is not an exogenous of the backward model', exo);
s0 = simul_backward_model(init, T, innov0);
X = innov0.data; X(1:K, ie) = X(1:K, ie) + sz;
s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
fs = fopen(irp.stamp, 'a'); fprintf(fs, 'raw arm %s: %s + %.6g for quarters 1..%d (R0)\n', label, exo, sz, K); fclose(fs);
L = max(M_.maximum_lag, 4); rr = (last+1-L):(last+T); h = (-L:T-1)';
for w = {{'s1', s1}, {'s0', s0}}
    ds = w{1}{2}; Xd = ds(rr).data; nm = ds.name(:)';
    fd = fopen(fullfile(irp.dump, sprintf('%s_R0_%s.csv', label, w{1}{1})), 'w');
    fprintf(fd, 'h'); fprintf(fd, ',%s', nm{:}); fprintf(fd, '\n');
    fprintf(fd, ['%d', repmat(',%.17g', 1, size(Xd, 2)), '\n'], [h, Xd]'); fclose(fd);
end
fd = fopen(fullfile(irp.dump, sprintf('%s_R0_params.csv', label)), 'w'); fprintf(fd, 'name,value\n__model__,%s\n', M_.fname);
for i = 1:numel(M_.param_names), fprintf(fd, '%s,%.17g\n', M_.param_names{i}, M_.params(i)); end
fclose(fd);
end
