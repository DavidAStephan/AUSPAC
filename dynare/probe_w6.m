% probe_w6.m -- verify the W6 eps_ustp (US term-premium) shock direction + reversion.
% Run: DYN_FLAGS="-DREGIME=2" matlab -sd dynare -batch "probe_w6"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=2'; end
eval(['dynare au_pac.mod ' flags ' nograph']);
show = {'i_10y','tp','yhat_au','s_gap','dln_ib','pi_au'};
fprintf('\n===== W6 eps_ustp (1 std) IRF, %s =====\n', flags);
for k=1:numel(show)
    fn = [show{k} '_eps_ustp'];
    if isfield(oo_.irfs, fn)
        v = oo_.irfs.(fn); [pk,q]=max(abs(v));
        fprintf('  %-8s peak %+.5f @Q%-3d  end %+.5f  (revert: |end|<0.1*peak = %d)\n', ...
                show{k}, v(q), q, v(end), abs(v(end))<0.1*abs(pk)+1e-9);
    end
end
% also confirm eps_i headline barely moves vs baseline -0.3032% (HYBRID)
vi = oo_.irfs.yhat_au_eps_i; stdv=sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'),strcmp(M_.exo_names,'eps_i')));
sc=0.25/stdv; vi=vi*sc*100; [pk,q]=max(abs(vi));
fprintf('  [headline] 100bp eps_i: yhat_au peak %+.4f%% @Q%d (baseline HYBRID -0.3032%%)\n', vi(q), q);
fprintf('=========================================\n');
