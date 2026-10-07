% scale_inventory — S1 of the SCALE-HYGIENE pass (register §1.-94; rule
% research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE.md).
%
% WHAT THIS MEASURES AND WHY IT IS THE UNITS MAP'S EVIDENCE. §1.-93 established that
% the §1.-90 kill is the ABSOLUTE-TOLERANCE class: `options_.dynatol.f` is an ABSOLUTE
% ∞-norm residual tolerance (`sim1.m:151/158`), so the typed 1e-9 is only a meaningful
% wall while every equation's own variables are small enough that 1e-9 sits ABOVE the
% double-precision floor `8·eps(S)` of the scale S they are written on. It does not:
% `AU_N` is employment IN PERSONS (~1.2e7-1.3e7 at launch, and the trend-ON projection
% grows it), `AU_COE` is nominal compensation in $m, and the cvm flows are $m. B1 (a
% DERIVED absolute wall) was refuted at §1.-93 by its own correctness test — no single
% absolute tolerance serves a 1e8..1e-4 span — so the pay is to SHRINK THE SPAN.
%
% This probe does not change anything. It reports, per endogenous and exogenous:
%   S_hist   max |value| over the inversion history
%   S_T      |value| at the last quarter of a trend-ON no-shock baseline of T = T_ec
%   S        max(S_hist, S_T) — the scale the Newton actually sees over the horizon
%   8·eps(S) the double-precision residual floor that scale implies
% sorted by S, with the typed 1e-9 wall printed beside it. A variable whose 8·eps(S)
% EXCEEDS 1e-9 is one whose equations cannot be solved to the typed wall at all: the
% Newton stops when the ∞-norm is below it, and for that equation the norm can never
% get there.
%
% ⚠ `simul_backward_model` RETURNS FEWER VARIABLES THAN THE MODEL HAS (README, §1.-81):
% it drops the AUX family. Those are reported from `init` alone and marked, never
% silently omitted — an AUX_ENDO_LAG of a cvm level carries the SAME scale as its
% parent and is in the Newton vector.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with probes/ on the path.
% Judge by scale_inventory_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'scale_inventory: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'scale_inventory_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC SCALE INVENTORY — S1 of the scale-hygiene pass (register §1.-94)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

TYPED = 1e-9;                                   % options_.dynatol.f, auspac_baseline.m
ec_m  = pval('au_ecm_pac_mining');
T     = ceil(20 + log(1e-5)/log(1 - ec_m));     % T_ec, DERIVED (tot_parking's own form)
frep('horizon T = T_ec = %d (derived from au_ecm_pac_mining = %.6f)\n', T, ec_m);
frep('typed absolute residual wall options_.dynatol.f = %.0e\n\n', TYPED);

% --- the green trend-ON baseline, at the horizon the kill is measured against.
[init, innov0, exon, last] = auspac_baseline(T);
solved = true;
try
    sim0 = simul_backward_model(init, T, innov0);
catch ME
    solved = false; sim0 = []; frep('⚠ baseline did NOT solve at T = %d: %s\n\n', T, ME.message);
end
rs = (last+1):(last+T);

% --- assemble the inventory. Every endogenous and exogenous of the COMPILED model,
% so the AUX family is present whether or not the simulator returns it.
names = [M_.endo_names; M_.exo_names];
kind  = [repmat({'endo'}, numel(M_.endo_names), 1); repmat({'exo'}, numel(M_.exo_names), 1)];
n     = numel(names);
Sh = nan(n,1); ST = nan(n,1); src = repmat({'-'}, n, 1);
for i = 1:n
    v = names{i};
    if any(strcmp(init.name, v))
        x = init{v}.data; Sh(i) = max(abs(x(isfinite(x))));
    end
    if ~isempty(sim0) && any(strcmp(sim0.name, v))
        y = sim0.(v)(rs(end)).data; if isfinite(y), ST(i) = abs(y); src{i} = 'sim'; end
    elseif any(strcmp(exon, v))
        j = find(strcmp(exon, v), 1); y = innov0.data(end, j);
        if isfinite(y), ST(i) = abs(y); src{i} = 'exo'; end
    end
end
S = max([Sh ST], [], 2, 'omitnan');
floorS = 8*eps(S);
[~, ord] = sort(S, 'descend', 'MissingPlacement', 'last');

frep('--- FULL INVENTORY, sorted by S = max(S_hist, S_T) ---------------------------\n');
frep('%-22s %-5s %12s %12s %12s %11s %-6s %s\n', 'variable','kind','S_hist','S_T','S','8*eps(S)','Q346','ABOVE 1e-9?');
nbad = 0; badnames = {};
for k = 1:n
    i = ord(k);
    if ~isfinite(S(i)), continue, end
    above = floorS(i) > TYPED;
    if above, nbad = nbad + 1; badnames{end+1} = names{i}; end %#ok<SAGROW>
    frep('%-22s %-5s %12.4e %12.4e %12.4e %11.3e %-6s %s\n', names{i}, kind{i}, ...
        Sh(i), ST(i), S(i), floorS(i), src{i}, string(above));
end
nmiss = sum(~isfinite(S));
frep('\n%d variables carry no finite scale (never observed / not returned) and are omitted.\n', nmiss);

% --- the number that decides: the vector's own span.
Smax = max(S(isfinite(S)));
Smin = min(S(isfinite(S) & S > 0));
frep('\n--- THE SPAN, WHICH IS WHAT B1 COULD NOT SERVE (§1.-93) ----------------------\n');
frep('  S_max  = %.4e  (%s)\n', Smax, names{find(S == Smax, 1)});
frep('  S_min  = %.4e  (%s)\n', Smin, names{find(S == Smin, 1)});
frep('  span   = %.3e orders of magnitude\n', log10(Smax/Smin));
frep('  floor implied by S_max : 8*eps(S_max) = %.3e  (typed wall %.0e)\n', 8*eps(Smax), TYPED);
frep('  the typed wall is %s at the top of the vector.\n', ...
     string(8*eps(Smax) > TYPED) + " (ABOVE = unreachable)");
frep('  %d of %d scaled variables have 8*eps(S) ABOVE the typed wall.\n', nbad, n - nmiss);

% --- the rescale candidates: everything above 1e5 at either end.
frep('\n--- RESCALE CANDIDATES (S >= 1e5 at launch or at Q%d) -------------------------\n', T);
frep('%-22s %-5s %12s %12s %11s  %s\n', 'variable','kind','S_hist','S_T','8*eps(S)','growth S_T/S_hist');
cand = {};
for k = 1:n
    i = ord(k);
    if ~isfinite(S(i)) || S(i) < 1e5, continue, end
    cand{end+1} = names{i}; %#ok<SAGROW>
    frep('%-22s %-5s %12.4e %12.4e %11.3e  %8.3f\n', names{i}, kind{i}, Sh(i), ST(i), floorS(i), ST(i)/Sh(i));
end
frep('\n%d rescale candidates.\n', numel(cand));

% --- what the pass has to achieve, stated as arithmetic rather than as a hope.
frep('\n--- WHAT A UNIT CHANGE BUYS, per candidate scale factor ----------------------\n');
for f = [1e3 1e6]
    frep('  every candidate / %.0e : S_max -> %.4e, floor -> %.3e, typed wall valid: %s\n', ...
        f, Smax/f, 8*eps(Smax/f), string(8*eps(Smax/f) <= TYPED));
end

% --- CONTROL: the arithmetic above must be reproducible from the printed numbers, and
% a variable the pass does NOT touch must keep its scale. AU_PI_GAP is a percent-class
% gap and is in no rescale class; assert it is not a candidate.
ipi = find(strcmp(names, 'AU_PI_GAP'), 1);
ctrl = ~isempty(ipi) && isfinite(S(ipi)) && S(ipi) < 1e5;
frep('\nCONTROL a percent-class gap (AU_PI_GAP, S = %.4e) is NOT a rescale candidate : %s\n', ...
     S(ipi), string(ctrl));

frep('\n');
if ~solved
    frep('SCALE INVENTORY: BASELINE UNSOLVED — inventory is history-only\n');
elseif ~ctrl
    frep('SCALE INVENTORY: RUN DOES NOT STAND (control)\n');
else
    frep('SCALE INVENTORY: MEASURED (%d candidates, S_max %.3e, floor %.3e vs typed %.0e)\n', ...
         numel(cand), Smax, 8*eps(Smax), TYPED);
end
fclose(fid); type(report);
