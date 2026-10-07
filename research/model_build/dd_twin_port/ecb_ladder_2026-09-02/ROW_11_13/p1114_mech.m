% p1114_mech -- ROW 11.14 MECHANISM PROBE (not a port), inside the ROW 11.13 scratch clone (row 8.3 applied).
% ONE question: if the price PAC target's ULC LEVEL were replaced by production's gap object -- i.e. the EC gap
% becomes (AU_PQ_HAT - AU_PQ_NM_CYC)/100, production's b0_pQ*(piQ_hat - pQ_level_nm_cyc) in the host's fraction
% units -- does the auspac's monetary CPI turn like production's, and does 8.3's RER trough come back inside FX_WIN?
% Done on a COPY of the generated joint model (consumption_joint_p1114.mod), everything else as minted (so the
% pe_pq_o expectation still reflects the ULC perceived law -- a disclosed approximation; its leg was -0.02).
%   target identity:  AU_PQ_O = log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + au_price_tar_const + res_AU_PQ_O
%   => AU_PQ_TARGET(-1) - log AU_PQ_NM(-1) = const + (au_pq_hat_tw*100*AU_PQ_HAT(-1) - AU_PQ_NM_CYC(-1))/100
assert(exist('SCR','var') == 1); addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1114_mech_report.txt','a'); rep = @(varargin) fprintf(fid, varargin{:});
src = fileread('consumption_joint.mod');
old = 'AU_PQ_O =  res_AU_PQ_O+au_price_tar_const+au_pq_ulc*(log(AU_W(-1))-AU_PROD_TR(-1));';
assert(numel(strfind(src, old)) == 1, 'target anchor not found exactly once');
new = 'AU_PQ_O =  res_AU_PQ_O+log(AU_PQ_NM)-AU_PQ_NM_CYC/100;';   % NO markup const: production's gap has none and AU_PQ_NM_CYC is 0 at launch (Stage A); with the ULC markup kept, run 1 diverged (AU_PQ_NM 31204 by t=20)
variants = {'ULC_level_AS_BUILT', src; 'GAP_production', strrep(src, old, new)};
T = 200; Q = [2 4 8 12 16 20];
if ~exist('VI','var'), VI = 1:2; end
for vi = VI
    fh = fopen('consumption_joint_p1114.mod','w'); fwrite(fh, variants{vi,2}); fclose(fh);
    dynare('consumption_joint_p1114', 'stochastic', 'nopreprocessoroutput', 'notime');
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs0 = (lastB+1):(lastB+T);
    ARMS = shock_defs('class');
    for arm = {'eps_i','eps_s'}
      sh = ARMS(find(strcmp({ARMS.cert},arm{1}) & [ARMS.primary],1));
      imp = 0.25; if strcmp(arm{1},'eps_s'), imp = -9.9941646; end    % p1113_twin's converged scales (Q1 bases, target-invariant)
      for r = [0 2]
        set_param_value('au_s_rlong', r);
        s0 = simul_backward_model(initB, T, innov0B); [s1, ~] = shock_run_arm(sh, imp, innov0B, exonB, initB, T, lastB);
        d = @(nm) s1.(nm)(rs0).data - s0.(nm)(rs0).data;
        rer = d('AU_S_GAP') + d('AU_S_BAR'); pic = d('AU_PI_C'); pq = 100*(diff(log(s1.AU_PQ_NM((lastB):(lastB+T)).data)) - diff(log(s0.AU_PQ_NM((lastB):(lastB+T)).data)));
        cpiyy = zeros(T,1); for q = 1:T, cpiyy(q) = sum(pic(max(1,q-3):q)); end
        if strcmp(arm{1},'eps_i'), [tr,tq] = min(rer(1:60)); else, tr = rer(8); tq = 8; end
        [cy, cq] = max(abs(cpiyy(1:40))); gdp = d('AU_YER'); 
        rep('%-20s %-6s rlong %.0f | RER %s %+.4f @Q%d | CPI y/y peak %+.4f @Q%d | AU_PI_C Q%s = %s | dlogPQ_NM = %s\n', variants{vi,1}, arm{1}, r, ...
            ternary(strcmp(arm{1},'eps_i'),'trough','@Q8'), tr, tq, cpiyy(cq), cq, mat2str(Q), mat2str(pic(Q)',3), mat2str(pq(Q)',3));
      end
    end
    rep('\n');
end
fclose(fid); fprintf('done\n');
function s = ternary(c,a,b), if c, s = a; else, s = b; end, end
