% ig50_diag -- ROW IG5-0 Tier 0, DIAGNOSIS ONLY. The model of record's R0 NO-SHOCK path (T = 200, the recorded calibration): what drives the
% launch rise in the u-gap (§1.-550 F2: +0.98 pp @Q5)? Three solves, parameters switched after compile (nothing re-calibrated, so terminals move):
%   base   the record
%   nolive au_nlive = 0 (both live legs of the employment target off)
%   norw   au_n_rw  = 0 (the CES real-wage leg off)
%   (the output-gap leg alone is the difference between nolive and norw)
% CWD = dd_twin/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ig50_diag: CWD must be dd_twin/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig50_diag.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 200; ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
[initB, innov0B, ~, lastB] = twin_baseline(T); rs = (lastB+1):(lastB+T);
fprintf(fid, 'ig50_diag | %s | consumption_joint.mod (model of record) | R0 | T=%d | au_nlive %g au_n_mkt_w %.4f au_n_rw %.5f au_n_hat_y %.3f au_n_hat_rho %.3f\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, P0(ip('au_nlive')), P0(ip('au_n_mkt_w')), P0(ip('au_n_rw')), P0(ip('au_n_hat_y')), P0(ip('au_n_hat_rho')));
V = {'base', {}; 'nolive', {'au_nlive', 0}; 'norw', {'au_n_rw', 0}};
Q = [0 1 2 3 4 5 6 8 10 12 16 20 30 40 60 100 200];
for k = 1:size(V, 1)
    M_.params = P0; for j = 1:2:numel(V{k, 2}), M_.params(ip(V{k, 2}{j})) = V{k, 2}{j+1}; end
    s = simul_backward_model(initB, T, innov0B); rq = [lastB, rs];   % element 1 = Q0 (history)
    g = @(v) s{v}(rq).data;
    ly = P0(ip('au_n_mkt_w'))*P0(ip('au_n_hat_y'))*[NaN; g('AU_Y_GAP')]; lw = M_.params(ip('au_n_mkt_w'))*M_.params(ip('au_n_rw'))*[NaN; g('AU_RW_L')];
    ly = M_.params(ip('au_nlive'))*ly(1:end-1); lw = M_.params(ip('au_nlive'))*lw(1:end-1);   % the legs read (-1)
    R = {'u-gap pp', g('AU_U_GAP'); 'Y gap %', 100*g('AU_Y_GAP'); 'N-N* %', 100*(log(g('AU_N')) - g('AU_NSTAR_L')); 'TGT-logN %', 100*(g('AU_N_TARGET') - log(g('AU_N'))); ...
         'N_HAT %', 100*g('AU_N_HAT'); 'AU_N_O-N* %', 100*(g('AU_N_O') - g('AU_NSTAR_L')); 'RW_L %', 100*g('AU_RW_L'); 'leg Y x100', 100*ly; 'leg RW x100', 100*lw};
    fprintf(fid, '\n--- %s ---\n%-13s', V{k, 1}, 'q'); fprintf(fid, ' %8s', "Q" + string(Q)); fprintf(fid, '\n');
    for r = 1:size(R, 1), x = R{r, 2}; fprintf(fid, '%-13s', R{r, 1}); fprintf(fid, ' %+8.4f', x(Q + 1)); fprintf(fid, '\n'); end
    u = g('AU_U_GAP'); [mx, iq] = max(u(2:41)); fprintf(fid, 'u-gap max Q1-Q40 %+.4f @Q%d ; RW_L half-life from Q1: %s\n', mx, iq, hl(100*g('AU_RW_L')));
end
fprintf(fid, '\nIG5-0 DIAG: DONE\n'); fprintf('ig50_diag -> %s\n', out);

function s = hl(x)
% quarters until |x| first falls below half its Q1 value (x(1) is Q0)
k = find(abs(x(3:end)) <= 0.5*abs(x(2)), 1); if isempty(k), s = 'none in 200 q'; else, s = sprintf('%d q', k); end
end
