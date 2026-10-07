% p1113_twin -- ROW 11.13 (register §1.-417), AUSPAC SIDE, run INSIDE the scratch clone built by
% scratch_build_1113.sh (row 8.3 applied, model hash a5631bc1aade = L74A). MEASUREMENT ONLY.
%   Q1 the AU_S_GAP leg decomposition on eps_i / eps_s, the rlong leg split into its four halves,
%      cumulated through au_s_rho (the M4 recursion cum(q) = rho*cum(q-1) + f(q))
%   Q2 amplification: the same arm with au_s_rlong = 2 (ported) and = 0 (counterfactual), SAME impulse
%   Q3 pass-through: sum AU_PI_C Q1..8 / mean RER Q1..8 on eps_s, both settings
%   Q4 the launch-quarter history wedge AU_PI_C(last) - au_pi_ss
% Normalisation = class_table_probe.m:165-195 (two-pass on shock_index.csv's target), computed ONCE
% at the ported value and reused for the counterfactual (the base is a Q1 object the lagged leg
% cannot move -- asserted, not assumed: the counterfactual's base is printed beside it).
% USAGE: SCR=<scratch>; matlab -batch "SCR='<scratch>'; run('<this file>')"
assert(exist('SCR','var') == 1, 'set SCR to the scratch root first');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(SCR, 'auspac');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
addpath(fullfile(root,'model')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model'));
global M_ options_ oo_ %#ok<GVMIS>
here = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(here, 'p1113_twin_report.txt'), 'w');
rep = @(varargin) fprintf(fid, varargin{:});
rep('ROW 11.13 AUSPAC PROBE (scratch %s)\nrun stamp %s\n', SCR, char(datetime('now')));
[~, h] = system(sprintf('git hash-object %s', fullfile(root,'model','consumption_joint.mod')));
rep('scratch consumption_joint.mod hash %s (L74A = a5631bc1aade)\n\n', strtrim(h));

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
T = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs0 = (lastB+1):(lastB+T);
pn = cellstr(M_.param_names);
P = @(nm) M_.params(strcmp(pn, nm));
assert(any(strcmp(pn, 'au_s_rlong')), 'au_s_rlong is not in the scratch model -- wrong scratch');
rho = P('au_s_rho'); suip = P('au_s_uip'); stot = P('au_s_tot'); spi = P('au_s_pi'); pss = P('au_pi_ss');
r_port = P('au_s_rlong');
rep('au_s_rho %.10f | au_s_uip %.10f | au_s_tot %.10f | au_s_pi %.10f | au_s_rlong %.10f | au_pi_ss %.10f\n', ...
    rho, suip, stot, spi, r_port, pss);
wedge = initB.AU_PI_C(lastB).data - pss;
rep('Q4 launch wedge AU_PI_C(%s) - au_pi_ss = %+.6f %%/q -> x au_s_rlong/(1-rho) = %+.4f %% on AU_S_GAP (BACKWARD steady offset)\n\n', ...
    char(lastB), wedge, r_port*wedge/(1-rho));

ARMS = shock_defs('class');
IX = readtable(fullfile(SCR,'research','comparators/standard_shocks_2026-08-19','csv','shock_index.csv'), 'TextType','string');
lagd = @(x) [0; x(1:end-1)];
for arm = {'eps_i', 'eps_s'}
    sh = ARMS(find(strcmp({ARMS.cert}, arm{1}) & [ARMS.primary], 1));
    target = IX.target_size(strcmp(IX.shock, sh.cert));
    set_param_value('au_s_rlong', r_port);
    sim0 = simul_backward_model(initB, T, innov0B);
    [s1, ~] = shock_run_arm(sh, 1.0, innov0B, exonB, initB, T, lastB);
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs0, lastB);
    scale = target / b1;
    for it = 1:3
        [s1, ~] = shock_run_arm(sh, scale, innov0B, exonB, initB, T, lastB);
        b2 = shock_base_of(sh.base_kind, s1, sim0, rs0, lastB);
        scale = scale * target / b2;
    end
    rep('=== %s  target %.4f  scale %.8g  (base at the ported value %.6f) ===\n', sh.cert, target, scale, b2);
    R = struct();
    for v = [r_port, 0]
        set_param_value('au_s_rlong', v);
        sim0 = simul_backward_model(initB, T, innov0B);
        [s1, ~] = shock_run_arm(sh, scale, innov0B, exonB, initB, T, lastB);
        bb = shock_base_of(sh.base_kind, s1, sim0, rs0, lastB);
        d = @(nm) s1.(nm)(rs0).data - sim0.(nm)(rs0).data;
        S = d('AU_S_GAP'); RER = S + d('AU_S_BAR');
        f.uip   = -suip*100*d('AU_PV_I_UIP');
        f.tot   = -stot*(d('AU_PCOM_L') - d('AU_PCOM_BAR'));
        f.pi    =  spi*(d('AU_PI_GAP') - d('AU_PI_US_GAP'));
        f.r_pv  = -v*lagd(d('AU_PV_I'));
        f.r_tp  = -v*lagd(d('AU_TP_GAP'));
        f.r_pic = +v*lagd(d('AU_PI_C'));
        f.r_us  = +v*(lagd(d('AU_IBAR_US')) + lagd(d('AU_USTP_GAP')) - lagd(d('AU_PI_US')));
        fn = fieldnames(f); flows = zeros(T,1);
        for k = 1:numel(fn), flows = flows + f.(fn{k}); end
        shockflow = S - rho*lagd(S) - flows;           % whatever the listed legs do not explain
        cum = struct();
        for k = 1:numel(fn)
            c = zeros(T,1); x = f.(fn{k});
            for q = 1:T, if q == 1, c(q) = x(q); else, c(q) = rho*c(q-1) + x(q); end, end
            cum.(fn{k}) = c;
        end
        cs = zeros(T,1); for q = 1:T, if q == 1, cs(q) = shockflow(q); else, cs(q) = rho*cs(q-1) + shockflow(q); end, end
        tot_cum = cs; for k = 1:numel(fn), tot_cum = tot_cum + cum.(fn{k}); end
        idres = max(abs(tot_cum - S));
        % self-test: drop the rlong halves from the cumulated sum -> breaks by exactly their sum
        rl = cum.r_pv + cum.r_tp + cum.r_pic + cum.r_us;
        [tr, tq] = min(RER(1:60));
        selft = abs((tot_cum(tq) - rl(tq)) - S(tq) + rl(tq));
        rep('  au_s_rlong = %.2f : base %.6f | RER trough %+.6f @Q%d | identity max|cum-S| %.2e | self-test %.2e\n', v, bb, tr, tq, idres, selft);
        if strcmp(sh.cert, 'eps_i')
            rep('     shock flow max|.| Q1..T = %.3e (eps_i does not shock AU_S_GAP: must be ~0 -> the identity is NOT a tautology)\n', max(abs(shockflow)));
        else
            rep('     shock flow Q1..Q4 = %+.4f %+.4f %+.4f %+.4f (the res_AU_S_GAP impulse and its decay)\n', shockflow(1:4));
        end
        rep('     cumulated legs @Q%d (%% of AU_S_GAP %+.6f):\n', tq, S(tq));
        for k = 1:numel(fn)
            rep('       %-6s %+.6f  (%+6.1f %%)\n', fn{k}, cum.(fn{k})(tq), 100*cum.(fn{k})(tq)/S(tq));
        end
        rep('       %-6s %+.6f  (%+6.1f %%)\n', 'shock', cs(tq), 100*cs(tq)/S(tq));
        if v ~= 0
            rep('     rlong leg @Q%d %+.6f, of which AU_PV_I %+.1f %% | AU_TP_GAP %+.1f %% | -(AU_PI_C) %+.1f %% | US %+.1f %%\n', tq, rl(tq), ...
                100*cum.r_pv(tq)/rl(tq), 100*cum.r_tp(tq)/rl(tq), 100*cum.r_pic(tq)/rl(tq), 100*cum.r_us(tq)/rl(tq));
        end
        pic = d('AU_PI_C');
        rep('     AU_PI_C Q1/Q2/Q4/Q8/Q12 = %+.5f %+.5f %+.5f %+.5f %+.5f ; AU_PV_I Q1/Q4/Q8 = %+.5f %+.5f %+.5f\n', pic([1 2 4 8 12]), subsref(d('AU_PV_I'), substruct('()', {[1 4 8]})));
        rep('     RER path Q1/Q2/Q4/Q6/Q8/Q12/Q16/Q20 = %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f\n', RER([1 2 4 6 8 12 16 20]));
        rep('     Q3 pass-through sum(AU_PI_C Q1..8)/mean(RER Q1..8) = %+.5f  [%%/q-cum per %% RER]\n', sum(pic(1:8))/mean(RER(1:8)));
        R.(sprintf('v%d', round(10*v))) = struct('tr', tr, 'tq', tq, 'RER', RER);
    end
    rep('  Q2 AMPLIFICATION trough(ported)/trough(zeroed) = %.4f\n\n', R.v20.tr / R.v0.tr);
end
set_param_value('au_s_rlong', r_port);
fclose(fid);
fprintf('p1113_twin: DONE\n');
