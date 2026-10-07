% consumption_design2 — mint the DESIGN II composite target on the REAL 23-state
% production consumption companion, and reconcile the kind-ll component against
% the frozen h_pac_c_* literals in au_pac.mod (register §1.-70 Step 1; this is the
% checkpoint-1 evidence package).
%
% CWD CONTRACT: runs with CWD = auspac/blocks/ (AUSPAC's estimation CWD; dynare
% writes its build dirs here, both gitignored). Called BY NAME with blocks/ on the
% path — never via run().
%
% This is a MINT unit, not an estimation unit: the 23 gap states are model-internal
% belief-VAR states (production's insulated companion), so they are not observable
% and pac.estimate.nls cannot be run against them until the blocks that produce
% them migrate. The estimable composite-target pilot is consumption.mod.
%
% Reads archive/au_pac.mod READ-ONLY for the frozen literals (never hardcode them —
% hardcoded baselines have silently decoupled from the model three times).
% Writes consumption_design2_mint.txt (tracked evidence; its final token is the
% verdict) and consumption_design2_mint.mat (gitignored; the pilot gate reads it).

here    = fileparts(mfilename('fullpath'));            % auspac/blocks
reporth = fullfile(here, 'consumption_design2_mint.txt');
matout  = fullfile(here, 'consumption_design2_mint.mat');
modfile = fullfile(here, '..', '..', 'archive', 'au_pac.mod');

fid = fopen(reporth, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC DESIGN II mint — composite pac_target_info on the production 23-state companion\n');
frep('block: consumption_design2 (auspac/blocks) | companion: esat_consumption, parameters verbatim\n');
frep('frozen-literal source: archive/au_pac.mod (read-only)\n');
% Self-dating: a gate report is not proof the gate ran (§1.-2). A run that dies
% before its final token leaves the PREVIOUS run's complete report on disk looking
% like evidence, which is exactly what happened here on 2026-08-20.
frep('run stamp: %s | au_pac.mod mtime: %s\n\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
     char(datetime(dir(modfile).datenum,'ConvertFrom','datenum','Format','yyyy-MM-dd HH:mm:ss')));

d2_allpass = true;

% ---------------------------------------------------------------- compile
if isfolder(fullfile(here, '+consumption_design2')), rmdir('+consumption_design2', 's'); end
if isfolder(fullfile(here, 'consumption_design2')),  rmdir('consumption_design2',  's'); end
dynare('consumption_design2', 'nopreprocessoroutput', 'notime');
frep('LEG 1 compile: PASS (%d endo, %d exo, %d params)\n', M_.endo_nbr, M_.exo_nbr, M_.param_nbr);
frep('        companion members = %d, components = %d\n', ...
     numel(M_.var.esat_consumption.eqn), numel(M_.pac.pac_c.components));
for i = 1:numel(M_.pac.pac_c.components)
    frep('        component %d: %-8s kind=%s\n', i, ...
         M_.endo_names{M_.pac.pac_c.components(i).endo_var}, M_.pac.pac_c.components(i).kind);
end

% ------------------------------------------------- initialize + mint (Fix-B)
pac.initialize('pac_c');
pac.update.expectation('pac_c');
frep('\nLEG 2 initialize + mint: PASS (trend = Fix-B driftless RW in levels, the\n');
frep('      aux_consumption_dd.mod eq_cstar vintage, as a direct var_model member)\n');

% pval() reads the LIVE global M_ on every call. An anonymous handle would capture
% M_ by value at creation and make the re-mint checks below vacuous (measured).
getp = @pval;
c1 = M_.param_names(startsWith(M_.param_names, 'h_pac_c_component1_'));
c2 = M_.param_names(startsWith(M_.param_names, 'h_pac_c_component2_'));
gn1 = getp('pac_c_component1_pac_growth_neutrality_correction');

c1_base = cellfun(getp, c1);
c2_base = cellfun(getp, c2);

frep('\n--- component 1 (c_star, kind dd) : %d h-parameters ---\n', numel(c1));
frep('  [shape caveat: this file ships trend-entry idiom C (level member, kind dd) because\n');
frep('   it reproduces aux_consumption_dd.mod''s leg-B mint exactly. The loading below is on\n');
frep('   a LEVEL. See the .mod header and probes/trend_entry_probe_report.txt — the estimable\n');
frep('   block consumption.mod ships idiom A instead, and must.]\n');
for i = 1:numel(c1)
    if abs(c1_base(i)) > 0, frep('  %-56s = %+.16f\n', c1{i}, c1_base(i)); end
end
frep('  (%d of %d are exactly zero)\n', sum(c1_base == 0), numel(c1));
frep('  growth-neutrality correction                             = %+.16f\n', gn1);

frep('\n--- component 2 (c_hat, kind ll) : %d h-parameters ---\n', numel(c2));
for i = 1:numel(c2)
    frep('  %-56s = %+.16f\n', c2{i}, c2_base(i));
end
has_gn2 = any(strcmp(M_.param_names, 'pac_c_component2_pac_growth_neutrality_correction'));
frep('  growth-neutrality parameter declared for the ll component: %s\n', string(has_gn2));

% WALL A: every minted number finite, GN finite and nonzero.
finite_ok = all(isfinite([c1_base; c2_base])) && isfinite(gn1) && gn1 ~= 0;
frep('\nWALL A  all component h-vectors finite AND dd growth-neutrality finite/nonzero : %s\n', string(finite_ok));
if ~finite_ok, d2_allpass = false; end

% ------------------------------------------- reconcile vs the frozen literals
% Frozen ll vector: h_pac_c_var_<state>_lag_<k> + h_pac_c_constant in au_pac.mod.
txt = fileread(modfile);
tok = regexp(txt, '(?m)^(h_pac_c_(?!component)\w+)\s*=\s*(-?[\d.]+(?:[eE][-+]?\d+)?)\s*;', 'tokens');
frozen = containers.Map();
for i = 1:numel(tok), frozen(tok{i}{1}) = str2double(tok{i}{2}); end
frep('\nLEG 3 reconciliation vs the frozen ll vector (%d literals parsed from au_pac.mod)\n', frozen.Count);
frep('%-46s %22s %22s %12s\n', 'coefficient', 'Design II component2', 'frozen au_pac.mod', 'abs diff');

worst = 0; worstname = ''; nmatched = 0; unmatched = {}; unmatched_v = [];
ismatched = false(numel(c2),1); frozen_auspac = nan(numel(c2),1);
for i = 1:numel(c2)
    cand = strrep(c2{i}, 'h_pac_c_component2_', 'h_pac_c_');
    if isKey(frozen, cand)
        b = frozen(cand); dd = abs(c2_base(i)-b);
        nmatched = nmatched + 1; ismatched(i) = true; frozen_auspac(i) = b;
        frep('%-46s %+22.16f %+22.16f %12.3e\n', cand, c2_base(i), b, dd);
        if dd > worst, worst = dd; worstname = cand; end
    else
        unmatched{end+1} = c2{i}; unmatched_v(end+1) = c2_base(i); %#ok<SAGROW>
    end
end
frep('\n  matched %d of %d frozen literals; %d component2 parameters have no frozen auspac:\n', ...
     nmatched, frozen.Count, numel(unmatched));
for i = 1:numel(unmatched), frep('    %s = %+.16f\n', unmatched{i}, unmatched_v(i)); end

missing = setdiff(keys(frozen), cellfun(@(s) strrep(s,'h_pac_c_component2_','h_pac_c_'), c2, 'UniformOutput', false));
frep('  %d frozen literals have no component2 auspac: %s\n', numel(missing), strjoin(missing, ', '));

% WALL B: the kind-ll component reproduces the frozen gap loadings. The two mints
% share companion, discount and PAC parameters, and the added trend block is
% block-diagonal to the gap block, so this is a BIT-LEVEL claim, not a tolerance.
frep('\nWALL B  ll component reproduces the frozen ll vector: worst |diff| = %.3e on %s (wall 1e-12) : %s\n', ...
     worst, worstname, string(worst < 1e-12));
if ~(worst < 1e-12), d2_allpass = false; end

% ---------------------------------------- LEG 4: the re-mint negative control
% WALL B and the invariance claims are only worth reading if the re-mint machinery
% demonstrably BITES. (§1.-56: a control that does not visibly FAIL proves nothing.
% The first run of this script read parameters through an anonymous handle, which
% captures M_ by value at creation — every "invariant" check passed vacuously.)
% Perturb the PAC error-correction speed, which enters hVectors through params(1)
% and so must move BOTH components and the growth-neutrality scalar; then restore
% it and require a BIT-EXACT round trip back to the headline mint.
b0_base = getp('b0_c'); b0_alt = 0.25;
M_.params(strcmp(M_.param_names, 'b0_c')) = b0_alt;
pac.initialize('pac_c');
pac.update.expectation('pac_c');
c1_alt = cellfun(getp, c1); c2_alt = cellfun(getp, c2);
gn1_alt = getp('pac_c_component1_pac_growth_neutrality_correction');

frep('\nLEG 4 negative control: re-mint at b0_c = %.4f (production value %.4f), then restore\n', b0_alt, b0_base);
frep('  dd  component max|delta| = %.6e (must MOVE)\n', max(abs(c1_alt - c1_base)));
frep('  ll  component max|delta| = %.6e (must MOVE)\n', max(abs(c2_alt - c2_base)));
frep('  growth-neutrality        %+.16f -> %+.16f\n', gn1, gn1_alt);

M_.params(strcmp(M_.param_names, 'b0_c')) = b0_base;
pac.initialize('pac_c');
pac.update.expectation('pac_c');
c1_rt = cellfun(getp, c1); c2_rt = cellfun(getp, c2);
gn1_rt = getp('pac_c_component1_pac_growth_neutrality_correction');
rt = max([max(abs(c1_rt - c1_base)), max(abs(c2_rt - c2_base)), abs(gn1_rt - gn1)]);
frep('  round trip back to b0_c = %.4f: max|delta| vs the headline mint = %.3e\n', b0_base, rt);

bites   = max(abs(c1_alt - c1_base)) > 1e-8 && max(abs(c2_alt - c2_base)) > 1e-8 && abs(gn1_alt-gn1) > 1e-8;
roundok = rt == 0;
frep('\nWALL C  re-mint bites (negative control) : %s | bit-exact round trip : %s\n', ...
     string(bites), string(roundok));
if ~(bites && roundok), d2_allpass = false; end

% The unrolled expectation, read from the .inc artefacts Dynare writes. NOT via
% pac.print: it CRASHES on this composite target (print_expectations.m:442 indexes
% transformations{k,2} on a 1-column cell) — measured 2026-08-20, and it took down
% a whole pilot run before the report token could be written. The .inc files are
% emitted before that crash and carry the same content.
frep('\n--- unrolled PAC expectation (from the generated .inc artefacts) ---\n');
incdir = fullfile(here, 'consumption_design2', 'model', 'pac-expectations');
for f = {'pac_c-expression.inc', 'pac_c-growth-neutrality-correction.inc'}
    p = fullfile(incdir, f{1});
    if isfile(p), frep('%s:\n%s\n\n', f{1}, fileread(p)); else, frep('%s: ABSENT\n', f{1}); end
end
try
    evalc("pac.print('pac_c','eq_dln_c_pac')");
    frep('pac.print on this composite target: succeeded\n');
catch ME_print
    frep('pac.print on this composite target: FAILS — %s (shipped-code limitation, guarded)\n', ME_print.message);
end

frep('\n');
if d2_allpass
    frep('DESIGN II MINT: ALL PASS\n');
else
    frep('DESIGN II MINT: FAIL\n');
end
fclose(fid);

d2 = struct();
d2.names_c1 = c1; d2.vals_c1 = c1_base;
d2.names_c2 = c2; d2.vals_c2 = c2_base; d2.frozen_auspac = frozen_auspac; d2.ismatched = ismatched;
d2.gn1 = gn1; d2.worst_reconciliation = worst; d2.worstname = worstname;
d2.nmatched = nmatched; d2.nfrozen = frozen.Count; d2.allpass = d2_allpass;
save(matout, 'd2');

fprintf('consumption_design2: mint report written to %s\n', reporth);
type(reporth);
