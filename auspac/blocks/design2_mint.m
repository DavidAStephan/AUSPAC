function d2 = design2_mint(s)
% design2_mint — generic Design II mint + frozen-literal reconciliation for one
% production PAC block (register §1.-76, Step 5). CWD = auspac/blocks/.
%
% This is `consumption_design2.m` generalised. It compiles the generated mint unit,
% mints the per-component h-vectors on the REAL production companion, and reconciles
% the kind-ll component against the frozen h_pac_<block>_* literals in au_pac.mod —
% READ from the .mod every run, never hardcoded (hardcoded baselines have silently
% decoupled from this model three times).
%
% A `simple` block has no components; its single minted vector is reconciled directly.
%
% Walls, per block:
%   A  every minted h finite; the dd growth-neutrality scalar finite and nonzero
%   B  the kind-ll component reproduces the frozen ll vector — a BIJECTION at bit level
%   C  the re-mint BITES (perturb the EC speed, both components and GN must move) and
%      the restore is BIT-EXACT. §1.-56: a control that cannot visibly fail proves
%      nothing, and this exact check was found vacuous once already (§1.-71: an
%      anonymous handle captured M_ by value).
%   D  GROWTH NEUTRALITY IS COMPANION-INDEPENDENT: perturb a COMPANION coefficient and
%      the h-vector must MOVE while the GN scalar stays BIT-IDENTICAL. §1.-71 measured
%      this on one toy; this tests it on the six real production companions, and it is
%      the claim aux_consumption_dd.mod's own header got wrong.

here    = fileparts(mfilename('fullpath'));
modfile = fullfile(here, '..', '..', 'archive', 'au_pac.mod');
unit    = [s.key '_design2'];
reporth = fullfile(here, [unit '_mint.txt']);
matout  = fullfile(here, [unit '_mint.mat']);

fid  = fopen(reporth, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC DESIGN II mint — %s (register §1.-76 Step 5)\n', s.key);
frep('generated from archive/aux/%s.mod (read-only) | companion %s | pac %s | form %s\n', ...
     s.aux, s.companion, s.pac, upper(s.form));
frep('run stamp: %s | au_pac.mod mtime: %s\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
     char(datetime(dir(modfile).datenum,'ConvertFrom','datenum','Format','yyyy-MM-dd HH:mm:ss')));
frep('\nPRECONDITION READ (§1.-72/-73, off the compiled model):\n  %s\n\n', s.note);

allpass = true;

if isfolder(fullfile(here, ['+' unit])), rmdir(['+' unit], 's'); end
if isfolder(fullfile(here, unit)),       rmdir(unit, 's'); end
dynare(unit, 'nopreprocessoroutput', 'notime');

global M_ %#ok<GVMIS>
frep('LEG 1 compile: PASS (%d endo, %d exo, %d params)\n', M_.endo_nbr, M_.exo_nbr, M_.param_nbr);
frep('        companion members = %d\n', numel(M_.var.(s.companion).eqn));
iscomp = isfield(M_.pac.(s.pac), 'components') && ~isempty(M_.pac.(s.pac).components);
if iscomp
    for i = 1:numel(M_.pac.(s.pac).components)
        frep('        component %d: %-10s kind=%s\n', i, ...
             M_.endo_names{M_.pac.(s.pac).components(i).endo_var}, M_.pac.(s.pac).components(i).kind);
    end
else
    frep('        SIMPLE target, kind = %s (declared, not inferred — §1.-46)\n', M_.pac.(s.pac).kind);
end

pac.initialize(s.pac);
pac.update.expectation(s.pac);
frep('LEG 2 initialize + mint: PASS\n');

pre = ['h_' s.pac];
if iscomp
    n1 = M_.param_names(startsWith(M_.param_names, [pre '_component1_']));
    n2 = M_.param_names(startsWith(M_.param_names, [pre '_component2_']));
    gnname = [s.pac '_component1_pac_growth_neutrality_correction'];
else
    n1 = M_.param_names(startsWith(M_.param_names, [pre '_']));
    n2 = n1;                                    % the single vector IS the reconciled one
    gnname = [s.pac '_pac_growth_neutrality_correction'];
end
v1 = cellfun(@pval, n1); v2 = cellfun(@pval, n2);
hasgn = any(strcmp(M_.param_names, gnname));
if hasgn, gn1 = pval(gnname); else, gn1 = NaN; end

if iscomp, c1lab = 'd2_star, kind dd'; else, c1lab = ['the single vector, kind ' M_.pac.(s.pac).kind]; end
frep('\n--- component 1 (%s) : %d h-parameters, max|h| = %.6e ---\n', c1lab, numel(n1), max(abs(v1)));
frep('  growth-neutrality correction = %s\n', num2str(gn1, '%+.16f'));
if iscomp
    frep('\n--- component 2 (%s, kind ll) : %d h-parameters ---\n', s.target, numel(n2));
    nz = sum(v2 ~= 0);
    frep('  %d of %d nonzero; max|h| = %.6e\n', nz, numel(v2), max(abs(v2)));
end

okA = all(isfinite([v1(:); v2(:)])) && (~hasgn || (isfinite(gn1) && gn1 ~= 0));
frep('\nWALL A  all minted h finite AND growth-neutrality finite/nonzero : %s\n', string(okA));
if ~okA, allpass = false; end

% ---------------------------------------- reconcile against the frozen ll vector
txt = fileread(modfile);
tok = regexp(txt, sprintf('(?m)^(%s_(?!component)\\w+)\\s*=\\s*(-?[\\d.]+(?:[eE][-+]?\\d+)?)\\s*;', pre), 'tokens');
frozen = containers.Map();
for i = 1:numel(tok), frozen(tok{i}{1}) = str2double(tok{i}{2}); end

frep('\nLEG 3 reconciliation vs the frozen vector (%d %s_* literals parsed from au_pac.mod)\n', ...
     frozen.Count, pre);
worst = 0; worstname = ''; nmatched = 0; unmatched = {};
frozen_auspac = nan(numel(n2),1); ismatched = false(numel(n2),1);
for i = 1:numel(n2)
    if iscomp, cand = strrep(n2{i}, [pre '_component2_'], [pre '_']); else, cand = n2{i}; end
    if isKey(frozen, cand)
        b = frozen(cand); dd = abs(v2(i) - b);
        nmatched = nmatched + 1; ismatched(i) = true; frozen_auspac(i) = b;
        frep('  %-52s mint %+.16f  frozen %+.16f  |d| %9.3e\n', cand, v2(i), b, dd);
        if dd > worst, worst = dd; worstname = cand; end
    else
        unmatched{end+1} = n2{i}; %#ok<AGROW>
    end
end
mintnames = n2;
if iscomp
    mintnames = cellfun(@(x) strrep(x, [pre '_component2_'], [pre '_']), n2, 'UniformOutput', false);
end
missing = setdiff(keys(frozen), mintnames);
frep('\n  matched %d of %d frozen literals; %d minted parameters have no frozen auspac\n', ...
     nmatched, frozen.Count, numel(unmatched));
if ~isempty(unmatched), frep('    %s\n', strjoin(unmatched, ', ')); end
frep('  %d frozen literals have no minted auspac: %s\n', numel(missing), strjoin(missing, ', '));

bijective = (nmatched == frozen.Count) && isempty(missing);
okB = bijective && (worst < 1e-12);
frep('\nWALL B  reproduces the frozen vector, BIJECTIVELY, at bit level:\n');
frep('        worst |diff| = %.3e on %s (wall 1e-12) : %s\n', worst, worstname, string(okB));
if ~okB, allpass = false; end

% ---------------------------------------------- LEG 4: the re-mint negative control
ecbase = pval(s.ec); ecalt = ecbase*1.5 + 0.05;
setp(s.ec, ecalt);
pac.initialize(s.pac); pac.update.expectation(s.pac);
v1a = cellfun(@pval, n1); v2a = cellfun(@pval, n2);
gna = NaN; if hasgn, gna = pval(gnname); end
setp(s.ec, ecbase);
pac.initialize(s.pac); pac.update.expectation(s.pac);
v1r = cellfun(@pval, n1); v2r = cellfun(@pval, n2);
gnr = NaN; if hasgn, gnr = pval(gnname); end

m1 = max(abs(v1a - v1)); m2 = max(abs(v2a - v2));
gndelta_rt = 0; gndelta_alt = 1;
if hasgn, gndelta_rt = abs(gnr - gn1); gndelta_alt = abs(gna - gn1); end
rt = max([max(abs(v1r - v1)), max(abs(v2r - v2)), gndelta_rt]);
frep('\nLEG 4 negative control: re-mint at %s = %.6f (production %.6f), then restore\n', s.ec, ecalt, ecbase);
frep('  component-1 max|delta| = %.6e (must MOVE)\n', m1);
if iscomp, frep('  component-2 max|delta| = %.6e (must MOVE)\n', m2); end
if hasgn,  frep('  growth-neutrality %+.16f -> %+.16f\n', gn1, gna); end
frep('  round trip: max|delta| vs the headline mint = %.3e (must be EXACTLY 0)\n', rt);
bites = m1 > 1e-8 && (~iscomp || m2 > 1e-8) && (~hasgn || gndelta_alt > 1e-8);
okC = bites && rt == 0;
frep('WALL C  re-mint bites : %s | bit-exact round trip : %s\n', string(bites), string(rt == 0));
if ~okC, allpass = false; end

% ------------------------- LEG 5: GROWTH NEUTRALITY IS COMPANION-INDEPENDENT
% §1.-71 measured this on ONE toy across four trend idioms and it is the claim
% aux_consumption_dd.mod's own header got WRONG ("GN depends on the companion + unit
% root structure"). Here it is tested where the companion can actually be perturbed, on
% the REAL production companions, with the control built in: move a companion
% coefficient and the h-vector MUST move while the GN scalar must stay BIT-IDENTICAL.
% A test in which nothing moved would be vacuous, which is why both halves are required.
% lambda_q (the yhat_nm belief persistence) is used because every one of the six
% production companions carries var_yhat_nm.
frep('\n--- LEG 5: growth neutrality is COMPANION-INDEPENDENT --------------------\n');
cpar = 'lambda_q';
if ~any(strcmp(M_.param_names, cpar)) || ~hasgn
    frep('  SKIPPED: %s absent from this companion, or no GN scalar to test.\n', cpar);
    okD = true;
else
    cb = pval(cpar);
    setp(cpar, cb*0.85);
    pac.initialize(s.pac); pac.update.expectation(s.pac);
    v1c = cellfun(@pval, n1); v2c = cellfun(@pval, n2); gnc = pval(gnname);
    setp(cpar, cb);
    pac.initialize(s.pac); pac.update.expectation(s.pac);
    v1z = cellfun(@pval, n1); v2z = cellfun(@pval, n2); gnz = pval(gnname);
    hmoved = max([max(abs(v1c - v1)), max(abs(v2c - v2))]);
    gnmove = abs(gnc - gn1);
    rtc    = max([max(abs(v1z - v1)), max(abs(v2z - v2)), abs(gnz - gn1)]);
    frep('  companion %s %.6f -> %.6f\n', cpar, cb, cb*0.85);
    frep('  h-vector max|delta| = %.6e (must MOVE, wall 1e-8)\n', hmoved);
    frep('  growth-neutrality   |delta| = %.6e (must be EXACTLY 0)\n', gnmove);
    frep('  restore: max|delta| vs the headline mint = %.3e (must be EXACTLY 0)\n', rtc);
    okD = hmoved > 1e-8 && gnmove == 0 && rtc == 0;
    frep('WALL D  GN is companion-independent AND the perturbation demonstrably bites : %s\n', string(okD));
end
if ~okD, allpass = false; end

frep('\n--- unrolled PAC expectation (from the generated .inc artefacts; pac.print CRASHES\n');
frep('    on a composite target and is stripped by the generator) ---\n');
incdir = fullfile(here, unit, 'model', 'pac-expectations');
d = dir(fullfile(incdir, '*.inc'));
for k = 1:numel(d)
    frep('%s:\n%s\n\n', d(k).name, fileread(fullfile(incdir, d(k).name)));
end

frep('\n');
if allpass, frep('DESIGN II MINT %s: ALL PASS\n', upper(s.key));
else,       frep('DESIGN II MINT %s: FAIL\n', upper(s.key)); end
fclose(fid);

d2 = struct('key', s.key, 'pac', s.pac, 'form', s.form, 'iscomp', iscomp, ...
            'names_c1', {n1}, 'vals_c1', v1, 'names_c2', {n2}, 'vals_c2', v2, ...
            'frozen_auspac', frozen_auspac, 'ismatched', ismatched, 'gn1', gn1, ...
            'worst_reconciliation', worst, 'worstname', worstname, ...
            'nmatched', nmatched, 'nfrozen', frozen.Count, 'bijective', bijective, ...
            'allpass', allpass);
save(matout, 'd2');
fprintf('design2_mint(%s): report -> %s\n', s.key, reporth);
type(reporth);
end

function setp(nm, v)
global M_ %#ok<GVMIS>
M_.params(strcmp(M_.param_names, nm)) = v;
end

