% diag_lagpv.m -- theta=0 closure, MEASUREMENT PASS 5 (2026-08-08).
% The contemporaneous pv_u_gap reader in i_10y consumed 91% of the determinacy-ray margin.
% This pass re-verifies the LAGGED reader pv_u_gap(-1) at the candidate vector:
%   (1) R1 full-MCE: pi_au vs 0.15 + determinacy + max|eig| (for the EIG_PIN)
%   (2) R2 HYBRID:   determinacy + max|eig| + a mini boundary ray (m_xres dial, the
%       measure_det_boundary machinery inlined at lambda = {1,8,64,256,512})
%   (3) R0: eps_i + full nonmon verdict
% Run: matlab -sd dynare -batch "addpath('../research/model_build/ll_production/theta_zero_closure_2026-08-08'); diag_lagpv"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
outdir = fileparts(mfilename('fullpath'));
L = {};
L{end+1} = '===== THETA=0 CLOSURE PASS 5: lagged pv_u_gap reader =====';

% ---------------- REGIME=1 ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=1 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium), options_.qz_criterium = 1.000001; end
[dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
assert(info(1)==0);
ev = dr.eigval; ev = ev(isfinite(ev));
nexp = sum(abs(ev) > 1+1e-6);
[T,R] = deal_TR(dr, M_, n, ne);
Y = irf_of(T, R, M_, 'eps_i', 0.25, 400, n);
ya = 100*Y(rowof(M_,'yhat_au'),:); pa = Y(rowof(M_,'pi_au'),:); pwv = Y(rowof(M_,'pi_w'),:);
[tr,itr] = max(abs(ya));
L{end+1} = sprintf('R1: det=%s (n_exp=%d nsfwrd=%d) max|eig|=%.9f  yhat %+.4f @Q%d  pi_au %.4f %s  pi_w %.4f %s', ...
    tern(nexp==M_.nsfwrd,'OK','**NO**'), nexp, M_.nsfwrd, max(abs(ev)), sign(ya(itr))*tr, itr-1, ...
    max(abs(pa)), tern(max(abs(pa))<0.15,'PASS','FAIL'), max(abs(pwv)), tern(max(abs(pwv))<0.50,'PASS','FAIL'));

% ---------------- REGIME=2 + mini boundary ray ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=2 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium), options_.qz_criterium = 1.000001; end
[dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
assert(info(1)==0);
ev = dr.eigval; ev = ev(isfinite(ev));
nexp = sum(abs(ev) > 1+1e-6);
L{end+1} = sprintf('R2: det=%s (n_exp=%d nsfwrd=%d) max|eig|=%.9f', tern(nexp==M_.nsfwrd,'OK','**NO**'), nexp, M_.nsfwrd, max(abs(ev)));

% mini boundary ray on m_xres/n_xres (measure_det_boundary re-anchored machinery, coarse grid)
P = @(nm) M_.params(strcmp(M_.param_names,nm));
m_x=P('m_x'); n_x=P('n_x'); w_x_res=P('w_x_res'); w_x_ag_val=P('w_x_ag_val'); chi_xag=P('chi_xag');
m_xres_live=P('m_xres'); n_xres_live=P('n_xres');
lam = [1 8 64 256 512];
for a = 1:numel(lam)
    mxr = m_x + lam(a)*(m_xres_live - m_x);
    nxr = n_x + lam(a)*(n_xres_live - n_x);
    set_param_value('m_xres', mxr); set_param_value('n_xres', nxr);
    set_param_value('m_xnr', (m_x - w_x_res*mxr)/(1 - w_x_res));
    set_param_value('n_xnr', (n_x - w_x_res*nxr)/(1 - w_x_res));
    set_param_value('m_xoth', (m_x - w_x_res*mxr - chi_xag*w_x_ag_val*P('m_xag'))/(1 - w_x_res - chi_xag*w_x_ag_val));
    set_param_value('n_xoth', (n_x - w_x_res*nxr - chi_xag*w_x_ag_val*P('n_xag'))/(1 - w_x_res - chi_xag*w_x_ag_val));
    [dr2,info2] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info2(1)~=0, L{end+1} = sprintf('  ray lam=%-4d UNSOLVED info=%d', lam(a), info2(1)); continue; end
    ev2 = dr2.eigval; ev2 = ev2(isfinite(ev2));
    nexp2 = sum(abs(ev2) > 1+1e-6);
    L{end+1} = sprintf('  ray lam=%-4d max|eig|=%.6f  n_exp=%d nsfwrd=%d  %s', lam(a), max(abs(ev2)), nexp2, M_.nsfwrd, tern(nexp2==M_.nsfwrd,'HOLDS','**BREAKS**')); %#ok<AGROW>
end
set_param_value('m_xres', m_xres_live); set_param_value('n_xres', n_xres_live);

% ---------------- REGIME=0 ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium), options_.qz_criterium = 1.000001; end
[dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
assert(info(1)==0);
[T,R] = deal_TR(dr, M_, n, ne);
Y = irf_of(T, R, M_, 'eps_i', 0.25, 400, n);
ya = 100*Y(rowof(M_,'yhat_au'),:); pa = Y(rowof(M_,'pi_au'),:);
[tr,itr] = max(abs(ya)); hump = max([ya(21:400), 0]);
NM = {'eps_g',0.01; 'eps_pcom',10.0; 'eps_q',0.01; 'eps_q_us',0.01; 'eps_wdr',0.01; 'eps_tot_perm',10.0};
nonok = true; fails = '';
for k = 1:size(NM,1)
    [pk1,~,r1] = shock_metrics(dr, M_, NM{k,1}, NM{k,2}, 'yhat_au', 400);
    [pk2,~,r2] = shock_metrics(dr, M_, NM{k,1}, NM{k,2}, 's_gap', 400);
    okk = (abs(pk1)<2.0) && (r1<0.10 || abs(pk1)<1e-9) && (abs(pk2)<6.0) && (r2<0.10 || abs(pk2)<1e-9);
    if ~okk, nonok=false; fails=[fails ' ' NM{k,1}]; end %#ok<AGROW>
end
L{end+1} = sprintf('R0: eps_i trough %+.4f @Q%d  pi_au %.4f  hump %.4f %s  rev=%d  nonmon=%s', ...
    sign(ya(itr))*tr, itr-1, max(abs(pa)), hump, tern(hump<0.25,'OK','**HUMP**'), ...
    abs(ya(end)) < 0.10*max(abs(ya(1:41))), tern(nonok,'PASS',['FAIL:' fails]));

outfile = fullfile(outdir,'DIAG_LAGPV.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin(L,'\n')); fclose(fid);
fprintf('diag_lagpv: done\n');

function [pk, endv, ratio] = shock_metrics(dr, M_, shname, sz, tgt, Hn)
n = M_.endo_nbr; ne = M_.exo_nbr;
[T,R] = deal_TR(dr, M_, n, ne);
j = find(strcmp(M_.exo_names, shname),1);
Y = zeros(n,Hn); Y(:,1) = R(:,j)*sz;
for t=2:Hn, Y(:,t) = T*Y(:,t-1); end
s = 100*Y(rowof(M_,tgt),:);
[apk,ipk] = max(abs(s)); pk = s(ipk); endv = s(end);
ratio = abs(endv)/max(apk,1e-12);
end
function Y = irf_of(T, R, M_, shname, sz, Hn, n)
j = find(strcmp(M_.exo_names, shname),1);
Y = zeros(n,Hn); Y(:,1) = R(:,j)*sz;
for t=2:Hn, Y(:,t) = T*Y(:,t-1); end
end
function r = rowof(M_, v), r = find(strcmp(M_.endo_names, v),1); end
function [T,R] = deal_TR(dr, M_, n, ne)
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
end
function s = tern(c,a,b), if c, s = a; else, s = b; end, end
