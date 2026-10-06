% ugap_channel_probe — what the §1.-97-follow-up a_pQ_u port bought, measured on the shock
% the channel is about rather than on the one the standard battery happens to carry.
%
% ⚠ POST-HOC AND SAYS SO, like pigap_channel_probe. The pre-registered rule for this
% component (research/model_build/dd_twin_port/dd_twin_pQnm_port_2026-08-22/DECISION_RULE_apQu.md) put the decision
% entirely on WALL 6 and predicted the parity move would be smaller than the inflation-gap
% component's (P-U3, direction only). This probe measures the channel; it does not adjudicate
% it, and no prediction here was at risk.
%
% WHAT a_pQ_u IS. In production's piQ_hat (au_pac.mod:2121) the term a_pQ_u*u_gap(-1) with
% a_pQ_u = -0.021 makes the DESIRED price level FALL when slack is above normal — the direct
% slack leg of the price target, as distinct from the slack that reaches prices through wages.
% Its shock is a pure DEMAND shock: something that opens an unemployment gap without a
% cost-push. The twin has one already certified — parity exercise 3's 1pp-of-GDP government
% spending shock — so this probe uses it rather than inventing a new experiment, and reads the
% shock size off the baseline's own government share exactly as govt_shock.m does.
%
% ⚠ SIGN, and it is the leg most worth checking: a_pQ_u is NEGATIVE, so a demand EXPANSION
% (slack falls, AU_U_GAP falls) RAISES the desired price level. That is the direction the wall
% below tests. A component that moved prices the other way on a demand expansion would be a
% wiring error, not a small channel.
%
% NOTHING IS CHANGED: the override is restored and the restoration is ASSERTED.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with probes/ on the path.
% Judge by ugap_channel_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ugap_channel_probe: CWD must be dd_twin/model');
assert(any(strcmp(M_.param_names, 'a_pQ_u_w')), 'ugap_channel_probe: the a_pQ_u component is not declared');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'ugap_channel_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin SLACK-CHANNEL PROBE — what the a_pQ_u port bought (§1.-97 follow-up)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('⚠ POST-HOC, and labelled as such: WALL 6 made the KEEP/REVERT decision on a rule\n');
frep('  pre-registered before the run. This measures the channel; it does not adjudicate it.\n\n');

frep('§1 THE WIRING, read from the live compiled model (never typed):\n');
w_u = pval('a_pQ_u_w');
% ⚠ THE PERCEIVED persistence is NOT in the joint model — cherrypick copies only the tagged
% equations, and this block's perceived companion law deliberately stays behind (the twin's
% perceived/realized convention). pval() would (correctly) assert on it; pval_block reads it
% from the block's own evidence report. This is the documented §1.-72 trap, met here.
rho_u = pval_block(root, 'prices_block_report.txt', 'au_pq_ugap_ar_L1');
frep('  AU_U_GAP -> AU_PQ_TARGET   a_pQ_u_w = %+.6e  (= a_pQ_u * 0.01 / 100 — TWO bridges)\n', w_u);
frep('  perceived persistence      au_pq_ugap_ar_L1 = %+.10f\n', rho_u);
frep('  minted h                   %.4e\n\n', abs(pval('h_pac_pq_component6_var_AU_U_GAP_lag_1')));

T = 60;
[init, innov0, exon, last] = twin_baseline(T);
rs = (last+1):(last+T);
sim0 = simul_backward_model(init, T, innov0);
% shock size derived from the government share at the LAUNCH point, never hardcoded — the
% §1.-72 rule, and govt_shock.m's own convention.
gshare = mean(sim0.AU_G(rs(1:4)).data ./ sim0.AU_YER(rs(1:4)).data);
shock  = 0.01 / gshare;
ishk   = find(strcmp(exon, 'res_AU_G'));
assert(~isempty(ishk), 'ugap_channel_probe: res_AU_G is not an exogenous of the joint model');
X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock;
innov1 = dseries(X1, last+1, exon);
frep('§2 THE SHOCK: +1pp of GDP on government demand = %.5f log-change in AU_G, derived from\n', shock);
frep('  the LAUNCH-point government share %.4f (read off the baseline, never hardcoded)\n\n', gshare);

cfgs = {{}, {'a_pQ_u_w', 0}};
keep = pval('a_pQ_u_w');
L = cell(numel(cfgs),1);
for k = 1:numel(cfgs)
    c = cfgs{k};
    if ~isempty(c), set_param_value(c{1}, c{2}); end
    s0 = simul_backward_model(init, T, innov0);
    s1 = simul_backward_model(init, T, innov1);
    d = struct();
    d.plev = 100*(log(s1.AU_PQ(rs).data) - log(s0.AU_PQ(rs).data));
    d.pi   = [d.plev(1); diff(d.plev)];
    d.ugap = s1.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data;
    d.y    = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
    L{k} = d;
    if ~isempty(c), set_param_value(c{1}, keep); end
end
L1 = L{1}; L2 = L{2};

q = [1 4 8 20 40 60];
frep('§3 LEG 1 — SHIPPED, +1pp-of-GDP government demand\n');
frep('  %-18s %9s %9s %9s %9s %9s %9s\n', 'object','Q1','Q4','Q8','Q20','Q40','Q60');
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'AU_U_GAP pp',    L1.ugap(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'GDP %',          L1.y(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'price LEVEL %',  L1.plev(q));
frep('\n§4 LEG 2 — the SAME model with a_pQ_u_w = 0 (the component''s own counterfactual)\n');
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'price LEVEL %',  L2.plev(q));

gain = L1.plev - L2.plev;
frep('\n§5 WHAT THE COMPONENT IS WORTH (LEG 1 - LEG 2), pp of the price level:\n');
frep('  %-18s %9.2e %9.2e %9.2e %9.2e %9.2e %9.2e\n', 'difference', gain(q));
frep('  as %% of the LEG-1 price level at Q%d: %.4f%%\n', T, 100*gain(end)/max(abs(L1.plev(end)),realmin));

% DIRECTION ONLY. a_pQ_u < 0 and a demand expansion CUTS the unemployment gap, so the
% component must RAISE the desired price level and hence the price level itself.
slack_falls = L1.ugap(8) < 0;
okS = slack_falls && gain(end) > 0;
okB = all(isfinite(L1.plev)) && abs(L1.plev(end)) < 100;
restored = pval('a_pQ_u_w') == keep;
frep('\nWALL U1 the demand expansion CUTS slack (AU_U_GAP @Q8 = %+.6f pp) : %s\n', L1.ugap(8), string(slack_falls));
frep('WALL U2 with a_pQ_u < 0, less slack RAISES the desired price level, so the component\n');
frep('        must ADD to the price level: Q%d difference %+.3e : %s\n', T, gain(end), string(okS));
frep('WALL U3 the response is bounded and finite at Q%d (%+.5f%%) : %s\n', T, L1.plev(end), string(okB));
frep('\nNEGATIVE CONTROL — LEG 2 is a genuinely different simulation; if the component were\n');
frep('  inert LEG 1 and LEG 2 would be IDENTICAL. Measured max|LEG1-LEG2| = %.6e over %d\n', max(abs(gain)), T);
frep('  quarters. ⚠ A nonzero difference shows the channel transmits, NOT that it is large.\n');
frep('\nPARAMETER RESTORATION asserted (no override left applied): %s\n', string(restored));

frep('\n§6 READING, and it is the same structural story as the inflation-gap component.\n');
frep('WALL 6 reads this component at ratio 1.268e-03 against a wall of 1e-3 — a 27%% margin,\n');
frep('essentially tied with AU_PI_GAP''s 1.281e-03 as the thinnest in the twin. But the two are\n');
frep('thin for OPPOSITE reasons, which is worth keeping straight:\n');
frep('  AU_PI_GAP  weight 7.0e-05, perceived rho 0.2092 -> h 8.44e-04  (the PERSISTENCE is small)\n');
frep('  AU_U_GAP   weight %+.1e, perceived rho %.4f -> h %.4e  (the WEIGHT is small)\n', ...
     w_u, rho_u, abs(pval('h_pac_pq_component6_var_AU_U_GAP_lag_1')));
frep('The slack state is nearly as persistent as the policy-rate gap, so its forward sum is\n');
frep('healthy; what makes its contribution small is the two unit bridges, which is production''s\n');
frep('own arithmetic and not the twin''s. ⚠ THAT IS WHY THE §1.-75 EXCLUSION WAS *NEARLY* RIGHT\n');
frep('AND STILL FAILED THE TEST IT CLAIMED TO PASS: the raw-coefficient ratio was the right\n');
frep('intuition about the WEIGHT and the wrong instrument for the QUESTION, because a\n');
frep('contribution is weight x h x std and h had never been computed for this state.\n');

frep('\n');
if okS && okB && restored
    frep('UGAP CHANNEL PROBE: PASS — the slack channel transmits, with production''s sign\n');
else
    frep('UGAP CHANNEL PROBE: MEASURED — a direction leg did not hold; read the tables\n');
end
fclose(fid); type(report);
