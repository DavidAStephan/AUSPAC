% calibrated_leg_sensitivity.m -- ROW DB2.7 (register §1.-740): the CALIBRATED-LEG SENSITIVITY TABLE, R0, post-compile parameter
% switches only (M_.params; the compiled model is untouched). The parameter fan draws the estimated speeds only (unidentified
% parameters have no distribution to draw), so for the six calibrated legs this probe publishes each headline multiplier at the
% shipped value and at 0.5x and 2x:
%   price demand leg        au_pq_ygap_sr   (DH4, §1.-673: 0.09 on the aggregate gap, bridged; DISCLOSURES line 3)
%   UIP loading             au_s_uip
%   capital-gain smoother   au_rkb_cgk
%   Taylor slack weight     au_taylor_u_r
%   consumption real-rate   au_c_tw_i AND au_c_tw_i_live together (the expectation weight and the live target weight)
%   NFA loading             au_s_nfa  (ROW RI.J, register §1.-801: CALIBRATED at the reference comparator's point estimate)
% Multipliers: eps_i (100 bp, 1 quarter) -> GDP peak %, unemployment peak pp, CPI y/y trough pp (AU_PI_AU 4-quarter sum);
%              eps_s (10 % appreciation) -> GDP peak %;  eps_g (+1 % of GDP at peak) -> GDP peak %.  Peaks within Q1..Q40, sign kept.
% Writes auspac/probes/calibrated_leg_sensitivity_report.txt. CWD contract: auspac/model. Judge by the token 'CALIBRATED-LEG SENSITIVITY: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'calibrated_leg_sensitivity: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); sha = strtrim(sha);
T = 200; W = 40; P0 = M_.params; pix = @(n) find(strcmp(M_.param_names, n), 1);
LEGS = {'price demand leg', {'au_pq_ygap_sr'}; 'UIP loading', {'au_s_uip'}; 'capital-gain smoother', {'au_rkb_cgk'}; ...
        'Taylor slack weight', {'au_taylor_u_r'}; 'consumption real-rate term', {'au_c_tw_i', 'au_c_tw_i_live'}; ...
        'NFA loading (RI.J)', {'au_s_nfa'}};   % ROW RI.J (register §1.-801): calibrated at the reference comparator's point estimate
for k = 1:size(LEGS, 1), for n = LEGS{k, 2}, assert(~isempty(pix(n{1})), 'calibrated_leg_sensitivity: %s not compiled', n{1}); end, end
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
ARMS = {'eps_i', [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')], 0.25; 'eps_s', [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')], -9.5313587; 'eps_g', {'res_AU_G'}, 0.04373137};
fid = fopen(fullfile(root, 'probes', 'calibrated_leg_sensitivity_report.txt'), 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('CALIBRATED-LEG SENSITIVITY TABLE (ROW DB2.7) | model %s | R0, T = %d, peaks within Q1..Q%d | run %s\n', sha(1:12), T, W, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
p('The parameter fan draws estimated speeds only; the six calibrated legs have no distribution, so each headline multiplier is shown at\n');
p('the shipped value and at 0.5x and 2x. NOT a wall, NOT a band: a sensitivity exhibit printed beside the class table (DISCLOSURES line 32).\n\n');
p('%-26s %-22s %6s | %10s %10s %10s | %10s | %10s\n', 'leg', 'parameter(s)', 'scale', 'i:GDP %', 'i:u pp', 'i:CPIyy pp', 's:GDP %', 'g:GDP %');
rs = last:(last+T);
function_out = @(s1, s0, v) 100*(log(s1.(v)(rs).data) - log(s0.(v)(rs).data));
for k = 0:size(LEGS, 1)
    scales = 1; if k > 0, scales = [0.5 1 2]; end
    for sc = scales
        M_.params = P0;
        if k > 0, for n = LEGS{k, 2}, M_.params(pix(n{1})) = sc*P0(pix(n{1})); end, end
        s0 = auspac_simul_bw(init, T, innov0, [2 9 0]); out = nan(1, 5); col = 0;   % ROW SB (programme A3, R449): the production wrapper (R180), block-recursive fallback first; the default's result bit for bit where it converges
        for a = 1:size(ARMS, 1)
            X = innov0.data; for e = ARMS{a, 2}, ie = find(strcmp(exon, e{1}), 1); X(1, ie) = X(1, ie) + ARMS{a, 3}; end
            s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon), [2 9 0]);   % ROW SB
            g = function_out(s1, s0, 'AU_YER'); [~, i] = max(abs(g(2:W+1))); col = col + 1; out(col) = g(i+1);
            if a == 1
                u = s1.AU_U(rs).data - s0.AU_U(rs).data; [~, i] = max(abs(u(2:W+1))); col = col + 1; out(col) = u(i+1);
                pi1 = s1.AU_PI_AU(rs).data; pi0 = s0.AU_PI_AU(rs).data; yy = filter(ones(4,1), 1, pi1 - pi0); [~, i] = max(abs(yy(5:W+1))); col = col + 1; out(col) = yy(i+4);
            end
        end
        if k == 0, p('%-26s %-22s %6s | %+10.4f %+10.4f %+10.4f | %+10.4f | %+10.4f\n', 'SHIPPED (all legs)', '-', '1', out);
        else, p('%-26s %-22s %6.2g | %+10.4f %+10.4f %+10.4f | %+10.4f | %+10.4f\n', LEGS{k, 1}, strjoin(LEGS{k, 2}, '+'), sc, out); end
    end
end
M_.params = P0;
p('\nCPI y/y = the 4-quarter sum of the AU_PI_AU deviation (%%/q), trough within Q4..Q40. Peaks keep their sign. R0 only (the fan is R0 only).\n');
p('CALIBRATED-LEG SENSITIVITY: DONE\n'); fclose(fid);
