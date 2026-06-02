% diag_eig_mode.m — eigenvalue-MODE diagnosis for au_pac.mod (P3.6 R3 blocker)
%
% Purpose: pin the EQUATION/VARIABLES driving each explosive (|lambda|>1) root, so a
% 6th-root BK failure can be diagnosed structurally instead of guessed at.
%
% Method: reconstruct the model's linear dynamics  Jm1*y(t-1)+J0*y(t)+Jp1*y(t+1)=0
% from Dynare 7.0's sparse dynamic Jacobian (226 x 737 = [t-1|t|t+1|exo], decl. order),
% form the quadratic eigenvalue problem (Jp1*L^2 + J0*L + Jm1)v=0, linearise to the
% companion generalised eig-problem A z = L B z, and for each |L|>1 report the top
% VARIABLE loadings (right eigvec v) and top EQUATION loadings (left eigvec q).
%
% Validation: on a BK-passing model the finite |L|>1 set MUST match oo_.dr.eigval's
% explosive set; the modes should load on the 5 known jumpers (pv_u_gap, pv_yh,
% pv_r_lh_gap, pv_i, pv_i_uip). Only trust the failing-model output once this holds.
%
% Run: matlab -batch "cd dynare; diag_eig_mode"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

% --- parse + (attempt) solve; tolerate a BK abort so we still get M_/params ---
bk_ok = true;
try
    dynare au_pac.mod nograph
catch ME
    bk_ok = false;
    fprintf('\n[diag] dynare returned an error (expected on BK failure):\n   %s\n', ME.message);
end

n   = M_.endo_nbr;                 % 226
ne  = M_.exo_nbr;                  % 59
if exist('oo_','var') && isfield(oo_,'steady_state') && numel(oo_.steady_state)==n
    ss = oo_.steady_state(:);
else
    ss = zeros(n,1);               % gap model: steady state is 0
end

% --- dynamic Jacobian at steady state (sparse 7.0 API) ---
yy0 = repmat(ss,3,1);              % [y(t-1); y(t); y(t+1)] stacked, length 3n
x0  = zeros(1,ne);                 % exo at steady state
g1  = au_pac.dynamic_g1(yy0, x0, M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr);
g1  = full(g1);
assert(size(g1,1)==n && size(g1,2)==3*n+ne, 'unexpected g1 size %dx%d', size(g1,1), size(g1,2));

Jm1 = g1(:,        1 :   n);       % d/d y(t-1)
J0  = g1(:,    n + 1 : 2*n);       % d/d y(t)
Jp1 = g1(:,  2*n + 1 : 3*n);       % d/d y(t+1)

% --- companion linearisation of the quadratic eigenproblem ---
I = eye(n); Z = zeros(n);
A = [ Z,  I ; -Jm1, -J0 ];
B = [ I,  Z ;  Z   ,  Jp1 ];
[V,D,W] = eig(A,B);
lam = diag(D);

fin  = isfinite(lam);
expl = fin & (abs(lam) > 1 + 1e-6);
idx  = find(expl);
[~,ord] = sort(abs(lam(idx)),'descend');
idx  = idx(ord);

% --- equation names from name= tags ---
eqname = repmat({''},n,1);
if isfield(M_,'equations_tags')
    et = M_.equations_tags;
    for r = 1:size(et,1)
        if strcmp(et{r,2},'name'), eqname{et{r,1}} = et{r,3}; end
    end
end

fprintf('\n=================== EIGENVALUE-MODE DIAGNOSIS ===================\n');
fprintf('model BK-solved this run : %s\n', mat2str(bk_ok));
fprintf('endo=%d exo=%d   |  QEP explosive roots (|L|>1): %d\n', n, ne, numel(idx));
if bk_ok && isfield(oo_,'dr') && isfield(oo_.dr,'eigval')
    dn = sum(abs(oo_.dr.eigval) > 1+1e-9);
    fprintf('Dynare oo_.dr explosive count : %d   (cross-check)\n', dn);
end
fprintf('max|L| over explosive modes  : %.5f\n', max(abs(lam(idx))));
fprintf('================================================================\n');

for k = 1:numel(idx)
    j = idx(k);
    v = V(1:n, j);   v = v/max(abs(v));        % variable loadings (right)
    q = W(n+1:2*n, j); q = q/max(abs(q));      % equation loadings (left)
    [~,vo] = sort(abs(v),'descend');
    [~,qo] = sort(abs(q),'descend');
    fprintf('\n--- mode %d :  L = %.5f%+.5fi   |L| = %.5f ---\n', k, real(lam(j)), imag(lam(j)), abs(lam(j)));
    fprintf('  top VARIABLES (|right eigvec|):\n');
    for t = 1:min(10,n)
        vv = vo(t); if abs(v(vv))<1e-3, break; end
        fprintf('     %-22s % .4f\n', M_.endo_names{vv}, abs(v(vv)));
    end
    fprintf('  top EQUATIONS (|left eigvec|):\n');
    for t = 1:min(8,n)
        qq = qo(t); if abs(q(qq))<1e-3, break; end
        nm = eqname{qq}; if isempty(nm), nm = sprintf('eq#%d', qq); end
        fprintf('     %-22s % .4f\n', nm, abs(q(qq)));
    end
end
fprintf('\n[diag] done.\n');
