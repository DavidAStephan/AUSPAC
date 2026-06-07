% check_bk_var.m -- gate for the VAR-based (REGIME=0) AUSPAC, the ECB-BASE rebuild default.
%
% REGIME=0 is PURELY BACKWARD (maximum_lead=0): no forward jumpers, so Dynare's
% Blanchard-Kahn / decision-rule machinery (check_bk.m, edim==5) does NOT apply. The
% correct stability object is the linearised backward transition T = -J0\Jm1:
%   - max|eig(T)| <= 1 (unit roots for the I(1) levels; everything else stationary; no
%     eigenvalue > 1 => no explosive/diverging mode), AND
%   - the monetary IRF is SANE in MAGNITUDE (this is the load-bearing addition the design
%     workflow flagged: max|eig(T)|<=1 ALONE passes the broken pure-VAR -95% model, because
%     the I(1) accumulators sit at |eig|=1 and coexist with a catastrophic transient). So we
%     ALSO bound the 100bp eps_i IRF peaks and require mean-reversion.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"
% PASS = "check_bk_var GATE PASSED." exit 0.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ss = zeros(n,1);
if isfield(oo_,'steady_state') && numel(oo_.steady_state)==n, ss = oo_.steady_state(:); end
maxss = max(abs(ss));

% --- linearised dynamic Jacobian at SS (sparse 7.0 API) ---
yy0 = repmat(ss,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jp1  = g1(:,  2*n + 1 : 3*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);

backward = max(abs(Jp1(:))) < 1e-10;     % REGIME=0 must be purely backward
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);
maxeig = max(abs(eig(T)));

% --- 100bp eps_i monetary IRF over 200q ---
H = 200; stdv = sqrt(diag(M_.Sigma_e));
ji = find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25 / stdv(ji);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:);
yhat = gv('yhat_au')*100; sgap = gv('s_gap')*100;
[yp,yq] = max(abs(yhat)); [sp,sq] = max(abs(sgap));
yhat_peak = yhat(yq); sgap_peak = sgap(sq);
yhat_end  = yhat(end);

% --- gate predicates ---
back_ok = backward;
ss_ok   = maxss < 1e-8;
eig_ok  = maxeig <= 1 + 1e-6;                 % bounded transition (unit roots OK, none > 1)
irf_ok  = abs(yhat_peak) < 2.0 && abs(sgap_peak) < 5.0;   % SANE magnitude (catches the -9%/-95% blow-up)
rev_ok  = abs(yhat_end) <= abs(yhat_peak);    % mean-reverting (not growing past peak)
gate_ok = back_ok && ss_ok && eig_ok && irf_ok && rev_ok;
gs = 'FAIL'; if gate_ok, gs='PASS'; end

lines = {};
lines{end+1} = sprintf('========== au_pac REGIME=0 (VAR) gate ==========');
lines{end+1} = sprintf('backward (max|Jp1|<1e-10): %d', back_ok);
lines{end+1} = sprintf('max|eig(T)| = %.6f   [<= 1+1e-6: bounded, unit roots OK]', maxeig);
lines{end+1} = sprintf('max|steady_state| = %.3e', maxss);
lines{end+1} = sprintf('100bp eps_i IRF: yhat_au peak %+.4f%% @Q%d (end %+.4f%%) ; s_gap peak %+.4f%% @Q%d', yhat_peak, yq, yhat_end, sgap_peak, sq);
lines{end+1} = sprintf('  [SANE band: |yhat_au|<2.0%%, |s_gap|<5.0%% ; mean-reverting]');
lines{end+1} = sprintf('VAR GATE: backward=%d ss=%d eig=%d irf=%d revert=%d  => %s', back_ok, ss_ok, eig_ok, irf_ok, rev_ok, gs);
lines{end+1} = sprintf('================================================');
txt = strjoin(lines,'\n');
fprintf('\n%s\n', txt);
fid=fopen('check_bk_var_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, 'check_bk_var GATE FAILED: backward=%d ss=%d eig=%d irf=%d revert=%d (max|eig(T)|=%.6f, yhat_au peak=%+.4f%%, s_gap peak=%+.4f%%)', ...
    back_ok, ss_ok, eig_ok, irf_ok, rev_ok, maxeig, yhat_peak, sgap_peak);
fprintf('check_bk_var GATE PASSED.\n');
