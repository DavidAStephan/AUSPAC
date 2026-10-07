% db04_warm_start_measure.m -- ROW DB0.4, the warm-start MEASUREMENT (scratch; edits nothing; writes evidence/db0/db04_warm_start.txt).
% Question: when only a parameter moves between two batteries, does warm-starting the live 2T seed from the previous battery's saved
% path (auspac/probes/pf2_seed_path.mat, written by pf_phase2_probe) cost less than the cold 50-rung ramp, under the SAME correctness
% wall (relres < 1e-10)? Three timed solves on the compiled model with ONE PAC speed moved post-compile by -5 % (M_.params only):
%   (A) cold ramp, perturbed model          -- what a parameter-only landing pays today
%   (B) warm single 2T solve, perturbed     -- the candidate (guess = the unperturbed saved path)
%   (C) warm single 2T solve, unperturbed   -- the identical-model lower bound (R97 says this case owes no battery anyway)
% Run: matlab -batch "addpath('<this tools dir>'); db04_warm_start_measure"   (by NAME, never run(); one MATLAB at a time).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
repo = mfilename('fullpath'); for k_ = 1:6, repo = fileparts(repo); end   % self-locating: tools/ -> workflow -> programmes -> model_build -> research -> repo (never rely on CWD; run() moves it)
root = fullfile(repo, 'auspac');
addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
cd(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build', 'programmes', 'deployment_blockers_workflow_2026-10-07', 'evidence', 'db0', 'db04_warm_start.txt');
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
seedFile = fullfile(root, 'probes', 'pf2_seed_path.mat');
assert(isfile(seedFile), 'db04: no saved seed path -- run the landing battery first (pf_phase2_probe writes it)');
Wd = load(seedFile);
T = 200; RELWALL = 1e-10;
binfo = build_joint_mce(); %#ok<NASGU>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = auspac_baseline(2*T);
enames = M_.endo_names; xnames = M_.exo_names;
ishk   = find(ismember(exon, [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]));
pintxt = fileread(fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once'); shock = str2double(tk{1});
mlB = M_.maximum_lag;
Binit = zeros(numel(enames), mlB); for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall = zeros(2*T, numel(xnames)); for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
a = pf_map_auspac(enames, xnames, init, last, Binit, Xall, ishk, shock);
if ~isfield(Wd, 'enames_mce')   % a seed saved by the first cut (backward names stored): re-label it with the MCE model's names once
    assert(size(Wd.seed, 1) == numel(M_.endo_names), 'db04: saved seed rows %d vs MCE endo %d', size(Wd.seed, 1), numel(M_.endo_names));
    seed = Wd.seed; mod_sha1 = Wd.mod_sha1; enames_mce = M_.endo_names; save(seedFile, 'seed', 'enames_mce', 'mod_sha1'); Wd = load(seedFile);
end
assert(size(Wd.seed, 1) == numel(M_.endo_names) && size(Wd.seed, 2) >= a.mlP + 2*T && isequal(Wd.enames_mce(:), M_.endo_names(:)), 'db04: saved seed does not match this model');
[~, sh] = system('git hash-object consumption_joint.mod'); sh = strtrim(sh);
p('DB0.4 WARM-START MEASUREMENT (%s) | model %s | saved seed from model %s | T = %d, 2T = %d\n', datestr(now,'yyyy-mm-dd HH:MM'), sh(1:12), Wd.mod_sha1(1:12), T, 2*T);
% the perturbation: the dwelling-investment EC speed, -5 %, post-compile (M_.params only; the compiled file is untouched)
PNAME = 'au_ecm_pac_ih'; ix = find(strcmp(M_.param_names, PNAME), 1);   % the dwelling host's EC speed (model_facts --like ecm_pac)
if isempty(ix), cands = M_.param_names(startsWith(M_.param_names, 'au_ecm_pac_')); assert(~isempty(cands), 'db04: no au_ecm_pac_* parameter'); PNAME = cands{1}; ix = find(strcmp(M_.param_names, PNAME), 1); end
p0 = M_.params(ix);
LIVEB = struct('tolmode','relative','auxinit',true,'accept_relres',1e-10);
res = struct('label',{},'secs',{},'relres',{},'ok',{},'route',{});
% (C) identical model, warm
oW = LIVEB; oW.guess = Wd.seed; oW.pereq = 0; t0 = tic; [~, dC] = pf_solve_pereq(2*T, a, oW); tC = toc(t0);
res(end+1) = struct('label','C warm, unperturbed','secs',tC,'relres',dC.relres,'ok',any(strcmp(dC.pereq_mode,{'CONVERGED','STALLED'})) && dC.relres < RELWALL,'route',char(dC.pereq_mode));
% perturb
M_.params(ix) = 0.95 * p0;
p('perturbation: %s %.6f -> %.6f (-5 %%), post-compile\n', PNAME, p0, M_.params(ix));
% (B) perturbed, warm from the unperturbed path
t0 = tic; [~, dB] = pf_solve_pereq(2*T, a, oW); tB = toc(t0);
res(end+1) = struct('label','B warm, perturbed','secs',tB,'relres',dB.relres,'ok',any(strcmp(dB.pereq_mode,{'CONVERGED','STALLED'})) && dB.relres < RELWALL,'route',char(dB.pereq_mode));
% (A) perturbed, cold ramp
t0 = tic; [~, dA] = pf_solve_ramp(2*T, a, LIVEB); tA = toc(t0);
okA = ~isfield(dA,'rampfail') && dA.ok && dA.relres < RELWALL;
res(end+1) = struct('label','A cold ramp, perturbed','secs',tA,'relres',dA.relres,'ok',okA,'route',char(strjoin(cellstr(dA.rungmodes), ',')));
p('%-26s | %8s | %10s | %-5s | route\n', 'solve', 'seconds', 'relres', 'wall');
for k = 1:numel(res), p('%-26s | %8.0f | %10.3e | %-5s | %s\n', res(k).label, res(k).secs, res(k).relres, string(res(k).ok), res(k).route); end
p('READING: B against A is the saving a parameter-only landing would see; both must meet the same wall (relres < 1e-10) or the warm\n');
p('start is REJECTED and the full ramp runs (pf_phase2_probe PF2_WARM=1 does exactly that). C is the identical-model lower bound.\n');
fclose(fid); type(out);
