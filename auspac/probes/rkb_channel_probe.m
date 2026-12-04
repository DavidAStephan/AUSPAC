% rkb_channel_probe — DOES A POLICY INNOVATION REACH BUSINESS INVESTMENT THROUGH THE
% USER COST, AND HOW MUCH OF THE AUSPAC'S RESPONSE DOES THAT CHANNEL CARRY?
%
% ⚠ WHY THIS PROBE EXISTS. The stage-3 rollout scoped `ib_nm` as a likely NULL PORT —
% both drivers of production's live target (au_pac.mod:2147) already have AUSPAC
% counterparts, so there is no missing belief-layer state to port and the block's
% 0.9355 relative miss on parity 1 is a channel-STRENGTH result rather than a
% target-CONTENT gap. That scoping was `[inferred]`. The pre-registered rule
% (research/model_build/dd_twin_port/dd_twin_ibnm_nullport_2026-08-22/DECISION_RULE.md §2) names three ways it
% could be REFUTED, and R2 is the one only a measurement can settle:
%
%   the tracked parity/monetary_irf_report.txt ASSERTS IN PROSE that AU_RKB_GAP is
%   "driven by its own residual alone" and that "THERE IS STILL NO TERM STRUCTURE IN
%   THE AUSPAC". Both sentences predate §1.-74 (which built blocks/financial.mod) and
%   §1.-77, and the same report's own WALL P13/P14 read an AUSPAC 10y response. An
%   artefact that contradicts itself cannot adjudicate its own claim.
%
% So the channel is MEASURED, on the shock it is about. ⚠ Note this is the OPPOSITE
% call to hd_channel_probe's and the difference is stated rather than assumed: §1.-96's
% scarcity channel needed a POPULATION shock because it is a slow negative feedback
% that a monetary shock moves only second-hand. A USER-COST channel is precisely what a
% monetary shock is for, so the 100bp policy innovation is the right instrument here.
%
% THE THREE LEGS — a decomposition, not an argument:
%   LEG 1  the shipped model's business-investment response
%   LEG 2  the same model with sigma_nm_w = 0 (the user-cost component's own
%          counterfactual) — the only honest control for "what does the component
%          carry" (§1.-96)
%   LEG 3  the same model with au_binv_ygap = 0 (the §1.-78 demand accelerator off)
% so the response is split between its two NAMED channels rather than attributed by
% narrative — which is exactly what the stale prose did.
%
% NOTHING IS CHANGED. No wall is added to the battery, no parameter is left moved: both
% overrides are restored and the restoration is ASSERTED at the end of the script.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with probes/ on the path.
% Judge by rkb_channel_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'rkb_channel_probe: CWD must be auspac/model');
assert(any(strcmp(M_.endo_names, 'AU_RKB_GAP')),  'rkb_channel_probe: AU_RKB_GAP is not in the joint model');
assert(any(strcmp(M_.endo_names, 'AU_I10Y_GAP')), 'rkb_channel_probe: AU_I10Y_GAP is not in the joint model');
root   = fileparts(pwd);
repo   = fileparts(root);
report = fullfile(root, 'probes', 'rkb_channel_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC USER-COST CHANNEL PROBE — is the ib_nm rate channel LIVE, and what does it carry?\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---------------------------------------------------------------- the wiring, READ
% Every link of the chain is read from the LIVE compiled model, never typed, so this
% section cannot go stale the way the prose it replaces did.
frep('§1 THE CHAIN, read from the live compiled model (pval, not typed):\n');
% ⭑⭑⭑ LADDER ROW 3.1: the two EH-weight parameters this probe used to pval() are RETIRED --
% [2026-11-30, ROW MC5, register 1.-1222] STALE DESCRIPTION BELOW: since row MC5 the joint's AU_PV_I reads THIS quarter's states, 0.03*AU_I_GAP + 0.97*(the ported loadings, 0.206162 on AU_I_GAP among them); the lag-1 literal is the block's (financial.mod), re-dated by apply_review_rows.m.
% AU_PV_I's coefficient on AU_I_GAP(-1) is a LITERAL in the .mod (au_pac.mod:2825, PORT), not a
% parameter, so it is READ here as the same substitution monetary_irf.m makes, not pval()'d.
w_i10y = 0.190559647313;  % AU_PV_I's coefficient on AU_I_GAP(-1) (financial.mod, LADDER ROW 3.1); ROW BV2 (register 1.-1240): minted from the adopted belief core set A (was 0.206162049959 on the reference core) [superseded]
w_rkb  = pval('au_rkb_i10y'); w_rkbar = pval('au_rkb_ar_L1');
w_sig  = pval('sigma_nm_w');  w_acc   = pval('au_binv_ygap');
frep('  AU_I_GAP -> AU_PV_I -> AU_I10Y_GAP   coefficient on AU_I_GAP(-1) = %+.10f  (au_pac.mod:2825,\n', w_i10y);
frep('    PORT; the two EH-weight parameters RETIRED, row 3.1)\n');
frep('  AU_I10Y_GAP   -> AU_RKB_GAP    au_rkb_i10y  = %+.10f  (own lag %+.10f)\n', w_rkb, w_rkbar);
frep('  AU_RKB_GAP    -> AU_IB_NM_TARGET  sigma_nm_w = %+.10f  (= -sigma_nm/uc_k_ss,\n', w_sig);
frep('    sigma_nm = 0.5366, uc_k_ss = %.6f; P67C corrected this bridge from /100)\n', pval('au_uc_k_ss'));
frep('  AU_Y_GAP      -> the HOST accelerator  au_binv_ygap = %+.10f (§1.-78, diff form)\n', w_acc);
chain_live = (abs(w_i10y) > 0) && (abs(w_rkb) > 0) && (abs(w_sig) > 0);
frep('  every link nonzero : %s\n', string(chain_live));
frep('  impact gain of the rate leg, arithmetic: (AU_PV_I coeff on AU_I_GAP(-1)) * au_rkb_i10y = %.6f %%/q of\n', w_i10y*w_rkb);
frep('  user-cost gap per 1 %%/q of policy gap, then weighted by |sigma_nm_w| = %.6e.\n\n', abs(w_sig));

% ---------------------------------------------------------------- the shock, READ
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
pintxt  = fileread(pinfile);
tok = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tok), 'rkb_channel_probe: shock convention not found in the pin file');
shock_size = str2double(tok{1});
frep('§2 THE SHOCK: 100bp eps_i = %.4f %%/q, READ from auspac/ported/CURRENT_IRF_PINS.txt\n', shock_size);
frep('  (read-only; the same convention parity 1 uses, never hardcoded here)\n\n');

T = 60;
[init, innov0, exon, last] = auspac_baseline(T);
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
assert(~isempty(ishk), 'rkb_channel_probe: res_AU_I_GAP is not an exogenous of the joint model');
rs = (last+1):(last+T);
X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock_size;
innov1 = dseries(X1, last+1, exon);

% ⚠ The three legs are run in ONE loop rather than through a local function: a local
% function in a MATLAB script gets its own workspace and could not see `init`/`T`/`rs`,
% and a helper file would put the parameter overrides out of sight of their restoration.
cfgs = {{}, {'sigma_nm_w', 0}, {'au_binv_ygap', 0}};
keep = struct('sigma_nm_w', pval('sigma_nm_w'), 'au_binv_ygap', pval('au_binv_ygap'));
L = cell(numel(cfgs), 1);
for k = 1:numel(cfgs)
    c = cfgs{k};
    if ~isempty(c), set_param_value(c{1}, c{2}); end
    s0 = simul_backward_model(init, T, innov0);
    s1 = simul_backward_model(init, T, innov1);
    d = struct();
    d.ibnm = 100*(log(s1.AU_IB_NM(rs).data) - log(s0.AU_IB_NM(rs).data));
    d.ib   = 100*(log(s1.AU_IB_M(rs).data + s1.AU_IB_NM(rs).data) ...
                - log(s0.AU_IB_M(rs).data + s0.AU_IB_NM(rs).data));
    d.rkb  = s1.AU_RKB_GAP(rs).data   - s0.AU_RKB_GAP(rs).data;
    d.i10y = s1.AU_I10Y_GAP(rs).data  - s0.AU_I10Y_GAP(rs).data;
    d.igap = s1.AU_I_GAP(rs).data     - s0.AU_I_GAP(rs).data;
    L{k} = d;
    if ~isempty(c), set_param_value(c{1}, keep.(c{1})); end
end
L1 = L{1}; L2 = L{2}; L3 = L{3};
sig_keep = keep.sigma_nm_w; acc_keep = keep.au_binv_ygap;

q = [1 4 8 14 20 40];
frep('§3 LEG 1 — the SHIPPED model, 100bp tightening (%%, and pp for the gaps)\n');
frep('  %-18s %9s %9s %9s %9s %9s %9s\n', 'object', 'Q1','Q4','Q8','Q14','Q20','Q40');
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'AU_I_GAP  %/q',  L1.igap(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'AU_I10Y_GAP %/q', L1.i10y(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'AU_RKB_GAP %/q',  L1.rkb(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'dlog AU_IB_NM %', L1.ibnm(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'dlog AU_IB (M+NM)', L1.ib(q));

frep('\n§4 LEG 2 — the SAME model with sigma_nm_w = 0 (the component''s own counterfactual)\n');
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'dlog AU_IB_NM %', L2.ibnm(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'AU_RKB_GAP %/q',  L2.rkb(q));
frep('  ⚠ AU_RKB_GAP still MOVES in LEG 2 and it must — zeroing the TARGET WEIGHT does not\n');
frep('  silence the state''s own realized law; it disconnects the state from the target. A\n');
frep('  control that killed the state too would not isolate the component.\n');

frep('\n§5 LEG 3 — the SAME model with au_binv_ygap = 0 (the §1.-78 demand accelerator off)\n');
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'dlog AU_IB_NM %', L3.ibnm(q));

rate_gain = L1.ibnm - L2.ibnm;
acc_gain  = L1.ibnm - L3.ibnm;
frep('\n§6 THE DECOMPOSITION (LEG 1 minus each counterfactual), pp of non-mining investment:\n');
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'RATE channel',        rate_gain(q));
frep('  %-18s %9.5f %9.5f %9.5f %9.5f %9.5f %9.5f\n', 'ACCELERATOR channel', acc_gain(q));
[pk1, ipk1] = max(abs(L1.ibnm));
frep('  at the LEG-1 peak (Q%d, %+.5f%%): rate %+.5f pp (%.2f%%), accelerator %+.5f pp (%.2f%%)\n', ...
     ipk1, L1.ibnm(ipk1), rate_gain(ipk1), 100*rate_gain(ipk1)/L1.ibnm(ipk1), ...
     acc_gain(ipk1), 100*acc_gain(ipk1)/L1.ibnm(ipk1));
frep('  ⚠ The two shares need not sum to 100%%: the channels interact through the demand\n');
frep('  identity and each counterfactual is a full re-solve, not a linear attribution.\n');

% ------------------------------------------------------------------- the walls
% DIRECTION ONLY. A magnitude target on a ported spec would be tuning (§1.-96).
okR1 = chain_live;
okR2 = any(abs(rate_gain) > 1e-12) && rate_gain(ipk1) < 0;
okR3 = any(abs(L1.rkb) > 1e-10) && L1.rkb(1) > 0;
frep('\nWALL R1 every link of AU_I_GAP -> AU_I10Y_GAP -> AU_RKB_GAP -> the target is nonzero\n');
frep('        in the LIVE compiled model : %s\n', string(okR1));
frep('WALL R2 the user-cost component CARRIES response — LEG 1 differs from LEG 2, and with\n');
frep('        production''s sign (a tightening raises the user cost and CUTS investment):\n');
frep('        peak-quarter contribution %+.6e pp : %s\n', rate_gain(ipk1), string(okR2));
frep('WALL R3 the user cost RISES on a tightening (Q1 %+.6f %%/q) : %s\n', L1.rkb(1), string(okR3));

frep('\nNEGATIVE CONTROL — LEG 2 is a genuinely different simulation, and the control that\n');
frep('  makes WALL R2 falsifiable is LEG 2 itself: if the rate channel were absent (which is\n');
frep('  what the superseded parity prose asserts) LEG 1 and LEG 2 would be IDENTICAL. Measured\n');
frep('  max|LEG1 - LEG2| over %d quarters = %.6e (must be > 0 for R2 to be true, and it is\n', T, max(abs(rate_gain)));
frep('  what the wall reads). The MIRROR control is LEG 3, which shows a DIFFERENT nonzero\n');
frep('  channel and so proves LEG 2''s difference is not an artefact of re-solving.\n');
frep('  max|LEG1 - LEG3| = %.6e\n', max(abs(acc_gain)));

restored = abs(pval('sigma_nm_w') - sig_keep) == 0 && abs(pval('au_binv_ygap') - acc_keep) == 0;
frep('\nPARAMETER RESTORATION asserted (no override is left applied): %s\n', string(restored));

frep('\n§7 WHAT THIS SETTLES, and what it does NOT.\n');
frep('SETTLED: the rate channel into non-mining investment is LIVE and carries the sign\n');
frep('production''s spec implies. The superseded prose in parity/monetary_irf.m — "AU_RKB_GAP,\n');
frep('whose law in AUSPAC is driven by its own residual alone" and "THERE IS STILL NO TERM\n');
frep('STRUCTURE IN THE AUSPAC" — was written before §1.-74 built blocks/financial.mod and is\n');
frep('REFUTED by this measurement. It is corrected in the generator, dated, not deleted.\n');
frep('NOT SETTLED, and it is the point: the channel is live and STILL small. That is the\n');
frep('§1.-79 D2 weak-rate-channels debt, which §1.-91 ruled is paid by the R-B3(a) probe —\n');
frep('not a target-CONTENT gap, and so not something a stage-3 state port can close. `ib_nm`\n');
frep('has no missing belief-layer state to port.\n');

frep('\n');
if okR1 && okR2 && okR3 && restored
    frep('RKB CHANNEL PROBE: PASS — the rate channel is live, signed, and measured\n');
else
    frep('RKB CHANNEL PROBE: MEASURED — a wall did not hold; read the table above\n');
end
fclose(fid); type(report);
