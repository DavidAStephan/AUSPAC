addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
cd(fullfile(root,'model')); T = 200;
build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = auspac_baseline(2*T);
en = M_.endo_names; xn = M_.exo_names; mlB = M_.maximum_lag;
Binit = zeros(numel(en), mlB); for i = 1:numel(en), Binit(i,:) = init{en{i}}(last-mlB+1:last).data; end
Xall = zeros(2*T, numel(xn)); for j = 1:numel(xn), Xall(:,j) = innov0{xn{j}}.data; end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
a = pf_map_auspac(en, xn, init, last, Binit, Xall, find(strcmp(xn,'res_AU_I_GAP')), 0.25);
ip = find(strcmp(M_.param_names,'au_pvu_live')); in2 = find(strcmp(M_.param_names,'au_nlive'));
fprintf('P111D mce N_HAT: %s\n', regexp(fileread('consumption_joint_mce.mod'), 'AU_N_HAT =[^;]*;', 'match', 'once'));
for cfg = [1 1; 0 1; 1 0; 0 0]'
  M_.params(ip) = cfg(1); M_.params(in2) = cfg(2); aa = a; aa.uref = zeros(2*T, 2);
  [oo, d] = pf_solve_ramp(100, aa, struct('tolmode','relative','auxinit',true));
  rf = NaN; if isfield(d,'rampfail'), rf = d.rampfail; end
  fprintf('P111D pvu_live=%d nlive=%d N=100 ok=%d relres=%.2e rampfail=%g modes=%s\n', cfg(1), cfg(2), d.ok, d.relres, rf, strjoin(cellstr(d.rungmodes), ','));
end
