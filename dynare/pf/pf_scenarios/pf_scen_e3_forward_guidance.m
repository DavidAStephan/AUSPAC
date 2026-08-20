function scen = pf_scen_e3_forward_guidance(k, bp)
% E3 -- forward guidance: an ANNOUNCED future policy shock, k quarters ahead.
% Family precedent: wp736 section 6.3 -- the "no forward-guidance puzzle" claim both papers
% make. AUSPAC prediction [inferred, register 1.-65]: no puzzle, same reason as the family --
% alpha_c_r = 0 (no direct real-rate Euler leg; the load-bearing zero, closed item).
% MEASURE the response, do not "fix" it (the E3 rule in the implementation order).
%
% PF semantics make this trivial: the whole path is revealed at simulation start, so a leg
% dated quarter k IS the announcement at t=1 of a shock at t=k.
%
% PHASE-2 STUB. Defaults: k=8 quarters ahead, 100bp.
if nargin < 1, k  = 8;    end
if nargin < 2, bp = 1.00; end
scen = struct('name',sprintf('e3_fg_k%d',k), 'regime',1, 'periods',400, ...
              'path', struct('exo','eps_i', 'quarters',k, 'values',bp));
end
