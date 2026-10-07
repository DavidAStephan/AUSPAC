% diag102 -- why does the drive-OFF reference ramp die? Measures the ramp at 2T=400 with au_pvu_live = 0 and prints the failing rung's nominal state.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_
T = 200;
binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = auspac_baseline(2*T);
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
Binit = zeros(numel(enames), mlB); for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall = zeros(2*T, numel(xnames)); for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end
ishk = find(strcmp(xnames,'res_AU_I_GAP'));
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
a = pf_map_auspac(enames, xnames, init, last, Binit, Xall, ishk, 0.25);
ix = @(n) find(strcmp(M_.endo_names,n),1); ip = find(strcmp(M_.param_names,'au_pvu_live'),1);
fprintf('DIAG102 au_pvu_live = %g (compiled)\n', M_.params(ip));
for live = [0 1]
  for N = [100 200 400]
    M_.params(ip) = live; aa = a; aa.uref = zeros(2*T,1);
    [oo, d] = pf_solve_ramp(N, aa, struct('tolmode','relative','auxinit',true));
    nc = size(oo.endo_simul,2) - a.mlP - 1;
    piC = oo.endo_simul(ix('AU_PI_C'), a.mlP+(1:nc)); dw = 100*diff(log(oo.endo_simul(ix('AU_W'), a.mlP:a.mlP+nc)));
    ug = oo.endo_simul(ix('AU_U_GAP'), a.mlP+(1:nc)); pv = oo.endo_simul(ix('AU_PV_U'), a.mlP+(1:nc));
    rf = NaN; if isfield(d,'rampfail'), rf = d.rampfail; end
    fprintf('DIAG102 live=%d N=%d ok=%d relres=%.2e rampfail=%g cols=%d modes=%s | max|PI_C| %.3f max|dlogW| %.3f U_GAP Q1 %+.3f Qend %+.3f max|PV_U| %.2e\n', ...
      live, N, d.ok, d.relres, rf, nc, strjoin(cellstr(d.rungmodes), ','), max(abs(piC)), max(abs(dw)), ug(1), ug(end), max(abs(pv)));
    fprintf('DIAG102    PI_C at Q1,25,50,100,end: %s | dlogW: %s\n', mat2str(piC(unique(min([1 25 50 100 nc],nc))),4), mat2str(dw(unique(min([1 25 50 100 nc],nc))),4));
  end
end
M_.params(ip) = 1;
fprintf('DIAG102 DONE\n');
