function sp_p5_rer_decomp(out, R)
% sp_p5_rer_decomp -- ROW SP.P5 diagnosis (R272; register §1.-901): the R0 eps_eff_bar real-exchange-rate response decomposed into the drivers of
% AU_S_GAP's law (consumption_joint.mod:2389) plus AU_S_BAR, on the model at R (record copy or the live swap). Token 'SP_P5 DECOMP: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pv = @(n) M_.params(strcmp(M_.param_names, n)); T = 60; [~, sha] = system('git hash-object consumption_joint.mod');
SD = shock_defs('class'); sh = SD(strcmp({SD.cert}, 'eps_eff_bar')); assert(numel(sh) == 1, 'eps_eff_bar arm not found');
sz = 0.01; ex = {'AU_EFF_L (+0.01 permanent level, the class probe''s eps_eff_bar branch)'};
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T);
[s1, ~] = shock_run_arm(sh, sz, innov0, exon, init, T, last);
deff = s1.AU_EFF_L(r).data(end) - s0.AU_EFF_L(r).data(end); assert(abs(deff - 0.01) < 1e-10, 'AU_EFF_L moved %.6g, not 0.01', deff);
d = @(v) s1.(v)(r).data - s0.(v)(r).data; dl = @(v) s1.(v)(r-1).data - s0.(v)(r-1).data;
c.lag  = pv('au_s_rho')*dl('AU_S_GAP');
c.uip  = -pv('au_s_uip')*100*d('AU_PV_I_UIP');
c.tot  = -pv('au_s_tot')*(d('AU_PCOM_L') - d('AU_PCOM_BAR'));
c.pi   = pv('au_s_pi')*(d('AU_PI_GAP') - d('AU_PI_US_GAP'));
c.nfa  = -pv('au_s_nfa')*100*(dl('AU_NFA_GDP') - dl('AU_NFA_BAR'));
sg = d('AU_S_GAP'); sb = d('AU_S_BAR'); res = sg - (c.lag + c.uip + c.tot + c.pi + c.nfa);
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_P5 DECOMP (R0, eps_eff_bar, impulse %g on %s) | consumption_joint.mod %s | au_s_pi %.4f au_s_uip %.4f au_s_rho %.4f\n', sz, strjoin(ex, ','), strtrim(sha), pv('au_s_pi'), pv('au_s_uip'), pv('au_s_rho'));
p('  Q   RER=S_GAP+S_BAR   S_GAP   [lag     uip     tot     pi-diff   nfa    resid]   S_BAR | PI_GAP  CPI_yy  I_GAP  PQ_NM%%\n');
pig = d('AU_PI_GAP'); ig = d('AU_I_GAP'); pq = 100*(log(s1.AU_PQ_NM(r).data) - log(s0.AU_PQ_NM(r).data));
for q = [1 2 3 4 6 8 12 16 24]
    p('%3d   %+8.4f        %+7.4f [%+7.4f %+7.4f %+7.4f %+7.4f %+7.4f %+7.4f]  %+7.4f | %+7.4f  %+7.4f %+7.4f\n', q, sg(q)+sb(q), sg(q), c.lag(q), c.uip(q), c.tot(q), c.pi(q), c.nfa(q), res(q), sb(q), pig(q), ig(q), pq(q));
end
p('SP_P5 DECOMP: DONE\n'); fclose(fid); type(out);
end
