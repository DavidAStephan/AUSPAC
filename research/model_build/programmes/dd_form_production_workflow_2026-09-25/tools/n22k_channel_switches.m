% n22k_channel_switches -- ROW N2.2k (register 1.-590), a copy of n22a_channel_switches.m re-aimed at the 21 STANDING D0 rows'
% own arms and objects, on the model of record. ROW N2.2a's original header follows:
% n22a_channel_switches -- ROW N2.2a: ATTRIBUTE the slow forward-regime mode (workflow §3 Phase N2).
%
% ⛔ IT MEASURES AND FIXES NOTHING. No .mod edit, no recompile, no model change: all four candidate channels
% are PURE PARAMETER SWITCHES set post-compile on M_.params, the AUSPAC_G_TYPED idiom lr_probe already uses.
% The switched value is restored after each arm set.
%
% ⚖ THE FOUR CANDIDATES, named by the workflow, each located and each a single parameter:
%   (1) user cost -> the investment target   sigma_nm_w    = -0.2169  -> 0   (AU_IB_NM_TARGET, :2161)
%   (2) capital in potential                 au_ces_alpha  =  0.35    -> 0   (AU_QN_NM_L's CES, :2797;
%                                                alpha=0 makes log(1-alpha+alpha*exp(.)) = log(1) = 0, so the
%                                                AU_KB_NM -> potential edge is cut exactly)
%   (3) the Taylor rule's u-gap leg           au_taylor_u_r = -0.0273 -> 0   (AU_I_GAP, :2044)
%   (4) Okun                                  au_phi_lfp    =  0.5    -> 0   (AU_U_GAP, :2779)
%
% ⚠ EACH SWITCH GETS ITS OWN NO-SHOCK REFERENCE, re-solved after the parameter moves. A switch shifts the
% baseline (alpha=0 moves potential's LEVEL), so measuring an arm against the UNSWITCHED baseline would report
% the level shift as a shock response. Deviations are always arm-minus-its-own-baseline.
%
% ⚠ THE RATIO, AND A NAMING AMBIGUITY RESOLVED BY THE WORKFLOW'S OWN PARENTHETICAL. N2.2b's acceptance reads
% "Q100/Q200 ratio <= 0.5 (half-life <= 100 q)". Read literally, |x(100)|/|x(200)| <= 0.5 would demand the path
% GROW. The parenthetical fixes the meaning: the object must at least HALVE between Q100 and Q200. So
%     DECAY RATIO := |x(200)| / |x(100)|,  target <= 0.5,
% which is also the orientation §1.-462 used when it measured Q400/Q200 = 0.86-0.87 on eps_s.
%
% CWD CONTRACT: CWD = auspac/model, as lr_probe. Judge by the report's last line.
% ⚠ CALL IT BY NAME, NOT VIA run(). MATLAB's run() TEMPORARILY CHANGES THE CURRENT FOLDER to the script's own
% directory when the script is not on the path, so `cd(model); run('../probes/n22a_channel_switches.m')` lands in
% probes/ and the assert below fires. That is why lr_probe.m's header says "called BY NAME with parity/ and probes/
% on the path", and why run_lr_probe.m does `cd(model); lr_probe;` rather than run(). Measured here, twice:
%   matlab -batch "addpath(<dynare>); dynare_config; r='<repo>/auspac'; addpath(r); addpath([r '/parity']); ...
%                  addpath([r '/probes']); cd([r '/model']); n22a_channel_switches"
% ✅ The assert is what caught it. A probe that silently ran from the wrong folder would have written its Dynare
% artefacts beside the wrong .mod.

assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'n22k: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
rep = fullfile(repo,'research','model_build/programmes/dd_form_production_workflow_2026-09-25','evidence','n22k_channel_switch_report.txt');
global M_ options_ %#ok<NUSED>
T = 200; H = T/2;
fid = fopen(rep,'w'); frep = @(varargin) fprintf(fid, varargin{:});
[~,sha] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
frep('ROW N2.2k -- THE 21 STANDING D0 ROWS'' SLOW MODE, RE-ATTRIBUTED BY CHANNEL SWITCH (MCE). MEASURES; FIXES NOTHING.\n');
frep('stamp %s | consumption_joint.mod %s | T=%d, reads at Q%d and Q%d\n', ...
     char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha(1:min(12,end))), T, H, T);
frep('DECAY RATIO = |x(%d)| / |x(%d)|; N2.2b wants <= 0.5 (half-life <= %d q). Lower = faster.\n\n', T, H, H);

dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
CLS = shock_defs('class');
ctab = fileread(fullfile(root,'probes','class_table_report.txt'));
pintxt = fileread(fullfile(repo,'dynare','pins','CURRENT_IRF_PINS.txt'));
ttp = regexp(pintxt,'100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1','tokens','once');

SW = {'BASE',            '',              NaN; ...
      'no user cost',    'sigma_nm_w',    0;   ...
      'K out of potential','au_ces_alpha', 0;  ...
      'no Taylor u-gap', 'au_taylor_u_r', 0;   ...
      'no Okun lfp',     'au_phi_lfp',    0;   ...
      'no FEER leg',     'au_s_nfa',      0};
ARMS = {'eps_pibar_au','eps_i','eps_g'};
% ⭐ PASS 2 (2026-09-19): THE WAGE OBJECTS ADDED. Pass 1's list had none, and the BASELINE had already shown the one
% GROWING wall object above the LR3 floor is the REAL WAGE on eps_c in MCE (-0.056 -> -0.079, ratio 1.40). The probe
% was written before that measurement and I did not update it, so pass 1 could not answer its own sharpest question.
V = {'AU_K','AU_KB_NM','AU_HH_COR','AU_M','AU_NFA_GDP','AU_Y_GAP','AU_YHAT_NM_DEM','AU_U_GAP','AU_S_GAP','AU_RKB_GAP', ...
     'AU_RW_L','AU_W','AU_PQ_NM','AU_G','AU_IG','AU_YER','AU_Q_NMK_L','AU_YSTAR_L','AU_X','AU_IB','AU_I_GAP'};
LOGV = {'AU_K','AU_KB_NM','AU_HH_COR','AU_M','AU_W','AU_PQ_NM','AU_G','AU_IG','AU_YER','AU_X','AU_IB'};
% ROW N2.2k: AU_Q_NMK_L and AU_YSTAR_L are log levels (fraction) -> *100 like AU_RW_L   % LEVELS -> 100*dlog
PCTV = {'AU_RW_L','AU_Q_NMK_L','AU_YSTAR_L'};   % ⚠ FRACTION-class LOG LEVEL -> % needs *100, exactly as lr_probe's own lr_obj treats it.
                      % AU_W / AU_PQ_NM are true levels and take dlog; mixing the two is the 100x seam.

S0 = pf_exhibit_setup(T/2);
orig = containers.Map();
for s = 1:size(SW,1)
    nm = SW{s,1}; pn = SW{s,2}; pv = SW{s,3};
    if ~isempty(pn)
        ip = find(strcmp(M_.param_names, pn), 1);
        assert(~isempty(ip), 'n22a: %s is not a compiled parameter', pn);
        if ~isKey(orig, pn), orig(pn) = M_.params(ip); end
        M_.params(ip) = pv;
        frep('=== SWITCH %-20s : %s %.6g -> %.6g\n', nm, pn, orig(pn), pv);
    else
        frep('=== %-27s : every parameter at its compiled value\n', nm);
    end
    b0 = S0.fullb; b0.guess = S0.oo2T0.endo_simul;
    [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
    if ~(d0.ok && d0.relres < 1e-10)
        frep('  ⛔ no-shock reference did not converge (ok %d relres %.2e) -- SWITCH NOT MEASURED\n\n', d0.ok, d0.relres);
        if ~isempty(pn), M_.params(find(strcmp(M_.param_names,pn),1)) = orig(pn); end
        continue
    end
    P0 = paths_of(oo0, V, S0.a.mlP, T);
    % ⚠⚠ THE TERMINAL IS HELD AT THE BASE MODEL'S FIXED POINT ACROSS ALL SWITCHES (pf_exhibit_setup is run ONCE).
    % For a GAP-equation coefficient (sigma_nm_w, au_taylor_u_r, au_phi_lfp) that is harmless: gaps are zero in steady
    % state, so the terminal does not move. For au_ces_alpha it is NOT harmless -- alpha=0 shifts POTENTIAL OUTPUT's
    % LEVEL, so the pinned terminal stops being that model's own steady state and the path bends toward a terminal
    % it does not own. A converged relres does NOT detect this: the solve satisfies the equations WITH that terminal.
    % ⭐ SO MEASURE IT DIRECTLY: on a SWITCHED model whose terminal is inconsistent, the NO-SHOCK path itself drifts.
    % A flat no-shock path is the licence to read that switch's ratios; a drifting one marks them UNRELIABLE.
    % ⚠ PASS 1's DETECTOR WAS DEFECTIVE AND IS CORRECTED HERE. It measured LEVEL drift on AU_K/AU_M, which is BGP
    % GROWTH (au_g_y 0.5526 %%/q x 100 q = 55.3 %%), so it printed ~56 %% on EVERY switch INCLUDING BASE -- a guard
    % that fires on the control measures nothing. GAP objects are flat at zero on a no-shock path BY CONSTRUCTION,
    % so they are the objects that actually reveal a terminal the switched model does not own.
    dr = 0;
    for v = {'AU_Y_GAP','AU_U_GAP','AU_YHAT_NM_DEM'}
        if isfield(P0, v{1}), dr = max(dr, abs(P0.(v{1})(T) - P0.(v{1})(H))); end
    end
    frep('  no-shock reference: relres %.2e | NO-SHOCK DRIFT |Q%d-Q%d| = %.4f %% %s\n', d0.relres, T, H, dr, ...
         ternary(dr > 0.05, '<- ⛔ TERMINAL INCONSISTENT FOR THIS SWITCH: ratios below are UNRELIABLE', '<- flat, ratios readable'));
    for k = 1:numel(ARMS)
        ix = find(strcmp({CLS.cert},ARMS{k}) & strcmp({CLS.arm},''),1); sh = CLS(ix);
        if strcmp(ARMS{k},'eps_tp'), sz = str2double(ttp{1});
        else
            t = regexp(ctab, ['^ARM ' ARMS{k} '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'],'tokens','once','lineanchors');
            sz = str2double(t{1});
        end
        a = S0.a; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = sz; a.shape = [1; zeros(T-1,1)];
        b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
        [oo1, d1] = pf_solve_auspac(T, a, b1);
        if ~(d1.ok && d1.relres < 1e-10)
            frep('  N22ROW | %-20s | %-7s | REFUSED (ok %d relres %.2e)\n', nm, ARMS{k}, d1.ok, d1.relres); continue
        end
        P1 = paths_of(oo1, V, S0.a.mlP, T);
        for v = 1:numel(V)
            nmv = V{v};
            if ~isfield(P1,nmv) || ~isfield(P0,nmv), continue, end
            if any(strcmp(nmv, LOGV)),     dx = 100*(log(P1.(nmv)) - log(P0.(nmv)));
            elseif any(strcmp(nmv, PCTV)), dx = 100*(P1.(nmv) - P0.(nmv));
            else,                          dx = P1.(nmv) - P0.(nmv); end
            r = abs(dx(T)) / max(abs(dx(H)), 1e-12);
            frep('  N22ROW | %-20s | %-7s | %-16s | Q%d %+11.6f | Q160 %+11.6f | Q%d %+11.6f | ratio %8.4f\n', ...
                 nm, ARMS{k}, nmv, H, dx(H), dx(160), T, dx(T), r);
        end
        % ⭐ real_wage = 100*dlog(AU_W) - 100*dlog(AU_PQ_NM), lr_probe's own composite and an LR3 WALL object.
        if isfield(P1,'AU_W') && isfield(P0,'AU_W') && isfield(P1,'AU_PQ_NM') && isfield(P0,'AU_PQ_NM')
            dxw = 100*(log(P1.AU_W) - log(P0.AU_W)) - 100*(log(P1.AU_PQ_NM) - log(P0.AU_PQ_NM));
            frep('  N22ROW | %-20s | %-7s | %-16s | Q%d %+11.6f | Q%d %+11.6f | ratio %8.4f\n', ...
                 nm, ARMS{k}, 'real_wage', H, dxw(H), T, dxw(T), abs(dxw(T))/max(abs(dxw(H)),1e-12));
        end
    end
    frep('\n');
    if ~isempty(pn), M_.params(find(strcmp(M_.param_names,pn),1)) = orig(pn); end
end
frep('N2.2k CHANNEL SWITCH PROBE: DONE (%d switches x %d arms)\n', size(SW,1), numel(ARMS));
fclose(fid);
fprintf('n22k: done -> %s\n', rep);

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end

function P = paths_of(oo, V, mlP, T)
global M_
P = struct();
for i = 1:numel(V)
    ix = find(strcmp(M_.endo_names, V{i}), 1);
    if ~isempty(ix), P.(V{i}) = oo.endo_simul(ix, mlP+(1:T)).'; end
end
end
