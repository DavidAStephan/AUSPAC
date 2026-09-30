% pf_pv_validation.m -- PF-path validation of the 11 forward jumpers as discounted sums
% (register 1.-67; follows on 1.-66). Run from repo root: matlab -sd archive -batch "pf_pv_validation"
%
% WHAT THIS VALIDATES (and what it cannot). The scope (1.-65 §1) asserts the m=1 MCE
% recursions are exact FR-BDF eq (19)/(23) objects and the pv_* are exact discounted averages.
% A PF path exposes realized future values, so both claims become measurable:
%
%   Leg 1 (IDENTITY): for each jumper, this script INDEPENDENTLY reconstructs the recursion --
%   discount parameter and forcing composition hand-read from the cited au_pac.mod lines, NOT
%   parsed from the build -- and closes it against the solved path:
%       pv:  S_t = (1-b)*f_t + b*S_{t+1}         (seeded S_T = solved pv_T)
%       pac: S_t = b0*dz_t + (1-b0)*beta_pac*S_{t+1}
%   Machine-exact closure for all t proves the COMPILED equation is exactly this recursion with
%   exactly these named parameters and this forcing. A wrong discount, a wrong forcing leg, or
%   a drifted parameter shows up as a systematic gap. This is the non-tautological content: the
%   reconstruction here and the .mod are two independent encodings that must agree.
%
%   Leg 2 (TAIL): the pure truncated sum b0*sum_k ((1-b0)*beta)^k dz_{t+k} (resp.
%   (1-b)*sum b^k f) EXCLUDING the terminal term, vs the carried jumper -- measures how large
%   the discarded infinite tail is at T=400, i.e. how literally each jumper can be read as its
%   infinite discounted sum on this horizon. Reported, not walled (it is a property of the
%   horizon, not a correctness claim).
%
%   What it CANNOT detect: a forcing that is wrong in the same way in BOTH encodings (this
%   script copies the .mod's economic intent, it does not re-derive it from theory). The
%   family-form conformance of the recursion itself was adjudicated at the ECB-MC machinery
%   audit (2026-07-14, m=1 recursion vindicated) -- this script adds the numeric leg.
%
% Recursions validated (all REGIME=1 compiled forms, lines cited at the 1.-66 vintage):
%   pac_expectation_pac_c     = (1-b0_c) *beta_pac*E(+1) + b0_c *d(c_hat)     (:2125)
%   pac_expectation_pac_ih    = (1-b0_ih)*beta_pac*E(+1) + b0_ih*d(ih_hat)    (:2157)
%   pac_expectation_pac_pQ_nm = (1-b0_pQ)*beta_pac*E(+1) + b0_pQ*d(piQ_hat)   (:2205)
%   pac_expectation_pac_ib_nm = (1-b0_ib)*beta_pac*E(+1) + b0_ib*d(ib_hat)    (:2224)
%   pac_expectation_pac_n_nm  = (1-b0_n) *beta_pac*E(+1) + b0_n *d(n_hat)     (:2235)
%   pac_expectation_pac_ib_m  = (1-b0_ibm)*beta_pac*E(+1)+ b0_ibm*d(ib_m_hat) (:2393)
%   pv_yh        = (1-beta_c)  *(yh_ratio_hat)                        + beta_c  *pv(+1) (:2755)
%   pv_r_lh_gap  = (1-beta_c)  *((i_lh - pi_c) - pv_anchor_rlh - CONST)+ beta_c *pv(+1) (:2763)
%   pv_i         = (1-kappa_10)*(i_au - pv_anchor_i)                  + kappa_10*pv(+1) (:2827)
%   pv_i_uip     = (1-beta_uip)*((i_au-ibar)-(i_us-ibar_us) - pv_anchor_uip) + beta_uip*pv(+1) (:2866)
%   pv_u_gap_mce = (1-beta_w)  *(u_gap - pv_anchor_ugap)              + beta_w  *pv(+1) (:2695)
% All in DEVIATION space (linear recursions; SS constants cancel).
%
% R6: PF paths are scenario exhibits, never gate evidence. This script does not grade the
% MODEL against a PF path -- it grades the .mod's expectation ALGEBRA against an independent
% reconstruction, along a path both must agree on.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

fid = fopen('pf/pf_pv_validation_report.txt','w');
fprintf(fid, 'PF jumper validation run -- %s\n\n', datestr(now,'yyyy-mm-dd HH:MM'));

dynare au_pac.mod -DREGIME=1 -DPFMODE=1 nograph
ss = oo_.steady_state;
pget = @(n) M_.params(strcmp(M_.param_names, n));
vix  = @(n) find(strcmp(M_.endo_names, n));

% two paths: temporary monetary (E1) and permanent commodity-trend
ix_i  = find(strcmp(M_.exo_names,'eps_i'));
ix_tp = find(strcmp(M_.exo_names,'eps_tot_perm'));
[devE1,~,ok1,oo_] = pf_impulse(M_, options_, oo_, ss, ix_i, 1.00, 400);
[devP ,~,ok2,oo_] = pf_impulse(M_, options_, oo_, ss, ix_tp, 0.05, 400);
if ~(ok1 && ok2), fclose(fid); error('pf_pv_validation: PF solve failed'); end
paths = {devE1, 'E1 100bp eps_i'; devP, 'permanent eps_tot_perm'};

% ---- jumper table (independent reconstruction; see header for cited lines) ----
beta_pac = pget('beta_pac');
J = {};   % {jumper, decay b, kind, forcing-fn(dev)->1xT row}
addpac = @(nm, b0p, tgt) {nm, (1-pget(b0p))*beta_pac, 'pac', ...
    @(dev) pget(b0p) * diff([0 dev(vix(tgt),:)])};
J(end+1,:) = addpac('pac_expectation_pac_c',     'b0_c',  'c_hat');
J(end+1,:) = addpac('pac_expectation_pac_ih',    'b0_ih', 'ih_hat');
J(end+1,:) = addpac('pac_expectation_pac_pQ_nm', 'b0_pQ', 'piQ_hat');
J(end+1,:) = addpac('pac_expectation_pac_ib_nm', 'b0_ib', 'ib_hat');
J(end+1,:) = addpac('pac_expectation_pac_n_nm',  'b0_n',  'n_hat');
J(end+1,:) = addpac('pac_expectation_pac_ib_m',  'b0_ibm','ib_m_hat');
addpv = @(nm, bp, ffn) {nm, pget(bp), 'pv', @(dev) (1-pget(bp)) * ffn(dev)};
J(end+1,:) = addpv('pv_yh',       'beta_c',  @(dev) dev(vix('yh_ratio_hat'),:));
J(end+1,:) = addpv('pv_r_lh_gap', 'beta_c',  @(dev) dev(vix('i_lh'),:) - dev(vix('pi_c'),:) - dev(vix('pv_anchor_rlh'),:));
J(end+1,:) = addpv('pv_i',        'kappa_10',@(dev) dev(vix('i_au'),:) - dev(vix('pv_anchor_i'),:));
J(end+1,:) = addpv('pv_i_uip',    'beta_uip',@(dev) (dev(vix('i_au'),:) - dev(vix('ibar'),:)) - (dev(vix('i_us'),:) - dev(vix('ibar_us'),:)) - dev(vix('pv_anchor_uip'),:));
J(end+1,:) = addpv('pv_u_gap_mce','beta_w',  @(dev) dev(vix('u_gap'),:) - dev(vix('pv_anchor_ugap'),:));

allpass = true;
for p = 1:size(paths,1)
    dev = paths{p,1};
    T = size(dev,2);
    fprintf(fid, '== path: %s ==\n', paths{p,2});
    fprintf(fid, '%-26s %-4s %9s | %-13s | %-30s\n', 'jumper','kind','decay','Leg1 max|gap|','Leg2 tail: max@Q1-100 / @Q250');
    for j = 1:size(J,1)
        [nm, b, kind, ffn] = J{j,:};
        y = dev(vix(nm),:);            % solved jumper path (deviation)
        f = ffn(dev);                  % reconstructed weighted forcing, 1xT
        % Leg 1: backward identity closure seeded at the solved terminal value
        S = zeros(1,T); S(T) = y(T);
        for t = T-1:-1:1, S(t) = f(t) + b*S(t+1); end
        g1 = max(abs(S(1:T-1) - y(1:T-1)));
        sc = max(max(abs(y)), 1e-12);
        % Leg 2: pure truncated sum (no terminal term)
        Z = zeros(1,T); Z(T) = f(T);
        for t = T-1:-1:1, Z(t) = f(t) + b*Z(t+1); end
        tail100 = max(abs(Z(1:100) - y(1:100)));
        tail250 = abs(Z(250) - y(250));
        ok = g1 <= max(1e-8, 1e-8*sc);
        allpass = allpass && ok;
        fprintf(fid, '%-26s %-4s %9.6f | %11.3e %s | %11.3e / %11.3e\n', nm, kind, b, g1, tern(ok,'PASS','FAIL'), tail100, tail250);
    end
    fprintf(fid, '\n');
end

fprintf(fid, 'Leg 1 PASS = the compiled equation IS the reconstructed recursion (discount +\n');
fprintf(fid, 'forcing + parameter values), closed to machine precision along the realized path.\n');
fprintf(fid, 'Leg 2 is the discarded infinite-sum tail at T=400 (property of the horizon).\n');
if allpass
    fprintf(fid, 'ALL JUMPER VALIDATIONS PASS\n');
    fclose(fid); fprintf('ALL JUMPER VALIDATIONS PASS\n');
else
    fclose(fid); error('pf_pv_validation: at least one Leg-1 identity FAILED -- see pf/pf_pv_validation_report.txt');
end

function s = tern(c,a,b)
    if c, s = a; else, s = b; end
end
