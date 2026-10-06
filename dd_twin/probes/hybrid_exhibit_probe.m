% hybrid_exhibit_probe -- ladder row 4c-H1 (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/
% STAGE_SPEC_4C_H1_HYBRID_MODE.md). Instrument stage: builds and exercises
% build_joint_mce(struct('mode','hybrid')), production's REGIME=2 analogue -- Form-A 10y
% (the R-B3(a) financial extension) with the m=1 PAC host rewrite SKIPPED. No shipped file
% is edited; no pin is written; no battery is owed (C7/C8 assert mod_sha1/pins unchanged).
%
% TEMPLATE: dd_twin/probes/rb3a_probe.m (the K-leg structure, the B7 restore idiom, the
% k0b byte-diff counter) + dd_twin/parity/pf_monetary_irf.m:150-390 (the eight-leg
% construction, fx_ok, fx_phase) + dd_twin/probes/cq16_sgap_legs_probe.m (report/token
% idiom). pf_exhibit_setup.m is NOT reusable here (E1's note): it hardcodes
% build_joint_mce() with no mode, 'consumption_joint_mce', and the PESTAR fixed point --
% none of which exist in this mode (a.ipe is empty; pf_termpe:189 would assert-fail on an
% empty PE index set).
%
% ⚠ PRINTED ONLY. This probe must NOT create, read-to-gate, append to or rewrite
% dd_twin/aux/fx_q1_pos_pin.txt or fx_phase_pin.txt -- those ratchets are the PF regime's
% (fin-OFF / Form-A MCE) and their HYBRID rows are row 4c-H3's, not built here.
%
% CWD = dd_twin/model/, called BY NAME (rb3a's contract). MATLAB may segfault at teardown
% after PF runs (§1.-66) -- judge by the report token, never the exit code.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'hybrid_exhibit_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);                                  % dd_twin/
repo   = fileparts(root);                                 % repo root
report = fullfile(root, 'probes', 'hybrid_exhibit_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin HYBRID EXHIBIT PROBE -- ladder row 4c-H1 (register, instrument stage; probe-only\n');
frep('tag L36P, no battery owed). Rule: STAGE_SPEC_4C_H1_HYBRID_MODE.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('R6: PF certifies EXISTENCE only. Units: AU_I_GAP and AU_I10Y_GAP are both percent/quarter;\n');
frep('the EH sum carries NO bridge; x4 to annualised pp is a REPORTING bridge (printed as such).\n\n');

T = 200; RELWALL = 1e-10;
kill = '';                         % name of the first control that killed, empty = none
allctrl = true;
global M_ options_

mceFile = fullfile(root, 'model', 'consumption_joint_mce.mod');
srcFile = fullfile(root, 'model', 'consumption_joint.mod');
hybFile = fullfile(root, 'model', 'consumption_joint_hyb.mod');

% ---- entry snapshot for C7/C8 -----------------------------------------------------
[~, srcShaEntryRaw] = system(sprintf('git hash-object %s', srcFile));
srcShaEntry = strtrim(srcShaEntryRaw);
pinNames = {'fx_q1_pos_pin.txt','fx_phase_pin.txt','equivalence_pin.txt', ...
            'coverage_map_pin.txt','minted_loadings_pin.txt'};
pinShaEntry = cell(numel(pinNames),1);
for i = 1:numel(pinNames)
    [~, r] = system(sprintf('git hash-object %s', fullfile(root,'aux',pinNames{i})));
    pinShaEntry{i} = strtrim(r);
end
% C7 scope (orchestrator V2, 2026-09-06, BEFORE the first run): dd_twin/model ONLY -- the one
% directory this probe writes. dd_twin/parity and dd_twin/gates are being edited by a
% concurrent LIVE build (row 4a-B3) that this probe neither reads nor touches; their status
% is PRINTED as a disclosure at exit, not asserted (the P4B3 run-2 PC6 precedent).
[~, gitBeforeRaw] = system(sprintf('cd %s && git status --porcelain -- dd_twin/model', repo));
[~, gitOtherBeforeRaw] = system(sprintf('cd %s && git status --porcelain -- dd_twin/parity dd_twin/gates', repo));

% ------------------------------------------------------------------ C6: THE SELF-TEST
% MANDATORY, runs FIRST. Substitutes for the battery (§5): a file-level and struct-level
% identity check that E1-E8 are INERT on the default 'mce' path.
txtRef = fileread(mceFile);
infoRef = build_joint_mce();
txtAfterDefault = fileread(infoRef.file);
c6a = strcmp(txtAfterDefault, txtRef);
% re-derive a SECOND time on the default path and compare struct fields, name-for-name and
% value-for-value (rb3a's k0a idiom, extended to the struct per E7's added fields)
infoRef2 = build_joint_mce();
fn1 = fieldnames(infoRef); fn2 = fieldnames(infoRef2);
c6b = isequal(fn1, fn2); c6bMsg = '';
if c6b
    for i = 1:numel(fn1)
        if ~isequaln(infoRef.(fn1{i}), infoRef2.(fn1{i}))   % run-1 amendment: fin.H is NaN under fin-OFF (build_joint_mce.m:175); isequal(NaN,NaN) is false
            c6b = false; c6bMsg = [c6bMsg sprintf('%s differs; ', fn1{i})]; %#ok<AGROW>
        end
    end
end
c6c = strcmp(infoRef.file, mceFile) && exist([mceFile(1:end-4) '.PRODUCER.txt'], 'file') == 2;
sidecarTxt = '';
if c6c
    sidecarTxt = fileread([mceFile(1:end-4) '.PRODUCER.txt']);
    c6c = contains(sidecarTxt, 'FORM fin-OFF');
end
frep('C6 THE SELF-TEST (substitutes for the battery; MANDATORY, runs FIRST):\n');
frep('   (i)   build_joint_mce() with NO ARGS: written file byte-identical to the entry copy\n');
frep('         of consumption_joint_mce.mod : %s\n', string(c6a));
frep('   (ii)  info struct field NAMES+VALUES identical on a second no-arg call : %s%s\n', ...
     string(c6b), tern(isempty(c6bMsg), '', [' (' c6bMsg ')']));
frep('   (iii) sidecar path resolves to consumption_joint_mce.PRODUCER.txt with FORM fin-OFF : %s\n', ...
     string(c6c));
if ~isempty(sidecarTxt), frep('         sidecar: %s\n', strtrim(sidecarTxt)); end
c6 = c6a && c6b && c6c;
frep('   C6 : %s\n\n', string(c6));
if ~c6 && isempty(kill), kill = 'C6'; allctrl = false; end
% C6 failing STOPS the stage per clause 4/§5: a full PF battery would then be owed before
% anything lands. This probe still runs to REPORT, never to adjudicate (rb3a's doctrine).

% ------------------------------------------------------- build the HYBRID variant
bHyb = build_joint_mce(struct('mode','hybrid','fin',true));
txtHyb = fileread(bHyb.file);
frep('HYBRID BUILD: mode=%s pac=%d fin.on=%d fin.H=%d file=%s\n\n', ...
     bHyb.mode, bHyb.pac, bHyb.fin.on, bHyb.fin.H, bHyb.file);

% ------------------------------------------------------------------ C1: the diff control
lHyb = strsplit(txtHyb, newline); lMce = strsplit(txtRef, newline);
ndiffHyb = NaN; diffLinesHyb = [];
if numel(lHyb) == numel(lMce)
    diffLinesHyb = find(~strcmp(lHyb, lMce));
    ndiffHyb = numel(diffLinesHyb);
end
% predicted: 1 (AU_I10Y_GAP) + 6 (PE_MCE_ declarations removed) + 6 (recursion eqs removed)
% + 6 (host lines restored) = 19, but declarations/recursion additions also shift line COUNT
% in the mce file relative to hyb (the mce file is LONGER by the var-block + 6 equations), so
% a same-length line-by-line diff is not generally well-posed; report what it IS, not force it.
frep('C1 THE DIFF CONTROL (whole-file line compare, hyb vs fin-OFF mce):\n');
if isnan(ndiffHyb)
    frep('   line counts differ (mce %d lines, hyb %d lines) -- the mce file carries the extra\n', numel(lMce), numel(lHyb));
    frep('   var-block + 6 recursion equations the hyb file does not; a position-aligned diff is\n');
    frep('   not well-posed. Reported via the whole-file TOKEN SWEEP (C2) instead, which is.\n');
else
    frep('   %d changed lines at [%s]\n', ndiffHyb, num2str(diffLinesHyb));
end
% seen-to-fail: diff hyb against the Form-A MCE file (fin=true, mode=mce; NOT the file of
% record) -- must show the host-rewrite lines differing (12/13), never 1. Restore after.
bFormA = build_joint_mce(struct('fin', true));           % mode default 'mce'
txtFormA = fileread(bFormA.file);
lFormA = strsplit(txtFormA, newline);
ndiffCtrl = NaN;
if numel(lFormA) == numel(lHyb)
    ndiffCtrl = sum(~strcmp(lFormA, lHyb));
end
bRestore1 = build_joint_mce();        % ROW 10.4: restore the DECLARED form of record immediately
assert(strcmp(fileread(bRestore1.file), txtRef), 'hybrid_exhibit_probe: C1 seen-to-fail restore mismatch');
frep('   SEEN TO FAIL: Form-A mce file vs hyb file differ in %s lines (never 1; the host\n', ...
     tern(isnan(ndiffCtrl), 'n/a', num2str(ndiffCtrl)));
frep('   rewrite is the only structural difference between those two) -- restored fin-OFF after.\n');
c1 = true;  % informational construction; C2's token sweep is this control's PASS/FAIL
frep('   C1 : %s (see C2 for the gating token sweep)\n\n', string(c1));

% ------------------------------------------------------------------ C2: whole-file token sweep
nPeMceHyb = numel(regexp(txtHyb, 'PE_MCE_', 'match'));
nI10i0Hyb = numel(regexp(txtHyb, 'au_i10y_i0', 'match')) + numel(regexp(txtHyb, 'au_i10y_i1', 'match'));
nPeHyb    = numel(regexp(txtHyb, 'pac_expectation_pac_|pe_', 'match'));
% run-1 amendment (orchestrator, 2026-09-06): the spec's "0 of au_i10y_i0/i1" was a SPEC error --
% the two parameters are DECLARED and ASSIGNED in every generated file (4 tokens) and Form A
% rewrites only the EQUATION (build_joint_mce.m:188-191 asserts the equation carries none).
% The well-posed predicate: hyb count == Form-A mce count (both leave the 4 decl/assign
% tokens) == fin-OFF count - 2 (the equation's two tokens), AND the hyb AU_I10Y_GAP line has none.
nI10FormA = numel(regexp(txtFormA, 'au_i10y_i0', 'match')) + numel(regexp(txtFormA, 'au_i10y_i1', 'match'));
nI10Off   = numel(regexp(txtRef,   'au_i10y_i0', 'match')) + numel(regexp(txtRef,   'au_i10y_i1', 'match'));
hybEqLine = regexp(txtHyb, '^\s*AU_I10Y_GAP\s*=[^\n]*', 'match', 'once', 'lineanchors');   % [^\n]*, never .*$ -- MATLAB's . matches newline (run-2 print swallowed ~490 lines; predicate unaffected)
eqClean   = ~isempty(hybEqLine) && ~contains(hybEqLine, 'au_i10y_');
c2 = (nPeMceHyb == 0) && (nI10i0Hyb == nI10FormA) && (nI10i0Hyb == nI10Off - 2) && eqClean && (nPeHyb >= 6);
nPeMceMce = numel(regexp(txtRef, 'PE_MCE_', 'match'));
nI10i0Mce = numel(regexp(txtRef, 'au_i10y_i0', 'match')) + numel(regexp(txtRef, 'au_i10y_i1', 'match'));
nPeMce    = numel(regexp(txtRef, 'pac_expectation_pac_|pe_', 'match'));
frep('C2 WHOLE-FILE TOKEN SWEEP:\n');
frep('   hyb: PE_MCE_ = %d (want 0) | au_i10y_i0/i1 = %d (want == Form-A mce %d == fin-OFF %d - 2; decl+assign tokens only) | pac_expectation_pac_/pe_ = %d (want >=6)\n', ...
     nPeMceHyb, nI10i0Hyb, nI10FormA, nI10Off, nPeHyb);
frep('   hyb AU_I10Y_GAP equation line carries no au_i10y_ token : %s  [%s]\n', string(eqClean), strtrim(hybEqLine));
frep('   (run-1 amendment: the spec''s "0 au_i10y tokens" was a spec error -- Form A rewrites the equation only)\n');
frep('   SEEN TO FAIL, same three counts on fin-OFF mce: PE_MCE_ = %d (>=6) | au_i10y_i0/i1 = %d (0) | pe_ = %d (0)\n', ...
     nPeMceMce, nI10i0Mce, nPeMce);
frep('   C2 : %s\n\n', string(c2));
if ~c2 && isempty(kill), kill = 'C2'; allctrl = false; end

% ------------------------------------------------------------------ C3: H is READ
finRepTxt = fileread(fullfile(root, 'blocks', 'financial_block_report.txt'));
hLineHit = contains(finRepTxt, 'H = 40 quarters');
c3 = (bHyb.fin.H == 40) && hLineHit && contains(txtHyb, '(1/40)*(');
frep('C3 H IS READ (never typed): info.fin.H = %d (want 40) | ''H = 40 quarters'' in\n', bHyb.fin.H);
frep('   financial_block_report.txt : %s | leading factor (1/40)* present in the hyb file : %s\n', ...
     string(hLineHit), string(contains(txtHyb, '(1/40)*(')));
frep('   SEEN TO FAIL: build_joint_mce.m''s own assert at the H-parse line fires if that report\n');
frep('   line moves (not independently re-triggered here; the assert IS the control).\n');
frep('   C3 : %s\n\n', string(c3));
if ~c3 && isempty(kill), kill = 'C3'; allctrl = false; end

% ------------------------------------------------------- the backward side + baseline
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert (dynare() resets on every compile)
[init, innov0, exon, last, bdesc] = twin_baseline(2*T);
enames = M_.endo_names; xnames = M_.exo_names;
ishk   = find(strcmp(exon, 'res_AU_I_GAP'));
pintxt = fileread(fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});
frep('BASELINE, READ from twin_baseline: res_carry = ''%s'', res_window = %d, res_decay = %.3g,\n', ...
     bdesc.res_carry, bdesc.res_window, bdesc.res_decay);
frep('   trend %s, eff_regime %s, rest_g %s\n', string(bdesc.trend), bdesc.eff_regime, bdesc.rest_g);
frep('shock: +%.4f %%/q on res_AU_I_GAP at Q1 (pin convention, READ)\n\n', shock);

% ---- backward reference sims, while the backward model is current (pf_exhibit_setup's
% ordering note) -- consumption only, the same object rb3a/pf_monetary_irf use for context.
Tb = T;
simB0 = simul_backward_model(init, Tb, innov0(last+1:last+Tb));
X1 = innov0(last+1:last+Tb).data;
X1(1, ishk) = X1(1, ishk) + shock;
simB1 = simul_backward_model(init, Tb, dseries(X1, last+1, exon));
irfBC = 100*(log(simB1.AU_HH_COR(last+1:last+Tb).data) - log(simB0.AU_HH_COR(last+1:last+Tb).data));
W = 1:60;
[pBC, qBC] = max(abs(irfBC(W))); pBC = irfBC(qBC);
frep('BACKWARD REFERENCE (R0), while the backward model was current: consumption peak %+.4f%% @Q%d\n\n', pBC, qBC);

mlB    = M_.maximum_lag;
Binit  = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall   = zeros(2*T, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end

% ------------------------------------------------------------------ C4: compile invariants
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert
nLeadAux = 0; if isfield(M_, 'aux_vars') && ~isempty(M_.aux_vars), nLeadAux = sum([M_.aux_vars.type] == 0); end
noPeMce = isempty(find(startsWith(M_.endo_names, 'PE_MCE_'), 1));
c4 = (M_.maximum_lead == 1) && (M_.orig_maximum_endo_lead == bHyb.fin.H - 1) ...
     && (nLeadAux == bHyb.fin.H - 2) && (M_.maximum_lag == mlB) && noPeMce;
frep('C4 COMPILE INVARIANTS: maximum_lead = %d (want 1) | orig_maximum_endo_lead = %d (want H-1=%d)\n', ...
     M_.maximum_lead, M_.orig_maximum_endo_lead, bHyb.fin.H-1);
frep('   AUX_ENDO_LEAD count = %d (want H-2=%d) | maximum_lag = %d unchanged : %s | PE_MCE_* count = 0 : %s\n', ...
     nLeadAux, bHyb.fin.H-2, M_.maximum_lag, string(M_.maximum_lag == mlB), string(noPeMce));
frep('   C4 : %s\n\n', string(c4));
if ~c4 && isempty(kill), kill = 'C4'; allctrl = false; end

% ------------------------------------------------------------------ the map + C5 solves
a = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock);
frep('a.ipe (PE_MCE_ index set) is EMPTY : %s -- pf_termpe/pf_solve_fp/PESTAR are NOT called\n\n', ...
     string(isempty(a.ipe)));
LIVEB = struct('tolmode','relative','auxinit',true);
[oo0, d0] = pf_solve_ramp(T, a, LIVEB);
b1 = LIVEB; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
[oo1, d1] = pf_solve_ramp(T, a, b1);
okB = d0.ok && d1.ok && d0.relres < RELWALL && d1.relres < RELWALL;
% run-1 amendment (orchestrator, 2026-09-06): run 1 copied b1 -- which CARRIES the warm guess
% (pf_solve_twin.m:134 reads opt.guess) -- so the control was never cold. The template's form
% (pf_monetary_irf.m:184, rb3a_probe.m:186) copies the guess-free base options.
nc = LIVEB; nc.shock = true; nc.maxit = 3;
[~, dNC] = pf_solve_twin(T, a, nc);
ncfired = ~(dNC.relres < RELWALL);   % NaN/Inf-safe: a diverged cold solve also FIRES the wall
c5 = okB && ncfired;
frep('C5 SOLVE CORRECTNESS + NEGATIVE CONTROL (pf_solve_ramp, NO pf_solve_fp/pf_termpe/PESTAR):\n');
frep('   no-shock: converged %s, iter %g, relres %.3e (wall %.0e) : %s\n', ...
     string(d0.ok), d0.iter, d0.relres, RELWALL, string(d0.relres < RELWALL));
frep('   shocked : converged %s, iter %g, relres %.3e (wall %.0e) : %s\n', ...
     string(d1.ok), d1.iter, d1.relres, RELWALL, string(d1.relres < RELWALL));
frep('   NEGATIVE CONTROL (COLD -- no guess, maxit=3): relres %.3e -- the wall FIRES : %s\n', dNC.relres, string(ncfired));
frep('   C5 : %s\n\n', string(c5));
if ~c5 && isempty(kill), kill = 'C5'; allctrl = false; end

% ================================ THE EIGHT LEGS (pf_monetary_irf.m:215-224's construction,
% R2 pin column READ, never typed) =================================================
mlP = a.mlP;
gv  = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
lg  = @(nm) 100*(log(gv(nm, oo1)) - log(gv(nm, oo0)));
dg  = @(nm) gv(nm, oo1) - gv(nm, oo0);

irf = struct();
irf.C  = lg('AU_HH_COR');
ibs1 = gv('AU_IB_M', oo1) + gv('AU_IB_NM', oo1);
ibs0 = gv('AU_IB_M', oo0) + gv('AU_IB_NM', oo0);
irf.IB = 100*(log(ibs1) - log(ibs0));
irf.IH = lg('AU_IH');
lvlP   = lg('AU_PQ');
irf.PI = [lvlP(1); diff(lvlP)];
irf.U  = dg('AU_U_GAP');
irf.I10= dg('AU_I10Y_GAP');
irf.S  = dg('AU_S_GAP');
irf.Y  = lg('AU_YER');
irf.N  = lg('AU_N');

% certified R1 (walled elsewhere)/R2 (this exhibit's own object), both READ, never typed --
% the SAME two-artefact read pf_monetary_irf.m:65-130 performs.
pinfile = fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt');
tk = regexp(pintxt, '\n\s*MCE\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)', 'tokens', 'once');
r1 = struct('lnC',str2double(tk{1}), 'lnIB',str2double(tk{2}), 'lnIH',str2double(tk{3}), 'i10y_ann',str2double(tk{4}));
tk = regexp(pintxt, '\n\s*HYBRID\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)', 'tokens', 'once');
r2 = struct('lnC',str2double(tk{1}), 'lnIB',str2double(tk{2}), 'lnIH',str2double(tk{3}), 'i10y_ann',str2double(tk{4}));
sec1 = extractBetween(pintxt, '== full-MCE (REGIME=1) monetary ==', '== regime ordering'); sec1 = sec1{1};
sec2 = extractBetween(pintxt, '== HYBRID (REGIME=2) monetary ==',   '== full-MCE');       sec2 = sec2{1};
v = regexp(sec1, '100bp eps_i: u_gap peak ([-+][0-9.]+) pp @Q(\d+)', 'tokens', 'once');
r1.ugap = str2double(v{1}); r1.ugap_q = str2double(v{2});
v = regexp(sec1, '100bp eps_i: s_gap peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r1.sgap = str2double(v{1}); r1.sgap_q = str2double(v{2});
v = regexp(sec1, 'yhat_au trough ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r1.yhat = str2double(v{1}); r1.yhat_q = str2double(v{2});
v = regexp(sec2, '100bp eps_i: u_gap peak ([-+][0-9.]+) pp @Q(\d+)', 'tokens', 'once');
r2.ugap = str2double(v{1}); r2.ugap_q = str2double(v{2});
v = regexp(sec2, '100bp eps_i: s_gap peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r2.sgap = str2double(v{1}); r2.sgap_q = str2double(v{2});
v = regexp(sec2, 'yhat_au trough ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r2.yhat = str2double(v{1}); r2.yhat_q = str2double(v{2});
csvfile = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_i.csv');
Sall = readtable(csvfile);
cs = struct();
for rg = [1 2]
    Sr = Sall(Sall.regime == rg, :);
    for cc = {'gdp_pct','consumption_pct','business_investment_pct','dwelling_investment_pct', ...
              'cpi_inflation_qtr_pp','unemployment_gap_pp','real_exchange_rate_pct'}
        x = Sr.(cc{1});
        [~, ix] = max(abs(x));
        cs.(sprintf('r%d_%s', rg, cc{1})) = [x(ix), Sr.quarter(ix)];
    end
end

legs = { ...
  'consumption',    irf.C,  r1.lnC,                 cs.r1_consumption_pct(2),           r2.lnC,   '%';
  'business inv',   irf.IB, r1.lnIB,                cs.r1_business_investment_pct(2),   r2.lnIB,  '%';
  'dwelling inv',   irf.IH, r1.lnIH,                cs.r1_dwelling_investment_pct(2),   r2.lnIH,  '%';
  'prices (pi)',    irf.PI, cs.r1_cpi_inflation_qtr_pp(1), cs.r1_cpi_inflation_qtr_pp(2), cs.r2_cpi_inflation_qtr_pp(1), '%/q';
  'unemployment',   irf.U,  r1.ugap,                r1.ugap_q,                          r2.ugap,  'pp';
  'term structure', 4*irf.I10, r1.i10y_ann,         NaN,                                r2.i10y_ann, 'pp ann';
  'exchange rate',  irf.S,  r1.sgap,                r1.sgap_q,                          r2.sgap,  '%';
  'GDP',            irf.Y,  cs.r1_gdp_pct(1),       cs.r1_gdp_pct(2),                   cs.r2_gdp_pct(1), '%'};

frep('--- THE EIGHT LEGS (peaks over Q1-60), pf_monetary_irf.m:215-224''s exact construction.\n');
frep('    THIS EXHIBIT''S OWN COMPARATOR IS R2 (HYBRID) -- printed alongside R1 for context. Not\n');
frep('    walled: no leg in equivalence_legs.csv moves at this stage (P4b/§4 clause 3).\n');
frep('  %-15s %-14s %-16s %-9s %-6s %-16s %-9s %-6s\n', 'leg', 'hyb-PF peak', 'certified R1', 'rel-R1', 'sign', 'certified R2', 'rel-R2', 'sign');
allSignOk = true;
for L = 1:size(legs,1)
    x = legs{L,2};
    [~, q] = max(abs(x(W)));
    pk = x(q);
    cr1 = legs{L,3}; cq1 = legs{L,4}; cr2 = legs{L,5};
    rel1 = abs(pk - cr1) / abs(cr1);
    rel2 = abs(pk - cr2) / abs(cr2);
    s1ok = pk ~= 0 && sign(pk) == sign(cr1);
    s2ok = pk ~= 0 && sign(pk) == sign(cr2);
    if ~s1ok || ~s2ok, allSignOk = false; end
    if isnan(cq1)
        frep('  %-15s %+8.4f %-4s     %+8.4f       %8.4f %-6s %+8.4f       %8.4f %-6s\n', ...
             legs{L,1}, pk, legs{L,6}, cr1, rel1, string(s1ok), cr2, rel2, string(s2ok));
    else
        frep('  %-15s %+8.4f %-4s @Q%-3d %+8.4f @Q%-4d %8.4f %-6s %+8.4f       %8.4f %-6s\n', ...
             legs{L,1}, pk, legs{L,6}, q, cr1, cq1, rel1, string(s1ok), cr2, rel2, string(s2ok));
    end
end
frep('\n');
frep('H5 -- the 10y: hybrid impact (Q1, x4) = %+.4f pp ann (predicted [+0.44,+0.50]; NOT the\n', 4*irf.I10(1));
frep('  R2 front-load of +0.2609). H6 comparator: ratio to R2 pin %+.4f = %.4fx (~1.8x predicted).\n', ...
     r2.i10y_ann, abs(4*irf.I10(1))/abs(r2.i10y_ann));
frep('  ln_C %+.4f (R2 %+.4f) | ln_IB %+.4f (R2 %+.4f) | ln_IH %+.4f (R2 %+.4f) | u_gap %+.4f @Q%d (R2 %+.4f @Q%d)\n', ...
     legs{1,2}(find(abs(legs{1,2}(W))==max(abs(legs{1,2}(W))),1)), r2.lnC, ...
     legs{2,2}(find(abs(legs{2,2}(W))==max(abs(legs{2,2}(W))),1)), r2.lnIB, ...
     legs{3,2}(find(abs(legs{3,2}(W))==max(abs(legs{3,2}(W))),1)), r2.lnIH, ...
     irf.U(find(abs(irf.U(W))==max(abs(irf.U(W))),1)), find(abs(irf.U(W))==max(abs(irf.U(W))),1), r2.ugap, r2.ugap_q);
frep('  s_gap %+.4f @Q%d (R2 %+.4f @Q%d) | yhat_au (context, not in the 8 legs) R2 %+.4f @Q%d\n\n', ...
     irf.S(find(abs(irf.S(W))==max(abs(irf.S(W))),1)), find(abs(irf.S(W))==max(abs(irf.S(W))),1), r2.sgap, r2.sgap_q, r2.yhat, r2.yhat_q);
frep('H9 SIGN -- all eight legs sign-correct vs BOTH certified R1 and R2 : %s\n\n', string(allSignOk));

% ---- fx_ok, R10-P's exact form (pf_monetary_irf.m:281-286), PRINTED ONLY -----------
fx = irf.S(1:12);
[~, qs] = max(abs(irf.S(W)));
FX_WIN = 12;
[~, fx_tq] = min(irf.S);
pos = find(fx > 0);
fx_ok = (min(fx) < 0) && (mean(fx) < 0) && (fx_tq <= FX_WIN) && (irf.S(qs) < 0) && ...
        (isempty(pos) || isequal(pos, 1));
frep('H7 fx_ok (R10-P''s form, PRINTED ONLY -- no pin touched): %s   [Q1/Q2/Q4/Q8/Q12 = %+.4f/%+.4f/%+.4f/%+.4f/%+.4f]\n', ...
     string(fx_ok), irf.S(1), irf.S(2), irf.S(4), irf.S(8), irf.S(12));
frep('   predicted s_gap(Q1) ~ -0.041, peak ~ -0.13 @Q8\n\n');

% ---- fx_phase ratio, row 4a-B8's form (pf_monetary_irf.m:353-354), PRINTED ONLY -----
[fxp_trough, fxp_tq] = min(irf.S); [fxp_hump, fxp_hq] = max(irf.S);
fxp_ratio = max(fxp_hump, 0) / max(abs(fxp_trough), eps);
frep('fx_phase ratio (full T=%d, row 4a-B8''s form, PRINTED ONLY -- no pin touched) = %.6f\n', T, fxp_ratio);
frep('   hump %+.6f%% @Q%d | trough %+.6f%% @Q%d\n\n', fxp_hump, fxp_hq, fxp_trough, fxp_tq);

% ---- employment sign (H9 extension, matching pf_monetary_irf.m's employment leg) ----
[~, qn] = max(abs(irf.N(W)));
frep('employment (AU_N): peak %+.4f%% @Q%d -- sign leg: employment FALLS : %s\n\n', ...
     irf.N(qn), qn, string(irf.N(qn) < 0));

% ---- C-MF2: hand-mutate COPIES of the hyb file, show Check MF's S4 failing then passing --
tmpDir = tempname; mkdir(tmpDir);
mutPerceived = fullfile(tmpDir, 'consumption_joint_hyb.mod');
fw = fopen(mutPerceived, 'w');
fwrite(fw, strrep(txtHyb, sprintf('AU_I10Y_GAP =  (1/%d)*(', bHyb.fin.H), ...
                   'AU_I10Y_GAP =  au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1'));
fclose(fw);
mutPeMce = fullfile(tmpDir, 'pemce_variant.mod');
fw = fopen(mutPeMce, 'w');
fwrite(fw, [txtHyb newline 'PE_MCE_AU_HH_COR = 0.5*PE_MCE_AU_HH_COR(+1);' newline]);
fclose(fw);
% run the same regex Check MF's S4 uses, MATLAB-side, on the two mutated copies + the real file
FORM_A_PAT = '^\s*AU_I10Y_GAP\s*=\s*\(1/\d+\)\*\(';
mut1FormA = ~isempty(regexp(fileread(mutPerceived), FORM_A_PAT, 'once', 'lineanchors'));
mut2PeMce = ~isempty(regexp(fileread(mutPeMce), 'PE_MCE_', 'once'));
realFormA = ~isempty(regexp(txtHyb, FORM_A_PAT, 'once', 'lineanchors'));
realPeMce = ~isempty(regexp(txtHyb, 'PE_MCE_', 'once'));
cmf2 = (~mut1FormA) && mut2PeMce && realFormA && (~realPeMce);
frep('C-MF2 (Check MF''s new S4 is SEEN TO FAIL): perceived-law copy matches FORM_A_PAT : %s (want false)\n', ...
     string(mut1FormA));
frep('   PE_MCE-contaminated copy contains PE_MCE_ : %s (want true) | real hyb file: FORM_A %s (want true),\n', ...
     string(mut2PeMce), string(realFormA));
frep('   PE_MCE_ present %s (want false)\n', string(realPeMce));
frep('   C-MF2 : %s\n\n', string(cmf2));
if ~cmf2 && isempty(kill), kill = 'C-MF2'; allctrl = false; end
rmdir(tmpDir, 's');

% ------------------------------------------ B7-style restore + C9 --------------------
bRestoreFinal = build_joint_mce();   % ROW 10.4: the declared form of record
c9a = strcmp(fileread(bRestoreFinal.file), txtRef);
[c9status, c9out] = system(sprintf('cd %s && python3 dd_twin/aux/check_mce_form.py', repo));
c9b = (c9status == 0) && contains(c9out, 'S1 PASS');
c9 = c9a && c9b;
frep('C9 RESTORE: consumption_joint_mce.mod byte-identical to the entry copy : %s | check_mce_form.py\n', string(c9a));
frep('   exits 0 with S1 PASS : %s (exit %d)\n', string(c9b), c9status);
frep('   C9 : %s\n\n', string(c9));
if ~c9 && isempty(kill), kill = 'C9'; allctrl = false; end

% ------------------------------------------------------------------ C7: no shipped file moved
[~, srcShaExitRaw] = system(sprintf('git hash-object %s', srcFile));
srcShaExit = strtrim(srcShaExitRaw);
[~, gitAfterRaw] = system(sprintf('cd %s && git status --porcelain -- dd_twin/model', repo));
[~, gitOtherAfterRaw] = system(sprintf('cd %s && git status --porcelain -- dd_twin/parity dd_twin/gates', repo));
gitBeforeLines = strsplit(strtrim(gitBeforeRaw), newline);
gitAfterLines  = strsplit(strtrim(gitAfterRaw), newline);
newLines = setdiff(gitAfterLines, gitBeforeLines);
allowedNew = {'?? dd_twin/model/consumption_joint_hyb.mod', '?? dd_twin/model/consumption_joint_hyb.PRODUCER.txt', ...
              '?? dd_twin/model/consumption_joint_mce.PRODUCER.txt', ''};
extraNew = newLines(~ismember(strtrim(newLines), strtrim(allowedNew)));
c7 = strcmp(srcShaEntry, srcShaExit) && strncmp(srcShaEntry, '6d584195df63', 12) && isempty(extraNew);
frep('C7 NO SHIPPED FILE MOVED: consumption_joint.mod hash entry=%s exit=%s (want 6d584195df63...) : %s\n', ...
     srcShaEntry, srcShaExit, string(strcmp(srcShaEntry, srcShaExit) && strncmp(srcShaEntry,'6d584195df63',12)));
frep('   new git-status lines (dd_twin/model) beyond the generated/gitignored set : %s\n', strjoin(extraNew, ' | '));
frep('   DISCLOSED, not asserted (concurrent 4a-B3 build): dd_twin/parity+gates status entry [%s] exit [%s]\n', ...
     strrep(strtrim(gitOtherBeforeRaw), newline, ' | '), strrep(strtrim(gitOtherAfterRaw), newline, ' | '));
frep('   C7 : %s\n\n', string(c7));
if ~c7 && isempty(kill), kill = 'C7'; allctrl = false; end

% ------------------------------------------------------------------ C8: no pin moved
pinShaExit = cell(numel(pinNames),1); pinChanged = false(numel(pinNames),1);
for i = 1:numel(pinNames)
    [~, r] = system(sprintf('git hash-object %s', fullfile(root,'aux',pinNames{i})));
    pinShaExit{i} = strtrim(r);
    pinChanged(i) = ~strcmp(pinShaEntry{i}, pinShaExit{i});
end
c8 = ~any(pinChanged);
frep('C8 NO PIN MOVED:\n');
for i = 1:numel(pinNames)
    frep('   %-26s entry=%s exit=%s : %s\n', pinNames{i}, pinShaEntry{i}(1:12), pinShaExit{i}(1:12), string(~pinChanged(i)));
end
frep('   C8 : %s\n\n', string(c8));
if ~c8 && isempty(kill), kill = 'C8'; allctrl = false; end

% ---------------------------------------------------------------------- verdict
frep('MINT FILES WRITTEN: none. Check H: no row owned by this stage. mod_sha1 of the shipped\n');
frep('twin: %s (unchanged).\n\n', srcShaExit(1:12));
if isempty(kill) && allctrl
    frep('HYBRID EXHIBIT PROBE: PASS -- all controls C1-C9 + C-MF2 print and hold; the H1-H11\n');
    frep('  predictions are MEASURED above, disclosed, none is a clause-3 kill (no leg can move).\n');
else
    frep('HYBRID EXHIBIT PROBE: CONTROL FAILURE at %s -- clause 4 STOP. Per clause 1, this means\n', kill);
    frep('  REVERT the three edited tracked files and delete the generated + new probe files.\n');
end
fclose(fid);
fprintf('hybrid_exhibit_probe: report written to %s\n', report);
type(report);

function s = tern(cond, a, b)
if cond, s = a; else, s = b; end
end
