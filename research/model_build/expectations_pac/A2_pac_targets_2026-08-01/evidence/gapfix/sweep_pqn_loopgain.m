% sweep_pqn_loopgain.m -- eigen-sensitivity sweep of the pQ/n identity-gap READER
% coefficients (a_pQ_y, a_n_y, b2_pQ, b5_n) on the post-§5b tree (register §1.-4).
%
% QUESTION: with the ib accelerator on the growth form, how much headroom do the
% remaining LEVEL readers of yhat_nm_dem have before the §4 pathology class (a
% barely-damped slow complex eigenpair, BK-invisible) re-emerges? A future
% re-estimation of these coefficients could raise the loop gain without any gate
% firing; this sweep maps the frontier so that risk is measurable.
%
% METHOD: REGIME=0 (production backward VAR). Stability object is the backward
% transition T = -J0\Jm1 exactly as in gates/check_bk_var.m. The model is linear,
% so one compile suffices; each sweep point re-evaluates the dynamic Jacobian at
% perturbed M_.params and takes eig(T) + the 100bp eps_i IRF (H=200). Per point:
%   - max non-unit modulus, explosive count (>1+1e-6), unit-root count
%   - slowest oscillatory mode with period >= 8q: modulus, period, half-life
%   - yhat_au trough (x100) and quarter; LATE AMPLITUDE = max|yhat_au| over
%     Q100-200 (the direct symptom of the multi-decade oscillation; baseline ~0)
% FLAG if: explosive, or (osc modulus >= 0.99 & period >= 20q), or late amp > 0.02%.
% Top loadings of the leading oscillatory mode are printed for each ray's worst point.
%
% Run from repo root (SERIALIZE -- never concurrent with gates; shared dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch ...
%     "addpath('../research/model_build/expectations_pac/A2_pac_targets_2026-08-01/evidence/gapfix'); sweep_pqn_loopgain"
% Writes pqn_loopgain_sweep.txt alongside this script.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
P0 = M_.params;
pn = M_.param_names;
i_apqy = find(strcmp(pn,'a_pQ_y'),1); i_any  = find(strcmp(pn,'a_n_y'),1);
i_b2pQ = find(strcmp(pn,'b2_pQ'),1);  i_b5n  = find(strcmp(pn,'b5_n'),1);
assert(~isempty(i_apqy) && ~isempty(i_any) && ~isempty(i_b2pQ) && ~isempty(i_b5n), ...
    'sweep_pqn_loopgain: parameter lookup failed');
base = [P0(i_apqy) P0(i_any) P0(i_b2pQ) P0(i_b5n)];

% constants bundle for the per-point diagnostic (local fns have their own workspace)
C = struct();
C.n = M_.endo_nbr; C.ne = M_.exo_nbr; C.ys = oo_.dr.ys;
C.yy0 = repmat(C.ys,3,1); C.x0 = zeros(1,C.ne);
C.rowval = M_.dynamic_g1_sparse_rowval; C.colval = M_.dynamic_g1_sparse_colval;
C.colptr = M_.dynamic_g1_sparse_colptr;
C.ji = find(strcmp(M_.exo_names,'eps_i'),1);
C.iy = find(strcmp(M_.endo_names,'yhat_au'),1);
stdv = sqrt(diag(M_.Sigma_e));
C.shock = stdv(C.ji) * (0.25/stdv(C.ji));   % 100bp, as check_bk_var
C.H = 200; C.endo_names = M_.endo_names;

rays = { ...
  'a_pQ_y (VA-price target)',            i_apqy, base(1)*[1 2 4 8 16]'; ...
  'a_pQ_y extended',                     i_apqy, [0.8; 1.0]; ...
  'a_n_y (employment target)',           i_any,  base(2)*[1 1.5 2 3 4 6]'; ...
  'b2_pQ (price host; ->theory sign)',   i_b2pQ, [base(3); 0; -base(3); -2*base(3); -4*base(3); -8*base(3); -16*base(3)]; ...
  'b5_n (employment host; ->theory sign)', i_b5n, [base(4); 0; -base(4); -3*base(4); -8*base(4); -16*base(4)]; ...
};
kj = [1 2 4 8];   % joint stress ray: all four at theory-sign magnitude x k

fid = fopen(fullfile(outdir,'pqn_loopgain_sweep.txt'),'w');
fprintf(fid,'pqn_loopgain_sweep | %s | REGIME=0 | T=-J0\\Jm1 (check_bk_var object)\n', datestr(now,'yyyy-mm-dd HH:MM'));
fprintf(fid,'base: a_pQ_y=%.4f a_n_y=%.4f b2_pQ=%.4f b5_n=%.4f\n', base);
fprintf(fid,'FLAG = explosive | osc(|ev|>=0.99 & per>=20q) | late-amp(Q100-200)>0.02%%\n');
hdr = sprintf('%-11s %-9s %-6s %-8s %-9s %-8s %-9s %-4s %-8s %s', ...
      'value','maxmod','#expl','osc|ev|','osc-per','osc-hl','trough','@Q','lateAmp','FLAG');

b = point_diag(P0, C);
fprintf(fid,'\n== BASELINE ==\n%s\n', hdr);
print_row(fid, 'base', b);
fprintf(fid,'  baseline leading osc mode loadings: %s\n', b.oload);

for r = 1:size(rays,1)
    vals = rays{r,3}; ip = rays{r,2};
    fprintf(fid,'\n== RAY: %s ==\n%s\n', rays{r,1}, hdr);
    worst = []; wo = -Inf; wv = NaN;
    for v = 1:numel(vals)
        P = P0; P(ip) = vals(v);
        d = point_diag(P, C);
        print_row(fid, sprintf('%.4f', vals(v)), d);
        score = d.omod; if isnan(score), score = -Inf; end
        if d.n_expl > 0, score = 2; end
        if score > wo, wo = score; worst = d; wv = vals(v); end
    end
    if ~isempty(worst) && ~isempty(worst.oload)
        fprintf(fid,'  worst point (%.4f) leading osc mode: %s\n', wv, worst.oload);
    end
end

fprintf(fid,'\n== JOINT STRESS RAY: all four at theory-sign magnitude x k ==\n');
fprintf(fid,'(a_pQ_y=+%.4fk, a_n_y=+%.4fk, b2_pQ=+%.4fk, b5_n=+%.4fk)\n%s\n', ...
    base(1), base(2), abs(base(3)), abs(base(4)), hdr);
for k = kj
    P = P0; P(i_apqy)=base(1)*k; P(i_any)=base(2)*k; P(i_b2pQ)=abs(base(3))*k; P(i_b5n)=abs(base(4))*k;
    d = point_diag(P, C);
    print_row(fid, sprintf('k=%d', k), d);
    if d.flag && ~isempty(d.oload)
        fprintf(fid,'  k=%d leading osc mode: %s\n', k, d.oload);
    end
end
fclose(fid);
type(fullfile(outdir,'pqn_loopgain_sweep.txt'));
fprintf('[sweep_pqn_loopgain] DONE\n');

% ---------------- local functions (own workspace; constants passed via C) ----------------
function out = point_diag(params, C)
    g1 = full(au_pac.dynamic_g1(C.yy0, C.x0, params, C.ys, C.rowval, C.colval, C.colptr));
    n = C.n;
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+C.ne);
    T = -(J0\Jm1); R = -(J0\Jexo);
    [V,D] = eig(T); ev = diag(D); aev = abs(ev);
    out.n_unit = sum(abs(aev-1) < 1e-6);
    out.n_expl = sum(aev > 1+1e-6);
    nu = find(abs(aev-1) >= 1e-6 & aev <= 1+1e-6);
    out.maxmod = max(aev(nu));
    th = angle(ev(nu)); per = 2*pi./abs(th);
    osc = nu(abs(imag(ev(nu))) > 1e-8 & per >= 8);
    if isempty(osc)
        out.omod = NaN; out.oper = NaN; out.ohl = NaN; out.oload = '';
    else
        [om, k] = max(abs(ev(osc))); j = osc(k);
        out.omod = om; out.oper = 2*pi/abs(angle(ev(j))); out.ohl = log(0.5)/log(om);
        v = V(:,j); [~,ol] = sort(abs(v),'descend'); s = '';
        for q = 1:8, s = [s sprintf('%s(%.3f) ', C.endo_names{ol(q)}, abs(v(ol(q))))]; end
        out.oload = s;
    end
    Y = zeros(n,C.H); Y(:,1) = R(:,C.ji)*C.shock;
    for t = 2:C.H, Y(:,t) = T*Y(:,t-1); end
    yh = Y(C.iy,:)*100;
    [~,tq] = max(abs(yh)); out.trough = yh(tq); out.troughQ = tq;
    out.lateamp = max(abs(yh(100:200)));
    out.flag = (out.n_expl > 0) || (~isnan(out.omod) && out.omod >= 0.99 && out.oper >= 20) ...
               || (out.lateamp > 0.02);
end

function print_row(fid, lbl, d)
    if d.flag, fs = '<< FLAG'; else, fs = '-'; end
    fprintf(fid,'%-11s %-9.6f %-6d %-8.4f %-9.1f %-8.1f %-9.4f %-4d %-8.4f %s\n', ...
        lbl, d.maxmod, d.n_expl, d.omod, d.oper, d.ohl, d.trough, d.troughQ, d.lateamp, fs);
end
