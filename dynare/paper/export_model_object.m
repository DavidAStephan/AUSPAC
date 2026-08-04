% export_model_object.m -- Stage 1 of the Appendix C/D generator pipeline
% (research/rdp_fix_2026-07-31/C_appendix_generators.md §2.1).
%
% RUN FROM REPO ROOT: matlab -batch "addpath('dynare'); export_model_object"
%
% What it does: loads the ALREADY-COMPILED au_pac model object (dynare/+au_pac/driver.m,
% which reflects the production flag set -- REGIME=0, BEVERIDGE=2, COMFX=0, OPS=0 -- the
% Dynare ifndef defaults, confirmed from dynare/au_pac.log: "Calling Dynare with arguments:
% nograph", i.e. no -D override was given at the compile that produced the artifacts
% currently on disk) and serialises the parts of M_ the appendix generators need to
% dynare/aux/model_object.json.
%
% WHY THIS DOES NOT RE-RUN THE DYNARE PREPROCESSOR: driver.m is pure generated MATLAB --
% it builds M_ (names + M_.params, some of the latter as expressions of EARLIER M_.params
% entries) top-to-bottom with no dependence on the Dynare preprocessor having just run --
% and then, at the very end, calls stoch_simul to solve and simulate the model. Everything
% this exporter needs (names, M_.aux_vars, M_.params) is fully populated BEFORE that call.
% So this script re-executes driver.m UP TO (NOT INCLUDING) the stoch_simul call -- it does
% not compile, does not solve, and does not touch the shared dynare/au_pac/ compiled-object
% directory at all. This sidesteps the "SERIALISE any dynare run" hazard entirely: no dynare
% run happens here.
%
% Freshness: mod_sha1 = git hash-object of the CURRENT dynare/au_pac.mod is stamped into the
% JSON. Per the design doc's own lesson, mtime is NOT used as a freshness signal anywhere in
% this pipeline; check_appendix_tables.sh (§4.7) re-derives this hash independently and
% compares.

repo_root = pwd;
mod_path = fullfile(repo_root, 'dynare', 'au_pac.mod');
driver_path = fullfile(repo_root, 'dynare', '+au_pac', 'driver.m');
out_path = fullfile(repo_root, 'dynare', 'aux', 'model_object.json');

assert(exist(mod_path, 'file') == 2, 'export_model_object: %s not found -- run from repo root', mod_path);
assert(exist(driver_path, 'file') == 2, 'export_model_object: %s not found -- compile au_pac.mod first', driver_path);

% ---- ⚠ STALE-BUILD TRIPWIRE (added 2026-08-04, after this fired live) ----
% This script stamps mod_sha1 = hash of the CURRENT au_pac.mod onto an object rebuilt from
% +au_pac/driver.m, which is the artefact of whatever compile last ran. If the .mod has been
% EDITED since that compile, the two disagree and the stamp is a lie -- and it is the worst kind
% of lie, because model_facts.py's whole freshness contract is "mod_sha1 matches => the object
% describes this .mod". Freshness detection is then defeated for every downstream consumer.
%
% Hit live 2026-08-04: au_pac.mod gained m_gi and n_gi (Phase 1 leg carve), export_model_object
% was run before recompiling, and it emitted param=689 -- the pre-edit count -- stamped with the
% post-edit hash. check_weight_closure.py then failed with KeyError: 'm_gi' on a supposedly
% "fresh=True" object. Only that crash surfaced it.
%
% mtime is deliberately used here and ONLY here, and only in the one direction where it is
% sound. It cannot prove the object is fresh (a same-second edit, a touch, a clock skew).
% It CAN prove the object is stale: if the source is strictly newer than the file generated
% from it, the generated file cannot reflect the source. That is a one-way tripwire, not the
% freshness signal the header (correctly) says this pipeline does not use.
d_mod = dir(mod_path);
d_drv = dir(driver_path);
assert(d_drv.datenum >= d_mod.datenum - 1/86400, sprintf([ ...
    'export_model_object: au_pac.mod (%s) is NEWER than +au_pac/driver.m (%s).\n' ...
    'The compiled artefacts predate the current .mod, so exporting now would stamp the\n' ...
    'CURRENT .mod hash onto a STALE object and silently defeat model_facts freshness.\n' ...
    'Recompile first:\n' ...
    '  matlab -sd dynare -batch "addpath(''/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab''); dynare au_pac.mod -DREGIME=0 nograph"'], ...
    datestr(d_mod.datenum, 'yyyy-mm-dd HH:MM:SS'), datestr(d_drv.datenum, 'yyyy-mm-dd HH:MM:SS')));

% ---- provenance: git hash-object + HEAD, computed via system(), not hand-typed ----
[gs1, mod_sha1] = system(sprintf('git hash-object %s', mod_path));
assert(gs1 == 0, 'export_model_object: git hash-object failed');
mod_sha1 = strtrim(mod_sha1);
[gs2, repo_head] = system('git rev-parse HEAD');
assert(gs2 == 0, 'export_model_object: git rev-parse HEAD failed');
repo_head = strtrim(repo_head);

% ---- truncate driver.m before the stoch_simul call: find that line, keep everything
% strictly before it. No local `function` definitions exist in driver.m (verified: grep
% '^function ' returns nothing), so truncation is safe -- nothing after the cut point is
% a dependency of anything before it. ----
raw = fileread(driver_path);
lines = strsplit(raw, '\n');
cut = find(~cellfun('isempty', regexp(lines, '^\[info, oo_, options_, M_\] = stoch_simul', 'once')), 1);
assert(~isempty(cut), 'export_model_object: could not find the stoch_simul line to truncate at -- driver.m format changed, re-inspect by hand');
safe_lines = lines(1:cut-1);
safe_src = strjoin(safe_lines, '\n');

% ---- addpath Dynare's matlab folder (needed for global_initialization etc, exactly as
% check_bk.m / check_bk_var.m do) ----
addpath(genpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'));

global M_ options_ oo_ estim_params_ bayestopt_ dataset_ dataset_info estimation_info
eval(safe_src);

assert(isstruct(M_) && isfield(M_, 'endo_nbr'), 'export_model_object: M_ was not populated by the truncated driver script');

% ---- the stamped "flags" block below is a LITERAL. It must therefore be PROVEN, not asserted.
% Hit live 2026-07-28: a gate battery left +au_pac/ compiled at REGIME=1, this script exported
% that build, and stamped it "REGIME": 0. counts silently became endo=396 orig_endo=351 (the
% insulated belief VAR is REGIME=0 only), and check_appendix_tables.sh 4.7 did NOT catch it --
% 4.7 compares the .mod hash, which is regime-independent. Only a human noticing 410 -> 396 did.
% So: refuse to export unless the loaded build really is the default one. ----
dyn_flags = getenv('DYN_FLAGS');
assert(isempty(strtrim(dyn_flags)), ...
    ['export_model_object: DYN_FLAGS is set to "%s". This script stamps flags as ' ...
     'REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0, so it must only ever run against the DEFAULT build. ' ...
     'Recompile with DYN_FLAGS unset (matlab -sd dynare -batch "dynare au_pac.mod ...") and re-run.'], dyn_flags);

% Structural corroboration: the insulated belief-VAR states exist ONLY under REGIME=0, so their
% absence proves a non-default build even if DYN_FLAGS was cleared after the compile.
regime0_markers = {'b_u_gap', 'b_yhat_nm', 'b_pi_au_gap'};
missing_markers = regime0_markers(~ismember(regime0_markers, M_.endo_names));
assert(isempty(missing_markers), ...
    ['export_model_object: the compiled model is missing the REGIME=0-only insulated belief-VAR ' ...
     'state(s) %s, so +au_pac/ was NOT built at the default flags. Recompile the default build ' ...
     'before exporting.'], strjoin(missing_markers, ', '));

n_endo = M_.endo_nbr;
n_orig_endo = M_.orig_endo_nbr;
n_exo = M_.exo_nbr;
n_param = M_.param_nbr;
n_aux = numel(M_.aux_vars);
assert(n_aux == n_endo - n_orig_endo, 'export_model_object: aux count mismatch (%d vs %d-%d)', n_aux, n_endo, n_orig_endo);

fid = fopen(out_path, 'w');
assert(fid > 0, 'export_model_object: cannot open %s for writing', out_path);

esc = @(s) strrep(strrep(s, '\', '\\'), '"', '\"');

fprintf(fid, '{\n');
fprintf(fid, '  "stamp": {\n');
fprintf(fid, '    "generated": "%s",\n', datestr(now, 'yyyy-mm-ddTHH:MM:SS'));
fprintf(fid, '    "mod_sha1": "%s",\n', mod_sha1);
fprintf(fid, '    "repo_head": "%s",\n', repo_head);
fprintf(fid, '    "dynare_ver": "%s",\n', M_.dynare_version);
% The flags literal is safe to write ONLY because the two assertions above proved the loaded
% build is the default one. flags_source records what was actually checked. It previously
% claimed to quote dynare/au_pac.log but hardcoded the quoted text -- a fabricated provenance
% string sitting one line below a fabricated flags block (both fixed 2026-07-28).
fprintf(fid, '    "flags": {"REGIME": 0, "BEVERIDGE": 2, "COMFX": 0, "OPS": 0},\n');
fprintf(fid, '    "flags_source": "%s"\n', esc(sprintf( ...
    ['verified at export: DYN_FLAGS empty (=> .mod @#ifndef defaults) AND REGIME=0-only ' ...
     'belief-VAR markers %s present in M_.endo_names; endo=%d orig_endo=%d exo=%d'], ...
    strjoin(regime0_markers, '/'), n_endo, n_orig_endo, n_exo)));
fprintf(fid, '  },\n');
fprintf(fid, '  "counts": {"endo": %d, "orig_endo": %d, "aux": %d, "exo": %d, "param": %d},\n', ...
    n_endo, n_orig_endo, n_aux, n_exo, n_param);

% ---- endo (all n_endo, in M_ index order; aux = i > orig_endo_nbr) ----
fprintf(fid, '  "endo": [\n');
for i = 1:n_endo
    nm = M_.endo_names{i};
    isaux = i > n_orig_endo;
    comma = ','; if i == n_endo, comma = ''; end
    fprintf(fid, '    {"i": %d, "name": "%s", "aux": %s}%s\n', i, esc(nm), lower(mat2str(isaux)), comma);
end
fprintf(fid, '  ],\n');

% ---- aux (all n_aux, M_.aux_vars order == endo_index order 364..410) ----
fprintf(fid, '  "aux": [\n');
for k = 1:n_aux
    a = M_.aux_vars(k);
    comma = ','; if k == n_aux, comma = ''; end
    fprintf(fid, '    {"i": %d, "type": %d, "orig_index": %d, "orig_lead_lag": %d, "orig_expr": "%s"}%s\n', ...
        a.endo_index, a.type, a.orig_index, a.orig_lead_lag, esc(a.orig_expr), comma);
end
fprintf(fid, '  ],\n');

% ---- exo (all n_exo) ----
fprintf(fid, '  "exo": [\n');
for i = 1:n_exo
    nm = M_.exo_names{i};
    comma = ','; if i == n_exo, comma = ''; end
    fprintf(fid, '    {"i": %d, "name": "%s"}%s\n', i, esc(nm), comma);
end
fprintf(fid, '  ],\n');

% ---- param (all n_param, %.17g round-trip value) ----
fprintf(fid, '  "param": [\n');
for i = 1:n_param
    nm = M_.param_names{i};
    v = M_.params(i);
    comma = ','; if i == n_param, comma = ''; end
    fprintf(fid, '    {"i": %d, "name": "%s", "value": %s}%s\n', i, esc(nm), sprintf('%.17g', v), comma);
end
fprintf(fid, '  ]\n');
fprintf(fid, '}\n');
fclose(fid);

fprintf('export_model_object: wrote %s\n', out_path);
fprintf('  counts: endo=%d orig_endo=%d aux=%d exo=%d param=%d\n', n_endo, n_orig_endo, n_aux, n_exo, n_param);
fprintf('  mod_sha1=%s repo_head=%s\n', mod_sha1, repo_head);
