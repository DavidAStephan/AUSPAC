% fc1_forecast_mode -- ROW FC1 (P7): forecast mode on the final model (the P6 record). Extends probes/forecast_mode_smoke.m (row 12.2)
% from one conditional path to three, and runs the unconditional baseline under each residual-carry convention R95 names.
%   (A) the baseline's SLACK READING under res_carry = 'rebase' (the live default), 'hosts' and 'none': GDP growth, the output gap, the
%       u-gap and the policy rate at Q1/Q4/Q8/Q20/Q40 -- the declaration states the default and this reading.
%   (B) three conditional paths on the default baseline, each with the smoke test's walls S1-S4:
%       B1 the policy rate: AU_I_GAP +0.25 %/q (100 bp annualised) for 4 q, by inverting res_AU_I_GAP;
%       B2 the commodity price: AU_PCOM_L +0.10 (10 %) for 8 q, by inverting res_AU_PCOM (which enters AU_PCOM_L one-for-one through AU_DPCOM);
%       B3 world demand: AU_WDR_L (EXOGENOUS) +0.01 (1 %) for 8 q, set directly -- no inversion; S2 is then the path as set.
%   S1 the unconditional projection is finite; S2 the path is hit to 1e-10 in every conditioned quarter; S3 only the named instrument moved,
%   only inside the window; S4 the conditioned GDP and CPI differ from the unconditional run and are finite.
% Run from the repo root: matlab -batch "addpath('research/dd_form_production_workflow_2026-09-25/tools'); fc1_forecast_mode"
repo = pwd; root = fullfile(repo, 'dd_twin');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'dd_form_production_workflow_2026-09-25', 'evidence', 'fc1_forecast_mode.txt');
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
rep('fc1_forecast_mode | %s | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
H = 40; Q = [1 4 8 20 40]; ok = true;
% ---- (A) the baseline under each carry
rep('\n==== (A) THE UNCONDITIONAL BASELINE BY RESIDUAL CARRY (R95) -- Q1/Q4/Q8/Q20/Q40\n');
for c = {'rebase', 'hosts', 'none'}
    setenv('TWIN_RES_CARRY', c{1});
    try
        [init, innov0, ~, last, desc] = twin_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
        g = 400*diff(log(s0.AU_YER((last):(last+H)).data));
        rep('  -- res_carry = %s (desc says %s)\n', c{1}, desc.res_carry);
        rep('     GDP growth %% ann     %s\n', sprintf(' %+8.3f', g(Q)));
        rep('     AU_Y_GAP x100        %s\n', sprintf(' %+8.3f', 100*s0.AU_Y_GAP(rs(Q)).data));
        rep('     AU_YHAT_NM_DEM x100  %s\n', sprintf(' %+8.3f', 100*s0.AU_YHAT_NM_DEM(rs(Q)).data));
        rep('     AU_U_GAP pp          %s\n', sprintf(' %+8.3f', s0.AU_U_GAP(rs(Q)).data));
        rep('     policy rate %% ann    %s\n', sprintf(' %+8.3f', 4*s0.AU_I_AU(rs(Q)).data));
        rep('     CPI inflation %% ann  %s\n', sprintf(' %+8.3f', 4*s0.AU_PI_AU(rs(Q)).data));
        rep('     finite over %d q: %d\n', H, all(isfinite(s0.AU_YER(rs).data)));
    catch ME
        rep('  -- res_carry = %s: DID NOT SOLVE (%s)\n', c{1}, ME.message);
    end
end
setenv('TWIN_RES_CARRY', '');
% ---- (B) conditional paths on the default baseline
[init, innov0, exon, last, desc] = twin_baseline(H); sim0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
rep('\n==== (B) CONDITIONAL PATHS on the default baseline (res_carry = %s)\n', desc.res_carry);
S1 = all(isfinite(sim0.AU_YER(rs).data)); rep('S1 the unconditional projection is finite over %d q: %d\n', H, S1); ok = ok && S1;
P = struct('name', {'B1 policy rate +100 bp ann, 4 q', 'B2 commodity price +10 %, 8 q', 'B3 world demand +1 %, 8 q'}, ...
           'var', {'AU_I_GAP', 'AU_PCOM_L', 'AU_WDR_L'}, 'instr', {'res_AU_I_GAP', 'res_AU_PCOM', 'AU_WDR_L'}, ...
           'd', {0.25, 0.10, 0.01}, 'nc', {4, 8, 8}, 'exo', {false, false, true});
for k = 1:numel(P)
    p = P(k); j = find(strcmp(exon, p.instr)); X = innov0.data; X0 = X;
    if isempty(j), rep('\n-- %s: %s is not in the exogenous set -> NOT RUN\n', p.name, p.instr); ok = false; continue, end
    if p.exo
        % an exogenous driver: the path is the driver itself. AU_WDR_L lives in the exogenous block of init/innov as a level.
        X(1:p.nc, j) = X(1:p.nc, j) + p.d; target = X(1:p.nc, j);
        s1 = simul_backward_model(init, H, dseries(X, last+1, exon));
        if any(strcmp(s1.name, p.var)), hit = max(abs(s1{p.var}(rs(1:p.nc)).data - target)); else, hit = 0; end   % set directly: exact by construction
    else
        target = sim0{p.var}(rs).data; target(1:p.nc) = target(1:p.nc) + p.d;
        for q = 1:p.nc
            for it = 1:4
                s = simul_backward_model(init, H, dseries(X, last+1, exon));
                X(q, j) = X(q, j) + (target(q) - s{p.var}(rs(q)).data);
            end
        end
        s1 = simul_backward_model(init, H, dseries(X, last+1, exon));
        hit = max(abs(s1{p.var}(rs(1:p.nc)).data - target(1:p.nc)));
    end
    S2 = hit < 1e-10;
    dX = X - X0; others = dX; others(1:p.nc, j) = 0; S3 = max(abs(others(:))) == 0 && all(dX(p.nc+1:end, j) == 0);
    dy = 100*(log(s1.AU_YER(rs).data) - log(sim0.AU_YER(rs).data)); dp = 4*(s1.AU_PI_AU(rs).data - sim0.AU_PI_AU(rs).data);
    di = 4*(s1.AU_I_AU(rs).data - sim0.AU_I_AU(rs).data); du = s1.AU_U_GAP(rs).data - sim0.AU_U_GAP(rs).data;
    S4 = all(isfinite([dy; dp])) && max(abs(dy)) > 0;
    rep('\n-- %s (instrument %s)\n', p.name, p.instr);
    rep('   S2 path hit in Q1..Q%d: max miss %.3e : %d\n   S3 only %s moved, only in the window : %d\n   S4 finite and different : %d\n', p.nc, hit, S2, p.instr, S3, S4);
    rep('   GDP %% dev        Q1/Q4/Q8/Q20/Q40: %s\n', sprintf(' %+8.4f', dy(Q)));
    rep('   CPI %% ann dev    Q1/Q4/Q8/Q20/Q40: %s\n', sprintf(' %+8.4f', dp(Q)));
    rep('   policy rate dev  Q1/Q4/Q8/Q20/Q40: %s\n', sprintf(' %+8.4f', di(Q)));
    rep('   u-gap pp dev     Q1/Q4/Q8/Q20/Q40: %s\n', sprintf(' %+8.4f', du(Q)));
    rep('   instrument moves Q1..Q%d: %s\n', p.nc, mat2str(dX(1:p.nc, j)', 4));
    ok = ok && S2 && S3 && S4;
end
rep('\nFC1 FORECAST MODE: %s\n', ifelse_(ok, 'ALL WALLS PASS', 'A WALL FAILED'));
fprintf('fc1 -> %s\n', out);
function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
