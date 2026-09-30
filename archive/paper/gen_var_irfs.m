% gen_var_irfs.m — IRF generation for the VAR-based (REGIME=0) baseline.
%
% The VAR regime is PURELY BACKWARD (maximum_lead=0): all 5 PV objects use frozen-h
% VAR expectations, so there are no forward jumpers and Dynare's stoch_simul does not
% produce a decision rule. This driver computes the IRFs directly from the linearised
% backward transition (the FR-BDF/ECB "simul_backward" approach, done explicitly):
%
%   J0*dy_t + Jm1*dy_{t-1} + Jexo*deps = 0   (Jp1 ~ 0 since maximum_lead=0)
%   => dy_t = T*dy_{t-1} + R*deps,   T = -J0\Jm1,  R = -J0\Jexo
%
% IRFs are per 1-standard-deviation shock (Dynare oo_.irfs convention) so the existing
% extract_irf_numbers.m scaling applies unchanged (that script was removed in the 2026-07-27
% cleanup; its scalings are restated in repin_irf.m's CONVENTIONS block, now the single source).
% Saves saved_irfs_var.mat (irfs struct).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

dynare au_pac.mod -DREGIME=0 nograph
n  = M_.endo_nbr; ne = M_.exo_nbr;
ss = zeros(n,1);                          % pure gap/deviation model (max|ss|=0)
if isfield(oo_,'steady_state') && numel(oo_.steady_state)==n, ss = oo_.steady_state(:); end

% --- linearised dynamic Jacobian at SS (sparse 7.0 API, same as diag_eig_mode.m) ---
yy0 = repmat(ss,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
assert(size(g1,1)==n && size(g1,2)==3*n+ne, 'g1 size %dx%d', size(g1,1), size(g1,2));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jp1  = g1(:,  2*n + 1 : 3*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);
fprintf('max|Jp1| = %.3e (expect ~0, backward model);  rcond(J0) = %.3e\n', max(abs(Jp1(:))), rcond(J0));

% --- backward transition + shock impact ---
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);
fprintf('max|eig(T)| = %.5f (expect <=1: unit roots for I(1) levels, rest stationary)\n', max(abs(eig(T))));

% --- propagate IRFs (per 1-std shock) into an oo_.irfs-compatible struct ---
H = 200;
stdv = sqrt(diag(M_.Sigma_e));
shocks = {'eps_i','eps_q_us','eps_pcom','eps_pQ_nm','eps_g','eps_tp','eps_wdr'};
irfs = struct();
for sj = 1:numel(shocks)
    j = find(strcmp(M_.exo_names, shocks{sj}), 1);
    if isempty(j), fprintf('  shock %s not found, skip\n', shocks{sj}); continue; end
    Y = zeros(n, H);
    Y(:,1) = R(:,j) * stdv(j);            % impact = 1-std shock
    for t = 2:H, Y(:,t) = T * Y(:,t-1); end
    for vi = 1:n
        irfs.([M_.endo_names{vi} '_' shocks{sj}]) = Y(vi,:);
    end
end
save('paper/saved_irfs_var.mat', 'irfs');
fprintf('\nwrote archive/saved_irfs_var.mat (VAR-regime IRFs, per 1-std)\n');

% --- headline monetary IRF (eps_i scaled to 100bp), vs the hybrid -0.064% ---
sc = 0.25 / stdv(strcmp(M_.exo_names,'eps_i'));
fprintf('\n===== VAR-baseline monetary IRF (eps_i, 100bp) =====\n');
for nm = {'yhat_au','pi_au','ln_Q','pi_w','dln_c','i_au','i_10y','s_gap'}
    fn = [nm{1} '_eps_i'];
    if isfield(irfs, fn)
        v = irfs.(fn) * sc;
        [pk, q] = max(abs(v));
        fprintf('  %-8s peak %+8.4f%% @Q%-3d (impact %+8.4f)\n', nm{1}, v(q)*100, q, v(1)*100);
    end
end
