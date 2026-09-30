% fx_sign_decomp.m -- decompose the monetary s_gap IRF into its UIP right-hand-side legs.
%
% WHY. The `fx_ok` leg of check_bk_var/check_bk asserts s_gap peak < 0 on a 100bp
% tightening, where the peak is max|s_gap| over 200 quarters. Register §1.-33 and the
% kappa_pi_belief investigation both record that the response is TWO-PHASE -- an early
% appreciation around Q7 and a later depreciation hump around Q20 -- so "the peak" reports
% which phase dominates rather than the sign of the monetary FX response as normally
% understood. This script measures the two phases separately and attributes each to the
% s_gap equation's own terms, so the question "is the late hump a belief-block artefact or a
% live stock-adjustment channel?" can be answered from the model rather than assumed.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "fx_sign_decomp"
% Writes diagnostics/fx_sign_decomp_report.txt.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;

yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:,        1 :   n);
J0  = g1(:,    n + 1 : 2*n);
Jp1 = g1(:,  2*n + 1 : 3*n);
Jexo= g1(:,  3*n + 1 : 3*n + ne);
assert(max(abs(Jp1(:))) < 1e-10, 'fx_sign_decomp: REGIME=0 must be purely backward');
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);

% --- 100bp eps_i monetary IRF, same normalisation as check_bk_var ---
H = 200; stdv = sqrt(diag(M_.Sigma_e));
ji = find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25 / stdv(ji);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:);
pv = @(nm) M_.params(find(strcmp(M_.param_names,nm),1));

sgap = gv('s_gap')*100;     % percent (fraction class x100)

% --- the two phases, measured separately ---------------------------------------------
% Phase A = the appreciation phase (the trough), Phase B = the depreciation phase (the peak).
[trough, tq] = min(sgap);
[hump,   hq] = max(sgap);
[~, aq] = max(abs(sgap));          % what fx_ok actually reports
impact  = sgap(1);
first_sign_change = find(sign(sgap(2:end)) ~= sign(sgap(1)), 1) + 1;

% --- attribute the s_gap equation term by term ----------------------------------------
% s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap - pi_us_gap)
%         - beta_s_tot*pcom_gap
%         - alpha_s_rlong*( ((i_10y_eh(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au))
%                          -((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) )
%         - alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1)) + eps_s
% Everything is in DEVIATION from steady state, so the constants (i_ss, tp_ss, ...) drop out
% and each leg below is the deviation contribution.
lag = @(v) [0 v(1:end-1)];

t_persist = pv('rho_s')        * lag(gv('s_gap'));
t_uip     = -pv('alpha_s_uip') * gv('pv_i_uip');
t_pi      =  pv('alpha_s_pi')  * (gv('pi_au_gap') - gv('pi_us_gap'));
t_pcom    = -pv('beta_s_tot')  * gv('pcom_gap');
t_rlong   = -pv('alpha_s_rlong') * ( (lag(gv('i_10y_eh')) - lag(gv('pi_c'))) ...
                                   - (lag(gv('ibar_us')) + lag(gv('ustp_gap')) - lag(gv('pi_us'))) );
t_nfa     = -pv('alpha_s_nfa') * (lag(gv('nfa_gdp')) - lag(gv('nfa_bar')));

terms  = {t_persist, t_uip, t_pi, t_pcom, t_rlong, t_nfa};
tnames = {'rho_s*s_gap(-1)', '-alpha_s_uip*pv_i_uip', 'alpha_s_pi*(pi_au_gap-pi_us_gap)', ...
          '-beta_s_tot*pcom_gap', '-alpha_s_rlong*(real long differential)', ...
          '-alpha_s_nfa*(nfa_gdp-nfa_bar)'};
recon  = zeros(1,H); for k = 1:numel(terms), recon = recon + terms{k}; end
resid  = max(abs(recon - gv('s_gap')));

% --- NEW-INFORMATION form: strip the rho_s carry so the legs are comparable ------------
% s_gap(t) = sum_{j>=0} rho_s^j * newinfo(t-j), newinfo = everything except rho_s*s_gap(-1).
% Cumulating each leg's own rho_s-geometric convolution attributes the LEVEL of s_gap at any
% horizon to the legs that produced it, which the raw per-period terms above do not.
conv_rho = @(v) filter(1, [1 -pv('rho_s')], v);
c_uip   = conv_rho(t_uip)  *100;
c_pi    = conv_rho(t_pi)   *100;
c_pcom  = conv_rho(t_pcom) *100;
c_rlong = conv_rho(t_rlong)*100;
c_nfa   = conv_rho(t_nfa)  *100;
c_eps   = conv_rho([R(find(strcmp(M_.endo_names,'s_gap'),1),ji)*stdv(ji)*sc zeros(1,H-1)])*100;
c_all   = c_uip + c_pi + c_pcom + c_rlong + c_nfa + c_eps;
cresid  = max(abs(c_all - sgap));

% --- pv_i_uip itself, and its own two phases -------------------------------------------
pvu = gv('pv_i_uip');
[pv_min, pvmq] = min(pvu); [pv_max, pvxq] = max(pvu);
pv_first_neg = find(pvu < 0, 1);

fid = fopen(fullfile(fileparts(mfilename('fullpath')), 'fx_sign_decomp_report.txt'), 'w');
p = @(varargin) fprintf(fid, varargin{:});
p('fx_sign_decomp -- monetary (100bp eps_i) s_gap IRF, REGIME=0, decomposed by UIP leg\n');
p('generated by archive/diagnostics/fx_sign_decomp.m; s_gap<0 = APPRECIATION\n');
p('=====================================================================================\n\n');

p('PHASES OF THE s_gap RESPONSE (percent)\n');
p('  impact  Q1                    : %+.4f\n', impact);
p('  appreciation trough           : %+.4f @Q%d\n', trough, tq);
p('  depreciation hump             : %+.4f @Q%d\n', hump, hq);
p('  |peak| (what fx_ok reports)   : %+.4f @Q%d\n', sgap(aq), aq);
if ~isempty(first_sign_change)
    p('  first sign change             : Q%d\n', first_sign_change);
else
    p('  first sign change             : none in %dq\n', H);
end
p('  s_gap @Q4 / Q8 / Q12 / Q20 / Q40 : %+.4f %+.4f %+.4f %+.4f %+.4f\n\n', ...
    sgap(4), sgap(8), sgap(12), sgap(20), sgap(40));

p('pv_i_uip (the expected-policy-path PV the UIP leg reads)\n');
p('  Q1 %+.6f | min %+.6f @Q%d | max %+.6f @Q%d | cum 16q %+.6f | cum 40q %+.6f\n', ...
    pvu(1), pv_min, pvmq, pv_max, pvxq, sum(pvu(1:16)), sum(pvu(1:40)));
if isempty(pv_first_neg)
    p('  pv_i_uip never turns negative in %dq -- the late s_gap hump is NOT a belief-block sign flip.\n\n', H);
else
    p('  pv_i_uip first turns negative at Q%d.\n\n', pv_first_neg);
end

p('LEVEL ATTRIBUTION (each leg convolved with the rho_s carry; sums to s_gap)\n');
p('reconstruction residual: per-period %.3e, level %.3e\n', resid, cresid);
hs = [1 4 7 8 12 16 20 28 40];
p('  %-42s', 'quarter'); p(' %9d', hs); p('\n');
rows = {c_eps, c_uip, c_pi, c_pcom, c_rlong, c_nfa};
rn   = {'eps_s impact (none for eps_i)', '-alpha_s_uip*pv_i_uip', ...
        'alpha_s_pi*(pi_au_gap-pi_us_gap)', '-beta_s_tot*pcom_gap', ...
        '-alpha_s_rlong*(real long diff)', '-alpha_s_nfa*(nfa_gdp-nfa_bar)'};
for k = 1:numel(rows)
    p('  %-42s', rn{k}); p(' %+9.4f', rows{k}(hs)); p('\n');
end
p('  %-42s', 'TOTAL s_gap'); p(' %+9.4f', sgap(hs)); p('\n\n');

p('PARAMETERS READ\n');
for nm = {'rho_s','alpha_s_uip','alpha_s_pi','beta_s_tot','alpha_s_rlong','alpha_s_nfa'}
    p('  %-16s = %+.6f\n', nm{1}, pv(nm{1}));
end
p('\nSUPPORTING PATHS (deviation units as declared; gaps are fraction class)\n');
p('  %-16s', 'quarter'); p(' %9d', hs); p('\n');
for nm = {'pv_i_uip','i_gap','pi_au_gap','nfa_gdp','nfa_bar','i_10y_eh','pi_c','b_u_gap','b_pi_au_gap','b_i_gap'}
    v = gv(nm{1}); p('  %-16s', nm{1}); p(' %+9.5f', v(hs)); p('\n');
end
fclose(fid);

fprintf('\n--- fx_sign_decomp ---\n');
fprintf('trough %+.4f @Q%d | hump %+.4f @Q%d | fx_ok peak %+.4f @Q%d\n', trough, tq, hump, hq, sgap(aq), aq);
fprintf('level reconstruction residual %.3e\n', cresid);
fprintf('wrote diagnostics/fx_sign_decomp_report.txt\n');
