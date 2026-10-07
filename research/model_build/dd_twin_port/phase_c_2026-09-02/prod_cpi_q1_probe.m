% prod_cpi_q1_probe — WHERE DOES PRODUCTION'S +0.1965 CPI SPIKE AT Q1 COME FROM?
%
% Register §1.-269/-270 measured that the certified eps_tot_perm CPI response is a ONE-QUARTER
% POSITIVE SPIKE (+0.196527 @Q1, +0.0381 @Q2, then NEGATIVE from Q3), and that the auspac misses
% the impulse. §1.-270(6) recorded plainly that the spike had NOT been traced to any channel.
% This traces it, by DECOMPOSING production's own pi_c equation at Q1 from a production run.
%
% ⛔ READ-ONLY WITH RESPECT TO dynare/. It COMPILES and SIMULATES au_pac.mod (which the gate
% battery does routinely) and writes NOTHING into dynare/ except the preprocessor's own build
% artefacts. It edits no production file. Its report lands in research/.
% ⚠ It normalises exactly as research/comparators/standard_shocks_2026-08-19/standard_shocks_run.m does --
% pcombar -> +10.00 at Q399 -- so every number here is directly comparable with the certified
% CSV that the parity battery scores against. The normalisation is COPIED, not re-derived.
%
% Invoke from the repo root:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "addpath('../research/model_build/dd_twin_port/phase_c_2026-09-02'); prod_cpi_q1_probe"
% ⚠ Judge by the report token, never the exit code (§1.-66).

here = fileparts(mfilename('fullpath'));
rep  = fullfile(here, 'prod_cpi_q1_probe_report.txt');
fid  = fopen(rep, 'w'); frep = @(varargin) fprintf(fid, varargin{:});

frep('PRODUCTION CPI-SPIKE PROBE — where does +0.1965 @Q1 come from? (register §1.-269/-270)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep(['\n⛔ READ-ONLY w.r.t. dynare/: compiles and simulates au_pac.mod (as the gates do) and\n' ...
      'edits no production file. Normalisation COPIED from standard_shocks_run.m (pcombar ->\n' ...
      '+10.00 at Q399), so every number is comparable with the certified CSV.\n']);

% ⚠ Dynare is NOT on the MATLAB path (CLAUDE.md): every script adds it itself.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')");
evalin('base', 'dynare au_pac.mod -DREGIME=0 nograph noclearall');
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
frep('\nBUILD: REGIME=0, endo %d, exo %d, param %d\n', M_.endo_nbr, M_.exo_nbr, M_.param_nbr);

T = 400; dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);
gi = @(n) find(strcmp(endo,n));
pn = cellstr(M_.param_names);
pv = @(n) M_.params(strcmp(pn,n));

j = find(strcmp(exo,'eps_tot_perm'));
assert(~isempty(j), 'prod_cpi_q1_probe: eps_tot_perm not in the exo list');
Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;
Y(iv,1) = dr.ghu*u;
for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
base  = Y(gi('pcom_bar'),399);            % the certified normalisation, copied
scale = 10.00/base; Y = Y*scale;
frep('NORMALISED: pcom_bar @Q399 -> +10.00 (raw base %.6g, scale %.6g)\n', base, scale);

% ---- the pi_c decomposition, term by term, from au_pac.mod:3063 -----------------------------
g   = @(n,t) Y(gi(n),t);
rho = pv('rho_pc'); om = pv('omega_pc'); wnm = pv('w_c_nm_core'); wnmk = pv('w_c_nmk_core');
becm= pv('b_ECM_pc'); agst = pv('alpha_GST');
frep('\nPARAMETERS: rho_pc %.4f | omega_pc %.4f | w_c_nm_core %.4f | w_c_nmk_core %.4f | b_ECM_pc %.4f\n', ...
     rho, om, wnm, wnmk, becm);

frep('\n================================================================================\n');
frep('pi_c DECOMPOSED AT Q1..Q4 (au_pac.mod:3063). Each column SUMS to pi_c.\n');
frep('================================================================================\n');
frep('%-34s%10s%10s%10s%10s\n','term','Q1','Q2','Q3','Q4');
lab = {'rho_pc*pi_c(-1)', 'domestic: (1-rho)(1-om)w_nm*dpQ_nm', 'govt: (1-rho)(1-om)w_nmk*pi_g', ...
       'import: (1-rho)*om*pi_m_ne', 'EC: b_ECM_pc*(p_C_star-p_C)(-1)', 'GST: alpha_GST*tau_GST_gap'};
V = zeros(6,4);
for t = 1:4
    pcm1 = 0; if t>1, pcm1 = g('pi_c',t-1); end
    dpq  = g('pQ_level_nm',t) - ((t>1)*g('pQ_level_nm',max(t-1,1)));
    ecl  = 0; if t>1, ecl = g('p_C_star_level',t-1) - g('p_C_level',t-1); end
    V(:,t) = [ rho*pcm1
               (1-rho)*(1-om)*wnm *dpq
               (1-rho)*(1-om)*wnmk*g('pi_g',t)
               (1-rho)*om        *g('pi_m_ne',t)
               becm*ecl
               agst*g('tau_GST_gap',t) ];
end
for i = 1:6, frep('%-34s%10.4f%10.4f%10.4f%10.4f\n', lab{i}, V(i,1),V(i,2),V(i,3),V(i,4)); end
frep('%-34s%10.4f%10.4f%10.4f%10.4f\n','SUM of terms', sum(V,1));
frep('%-34s%10.4f%10.4f%10.4f%10.4f\n','pi_c ACTUAL (the model''s own)', ...
     g('pi_c',1),g('pi_c',2),g('pi_c',3),g('pi_c',4));
resid = sum(V,1) - [g('pi_c',1) g('pi_c',2) g('pi_c',3) g('pi_c',4)];
frep('%-34s%10.2e%10.2e%10.2e%10.2e\n','decomposition residual', resid);
frep(['\n⚠ THE RESIDUAL IS THE CONTROL. If the six terms do not sum to pi_c, this decomposition\n' ...
      'is not production''s equation and nothing below it may be quoted.\n']);

% ---- the drivers behind the dominant term ---------------------------------------------------
frep('\n================================================================================\n');
frep('THE OBJECTS BEHIND IT (deviation levels, and the SPIKE objects'' own differences)\n');
frep('================================================================================\n');
nm2 = {'pi_c','piQ','piQ_dom','pi_Q_m','pi_m_ne','pcm_aud_level','e_level','pcm_f_level','s_bar','pQ_level','pQ_level_nm','dln_uc_k','dln_ulc','yhat_nm_dem','pcom_bar'};
frep('%-16s%10s%10s%10s%10s%10s%10s\n','object','Q1','Q2','Q3','Q4','Q8','Q20');
for i = 1:numel(nm2)
    if isempty(gi(nm2{i})), frep('%-16s  ABSENT\n', nm2{i}); continue, end
    frep('%-16s%10.4f%10.4f%10.4f%10.4f%10.4f%10.4f\n', nm2{i}, ...
         g(nm2{i},1),g(nm2{i},2),g(nm2{i},3),g(nm2{i},4),g(nm2{i},8),g(nm2{i},20));
end
frep('\nFIRST DIFFERENCES of the level objects (a LEVEL that jumps is a rate that spikes):\n');
for nmd = {'pQ_level_nm','pQ_level','pcm_aud_level','e_level','p_Qm_level'}
    if isempty(gi(nmd{1})), continue, end
    d = [g(nmd{1},1), g(nmd{1},2)-g(nmd{1},1), g(nmd{1},3)-g(nmd{1},2), g(nmd{1},4)-g(nmd{1},3)];
    frep('  d(%-14s)%10.4f%10.4f%10.4f%10.4f\n', nmd{1}, d);
end

% ---- and pQ_level_nm's OWN contemporaneous terms, if it is the dominant one ------------------
frep('\n================================================================================\n');
frep('pQ_level_nm''s CONTEMPORANEOUS legs at Q1 (au_pac.mod:2211) -- what can jump on impact\n');
frep('================================================================================\n');
for c = {'b2_pQ','gamma_ulc_nm','gamma_uck_nm','w_qn_nm','theta_rer'}
    frep('  %-14s = %+.6f\n', c{1}, pv(c{1}));
end
frep('  yhat_nm_dem @Q1 = %+.6f  ->  (yhat_nm_dem/w_qn_nm)*b2_pQ = %+.6f\n', ...
     g('yhat_nm_dem',1), (g('yhat_nm_dem',1)/pv('w_qn_nm'))*pv('b2_pQ'));
frep('  dln_ulc     @Q1 = %+.6f  ->  gamma_ulc_nm*(dln_ulc - pibar_au) = %+.6f\n', ...
     g('dln_ulc',1), pv('gamma_ulc_nm')*(g('dln_ulc',1) - g('pibar_au',1)));
frep('  dln_uc_k    @Q1 = %+.6f  ->  gamma_uck_nm*dln_uc_k = %+.6f\n', ...
     g('dln_uc_k',1), pv('gamma_uck_nm')*g('dln_uc_k',1));


% ---- ⭐⭐⭐ THE CERTIFIED LEG IS pi_au, NOT pi_c, AND THEY ARE DIFFERENT OBJECTS ---------------
% make_shock_csvs.m:22 defines cpi_inflation_qtr_pp as `pi_au, %/q`. au_pac.mod:2293 makes pi_au
% a FOUR-COMPONENT structural aggregate (food / energy / rent / core), while the auspac's AU_CPI
% is modelled on pi_c (:3063) -- rho, an omega import weight, VA and govt weights, plus GST.
% ⇒ decompose pi_au too, or the whole comparison rests on an object nobody checked.
frep('\n================================================================================\n');
frep('pi_au DECOMPOSED AT Q1..Q4 (au_pac.mod:2293) -- THE CERTIFIED LEG''S OWN OBJECT\n');
frep('================================================================================\n');
wf = pv('w_cpi_food'); we = pv('w_cpi_energy'); wr = pv('w_cpi_rent');
frep('  w_cpi_food %.4f | w_cpi_energy %.4f | w_cpi_rent %.4f | core %.4f\n', wf, we, wr, 1-wf-we-wr);
lab2 = {'food:   w_food*pi_au_food','energy: w_energy*pi_au_energy', ...
        'rent:   w_rent*(pibar_au+pi_Q_dw)','core:   (1-w..)*pi_au_core'};
V2 = zeros(4,4);
for t = 1:4
    V2(:,t) = [ wf*g('pi_au_food',t)
                we*g('pi_au_energy',t)
                wr*(g('pibar_au',t) + g('pi_Q_dw',t))
                (1-wf-we-wr)*g('pi_au_core',t) ];
end
frep('%-34s%10s%10s%10s%10s\n','term','Q1','Q2','Q3','Q4');
for i = 1:4, frep('%-34s%10.4f%10.4f%10.4f%10.4f\n', lab2{i}, V2(i,1),V2(i,2),V2(i,3),V2(i,4)); end
frep('%-34s%10.4f%10.4f%10.4f%10.4f\n','SUM of terms', sum(V2,1));
frep('%-34s%10.4f%10.4f%10.4f%10.4f\n','pi_au ACTUAL (the CERTIFIED leg)', ...
     g('pi_au',1),g('pi_au',2),g('pi_au',3),g('pi_au',4));
r2 = sum(V2,1) - [g('pi_au',1) g('pi_au',2) g('pi_au',3) g('pi_au',4)];
frep('%-34s%10.2e%10.2e%10.2e%10.2e\n','decomposition residual', r2);
frep('%-34s%10.4f%10.4f%10.4f%10.4f\n','pi_c   (what the AUSPAC models)', ...
     g('pi_c',1),g('pi_c',2),g('pi_c',3),g('pi_c',4));
frep(['\n⛔⛔ READ THE LAST TWO ROWS TOGETHER. pi_au is the CERTIFIED leg; pi_c is the equation\n' ...
      'the auspac''s AU_CPI is modelled on. If they differ in SIGN at Q1 they are different\n' ...
      'objects, and the parity leg has been comparing the auspac''s pi_c-shaped CPI against\n' ...
      'production''s pi_au all along.\n']);
frep('\nCOMPONENT DRIVERS at Q1..Q4:\n');
for n3 = {'pi_au_food','pi_au_energy','pi_au_core','pi_Q_dw','p_fuel_aud_level','p_oil_aud_level'}
    if isempty(gi(n3{1})), frep('  %-18s ABSENT\n', n3{1}); continue, end
    frep('  %-18s%10.4f%10.4f%10.4f%10.4f\n', n3{1}, g(n3{1},1),g(n3{1},2),g(n3{1},3),g(n3{1},4));
end

frep('\nPRODUCTION CPI-SPIKE PROBE: COMPLETE\n');
fclose(fid);
type(rep);
