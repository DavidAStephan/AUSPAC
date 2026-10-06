% diag_mcyc.m -- theta=0 closure investigation, MEASUREMENT PASS 3 (2026-08-08).
% The remaining wall from pass 2: full-MCE pi_au 0.1704 at chi_i10y_u=0.55 vs the 0.15
% bound (and chi=0.55 breaks R0 nonmon reversion). This pass grids the THIRD family
% device -- chi_m_cyc, PEER-B's cyclical import leakage (tradeblock:217) -- jointly with
% chi_i10y_u, at the closure vector kappa_xq=0.24 / rho_wdrcap=0.90 / chi_wdrcap=1 /
% theta_rer_com=0.214:
%   PANEL F (R1 full-MCE): (chi_i10y_u x chi_m_cyc) -> pi_au / pi_w / determinacy
%   PANEL G (R0): same grid -> eps_i trough, pi peaks, FULL nonmon verdict,
%                 C21-style overshoot (max_pos_after20 < 0.25), spectrum
% Run: matlab -sd dynare -batch "addpath('../research/model_build/ll_production/theta_zero_closure_2026-08-08'); diag_mcyc"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
outdir = fileparts(mfilename('fullpath'));
L = {};
L{end+1} = '===== THETA=0 CLOSURE DIAG PASS 3: chi_m_cyc x chi_i10y_u =====';
KAP = 0.24; RHO = 0.90; TRC = 0.214;
cg = [0.20 0.35];
mg = [0 0.25 0.50 0.75 1.00];

% ---------------- REGIME=1 (full-MCE) ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=1 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end
set_closure(KAP, RHO, TRC);
L{end+1} = '';
L{end+1} = '---- PANEL F (R1 full-MCE): pi_au bound 0.15, pi_w bound 0.50 ----';
for a = 1:numel(cg)
    for b = 1:numel(mg)
        set_param_value('chi_i10y_u', cg(a)); set_param_value('chi_m_cyc', mg(b));
        [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
        if info(1)~=0, L{end+1}=sprintf('  chi_i=%.2f chi_m=%.2f UNSOLVED info=%d',cg(a),mg(b),info(1)); continue; end
        ev = dr.eigval; ev = ev(isfinite(ev));
        nexp = sum(abs(ev) > 1+1e-6); det_ok = (nexp == M_.nsfwrd);
        [T,R] = deal_TR(dr, M_, n, ne);
        Y = irf_of(T, R, M_, 'eps_i', 0.25, 400, n);
        ya = 100*Y(rowof(M_,'yhat_au'),:); pa = Y(rowof(M_,'pi_au'),:); pwv = Y(rowof(M_,'pi_w'),:);
        [tr,itr] = max(abs(ya)); pi_pk = max(abs(pa)); pw_pk = max(abs(pwv));
        rev = abs(ya(end)) < 0.10*max(abs(ya(1:41)));
        L{end+1} = sprintf('  chi_i=%.2f chi_m=%.2f  det=%s  yhat %+8.4f @Q%-3d  pi_au %6.4f %s  pi_w %6.4f %s  rev=%d', ...
            cg(a), mg(b), tern(det_ok,'OK','**NO**'), sign(ya(itr))*tr, itr-1, ...
            pi_pk, tern(pi_pk<0.15,'PASS','FAIL'), pw_pk, tern(pw_pk<0.50,'PASS','FAIL'), rev); %#ok<AGROW>
    end
end

% ---------------- REGIME=0 ----------------
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium)
    options_.qz_criterium = 1.000001;
end
set_closure(KAP, RHO, TRC);
NM = {'eps_g',0.01; 'eps_pcom',10.0; 'eps_q',0.01; 'eps_q_us',0.01; 'eps_wdr',0.01; 'eps_tot_perm',10.0};
L{end+1} = '';
L{end+1} = '---- PANEL G (R0): nonmon verdict + eps_i + C21-style overshoot (<0.25) ----';
for a = 1:numel(cg)
    for b = 1:numel(mg)
        set_param_value('chi_i10y_u', cg(a)); set_param_value('chi_m_cyc', mg(b));
        [dr,info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
        if info(1)~=0, L{end+1}=sprintf('  chi_i=%.2f chi_m=%.2f UNSOLVED info=%d',cg(a),mg(b),info(1)); continue; end
        [T,R] = deal_TR(dr, M_, n, ne);
        Y = irf_of(T, R, M_, 'eps_i', 0.25, 400, n);
        ya = 100*Y(rowof(M_,'yhat_au'),:); pa = Y(rowof(M_,'pi_au'),:);
        [tr,itr] = max(abs(ya)); pi_pk = max(abs(pa));
        hump = max([ya(21:400), 0]);
        rev = abs(ya(end)) < 0.10*max(abs(ya(1:41)));
        nonok = true; fails = '';
        for k = 1:size(NM,1)
            [pk1,e1,r1] = shock_metrics(dr, M_, NM{k,1}, NM{k,2}, 'yhat_au', 400);
            [pk2,e2,r2] = shock_metrics(dr, M_, NM{k,1}, NM{k,2}, 's_gap', 400);
            okk = (abs(pk1)<2.0) && (r1<0.10 || abs(pk1)<1e-9) && (abs(pk2)<6.0) && (r2<0.10 || abs(pk2)<1e-9);
            if ~okk, nonok=false; fails=[fails ' ' NM{k,1}]; end %#ok<AGROW>
        end
        ev = dr.eigval; ev = ev(isfinite(ev));
        ncplx = sum(abs(imag(ev))>1e-8 & abs(ev)>0.9)/2;
        L{end+1} = sprintf('  chi_i=%.2f chi_m=%.2f  eps_i: trough %+8.4f @Q%-3d pi_au %6.4f hump %6.4f %s rev=%d  nonmon=%s  nCplx>.9=%.1f', ...
            cg(a), mg(b), sign(ya(itr))*tr, itr-1, pi_pk, hump, tern(hump<0.25,'OK','**HUMP**'), rev, ...
            tern(nonok,'PASS',['FAIL:' fails]), ncplx); %#ok<AGROW>
    end
end

L{end+1} = '';
L{end+1} = 'MEASUREMENT ONLY -- all candidate switches remain OFF in the committed assignments.';
outfile = fullfile(outdir,'DIAG_MCYC.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin(L,'\n')); fclose(fid);
fprintf('diag_mcyc: report written to %s\n', outfile);

function set_closure(KAP, RHO, TRC)
set_param_value('theta_dem',0); set_param_value('theta_dem_nmk',0);
set_param_value('chi_wdrcap',1); set_param_value('rho_wdrcap',RHO);
set_param_value('kappa_xq',KAP); set_param_value('theta_rer_com',TRC);
end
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
