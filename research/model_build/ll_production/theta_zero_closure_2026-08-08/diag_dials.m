% diag_dials.m -- theta=0 closure investigation, MEASUREMENT PASS 2 (2026-08-08).
% Grids the three candidate dials at theta_dem = theta_dem_nmk = 0 against the EXACT
% check_bk_var nonmon criteria (shock sizes / bands / revert thresholds transcribed
% from gates/check_bk_var.m:73-105) and the check_bk nominal bounds (pi_au 0.15,
% pi_w 0.50), across all three regimes:
%   PANEL A (R0): chi_wdrcap=1, (rho_wdrcap x kappa_xq) -> eps_wdr + eps_gprod closure
%   PANEL B (R0): theta_rer_com -> eps_tot_perm closure (at kappa* from A)
%   PANEL C (R0): chi_i10y_u -> eps_i trough/pi damping + full nonmon verdict + spectrum
%   PANEL D (R1 full-MCE): chi_i10y_u -> determinacy + pi_au vs the 0.15 bound
%   PANEL E (R2 HYBRID):   chi_i10y_u -> determinacy + nominal bounds
% MEASUREMENT ONLY -- all candidate switches default OFF in the committed .mod.
% Run: matlab -sd dynare -batch "addpath('../research/model_build/ll_production/theta_zero_closure_2026-08-08'); diag_dials"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
outdir = fileparts(mfilename('fullpath'));
L = {};
L{end+1} = '===== THETA=0 CLOSURE DIAG PASS 2: dial grids vs exact gate criteria =====';

% ---------------- REGIME=0 ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end
base = struct('M', M_, 'opt', options_, 'oo', oo_);

setv = @(nm,v) set_param_value(nm, v);
setv('theta_dem',0); setv('theta_dem_nmk',0); setv('chi_wdrcap',1);

L{end+1} = '';
L{end+1} = '---- PANEL A (R0): rho_wdrcap x kappa_xq -> eps_wdr / eps_gprod (gate: |end|<0.10*peak, |peak|<2) ----';
L{end+1} = sprintf('%-8s %-8s | %-38s | %-38s','rho','kappa','eps_wdr@0.01: peak / end400 / ratio','eps_gprod@1sd: peak / end400 / ratio');
rhog = [0.90 0.95];
kg   = [0.1125 0.20 0.24 0.28 0.32];
best = struct('kappa', NaN, 'rho', NaN, 'absend', inf);
for ir = 1:numel(rhog)
    setv('rho_wdrcap', rhog(ir));
    for ik = 1:numel(kg)
        setv('kappa_xq', kg(ik));
        [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
        if info(1)~=0, L{end+1}=sprintf('%-8.2f %-8.4f UNSOLVED info=%d',rhog(ir),kg(ik),info(1)); continue; end
        [pw,ew,rw] = shock_metrics(dr, M_, 'eps_wdr', 0.01, 'yhat_au', 400);
        sdg = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_gprod'), strcmp(M_.exo_names,'eps_gprod')));
        if sdg==0, sdg=0.01; end
        [pg,eg,rg] = shock_metrics(dr, M_, 'eps_gprod', sdg, 'yhat_au', 400);
        L{end+1} = sprintf('%-8.2f %-8.4f | %+8.4f / %+8.4f / %5.3f %s | %+8.4f / %+8.4f / %5.3f', ...
            rhog(ir), kg(ik), pw, ew, rw, tern(rw<0.10,'PASS','FAIL'), pg, eg, rg); %#ok<AGROW>
        if abs(ew) < best.absend, best.absend = abs(ew); best.kappa = kg(ik); best.rho = rhog(ir); end
    end
end
setv('rho_wdrcap', best.rho); setv('kappa_xq', best.kappa);
L{end+1} = sprintf('  -> kappa* = %.4f, rho* = %.2f (min |end400| for eps_wdr)', best.kappa, best.rho);

L{end+1} = '';
L{end+1} = '---- PANEL B (R0): theta_rer_com -> eps_tot_perm@10.0 (gate metrics on yhat_au and s_gap) ----';
tg = [0.107 0.16 0.19 0.214 0.24];
bestB = struct('t', NaN, 'absend', inf);
for a = 1:numel(tg)
    setv('theta_rer_com', tg(a));
    [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1)~=0, L{end+1}=sprintf('  trc=%.4f UNSOLVED',tg(a)); continue; end
    [py,ey,ry] = shock_metrics(dr, M_, 'eps_tot_perm', 10.0, 'yhat_au', 400);
    [ps,es,rs] = shock_metrics(dr, M_, 'eps_tot_perm', 10.0, 's_gap', 400);
    L{end+1} = sprintf('  trc=%.4f  yhat: %+8.4f / %+8.4f / %5.3f %s   s_gap: %+8.4f / %+8.4f / %5.3f %s', ...
        tg(a), py, ey, ry, tern(ry<0.10,'PASS','FAIL'), ps, es, rs, tern(rs<0.10,'PASS','FAIL')); %#ok<AGROW>
    if abs(ey) < bestB.absend, bestB.absend = abs(ey); bestB.t = tg(a); end
end
setv('theta_rer_com', bestB.t);
L{end+1} = sprintf('  -> theta_rer_com* = %.4f', bestB.t);

L{end+1} = '';
L{end+1} = '---- PANEL C (R0): chi_i10y_u -> eps_i damping + FULL nonmon verdict at (kappa*, rho*, trc*) ----';
cg = [0 0.10 0.20 0.35 0.55];
NM = {'eps_g',0.01; 'eps_pcom',10.0; 'eps_q',0.01; 'eps_q_us',0.01; 'eps_wdr',0.01; 'eps_tot_perm',10.0};
for a = 1:numel(cg)
    setv('chi_i10y_u', cg(a));
    [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1)~=0, L{end+1}=sprintf('  chi=%.2f UNSOLVED',cg(a)); continue; end
    [T,R] = deal_TR(dr, M_, n, ne);
    Y = irf_of(T, R, M_, 'eps_i', 0.25, 400, n);
    ya = 100*Y(rowof(M_,'yhat_au'),:); pa = Y(rowof(M_,'pi_au'),:); pwv = Y(rowof(M_,'pi_w'),:);
    [tr,itr] = max(abs(ya)); pi_pk = max(abs(pa)); pw_pk = max(abs(pwv));
    nonok = true; fails = '';
    for k = 1:size(NM,1)
        [pk1,e1,r1] = shock_metrics(dr, M_, NM{k,1}, NM{k,2}, 'yhat_au', 400);
        [pk2,e2,r2] = shock_metrics(dr, M_, NM{k,1}, NM{k,2}, 's_gap', 400);
        okk = (pk1<2.0 || abs(pk1)<1e-9) && (r1<0.10 || pk1<1e-9) && (pk2<6.0 || abs(pk2)<1e-9) && (r2<0.10 || pk2<1e-9);
        okk = (abs(pk1)<2.0) && (r1<0.10 || abs(pk1)<1e-9) && (abs(pk2)<6.0) && (r2<0.10 || abs(pk2)<1e-9);
        if ~okk, nonok=false; fails=[fails ' ' NM{k,1}]; end %#ok<AGROW>
    end
    ev = dr.eigval; ev = ev(isfinite(ev));
    ncplx = sum(abs(imag(ev))>1e-8 & abs(ev)>0.9)/2;
    L{end+1} = sprintf('  chi=%.2f  eps_i: trough %+8.4f @Q%-3d pi_au %6.4f (<0.15) pi_w %6.4f (<0.50)  nonmon=%s%s  nCplx>.9=%.1f', ...
        cg(a), sign(ya(itr))*tr, itr-1, pi_pk, pw_pk, tern(nonok,'PASS',['FAIL:' fails]), '', ncplx); %#ok<AGROW>
end
setv('chi_i10y_u', 0);

% ---------------- REGIME=1 (full-MCE) ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=1 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end
set_param_value('theta_dem',0); set_param_value('theta_dem_nmk',0); set_param_value('chi_wdrcap',1);
set_param_value('rho_wdrcap', best.rho); set_param_value('kappa_xq', best.kappa); set_param_value('theta_rer_com', bestB.t);
L{end+1} = '';
L{end+1} = '---- PANEL D (R1 full-MCE): chi_i10y_u -> determinacy + nominal bounds (pi_au<0.15, pi_w<0.50) ----';
for a = 1:numel(cg)
    set_param_value('chi_i10y_u', cg(a));
    [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1)~=0, L{end+1}=sprintf('  chi=%.2f UNSOLVED info=%d',cg(a),info(1)); continue; end
    ev = dr.eigval; ev = ev(isfinite(ev));
    nexp = sum(abs(ev) > 1+1e-6); det_ok = (nexp == M_.nsfwrd);
    [T,R] = deal_TR(dr, M_, n, ne);
    Y = irf_of(T, R, M_, 'eps_i', 0.25, 400, n);
    ya = 100*Y(rowof(M_,'yhat_au'),:); pa = Y(rowof(M_,'pi_au'),:); pwv = Y(rowof(M_,'pi_w'),:);
    [tr,itr] = max(abs(ya)); pi_pk = max(abs(pa)); pw_pk = max(abs(pwv));
    rev = abs(ya(end)) < 0.10*max(abs(ya(1:41)));
    L{end+1} = sprintf('  chi=%.2f  det=%s (n_exp=%d nsfwrd=%d) max|eig|=%.6f  yhat %+8.4f @Q%-3d  pi_au %6.4f %s  pi_w %6.4f %s  rev=%d', ...
        cg(a), tern(det_ok,'OK','**NO**'), nexp, M_.nsfwrd, max(abs(ev)), sign(ya(itr))*tr, itr-1, ...
        pi_pk, tern(pi_pk<0.15,'PASS','FAIL'), pw_pk, tern(pw_pk<0.50,'PASS','FAIL'), rev); %#ok<AGROW>
end

% ---------------- REGIME=2 (HYBRID) ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=2 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end
set_param_value('theta_dem',0); set_param_value('theta_dem_nmk',0); set_param_value('chi_wdrcap',1);
set_param_value('rho_wdrcap', best.rho); set_param_value('kappa_xq', best.kappa); set_param_value('theta_rer_com', bestB.t);
L{end+1} = '';
L{end+1} = '---- PANEL E (R2 HYBRID): chi_i10y_u -> determinacy + nominal bounds ----';
for a = 1:numel(cg)
    set_param_value('chi_i10y_u', cg(a));
    [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
    if info(1)~=0, L{end+1}=sprintf('  chi=%.2f UNSOLVED info=%d',cg(a),info(1)); continue; end
    ev = dr.eigval; ev = ev(isfinite(ev));
    nexp = sum(abs(ev) > 1+1e-6); det_ok = (nexp == M_.nsfwrd);
    [T,R] = deal_TR(dr, M_, n, ne);
    Y = irf_of(T, R, M_, 'eps_i', 0.25, 400, n);
    ya = 100*Y(rowof(M_,'yhat_au'),:); pa = Y(rowof(M_,'pi_au'),:); pwv = Y(rowof(M_,'pi_w'),:);
    [tr,itr] = max(abs(ya)); pi_pk = max(abs(pa)); pw_pk = max(abs(pwv));
    L{end+1} = sprintf('  chi=%.2f  det=%s (n_exp=%d nsfwrd=%d) max|eig|=%.6f  yhat %+8.4f @Q%-3d  pi_au %6.4f %s  pi_w %6.4f %s', ...
        cg(a), tern(det_ok,'OK','**NO**'), nexp, M_.nsfwrd, max(abs(ev)), sign(ya(itr))*tr, itr-1, ...
        pi_pk, tern(pi_pk<0.15,'PASS','FAIL'), pw_pk, tern(pw_pk<0.50,'PASS','FAIL')); %#ok<AGROW>
end

L{end+1} = '';
L{end+1} = 'MEASUREMENT ONLY -- candidate switches remain OFF (0) in the committed assignments.';
outfile = fullfile(outdir,'DIAG_DIALS.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin(L,'\n')); fclose(fid);
fprintf('diag_dials: report written to %s\n', outfile);

% ---------------- helpers ----------------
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
