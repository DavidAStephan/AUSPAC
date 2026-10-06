% floor_diag2 — PASS 30 AFTERMATH, second cut. floor_diag's levels residual was a CONSTANT
% 6.4529e-03 (max == median to five figures), which is not a solver floor at all: it is the
% CARRIED HOST RESIDUAL res_AU_HH_COR, live since §1.-118 made res_carry='hosts'/12 the
% twin_baseline default, and omitted from that diagnostic because the argument for omitting it
% ("it cancels in the difference") is true of the DIFFERENCE and was applied to the LEVEL.
% ⚠ MY OWN §1.-107 CLASS, one level down: a term dropped for a reason that holds elsewhere.
%
% This cut measures the object the recursion actually uses: the SHOCK-DIFFERENCED host residual,
% evaluated POINTWISE on the simulated path. If the pointwise residual is at ~1e-10 and the
% recursion's PROPAGATED error is a small multiple of it, the enumeration is exact and K1's wall
% was set below a floor that belongs to the SIMULATION, not to the probe.
assert(isfile(fullfile(pwd,'consumption_joint.mod')));
root = fileparts(pwd); repo = fileparts(root);
out = fullfile(repo,'research','dd_twin_finish_2026-08-23','floor_diag2.txt');
fid = fopen(out,'w'); f = @(varargin) fprintf(fid,varargin{:});
f('PASS 30 AFTERMATH, CUT 2 — the DIFFERENCED pointwise residual, which is what the\n');
f('recursion propagates. run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 60;
[init, innov0, exon, last] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
X1 = innov0.data; ix = strcmp(exon,'res_AU_I_GAP'); X1(1,ix) = X1(1,ix) + 0.25;
sim1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
rng = (last+1):(last+T);
D  = @(v) sim1.(v)(rng).data - sim0.(v)(rng).data;
DL = @(v) 100*(log(sim1.(v)(rng).data) - log(sim0.(v)(rng).data));
lag1 = @(x) [0; x(1:end-1)];

% ---- STEP 1: confirm the constant WAS res_AU_HH_COR, by reading it rather than assuming.
rr = innov0.res_AU_HH_COR.data;
f('STEP 1 — the constant identified, READ not assumed:\n');
f('  res_AU_HH_COR on the projection: min %.6e  max %.6e  (constant : %s)\n', ...
  min(rr), max(rr), string(max(rr)-min(rr) < 1e-14));
f('  floor_diag''s unexplained levels residual was 6.4529e-03. Match : %s\n\n', ...
  string(abs(max(rr) - 6.4529e-03) < 1e-6));

% ---- STEP 2: the DIFFERENCED pointwise residual, per leg.
legs = { 'consumption','AU_HH_COR','AU_HH_TARGET','au_ecm_pac_consumption','au_hh_cor_pac_L1'; ...
         'business inv','AU_IB_NM','AU_IB_NM_TARGET','au_ecm_pac_binv','au_ib_nm_pac_L1'; ...
         'dwelling','AU_IH','AU_IH_TARGET','au_ecm_pac_ih','au_ih_pac_L1'; ...
         'prices','AU_PQ','AU_PQ_TARGET','au_ecm_pac_pq','au_pq_pac_L1'};
F = cell(4,1);
F{1} = @() D('pe_ocor') + pval('pac_consumption_component1_pac_growth_neutrality_correction')*lag1(D('AU_HH_OCOR_L')-lag1(D('AU_HH_OCOR_L'))) ...
     + pval('a_c_i')*D('pe_i_gap') + pval('a_c_pi')*D('pe_pi_gap') + pval('a_c_pv_yh')*D('pe_yh') ...
     + pval('a_c_pv_ygap')*D('pe_c_ygap') + pval('a_c_pv_ugap')*D('pe_c_ugap');
F{2} = @() D('pe_ibnm_o') + pval('pac_binv_component1_pac_growth_neutrality_correction')*lag1(D('AU_IB_NM_O')-lag1(D('AU_IB_NM_O'))) ...
     + pval('sigma_nm_w')*D('pe_rkb') + pval('au_binv_ygap')*lag1(D('AU_Y_GAP')-lag1(D('AU_Y_GAP')));
F{3} = @() D('pe_ih_o') + pval('pac_ih_component1_pac_growth_neutrality_correction')*lag1(D('AU_IH_O')-lag1(D('AU_IH_O'))) ...
     + pval('a_ih_uc_w')*D('pe_ih_igap') + pval('a_ih_hd_w')*D('pe_ih_hd') ...
     + pval('au_ih_dy')*(DL('AU_YER')-lag1(DL('AU_YER')))/100;
F{4} = @() D('pe_pq_o') + pval('pac_pq_component1_pac_growth_neutrality_correction')*lag1(D('AU_PQ_O')-lag1(D('AU_PQ_O'))) ...
     + pval('a_pQ_w_w')*D('pe_pq_piw') + pval('a_pQ_i_w')*D('pe_pq_igap') + pval('a_pQ_y_w')*D('pe_pq_ygap') ...
     + pval('a_pQ_pi_w')*D('pe_pq_pigap') + pval('a_pQ_u_w')*D('pe_pq_ugap') ...
     + pval('au_pq_ulc_sr')*((DL('AU_COE')-DL('AU_YER'))-lag1(DL('AU_COE')-DL('AU_YER')))/100;

f('STEP 2 — the DIFFERENCED POINTWISE residual (log units), the per-quarter error the\n');
f('recursion propagates, beside the PROPAGATED error PASS 30 reported:\n\n');
f('  %-14s %14s %14s %14s %10s\n','leg','pointwise max','propagated','ratio','peak Q ok');
for i = 1:4
    y   = DL(legs{i,2})/100;            % log units
    tau = D(legs{i,3});
    r   = F{i}();
    lhs = y - lag1(y);
    rhs = pval(legs{i,4})*(lag1(tau) - lag1(y)) + pval(legs{i,5})*(lag1(y) - lag1(lag1(y))) + r;
    pw  = max(abs(lhs - rhs));
    % propagate: same recursion PASS 30 ran, in log units
    yy = zeros(T,1);
    for t = 1:T
        ym1 = 0; ym2 = 0; tm1 = 0;
        if t>=2, ym1 = yy(t-1); tm1 = tau(t-1); end
        if t>=3, ym2 = yy(t-2); end
        yy(t) = ym1 + pval(legs{i,4})*(tm1-ym1) + pval(legs{i,5})*(ym1-ym2) + r(t);
    end
    prop = max(abs(yy - y));
    [~,qa] = max(abs(yy)); [~,qb] = max(abs(y));
    f('  %-14s %14.4e %14.4e %14.1f %10s\n', legs{i,1}, pw, prop, prop/pw, string(qa==qb));
end

f('\n  ⭑ READ THIS AS: pointwise = the per-quarter residual the SIMULATION leaves in the host\n');
f('    equation. propagated = what PASS 30''s recursion accumulated. If the ratio is O(10-1000)\n');
f('    the recursion is faithfully carrying the SIMULATION''s own floor forward, and no\n');
f('    enumeration can beat it. If the pointwise residual is itself ~1e-3, a term is MISSING.\n');

f('\nSTEP 3 — DROP-ONE-TERM CONTROL on the DIFFERENCED pointwise residual, consumption.\n');
f('A term that genuinely belongs makes the residual ORDERS worse when removed. This is the\n');
f('control that cannot be tuned: it is a COMPARISON, not a tolerance.\n\n');
y = DL('AU_HH_COR')/100; tau = D('AU_HH_TARGET');
base = (y - lag1(y)) - pval('au_ecm_pac_consumption')*(lag1(tau)-lag1(y)) ...
       - pval('au_hh_cor_pac_L1')*(lag1(y)-lag1(lag1(y))) - F{1}();
tm = {'pe_ocor', D('pe_ocor'); ...
      'GN*diff(AU_HH_OCOR_L(-1))', pval('pac_consumption_component1_pac_growth_neutrality_correction')*lag1(D('AU_HH_OCOR_L')-lag1(D('AU_HH_OCOR_L'))); ...
      'a_c_i*pe_i_gap', pval('a_c_i')*D('pe_i_gap'); ...
      'a_c_pi*pe_pi_gap', pval('a_c_pi')*D('pe_pi_gap'); ...
      'a_c_pv_yh*pe_yh', pval('a_c_pv_yh')*D('pe_yh'); ...
      'a_c_pv_ygap*pe_c_ygap', pval('a_c_pv_ygap')*D('pe_c_ygap'); ...
      'a_c_pv_ugap*pe_c_ugap', pval('a_c_pv_ugap')*D('pe_c_ugap'); ...
      'the EC term itself', -pval('au_ecm_pac_consumption')*(lag1(tau)-lag1(y)); ...
      'the AR term itself', -pval('au_hh_cor_pac_L1')*(lag1(y)-lag1(lag1(y)))};
f('  %-30s %14s %12s\n','term dropped','max|resid|','x full');
f('  %-30s %14.4e %12s\n','(none — full enumeration)', max(abs(base)), '1');
for k = 1:size(tm,1)
    f('  %-30s %14.4e %12.1f\n', tm{k,1}, max(abs(base + tm{k,2})), max(abs(base+tm{k,2}))/max(abs(base)));
end
f('\nFLOOR DIAG 2: DONE\n');
fclose(fid); fprintf('floor_diag2: wrote %s\n', out);
