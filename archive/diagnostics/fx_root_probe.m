%% fx_root_probe.m -- WHICH VARIABLES IS THE HYBRID JUMPER ROOT ACTUALLY ATTACHED TO?
%
% THE QUESTION. check_bk's EIG_PIN for REGIME=2 has been re-pinned FOUR consecutive times, and
% every one was caused by an FX-block change:
%     1.090946524 -> 1.090896954  (R1, cp_gap out of the alpha_s_rlong leg, 2026-08-11)
%              -> 1.090631304  (R-B, the lambda_ppp FX-side PPP anchor)
%              -> 1.090589715  (W4c, lambda_ppp 0.0709 -> 0.0937)
% The register now says "the R2 root is evidently the FX jumper's". THAT IS AN INFERENCE FROM
% CO-MOVEMENT, NOT A MEASUREMENT, and co-movement is weak evidence here: lambda_ppp sits in
% e_level, a BACKWARD equation, and reaches the jumpers only indirectly (e_level -> pcm_aud_level
% -> import prices -> inflation -> policy rate -> pv_i / pv_i_uip). A change can move a root
% without the root "being" that block's.
%
% THE TEST. Build the model's own linear pencil and read the eigenVECTOR of the offending root.
% With  Jp1*y(+1) + J0*y + Jm1*y(-1) = 0  and z_t = [y_t; y_{t-1}]:
%       A*z(+1) = B*z ,   A = [Jp1 0; 0 I] ,  B = [-J0 -Jm1; I 0]
% so the model's roots are the generalized eigenvalues of the pencil (B, A). The eigenvector of
% the root nearest the pin says which variables that root LOADS ON. That is a direct answer.
%
% Also reports a SENSITIVITY panel: how far the root moves for a 1% perturbation of an FX
% parameter versus a nominal and a real one. A root "belonging" to FX should be far more sensitive
% to the FX parameters than to the others.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "fx_root_probe"
% Writes archive/diagnostics/fx_root_probe_report.txt
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS');
if isempty(flags), flags = '-DREGIME=2'; end     % HYBRID: the regime whose pin keeps moving
eval(['dynare au_pac.mod ' flags ' nograph']);

L = {};
pr = @(varargin) evalc('');  %#ok<NASGU>
function_handle_placeholder = 0; %#ok<NASGU>

n  = M_.endo_nbr;
ys = oo_.dr.ys;
names = cellstr(M_.endo_names);

% ---- linearised coefficient blocks at the steady state --------------------------------
yy0 = repmat(ys, 3, 1); x0 = zeros(1, M_.exo_nbr);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:, 1:n);            % d/dy(-1)
J0  = g1(:, n+1:2*n);        % d/dy
Jp1 = g1(:, 2*n+1:3*n);      % d/dy(+1)

I = eye(n); Z = zeros(n);
A = [Jp1, Z; Z, I];
B = [-J0, -Jm1; I, Z];

[V, D] = eig(B, A);
lam = diag(D);
fin = isfinite(lam);
lam_f = lam(fin); V_f = V(:, fin);

EIG_PIN_R2 = 1.090589715;    % current pin in gates/check_bk.m (W4c)
[~, k] = min(abs(abs(lam_f) - EIG_PIN_R2));
lroot = lam_f(k); v = V_f(:, k);

% eigenvector lives in z-space = [y_t ; y_{t-1}]; fold the two halves onto variables
w = abs(v(1:n)) + abs(v(n+1:2*n));
w = w / max(w);
[ws, idx] = sort(w, 'descend');

L{end+1} = '================ fx_root_probe: what is the HYBRID jumper root attached to? ================';
L{end+1} = sprintf('flags: %s', flags);
L{end+1} = sprintf('pin (gates/check_bk.m EIG_PIN.R2) = %.9f', EIG_PIN_R2);
L{end+1} = sprintf('nearest model root                = %.9f  (|.| ; complex part %.2e)', abs(lroot), imag(lroot));
L{end+1} = sprintf('finite roots: %d ; roots with |.|>1: %d', numel(lam_f), sum(abs(lam_f) > 1 + 1e-8));
L{end+1} = '';
L{end+1} = '--- TOP 25 EIGENVECTOR LOADINGS (|v_t| + |v_{t-1}|, normalised to the max) ---';
L{end+1} = '    if this root "is" the FX root, s_gap / pv_i_uip / e_level should dominate';
for j = 1:25
    L{end+1} = sprintf('   %2d.  %-28s %.4f', j, names{idx(j)}, ws(j));
end

% where do the FX objects actually rank?
fxnames = {'s_gap','pv_i_uip','e_level','pcm_aud_level','pcm_f_level','s_bar','nfa_gdp', ...
           'pv_i','pv_r_lh_gap','i_10y_eh','pi_m_ne','p_M_ne_level'};
L{end+1} = '';
L{end+1} = '--- RANK OF THE FX / JUMPER OBJECTS IN THAT ORDERING ---';
for j = 1:numel(fxnames)
    ii = find(strcmp(names, fxnames{j}), 1);
    if isempty(ii)
        L{end+1} = sprintf('   %-16s (not in this build)', fxnames{j});
    else
        r = find(idx == ii, 1);
        L{end+1} = sprintf('   %-16s rank %4d of %d   loading %.4e', fxnames{j}, r, n, w(ii));
    end
end

% ---- sensitivity panel: is the root FX-specific? --------------------------------------
L{end+1} = '';
L{end+1} = '--- SENSITIVITY: d|root| for a +1% perturbation of one parameter ---';
L{end+1} = '    an FX-owned root should be far more sensitive to the FX parameters';
base = abs(lroot);
tests = {'lambda_ppp','FX (the new anchor)'; 'rho_s','FX (gap persistence)'; ...
         'alpha_s_uip','FX (UIP leg)'; 'beta_uip','FX (forward discount)'; ...
         'kappa_w','nominal (wage slope)'; 'b0_pQ','nominal (VA-price EC)'; ...
         'a_c_yh','real (consumption)'; 'theta_nfa','stock (NIIP EC)'};
p_orig = M_.params;
for j = 1:size(tests, 1)
    nm = tests{j, 1};
    ip = find(strcmp(cellstr(M_.param_names), nm), 1);
    if isempty(ip)
        L{end+1} = sprintf('   %-14s %-24s (not a parameter in this build)', nm, tests{j,2});
        continue
    end
    M_.params = p_orig;
    M_.params(ip) = p_orig(ip) * 1.01;
    if p_orig(ip) == 0, M_.params(ip) = 0.01; end
    g1p = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Ap = [g1p(:,2*n+1:3*n), Z; Z, I];
    Bp = [-g1p(:,n+1:2*n), -g1p(:,1:n); I, Z];
    lp = eig(Bp, Ap); lp = lp(isfinite(lp));
    [~, kk] = min(abs(abs(lp) - base));
    L{end+1} = sprintf('   %-14s %-24s |root| %.9f   delta %+.3e', nm, tests{j,2}, abs(lp(kk)), abs(lp(kk)) - base);
end
M_.params = p_orig;

txt = strjoin(L, newline);
fprintf('\n%s\n', txt);
fid = fopen('diagnostics/fx_root_probe_report.txt', 'w');
fprintf(fid, '%s\n', txt); fclose(fid);
