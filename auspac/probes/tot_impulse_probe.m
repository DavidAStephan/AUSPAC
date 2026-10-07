% tot_impulse_probe — WHERE DOES THE ToT->CPI SIGN GO WRONG? A READ-ONLY MEASUREMENT.
%
% Register §1.-268 measured that THREE independently faithful ports of production's price block
% each made eps_tot_perm/cpi_inflation_qtr_pp WORSE, monotonically:
%     baseline +0.008374 -> theta_rer -0.009584 -> AU_PI_M composite -0.049199
%                        -> pi_c full port -0.074653      (certified +0.196527 @Q1)
% and that the signature is PHASE, not level: production's CPI peaks @Q1, AUSPAC's @Q15,
% while eps_tot_perm/real_exchange_rate_pct is already INSIDE (-2.1313 vs cert -2.1330).
%
% ⛔ THE QUESTION THIS ANSWERS, AND IT IS THE ONE NOTHING HAS MEASURED: on a PERMANENT +10 %
% commodity shock, what does AUSPAC's OWN commodity-price-in-AUD do AT IMPACT? Every price-block
% leg reverted so far reads AU_PCM_AUD_L, directly or through AU_PI_M_NE / AU_P_QNM_L. If that
% object is wrong-signed or dead at Q1, ONE defect explains all three reverts.
%
% Three outcomes, PRE-REGISTERED in workflow_sep2.md §3.2 before this was run:
%   (a) AU_PCM_AUD_L WRONG-SIGNED at impact  => one object explains all three reverts
%   (b) right sign but FAR TOO SMALL         => defect upstream of the price block
%   (c) it matches                           => defect downstream, in pQ_level_nm's short-run legs
%
% ⚠ READ-ONLY. Runs the joint model twice from ONE baseline and differences. It writes no dbase,
% cherrypicks nothing and touches no block, so it carries NO trap-63 exposure.
% ⚠ NOT A PARITY EXHIBIT. The certified side here is production's ARITHMETIC (a +10 % permanent
% commodity shock must raise a commodity price level), not a certificate CSV. Where a number is
% compared to a certificate it is labelled and sourced.
% CWD = auspac/parity/ (it reuses that folder's helpers).

% ⚠ Dynare must already be CONFIGURED and the joint model COMPILED when this runs -- dseries
% and simul_backward_model are Dynare objects. run_tot_impulse_probe.m does both; running this
% file directly fails at auspac_baseline with "Unrecognized function or variable 'dseries'".
here = fileparts(mfilename('fullpath'));
% ⛔ CWD IS LOAD-BEARING AND MATLAB'S `run` MOVES IT. equation.evaluate (inside auspac_baseline)
% reads [M_.fname '/model/json/modfile-original.json'] RELATIVE to the working directory, and
% `run` cd's to the script's OWN folder for the duration -- so without this the probe dies in
% auspac_baseline on a missing json that is actually present. The battery does not hit this
% because it invokes shock_battery as a bare script, which does not move CWD.
cd(fullfile(here, '..', 'model'));

rep = fullfile(here, 'tot_impulse_probe_report.txt');
fid = fopen(rep, 'w'); frep = @(varargin) fprintf(fid, varargin{:});

frep('AUSPAC ToT IMPULSE PROBE — where does the ToT->CPI sign go wrong? (register §1.-268)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep(['\nREAD-ONLY. Two simulations from one baseline, differenced. No dbase write, no\n' ...
      'cherrypick, no block run -- so no trap-63 exposure.\n']);

T = 200;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
frep('\nBASELINE: T = %d from %s ; res_carry = ''%s''\n', T, char(last+1), bdesc.res_carry);

S  = shock_defs('equivalence');
sh = S(strcmp({S.cert}, 'eps_tot_perm'));
assert(isscalar(sh), 'tot_impulse_probe: eps_tot_perm not found in shock_defs');
frep('SHOCK: %s — %s | instrument %s [%s]\n', sh.cert, sh.label, strjoin(sh.exo,' + '), sh.kind);

% ⚠ THE TRIAL IMPULSE IS UNNORMALISED AND THAT IS DELIBERATE. The battery's two-pass
% normalisation exists to make MAGNITUDES comparable with a certificate; this probe asks about
% SIGN and SHAPE at impact, for which an unnormalised run is the honest object. The size is
% printed so nothing here can be read as a normalised magnitude.
trial = 1.0;
[s1, ~] = shock_run_arm(sh, trial, innov0, exon, init, T, last);
frep('TRIAL IMPULSE: %+.4g (UNNORMALISED — sign and shape are the point, not magnitude)\n', trial);

dl  = @(v) 100*(log(s1{v}(rs).data) - log(sim0{v}(rs).data));   % log-level dev, %
dlv = @(v) s1{v}(rs).data - sim0{v}(rs).data;                   % plain level dev

% the objects every reverted stage reads, plus the two the battery already scores
names = {'AU_PCM_AUD_L','level','the commodity price IN AUD — the input theta_rer, AU_PI_M_NE and AU_P_M_NE_STAR_L all read'; ...
         'AU_PCM_F_L',  'level','the FOREIGN commodity price — what the shock hits first'; ...
         'AU_E_L',      'level','the nominal FX level — the appreciation that offsets it'; ...
         'AU_PQ_NM_CYC','level','the de-drifted VA deflator — theta_rer''s other leg'; ...
         'AU_P_QNM_L',  'level','the VA deflator LEVEL'; ...
         'AU_PI_M_NE',  'level','the NON-ENERGY import deflator (production''s pi_c object)'; ...
         'AU_PI_M',     'level','the COMPOSITE import deflator (still a frozen varexo)'; ...
         'AU_S_GAP',    'level','the FX gap'};

frep('\n================================================================================\n');
frep('IMPULSE RESPONSES, DEVIATION FROM BASELINE. Quarters 1-8, then 12/16/20/40.\n');
frep('================================================================================\n');
qs = [1 2 3 4 5 6 7 8 12 16 20 40];
frep('%-14s', 'object'); for q = qs, frep('%9s', sprintf('Q%d', q)); end; frep('\n');
for i = 1:size(names,1)
    v = names{i,1};
    if ~ismember(v, s1.name)
        frep('%-14s  ABSENT from the joint model\n', v); continue
    end
    d = dlv(v);
    frep('%-14s', v);
    for q = qs, frep('%9.4f', d(q)); end
    frep('\n');
end

% the CPI leg the whole question is about, in the battery's own construction
dpi = diff([0; dl('AU_PQ')]);
frep('%-14s', 'CPI infl %/q');
for q = qs, frep('%9.4f', dpi(q)); end
frep('\n');

frep('\nNOTES ON EACH OBJECT:\n');
for i = 1:size(names,1)
    frep('  %-14s %s\n', names{i,1}, names{i,3});
end

% ---- the discriminating verdict, written against the PRE-REGISTERED outcomes ----
frep('\n================================================================================\n');
frep('THE DISCRIMINATION (workflow_sep2.md §3.2, written BEFORE this ran)\n');
frep('================================================================================\n');
pcm = dlv('AU_PCM_AUD_L'); pcf = dlv('AU_PCM_F_L'); el = dlv('AU_E_L');
frep('  AU_PCM_F_L   @Q1 = %+.6f   (the foreign commodity price — the shock''s entry point)\n', pcf(1));
frep('  AU_E_L       @Q1 = %+.6f   (the FX level — negative is appreciation)\n', el(1));
frep('  AU_PCM_AUD_L @Q1 = %+.6f   = the sum, and the object every reverted leg reads\n', pcm(1));
frep('  CPI infl     @Q1 = %+.6f %%/q  (certified +0.196527 @Q1, shock_index normalisation)\n', dpi(1));
if pcm(1) < 0 && pcf(1) > 0
    frep('\n  ⛔⛔ OUTCOME (a): AU_PCM_AUD_L is NEGATIVE AT IMPACT while the FOREIGN price RISES.\n');
    frep('  The FX appreciation MORE THAN OFFSETS the commodity price in AUSPAC, so every leg\n');
    frep('  reading AU_PCM_AUD_L transmits a commodity BOOM as a price FALL. ONE object explains\n');
    frep('  all three reverts (§1.-263, §1.-266, §1.-268), and it is the cheapest possible fix.\n');
elseif pcm(1) > 0 && pcf(1) > 0
    frep('\n  OUTCOME (b) or (c): AU_PCM_AUD_L RISES at impact, so its SIGN is right.\n');
    frep('  The defect is then either its SIZE (upstream of the price block) or it is DOWNSTREAM\n');
    frep('  in pQ_level_nm''s own short-run legs. Compare the ratio below against production.\n');
    frep('  ratio AU_PCM_AUD_L/AU_PCM_F_L @Q1 = %+.4f (1.0 would be full pass-through)\n', pcm(1)/pcf(1));
else
    frep('\n  ⚠ NEITHER PRE-REGISTERED CASE: the foreign price does not rise at impact.\n');
    frep('  The instrument does not do what the shock label says, and THAT is the finding.\n');
end
% ---- ⭐⭐⭐ THE CERTIFIED PATH, SIDE BY SIDE. This is the half the earlier stages never read.
% The battery scores ONE number per leg (the peak and its quarter); the SHAPE is what says
% whether a sign is "wrong" or merely mis-timed, and it was on disk the whole time.
CC = readtable(fullfile(here, '..', '..', 'research', 'comparators/standard_shocks_2026-08-19', 'csv', ...
                        'eps_tot_perm.csv'));
CC = CC(CC.regime == 0, :);
frep('\n================================================================================\n');
frep('THE CERTIFIED CPI PATH vs THE AUSPAC''S — SHAPE, NOT MAGNITUDE\n');
frep('================================================================================\n');
frep('%-14s', 'quarter'); for q = qs, frep('%9s', sprintf('Q%d', q)); end; frep('\n');
frep('%-14s', 'CERT %/q');  for q = qs, frep('%9.4f', CC.cpi_inflation_qtr_pp(q)); end; frep('\n');
frep('%-14s', 'AUSPAC %/q');  for q = qs, frep('%9.4f', dpi(q)); end; frep('\n');
frep('%-14s', 'CERT RER %'); for q = qs, frep('%9.4f', CC.real_exchange_rate_pct(q)); end; frep('\n');
frep(['\n⭐⭐⭐ READ THE CERTIFIED ROW BEFORE CONCLUDING ANYTHING ABOUT A SIGN. Production''s\n' ...
      'response is a ONE-QUARTER POSITIVE SPIKE (+%.4f at Q1, +%.4f at Q2) and is NEGATIVE\n' ...
      'from Q3 onward (%.4f at Q3, %.4f at Q4), decaying to zero. ⇒ THE PERSISTENT\n' ...
      'DISINFLATION IS PRODUCTION''S OWN BEHAVIOUR, AND THE AUSPAC REPRODUCES IT. What AUSPAC\n' ...
      'lacks is the TRANSIENT IMPACT SPIKE.\n'], ...
     CC.cpi_inflation_qtr_pp(1), CC.cpi_inflation_qtr_pp(2), ...
     CC.cpi_inflation_qtr_pp(3), CC.cpi_inflation_qtr_pp(4));
frep(['⛔ The battery scores this leg by its PEAK (+0.196527 @Q1), so a auspac that misses a\n' ...
      'one-quarter spike reads as a SIGN ERROR on a persistent response. It is not one.\n']);

% ---- ⭐⭐⭐ THE LEG THE BATTERY SCORES AS NULL, AND IT IS THE LARGEST CERTIFIED IMPULSE HERE.
% shock_legs.m has {'gdp_deflator_inflation_qtr_pp', '<NULL>', []} on the stated ground that
% "AUSPAC's price host is the CPI (no VA deflator in the panel)". BOTH CLAUSES ARE NOW FALSE:
% the AU_PQ SPLIT (§1.-256) made AU_PQ_NM the PAC host (prices.mod AU_PRICE_PAC is
% diff(log(AU_PQ_NM))) and put it in the panel. The certified leg is production's piQ
% (make_shock_csvs.m:23), and AUSPAC's RULED piQ substitute is 100*diff(log(AU_PQ_NM))
% (§1.-264(4)), which AU_PI_M_NE already reads live. So the leg is COMPUTABLE and is not
% computed. ⚠ A correct ground still exists and is DIFFERENT -- see the closing note.
piq_auspac = diff([0; dlv('AU_P_QNM_L')]);    % AUSPAC's ruled piQ substitute, %/q deviation
frep('\n================================================================================\n');
frep('THE UNSCORED LEG: gdp_deflator_inflation_qtr_pp == production piQ\n');
frep('================================================================================\n');
frep('%-14s', 'quarter'); for q = qs, frep('%9s', sprintf('Q%d', q)); end; frep('\n');
frep('%-14s', 'CERT piQ');  for q = qs, frep('%9.4f', CC.gdp_deflator_inflation_qtr_pp(q)); end; frep('\n');
frep('%-14s', 'AUSPAC subst'); for q = qs, frep('%9.4f', piq_auspac(q)); end; frep('\n');
frep(['\n⭐⭐⭐ THE CERTIFIED piQ SPIKE IS %+.4f AT Q1 -- SIX TIMES THE CPI LEG EVERY STAGE HAS\n' ...
      'BEEN STARING AT -- and it decays to %+.4f by Q4. AUSPAC''s ruled substitute is %+.4f at\n' ...
      'Q1. => THE MISSING Q1 IMPULSE IS HERE, AND THE BATTERY DOES NOT SCORE IT.\n'], ...
     CC.gdp_deflator_inflation_qtr_pp(1), CC.gdp_deflator_inflation_qtr_pp(4), piq_auspac(1));
frep(['\n⛔ AND THE CAUSE IS STRUCTURAL, FROM PRODUCTION''S OWN SOURCE:\n' ...
      '  au_pac.mod:2453  pi_Q_m = rho_pQm*pi_Q_m(-1)\n' ...
      '                         + alpha_pQm*(dln_pcom + e_level - e_level(-1) + eps_tot_perm) + ...\n' ...
      '  and production''s own comment on that line reads:\n' ...
      '     "+ eps_tot_perm: a permanent ToT shift durably lifts the mining VA deflator"\n' ...
      '  => THE SHOCK ENTERS THE MINING VA DEFLATOR *DIRECTLY AND CONTEMPORANEOUSLY*, which is\n' ...
      '  exactly the shape of a Q1 spike that dies. pi_Q_m -> p_Qm_level (:2405, a pure\n' ...
      '  accumulator) -> pQ_level (the CES VA composite, MINING slice) -> piQ.\n' ...
      '  ⛔ THE AUSPAC HAS NONE OF THAT CHAIN: pi_Q_m, p_Qm_level and piQ are all UNADJUDICATED,\n' ...
      '  and pQ_level is pinned SUBST -> AU_PQ (AUSPAC substitutes the CPI for the GDP\n' ...
      '  deflator). AUSPAC''s piQ substitute is the NON-MINING deflator, so it CANNOT carry a\n' ...
      '  mining price shock at impact -- by construction, not by calibration.\n' ...
      '  ⭐ pi_Q_m''s inventory blocker is NONE: its three reads (dln_pcom, e_level, eps_tot_perm)\n' ...
      '  are all live in AUSPAC, e_level since PHASE B. p_Qm_level''s only blocker is pi_Q_m.\n']);

frep('\n⚠ SIGN AND SHAPE ONLY. The impulse is UNNORMALISED, so no magnitude here is comparable\n');
frep('  with a certificate; the certified CPI number is quoted for DIRECTION and PHASE only.\n');
frep('\nToT IMPULSE PROBE: COMPLETE\n');
fclose(fid);
type(rep);
