% m7_rlong_trace.m -- register 1.-35, Step C: trace the permanent-ToT s_gap wedge to its driver.
%
% READ-ONLY. Does not edit au_pac.mod. Output -> m7_rlong_trace_out.txt (gitignored) or the file
% named in M7_RLONG_OUT.
%
% WHY A SECOND SCRIPT. m7_sgap_wedge.m attributes the wedge on the DR-reconstructed transition
% (oo_.dr.ghx), which is what m7_feer_ecform.m uses. check_bk_var -- the gate that PINS the wedge
% at NM_SGAP_END_PIN = 0.0868 -- uses a DIFFERENT object: the exact backward transition
% T = -(J0\Jm1) on the natural ordering (check_bk_var.m:42). For a purely backward model both
% generate the same economics, but they are not the same matrix and they do not agree to 4 digits
% at Q400 (DR path: 0.0868 @Q200, 0.0854 @Q400). The pinned quantity is the GATE's, so the
% attribution is redone here on the GATE's construction, gate-identical line for line.
%
% REGIME=0 only: that is the branch the pin lives in, and Section 3 of m7_sgap_wedge already
% showed pv_i_uip terminates at EXACTLY zero here (the belief VAR is insulated and stationary),
% so the forward regimes' wedge is a different object with a different dominant leg.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

outfile = getenv('M7_RLONG_OUT');
if isempty(outfile), outfile = 'diagnostics/m7_rlong_trace_out.txt'; end

Hn  = 400;      % check_bk_var Hn
TOT = 10.0;     % check_bk_var nm_shocks eps_tot_perm target
HSHOW = [1 4 8 20 40 100 200 400];

dynare au_pac.mod -DREGIME=0 nograph nolog

n = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;

% ---- gate-identical transition (check_bk_var.m:33-43) ----
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);
maxeig = max(abs(eig(T)));

j = find(strcmp(M_.exo_names,'eps_tot_perm'),1);
Y = zeros(n,Hn); Y(:,1) = R(:,j)*TOT;
for t = 2:Hn, Y(:,t) = T*Y(:,t-1); end

ROW = @(nm) local_row(M_.endo_names, nm);
v   = @(nm) Y(ROW(nm), :);
vl  = @(nm) [0, Y(ROW(nm), 1:end-1)];
p   = @(nm) M_.params(local_row(M_.param_names, nm));

rho_s = p('rho_s');

L = {};
L{end+1} = sprintf('===== m7_rlong_trace  (%s) =====', datestr(now,31));
L{end+1} = sprintf('REGIME=0, GATE-IDENTICAL T = -(J0\\Jm1).  eps_tot_perm x%.0f%%, Hn=%d.  max|eig(T)| = %.9f', TOT, Hn, maxeig);
L{end+1} = '';

sg = v('s_gap');
L{end+1} = sprintf('s_gap end (Q%d) = %+8.5f%%   [check_bk_var NM_SGAP_END_PIN = 0.0868, tol 0.010]', Hn, sg(end)*100);
L{end+1} = sprintf('s_gap @Q200     = %+8.5f%%   [m7_feer_ecform runs H=200 on the DR path]', sg(200)*100);
L{end+1} = '';

% ---- leg decomposition, transcribed from au_pac.mod :3383 ----
leg = struct('name',{},'path',{});
leg(end+1) = struct('name','alpha_s_uip  * pv_i_uip',        'path', -p('alpha_s_uip') * v('pv_i_uip'));
leg(end+1) = struct('name','alpha_s_pi   * (pi_au-pi_us)gap','path',  p('alpha_s_pi')  * (v('pi_au_gap') - v('pi_us_gap')));
leg(end+1) = struct('name','beta_s_tot   * pcom_gap',        'path', -p('beta_s_tot')  * v('pcom_gap'));
% ⚠ TRANSCRIPTION MUST TRACK au_pac.mod -- the identity residual below is the guard (R1 2026-08-11
% pushed it 1e-16 -> 2.4e-04 when this line lagged the .mod by one term).
rlong = (vl('i_10y_eh') - vl('cp_gap') - vl('pi_c')) - (vl('ibar_us') + vl('ustp_gap') - vl('pi_us'));
leg(end+1) = struct('name','alpha_s_rlong* real long diff',  'path', -p('alpha_s_rlong') * rlong);
leg(end+1) = struct('name','(1-rho_s)*alpha_s_nfa * FEER',   'path', -(1-rho_s)*p('alpha_s_nfa') * (vl('nfa_gdp') - vl('nfa_bar')));

tot = zeros(1,Hn); for k = 1:numel(leg), tot = tot + leg(k).path; end
resid = (sg - rho_s*[0, sg(1:end-1)]) - tot;
L{end+1} = sprintf('IDENTITY RESIDUAL max|.| = %.3e (end %+.3e)   <-- must be ~0 or the table below is VOID', ...
    max(abs(resid)), resid(end));
L{end+1} = '';
hdr = ''; for hh = HSHOW, hdr = [hdr sprintf('%10s', sprintf('Q%d',hh))]; end
L{end+1} = sprintf('%-32s %s', 'leg contribution to s_gap (%)', hdr);
for k = 1:numel(leg)
    L{end+1} = sprintf('%-32s %s', leg(k).name, sprintf('%10.5f', leg(k).path(HSHOW)*100));
end
L{end+1} = sprintf('%-32s %s', 'SUM (driver injection)', sprintf('%10.5f', tot(HSHOW)*100));
L{end+1} = sprintf('%-32s %s', 's_gap (actual)', sprintf('%10.5f', sg(HSHOW)*100));
L{end+1} = '';
L{end+1} = sprintf('TERMINAL ATTRIBUTION (Q%d): contribution/(1-rho_s) = the wedge each leg holds', Hn);
for k = 1:numel(leg)
    L{end+1} = sprintf('   %-32s %+9.5f%%  (%6.1f%% of the wedge)', leg(k).name, ...
        leg(k).path(end)/(1-rho_s)*100, 100*leg(k).path(end)/tot(end));
end
L{end+1} = '';

% ---- THE TRACE: what is permanent inside the real long-rate differential ----
comp = { 'i_10y_eh(-1)   AU EH long rate', vl('i_10y_eh'),  -p('alpha_s_rlong'); ...
         'pi_c(-1)       AU consumer infl', -vl('pi_c'),    -p('alpha_s_rlong'); ...
         'ibar_us(-1)    US neutral rate',  -vl('ibar_us'), -p('alpha_s_rlong'); ...
         'ustp_gap(-1)   US term premium',  -vl('ustp_gap'),-p('alpha_s_rlong'); ...
         'pi_us(-1)      US inflation',     +vl('pi_us'),   -p('alpha_s_rlong') };
L{end+1} = '---- TRACE: the alpha_s_rlong composite, component by component (percent-class, %/q) ----';
L{end+1} = sprintf('composite rlong end = %+10.6f %%/q  (=> leg %+9.5f%% of s_gap after /(1-rho_s))', ...
    rlong(end), -p('alpha_s_rlong')*rlong(end)/(1-rho_s)*100);
L{end+1} = sprintf('%-34s %s', 'signed component', hdr);
for k = 1:size(comp,1)
    L{end+1} = sprintf('%-34s %s', comp{k,1}, sprintf('%10.6f', comp{k,2}(HSHOW)));
end
L{end+1} = '';

% ---- rate/inflation block context: which of these hold a permanent level? ----
ctx = {'i_10y_eh','pv_i','tp','cp_gap','i_10y','i_au','ibar','pi_c','pi_au','piQ','pi_au_gap', ...
       'ibar_us','i_us','pi_us','pi_us_gap','ustp_gap','pv_i_uip', ...
       'w_G','b_G','yhat_au','u_gap','nfa_gdp','nfa_bar','s_gap','s_bar'};
L{end+1} = '---- context: terminal vs peak, same shock (native units; gaps are what must revert) ----';
for k = 1:numel(ctx)
    r = find(strcmp(M_.endo_names, ctx{k}),1);
    if isempty(r), continue; end
    pth = Y(r,:); [~,iq] = max(abs(pth));
    L{end+1} = sprintf('   %-12s end %+12.6f    peak %+12.6f @Q%d', ctx{k}, pth(end), pth(iq), iq);
end

txt = strjoin(L, newline);
fid = fopen(outfile,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
disp(txt);

function r = local_row(names, nm)
    r = find(strcmp(names, nm), 1);
    if isempty(r), error('m7_rlong_trace:missing', 'name %s not found', nm); end
end
