% p111m -- scratch: MCE with FIN + 3.5 + 10.2r + LIVE referenced employment target (11.1m). eps_i PF: u, wages, CPI, PV_U, GDP; + gates.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
try
cd(fullfile(root,'model')); pf_gates_auspac;
mc = fileread(fullfile(root,'model','consumption_joint_mce.mod'));
fprintf('P111M compiled N_HAT: %s\n', regexp(mc, 'AU_N_HAT =[^;]*;', 'match', 'once'));
ix = @(n) find(strcmp(M_.endo_names,n),1); mlP = S.a.mlP; q = [2 4 6 8 10 12 16 20 40];
for pth = {'oo2T0'}
  O = S.oo2T0; N = size(O.endo_simul,2)-mlP-1; pc = O.endo_simul(ix('AU_PI_C'), mlP+(1:N)); dw = 100*diff(log(O.endo_simul(ix('AU_W'), mlP:mlP+N)));
  fprintf('P111M 2T no-shock: max|PI_C| %.3f max dlogW %.3f U_GAP Q1 %+.3f QN %+.3f\n', max(abs(pc)), max(abs(dw)), O.endo_simul(ix('AU_U_GAP'),mlP+1), O.endo_simul(ix('AU_U_GAP'),mlP+N));
end
e = @(n) ooS.endo_simul(ix(n), mlP+(1:200)) - ooC.endo_simul(ix(n), mlP+(1:200)); el = @(n) 100*(log(ooS.endo_simul(ix(n), mlP+(1:200))) - log(ooC.endo_simul(ix(n), mlP+(1:200))));
L = {'U_GAP pp', e('AU_U_GAP'); 'GDP %', el('AU_YER'); 'lnN %', el('AU_N'); 'N_HAT %', 100*e('AU_N_HAT'); 'lnW %', el('AU_W'); 'PI_C', e('AU_PI_C'); 'PV_U', e('AU_PV_U'); 'C %', el('AU_HH_COR')};
fprintf('P111M eps_i PF  Q %s\n', mat2str(q)); for r = 1:size(L,1), x = L{r,2}; fprintf(['P111M   %-10s' repmat(' %+8.4f',1,numel(q)) '\n'], L{r,1}, x(q)); end
[~,k] = max(abs(e('AU_U_GAP'))); g = el('AU_YER'); [~,kg] = min(g); fprintf('P111M u peak %+.4f @Q%d ; GDP trough %+.4f @Q%d ; Okun %.2f (prod MCE 0.48)\n', e('AU_U_GAP')*[zeros(1,k-1) 1 zeros(1,200-k)]', k, g(kg), kg, abs(max(e('AU_U_GAP'))/g(kg)));
catch ME, fprintf('P111M ERROR %s\n', getReport(ME,'extended','hyperlinks','off')); end
