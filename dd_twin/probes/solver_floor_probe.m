% solver_floor_probe — HOW MUCH OF THE TWIN-vs-PRODUCTION IRF GAP IS THE SOLUTION CONCEPT
% ALONE, AND NOT THE MISSING EQUATIONS?
%
% Workflow research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md §2.1 (P1.5), register §1.-171.
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with probes/ and parity/ on the path.
% Judge by solver_floor_probe_report.txt's final token, never the exit code (§1.-66).
%
% ============================================================================
% §0  WHY THIS IS NOT THE PROBE THE WORKFLOW SPECIFIED — a design correction, recorded
% ============================================================================
% §2.1 said: "take the blocks where the twin is already a bit-exact port, construct the smallest
% closed sub-system that PRODUCTION also solves standalone, and compare paths."
% ⛔ THAT IS IMPOSSIBLE AND THE WORKFLOW SHOULD NOT HAVE ASKED FOR IT. Production is READ-ONLY and
% NEVER RE-RUN (§8 non-negotiable); the certificates were generated once at model-sha1 81152876.
% There is no production-side run to compare against, for a sub-system or anything else.
%
% ⭑⭑⭑ AND THE RIGHT MEASUREMENT IS AVAILABLE WITHOUT ONE, because of HOW the certificates were
% made. standard_shocks_run.m:55-56 builds every certified path from the FIRST-ORDER DECISION RULE:
%       Y(iv,1) = dr.ghu*u;  for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
% That is a LINEAR impulse response. It is EXACTLY SCALE-INVARIANT BY CONSTRUCTION: double the
% shock, double every response, normalise, and you recover the identical path.
% The twin's battery instead DIFFERENCES TWO NONLINEAR SIMULATIONS (simul_backward_model), of a
% model written in levels and logs, launched from 2026Q1 rather than from a steady state the twin
% DOES NOT HAVE (§1.-80). Those are different solution concepts, and they do not agree even for
% identical equations.
%
% ⇒ SO THE FLOOR IS MEASURABLE ENTIRELY INSIDE THE TWIN: run the SAME shock at a ladder of sizes,
%   rescale each response to a common size, and see how far the certified-size answer sits from the
%   SMALL-SIZE (linear) limit. Production IS that linear limit, by construction. The gap between the
%   twin at certified size and the twin at its own linear limit is a LOWER BOUND on the discrepancy
%   an EXACT equation-for-equation port would still show.
%
% ⚠ LOWER BOUND, not the whole floor. It measures NONLINEARITY. It does NOT measure the
%   LINEARISATION-POINT difference (production expands around a steady state; the twin launches from
%   history) and does not measure PF-vs-backward, since the battery is backward on both arms. Those
%   are named as unmeasured in §6 rather than folded in.
%
% ============================================================================
% §0.1  PRE-REGISTERED PREDICTIONS — written before the run; the verdict gates on all of them
% ============================================================================
%  R1  production's certified paths come from dr.ghx/dr.ghu  => LINEAR, exactly scale-invariant
%  R2  the twin's battery differences two simul_backward_model runs => NONLINEAR
%  R3  the battery ALREADY knows this: it carries a multi-pass normalisation loop and a step-down
%      ladder, and records eps_g landing 4.5 % off at pass 2
%  P1  the twin is NOT scale-invariant: the normalised legs MOVE with the shock size
%  P2  the ladder CONVERGES as the size falls — successive halvings agree ever more closely. This
%      is the validity condition: without it the spread is numerical noise, not curvature
%  P3  ⭑ THE NUMBER THAT DECIDES THE WORKFLOW: the median |ln(certified-size / linear-limit)| across
%      legs is BELOW the certificate band ln(1.07) = 0.0677
%
% ⛔ FALSIFICATION, mandatory and pre-registered:
%    if the MEDIAN leg's floor EXCEEDS ln(1.07), then the certificate band is measuring the SOLUTION
%    CONCEPT rather than the model, an exact port could not pass it, and the workflow's §2
%    acceptance criterion ("IRFs must agree to a measured solver floor") must be RE-SCOPED BEFORE
%    PHASE 2 — that is the clause §2.1 pre-registered, and it is answered here either way.
%
% NOTHING IS CHANGED. No parameter is moved, no model file is written.

assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'solver_floor_probe: CWD must be dd_twin/model');
root = fileparts(pwd); repo = fileparts(root);
report = fullfile(root,'probes','solver_floor_probe_report.txt');
fid = fopen(report,'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin SOLVER FLOOR PROBE — how much of the IRF gap is the SOLUTION CONCEPT, not the model?\n');
frep('workflow WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md §2.1 (P1.5); predictions pre-registered in the script header\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

ANCHOR='81152876c356c591092d579de017fe671ace2b20'; TWINH='6bedf259de8e10aab131498e7b8f3a2168f56c52';
[~,ph]=system(sprintf('cd %s && git hash-object archive/au_pac.mod',repo));
[~,th]=system(sprintf('cd %s && git hash-object dd_twin/model/consumption_joint.mod',repo));
frep('CERTIFIED ANCHOR %s  HOLDS: %s\n', strtrim(ph), string(strcmp(strtrim(ph),ANCHOR)));
frep('TWIN             %s  HOLDS: %s\n\n', strtrim(th), string(strcmp(strtrim(th),TWINH)));
assert(strcmp(strtrim(ph),ANCHOR) && strcmp(strtrim(th),TWINH), 'solver_floor_probe: an anchor MOVED');

% ---------------------------------------------------------------- §1 the reading
srun = fileread(fullfile(repo,'research','comparators/standard_shocks_2026-08-19','standard_shocks_run.m'));
batt = fileread(fullfile(root,'parity','equivalence_battery.m'));
S1 = ~isempty(strfind(srun,'dr.ghu*u')) && ~isempty(strfind(srun,'dr.ghx*Y(sidx,t-1)'));
S2 = ~isempty(strfind(batt,'simul_backward_model'));
S3 = ~isempty(strfind(batt,'nonlinear'));
frep('================================================================================\n§1  THE READING — scans, not narration\n================================================================================\n');
frep('  R1 production''s certified paths are dr.ghu*u then dr.ghx*Y(-1)   : %s\n', string(S1));
frep('     => LINEAR. EXACTLY scale-invariant by construction. standard_shocks_run.m:55-56\n');
frep('  R2 the twin''s battery differences two simul_backward_model runs  : %s\n', string(S2));
frep('     => NONLINEAR, in levels/logs, launched from history not a steady state (§1.-80)\n');
frep('  R3 the battery already records the twin being nonlinear          : %s\n', string(S3));
frep('     (multi-pass normalisation + step-down ladder; eps_g 4.5%% off at pass 2)\n');
scans_ok = S1 && S2 && S3;
frep('  VALIDITY: every scan must pass : %s\n\n', string(scans_ok));

% ---------------------------------------------------------------- setup
T = 200;
[init, innov0, exon, last, bdesc] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
LEGS = shock_legs(rs);
S    = shock_defs('equivalence');
IX   = readtable(fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv','shock_index.csv'),'TextType','string');
SHOCKS = {'eps_i','eps_c','eps_s','eps_g','eps_tot_perm','eps_pibar_au'};
MULT   = [1/16 1/8 1/4 1/2 1 2];             % ladder of shock SIZES, as multiples of certified
LEGNM  = {'gdp_pct','consumption_pct','business_investment_pct','exports_pct','imports_pct', ...
          'unemployment_gap_pp','cpi_inflation_qtr_pp','policy_rate_qtr_pp','real_exchange_rate_pct'};
frep('TWIN BASELINE (READ): T = %d from %s ; res_carry ''%s''/%d ; trend %s\n', T, char(last+1), ...
     bdesc.res_carry, bdesc.res_window, string(bdesc.trend));
frep('SIZE LADDER (multiples of the CERTIFIED shock): %s\n\n', mat2str(MULT));

FL = struct(); ok_any = false;
for si = 1:numel(SHOCKS)
    shn = SHOCKS{si};
    ii = find(strcmp({S.cert},shn) & [S.primary],1);
    sh = S(ii); target = IX.target_size(strcmp(IX.shock,shn));
    C = readtable(fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv',[shn '.csv']));
    C = C(C.regime==0,:); HC = height(C);

    % the certified-size scale, by the battery's own normalisation
    p1 = 1.0; s1 = [];
    while true
        try
            t1 = shock_run_arm(sh, p1, innov0, exon, init, T, last);
            if all(isfinite(t1.AU_YER(rs).data)), s1 = t1; break; end
        catch, end
        p1 = p1/100; assert(p1 >= 1e-8, 'pass-1 probe failed for %s', shn);
    end
    b = shock_base_of(sh.base_kind, s1, sim0, rs, last)/p1;
    scale = target/b; np = 1;
    while true
        s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b  = shock_base_of(sh.base_kind, s1, sim0, rs, last); np = np+1;
        if abs(b-target)/abs(target) < 0.01 || np >= 4, break; end
        scale = scale*target/b;
    end

    % the LADDER: same shock, sizes MULT*scale, each response RESCALED by 1/MULT
    V = nan(numel(MULT), numel(LEGNM));
    for mi = 1:numel(MULT)
        try
            sm = shock_run_arm(sh, MULT(mi)*scale, innov0, exon, init, T, last);
            if ~all(isfinite(sm.AU_YER(rs).data)), continue; end
            for li = 1:numel(LEGNM)
                j = find(strcmp(LEGS(:,1),LEGNM{li}),1);
                x = LEGS{j,3}(sm, sim0) / MULT(mi);         % rescale to certified size
                cv = C.(LEGNM{li}); [~,cq] = max(abs(cv));
                if cq >= 0.95*HC, V(mi,li) = x(end); else, [~,q]=max(abs(x)); V(mi,li)=x(q); end
            end
        catch, end
    end
    FL.(shn) = struct('V',V,'scale',scale);
    ok_any = true;
end

% ---------------------------------------------------------------- §2 the ladder
frep('================================================================================\n');
frep('§2  THE LADDER — each leg RESCALED to certified size. A LINEAR model gives one number per row.\n');
frep('================================================================================\n');
allfloor = []; allconv = [];
for si = 1:numel(SHOCKS)
    shn = SHOCKS{si}; V = FL.(shn).V;
    frep('\n%s  (certified-size scale %+.6g)\n', upper(shn), FL.(shn).scale);
    frep('  %-26s', 'leg'); frep('%11s', string(MULT)); frep('%12s %12s\n','FLOOR |ln|','conv');
    for li = 1:numel(LEGNM)
        v = V(:,li);
        if all(isnan(v)) || abs(v(1)) < 1e-9, continue; end
        lin = v(1);                                   % smallest size = the linear limit
        cert = v(MULT==1);
        fl = abs(log(abs(cert/lin)));
        cv = abs(log(abs(v(2)/v(1))));                % successive-halving agreement at the small end
        frep('  %-26s', LEGNM{li}); frep('%11.5f', v); frep('%12.5f %12.5f\n', fl, cv);
        allfloor(end+1) = fl; allconv(end+1) = cv; %#ok<SAGROW>
    end
end

BAND = log(1.07);
med = median(allfloor); mx = max(allfloor); q90 = quantile(allfloor,0.90);
medconv = median(allconv);
frep('\n================================================================================\n');
frep('§3  THE VERDICT\n================================================================================\n');
frep('  legs measured                                      : %d\n', numel(allfloor));
frep('  P1 the twin is NOT scale-invariant (any floor > 0)  : %s\n', string(mx > 1e-9));
frep('  P2 the ladder CONVERGES at the small end (median successive-halving |ln| = %.6f)\n', medconv);
frep('     validity condition: this must be MUCH smaller than the floor, or the spread is noise\n');
frep('     median floor / median convergence = %.1fx : %s\n', med/max(medconv,1e-12), string(med > 5*medconv));
frep('  ⭑ MEDIAN FLOOR |ln(certified / linear-limit)|      : %.5f\n', med);
frep('    90th percentile                                  : %.5f\n', q90);
frep('    MAX                                              : %.5f\n', mx);
frep('    the certificate band ln(1.07)                    : %.5f\n', BAND);
frep('\n  P3 median floor BELOW the certificate band          : %s\n', string(med < BAND));
if med < BAND
    frep('  ⇒ THE WORKFLOW''S §2 ACCEPTANCE CRITERION SURVIVES. An exact port is not prevented from\n');
    frep('    landing inside the band by the solution concept alone; the residual gap is the MODEL.\n');
    frep('  ⚠ BUT %d of %d legs individually EXCEED the band, so a per-leg floor -- not one number --\n', sum(allfloor>BAND), numel(allfloor));
    frep('    is what a per-leg acceptance test must use. Named, not averaged away.\n');
else
    frep('  ⛔ FALSIFICATION CLAUSE TRIGGERED. The certificate band is measuring the SOLUTION CONCEPT\n');
    frep('    rather than the model: an EXACT equation-for-equation port could not pass it. The\n');
    frep('    workflow''s §2 must be RE-SCOPED BEFORE PHASE 2, as §2.1 pre-registered.\n');
end
frep('\n§4  STATED LIMITS — what this does NOT measure\n');
frep('  1. the LINEARISATION POINT. Production expands around a STEADY STATE; the twin launches\n');
frep('     from 2026Q1 and HAS no steady state (§1.-80). That difference is NOT in this number.\n');
frep('  2. PF vs backward. Both arms here are simul_backward_model, as the battery is. The PF\n');
frep('     solution concept is a THIRD one and is not compared.\n');
frep('  3. this is a LOWER BOUND on the floor, and is reported as one.\n');
frep('  4. the smallest rung is a proxy for the linear limit, not the limit itself; §3''s\n');
frep('     convergence column is what makes that substitution checkable rather than assumed.\n');

verdict_ok = scans_ok && ok_any && (mx > 1e-9) && (med > 5*medconv);
frep('\nSCANS ALL PASS   : %s\n', string(scans_ok));
frep('VALIDITY HOLDS   : %s\n', string(verdict_ok));
if verdict_ok
    frep('\nSOLVER FLOOR PROBE: MEASURED\n');
else
    frep('\nSOLVER FLOOR PROBE: VOID — a validity condition failed; no verdict is drawn\n');
end
fclose(fid);
fprintf('%s\n', fileread(report));
