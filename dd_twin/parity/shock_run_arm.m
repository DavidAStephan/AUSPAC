function [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last)
% shock_run_arm — build the shocked innovation matrix for ONE arm of shock_defs() and
% simulate it. Shared by shock_battery.m and phase_attribution.m (rule P41 §1) so the two
% instruments cannot disagree about what a shock IS.
X1 = innov0.data;
for a = 1:numel(sh.exo)
    ii = find(strcmp(exon, sh.exo{a}), 1);
    assert(~isempty(ii), 'shock_run_arm: %s is not an exogenous of the joint model', sh.exo{a});
    switch sh.kind
      case 'res'                                   % one-quarter innovation
        X1(1, ii) = X1(1, ii) + scale;
      case 'level'                                 % PERMANENT level shift
        X1(:, ii) = X1(:, ii) + scale;
      case 'decay'                                 % decaying shift, rate stated in sh.decay
        X1(:, ii) = X1(:, ii) + scale * sh.decay .^ (0:T-1)';
      otherwise
        error('shock_run_arm: unknown shock kind %s', sh.kind);
    end
end
s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
switch sh.kind
  case 'res',   dbg = sprintf('applied as a Q1 innovation to %s', strjoin(sh.exo, ' + '));
  case 'level', dbg = sprintf('applied as a PERMANENT level shift to %s (all %d quarters)', ...
                              strjoin(sh.exo, ' + '), T);
  case 'decay', dbg = sprintf('applied to %s decaying at %.4f per quarter', ...
                              strjoin(sh.exo, ' + '), sh.decay);
end
end
