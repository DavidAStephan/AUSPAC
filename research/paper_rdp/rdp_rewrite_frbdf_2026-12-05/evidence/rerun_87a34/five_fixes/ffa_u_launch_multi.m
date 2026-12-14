function ffa_u_launch_multi()
% ⭐ RERUN_87A34 COPY (2026-12-14; evidence/rerun_87a34/five_fixes/): five_fixes/runs/ffa_u_launch_multi.m re-pointed at joint 87a34d84bad6.
% Changes, marked RERUN_87A34: (1) the hours-per-worker law residual rh uses row HM's law (consumption_joint.mod:3607,
% au_alpha_h_y*AU_YHAT_NM_DEM/au_w_qn_nm in place of au_alpha_h_y*AU_Y_GAP); (2) EXACTNESS GUARD at every launch: the four laws written
% here, evaluated at Q1 of the default simulation (res_ = 0 there), must hold to 1e-9, or the probe ABORTS; (3) labels carry 87a34d84bad6's lines.
% ffa_u_launch_multi -- five-fixes RUN A, second leg: is the first-quarter unemployment jump a property of EVERY launch? For each launch in
% FFA_LAUNCHES (AUSPAC_LAUNCH, the forecast-evaluation route of auspac_baseline.m:137-144), the R0 no-shock baseline's AU_U at the launch
% and at Q1, the launch-quarter residuals of the four labour-market equations, and Q1 with those four residuals held at their launch values.
% READ-ONLY; runs in the Tier D workspace with the joint asserted byte-identical to the record. Token: FFA MULTI: DONE.
global M_ options_ oo_ %#ok<GVMIS,NUSED>
ws = getenv('FFA_WS'); if isempty(ws), ws = fullfile(getenv('HOME'), 'AUSPAC_devws'); end
root = fullfile(ws, 'auspac'); out = getenv('FFA_OUT'); live = getenv('FFA_LIVE_JOINT');
assert(strcmp(fileread(live), fileread(fullfile(root, 'model', 'consumption_joint.mod'))), 'the workspace joint is not the record');
fp = fopen(out, 'w'); c0 = onCleanup(@() fclose(fp));
say = @(varargin) fprintf_both(fp, varargin{:});
try
    addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
    addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    P = @(n) M_.params(strcmp(M_.param_names, n)); v = @(s, n, d) s.(n)(d).data; T = 40;
    LA = strsplit(getenv('FFA_LAUNCHES'), ',');
    say('# FFA multi-launch: R0 no-shock baseline, AU_U at the launch and Q1; launch residuals; Q1 with the four labour residuals held\n');
    say('%-8s %8s %8s %8s %9s | %8s %9s %9s %9s | %8s %8s\n', 'launch', 'U launch', 'U Q1', 'dU Q1', 'dU 4held', 'resUGAP', 'resHGAP', 'resLFP', 'resHOURS', 'U Q4', 'U Q4held');
    for k = 1:numel(LA)
        setenv('AUSPAC_LAUNCH', strtrim(LA{k})); setenv('AUSPAC_REBASE_NTGT_DECAY', '');
        [init, innov0, ~, last] = auspac_baseline(T); sim0 = auspac_simul_bw(init, T, innov0);
        setenv('AUSPAC_REBASE_NTGT_DECAY', '0'); initN = auspac_baseline(T); setenv('AUSPAC_REBASE_NTGT_DECAY', '');
        L = last; Q1 = last + 1;
        ru = v(init,'AU_U_GAP',L) - Gfun(v(init,'AU_UBAR_EFF',L), v(init,'AU_N_LEVEL',L), v(init,'AU_LFP_GAP',L), P('au_phi_lfp'));
        HG = @(s, d) v(s,'AU_H_GAP',d) - P('au_rho_h')*v(s,'AU_H_GAP',d-1) - P('au_alpha_h_y')*v(s,'AU_YHAT_NM_DEM',d)/P('au_w_qn_nm') + P('au_lambda_h')*(v(s,'AU_H_GAP',d-1) - v(s,'AU_H_STAR_GAP',d-1));   % RERUN_87A34: row HM's law, consumption_joint.mod:3607
        rh = HG(init, L);
        UG = @(s, d) v(s,'AU_U_GAP',d) - Gfun(v(s,'AU_UBAR_EFF',d), v(s,'AU_N_LEVEL',d), v(s,'AU_LFP_GAP',d), P('au_phi_lfp'));
        LG = @(s, d) v(s,'AU_LFP_GAP',d) - P('au_rho_lfp')*v(s,'AU_LFP_GAP',d-1) - P('au_alpha_lfp_u')*v(s,'AU_U_GAP',d-1)/100;
        [~, ~, rq1] = hours_terms(sim0, Q1, P);
        gq = [UG(sim0, Q1), HG(sim0, Q1), LG(sim0, Q1), rq1];   % RERUN_87A34 exactness guard: every law holds at Q1 where res_ = 0
        assert(all(abs(gq) < 1e-9), 'RERUN_87A34 GUARD (%s): Q1 residuals of the u-gap identity, H_GAP law, LFP law, hours host = %s, not 0 -- a law written here is not the model''s', char(L), mat2str(gq, 3));
        rl = v(init,'AU_LFP_GAP',L) - P('au_rho_lfp')*v(init,'AU_LFP_GAP',L-1) - P('au_alpha_lfp_u')*v(init,'AU_U_GAP',L-1)/100;
        [~, ~, rhrs] = hours_terms(initN, L, P);
        inn = innov0; nmr = {'res_AU_U_GAP','res_AU_H_GAP','res_AU_LFP_GAP','res_AU_L_MKT'}; val = [ru rh rl rhrs];
        for j = 1:4, x = inn{nmr{j}}.data; x(:) = x(:) + val(j); inn{nmr{j}} = dseries(x, inn.dates(1), nmr{j}); end
        s4 = auspac_simul_bw(init, T, inn);
        u0 = v(sim0,'AU_U',L);
        say('%-8s %8.4f %8.4f %+8.4f %+9.4f | %+8.4f %+9.5f %+9.5f %+9.5f | %8.4f %8.4f\n', char(L), u0, v(sim0,'AU_U',Q1), v(sim0,'AU_U',Q1)-u0, v(s4,'AU_U',Q1)-u0, ru, rh, rl, rhrs, v(sim0,'AU_U',Q1+3), v(s4,'AU_U',Q1+3));
    end
    setenv('AUSPAC_LAUNCH', '');
    say('FFA MULTI: DONE\n');
catch e
    say('FFA MULTI: ABORTED -- %s\n', e.message); for k = 1:numel(e.stack), say('  at %s:%d\n', e.stack(k).name, e.stack(k).line); end
end
end

function g = Gfun(ub, nl, lf, phi)
% consumption_joint.mod:3517 without its residual (RERUN_87A34: 87a34d84bad6's line)
g = 100*(1 - ub/100)*(1 - exp(nl - phi*lf));
end

function [h, s, r] = hours_terms(S, d, P)
% every term of consumption_joint.mod:2944 (RERUN_87A34: 87a34d84bad6's line) at quarter d, from the dseries S; s = their sum excluding the residual, r = the residual
lm = @(dd) log(S.AU_L_MKT(dd).data);
dl = @(dd) lm(dd) - lm(dd-1);
h.EC  = P('au_ecm_pac_l')*(S.AU_L_TARGET(d-1).data - lm(d-1));
h.MOM = P('au_l_pac_L1')*dl(d-1);
h.L2  = P('au_l_pac_L2')*dl(d-2);
h.L3  = P('au_l_pac_L3')*dl(d-3);
h.PEO = S.pe_l_o(d).data;
h.GN  = P('pac_l_component1_pac_growth_neutrality_correction')*(S.AU_L_O(d-1).data - S.AU_L_O(d-2).data);
h.PEH = P('au_l_hat_w')*S.pe_l_hat(d).data;
h.YG  = P('au_l_ygap_sr')*S.AU_YHAT_NM_DEM(d).data;
h.DY  = P('au_l_dy')*(S.AU_YHAT_NM_DEM(d).data - S.AU_YHAT_NM_DEM(d-1).data);
s = h.EC + h.MOM + h.L2 + h.L3 + h.PEO + h.GN + h.PEH + h.YG + h.DY;
r = dl(d) - s;
h.RES = r;
s = s + r;   % the full right-hand side = dlog L_MKT
end

function fprintf_both(fp, varargin)
fprintf(varargin{:}); fprintf(fp, varargin{:});
end
