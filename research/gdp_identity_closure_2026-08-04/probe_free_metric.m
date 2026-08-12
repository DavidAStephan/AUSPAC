% probe_free_metric.m -- what is FREE% actually measuring on the shocks where it disagrees
% most with WORST%? Written because the first explanation offered (a near-zero ln_Q_div
% denominator on pure-potential shocks) was REFUTED by its own guard: the <5% flag fired on
% nothing.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
row = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);
dr = oo_.dr; klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));
H = 201;

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'free_metric_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
[~,so] = system('shasum -a 1 au_pac.mod');
pp('probe_free_metric | au_pac.mod sha1=%s | theta_E=%.4g', strtok(so), M_.params(strcmp(M_.param_names,'theta_E')));
pp(' ');
pp('For each shock: peak |.| over horizons 0..199, x100 (pp of GDP).');
pp('%-12s %10s %10s %10s %10s %10s %10s %8s %8s', 'shock','yhat_au','ln_Q','ln_QN','ln_Q_div','D=div-Q','sd_gap','WORST%','FREE%');
pp('%s', repmat('-',1,104));

SH = {'eps_nmk','eps_q','eps_y_nmk','eps_nt','eps_ag','eps_y_ag','eps_wnmk','eps_pg','eps_i','eps_c'};
for k = 1:numel(SH)
    j = sidx(SH{k});
    if isempty(j) || stdv(j) == 0, continue; end
    Y = zeros(n,H);
    Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    g = @(v) Y(row(v),:);
    ya = g('yhat_au'); lq = g('ln_Q'); lqn = g('ln_QN'); ldiv = g('ln_Q_div'); sd = g('sd_gap');
    D = ldiv - lq;
    w = 100*max(abs(sd))/max(abs(ya));
    f = 100*max(abs(D))/max(abs(ldiv));
    pp('%-12s %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %8.1f %8.1f', SH{k}, ...
        100*max(abs(ya)), 100*max(abs(lq)), 100*max(abs(lqn)), 100*max(abs(ldiv)), ...
        100*max(abs(D)), 100*max(abs(sd)), w, f);
end
pp(' ');
pp('READ: if ln_Q is LARGE and ln_Q_div is SMALL, production moves and expenditure does not --');
pp('a first-order accounting failure. If sd_gap is nonetheless small relative to yhat_au, that is');
pp('the theta_E error-correction absorbing a persistent wedge: WORST%% reports such a shock as');
pp('nearly CLOSED while the accounting is broken. That is the caveat FREE%% exists to expose.');
fclose(fid);
fprintf('\nwrote free_metric_probe.txt\n');
