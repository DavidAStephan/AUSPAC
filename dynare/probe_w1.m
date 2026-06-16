% probe_w1.m -- W1 calibration/verification probe.
% Reports IRFs (per 100bp eps_i, and per 1-std eps_tau_CIT / eps_ustp / eps_COE) of the
% investment chain + user cost, to calibrate a_rKB_uc and confirm the new financing channels.
% Run: DYN_FLAGS="-DREGIME=2" matlab -sd dynare -batch "probe_w1"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=2'; end
eval(['dynare au_pac.mod ' flags ' nograph']);
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
sc = 0.25/stdv;   % scale eps_i to 100bp (=0.25 %/q)
P = @(fn) (isfield(oo_.irfs,fn))*0; %#ok
rep = @(v) deal();
fprintf('\n===== W1 probe (%s) =====\n', flags);
% --- eps_i (100bp) ---
fprintf('-- 100bp eps_i --\n');
for nm = {'yhat_au','dln_ib','ln_ib_level_nm','uc_k','i_au','pi_au'}
  fn=[nm{1} '_eps_i'];
  if isfield(oo_.irfs,fn), v=oo_.irfs.(fn)*sc*100; [pk,q]=max(abs(v));
    fprintf('  %-16s peak %+.4f%% @Q%-3d end %+.4f%%\n', nm{1}, v(q), q, v(end)); end
end
% pass-through ratio d(uc_k)/d(i_au) at uc_k peak horizon (for a_rKB_uc calibration)
if isfield(oo_.irfs,'uc_k_eps_i') && isfield(oo_.irfs,'i_au_eps_i')
  uk=oo_.irfs.uc_k_eps_i; ia=oo_.irfs.i_au_eps_i;
  [~,qu]=max(abs(uk));
  fprintf('  >> at uc_k peak Q%d: d(uc_k)=%+.5f  d(i_au)=%+.5f  ratio uc_k/i_au=%+.3f\n', qu, uk(qu), ia(qu), uk(qu)/ia(qu));
  fprintf('  >> OLD rKB forcing impact = a_rKB_i*i_au = 0.242*%+.5f = %+.5f (per raw eps_i)\n', ia(1+find(abs(ia(2:end))>0,1)), 0.242*ia(1+find(abs(ia(2:end))>0,1)));
end
% --- other shocks: do the new financing channels move investment? (1 std) ---
for s = {'eps_tau_CIT','eps_ustp','eps_COE','eps_LB_firms'}
  fn=['dln_ib_' s{1}];
  if isfield(oo_.irfs,fn), v=oo_.irfs.(fn); [pk,q]=max(abs(v));
    fprintf('  dln_ib <- %-14s peak %+.6f @Q%d\n', s{1}, v(q), q); end
end
fprintf('========================\n');
