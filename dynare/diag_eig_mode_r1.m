% diag_eig_mode_r1.m -- eigenvalue-MODE diagnosis for au_pac.mod under REGIME=1 (full-MCE,
% post-2026-06-14 taxonomy: all PV objects + PAC forward; the HYBRID is now REGIME=2).
%
% Same machinery as diag_eig_mode.m but forces -DREGIME=1 so we diagnose the
% BK-BROKEN legacy hybrid (currently n_exp=6 under the fresh self-consistent h_pac +
% the trending-target conversions). Tolerates the BK abort (catch) so we still get the
% sparse dynamic Jacobian and can run the QEP to pin which VARIABLES/EQUATIONS load on
% each explosive (|L|>1) root -- the goal is to identify the SIXTH (extra) root that
% breaks the forward saddle.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "diag_eig_mode_r1"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

bk_ok = true;
try
    dynare au_pac.mod -DREGIME=1 nograph
catch ME
    bk_ok = false;
    fprintf('\n[diag_r1] dynare returned an error (expected on BK failure):\n   %s\n', ME.message);
end

n   = M_.endo_nbr;
ne  = M_.exo_nbr;
if exist('oo_','var') && isfield(oo_,'steady_state') && numel(oo_.steady_state)==n
    ss = oo_.steady_state(:);
else
    ss = zeros(n,1);
end

% Dynare's own eigenvalue tally (often populated even after a BK abort)
if exist('oo_','var') && isfield(oo_,'dr') && isfield(oo_.dr,'eigval')
    dn = sum(abs(oo_.dr.eigval) > 1+1e-9);
    fprintf('\n[diag_r1] Dynare oo_.dr explosive eig count (|.|>1): %d   max|eig|=%.5f\n', ...
            dn, max(abs(oo_.dr.eigval)));
end

% --- dynamic Jacobian at steady state (sparse 7.0 API) ---
yy0 = repmat(ss,3,1);
x0  = zeros(1,ne);
g1  = au_pac.dynamic_g1(yy0, x0, M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr);
g1  = full(g1);
assert(size(g1,1)==n && size(g1,2)==3*n+ne, 'unexpected g1 size %dx%d', size(g1,1), size(g1,2));

Jm1 = g1(:,        1 :   n);
J0  = g1(:,    n + 1 : 2*n);
Jp1 = g1(:,  2*n + 1 : 3*n);

fprintf('[diag_r1] forward-coupled (max|Jp1|): %.4e  (REGIME=1 should be >0)\n', max(abs(Jp1(:))));

% --- companion linearisation of the quadratic eigenproblem ---
I = eye(n); Z = zeros(n);
A = [ Z,  I ; -Jm1, -J0 ];
B = [ I,  Z ;  Z   ,  Jp1 ];
[V,D,W] = eig(A,B);
lam = diag(D);

fin  = isfinite(lam);
expl = fin & (abs(lam) > 1 + 1e-6);
idx  = find(expl);
[~,ord] = sort(abs(lam(idx)),'ascend');   % ASCENDING: the marginal/extra roots first (closest to 1)
idx  = idx(ord);

eqname = repmat({''},n,1);
if isfield(M_,'equations_tags')
    et = M_.equations_tags;
    for r = 1:size(et,1)
        if strcmp(et{r,2},'name'), eqname{et{r,1}} = et{r,3}; end
    end
end

fprintf('\n=================== REGIME=1 EIGENVALUE-MODE DIAGNOSIS ===================\n');
fprintf('model BK-solved this run : %s\n', mat2str(bk_ok));
fprintf('endo=%d exo=%d   |  QEP finite explosive roots (|L|>1): %d   [BK needs == 5 jumpers]\n', n, ne, numel(idx));
fprintf('max|L| over explosive modes  : %.5f\n', max(abs(lam(idx))));
fprintf('explosive |L| (ascending): %s\n', mat2str(round(abs(lam(idx)),5)'));
fprintf('=========================================================================\n');

% Print modes ASCENDING in |L| -- the smallest-modulus explosive roots are the marginal
% ones most likely to be the "extra" 6th root crossing the unit circle.
for k = 1:numel(idx)
    j = idx(k);
    v = V(1:n, j);   v = v/max(abs(v));
    q = W(n+1:2*n, j); q = q/max(abs(q));
    [~,vo] = sort(abs(v),'descend');
    [~,qo] = sort(abs(q),'descend');
    fprintf('\n--- mode %d (asc) :  L = %.5f%+.5fi   |L| = %.5f ---\n', k, real(lam(j)), imag(lam(j)), abs(lam(j)));
    fprintf('  top VARIABLES (|right eigvec|):\n');
    for t = 1:min(12,n)
        vv = vo(t); if abs(v(vv))<1e-3, break; end
        fprintf('     %-24s % .4f\n', M_.endo_names{vv}, abs(v(vv)));
    end
    fprintf('  top EQUATIONS (|left eigvec|):\n');
    for t = 1:min(8,n)
        qq = qo(t); if abs(q(qq))<1e-3, break; end
        nm = eqname{qq}; if isempty(nm), nm = sprintf('eq#%d', qq); end
        fprintf('     %-24s % .4f\n', nm, abs(q(qq)));
    end
end
fprintf('\n[diag_r1] done.\n');
