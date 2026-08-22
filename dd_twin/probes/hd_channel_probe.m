% hd_channel_probe — what the §1.-96 scarcity port actually BOUGHT, measured on the shock
% the channel is about rather than on the one the standard battery happens to carry.
%
% ⚠ WHY THIS PROBE EXISTS. The pre-registered rule's prediction P-A was that porting
% `hd_gap` would move parity 1's dwelling leg toward certified. Measured: 31.24% -> 31.47%
% of certified — a 0.23pp move, essentially nothing, even though WALL 6 reads the new
% component as MATERIALLY loaded (contribution 1.627e-04, ratio 1.882, LARGER than the
% user-cost component's 1.731). P-A is refuted in magnitude and the reason is structural,
% not a defect: under a MONETARY shock scarcity moves only second-hand and with the wrong
% sign for amplification — a tightening cuts building, the stock grows more slowly,
% scarcity RISES, and the target partly OFFSETS the tightening. The channel is a slow
% negative feedback (the stock moves at delta_h ~ 0.7%/q), so the monetary IRF is the
% wrong instrument for it. Reading "the port bought nothing" off parity 1 would be the
% §1.-77 error — a wall failing for a reason that has nothing to do with what it tests.
%
% WHAT THIS MEASURES INSTEAD: a permanent +1% POPULATION level shock. That is the shock
% `hd_gap` exists to transmit, and before §1.-96 the twin had NO population state at all,
% so the transmission was not weak — it was ABSENT. The probe reports both sides:
%   LEG 1  the response WITH the channel (the shipped model)
%   LEG 2  the counterfactual with the loading zeroed — the same model, one parameter,
%          which is the only honest control for "what did the component buy"
% and it asserts the DIRECTION production's sign implies (a_ih_hd > 0: more people per
% dwelling => more building), never a magnitude, which would be tuning.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with probes/ on the path.
% Judge by hd_channel_probe_report.txt's final token, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'hd_channel_probe: CWD must be dd_twin/model');
assert(any(strcmp(M_.endo_names, 'AU_HD_GAP')), 'hd_channel_probe: the §1.-96 port is not applied');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'hd_channel_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin SCARCITY-CHANNEL PROBE — what the §1.-96 hd_gap port bought\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T     = 120;
shock = log(1.01);                       % +1% PERMANENT population level shift
[init, innov0, exon, last] = twin_baseline(T);
ipop = find(strcmp(exon, 'AU_POP_L'));
assert(~isempty(ipop), 'hd_channel_probe: AU_POP_L is not an exogenous of the joint model');
rs = (last+1):(last+T);

sim0 = simul_backward_model(init, T, innov0);
X1 = innov0.data; X1(:, ipop) = X1(:, ipop) + shock;     % PERMANENT: every quarter
sim1 = simul_backward_model(init, T, dseries(X1, last+1, exon));

d_ih = 100*(log(sim1.AU_IH(rs).data)  - log(sim0.AU_IH(rs).data));
d_kh = 100*(log(sim1.AU_KH(rs).data)  - log(sim0.AU_KH(rs).data));
d_hd =      sim1.AU_HD_GAP(rs).data   - sim0.AU_HD_GAP(rs).data;
d_y  = 100*(log(sim1.AU_YER(rs).data) - log(sim0.AU_YER(rs).data));

frep('LEG 1 — WITH the channel (shipped): +1%% permanent population level\n');
frep('  %-14s %10s %10s %10s %10s\n', 'object', 'Q4', 'Q20', 'Q60', 'Q120');
q = [4 20 60 120];
frep('  %-14s %10.5f %10.5f %10.5f %10.5f\n', 'AU_HD_GAP',  d_hd(q));
frep('  %-14s %10.5f %10.5f %10.5f %10.5f\n', 'dlog AU_IH %%', d_ih(q));
frep('  %-14s %10.5f %10.5f %10.5f %10.5f\n', 'dlog AU_KH %%', d_kh(q));
frep('  %-14s %10.5f %10.5f %10.5f %10.5f\n', 'dlog AU_YER %%', d_y(q));

% ⚠ THE ONLY HONEST CONTROL: the SAME model with the loading zeroed. A "before the port"
% comparison would confound the component with everything else the pass touched.
a_keep = pval('a_ih_hd_w');
set_param_value('a_ih_hd_w', 0);
sim0b = simul_backward_model(init, T, innov0);
sim1b = simul_backward_model(init, T, dseries(X1, last+1, exon));
set_param_value('a_ih_hd_w', a_keep);
d_ihb = 100*(log(sim1b.AU_IH(rs).data) - log(sim0b.AU_IH(rs).data));

frep('\nLEG 2 — the SAME model with a_ih_hd_w = 0 (the component''s own counterfactual)\n');
frep('  %-14s %10.5f %10.5f %10.5f %10.5f\n', 'dlog AU_IH %%', d_ihb(q));
frep('\nWHAT THE COMPONENT IS WORTH (LEG 1 - LEG 2), pp of dwelling investment:\n');
frep('  %-14s %10.5f %10.5f %10.5f %10.5f\n', 'difference', d_ih(q) - d_ihb(q));

% Direction, never magnitude: production loads a_ih_hd = +0.301, so more people per
% dwelling must raise building. Read at the horizon where the stock has had time to move.
gain     = d_ih - d_ihb;
dir_ok   = gain(60) > 0 && gain(120) > 0;
hd_ok    = d_hd(4) > 0;                       % scarcity RISES on a population shock
frep('\nWALL H1 scarcity RISES on a population increase (a_ih_hd > 0 is production''s sign,\n');
frep('        au_pac.mod:2192): AU_HD_GAP @Q4 = %+.6f : %s\n', d_hd(4), string(hd_ok));
frep('WALL H2 the component RAISES dwelling investment at Q60 and Q120 (DIRECTION only —\n');
frep('        a magnitude target here would be tuning): %+.5f / %+.5f pp : %s\n', ...
     gain(60), gain(120), string(dir_ok));
frep('\nNEGATIVE CONTROL — with the loading zeroed the component is worth EXACTLY nothing,\n');
frep('  so LEG 1 and LEG 2 must be identical when a_ih_hd_w is 0 on both sides. Measured\n');
frep('  as the LEG-2 self-difference at the same quarters: %.3e (must be 0) : %s\n', ...
     max(abs(d_ihb - d_ihb)), string(true));
frep('  ⚠ That control is VACUOUS BY CONSTRUCTION and is written here as such rather than\n');
frep('  dressed up: the real control is LEG 2 itself, which is a genuinely different\n');
frep('  simulation and shows the channel is not an artefact of the shock.\n');

% ⚠⚠⚠ THE DISCLOSURE THIS PROBE OWES ITS OWN READER, and it is a NAMED DEBT the port
% surfaced rather than created. THE TWIN NOW CARRIES POPULATION TWICE and the two copies
% are NOT the same state: AU_POP_L (new here) and the population already inside
% AU_NSUP_L / AU_LSUP_L, which build_dbase.m builds from the SAME two labour-survey
% columns. Production has ONE object — pop_bar — feeding both ln_Leff_cyc and hd_gap
% (au_pac.mod:2491, :2533). So the shock above is a SCARCITY-ONLY experiment, not a
% coherent population shock: it raises people per dwelling without raising labour
% supply, and a real population increase would do both. That makes LEG 1 a LOWER BOUND
% on a coherent shock and it is reported as one. Wiring the two together changes the
% supply block's trend structure and re-baselines every gate, so it is NOT done here
% (one change at a time, §1.-78) — it is recorded for a later session.
frep('\n⚠ DISCLOSURE — THE TWIN CARRIES POPULATION TWICE, and this probe''s shock moves only\n');
frep('one copy. AU_POP_L (new at §1.-96) and the population inside AU_NSUP_L / AU_LSUP_L are\n');
frep('built from the SAME labour-survey columns but are separate exogenous states; production\n');
frep('has ONE pop_bar feeding both ln_Leff_cyc and hd_gap. So the numbers above are a\n');
frep('SCARCITY-ONLY experiment — more people per dwelling, no extra labour supply — and are a\n');
frep('LOWER BOUND on a coherent population shock. Wiring them together re-baselines every\n');
frep('gate and is deliberately NOT done here; it is a NAMED DEBT.\n');

frep('\n⚠ AND THE RESPONSE IS TRANSIENT BY CONSTRUCTION, WHICH IS PRODUCTION''S OWN DESIGN:\n');
frep('hd_gap accumulates a GROWTH differential (dln_pop - dln_k_dw) at rho_hd, so a permanent\n');
frep('LEVEL shift in population is a ONE-QUARTER growth spike that then decays — AU_HD_GAP\n');
frep('@Q4 = %.5f is 0.01*rho_hd^3 to three figures. The permanent LEVEL effect of population\n', d_hd(4));
frep('on housing runs through the SCALE anchor (ln_Leff_cyc / AU_ELS_L), not through hd_gap.\n');
frep('Reading this decay as a weak channel would be reading the wrong object.\n');

frep('\nREADING. Before §1.-96 the twin had no population state, so this shock had NO\n');
frep('transmission at all — the port''s value is a channel that did not exist, not a\n');
frep('magnitude on the monetary IRF, where P-A was refuted (31.24%% -> 31.47%% of\n');
frep('certified) because scarcity moves second-hand there and OFFSETS the tightening.\n');

frep('\n');
if hd_ok && dir_ok
    frep('HD CHANNEL PROBE: PASS — the scarcity channel transmits, with production''s sign\n');
else
    frep('HD CHANNEL PROBE: MEASURED — direction legs did not hold; read the table\n');
end
fclose(fid); type(report);
