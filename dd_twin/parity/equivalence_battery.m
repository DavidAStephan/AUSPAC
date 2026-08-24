% equivalence_battery — THE EQUIVALENCE TEST (driver research/NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md
% §0/§1; rule research/dd_twin_irf_equiv_2026-08-24/DECISION_RULE_P51.md, pre-registered).
%
% For EVERY leg of ALL TEN certified shocks: twin-R0 vs the certified ll-R0 CSV, adjudicated as
%   INSIDE            inside the RULED certificate band (sign exact, |dq| <= DQ, |ln ratio| <= LX)
%   NEAR(chain)       outside it but inside the DIAGNOSTIC band (reported, never INSIDE)
%   ATTRIBUTED(PD-n)  a RATIFIED permanent difference licenses every missed tier
%   ATTRIBUTED(unported:blk)  a PORT row licenses every missed tier AND the block is DERIVED (P51 §4)
%   NULL              the certified column has no twin counterpart (NAMED)
%   DEFECT            none of the above — the product of this driver
%
% EXTENSION, NOT A FORK (driver §2): shock_defs('equivalence') / shock_run_arm / shock_base_of /
% shock_legs / twin_baseline are the battery's own helpers. The band and the ledger are READ
% (dd_twin/aux/equivalence_ledger.txt), never typed here. Writes NOTHING in the sealed record.
%
% CWD CONTRACT: CWD = dd_twin/model/, called BY NAME with parity/ on the path. Judge by
% equivalence_report.txt's final token after the run settles, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'equivalence_battery: CWD must be dd_twin/model');
root    = fileparts(pwd); repo = fileparts(root);
csvdir  = fullfile(repo, 'research', 'standard_shocks_2026-08-19', 'csv');
ledgerf = fullfile(root, 'aux', 'equivalence_ledger.txt');
report  = fullfile(root, 'parity', 'equivalence_report.txt');
legcsv  = fullfile(root, 'parity', 'equivalence_legs.csv');
assert(isfolder(csvdir) && isfile(ledgerf));

fid  = fopen(report, 'w');  frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin EQUIVALENCE TEST — all ten certified shocks, every leg adjudicated\n');
frep('driver research/NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md; rule DECISION_RULE_P51.md (pre-registered)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---- the anchor (verified, never assumed) ----
ANCHOR = '81152876c356c591092d579de017fe671ace2b20';
[st, out] = system(sprintf('cd %s && git hash-object dynare/au_pac.mod', repo));
anchor_ok = (st == 0) && strcmp(strtrim(out), ANCHOR);
frep('\nCERTIFIED ANCHOR: git hash-object dynare/au_pac.mod = %s ; ANCHOR HOLDS : %s\n', strtrim(out), string(anchor_ok));
assert(anchor_ok, 'equivalence_battery: the reference vintage MOVED — stop (driver §2).');
[~, twh] = system(sprintf('cd %s && git hash-object dd_twin/model/consumption_joint.mod', repo));
frep('TWIN .mod: git hash-object = %s\n', strtrim(twh));

% ---- THE RULED BAND (BAND_PROPOSAL.md §4, ruled 2026-08-24) — typed ONCE, here, and echoed ----
LX_CERT = log(1 + 0.07);  DQ_CERT = 1;      % B-STRICT: the certificate band
LX_CHAIN= log(1 + 0.36);  DQ_CHAIN= 8;      % B-CHAIN : diagnostic only
NEGL = 1e-2; NEGL_ESC = 5e-2; PHQ = 0.95;   % P40 C2/C3, unchanged
frep('\nTHE RULED BAND: CERTIFICATE = sign exact & |dq| <= %d & |ln(twin/cert)| <= %.4f (=7 %%)\n', DQ_CERT, LX_CERT);
frep('                DIAGNOSTIC  = sign exact & |dq| <= %d & |ln(twin/cert)| <= %.4f (=36 %%) -> NEAR(chain)\n', DQ_CHAIN, LX_CHAIN);
frep('                permanent shocks: level-at-horizon test, no phase term (P40 C2)\n');

% ---- THE LEDGER (READ) ----
L = read_ledger(ledgerf);
frep('\nTHE LEDGER (READ from %s): %d entries — %d RATIFIED, %d PORT\n', ledgerf, numel(L), ...
     sum(strcmp({L.status},'RATIFIED')), sum(strcmp({L.status},'PORT')));

% ---- the twin baseline and the shared machinery ----
IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
T  = 200;
[init, innov0, exon, last, bdesc] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);
LEGS = shock_legs(rs);
S    = shock_defs('equivalence');
frep('\nTWIN BASELINE (READ): T = %d from %s ; res_carry ''%s''/%d ; trend %s\n', T, char(last+1), ...
     bdesc.res_carry, bdesc.res_window, string(bdesc.trend));

% launch-quarter expenditure shares for the GDP decomposition (P51 §4(b)) — DERIVED
Y0 = sim0.AU_YER(last+1).data;
SH = struct('consumption_pct', sim0.AU_HH_COR(last+1).data/Y0, ...
            'business_investment_pct', (sim0.AU_IB_M(last+1).data+sim0.AU_IB_NM(last+1).data)/Y0, ...
            'dwelling_investment_pct', sim0.AU_IH(last+1).data/Y0, ...
            'govt_consumption_pct', sim0.AU_G(last+1).data/Y0, ...
            'exports_pct', sim0.AU_X(last+1).data/Y0, ...
            'imports_pct', -sim0.AU_M(last+1).data/Y0);
frep('GDP DECOMPOSITION SHARES (launch quarter, twin, used on BOTH sides — disclosed): C %.3f IB %.3f IH %.3f G %.3f X %.3f M %.3f\n', ...
     SH.consumption_pct, SH.business_investment_pct, SH.dwelling_investment_pct, SH.govt_consumption_pct, SH.exports_pct, -SH.imports_pct);

% leg -> OWNING BLOCK (the twin object's block; 'ported' = at full fidelity; identities/derived handled in P51 §4)
OWN = containers.Map( ...
 {'gdp_pct','consumption_pct','business_investment_pct','dwelling_investment_pct','govt_consumption_pct', ...
  'exports_pct','imports_pct','unemployment_rate_pp','unemployment_gap_pp','cpi_inflation_qtr_pp', ...
  'policy_rate_ann_pp','policy_rate_qtr_pp','real_exchange_rate_pct'}, ...
 {'identity','ported:consumption','ib_nm','housing','fiscal','exports','imports','employment','employment','pQ', ...
  'policy','policy','financial'});
BLOCKS = {'mining','ib_nm','employment','housing','pQ','wages','exports','imports','fiscal','policy','financial','supply','belief-architecture','consumption-remainder','yhat_nm'};

tot = struct('inside',0,'near',0,'pd',0,'up',0,'null',0,'negl',0,'esc',0,'defect',0,'legs',0,'objm',0);
UPC = containers.Map(BLOCKS, num2cell(zeros(1,numel(BLOCKS))));
DEF = {}; ROWS = {};

for k = 1:numel(S)
    sh = S(k);
    if ~sh.primary, continue, end                       % primary arms only (P40 C5)
    ixr = IX(strcmp(IX.shock, sh.cert), :); target = ixr.target_size;
    frep('\n\n================================================================================\n');
    frep('%s — %s\n', upper(sh.cert), sh.label);
    frep('================================================================================\n');
    frep('  certified normalisation : %s -> %+.4f ; twin instrument %s [%s]\n', string(ixr.normalised_to), target, strjoin(sh.exo,' + '), sh.kind);
    C = readtable(fullfile(csvdir, [sh.cert '.csv'])); C = C(C.regime == 0, :); HC = height(C);

    % two-pass normalisation (P40 §2(3))
    % ⚠⚠ THE PASS-1 PROBE SCALE STEPS DOWN (P66). It was fixed at 1.0, which is not an
    % economic shock but a probe for the base — and a unit innovation is only safe while every
    % host damps it. P66 ported production's own government ECM, where rho_g = 0.85 multiplies
    % the GROWTH DEVIATION against an error correction of only b0_g = 0.05, so a unit res_AU_G
    % compounds roughly 1/(1-0.85) before the EC bites and the backward solver dies inside
    % Dynare rather than returning a flag. The MAP IS PRODUCTION'S OWN and is not the problem;
    % the probe was. The ladder is the §1.-90/§1.-94 pattern already used for the mega-shock:
    % step down until the run returns finite, and REPORT the scale used rather than hiding it.
    % A base measured at a smaller probe is BETTER conditioned, not worse — the pass that
    % follows rescales to the certified target either way.
    p1 = 1.0; s1 = []; 
    while true
        try
            [s1try, ~] = shock_run_arm(sh, p1, innov0, exon, init, T, last);
            if all(isfinite(s1try.AU_YER(rs).data)), s1 = s1try; break; end
        catch
        end
        p1 = p1 / 100;
        if p1 < 1e-8
            frep('  ⛔ PASS-1 PROBE FAILED at every scale down to 1e-8 — reported, not worked around\n');
            break
        end
    end
    if isempty(s1)
        frep('  ⛔ NO FINITE PASS-1 RUN; this shock contributes no legs (P51 K3 class)\n'); continue
    end
    if p1 ~= 1.0
        frep('  ⚠ pass-1 probe scale STEPPED DOWN to %.0e (the host is nonlinear at 1.0; P66)\n', p1);
    end
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;   % base is per UNIT probe
    if abs(b1) < 1e-12
        frep('  ⛔ NORMALISATION BASE %.3e BELOW THE 1e-12 FLOOR — MEASURED STRUCTURAL FACT, no legs (P51 K3)\n', b1); continue
    end
    % P40 §2(3)'s two-pass, EXTENDED to up to four passes (P51 addendum, recorded in the findings memo:
    % eps_g's first run landed 4.5 % off at pass 2 — the twin is nonlinear in a 3 %-of-GDP impulse).
    % Passes stop as soon as the K3 wall (1 %) is met; the seven battery shocks already met it at pass 2.
    scale = target / b1; npass = 1; b2 = b1;
    while true
        [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
        normerr = abs(b2 - target)/abs(target);
        frep('  normalisation pass %d: scale %+.6g -> achieved %+.6g (err %.3f %%)\n', npass, scale, b2, 100*normerr);
        if normerr < 0.01 || npass >= 4, break, end
        scale = scale * target / b2;
    end
    frep('  normalisation: base(pass1) %+.6g ; final err %.3f %% (rule P40 K3 wall 1 %%: %s) ; %s\n', ...
         b1, 100*normerr, string(normerr < 0.01), dbg);
    if normerr >= 0.01
        frep('  ⚠⚠ K3: TIER-3 (magnitude) verdicts on this shock are NOT LIKE-FOR-LIKE; sign and phase survive a monotone rescale.\n');
    end

    % ---- pass A: every leg's raw measurement ----
    M = struct();
    for j = 1:size(LEGS,1)
        cname = LEGS{j,1}; cv = C.(cname); [~, cq] = max(abs(cv)); cp = cv(cq); clr = cv(end);
        m = struct('cname',cname,'null',isempty(LEGS{j,3}),'cert',NaN,'cq',cq,'twin',NaN,'tq',NaN, ...
                   'ph_un',false,'negl',false,'esc',false,'sign',false,'dq',NaN,'lr',NaN,'need','', ...
                   'inside',false,'near',false,'twinpath',[],'certpath',cv,'objm',false);
        if m.null, M.(cname) = m; continue, end
        % C4 (rule P40, reused unchanged): the one shock-specific object break — production's
        % u_meas_rep is a CYCLICAL deviation that excludes the NAIRU shift itself.
        m.objm = strcmp(sh.cert, 'eps_ustar') && strcmp(cname, 'unemployment_rate_pp');
        x = LEGS{j,3}(s1, sim0); [~, tq] = max(abs(x)); tp = x(tq); tlr = x(end);
        m.ph_un = (cq >= PHQ*HC);
        if m.ph_un, cref = clr; tref = tlr; else, cref = cp; tref = tp; end
        m.cert = cref; m.twin = tref; m.tq = tq; m.twinpath = x;
        m.negl = abs(cref) < NEGL; m.esc = m.negl && abs(tref) > NEGL_ESC;
        m.sign = (tref ~= 0) && (sign(tref) == sign(cref));
        m.dq   = tq - cq;
        if m.sign, m.lr = log(abs(tref)/abs(cref)); else, m.lr = NaN; end
        need = '';
        if ~m.sign, need = [need '1']; end
        if ~m.ph_un && abs(m.dq) > DQ_CERT, need = [need '2']; end
        if ~m.sign || abs(m.lr) > LX_CERT, need = [need '3']; end
        m.need = need;
        m.inside = isempty(need) && ~m.negl;
        m.near   = ~m.inside && m.sign && (m.ph_un || abs(m.dq) <= DQ_CHAIN) && abs(m.lr) <= LX_CHAIN;
        M.(cname) = m;
    end

    % ---- pass B: adjudication in P51 §1 precedence, with §4's derivation ----
    frep('\n  %-30s %-22s %-22s %-6s %-5s %-8s %s\n', 'certified leg', 'CERTIFIED (R0)', 'TWIN', 'sign', 'dq', 'ln-ratio', 'VERDICT');
    frep('  %s\n', repmat('-',1,118));
    for j = 1:size(LEGS,1)
        cname = LEGS{j,1}; m = M.(cname); tot.legs = tot.legs + 1;
        if m.null
            tot.null = tot.null + 1; v = 'NULL'; why = 'no twin counterpart, NAMED';
            frep('  %-30s %+10.6f @Q%-4d      <NULL>                                     NULL LEG, NAMED\n', cname, C.(cname)(m.cq), m.cq);
            ROWS(end+1,:) = {sh.cert, cname, NaN, m.cq, NaN, NaN, '', NaN, NaN, v, why}; %#ok<SAGROW>
            continue
        end
        if m.objm
            tot.objm = tot.objm + 1; v = 'OBJECT-MISMATCH/UNAVAILABLE'; why = 'P40 C4: production u_meas_rep is a cyclical deviation excluding the NAIRU shift; no comparable twin object';
            frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s\n', cname, m.cert, qtag(m,HC), m.twin, m.tq, '', '', '', v);
            ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.twin, m.tq, '', m.dq, m.lr, v, why}; %#ok<SAGROW>
            continue
        end
        if m.negl
            tot.negl = tot.negl + 1; v = 'CERT-NEGLIGIBLE'; why = 'certified |peak| < 1e-2';
            if m.esc, tot.esc = tot.esc + 1; v = 'CERT-NEGLIGIBLE ⛔ ESCALATED'; why = 'production says nothing happens, the twin says something does'; end
            frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s\n', cname, m.cert, qtag(m,HC), m.twin, m.tq, '', '', '', v);
            ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.twin, m.tq, '', m.dq, m.lr, v, why}; %#ok<SAGROW>
            continue
        end
        if m.inside
            tot.inside = tot.inside + 1; v = 'INSIDE'; why = 'inside the certificate band';
        else
            [v, why, blk] = adjudicate(sh.cert, cname, m, M, L, OWN, SH, DQ_CERT);
            switch v
              case 'ATTRIBUTED(PD)',  tot.pd = tot.pd + 1;
              case 'ATTRIBUTED(UP)',  tot.up = tot.up + 1; UPC(blk) = UPC(blk) + 1; v = sprintf('ATTRIBUTED(unported:%s)', blk);
              case 'DEFECT',          tot.defect = tot.defect + 1; DEF{end+1} = sprintf('%s / %-28s tiers %s missed (cert %+.6f @Q%d, twin %+.6f @Q%d) — %s', sh.cert, cname, m.need, m.cert, m.cq, m.twin, m.tq, why); %#ok<SAGROW>
            end
            if strncmp(v,'ATTRIBUTED',10), v = sprintf('%s %s', v, sprintf('[%s]', blk)); end
            if m.near, tot.near = tot.near + 1; v = [v ' · NEAR(chain)']; end
        end
        frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s\n', cname, m.cert, qtag(m,HC), m.twin, m.tq, ...
             ternary(m.sign,'ok','MISS'), dqtag(m), lrtag(m), v);
        if ~m.inside, frep('  %30s   tiers missed %-4s : %s\n', '', m.need, wrapt(why, 80, 38)); end
        ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.twin, m.tq, m.need, m.dq, m.lr, v, why}; %#ok<SAGROW>
    end
end

% ---- the null-port shock (eps_ibar_us) is not in shock_defs: NAMED here from the ledger ----
frep('\n\n================================================================================\n');
frep('EPS_IBAR_US — NULL PORT (shock_battery_report.txt''s derived verdict; ledger UP-financial-null)\n');
frep('================================================================================\n');
frep('  the whole shock is ATTRIBUTED(unported:financial): no foreign rate anywhere in the twin (0/0, control fires 2).\n');
UPC('financial') = UPC('financial') + 1; tot.up = tot.up + 1;
ROWS(end+1,:) = {'eps_ibar_us','*',NaN,NaN,NaN,NaN,'123',NaN,NaN,'ATTRIBUTED(unported:financial) [financial]','NULL PORT — the foreign leg of UIP is unported (UP-financial-null)'};

% ---- summary + token ----
frep('\n\n================================================================================\nSUMMARY\n================================================================================\n');
frep('  legs evaluated %d ; NULL %d ; CERT-NEGLIGIBLE %d (escalated %d) ; OBJECT-MISMATCH %d\n', tot.legs, tot.null, tot.negl, tot.esc, tot.objm);
frep('  INSIDE (certificate band)            : %d\n', tot.inside);
frep('  NEAR(chain) (diagnostic band only)   : %d\n', tot.near);
frep('  ATTRIBUTED to a RATIFIED entry       : %d\n', tot.pd);
frep('  ATTRIBUTED to an UNPORTED block      : %d\n', tot.up);
for b = 1:numel(BLOCKS), if UPC(BLOCKS{b}) > 0, frep('      %-24s %d\n', BLOCKS{b}, UPC(BLOCKS{b})); end, end
frep('  ⛔ DEFECT                             : %d\n', tot.defect);
for q = 1:numel(DEF), frep('      %s\n', DEF{q}); end
frep('\n  ⛔ WHAT THIS DOES NOT CLAIM: DIAGNOSTIC mode (driver §0). An ATTRIBUTED(unported) leg is a\n');
frep('     recorded claim against a PORT row, not a certificate; the per-block counts are the ratchet\n');
frep('     the port sessions must drive down. Nothing here is conformance evidence for production (R6).\n');
bl = ''; for b = 1:numel(BLOCKS), if UPC(BLOCKS{b}) > 0, bl = [bl sprintf('%s %d, ', BLOCKS{b}, UPC(BLOCKS{b}))]; end, end %#ok<AGROW>
frep('\nEQUIVALENCE (DIAGNOSTIC): INSIDE %d; NEAR %d; ATTRIBUTED-LEDGER %d; ATTRIBUTED-UNPORTED %d [%s]; NULL %d; DEFECT %d\n', ...
     tot.inside, tot.near, tot.pd, tot.up, strtrim(regexprep(bl, ', $', '')), tot.null, tot.defect);
fclose(fid);

% ---- machine-readable legs ----
Tb = cell2table(ROWS, 'VariableNames', {'shock','leg','cert','cert_q','twin','twin_q','tiers_missed','dq','lr','verdict','why'});
writetable(Tb, legcsv);
fprintf('equivalence_battery: report %s ; legs %s\n', report, legcsv);
type(report);

% ===================================================================== local functions
function L = read_ledger(f)
L = struct('id',{},'status',{},'tiers',{},'legs',{},'shocks',{},'cap',{},'block',{},'text',{});
txt = splitlines(fileread(f));
for i = 1:numel(txt)
    t = strtrim(txt{i}); if isempty(t) || t(1) == '#', continue, end
    p = strtrim(split(t, '|')); assert(numel(p) == 8, 'equivalence_ledger.txt: bad row %d', i);
    L(end+1) = struct('id',p{1},'status',p{2},'tiers',p{3},'legs',{split_list(p{4})},'shocks',{split_list(p{5})}, ...
                      'cap',str2double(p{6}),'block',p{7},'text',p{8}); %#ok<AGROW>
end
end
function c = split_list(s), if isempty(s), c = {}; else, c = strtrim(split(s, ','))'; end, end
function ok = licenses(e, shock, leg, need, lr)
ok = (any(strcmp(e.shocks,'*')) || any(strcmp(e.shocks,shock))) && (any(strcmp(e.legs,'*')) || any(strcmp(e.legs,leg)));
if ~ok, return, end
for t = need, if ~any(e.tiers == t), ok = false; return, end, end
if any(need == '3') && ~isnan(e.cap) && (isnan(lr) || abs(lr) > e.cap), ok = false; end
end
function [v, why, blk] = adjudicate(shock, leg, m, M, L, OWN, SH, DQ)
% P51 §1 precedence with §4's derivation. Returns 'ATTRIBUTED(PD)' | 'ATTRIBUTED(UP)' | 'DEFECT'.
blk = '';
% 3. a RATIFIED entry licensing every missed tier
for e = L(strcmp({L.status},'RATIFIED'))
    if licenses(e, shock, leg, m.need, m.lr), v = 'ATTRIBUTED(PD)'; blk = e.id; why = sprintf('%s: %s', e.id, e.text); return, end
end
% 4. derive the candidate block(s), in order
cands = {}; how = '';
own = OWN(leg);
switch leg
  case 'gdp_pct'
    comps = {'consumption_pct','business_investment_pct','dwelling_investment_pct','govt_consumption_pct','exports_pct','imports_pct'};
    q = m.cq; if m.ph_un, q = numel(m.certpath); end
    contrib = zeros(1,numel(comps));
    for c = 1:numel(comps)
        mc = M.(comps{c}); if isnan(mc.twin), continue, end
        contrib(c) = SH.(comps{c}) * (mc.twinpath(q) - mc.certpath(q));
    end
    [~, o] = sort(abs(contrib), 'descend');
    how = sprintf('GDP decomposition at Q%d: ', q);
    for c = o, how = [how sprintf('%s %+.3f; ', strrep(comps{c},'_pct',''), contrib(c))]; end %#ok<AGROW>
    for c = o(1:min(2,end))
        cands{end+1} = block_of(comps{c}, shock, OWN); %#ok<AGROW>
    end
  case {'unemployment_rate_pp','unemployment_gap_pp'}
    g = M.gdp_pct;
    if g.inside, cands = {'employment'}; how = 'GDP is INSIDE, so the miss is the labour block''s own (Okun)';
    else, [~, ~, gb] = adjudicate(shock, 'gdp_pct', g, M, L, OWN, SH, DQ); cands = {gb, 'employment'}; how = sprintf('inherits gdp_pct (Okun) -> %s', gb); end
  case {'policy_rate_ann_pp','policy_rate_qtr_pp'}
    u = M.unemployment_gap_pp; p = M.cpi_inflation_qtr_pp;
    if (u.inside || u.negl || u.objm) && (p.inside || p.negl || p.objm), cands = {'policy','belief-architecture'}; how = 'both Taylor inputs INSIDE/negligible, so the rule or the perceived law';
    else
        wu = ternary(u.inside || u.negl || u.objm, 0, abs(nz(u.lr)) + 10*~u.sign); wp = ternary(p.inside || p.negl, 0, abs(nz(p.lr)) + 10*~p.sign);
        if wu >= wp, [~,~,ub] = adjudicate(shock,'unemployment_gap_pp',u,M,L,OWN,SH,DQ); cands = {ub,'policy'}; how = sprintf('inherits the worse Taylor input unemployment_gap_pp -> %s', ub);
        else, cands = {'pQ','policy'}; how = 'inherits the worse Taylor input cpi_inflation_qtr_pp -> pQ'; end
    end
  case 'consumption_pct'      % the PORTED block: the mapping-defect detector (P51 §4(e))
    ins = {'gdp_pct','unemployment_gap_pp','policy_rate_qtr_pp','cpi_inflation_qtr_pp'};
    worst = ''; ww = 0;
    for c = 1:numel(ins), mi = M.(ins{c}); if mi.inside || mi.negl || mi.objm, continue, end
        w = abs(nz(mi.lr)) + 10*~mi.sign + 0.1*abs(nz(mi.dq)); if w > ww, ww = w; worst = ins{c}; end, end
    if isempty(worst)
        if strcmp(m.need, '3'), cands = {'consumption-remainder'}; how = 'every input INSIDE; magnitude alone misses -> the block''s own unported remainders';
        else, v = 'DEFECT'; why = sprintf('PORTED block misses tiers %s while EVERY input (gdp, u_gap, policy rate, cpi) is INSIDE — a mapping defect in the ported block', m.need); return; end
    else
        [~,~,wb] = adjudicate(shock, worst, M.(worst), M, L, OWN, SH, DQ); cands = {wb, 'consumption-remainder', 'wages'};
        how = sprintf('ported block; worst input %s -> %s', worst, wb);
    end
  otherwise
    cands = {block_of(leg, shock, OWN)}; how = sprintf('owned by block %s', cands{1});
end
% 5. a PORT row for a candidate block licensing every missed tier
for c = 1:numel(cands)
    for e = L(strcmp({L.status},'PORT'))
        if strcmp(e.block, cands{c}) && licenses(e, shock, leg, m.need, m.lr)
            v = 'ATTRIBUTED(UP)'; blk = e.block; why = sprintf('%s (%s) — %s', e.id, how, e.text); return
        end
    end
end
% also: shock-scoped PORT rows on '*' legs (the instrument object itself differs)
for e = L(strcmp({L.status},'PORT'))
    if any(strcmp(e.legs,'*')) && ~any(strcmp(e.shocks,'*')) && licenses(e, shock, leg, m.need, m.lr)
        v = 'ATTRIBUTED(UP)'; blk = e.block; why = sprintf('%s (shock-scoped: the instrument object differs) — %s', e.id, e.text); return
    end
end
v = 'DEFECT'; blk = '';
why = sprintf('no ratified entry and no PORT row licenses tiers %s for candidate block(s) {%s}; %s', m.need, strjoin(cands, ', '), how);
end
function b = block_of(leg, shock, OWN)
b = OWN(leg);
if strcmp(leg,'business_investment_pct') && strcmp(shock,'eps_tot_perm'), b = 'mining'; end
if strncmp(b,'ported:',7), b = 'consumption-remainder'; end
if strcmp(b,'identity'), b = 'supply'; end
end
function s = qtag(m, HC), if m.ph_un, s = sprintf('Q%d level', HC); else, s = sprintf('peak @Q%d', m.cq); end, end
function s = dqtag(m), if m.ph_un, s = 'n/a'; else, s = sprintf('%+d', m.dq); end, end
function s = lrtag(m), if isnan(m.lr), s = 'n/a'; else, s = sprintf('%+.3f', m.lr); end, end
function x = nz(x), if isnan(x), x = 0; end, end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
function s = wrapt(t, w, ind)
words = split(t, ' '); s = ''; line = '';
for i = 1:numel(words)
    if numel(line) + numel(words{i}) + 1 > w, s = [s line newline repmat(' ',1,ind)]; line = ''; end %#ok<AGROW>
    line = [line words{i} ' ']; %#ok<AGROW>
end
s = [s strtrim(line)];
end
