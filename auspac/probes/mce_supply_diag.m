% mce_supply_diag -- the MCE (perfect-foresight) analogue of r0_supply_diag: ONE supply arm, EVERY endogenous, dev at T/2, T-40, T.
% ⛔ MEASURES, FIXES NOTHING. ENV: MCD_ARM (eps_eff_bar default | eps_pop_bar_B), MCD_SET 'name=value,...' (post-setup M_.params
% switches; each gets its OWN no-shock reference), MCD_TAG. CWD = auspac/model, CALLED BY NAME. PF_SETUP_CACHE=1 recommended.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'mce_supply_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; H = T/2;
arm = getenv('MCD_ARM'); if isempty(arm), arm = 'eps_eff_bar'; end
tag = getenv('MCD_TAG'); if isempty(tag), tag = 'base'; end
rep = fullfile(root,'probes',['mce_supply_diag_' tag '.txt']); fid = fopen(rep,'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
if strcmp(getenv('MCD_SETUPT'),'full'), S0 = pf_exhibit_setup(T); else, S0 = pf_exhibit_setup(T/2); end   % 'full' = class_table_probe's convention (PESTAR at 2T)
fprintf(fid,'mce_supply_diag | %s | arm=%s | AUSPAC_WAGE_SLACK=[%s]\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), arm, getenv('AUSPAC_WAGE_SLACK'));
st = getenv('MCD_SET');
if ~isempty(st)
    kv = strsplit(st, ',');
    for i = 1:numel(kv)
        p = strsplit(kv{i}, '='); ip = find(strcmp(M_.param_names, strtrim(p{1})), 1);
        assert(~isempty(ip), 'mce_supply_diag: %s is not a compiled MCE parameter', p{1});
        fprintf(fid,'  SET %s : %.8g -> %s\n', p{1}, M_.params(ip), p{2}); M_.params(ip) = str2double(p{2});
    end
end
b0 = S0.fullb; b0.guess = S0.oo2T0.endo_simul;
if strcmp(getenv('MCD_GUESS'),'T0'), b0.guess = S0.ooT0.endo_simul; end   % class_table_probe's convention
[oo0, d0] = pf_solve_auspac(T, S0.a, b0);
fprintf(fid,'no-shock: ok %d relres %.2e\n', d0.ok, d0.relres); assert(d0.ok && d0.relres < 1e-10, 'no-shock reference failed');
switch arm
  case 'eps_eff_bar',   exo = {'AU_EFF_L'};
  case 'eps_pop_bar_B', exo = {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'};
  case 'eps_pibar_au',  exo = {'res_AU_PIBAR'};    % the D1 class arm (kind=res, impulse 0.25): a SOLVE test, not a supply arm
end
a = S0.a; a.ishk = find(ismember(S0.xnames, exo)); assert(numel(a.ishk)==numel(exo) && all(S0.a.x2p(a.ishk)>0));
a.shock = 0.01; a.shape = ones(T,1);
if strcmp(arm,'eps_pibar_au'), a.shock = 0.25; a.shape = [1; zeros(T-1,1)]; end
if ~isempty(getenv('MCD_SIZE')), a.shock = str2double(getenv('MCD_SIZE')); end
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
[oo1, d1] = pf_solve_auspac(T, a, b1);
fprintf(fid,'arm: ok %d iter %g relres %.3e\n', d1.ok, d1.iter, d1.relres); fprintf('MCD_SOLVE arm=%s ok=%d iter=%g relres=%.3e\n', arm, d1.ok, d1.iter, d1.relres);
if ~(d1.ok && d1.relres < 1e-10), fprintf(fid,'ARM REFUSED -- no deviations printed\nMCE SUPPLY DIAG: DONE\n'); return, end
en = M_.endo_names; ml = S0.a.mlP; R = cell(0,5);
fprintf(fid,'\n=== no-shock path, gap-like objects: Q1 Q20 Q100 Q160 Q180 Q190 Q200 (the last four show how WIDE a terminal artefact is) ===\n');
for i = 1:numel(en)
    if ~isempty(regexp(en{i}, '_GAP$|^AU_YHAT|^AU_PV_|^X_AU', 'once'))
        x = oo0.endo_simul(i, ml+(1:T)); fprintf(fid,'%-28s %+11.6f %+11.6f %+11.6f %+11.6f %+11.6f %+11.6f %+11.6f\n', en{i}, x(1), x(20), x(H), x(T-40), x(T-20), x(T-10), x(T));
    end
end
for i = 1:numel(en)
    if startsWith(en{i}, 'AUX_'), continue, end
    x1 = oo1.endo_simul(i, ml+(1:T)); x0 = oo0.endo_simul(i, ml+(1:T));
    if all(x1 > 0) && all(x0 > 0) && isempty(regexp(en{i}, '_GAP$|_L$|^pe_|_RATIO$|^AU_PI|^AU_I_|_O$|_HAT$|_TARGET$', 'once'))
        d = 100*(log(x1)-log(x0)); kd = 'dl';
    elseif ~isempty(regexp(en{i}, '_L$|_O$|_TARGET$|_HAT$', 'once')), d = 100*(x1-x0); kd = 'd100';
    else, d = x1-x0; kd = 'd'; end
    if max(abs(d([H T]))) < 1e-7, continue, end
    R(end+1,:) = {en{i}, kd, d(H), d(T-40), d(T)}; %#ok<SAGROW>
end
[~, ord] = sort(abs(cell2mat(R(:,5))), 'descend'); R = R(ord,:);
fprintf(fid,'\n=== ARM %s (MCE): deviation, ALL endogenous, sorted by |dev@T| ===\n%-30s %-5s %12s %12s %12s\n', arm, 'object','kind','dev@T/2','dev@T-40','dev@T');
for i = 1:size(R,1), fprintf(fid,'%-30s %-5s %+12.6f %+12.6f %+12.6f\n', R{i,:}); end
fprintf(fid,'\nMCE SUPPLY DIAG: DONE\n'); fprintf('mce_supply_diag -> %s\n', rep);
